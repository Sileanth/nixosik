#!/usr/bin/env python3
"""Persistent MQTT desktop notifier for Elegoo Centauri Carbon 2 (CC2)."""

import json
import os
import random
import signal
import socket
import subprocess
import sys
import threading
import time
from typing import Any

import paho.mqtt.client as mqtt

PRINTER_HOST = os.environ.get("ELEGOO_HOST", "192.168.1.112")
ACCESS_CODE = os.environ.get("ELEGOO_ACCESS_CODE", "DHPPmp")
NOTIFY_ON_START = os.environ.get("ELEGOO_NOTIFY_ON_START", "1").lower() in (
    "1",
    "true",
    "yes",
)
NOTIFY_ON_COMPLETE = os.environ.get("ELEGOO_NOTIFY_ON_COMPLETE", "1").lower() in (
    "1",
    "true",
    "yes",
)
NOTIFY_SEND = os.environ.get("NOTIFY_SEND", "notify-send")
CLIENT_ID = os.environ.get("ELEGOO_CLIENT_ID", "0clintfy01")[:10]

HEARTBEAT_INTERVAL = 10
HEARTBEAT_TIMEOUT = 65
FULL_REFRESH_INTERVAL = 300
RECONNECT_DELAY = 10

ERROR_CODES: dict[int, str] = {
    109: "Filament runout",
    1000: "Authentication / token failed",
    1001: "Unknown command",
    1002: "Folder open failed",
    1003: "Invalid parameter",
    1004: "File write failed",
    1005: "Token update failed",
    1006: "MOS update failed",
    1007: "File delete failed",
    1008: "Empty response",
    1009: "Printer busy",
    1010: "Not printing",
    1011: "File copy failed",
    1012: "Print task not found",
    1013: "Database failed",
    1021: "Print file not found",
    1026: "Missing bed leveling",
    9000: "File offset mismatch",
    9001: "File open failed",
    9002: "File write error",
    9003: "File seek failed",
    9004: "MD5 mismatch",
    9006: "Cancel failed",
    9007: "Path does not exist",
    9008: "MD5 system error",
    9009: "MD5 read error",
    9999: "Unknown error",
}

FAILED_SUB_STATUSES: dict[tuple[int, int], str] = {
    (6, 1506): "PID calibration failed",
    (7, 5936): "Resonance test failed",
    (9, 2075): "Firmware update failed",
    (10, 2803): "Homing failed",
}

_running = True


def _handle_signal(_signum: int, _frame: Any) -> None:
    global _running
    _running = False


def deep_merge(base: dict[str, Any], update: dict[str, Any]) -> dict[str, Any]:
    result = base.copy()
    for key, value in update.items():
        if key in result and isinstance(result[key], dict) and isinstance(value, dict):
            result[key] = deep_merge(result[key], value)
        else:
            result[key] = value
    return result


def notify(title: str, body: str, urgency: str = "critical") -> None:
    print(f"[NOTIFY:{urgency}] {title} — {body}", flush=True)
    try:
        subprocess.run(
            [
                NOTIFY_SEND,
                "-a",
                "Elegoo CC2",
                "-u",
                urgency,
                title,
                body,
            ],
            check=False,
            timeout=5,
        )
    except Exception as exc:
        print(f"notify-send failed: {exc}", file=sys.stderr, flush=True)


def discover_printer(host: str, timeout: float = 3.0) -> dict[str, Any]:
    sock = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
    sock.settimeout(timeout)
    try:
        sock.sendto(json.dumps({"id": 0, "method": 7000}).encode(), (host, 52700))
        data, _ = sock.recvfrom(4096)
        return json.loads(data.decode()).get("result", {})
    finally:
        sock.close()


def collect_alerts(
    status: dict[str, Any],
    prev_print: dict[str, Any] | None,
) -> tuple[dict[str, tuple[str, str, str]], dict[str, Any] | None]:
    """Return active alerts keyed by dedup ID -> (title, body, urgency), plus updated print tracker."""
    alerts: dict[str, tuple[str, str, str]] = {}
    ms = status.get("machine_status") or {}
    ps = status.get("print_status") or {}
    ext = status.get("extruder") or {}

    m_status = ms.get("status")
    sub_status = ms.get("sub_status")
    reason_code = ms.get("sub_status_reason_code", 0)
    exceptions = ms.get("exception_status") or []
    filename = ps.get("filename") or (prev_print["filename"] if prev_print else "current print")
    progress = ps.get("progress", ms.get("progress"))
    progress_txt = f" ({progress}%)" if progress is not None else ""

    # 1. Explicit exception codes (e.g. 109 = filament runout)
    for code in exceptions:
        try:
            code_int = int(code)
        except (TypeError, ValueError):
            code_int = -1
        desc = ERROR_CODES.get(code_int, f"Error code {code}")
        alerts[f"exc:{code}"] = (
            "Elegoo CC2: Printer Error",
            f"{desc} (code {code}) during {filename}{progress_txt}",
            "critical",
        )

    # 2. Emergency stop / Power loss recovery
    if m_status == 14:
        alerts["status:estop"] = (
            "Elegoo CC2: Emergency Stop",
            f"Emergency stop triggered ({filename}{progress_txt})",
            "critical",
        )
    elif m_status == 15:
        alerts["status:powerloss"] = (
            "Elegoo CC2: Power Loss Recovery",
            f"Printer is waiting on power-loss recovery ({filename})",
            "critical",
        )

    # 3. Print paused (e.g. filament stuck/tangled/runout or manual pause)
    if m_status == 2 and sub_status in (2502, 2505):
        details: list[str] = []
        if ext.get("filament_detect_enable") == 1 and ext.get("filament_detected") == 0:
            details.append("no filament detected")
        if reason_code:
            details.append(f"reason code {reason_code}")
        detail_txt = f" ({', '.join(details)})" if details else ""
        alerts[f"print:paused:{reason_code}"] = (
            "Elegoo CC2: Print Paused",
            f"Print paused{detail_txt}: {filename}{progress_txt}",
            "critical",
        )

    # 4. Sub-status failures
    if (m_status, sub_status) in FAILED_SUB_STATUSES:
        desc = FAILED_SUB_STATUSES[(m_status, sub_status)]
        alerts[f"subfail:{m_status}:{sub_status}"] = (
            "Elegoo CC2: Operation Failed",
            f"{desc} (status={m_status}, sub_status={sub_status})",
            "critical",
        )

    # 5. Klipper print_status.state == "error"
    if ps.get("state") == "error":
        msg = ps.get("message") or "Unknown print error"
        alerts[f"pstate:error:{msg}"] = (
            "Elegoo CC2: Print Error",
            f"{msg} ({filename}{progress_txt})",
            "critical",
        )

    # 6. Print started (normal notification, deduplicated per print uuid/filename)
    if (
        NOTIFY_ON_START
        and m_status == 2
        and sub_status not in (2077, 2503, 2504)
        and (prev_print is None or (ps.get("uuid") and ps.get("uuid") != prev_print.get("uuid")))
    ):
        start_id = ps.get("uuid") or filename
        alerts[f"print:start:{start_id}"] = (
            "Elegoo CC2: Printing Started",
            f"Started printing {filename}",
            "normal",
        )

    # 7. Print completed: explicit 2077/"complete" OR transition from PRINTING (>=95%) -> IDLE
    explicit_complete = (m_status == 2 and sub_status == 2077) or ps.get("state") == "complete"
    transition_complete = (
        m_status == 1
        and prev_print is not None
        and prev_print.get("sub_status") not in (2503, 2504)
        and (prev_print.get("progress") or 0) >= 95
    )

    if NOTIFY_ON_COMPLETE and (explicit_complete or transition_complete):
        done_id = (
            ps.get("uuid")
            or (prev_print.get("uuid") if prev_print else None)
            or filename
        )
        alerts[f"print:complete:{done_id}"] = (
            "Elegoo CC2: Print Finished",
            f"Finished printing {filename}",
            "normal",
        )

    # Update active-print tracker for next update
    if m_status == 2:
        next_print: dict[str, Any] | None = {
            "filename": ps.get("filename") or (prev_print["filename"] if prev_print else "print"),
            "uuid": ps.get("uuid") or (prev_print["uuid"] if prev_print else ""),
            "progress": progress if progress is not None else (prev_print["progress"] if prev_print else 0),
            "sub_status": sub_status,
        }
    else:
        next_print = None

    return alerts, next_print


class AlertState:
    def __init__(self) -> None:
        self.active_alerts: set[str] = set()
        self.notified_starts: set[str] = set()
        self.notified_completions: set[str] = set()
        self.prev_print: dict[str, Any] | None = None
        self.first_update = True

    def handle_status(self, status: dict[str, Any]) -> None:
        current_alerts, self.prev_print = collect_alerts(status, self.prev_print)
        progress = (status.get("print_status") or {}).get(
            "progress", (status.get("machine_status") or {}).get("progress", 0)
        )

        for key, (title, body, urgency) in current_alerts.items():
            if key.startswith("print:start:"):
                if key in self.notified_starts:
                    continue
                self.notified_starts.add(key)
                if self.first_update and (progress or 0) > 5:
                    continue
                notify(title, body, urgency)
            elif key.startswith("print:complete:"):
                if self.first_update or key in self.notified_completions:
                    continue
                self.notified_completions.add(key)
                notify(title, body, urgency)
            elif key not in self.active_alerts:
                notify(title, body, urgency)

        self.active_alerts = {
            k
            for k in current_alerts.keys()
            if not k.startswith(("print:start:", "print:complete:"))
        }
        self.first_update = False


def run_session(host: str, sn: str, password: str, state: AlertState) -> None:
    ts_hex = format(int(time.time() * 1000), "x")
    request_id = f"{random.getrandbits(64):016x}{ts_hex}"

    disconnected = threading.Event()
    registered = threading.Event()
    lock = threading.Lock()
    cached_status: dict[str, Any] = {}
    last_rx = [time.monotonic()]
    req_counter = [1]

    def request_full_status(client: mqtt.Client) -> None:
        req_counter[0] += 1
        client.publish(
            f"elegoo/{sn}/{CLIENT_ID}/api_request",
            json.dumps({"id": req_counter[0], "method": 1002}),
        )

    def on_connect(
        client: mqtt.Client,
        _userdata: Any,
        _flags: Any,
        reason_code: Any,
        _props: Any = None,
    ) -> None:
        if reason_code != 0:
            print(f"[WARN] MQTT connect failed: {reason_code}", file=sys.stderr, flush=True)
            disconnected.set()
            return
        client.subscribe(f"elegoo/{sn}/{request_id}/register_response")
        client.subscribe(f"elegoo/{sn}/api_status")
        client.subscribe(f"elegoo/{sn}/{CLIENT_ID}/api_response")
        client.publish(
            f"elegoo/{sn}/api_register",
            json.dumps({"client_id": CLIENT_ID, "request_id": request_id}),
        )

    def on_disconnect(
        _client: mqtt.Client,
        _userdata: Any,
        _flags: Any,
        reason_code: Any,
        _props: Any = None,
    ) -> None:
        if _running:
            print(f"[INFO] MQTT disconnected ({reason_code}), will reconnect", flush=True)
        disconnected.set()

    def on_message(client: mqtt.Client, _userdata: Any, msg: mqtt.MQTTMessage) -> None:
        last_rx[0] = time.monotonic()
        try:
            payload = json.loads(msg.payload.decode(errors="replace"))
        except json.JSONDecodeError:
            return

        if msg.topic.endswith("/register_response"):
            err = payload.get("error")
            if err in ("ok", "already registered"):
                print(f"[INFO] Registered with {sn} ({err})", flush=True)
                registered.set()
                request_full_status(client)
            else:
                print(f"[WARN] Register rejected: {err}", file=sys.stderr, flush=True)
                disconnected.set()
            return

        if payload.get("type") == "PONG":
            return

        method = payload.get("method")
        result = payload.get("result")
        if not isinstance(result, dict):
            return

        with lock:
            nonlocal cached_status
            if method == 1002:
                cached_status = result
                state.handle_status(cached_status)
            elif method == 6000 and cached_status:
                cached_status = deep_merge(cached_status, result)
                state.handle_status(cached_status)

    client = mqtt.Client(mqtt.CallbackAPIVersion.VERSION2, client_id=CLIENT_ID)
    client.username_pw_set("elegoo", password)
    client.on_connect = on_connect
    client.on_disconnect = on_disconnect
    client.on_message = on_message

    client.connect(host, 1883, keepalive=60)
    client.loop_start()
    try:
        if not registered.wait(timeout=5.0):
            print("[WARN] Registration timeout", file=sys.stderr, flush=True)
            return

        last_ping = time.monotonic()
        last_refresh = time.monotonic()

        while _running and not disconnected.is_set():
            now = time.monotonic()
            if now - last_rx[0] > HEARTBEAT_TIMEOUT:
                print("[WARN] Printer heartbeat timeout, reconnecting", file=sys.stderr, flush=True)
                break
            if now - last_ping >= HEARTBEAT_INTERVAL:
                client.publish(
                    f"elegoo/{sn}/{CLIENT_ID}/api_request",
                    json.dumps({"type": "PING"}),
                )
                last_ping = now
            if now - last_refresh >= FULL_REFRESH_INTERVAL:
                request_full_status(client)
                last_refresh = now
            disconnected.wait(timeout=1.0)
    finally:
        try:
            client.loop_stop()
            client.disconnect()
        except Exception:
            pass


def main() -> int:
    signal.signal(signal.SIGTERM, _handle_signal)
    signal.signal(signal.SIGINT, _handle_signal)

    print(f"Starting Elegoo CC2 notifier for {PRINTER_HOST} (persistent MQTT)", flush=True)
    state = AlertState()

    while _running:
        try:
            info = discover_printer(PRINTER_HOST)
            sn = info.get("sn")
            if not sn:
                raise RuntimeError(f"Discovery returned no serial number: {info}")
            token_status = info.get("token_status", 1)
            password = ACCESS_CODE if token_status == 1 else "123456"
            print(
                f"Discovered {info.get('machine_model', 'CC2')} (sn={sn}, token_status={token_status})",
                flush=True,
            )
            run_session(PRINTER_HOST, sn, password, state)
        except (TimeoutError, OSError):
            # Printer powered off or unreachable; retry quietly
            pass
        except Exception as exc:
            print(f"[ERR] Session error: {exc}", file=sys.stderr, flush=True)

        for _ in range(RECONNECT_DELAY):
            if not _running:
                break
            time.sleep(1)

    return 0


if __name__ == "__main__":
    raise SystemExit(main())

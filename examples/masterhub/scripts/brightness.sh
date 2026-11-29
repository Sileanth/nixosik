#!/run/current-system/sw/bin/bash
set -euo pipefail
# Select this monitor by serial, so display enumeration can change.
ddcutil=/run/current-system/sw/bin/ddcutil
exec 9>"${XDG_RUNTIME_DIR:?}/masterhub-ddc.lock"
/run/current-system/sw/bin/flock -w 2 9
case "${2:-}" in
  cw|up) exec "$ddcutil" --sn HNTYB00292 setvcp 10 + 2 ;;
  ccw|down) exec "$ddcutil" --sn HNTYB00292 setvcp 10 - 2 ;;
  change)
    value=${3:?Missing slider percentage}
    [[ $value =~ ^[0-9]+$ ]] && (( value <= 100 )) || exit 2
    # This Odyssey G75F reports a maximum VCP brightness of 50.
    exec "$ddcutil" --sn HNTYB00292 setvcp 10 "$(( (value * 50 + 50) / 100 ))"
    ;;
esac

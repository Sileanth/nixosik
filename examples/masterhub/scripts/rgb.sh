#!/run/current-system/sw/bin/bash
set -euo pipefail
case "${2:-}" in
  cw|up) delta=0.05 ;;
  ccw|down) delta=-0.05 ;;
  *) exit 0 ;;
esac
exec "${MASTERHUB_BINARY:-/run/current-system/sw/bin/masterhub}" rgb-adjust "$delta"

#!/run/current-system/sw/bin/bash
set -euo pipefail
wpctl=/run/current-system/sw/bin/wpctl
case "${2:-}" in
  cw|up) exec "$wpctl" set-volume --limit 1.0 @DEFAULT_AUDIO_SINK@ 2%+ ;;
  ccw|down) exec "$wpctl" set-volume --limit 1.0 @DEFAULT_AUDIO_SINK@ 2%- ;;
  press) exec "$wpctl" set-mute @DEFAULT_AUDIO_SINK@ toggle ;;
  change)
    value=${3:?Missing slider percentage}
    [[ $value =~ ^[0-9]+$ ]] && (( value <= 100 )) || exit 2
    exec "$wpctl" set-volume --limit 1.0 @DEFAULT_AUDIO_SINK@ "$value%"
    ;;
esac

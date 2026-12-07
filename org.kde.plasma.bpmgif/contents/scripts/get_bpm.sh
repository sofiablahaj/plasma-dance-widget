#!/usr/bin/env sh

# Check Playing players first, then Paused/other players
for target_status in '"Playing"' ''; do
  for bus in $(busctl --user list --no-legend 2>/dev/null | awk '$1 ~ /^org\.mpris\.MediaPlayer2\./ {print $1}' | sort -u); do
    if [ -n "$target_status" ]; then
      status=$(busctl --user get-property "$bus" /org/mpris/MediaPlayer2 org.mpris.MediaPlayer2.Player PlaybackStatus 2>/dev/null | awk '{print $2}')
      [ "$status" != "$target_status" ] && continue
    fi

    bpm=$(busctl --user get-property "$bus" /org/mpris/MediaPlayer2 org.mpris.MediaPlayer2.Player Metadata 2>/dev/null | awk '
      {
        for (i = 1; i <= NF; i++) {
          key = tolower($i)
          gsub(/"/, "", key)
          if (key == "xesam:bpm" || key == "xesam:audiobpm" || key == "bpm" || key == "audiobpm") {
            sig = $(i + 1)
            val = (substr(sig, 1, 1) == "a") ? $(i + 3) : $(i + 2)
            gsub(/"/, "", val)
            if (val + 0 > 0) {
              print val
              exit
            }
          }
        }
      }
    ')

    if [ -n "$bpm" ]; then
      echo "$bpm"
      exit 0
    fi
  done
done
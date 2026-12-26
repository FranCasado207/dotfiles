#!/bin/sh
# rofi script mode: with no argument list the entries, otherwise run the chosen one
entry() { printf '%s\0icon\037%s\n' "$1" "$2"; }
prompt() { qdbus6 org.kde.LogoutPrompt /LogoutPrompt "org.kde.LogoutPrompt.$1" >/dev/null 2>&1 & }
case "$1" in
  "") entry Back go-previous
      entry Lock system-lock-screen; entry Sleep system-suspend; entry "Log out" system-log-out
      entry Restart system-reboot; entry "Shut down" system-shutdown ;;
  Back) printf '\0switch-mode\037drun\n' ;;
  Lock) loginctl lock-session ;;
  Sleep) systemctl suspend ;;
  "Log out") prompt promptLogout ;;
  Restart) prompt promptReboot ;;
  "Shut down") prompt promptShutDown ;;
esac

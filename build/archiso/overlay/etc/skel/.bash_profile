# Start the graphical session only on the first virtual terminal.
if [[ "$(tty 2>/dev/null)" == "/dev/tty1" ]] && command -v niri-session >/dev/null 2>&1; then
  exec niri-session
fi

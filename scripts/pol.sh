#!/bin/bash
# Launch PlayOnline Viewer for Check Files / File Repair (Desktop Mode).
# Dummy POL account is fine. Quit DriftwoodXI first.
set -euo pipefail

_src="${BASH_SOURCE[0]}"
while [ -L "$_src" ]; do
  _dir="$(cd "$(dirname "$_src")" && pwd)"
  _src="$(readlink "$_src")"
  [[ "$_src" != /* ]] && _src="$_dir/$_src"
done
HERE="$(cd "$(dirname "$_src")" && pwd)"
unset _src _dir
if [ -n "${DRIFTWOOD_ROOT:-}" ] && [ -f "${DRIFTWOOD_ROOT}/bin/env.sh" ]; then
  # shellcheck source=/dev/null
  source "${DRIFTWOOD_ROOT}/bin/env.sh"
elif [ -f "$HERE/env.sh" ]; then
  # shellcheck source=/dev/null
  source "$HERE/env.sh"
elif [ -f "$HERE/bin/env.sh" ]; then
  # shellcheck source=/dev/null
  source "$HERE/bin/env.sh"
else
  echo "env.sh not found" >&2
  exit 1
fi

POL="$DRIFTWOOD_PREFIX/drive_c/Program Files (x86)/PlayOnline/SquareEnix/PlayOnlineViewer/pol.exe"
if [ ! -f "$POL" ]; then
  echo "pol.exe not found at: $POL" >&2
  echo "Copy PlayOnline Viewer into ~/ffxi/pfx first." >&2
  exit 1
fi
if [ ! -f "$DRIFTWOOD_PREFIX/drive_c/Program Files (x86)/PlayOnline/SquareEnix/PlayOnlineViewer/viewer/com/polcore.dll" ]; then
  echo "polcore.dll missing under PlayOnlineViewer/viewer/com/" >&2
  exit 1
fi

R="$DRIFTWOOD_PROTON"
WINE="${DRIFTWOOD_WINE:-$R/bin/wine}"
if [ ! -x "$WINE" ]; then
  echo "Proton wine not found at: $WINE" >&2
  exit 1
fi

# Prefer the live Desktop session's display auth (Steam Deck / KDE)
if pid="$(pgrep -u "$(id -u)" -x plasmashell | head -1)" && [ -n "$pid" ]; then
  while IFS= read -r line; do
    case "$line" in
      DISPLAY=*|XAUTHORITY=*|XDG_RUNTIME_DIR=*|WAYLAND_DISPLAY=*)
        export "$line"
        ;;
    esac
  done < <(tr '\0' '\n' < "/proc/$pid/environ" 2>/dev/null || true)
fi
export DISPLAY="${DISPLAY:-:0}"
export XDG_RUNTIME_DIR="${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"
if [ -z "${XAUTHORITY:-}" ] || [ ! -f "${XAUTHORITY}" ]; then
  for cand in "$XDG_RUNTIME_DIR"/xauth_* "$HOME/.Xauthority"; do
    [ -f "$cand" ] || continue
    export XAUTHORITY="$cand"
    break
  done
fi

export WINEPREFIX="$DRIFTWOOD_PREFIX" WINEARCH=win64 WINEDEBUG=-all
export WINEESYNC=1 WINEFSYNC=1
export WINEDLLOVERRIDES="winemenubuilder=d"
export LD_LIBRARY_PATH="$R/lib:$R/lib/x86_64-linux-gnu:$R/lib/i386-linux-gnu:$R/lib/wine/x86_64-unix:$R/lib/wine/i386-unix:${LD_LIBRARY_PATH:-}"
export WINEDLLPATH="$R/lib/wine/i386-windows:$R/lib/wine/x86_64-windows:$R/lib/vkd3d/i386-windows:$R/lib/vkd3d/x86_64-windows"

# Stop a stuck wineserver from a previous crash
"$R/bin/wineserver" -k 2>/dev/null || true
sleep 1

HOSTS="${DRIFTWOOD_PREFIX}/drive_c/windows/system32/drivers/etc/hosts"
mkdir -p "$(dirname "$HOSTS")"
touch "$HOSTS"
HN="$(cat /etc/hostname 2>/dev/null || true)"
for name in $HN BetchDeck BETCHDECK betchdeck; do
  [ -n "$name" ] || continue
  grep -qiE "^[[:space:]]*127\\.0\\.0\\.1[[:space:]].*\\b${name}\\b" "$HOSTS" 2>/dev/null && continue
  echo "127.0.0.1 $name" >> "$HOSTS"
done

FFXI_DIR_WIN='C:\Program Files (x86)\PlayOnline\SquareEnix\FINAL FANTASY XI'
POL_DIR_WIN='C:\Program Files (x86)\PlayOnline\SquareEnix\PlayOnlineViewer'
"$WINE" reg add "HKLM\\SOFTWARE\\WOW6432Node\\PlayOnlineUS\\InstallFolder" /v 0001 /t REG_SZ /d "${FFXI_DIR_WIN}\\" /f >/dev/null 2>&1 || true
"$WINE" reg add "HKLM\\SOFTWARE\\WOW6432Node\\PlayOnlineUS\\InstallFolder" /v 1000 /t REG_SZ /d "${POL_DIR_WIN}" /f >/dev/null 2>&1 || true
"$WINE" reg add "HKLM\\SOFTWARE\\WOW6432Node\\Classes\\CLSID\\{3501F5DD-7894-42DF-866A-A2B6527D8049}\\InprocServer32" /ve /t REG_SZ /d "${POL_DIR_WIN}\\viewer\\com\\polcore.dll" /f >/dev/null 2>&1 || true
"$WINE" reg add "HKLM\\SOFTWARE\\WOW6432Node\\Classes\\CLSID\\{989D790D-6236-11D4-80E9-00105A81E890}\\InprocServer32" /ve /t REG_SZ /d "${FFXI_DIR_WIN}\\FFXi.dll" /f >/dev/null 2>&1 || true

echo "Starting PlayOnline Viewer (prefix: $DRIFTWOOD_PREFIX)"
echo "DISPLAY=$DISPLAY XAUTHORITY=${XAUTHORITY:-}"
echo "Dummy POL login → Check Files → FINAL FANTASY XI → File Repair if needed."
echo "Also Check Files for PlayOnline Viewer, then quit and run ~/ffxi/play.sh"
cd "$(dirname "$POL")"
exec "$WINE" "$POL"

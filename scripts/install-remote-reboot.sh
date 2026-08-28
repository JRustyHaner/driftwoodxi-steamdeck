#!/bin/bash
# One-time setup: allow `deck` to reboot/poweroff over SSH without a password.
# Run on the Deck (Desktop Konsole):  ~/ffxi/bin/install-remote-reboot.sh
set -euo pipefail

if [ "$(id -un)" != deck ]; then
  echo "Run as user deck." >&2
  exit 1
fi

SUDOERS=/etc/sudoers.d/deck-remote-reboot
POLKIT=/etc/polkit-1/rules.d/49-deck-remote-reboot.rules

disable_ro() {
  if command -v steamos-readonly >/dev/null; then
    readonly_status="$(steamos-readonly status 2>/dev/null || true)"
    if [[ "$readonly_status" == *enabled* ]]; then
      echo "==> Disabling SteamOS read-only (required to write $1)"
      sudo steamos-readonly disable
      RESTORE_RO=1
    fi
  fi
}

restore_ro() {
  if [ "${RESTORE_RO:-0}" = 1 ]; then
    echo "==> Re-enabling SteamOS read-only"
    sudo steamos-readonly enable
  fi
}

trap restore_ro EXIT

disable_ro "$SUDOERS"

echo "==> Installing sudoers drop-in"
tmp="$(mktemp)"
cat >"$tmp" <<'EOF'
# DriftwoodXI remote admin — reboot/poweroff only (Tailscale SSH)
deck ALL=(ALL) NOPASSWD: /usr/bin/systemctl reboot, /usr/bin/systemctl poweroff, /usr/bin/systemctl halt, /usr/bin/reboot, /usr/bin/shutdown
EOF
sudo install -m 0440 "$tmp" "$SUDOERS"
rm -f "$tmp"
sudo visudo -cf "$SUDOERS"

disable_ro "$POLKIT"
echo "==> Installing polkit rule"
tmp="$(mktemp)"
cat >"$tmp" <<'EOF'
polkit.addRule(function(action, subject) {
    if (subject.user == "deck") {
        if (action.id == "org.freedesktop.login1.reboot" ||
            action.id == "org.freedesktop.login1.reboot-multiple-sessions" ||
            action.id == "org.freedesktop.login1.power-off" ||
            action.id == "org.freedesktop.login1.power-off-multiple-sessions") {
            return polkit.Result.YES;
        }
    }
});
EOF
sudo install -m 0644 "$tmp" "$POLKIT"
rm -f "$tmp"

echo "==> Testing passwordless reboot (dry run)"
sudo -n systemctl reboot --dry-run >/dev/null
echo "OK — remote reboot ready. From another machine:"
echo "  ssh deck@steamdeck 'sudo -n systemctl reboot'"

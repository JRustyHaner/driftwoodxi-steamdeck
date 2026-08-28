#!/bin/bash
# Reboot this Deck (for local or remote SSH use after install-remote-reboot.sh).
set -euo pipefail
exec sudo -n systemctl reboot

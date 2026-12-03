#!/usr/bin/bash

set -euo pipefail

# keyd remaps below xkb, so Caps Lock is Control in COSMIC, GNOME, GDM and the
# console alike, as on pneuma and lateralus. Fedora 45 does not package it;
# Terra does.
timeout 900 dnf5 -y install --enablerepo=terra keyd
install -Dm644 /ctx/build/files/etc/keyd/default.conf /etc/keyd/default.conf
timeout 30 systemctl enable keyd.service

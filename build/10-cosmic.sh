#!/usr/bin/bash

set -euo pipefail

# GDM stays the display manager; cosmic-greeter is installed only because
# cosmic-session requires it. Both units alias display-manager.service and
# Fedora's 85-display-manager.preset enables both, so this earlier preset
# decides. It goes in first: the RPM's scriptlet applies presets on install.
install -Dm644 /ctx/build/files/usr/lib/systemd/system-preset/45-schism.preset \
    /usr/lib/systemd/system-preset/45-schism.preset

# cosmic-session hard-requires the whole desktop (35 packages). Weak
# dependencies would add KDE Frameworks, qt5ct/qt6ct and wallpapers (66).
# playerctl is the one weak dependency kept: COSMIC's stock media-key actions
# run it.
timeout 900 dnf5 -y install --setopt=install_weak_deps=0 cosmic-session playerctl

# The base starts the secret service only from GNOME's session target, and
# nothing D-Bus-activates it, so the COSMIC session pulls it in the same way.
install -d /usr/lib/systemd/user/cosmic-session.target.wants
ln -s ../oo7-daemon.service /usr/lib/systemd/user/cosmic-session.target.wants/oo7-daemon.service

[[ $(timeout 30 systemctl is-enabled gdm.service) == enabled ]]
[[ $(timeout 30 systemctl is-enabled cosmic-greeter.service) != enabled ]]
test -f /usr/share/wayland-sessions/cosmic.desktop

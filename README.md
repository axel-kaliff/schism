# Schism

This image follows `ghcr.io/axel-kaliff/bazzite-sunshine:stable`
(Bazzite dx-nvidia-gnome with native Sunshine) and adds the COSMIC desktop
from the Fedora 45 repositories as a second session next to GNOME.

Decisions:
- Only `cosmic-session` is installed, with weak dependencies off. It requires
  the whole desktop; weak dependencies would add KDE Frameworks and Qt theming.
  `playerctl` is the exception: COSMIC's stock media-key actions run it.
- GDM stays the display manager. `cosmic-greeter` comes in as a dependency
  and a preset keeps it disabled, because both claim `display-manager.service`.
- The COSMIC session target wants `oo7-daemon`. On the base only GNOME's
  session target starts the secret service and nothing D-Bus-activates it,
  so without this COSMIC has no keyring.
- Ghostty is installed from Terra, the only Fedora 45 package of it. It is
  in the image because the AppImage's runtime can put every shell it starts
  in a user namespace, where `sudo` and SSH's config checks fail.
- Only the COSMIC Forge app is in the image, from the upstream RPM pinned by
  digest; no Fedora 45 or Terra repository has it. Each user installs its
  patched compositor from the app's Settings → Patches into `~/.local`, and
  its launcher falls back to the stock `cosmic-comp` when the `cosmic-comp`
  RPM's version changes, so the image keeps the stock compositor.
- The COSMIC session registers its display with GDM
  (`schism-gdm-register.service`). Without it GDM 51 quits the boot splash
  through its fallback timer after an automatic login and then starts a
  login screen over the running session. Remove when GDM carries its commit
  0dd5f8d.
- Caps Lock is Control through `keyd` (from Terra), not an xkb option, so it
  holds in GDM, GNOME, COSMIC and the console, as on pneuma and lateralus.
- `os-release` and `image-info.json` stay as the base ships them: Bazzite's
  own scripts branch on `base-image-name`.
- Sunshine, its watchdog and `k3s-selinux` come from the base image and are
  tested there. This pipeline only checks that Sunshine's `cap_sys_admin`
  survives the extra layer.
- The image is not signed.

Daily builds resolve the base's current `stable` digest. Tags mean:
- `candidate`: built and container-tested.
- `stable`: also booted and tested in a VM, then promoted without rebuilding.
- `stable-YYYYMMDD`: the day's promoted digest, available for rollback.

Switch, set COSMIC as the login session once, then reboot:
```sh
sudo bootc switch ghcr.io/axel-kaliff/schism:stable
busctl --system call org.freedesktop.Accounts "/org/freedesktop/Accounts/User$(id -u)" org.freedesktop.Accounts.User SetSession s cosmic
systemctl reboot
```

GDM starts the session saved for the user and ignores a saved session that
is not installed, so a rollback lands in GNOME.

Return to the previous deployment, then reboot:
```sh
sudo bootc rollback
```

Or return to the base, then reboot:
```sh
sudo bootc switch ghcr.io/axel-kaliff/bazzite-sunshine:stable
```

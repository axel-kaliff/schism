#!/usr/bin/bash

set -euo pipefail

# COSMIC Forge's glass shaders need its patched cosmic-comp, which each user
# installs from the app into ~/.local; its launcher falls back to the stock
# cosmic-comp when the cosmic-comp RPM's version changes, so only the app ships
# here. Neither Fedora 45 nor Terra packages it, hence the upstream RPM pinned
# by digest.
rpm=/tmp/cosmic-forge.rpm
timeout 300 curl --fail --silent --show-error --location --proto '=https' --output "$rpm" \
  https://github.com/motixo/cosmic-forge/releases/download/v0.12.5/cosmic-forge-0.12.5-1.x86_64.rpm
sha256sum --check <<<"28a4f541d118a88399dbe538b58e67d2b6549b6a28f796c9af659f51def02c34  $rpm"
timeout 900 dnf5 -y install "$rpm"

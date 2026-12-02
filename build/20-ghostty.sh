#!/usr/bin/bash

set -euo pipefail

# Terra is the only Fedora 45 repository that packages Ghostty. The base ships
# it disabled and this leaves it disabled. Shell integration is a separate
# package there; Ghostty's shell-integration-features setting needs it.
timeout 900 dnf5 -y install --enablerepo=terra ghostty ghostty-shell-integration

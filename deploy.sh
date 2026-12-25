#!/usr/bin/env bash
set -euo pipefail

HOST="${1:-nixos}"
nix fmt -- .
nix flake check --no-build
nh os switch . --hostname "${HOST}"
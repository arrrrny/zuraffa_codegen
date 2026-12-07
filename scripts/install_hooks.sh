#!/usr/bin/env bash
# install_hooks.sh — undo the repo's git hook wiring.
#
# This script used to point `core.hooksPath` at `scripts/git-hooks` so a
# `commit-msg` hook could reject `Co-Authored-By:` trailers. That ban is lifted
# (AGENTS.md rule 10): the hook is deleted, and running this now clears the
# setting so a clone that already installed it stops enforcing a rule the repo
# no longer has.
#
#   ./scripts/install_hooks.sh
#
# Idempotent: safe to run on a clone that never installed anything.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(dirname "$SCRIPT_DIR")"
cd "$REPO_ROOT"

current="$(git config --get core.hooksPath || echo '')"
if [ -n "$current" ]; then
    git config --unset core.hooksPath
    echo "core.hooksPath cleared (was: $current)"
else
    echo "core.hooksPath already unset — nothing to do"
fi
echo "Co-Authored-By: trailers are permitted; there are no repo hooks left to install."

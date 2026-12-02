#!/usr/bin/env bash
# proof_smoke.sh — the proof.v2 smoke gate (ZCG-013 / issue #47).
#
# Runs `zfa proof check` over the target project (default: the repo root) and
# propagates its exit code: 0 clean, 1 drift, 2 boundary/axis violation,
# 3 missing receipt, 4 version skew. Every non-zero exit already carries the
# runner's `--> fix:` line, so this wrapper only adds the invocation header.
set -euo pipefail

PROJECT="${1:-.}"
ZFA_BIN="${ZFA_BIN:-bin/zfa.dart}"

echo "proof_smoke: zfa proof check -C ${PROJECT}"
exec dart run "${ZFA_BIN}" proof check -C "${PROJECT}"

#!/usr/bin/env bash
# run_skew_matrix.sh — the Three-Layer SkewContract matrix gate
# (ZCG-013 / issue #47).
#
# Runs `zfa proof skew` over the target project (default: the repo root) and
# propagates its exit code: 0 when Layers 1 & 3 sit on the expected major and
# clear their surface floors, 3 (the repo's drift code) on any refusal. The
# SkewContract report names every offending layer and ends with a `--> fix:`
# line, so this wrapper only adds the invocation header.
set -euo pipefail

PROJECT="${1:-.}"
ZFA_BIN="${ZFA_BIN:-bin/zfa.dart}"

echo "run_skew_matrix: zfa proof skew -C ${PROJECT}"
exec dart run "${ZFA_BIN}" proof skew -C "${PROJECT}"

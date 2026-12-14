#!/bin/bash
# CI only: run a command; if it fails, put the last 60 lines of its output in
# one annotation, so the failure is readable without signing in to GitHub.
#   tests/logged.sh <title> <command…>
title=$1; shift
log=$(mktemp)
"$@" 2>&1 | tee "$log"
rc=${PIPESTATUS[0]}
if [ "$rc" != 0 ]; then
  msg=$(tail -n 60 "$log" | sed -e 's/%/%25/g' -e 's/\r//g' | awk '{printf "%s%%0A", $0}')
  echo "::error title=$title (exit $rc)::$msg"
fi
# the smoke test also reports its last lines when it passes
[ "$rc" = 0 ] && [ -n "${ANNOTATE_OK:-}" ] && \
  echo "::notice title=$title::$(tail -n 40 "$log" | sed -e 's/%/%25/g' | awk '{printf "%s%%0A", $0}')"
exit "$rc"

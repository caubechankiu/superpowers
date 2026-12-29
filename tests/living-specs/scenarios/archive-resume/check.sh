#!/usr/bin/env bash
exec node "$(dirname "$0")/../archive-independent/check.mjs" "$1" 5 1

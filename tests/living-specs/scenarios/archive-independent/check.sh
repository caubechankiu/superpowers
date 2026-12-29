#!/usr/bin/env bash
exec node "$(dirname "$0")/check.mjs" "$1" 4 2

#!/usr/bin/env bash
rm -f "/tmp/nvim-$(basename "$PWD").sock"
exec nvim --listen "/tmp/nvim-$(basename "$PWD").sock" "$@"


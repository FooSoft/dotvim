#!/bin/bash
set -euo pipefail

cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.."

git submodule update --init --recursive --remote --checkout
nvim --headless --clean -c 'lua for _, doc in ipairs(vim.fn.glob("pack/plugins/*/*/doc", false, true)) do vim.cmd.helptags(vim.fn.fnameescape(doc)) end' -c 'qa'

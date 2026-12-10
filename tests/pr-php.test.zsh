#!/usr/bin/env zsh
source "${PROMPT_BUILDER:?set PROMPT_BUILDER to a zpm-zsh/prompt-builder checkout}/ci/harness.zsh"

load_plugin colors
load_plugin helpers

local root="$(mktemp -d)"
trap 'command rm -rf "$root"' EXIT
mkdir -p "$root/bin" "$root/project" "$root/empty"
print -r -- '#!/bin/sh
echo "PHP 8.3.1 (cli) (built: Jan 1 2025)"' >| "$root/bin/php"
chmod +x "$root/bin/php"
print '{}' >| "$root/project/composer.json"
path=( "$root/bin" $path )

cd "$root/project"
load_plugin pr-php

run_hooks
assert_match '8\.3\.1$' "$(plain "$pr_php")" 'shows the php version inside a php project'

PR_PHP_SYMBOL=X
run_hooks
assert_match 'X 8\.3\.1$' "$(plain "$pr_php")" 'symbol follows PR_PHP_SYMBOL set after load'

PR_PHP_SYMBOL='%'
run_hooks
assert_match '%' "$(plain "$pr_php")" 'a literal % in the symbol is shown'
assert_eq 0 "$(plain "$pr_php" | grep -c '%{')" 'a literal % does not open a prompt escape'
PR_PHP_SYMBOL=X

cd "$root/empty"
run_hooks
assert_eq '' "$pr_php" 'empty outside a php project'

harness_finish

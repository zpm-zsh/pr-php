#!/usr/bin/env zsh

0="${${ZERO:-${0:#$ZSH_ARGZERO}}:-${(%):-%N}}"
0="${${(M)0:#/*}:-$PWD/$0}"

: ${PR_PHP_SYMBOL:=''}

if (( $+functions[zpm] )); then
  zpm load zpm-zsh/colors
  zpm load zpm-zsh/helpers
fi

typeset -g pr_php=''
typeset -g _pr_php_key=''
typeset -g _pr_php_version=''

function _pr_php() {
  pr_php=''

  (( $+commands[php] )) || return 0
  is-recursive-exist composer.json index.php || return 0

  # The version is looked up again only when the directory or the php binary changes.
  local key="$PWD|${commands[php]}"
  if [[ $key != "$_pr_php_key" ]]; then
    local -a lines=( ${(f)"$(command php --version)"} )
    local -a arr_mod=("${(@s/ /)lines[1]}")
    _pr_php_version=$arr_mod[2]
    _pr_php_key=$key
  fi

  pr_php=" %{${c[violet]}${c[bold]}%}${PR_PHP_SYMBOL//\%/%%}%{${c[reset]}%} %{${c[violet]}${c[bold]}%}$_pr_php_version%{${c[reset]}%}"
}

autoload -Uz add-zsh-hook
add-zsh-hook chpwd _pr_php
add-zsh-hook precmd _pr_php
_pr_php

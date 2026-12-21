
# Standard ls aliases
alias ll='ls -alF'
alias la='ls -A'
alias l='/usr/bin/ls --color=always --group-directories-first'

# Enable color support of ls and also add handy aliases
if [ -x /usr/bin/dircolors ]; then
  # shellcheck disable=SC2015
  test -r ~/.dircolors && eval "$(dircolors -b ~/.dircolors)" || eval "$(dircolors -b)"
  alias grep='grep --color=auto'
  alias fgrep='fgrep --color=auto'
  alias egrep='egrep --color=auto'
fi
test -r ~/.lscolors && LS_COLORS=$(tr '\n' ':' < ~/.lscolors) && export LS_COLORS

# Various handy python commands
alias http="python3 -m http.server"
alias json="python3 -m json.tool"
alias venv="python3 -m venv"

# grep -Po "[0-9]*" file/with/numbers/to/sum | int-sum
alias int-sum="awk '{ sum += \$1 } END { print sum }'"
# vi is shorter than vim
alias vi=vim
# Has clipboard support
which vim.gtk3 &> /dev/null && alias vi=vim.gtk3

export EDITOR="vi"

# ls clone, depending on what's available
if which eza &> /dev/null ; then
  alias ls="eza"
  alias ll="eza --all --long --icons --group-directories-first --no-permissions --octal-permissions --git"
  alias tree="eza --all --group-directories-first -F --tree"
  test -r ~/.ezacolors && EZA_COLORS=$(tr '\n' ':' < ~/.ezacolors) && export EZA_COLORS
elif which exa &> /dev/null ; then
  alias ls="exa"
  EXA_ARGS="--long --all --icons --group-directories-first --no-permissions --octal-permissions"
  if [[ "$(exa --version | grep -c "\[-git\]")" == "0" ]]; then
    EXA_ARGS="$EXA_ARGS --git"
  fi
  # shellcheck disable=SC2139
  alias ll="exa $EXA_ARGS"
  alias tree="exa --force --group-directories-first -F --tree"
  test -r ~/.ezacolors && EXA_COLORS=$(tr '\n' ':' < ~/.ezacolors) && export EXA_COLORS
fi

# cat clone
if which batcat &> /dev/null ; then
   alias cat="batcat"
   alias gcat="/usr/bin/cat"
   export BAT_THEME="TwoDark"
   # No line numbers, easy copy & paste
   export BAT_STYLE="plain"
fi

# less clone
if which most &> /dev/null; then
  export PAGER="most"
  alias less="most"
fi

function vim-sh {
  vim -c 'setfiletype sh' "$@"
}
export FCEDIT="vim-sh"

# Edit the last command in HISTORY, then execute
alias e='fc -nr 0'
# Re-run the last command in HISTORY
alias r='fc -s'

# Remap every Jetbrains IDE script to a function that opens it detatched from the terminal
function export-jetbrains-launchers {
    local ide ide_name
    local eval_array=()

    for ide in "$HOME/.local/share/JetBrains/Toolbox/scripts/"*; do
        ide_name=$(basename "$ide")
        eval_array+=( "
        alias $ide_name=\"headless $ide\"
        ")
    done

    echo "${eval_array[@]}"
}

if [[ -d $HOME/.local/share/JetBrains/Toolbox/scripts ]]; then
  append-path "$HOME/.local/share/JetBrains/Toolbox/scripts"
  eval "$(export-jetbrains-launchers)"
fi

if [[ -d /home/cam/.local/share/altera/13.0sp1/quartus/bin ]]; then
  append-path "/home/cam/.local/share/altera/13.0sp1/quartus/bin"
  append-path "/home/cam/.local/share/altera/13.0sp1/modelsim_ase/bin"
  append-path "/home/cam/.local/share/altera/13.0sp1/modelsim_ae/bin"
  export QUARTUS_64BIT=1
  alias quartus="headless quartus"
fi

if [[ -x /usr/bin/kicad  ]]; then
  alias kicad="headless /usr/bin/kicad"
fi

# Claude Code on the local models served by g01 (LiteLLM -> Ollama).
# Loads the env file in a subshell, so plain `claude` keeps using Anthropic.
function claude-local {
  local env_file="${CLAUDE_LOCAL_ENV:-$HOME/claude-local.env}"
  if [[ ! -r "$env_file" ]]; then
    echo "claude-local: can't read $env_file (copy it from g01: scp g01:~/claude-local.env ~/)" >&2
    return 1
  fi
  (
    set -a; . "$env_file"; set +a
    # Warm-up: get g01 loading the main model while you type the first prompt
    # (a cold load is ~7 s). Goes through LiteLLM so it loads with the same
    # context size Claude Code uses; a different size would force a reload.
    curl -s -o /dev/null --max-time 180 "$ANTHROPIC_BASE_URL/v1/messages" \
      -H "Authorization: Bearer $ANTHROPIC_AUTH_TOKEN" -H "content-type: application/json" \
      -d "{\"model\":\"$ANTHROPIC_MODEL\",\"max_tokens\":1,\"messages\":[{\"role\":\"user\",\"content\":\"hi\"}]}" &
    disown
    exec claude "$@"
  )
}

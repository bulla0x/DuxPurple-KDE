# Dux Purple — Bash prompt theme
# Catppuccin Mocha colours, two-line prompt, git awareness.
# Source this from ~/.bashrc (dux-purple.sh does it for you).

# Non-interactive shells have no business setting a prompt.
case $- in
    *i*) ;;
    *) return 0 2>/dev/null || exit 0 ;;
esac

# ---- Palette -------------------------------------------------------------
# \[\] tell Bash these escapes are zero-width.
__DUX_RESET='\[\033[0m\]'
__DUX_GREY='\[\033[38;2;88;91;112m\]'      # Surface 2  #585B70
__DUX_SUB='\[\033[38;2;166;173;200m\]'     # Subtext 1  #A6ADC8
__DUX_TEXT='\[\033[38;2;205;214;244m\]'    # Text       #CDD6F4
__DUX_MAUVE='\[\033[38;2;203;166;247m\]'   # Mauve      #CBA6F7
__DUX_BLUE='\[\033[38;2;137;180;250m\]'    # Blue       #89B4FA
__DUX_GREEN='\[\033[38;2;166;227;161m\]'   # Green      #A6E3A1
__DUX_YELLOW='\[\033[38;2;249;226;175m\]'  # Yellow     #F9E2AF
__DUX_RED='\[\033[38;2;243;139;168m\]'     # Red        #F38BA8

# ---- Git segment ---------------------------------------------------------
__dux_git_part=''

__dux_git_prompt() {
    __dux_git_part=''
    command -v git >/dev/null 2>&1 || return 0
    git rev-parse --is-inside-work-tree >/dev/null 2>&1 || return 0

    local branch state mark
    branch=$(git symbolic-ref --quiet --short HEAD 2>/dev/null \
             || git rev-parse --short HEAD 2>/dev/null)
    [[ -n "$branch" ]] || return 0

    if [[ -n "$(git status --porcelain 2>/dev/null)" ]]; then
        mark="${__DUX_YELLOW}*${__DUX_RESET}"
        state="${__DUX_YELLOW}"
    else
        mark="${__DUX_GREEN} ✓${__DUX_RESET}"
        state="${__DUX_GREEN}"
    fi

    __dux_git_part="${__DUX_GREY}─[${state}git:${branch}${mark}${__DUX_GREY}]"
}

# ---- Prompt --------------------------------------------------------------
__dux_prompt_command() {
    __dux_git_prompt
    PS1="${__DUX_GREY}╭─[${__DUX_MAUVE}\\u${__DUX_GREY}@${__DUX_BLUE}\\h${__DUX_GREY}]─[${__DUX_TEXT}\\w${__DUX_GREY}]${__dux_git_part}\n${__DUX_GREY}╰─${__DUX_MAUVE}❯${__DUX_RESET} "
}

PROMPT_COMMAND='__dux_prompt_command'
PS2="${__DUX_GREY}╰─${__DUX_SUB}⋯${__DUX_RESET} "
PS4="${__DUX_MAUVE}+ ${__DUX_RESET}"

# ---- ls colours ----------------------------------------------------------
__DUX_DIRCOLORS="${XDG_DATA_HOME:-$HOME/.local/share}/dux-purple/bash/dircolors"
if [[ -r "$__DUX_DIRCOLORS" ]] && command -v dircolors >/dev/null 2>&1; then
    eval "$(dircolors -b "$__DUX_DIRCOLORS")"
fi
unset __DUX_DIRCOLORS

# ---- man page colours ----------------------------------------------------
export LESS_TERMCAP_mb=$'\033[38;2;249;226;175m'   # blinking
export LESS_TERMCAP_md=$'\033[1;38;2;203;166;247m' # bold
export LESS_TERMCAP_me=$'\033[0m'
export LESS_TERMCAP_so=$'\033[38;2;30;30;46;48;2;203;166;247m'
export LESS_TERMCAP_se=$'\033[0m'
export LESS_TERMCAP_us=$'\033[4;38;2;166;227;161m'
export LESS_TERMCAP_ue=$'\033[0m'

export GREP_COLORS='mt=01;38;2;203;166;247:ms=38;2;137;180;250:fn=38;2;249;226;175:ln=38;2;166;227;161:bn=38;2;243;139;168:se=38;2;88;91;112'

# eDEX-OS default zsh configuration (Oh My Zsh from /usr/share/oh-my-zsh). Edit freely.
export ZSH=/usr/share/oh-my-zsh
ZSH_THEME="darkblood"
plugins=(git)
zstyle ":omz:update" mode disabled
ZSH_CACHE_DIR="${XDG_CACHE_HOME:-$HOME/.cache}/oh-my-zsh"
[ -d "$ZSH_CACHE_DIR" ] || mkdir -p "$ZSH_CACHE_DIR"
[ -r "$ZSH/oh-my-zsh.sh" ] && source "$ZSH/oh-my-zsh.sh"

export PATH="$HOME/.local/bin:$PATH"
export EDITOR=nano

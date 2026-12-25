# ~/.zshrc — managed in ~/dotfiles (stow package "zsh")

export EDITOR=nvim
export VISUAL=nvim
export PATH="$HOME/.local/bin:$HOME/bin:/usr/local/bin:$HOME/go/bin:$PATH"
[ -f "$HOME/.cargo/env" ] && source "$HOME/.cargo/env"   # rustup, probe-rs, starship

# ── oh-my-zsh (prompt is starship, so no OMZ theme) ──────────────────────
export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME=""
plugins=(git)
source "$ZSH/oh-my-zsh.sh"

HISTSIZE=50000
SAVEHIST=50000
setopt HIST_IGNORE_ALL_DUPS HIST_REDUCE_BLANKS SHARE_HISTORY

# ── fzf layout (colors come from ~/.config/rice/theme.zsh) ────────────────
export FZF_DEFAULT_OPTS="\
  --height=50% --layout=reverse --border=rounded --info=inline-right \
  --prompt='❯ ' --pointer='▌' --marker='┃'"
export FZF_CTRL_T_OPTS="--preview 'bat --color=always --style=numbers --line-range=:300 {} 2>/dev/null || eza -T -L2 --icons=always {}'"
export FZF_ALT_C_OPTS="--preview 'eza -T -L2 --icons=always --color=always {}'"
# eza reads ~/.config/eza/theme.yml (from the theme-* package) for its colors.

# ── aliases ──────────────────────────────────────────────────────────────
alias cat='bat'
alias ls='eza --icons=auto --group-directories-first'
alias ll='eza -l --icons=auto --group-directories-first --git'
alias la='eza -la --icons=auto --group-directories-first --git'
alias lt='eza -T -L2 --icons=auto'
alias v='nvim'
alias ssh='ghostty +ssh --'
alias larp='fastfetch'
alias lg='lazygit'

# yazi: `y` changes the shell's directory to where you quit yazi.
y() {
  local tmp cwd
  tmp="$(mktemp -t "yazi-cwd.XXXXXX")"
  yazi "$@" --cwd-file="$tmp"
  if cwd="$(<"$tmp")" && [ -n "$cwd" ] && [ "$cwd" != "$PWD" ]; then
    builtin cd -- "$cwd"
  fi
  rm -f -- "$tmp"
}

# ── fzf ──────────────────────────────────────────────────────────────────
[ -f /usr/share/fzf/shell/key-bindings.zsh ] && source /usr/share/fzf/shell/key-bindings.zsh

fcd() {
  local dir
  dir=$(find . -maxdepth 3 -type d 2> /dev/null | fzf +m --preview 'eza -T -L1 --icons=always --color=always {}') && cd "$dir"
}
fcd-widget() {
  fcd
  zle reset-prompt
}
zle -N fcd-widget
bindkey '^F' fcd-widget   # Ctrl+F

# ROS 2 Jazzy (only exists inside the ros-jazzy distrobox)
if [ -f /opt/ros/jazzy/setup.zsh ]; then
  source /opt/ros/jazzy/setup.zsh
  export ROS_DOMAIN_ID=42
  export QT_QPA_PLATFORM=xcb
  # tab completion for ros2/colcon (must come after compinit)
  command -v register-python-argcomplete >/dev/null && {
    eval "$(register-python-argcomplete ros2)"
    eval "$(register-python-argcomplete colcon)"
  }
fi

# ── tools ────────────────────────────────────────────────────────────────
eval "$(zoxide init zsh)"
eval "$(starship init zsh)"
eval "$(atuin init zsh)"
[ -f "$HOME/.config/frecli/hook.zsh" ] && source "$HOME/.config/frecli/hook.zsh"

# ── plugins (Fedora RPMs; syntax highlighting must load last) ────────────
source /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh
source /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh

# ── theme: BAT_THEME, fzf + highlight colors (stow package theme-*) ──────
[ -f "$HOME/.config/rice/theme.zsh" ] && source "$HOME/.config/rice/theme.zsh"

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

# ── gruvbox colors for CLI tools ─────────────────────────────────────────
export BAT_THEME="gruvbox-dark"
export FZF_DEFAULT_OPTS="\
  --height=50% --layout=reverse --border=rounded --info=inline-right \
  --prompt='❯ ' --pointer='▌' --marker='┃' \
  --color=bg+:#3c3836,bg:#1d2021,spinner:#8ec07c,hl:#83a598 \
  --color=fg:#bdae93,header:#83a598,info:#fabd2f,pointer:#fe8019 \
  --color=marker:#fe8019,fg+:#ebdbb2,prompt:#fabd2f,hl+:#83a598 \
  --color=border:#504945,label:#d5c4a1,query:#ebdbb2"
export FZF_CTRL_T_OPTS="--preview 'bat --color=always --style=numbers --line-range=:300 {} 2>/dev/null || eza -T -L2 --icons=always {}'"
export FZF_ALT_C_OPTS="--preview 'eza -T -L2 --icons=always --color=always {}'"
# eza reads ~/.config/eza/theme.yml (gruvbox) for its colors.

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
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE="fg=#665c54"
source /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh
source /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
ZSH_HIGHLIGHT_STYLES[command]='fg=#b8bb26'
ZSH_HIGHLIGHT_STYLES[builtin]='fg=#b8bb26'
ZSH_HIGHLIGHT_STYLES[alias]='fg=#b8bb26'
ZSH_HIGHLIGHT_STYLES[function]='fg=#b8bb26'
ZSH_HIGHLIGHT_STYLES[precommand]='fg=#8ec07c,underline'
ZSH_HIGHLIGHT_STYLES[unknown-token]='fg=#fb4934'
ZSH_HIGHLIGHT_STYLES[reserved-word]='fg=#fe8019'
ZSH_HIGHLIGHT_STYLES[path]='fg=#ebdbb2,underline'
ZSH_HIGHLIGHT_STYLES[single-quoted-argument]='fg=#fabd2f'
ZSH_HIGHLIGHT_STYLES[double-quoted-argument]='fg=#fabd2f'
ZSH_HIGHLIGHT_STYLES[single-hyphen-option]='fg=#83a598'
ZSH_HIGHLIGHT_STYLES[double-hyphen-option]='fg=#83a598'
ZSH_HIGHLIGHT_STYLES[comment]='fg=#928374'

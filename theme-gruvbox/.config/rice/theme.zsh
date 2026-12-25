# Theme: gruvbox dark (hard). Sourced at the end of ~/.zshrc.
export BAT_THEME="gruvbox-dark"
export FZF_DEFAULT_OPTS="$FZF_DEFAULT_OPTS \
  --color=bg+:#3c3836,bg:#1d2021,spinner:#8ec07c,hl:#83a598 \
  --color=fg:#bdae93,header:#83a598,info:#fabd2f,pointer:#fe8019 \
  --color=marker:#fe8019,fg+:#ebdbb2,prompt:#fabd2f,hl+:#83a598 \
  --color=border:#504945,label:#d5c4a1,query:#ebdbb2"
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE="fg=#665c54"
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

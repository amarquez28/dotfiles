# Theme: mono (black & white). Sourced at the end of ~/.zshrc.
export BAT_THEME="ansi"   # follows the terminal palette
export FZF_DEFAULT_OPTS="$FZF_DEFAULT_OPTS \
  --color=bg+:#1c1c1c,bg:#0a0a0a,spinner:#9e9e9e,hl:#f4f4f4 \
  --color=fg:#9e9e9e,header:#7a7a7a,info:#7a7a7a,pointer:#f4f4f4 \
  --color=marker:#f4f4f4,fg+:#f4f4f4,prompt:#f4f4f4,hl+:#ffffff \
  --color=border:#2e2e2e,label:#c4c4c4,query:#e2e2e2"
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE="fg=#555555"
ZSH_HIGHLIGHT_STYLES[command]='fg=#f4f4f4,bold'
ZSH_HIGHLIGHT_STYLES[builtin]='fg=#f4f4f4,bold'
ZSH_HIGHLIGHT_STYLES[alias]='fg=#f4f4f4,bold'
ZSH_HIGHLIGHT_STYLES[function]='fg=#f4f4f4,bold'
ZSH_HIGHLIGHT_STYLES[precommand]='fg=#c4c4c4,underline'
ZSH_HIGHLIGHT_STYLES[unknown-token]='fg=#c27070'
ZSH_HIGHLIGHT_STYLES[reserved-word]='fg=#c4c4c4,italic'
ZSH_HIGHLIGHT_STYLES[path]='fg=#e2e2e2,underline'
ZSH_HIGHLIGHT_STYLES[single-quoted-argument]='fg=#b0b0b0'
ZSH_HIGHLIGHT_STYLES[double-quoted-argument]='fg=#b0b0b0'
ZSH_HIGHLIGHT_STYLES[single-hyphen-option]='fg=#8a8a8a'
ZSH_HIGHLIGHT_STYLES[double-hyphen-option]='fg=#8a8a8a'
ZSH_HIGHLIGHT_STYLES[comment]='fg=#5c5c5c,italic'

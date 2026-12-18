# fzf: file picker with preview, open selected file in vim
fv() {
  find . -type f -not -path '*/.git/*' 2>/dev/null | fzf \
    --height=80% \
    --layout=reverse \
    --border \
    --preview 'sed -n "1,200p" -- {} 2>/dev/null' \
    --preview-window='right:60%:border-left:wrap' \
    --bind 'enter:become(vim -- {})'
}

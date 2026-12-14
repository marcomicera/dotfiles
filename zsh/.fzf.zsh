# Setup fzf
# ---------
# Auto-completion
# ---------------
_fzf_shell="$HOMEBREW_PREFIX/opt/fzf/shell"
[[ -o interactive && -r "$_fzf_shell/completion.zsh" ]] && source "$_fzf_shell/completion.zsh"

# Key bindings
# ------------
[[ ! -r "$_fzf_shell/key-bindings.zsh" ]] || source "$_fzf_shell/key-bindings.zsh"
unset _fzf_shell

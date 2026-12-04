export PATH="$PATH:/home/cloudwolf/.local/bin"

# ==========================================
# 1. CONFIGURAÇÕES GERAIS E HISTÓRICO
# ==========================================
HISTFILE=~/.zsh_history
HISTSIZE=10000
SAVEHIST=10000
setopt appendhistory
setopt HIST_IGNORE_DUPS

# ==========================================
# 2. AUTOCOMPLETE RÁPIDO
# ==========================================
autoload -Uz compinit
# O -C faz o autocomplete iniciar instantaneamente sem checar cache
compinit -C

# ==========================================
# 3. ATALHOS DE TECLADO (Kitty)
# ==========================================
bindkey -e # Modo padrão do Emacs no terminal

# Pular palavras com Ctrl+Setas
bindkey "^[[1;5C" forward-word
bindkey "^[[1;5D" backward-word

# Apagar palavra inteira com Ctrl+Backspace, mas parando em "/"
# (mantém o restante do path intacto ao invés de apagar tudo de uma vez)
backward-kill-path-segment() {
    local WORDCHARS=${WORDCHARS//\//}
    zle backward-kill-word
}
zle -N backward-kill-path-segment
bindkey "^H" backward-kill-path-segment

# ==========================================
# Busca no histórico com a Seta para Cima/Baixo
# ==========================================
# (Mapeamos duas versões de código de tecla para garantir compatibilidade total no Kitty)

# Seta para Cima (Busca para trás no histórico comandos que começam com o texto digitado)
bindkey "^[[A" history-beginning-search-backward
bindkey "^[OA" history-beginning-search-backward

# Seta para Baixo (Busca para frente)
bindkey "^[[B" history-beginning-search-forward
bindkey "^[OB" history-beginning-search-forward

# ==========================================
# 4. ALIASES (Seus + CachyOS)
# ==========================================
# Seus aliases
alias c="clear"
alias hx="helix"
alias zed="zeditor"
alias obsidian="$HOME/.local/share/obsidian-glass/obsidian"  # transparent shim (see obsidian-glass/app/main.js)


# Aliases úteis resgatados do CachyOS
alias rmpkg="sudo pacman -Rsn"
alias cleanch="sudo pacman -Scc"
alias fixpacman="sudo rm /var/lib/pacman/db.lck"
alias update="sudo pacman -Syu"
alias cleanup="sudo pacman -Rsn \$(pacman -Qtdq)"
alias jctl="journalctl -p 3 -xb"

# ==========================================
# 5. ZOXIDE
# ==========================================
eval "$(zoxide init zsh)"

# ==========================================
# 6. PLUGINS DE SINTAXE E SUGESTÃO
# ==========================================
# Estes são os plugins ultra rápidos carregados nativamente pelo pacman
if [ -f /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ]; then
    source /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
fi

if [ -f /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh ]; then
    source /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh
fi

# ==========================================
# 7. PROMPT
# ==========================================
# Read the kitty theme file and extract the exact hex code for the active tab
if [[ -f ~/.config/kitty/current-theme.conf ]]; then
    ACCENT_COLOR=$(awk '/^active_tab_background/ {print $2}' ~/.config/kitty/current-theme.conf)
    SECOND_COLOR=$(awk '/^color6/ {print $2}' ~/.config/kitty/current-theme.conf)
fi

# Apply the extracted color to the prompts (Double quotes are required here!)
PROMPT="%F{$ACCENT_COLOR}cloudwolf%f %F{$SECOND_COLOR}%~%f $ "
RPROMPT="%F{$ACCENT_COLOR}[%*]%f"

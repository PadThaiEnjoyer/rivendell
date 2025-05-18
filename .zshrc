#precmd() { print -rP "" }
PROMPT="%B☧%b %~ "

HISTFILE=~/.zsh_history
HISTSIZE=1000
SAVEHIST=1000
unsetopt beep

zstyle :compinstall filename "~/.zshrc"
autoload -Uz compinit && compinit
zstyle ":completion:*" list-colors ${(s.:.)LS_COLORS}

alias ls="ls -a --color=auto"
alias grep="grep --color=auto"
alias mc="cd ~/code/minecraftty && ./zig-out/bin/minecraftty"

bindkey "^[[H" beginning-of-line
bindkey "^[[F" end-of-line
bindkey "^[[3~" delete-char
bindkey "^[[1;5C" forward-word
bindkey "^[[1;5D" backward-word
bindkey "^H" backward-kill-word
bindkey "^[[3;5~" kill-word

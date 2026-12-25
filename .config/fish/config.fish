if status is-interactive
    set -g fish_greeting # hide the welcome message
    set -gx EDITOR helix
    set -gx BAT_THEME "Catppuccin Mocha"

    alias ls "eza --icons"
    alias ll "eza -la --icons --git"
    alias lt "eza --tree --level=2 --icons"
    alias cat bat

    alias ls "eza --icons=auto"
    alias ll "eza -la --icons=auto --git"
    alias lt "eza --tree --level=2 --icons=auto"

    abbr -a gs "git status"
    abbr -a reload "hyprctl reload"

    starship init fish | source
    zoxide init fish | source
end

# Environment

set -gx EDITOR nvim
set -gx MANPAGER "nvim +Man! +'set nocursorcolumn scrolloff=999'"
set -gx LESSHISTFILE -
set -gx SUDO_EDITOR nvim

set -q XDG_CACHE_HOME || set -gx XDG_CACHE_HOME "$HOME/.cache"
set -q XDG_CONFIG_HOME || set -gx XDG_CONFIG_HOME "$HOME/.config"
set -q XDG_DATA_HOME || set -gx XDG_DATA_HOME "$HOME/.local/share"
set -q XDG_STATE_HOME || set -gx XDG_STATE_HOME "$HOME/.local/state"


fish_add_path ~/.local/bin

# Interactive shell

if status is-interactive
    # Empty greeting
    set -g fish_greeting

    # fzf
    if type -q fd
        set -gx FZF_DEFAULT_COMMAND 'fd --hidden --strip-cwd-prefix --exclude ".git"'
    end

    if type -q fzf
        set -gx FZF_CTRL_R_OPTS '--layout=reverse'
        fzf --fish | source
    end

    # Prompt
    if type -q starship; and test "$TERM" != linux
        starship init fish | source
        enable_transience
    end
end

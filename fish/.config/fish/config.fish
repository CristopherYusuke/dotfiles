source /usr/share/cachyos-fish-config/cachyos-config.fish

# Greeting
# function fish_greeting
#     fastfetch
# end
#
fish_vi_key_bindings

# Input method: rely on XCompose (~/.XCompose) so dead keys work as expected
# (e.g. ' + c → ç). GTK reads ~/.XCompose by default; Qt needs the compose module.
set -gx QT_IM_MODULE compose


set -Ux SYSTEMD_EDITOR vim
set -Ux EDITOR vim

if test -f ~/.secrets.fish
    source ~/.secrets.fish
end

if status is-interactive
    # Input methods

    # Editor
    set -gx EDITOR nvim

    # Tools
    fzf --fish | source
    starship init fish | source
end

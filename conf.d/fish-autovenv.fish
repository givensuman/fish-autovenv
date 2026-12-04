function _fish_autovenv_uninstall --on-event fish-autovenv_uninstall
    functions --erase _fish_autovenv_find _fish_autovenv_auto
    set --erase --global _fish_autovenv_active
end

# Print the nearest .venv in the current directory or its parents
function _fish_autovenv_find
    set -l dir $PWD
    while true
        set -l venv (string trim --right --chars=/ -- $dir)/.venv
        if test -f $venv/bin/activate.fish
            echo $venv
            return 0
        end

        test $dir = /; and return 1
        set dir (path dirname -- $dir)
    end
end

# Automatically activate/deactivate Python virtual environments
function _fish_autovenv_auto --on-variable PWD
    if set -q autovenv_disable
        return 0
    end

    set -l venv (_fish_autovenv_find)

    if test -n "$venv"
        if test "$venv" != "$_fish_autovenv_active"; or not set -q VIRTUAL_ENV
            source $venv/bin/activate.fish
            set --global _fish_autovenv_active $venv
        end
    else if set -q _fish_autovenv_active
        # Only deactivate the environment that this plugin activated
        if functions -q deactivate; and test "$VIRTUAL_ENV" = "$_fish_autovenv_virtual_env"
            deactivate
        end
        set --erase --global _fish_autovenv_active
    end

    # Remember what activation set, to detect a manual switch later
    if set -q _fish_autovenv_active
        set --global _fish_autovenv_virtual_env $VIRTUAL_ENV
    else
        set --erase --global _fish_autovenv_virtual_env
    end

    return 0
end

# Activate for the directory the shell starts in
if status is-interactive
    _fish_autovenv_auto
end

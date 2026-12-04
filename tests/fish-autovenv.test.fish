set -g root (path resolve (status dirname)/..)
set -g tmp (mktemp -d)
set -gx TERM xterm
mkdir -p $tmp/bin $tmp/home $tmp/work

set -gx PATH $tmp/bin $PATH

# Run a script in a fresh interactive shell that has loaded the plugin
function run
    env HOME=$tmp/home root=$root tmp=$tmp fish --no-config --interactive -c "
        set -p fish_function_path \$root/functions
        cd \$tmp/work
        source \$root/conf.d/fish-autovenv.fish
        $argv" 2>&1
end

mkdir -p $tmp/work/project/.venv/bin $tmp/work/project/sub $tmp/work/outside
echo 'set -gx VIRTUAL_ENV (path dirname (path dirname (status filename)))
function deactivate; set -e VIRTUAL_ENV; functions -e deactivate; end' >$tmp/work/project/.venv/bin/activate.fish


@test "activates on entering a project" "$(run 'cd project; set -q VIRTUAL_ENV; and echo active')" = active
@test "stays active in a subdirectory" "$(run 'cd project; cd sub; set -q VIRTUAL_ENV; and echo active')" = active
@test "deactivates on leaving" "$(run 'cd project; cd ../outside; set -q VIRTUAL_ENV; or echo inactive')" = inactive
@test "activates when the shell starts inside a project" "$(env HOME=$tmp/home fish --no-config -i -c "cd $tmp/work/project/sub; source $root/conf.d/fish-autovenv.fish; set -q VIRTUAL_ENV; and echo active")" = active
@test "autovenv_disable turns it off" "$(run 'set -g autovenv_disable 1; cd project; set -q VIRTUAL_ENV; or echo inactive')" = inactive
@test "leaves manually activated environments alone" "$(run 'set -gx VIRTUAL_ENV /manual; function deactivate; echo called; end; cd outside; echo $VIRTUAL_ENV')" = /manual

@test "an update event leaves the plugin loaded" "$(run 'emit fish-autovenv_update; functions -q _fish_autovenv_auto; and echo yes')" = yes
@test "uninstall removes what the plugin defined" "$(run 'emit fish-autovenv_uninstall; for f in _fish_autovenv_auto _fish_autovenv_find; functions -q $f; and echo $f; end' | string join ' ')" = ""

command rm -rf -- $tmp

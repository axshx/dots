fish_add_path ~/.local/bin ~/.npm-global/bin
set -gx AGY_CLI_HIDE_ACCOUNT_INFO 1

set -gx EDITOR nvim
set -gx VISUAL nvim

function fish_greeting
    fastfetch
    canaryfetch
    echo (set_color brblack)"dots last committed "(git -C ~/dots log -1 --format=%cr)", run chezmoi re-add"(set_color normal)
    echo (set_color brblack)"journal last synced "(git -C ~/Documents/journal log -1 --format=%cr origin/main)", run jsync"(set_color normal)
end

# same look as the zsh prompt: [user@host] ~/full/path (branch)* %
function fish_prompt
    set -l git ''
    set -l branch (git symbolic-ref --short HEAD 2>/dev/null)
    if test -n "$branch"
        set -l dirty ''
        if test -n "$(git status -s 2>/dev/null)"
            set dirty '*'
        end
        set git " "(set_color magenta)"($branch)$dirty"
    end

    set -l symbol '%'
    if fish_is_root_user
        set symbol '#'
    end

    echo -n (set_color green)"[$USER@$hostname]" (set_color blue)(prompt_pwd --dir-length=0)$git (set_color yellow)$symbol(set_color normal)' '
end

alias kest /mnt/projects/kest/target/debug/kest

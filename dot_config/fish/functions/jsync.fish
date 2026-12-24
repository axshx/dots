function jsync
    set -l d ~/Documents/journal
    git -C $d add -A
    git -C $d diff --cached --quiet; or git -C $d commit -qm sync
    git -C $d pull --rebase; and git -C $d push
end

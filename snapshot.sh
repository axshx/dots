#!/usr/bin/env bash
# runs after `chezmoi re-add`: copies the non-home state into the repo, then shows what changed
set -euo pipefail

dots="$(cd "$(dirname "$0")" && pwd)"
sys="$dots/system"

etc_files=(
    /etc/systemd/zram-generator.conf
    /etc/modules-load.d/ntsync.conf
    /etc/mkinitcpio.conf.d/nvidia.conf
    /etc/security/faillock.conf
    /etc/pacman.conf
)

# unowned /etc files that are installer or machine specific, never tracked
etc_ignore='^/etc/(locale\.conf|vconsole\.conf|hostname|\.updated|machine-id|adjtime|ld\.so\.cache|\.pwd\.lock|passwd|group|shadow|gshadow|subuid|subgid|xml/catalog|fstab|mkinitcpio\.d/.*\.preset|X11/xorg\.conf\.d/00-keyboard\.conf|ssl/|ca-certificates/|pacman\.d/gnupg/|NetworkManager/system-connections/)'

mkdir -p "$sys"
pacman -Qqen > "$sys/packages.txt"
# exits 1 when there are no foreign packages
pacman -Qqem > "$sys/packages-aur.txt" || true
systemctl list-unit-files --state=enabled --no-legend --no-pager | awk '{print $1}' > "$sys/services.txt"
systemctl --user list-unit-files --state=enabled --no-legend --no-pager | awk '{print $1}' > "$sys/services-user.txt"

rm -rf "$dots/etc"
for f in "${etc_files[@]}"; do
    [ -e "$f" ] || continue
    install -Dm644 "$f" "$dots$f"
done

# zed rewrites its settings and keeps ssh hosts in them, so only a stripped copy goes in
sed -E '/^\s*\/\//d' ~/.config/zed/settings.json \
    | sed -zE 's/,(\s*[]}])/\1/g' \
    | jq 'del(.ssh_connections)' > "$dots/dot_config/zed/settings.json"

new_etc=$(
    {
        pacman -Qii | awk '/^MODIFIED/ {print $2}'
        find /etc -type f 2>/dev/null | pacman -Qoq - 2>&1 >/dev/null | sed -n 's/^error: No package owns //p'
    } | grep -vE "$etc_ignore" | grep -vxF -f <(printf '%s\n' "${etc_files[@]}") || true
)
if [ -n "$new_etc" ]; then
    echo "== /etc files you changed that aren't tracked (add to etc_files or etc_ignore) =="
    echo "$new_etc"
fi

new_config=$(chezmoi unmanaged ~/.config)
if [ -n "$new_config" ]; then
    echo "== untracked in ~/.config (chezmoi add it, or put it in .chezmoiignore) =="
    echo "$new_config"
fi

git -C "$dots" status --short

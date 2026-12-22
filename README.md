# dots

hyprland, rot (my quickshell config), kitty, nvim, fish, strata, zed

![screenshot](.github/screenshot.png)

managed with chezmoi. `system/` has package lists and enabled services, `etc/` has the few /etc files i changed. both get refreshed by `snapshot.sh` on every `chezmoi re-add`.

## usage

```sh
chezmoi re-add
chezmoi add ~/.config/thing
chezmoi forget ~/.config/thing
```

## install

```sh
sudo pacman -S --needed git base-devel github-cli chezmoi
git clone https://aur.archlinux.org/paru-bin.git /tmp/paru && (cd /tmp/paru && makepkg -si)
gh auth login
gh repo clone axshx/dots ~/dots
chezmoi init --source ~/dots

paru -S --needed - < ~/dots/system/packages.txt
paru -S --needed - < ~/dots/system/packages-aur.txt
chezmoi diff
chezmoi apply

sudo cp -r ~/dots/etc/. /etc/
sudo mkinitcpio -P
sudo systemctl enable $(cat ~/dots/system/services.txt)
systemctl --user enable $(cat ~/dots/system/services-user.txt)
```

## notes

- assumes the user is `me`
- zed settings are a stripped copy (no ssh hosts) and never applied, copy by hand
- rot's own state (launcher counts, notification history) lives in `~/.local/state/rot/`, untracked
- private fish stuff goes in `~/.config/fish/conf.d/local.fish`, which is ignored
- deleting a config folder doesn't untrack it, `chezmoi forget` it
- uninstall sunbird (discord mod, comes with its own discord): `curl -fsSL https://assets.sunbird.tools/plugins/install-discord.sh | sh -s -- --uninstall`, then `chezmoi forget ~/.local/share/discord-phoenix` and `rm -r ~/.local/share/discord-phoenix`
- temp: strata-bin pinned to 1.2.2 (`IgnorePkg` in `etc/pacman.conf`) since 1.3+ ignores `style.css`. unpin and move the sidebar to `overrides.toml` once https://github.com/lgse/strata/issues/3443 lands

# dotfiles

My dot files.

# Prerequisite

- Ubuntu >= 23.10

# Installation

> [!IMPORTANT]
> Be sure to copy `profile.nix.example` to `profile.nix` and fill in your personal info (Git etc.) before you run `setup`.

Simply run `setup`. Don't worry, it's idempotent. :tada::tada::tada:

> [!NOTE]
> The `setup` inherently invokes `build` & `home-manager switch` to make your dotfiles ready.
> For regular maintenance steps, see [Maintenance](#Maintenance).

## Optional Steps For Windows

- Replace Windows Terminal config file with `windows/windows-terminal/config.json`.
- Download and use [Nerd Fonts](https://www.nerdfonts.com/font-downloads).
- Move `windows/.wslconfig` into %UserProfile%.
- Move `windows/wsl.conf` into /etc inside WSL.
- Change the Windows Setting `Language for non-Unicode programs -> Change system locale...` to use Unicode UTF-8 support, or you may meet encoding issue.

## Other Scripts

There are some custom scripts specific to different situation(mostly install dependencies or softwares) under the `others` dir, they are not executed by default.

Run them standalone as you need.

## Templates

To turn a dotfile into a template, move it from `home/` to `template/` and keep the same relative path. This works for pkgsets too.

Use `{{git.name}}` for `git.name` in `profile.nix` and `{{HOME}}` for your home directory. Be sure to quote or escape values as needed.

# Maintenance

The maintenance is basically made up of two commands:
- `build`
- `home-manager switch`.

## Build Distribution & Take Effect

This is the main command you'd like to use for regular maintenance.

When you change your dotfiles (homefiles, package sets switches, profile.nix etc.), you need to run `build` to prepare files for home-manager. It also runs a `home-manager switch` for you.

## Manually Switch Snapshot

This is to make anything built to take effect or upgrade nix softwares based on the current nix channel state.

Typically you don't need to do a manual `home-manager switch` (the `build` command does it for you) unless you'd like to upgrade nix softwares without building anything.

## Package Set Management

As more and more packages were added to `home.nix`, the time of first installation becomes longer and longer.
To mitigate the issue, many packages were splitted outside `home.nix` into separated package sets.

The `pkgset` provides all functions to manage them.

- `pkgset list` lists selected and available package sets.
- `pkgset include <pkgset>` select the `<pkgset>`.
- `pkgset exclude <pkgset>` exclude the `<pkgset>` from selection.

After you've done the package sets selection, you need to run `build` to take effect.

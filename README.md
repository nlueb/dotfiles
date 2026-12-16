# Dotfiles

One flake manages my NixOS desktop and MacBook with Home Manager. Keep the
checkout at `~/dotfiles` on both machines. Home Manager links to that directory.

| Host | Flake output | System |
| --- | --- | --- |
| Desktop | `nixosConfigurations.nixos` | `x86_64-linux` |
| MacBook | `darwinConfigurations.macbook` | `aarch64-darwin` |

## Applying changes

These hosts include machine-specific settings. Review the desktop disk layout
and hardware configuration before using them on another machine.

On the desktop, run

```sh
sudo nixos-rebuild switch --flake ~/dotfiles#nixos
```

On the MacBook, run

```sh
sudo darwin-rebuild switch --flake ~/dotfiles#macbook
```

Open a new Zsh session after the first switch. The `nixrs` alias then runs
the appropriate command for that host. Add new Nix files and packaged
resources to Git before rebuilding so the flake can see them.

## Layout

- `flake.nix` pins inputs through `flake.lock` and wires up both systems.
- `hosts/<host>/default.nix` selects system modules and configures the machine.
- `hosts/<host>/home.nix` imports the shared Home Manager modules from
  `modules/default.nix` and selects host-specific features.
- `modules/<feature>/` keeps native files beside their Home Manager module
  (`default.nix`) and any system modules (`nixos.nix` or `darwin.nix`).
  Smaller features use a single Nix file.

## Live editing

The shared `link` helper wraps `mkOutOfStoreSymlink`. For example,
`~/.config/nvim` points to `~/dotfiles/modules/nvim/config`. Edit either
path and reload the application. Ghostty, Zellij, Starship, Niri and the
draw skill use the same mechanism. Home Manager generates the Zsh configuration
and loads `modules/git/functions.zsh` directly from the checkout.

Changes to Nix modules or scripts packaged by Nix require a rebuild.
Keep local SSH settings in `~/.ssh/config.local` and keys outside this repository.

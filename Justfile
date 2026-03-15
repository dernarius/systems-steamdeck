iso:
  nix build .#iso

push:
  nix build .#nixosConfigurations.steamdeck.config.system.build.toplevel
  nix store sign --key-file <(gpg --decrypt ~/.ssh/nix.gpg) -r ./result
  nixos-rebuild \
    switch \
    --target-host updater@steamdeck.local \
    --sudo \
    --flake .#steamdeck \

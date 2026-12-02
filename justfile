hostname := `hostname`

default:
    @just --list

lint:
    deadnix .
    @echo
    nix flake check -v

build:
    nixos-rebuild build --flake .#{{hostname}}

test:
    nixos-rebuild test --flake .#{{hostname}} --sudo

switch:
    nixos-rebuild switch --flake .#{{hostname}} --sudo

update:
    nix flake update

generate-hw:
    @echo "# $(date --utc)"
    @nixos-generate-config --show-hardware-config

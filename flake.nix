{
    description = "My NixOS configuration";

    inputs = {
        nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
        home-manager = {
            url = "github:nix-community/home-manager";
            inputs.nixpkgs.follows = "nixpkgs";
        };
    };

    outputs = { self, nixpkgs, home-manager, ... } @ inputs:
        let
            forAllSystems = nixpkgs.lib.genAttrs [ "x86_64-linux" "aarch64-linux" ];

            nixosConfigurations = import ./configs {
                inherit inputs;
                outputs = self;
            };
            overlays.default = import ./overlays;
            packages = forAllSystems (system:
                let pkgs = import nixpkgs { inherit system; };
                in import ./packages { inherit pkgs; }
            );
            devShells = forAllSystems (system:
                let pkgs = import nixpkgs { inherit system; };
                in {
                    default = pkgs.mkShell {
                        packages = with pkgs; [
                            just nixd deadnix
                        ];
                    };
                }
            );
        in
            { inherit nixosConfigurations overlays packages devShells; };
}

{ inputs, outputs }:
let
    nixpkgs = inputs.nixpkgs;
    home-manager = inputs.home-manager;

    getChildDirs = path:
        let content = builtins.readDir path;
        in builtins.attrNames
            (nixpkgs.lib.filterAttrs
                (name: type: type == "directory")
            content);
    hosts = getChildDirs ./hosts;
    sharedConfigs = nixpkgs.lib.genAttrs (getChildDirs ./shared) (shared:
        import ./shared/${shared}
    );
in
    (nixpkgs.lib.genAttrs hosts (hostName:
        nixpkgs.lib.nixosSystem {
            specialArgs = { inherit sharedConfigs; };
            modules = [
                home-manager.nixosModules.home-manager
                ({ config, ... }: {
                        system.stateVersion = "26.11";
                        nixpkgs.overlays = [ outputs.overlays.default ];
                        networking.hostName = hostName;

                        home-manager = {
                            useGlobalPkgs = true;
                            useUserPackages = true;
                            extraSpecialArgs = { inherit sharedConfigs; };
                            sharedModules = [
                                { home.stateVersion = config.system.stateVersion; }
                            ];
                        };
                    }
                )
                ./hosts/${hostName}
            ];
        }
    ))

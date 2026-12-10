{
  description = "My NixOS Config";

  inputs = {
    nixpkgs.url = "https://channels.nixos.org/nixos-unstable/nixexprs.tar.zst";

    flake-parts.url = "github:hercules-ci/flake-parts";

    home-manager.url = "github:nix-community/home-manager/master";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";

    nur = {
      url = "github:nix-community/NUR";
      inputs.flake-parts.follows = "flake-parts";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    plasma-manager = {
      url = "github:pjones/plasma-manager";
      inputs.home-manager.follows = "home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # other
    catpuppucin.url = "github:catppuccin/kitty";
    catpuppucin.flake = false;

    # my repos
    my-repos = {
      url = "path:./subflakes/my-repos";
      inputs.flake-parts.follows = "flake-parts";
    };
  };

  # NOTE: [Rate limiting]
  #
  # We sometimes get rate-limited by github when updating inputs e.g. testing.
  # To overcome this, either wait an hour, or run with a GH PAT i.e.
  #
  #   nix flake update [target] --option access-tokens "github.com=<token>"
  #   nix flake update --flake ./subflakes/my-repos <repo> --option access-tokens "github.com=<token>"

  outputs =
    {
      catpuppucin,
      home-manager,
      nixpkgs,
      nur,
      plasma-manager,
      self,
      ...
    }@inputs':
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs {
        inherit system;
        config = {
          allowUnfree = true;
        };
      };

      mkMyRepoPkg = name: inputs'.my-repos.outputs.inputs."${name}".packages."${system}".default;
    in
    {
      nixosConfigurations = {
        nixos = nixpkgs.lib.nixosSystem {
          inherit system;
          modules = [
            { nixpkgs.overlays = [ nur.overlays.default ]; }
            (
              { pkgs, ... }:
              let
                inputs = inputs' // {
                  inherit
                    pkgs
                    mkMyRepoPkg
                    system
                    ;
                };
              in
              {
                imports = [
                  (import ./configuration.nix { inherit inputs; })

                  home-manager.nixosModules.home-manager
                  ({
                    # backupFileExtension because switch started failing and
                    # logs suggested it.
                    home-manager.backupFileExtension = ".bak";
                    home-manager.useGlobalPkgs = true;
                    home-manager.useUserPackages = true;

                    # Put home-manager's overridden lib on inputs.
                    home-manager.users.tommy =
                      { config, lib, ... }:
                      let
                        hmInputs = inputs // {
                          inherit config;
                          hmLib = lib;
                        };
                      in
                      (import ./home-manager/home.nix { inputs = hmInputs; });

                    home-manager.sharedModules = [ plasma-manager.homeModules.plasma-manager ];
                  })
                ];
              }
            )
          ];
        };
      };
    };
}

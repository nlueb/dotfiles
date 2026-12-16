{
  description = "Nils' NixOS and macOS configurations";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";

    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-darwin = {
      url = "https://flakehub.com/f/nix-darwin/nix-darwin/0.1";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    determinate = {
      url = "https://flakehub.com/f/DeterminateSystems/determinate/3";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    neovim-nightly-overlay = {
      url = "github:nix-community/neovim-nightly-overlay";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Keep its own nixpkgs pin for cache.numtide.com.
    llm-agents.url = "github:numtide/llm-agents.nix";
  };

  outputs =
    inputs@{ nixpkgs, home-manager, ... }:
    let
      numtideCache = {
        extra-substituters = [ "https://cache.numtide.com" ];
        extra-trusted-public-keys = [
          "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
        ];
      };

      shared = {
        nixpkgs.overlays = [
          inputs.neovim-nightly-overlay.overlays.default
          (final: _prev: {
            inherit (inputs.llm-agents.packages.${final.stdenv.hostPlatform.system})
              antigravity-cli
              claude-code
              codex
              ;
          })
        ];

        programs.zsh.enable = true;
        programs.zsh.enableGlobalCompInit = false;
        home-manager.useGlobalPkgs = true;
        home-manager.useUserPackages = true;
      };
    in
    {
      nixosConfigurations.nixos = nixpkgs.lib.nixosSystem {
        modules = [
          inputs.disko.nixosModules.disko
          home-manager.nixosModules.home-manager
          shared
          {
            nix.registry.nixpkgs.flake = nixpkgs;
            nix.settings = numtideCache;
          }
          ./hosts/desktop
        ];
      };

      darwinConfigurations.macbook = inputs.nix-darwin.lib.darwinSystem {
        modules = [
          inputs.determinate.darwinModules.default
          home-manager.darwinModules.home-manager
          shared
          { determinateNix.customSettings = numtideCache; }
          ./hosts/macbook
        ];
      };

      formatter = nixpkgs.lib.genAttrs [
        "x86_64-linux"
        "aarch64-darwin"
      ] (system: nixpkgs.legacyPackages.${system}.nixfmt);
    };
}

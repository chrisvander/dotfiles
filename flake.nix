{
  description = "Reusable system and user configuration with my preferences.";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-26.05-darwin";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    nix-darwin.url = "github:nix-darwin/nix-darwin/nix-darwin-26.05";
    nix-darwin.inputs.nixpkgs.follows = "nixpkgs";
    nix-homebrew.url = "github:zhaofengli/nix-homebrew";
    home-manager.url = "github:nix-community/home-manager/master";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";
    helix.url = "github:helix-editor/helix";
    rex.url = "https://pkgs.superlogical.com/rex/nix/stable.tar.gz";
    rex.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs =
    inputs@{ nixpkgs, ... }:
    let
      dotfilesLib = import ./lib {
        inherit (inputs)
          home-manager
          nix-darwin
          nix-homebrew
          nixpkgs
          nixpkgs-unstable
          ;
      };

      homeManagerModules = {
        base = ./modules/home/base.nix;
        direnv = ./modules/home/direnv.nix;
        fish = ./modules/home/fish.nix;
        ghostty = ./modules/home/ghostty.nix;
        helix =
          { pkgs, ... }:
          {
            imports = [ ./modules/home/helix.nix ];
            programs.helix.package = inputs.helix.packages.${pkgs.stdenv.hostPlatform.system}.default;
          };
        kubernetes = ./modules/home/kubernetes.nix;
        mise = ./modules/home/mise.nix;
        podman = ./modules/home/podman.nix;
        rex.imports = [
          inputs.rex.homeManagerModules.default
          ./modules/home/rex.nix
        ];
        skills = ./modules/home/skills.nix;
      };

      languageModules = {
        astro = ./modules/languages/astro.nix;
        cpp = ./modules/languages/cpp.nix;
        csharp = ./modules/languages/csharp.nix;
        nix = ./modules/languages/nix.nix;
        python = ./modules/languages/python.nix;
        rust = ./modules/languages/rust.nix;
        typescript = ./modules/languages/typescript.nix;
      };

      darwinModules.homebrew = ./modules/darwin/homebrew.nix;

      exampleUser = {
        username = "example";
        homeDirectory = "/Users/example";
      };
      exampleVcs = {
        name = "Example User";
        email = "example@example.invalid";
      };
      exampleModules = builtins.attrValues homeManagerModules ++ builtins.attrValues languageModules;
    in
    {
      lib = dotfilesLib;
      inherit darwinModules homeManagerModules languageModules;

      checks.aarch64-darwin = {
        example =
          (dotfilesLib.mkDarwin {
            system = "aarch64-darwin";
            darwinStateVersion = 6;
            homeStateVersion = "26.05";
            user = exampleUser;
            vcs = exampleVcs;
            modules = exampleModules;
            darwinModules = [ darwinModules.homebrew ];
          }).system;
      };

      checks.aarch64-linux.example =
        (dotfilesLib.mkHome {
          system = "aarch64-linux";
          homeStateVersion = "26.05";
          user = {
            username = "example";
            homeDirectory = "/home/example";
          };
          vcs = exampleVcs;
          modules = [
            homeManagerModules.base
            homeManagerModules.fish
            homeManagerModules.helix
            homeManagerModules.rex
            languageModules.nix
          ];
        }).activationPackage;

      templates.darwin-host = {
        path = ./templates/darwin-host;
        description = "Local nix-darwin host using these dotfiles";
      };

      templates.linux-host = {
        path = ./templates/linux-host;
        description = "Home Manager configuration for a Linux host or Docker container";
      };
    };
}

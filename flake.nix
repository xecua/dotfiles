{
  description = "dotfiles";

  inputs = {
    # NixOSじゃなくてもLinuxはnixos-でいいらしい
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.05";
    nixpkgs-darwin.url = "github:nixos/nixpkgs/nixpkgs-26.05-darwin";
    nixpkgs-unstable.url = "github:nixos/nixpkgs/nixpkgs-unstable";

    flake-parts.url = "github:hercules-ci/flake-parts";

    home-manager = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    mcp-servers-nix.url = "github:natsukium/mcp-servers-nix";
    quien.url = "github:retlehs/quien/v0.12.0";
    elio.url = "github:elio-fm/elio/main";
    goda-mp.url = "github:airRnot1106/goda-mp.vim";
    zeta.url = "github:lentilus/zeta";
    mddog.url = "github:qu8n/mddog";

    file-search-skill = {
      url = "github:netresearch/file-search-skill";
      flake = false;
    };
    awesome-copilot = {
      url = "github:github/awesome-copilot";
      flake = false;
    };
    yomiyasu = {
      url = "github:nanaism/yomiyasu";
      flake = false;
    };
    gh = {
      url = "github:cli/cli";
      flake = false;
    };
    modern-web-guidance = {
      url = "github:GoogleChrome/modern-web-guidance";
      flake = false;
    };
  };

  outputs =
    inputs@{
      flake-parts,
      nixpkgs,
      home-manager,
      mcp-servers-nix,
      ...
    }:
    flake-parts.lib.mkFlake { inherit inputs; } {
      systems = [
        "x86_64-linux"
        "aarch64-darwin"
      ];

      perSystem =
        { inputs', ... }:
        let
          pkgs = inputs'.nixpkgs-unstable.legacyPackages;
        in
        {
          formatter = pkgs.nixfmt-tree;

          devShells.default = pkgs.mkShell {
            packages = with pkgs; [
              fish-lsp
              lua-language-server
              (luajit.withPackages (
                ls: with ls; [
                  luacheck
                ]
              ))
              taplo
              (stylua.override {
                features = [
                  "lua54"
                  "luajit"
                  "luau"
                  "lsp"
                ];
              })
              (python3.withPackages (
                ps: with ps; [
                  debugpy.override
                  { doCheck = false; }
                  pyyaml.override
                  { doCheck = false; }
                ]
              ))
            ];
          };
        };

      flake =
        let
          nixpkgsFor = {
            x86_64-linux = inputs.nixpkgs;
            aarch64-darwin = inputs.nixpkgs-darwin;
          };
          mkHomeManagerConfiguration =
            { system, homeModule }:
            let
              pkgs = import nixpkgsFor.${system} { inherit system; };
            in
            home-manager.lib.homeManagerConfiguration {
              inherit pkgs;
              modules = [
                mcp-servers-nix.homeManagerModules.default
                ./modules/agents
                homeModule
              ];
              extraSpecialArgs = {
                inherit inputs;
              };
            };
        in
        {
          homeConfigurations = {
            "xecua@melting-face" = mkHomeManagerConfiguration {
              system = "x86_64-linux";
              homeModule = ./gentoo-home.nix;
            };
            "xecua@smiling-face-with-halo" = mkHomeManagerConfiguration {
              system = "x86_64-linux";
              homeModule = ./gentoo-home.nix;
            };
            "xecua@apple" = mkHomeManagerConfiguration {
              system = "aarch64-darwin";
              homeModule = ./macos-home.nix;
            };
          };
        };
    };
}

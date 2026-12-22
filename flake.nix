{
  description = "Neovim configuration";

  inputs = {
    nixpkgs = {
      url = "https://channels.nixos.org/nixos-unstable/nixexprs.tar.zst";
    };
    atcode = {
      url = "git+https://tangled.org/did:plc:7skyopptekm4xj35paq3yaso?ref=main";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    atcode-nvim = {
      url = "git+https://tangled.org/did:plc:b7yw7qygewp5nvakcpb6jygn?ref=main";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.atcode.follows = "atcode";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      atcode,
      atcode-nvim,
      ...
    }:
    let
      forEachSystem = nixpkgs.lib.genAttrs nixpkgs.lib.systems.flakeExposed;
    in
    {
      packages = forEachSystem (
        system:
        let
          pkgs = import nixpkgs {
            inherit system;
            config.allowUnfree = true; # needed for vscode lsps etc.
          };

        in
        {
          nvim = pkgs.callPackage ./. {
            jdks = with pkgs; [
              jdk17
              jdk21
              jdk25
            ];
            vimPlugins = pkgs.vimPlugins // {
              atcode-nvim = atcode-nvim.packages.${system}.default;
            };
            atcode = atcode.packages.${system}.default;
          };

          default = self.packages.${system}.nvim;
        }
      );

      devShells = forEachSystem (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
        in
        {
          default = pkgs.mkShellnoCC {
            packages = [ self.packages.${system}.nvim ];
          };
        }
      );
    };
}

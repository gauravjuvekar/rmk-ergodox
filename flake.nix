{
  inputs = {
    utils.url = "github:numtide/flake-utils";
    naersk = {
      url = "github:nix-community/naersk";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    rmkit = {
      url = "github:haobogu/rmkit";
      flake = false;
    };
    nrfdfu = {
      url = "github:knurling-rs/nrfdfu-rs";
      flake = false;
    };
  };
  outputs =
    {
      nixpkgs,
      utils,
      ...
    }@inputs:
    utils.lib.eachDefaultSystem (
      system:
      let
        pkgs = nixpkgs.legacyPackages.${system};
        naersk = pkgs.callPackage inputs.naersk { };
      in
      {
        devShell = pkgs.mkShell {
          buildInputs = with pkgs; [
            cargo-make
            flip-link
            (naersk.buildPackage { src = inputs.nrfdfu; })
            (naersk.buildPackage { src = inputs.rmkit; })
          ];
        };
        formatter = pkgs.nixfmt-tree;
      }
    );
}

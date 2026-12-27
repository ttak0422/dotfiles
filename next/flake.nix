{
  description = "Next-generation workstation configuration";
  inputs = {
    nixpkgs.url = "https://channels.nixos.org/nixpkgs-26.11/nixexprs.tar.zst";
    darwin = {
      url = "github:nix-darwin/nix-darwin/nix-darwin-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    dotfiles-nvim = {
      url = "github:ttak0422/dotfiles-nvim";
      inputs.v3-track.follows = "track";
    };
    track = {
      url = "github:ttak0422/track";
      inputs.nixpkgs.follows = "dotfiles-nvim/v3-nixpkgs";
    };
    track-lab.url = "github:ttak0422/track-lab";
    nagi.follows = "dotfiles-nvim/v3-nagi";
    neru = {
      url = "github:y3owk1n/neru";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    yaskkserv2 = {
      url = "github:wachikun/yaskkserv2/08aabbc91a39c67ff2562b29f92c2a274bd0394b";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };
  outputs = inputs: {
    packages.aarch64-darwin =
      let
        editor = inputs.dotfiles-nvim;
        sdk = editor.inputs.v3-nixpkgs.legacyPackages.aarch64-darwin.dotnetCorePackages;
      in
      {
        azoo-key-skkserv =
          inputs.nixpkgs.legacyPackages.aarch64-darwin.callPackage ./packages/azoo-key-skkserv.nix
            { };
        # Use the editor's package set also on pins predating its shared SDK output.
        dotnet =
          editor.packages.aarch64-darwin."v3/dotnet" or (sdk.combinePackages [
            sdk.sdk_11_0
            sdk.sdk_10_0
          ]);
      };

    darwinConfigurations.macbook = import ./lib/mk-darwin.nix { inherit inputs; } {
      username = builtins.getEnv "DOTFILES_USERNAME";
      homeDirectory = builtins.getEnv "DOTFILES_HOME";
    };
  };
}

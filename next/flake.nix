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
      # Keep Komado usable with Track v1, which removed Agent Timeline.
      url = "github:ttak0422/dotfiles-nvim/ce9db04c2adf8ee37b44b29696018b3e1eeb2b88";
      inputs.v3-track.url = "github:ttak0422/track/v1";
    };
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
    packages.aarch64-darwin.azoo-key-skkserv =
      inputs.nixpkgs.legacyPackages.aarch64-darwin.callPackage ./packages/azoo-key-skkserv.nix { };

    darwinConfigurations.macbook = import ./lib/mk-darwin.nix { inherit inputs; } {
      username = builtins.getEnv "DOTFILES_USERNAME";
      homeDirectory = builtins.getEnv "DOTFILES_HOME";
    };
  };
}

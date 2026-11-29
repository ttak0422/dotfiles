# Evaluate the shared module and the actual Darwin host without building it:
# nix eval --impure --json --file tests/nvim-v3.nix
let
  flake = builtins.getFlake (toString ../.);
  system = "aarch64-darwin";
  packages = flake.inputs.dotfiles-nvim.packages.${system};
  module = import ../nix/modules/shared/nvim.nix {
    inputs'.dotfiles-nvim = { inherit packages; };
  };
  package = packages."v3/biz";
  host = flake.darwinConfigurations.darwin.config;
  hostPackages = host.environment.systemPackages;
  neovide = packages."v3/neovide-biz";
  neovideConfig = host.home-manager.users.${host.system.primaryUser}.xdg.configFile."neovide/config.toml".text;
in
assert map (p: p.drvPath) module.environment.systemPackages == [ package.drvPath ];
assert builtins.elem package.drvPath (map (p: p.drvPath) hostPackages);
assert neovideConfig == "frame = \"none\"\nneovim-bin = \"${neovide}/bin/nvim\"\n";
{
  inherit system;
  neovide = neovide.drvPath;
  package = package.drvPath;
}

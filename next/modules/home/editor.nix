{ inputs, pkgs, ... }:
let
  editors = inputs.dotfiles-nvim.packages.${pkgs.stdenv.hostPlatform.system};
  nvim = editors."v3/default";
  neovideNvim = editors."v3/neovide";
in
{
  # Language runtimes, LSPs and editor configuration belong to dotfiles-nvim.
  # Nix provides the app bundle without installing Homebrew's Neovim dependency.
  home.packages = [ nvim pkgs.neovide ];

  xdg.configFile."nagi/config.toml".text = ''
    frame = "none"

    [window_padding]
    top = 48
    bottom = 48
    right = 48
    left = 48

    [markdown]
    auto = true

    [pdf]
    cursor = false

    [scroll]
    duration = 0

    [cursor]
    smear = true
    duration = 0.12
    easing = "scroll"

    [effects.crt]
    enabled = false
    chroma = 0.25
  '';

  xdg.configFile."neovide/config.toml".text = ''
    frame = "none"
    neovim-bin = "${neovideNvim}/bin/nvim"
  '';
}

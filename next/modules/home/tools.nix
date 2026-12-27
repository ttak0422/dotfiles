{ pkgs, inputs, ... }:
let
  inherit (inputs.self.packages.${pkgs.stdenv.hostPlatform.system}) dotnet;
in
{
  home.packages = with pkgs; [
    bat # View files with syntax highlighting.
    eza # List directory contents with richer formatting.
    fd # Find files and directories by name.
    ripgrep # Search file contents with regular expressions.
    tokei # Count lines of code by language.
    sd # Find and replace text using regular expressions.
    nodejs # Node.js runtime, including npm and npx.
    dotnet # C#, F# and F# Interactive.
    htop # Monitor and manage running processes interactively.
  ];

  home.file.".npmrc".text = ''
    prefix = ''${HOME}/.npm-packages
  '';
  home.sessionPath = [ "$HOME/.npm-packages/bin" ];
  home.sessionVariables.DOTNET_ROOT = "${dotnet}/share/dotnet";
}

{ inputs, pkgs, ... }:
let
  inherit (inputs.yaskkserv2-service.packages.${pkgs.stdenv.hostPlatform.system}) yaskkserv2;
  dictionary = pkgs.runCommand "yaskkserv2-dictionary-utf8" { nativeBuildInputs = [ yaskkserv2 ]; } ''
    mkdir -p "$out"
    yaskkserv2_make_dictionary --utf8 --dictionary-filename="$out/dictionary.yaskkserv2" \
      ${inputs.skk-dev-dict}/SKK-JISYO.L
  '';
in
{
  imports = [ inputs.yaskkserv2-service.darwinModules.default ];
  services.yaskkserv2 = {
    enable = true;
    dictionary = "${dictionary}/dictionary.yaskkserv2";
    midashiUtf8 = true;
    googleSuggest = true;
  };
}

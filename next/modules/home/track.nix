{ inputs, pkgs, ... }:
let
  system = pkgs.stdenv.hostPlatform.system;
  core = inputs.track.packages.${system};
  lab = inputs.track-lab.packages.${system};
  tools = pkgs.buildEnv {
    name = "track-agent-tools";
    paths = [
      core.track-cli
      core.track-skills
      lab.track-lab
    ];
    pathsToLink = [
      "/bin"
      "/share/agent-skills"
    ];
  };
  # Link individual skills so each agent can keep its other installations.
  skillFiles = {
    source = "${tools}/share/agent-skills";
    recursive = true;
  };
in
{
  home.sessionPath = [ "${tools}/bin" ];
  home.file.".agents/skills" = skillFiles;
  home.file.".claude/skills" = skillFiles;
}

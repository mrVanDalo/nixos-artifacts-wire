{ pkgs }:
let
  # `writeShellApplication` adds the shebang and the strict mode, and it
  # runs shellcheck at build time.
  mkBackendScript =
    scriptName:
    pkgs.lib.getExe (
      pkgs.writeShellApplication {
        name = "wire-${scriptName}";
        runtimeInputs = [
          pkgs.coreutils
          pkgs.jq
        ];
        text = builtins.readFile ./artifact-directory.sh + builtins.readFile (./. + "/${scriptName}.sh");
      }
    );
in
{
  check = mkBackendScript "check";
  serialize = mkBackendScript "serialize";
}

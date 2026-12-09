# render artifacts.store -> deployment.keys
{ config, lib, ... }:
let
  inherit (config.artifacts.config.wire) storeDir machineName;

  wireArtifacts = lib.filter (artifact: artifact.backend == "wire") (
    lib.attrValues config.artifacts.store
  );

  # Must match `scripts/artifact-directory.sh`, which writes this layout.
  artifactDirectory =
    artifact:
    if artifact.shared then
      "${storeDir}/shared/${artifact.name}"
    else
      "${storeDir}/machines/${machineName}/${artifact.name}";

  mkKey =
    artifact: file:
    lib.nameValuePair "${artifact.name}-${file.name}" {
      name = baseNameOf file.path;
      destDir = dirOf file.path;
      user = file.owner;
      inherit (file) group;
      permissions = file.mode;
      # wire treats a string as the secret text itself, so a command reads
      # the file on the machine that runs wire.
      source = [
        "cat"
        "${artifactDirectory artifact}/${file.name}"
      ];
    };
in
{

  deployment.keys = lib.listToAttrs (
    lib.concatMap (artifact: map (mkKey artifact) (lib.attrValues artifact.files)) wireArtifacts
  );

}

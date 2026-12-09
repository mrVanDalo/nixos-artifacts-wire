{ lib, config, ... }:
{

  options.artifacts.config.wire = {
    storeDir = lib.mkOption {
      type = lib.types.str;
      default = "unsecure-secrets";
      example = "/home/alice/nixos-configuration/unsecure-secrets";
      description = ''
        Directory that stores the secrets as plain text files. The
        `artifacts` command writes the files, and wire reads them when it
        deploys the keys.

        The path is absolute or relative. A relative path resolves against
        the working directory of `artifacts` and of `wire`. Run both
        commands in the root of your flake; the default then points to
        `unsecure-secrets` next to your `flake.nix`.

        The files have no encryption.
      '';
    };
    machineName = lib.mkOption {
      type = lib.types.str;
      default = config.networking.hostName;
      defaultText = lib.literalExpression "config.networking.hostName";
      description = ''
        Machine identifier in the directory structure. Secrets of this
        machine are in `<storeDir>/machines/<machineName>/`.
      '';
    };
  };

}

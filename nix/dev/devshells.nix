{ inputs, ... }:
{

  imports = [ inputs.devshell.flakeModule ];

  perSystem =
    {
      pkgs,
      self',
      system,
      ...
    }:
    {

      # allow unfree packages
      _module.args.pkgs = import inputs.nixpkgs {
        inherit system;
        config.allowUnfree = true;
      };

      devshells.default = {

        packages = [
          # `artifacts` with the wire backend, to generate the example secrets
          self'.packages.default
        ];
      };
    };
}

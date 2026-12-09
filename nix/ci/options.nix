# Generate docs/modules/ROOT/pages/options-nixos.adoc from modules/config.nix
_: {
  perSystem =
    { pkgs, lib, ... }:
    let
      # Only the option declarations are needed, so the other NixOS options
      # that `modules/config.nix` reads stay undeclared.
      evaluation = lib.evalModules {
        modules = [
          ../../modules/config.nix
          { _module.check = false; }
        ];
      };

      optionsJson =
        (pkgs.nixosOptionsDoc { options = evaluation.options.artifacts; }).optionsJSON
        + "/share/doc/nixos/options.json";

      # The declarations point to store paths, which are no use to a reader.
      optionsJsonWithoutDeclarations =
        pkgs.runCommand "wire-options.json" { nativeBuildInputs = [ pkgs.gojq ]; }
          ''
            gojq 'del(.. | .declarations?)' ${optionsJson} > $out
          '';

      optionsAsciidoc =
        pkgs.runCommand "wire-options.adoc" { nativeBuildInputs = [ pkgs.nixos-render-docs ]; }
          ''
            nixos-render-docs -j $NIX_BUILD_CORES options asciidoc \
              --manpage-urls ${pkgs.path + "/doc/manpage-urls.json"} \
              --revision "" \
              ${optionsJsonWithoutDeclarations} \
              $out
          '';

      buildDocsOptions = pkgs.writeShellApplication {
        name = "build-docs-options";
        runtimeInputs = [ pkgs.coreutils ];
        text = ''
          install --mode=644 ${optionsAsciidoc} docs/modules/ROOT/pages/options-nixos.adoc
        '';
      };
    in
    {
      apps.build-docs-options = {
        type = "app";
        program = lib.getExe buildDocsOptions;
      };
    };
}

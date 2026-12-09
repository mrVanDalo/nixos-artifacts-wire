{
  description = "CI-only inputs (formatters, website renderers, ...).";

  inputs = {
    antora-flake.url = "github:mrvandalo/antora-flake";
    treefmt-nix.url = "github:numtide/treefmt-nix";
  };

  outputs = inputs: { inherit inputs; };
}

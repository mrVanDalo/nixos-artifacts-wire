{
  description = "wire implementation of nixos-artifacts";

  inputs = {
    flake-parts.url = "github:hercules-ci/flake-parts";
    nixos-artifacts.inputs.nixpkgs.follows = "nixpkgs";
    nixos-artifacts.url = "github:mrVanDalo/nixos-artifacts";
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    wire.inputs.nixpkgs.follows = "nixpkgs";
    wire.url = "github:forallsys/wire";
  };

  outputs =
    inputs@{ flake-parts, ... }:
    flake-parts.lib.mkFlake { inherit inputs; } {

      imports = [
        inputs.flake-parts.flakeModules.partitions
      ];

      systems = [
        "x86_64-linux"
        "aarch64-linux"
      ];

      # Outputs are only built when the named partition is loaded. Consumers
      # of this flake as a dependency will not see these inputs.
      partitionedAttrs.apps = "ci";
      partitionedAttrs.checks = "ci";
      partitionedAttrs.formatter = "ci";
      partitionedAttrs.devShells = "dev";
      partitionedAttrs.nixosConfigurations = "dev";
      partitionedAttrs.wire = "dev";

      # CI partition: lightweight inputs needed by CI runs (formatter checks,
      # website renderers, ...). Loaded by `nix flake check` / `nix fmt`.
      partitions.ci = {
        extraInputsFlake = ./nix/ci;
        module = {
          imports = [
            ./nix/ci/docs.nix
            ./nix/ci/formatter.nix
            ./nix/ci/options.nix
          ];
        };
      };

      # Dev partition: everything a human needs interactively. Loaded by
      # `nix develop`. Inherits CI inputs implicitly via partitionedAttrs.
      partitions.dev = {
        extraInputsFlake = ./nix/dev;
        module = {
          imports = [
            ./nix/dev/devshells.nix
            ./nix/dev/examples.nix
          ];
        };
      };

      perSystem =
        { pkgs, system, ... }:
        let
          scripts = import ./scripts { inherit pkgs; };
          wire-backend = inputs.nixos-artifacts.lib.mkBackend {
            inherit pkgs;
            name = "wire";
            nixos_check = scripts.check;
            nixos_serialize = scripts.serialize;
            shared_check = scripts.check;
            shared_serialize = scripts.serialize;
            # wire deploys keys to NixOS nodes only. `mkBackend` requires the
            # scripts; they reject the Home Manager context.
            home_enabled = false;
            home_check = scripts.check;
            home_serialize = scripts.serialize;
          };
        in
        {
          packages = {
            inherit wire-backend;
            default = inputs.nixos-artifacts.lib.mkArtifactCli {
              inherit system;
              backends = [ wire-backend ];
            };
          };
        };

      flake = {

        nixosModules.default = {
          imports = [
            inputs.wire.nixosModules.default
            ./modules
          ];
        };

        nixosModules.without-wire = {
          imports = [ ./modules ];
        };

      };
    };
}

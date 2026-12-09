# nixos-artifacts-wire

A [wire](https://wire.althaea.zone/) backend for
[nixos-artifacts](https://github.com/mrVanDalo/nixos-artifacts).

The `artifacts` command stores each generated secret as a plain text file in
your flake repository. A NixOS module maps each file to one
[wire key](https://wire.althaea.zone/guides/keys), and wire copies the file to
the machine.

> [!IMPORTANT]
> This project is in alpha. The options, the directory layout and the behavior
> can change at any time.

> [!WARNING]
> This backend does not encrypt. Each secret is a plain text file in
> `unsecure-secrets`. Do not publish this directory.

## Documentation

The full documentation is an [Antora](https://antora.org/) component in `docs`.
It is part of the
[nixos-artifacts documentation](https://mrvandalo.github.io/nixos-artifacts/).

```sh
nix run .#build-docs-options   # generate the options page from the NixOS module
nix run .#build-docs           # build the site to build/site
nix run .#serve-docs           # build the site and serve it at http://localhost:8000
```

## Directory layout

```
unsecure-secrets/
├── machines/
│   └── <machineName>/
│       └── <artifact>/
│           └── <file>
└── shared/
    └── <artifact>/
        └── <file>
```

An artifact with `shared = true` is in `shared`. All other artifacts are in
`machines`.

## Usage

```nix
{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    wire.url = "github:forallsys/wire";
    nixos-artifacts.url = "github:mrVanDalo/nixos-artifacts";
    nixos-artifacts-wire.url = "github:mrVanDalo/nixos-artifacts-wire";
    # Use one wire revision. Two revisions declare the `deployment` options twice.
    nixos-artifacts-wire.inputs.wire.follows = "wire";
  };

  outputs =
    inputs@{ self, nixpkgs, ... }:
    let
      system = "x86_64-linux";
    in
    {
      wire = inputs.wire.makeHive {
        inherit (self) nixosConfigurations;
        meta.nixpkgs = import nixpkgs { localSystem = system; };
        machine-one = { };
      };

      nixosConfigurations.machine-one = nixpkgs.lib.nixosSystem {
        modules = [
          inputs.nixos-artifacts.nixosModules.default
          inputs.nixos-artifacts-wire.nixosModules.default
          ./configuration.nix
          { artifacts.default.backend = "wire"; }
        ];
      };

      # `nix run` starts the artifacts command with the wire backend.
      packages.${system}.default = inputs.nixos-artifacts-wire.packages.${system}.default;
    };
}
```

1. Run `nix run` in the root of your flake to generate the secrets.
2. Run `wire apply switch` in the root of your flake to deploy the machines and
   their keys.

`nixosModules.default` includes the wire NixOS module. Use
`nixosModules.without-wire` when you import `wire.nixosModules.default`
yourself.

## Options

| Option                              | Default                      | Description                                             |
| ----------------------------------- | ---------------------------- | ------------------------------------------------------- |
| `artifacts.config.wire.storeDir`    | `"unsecure-secrets"`         | Absolute or relative path of the secret directory.      |
| `artifacts.config.wire.machineName` | `config.networking.hostName` | Directory name of the machine in `<storeDir>/machines`. |

A relative `storeDir` resolves against the working directory of `artifacts`
and of `wire`. Run both commands in the root of your flake.

## Key mapping

Each file of an artifact with the backend `wire` becomes the key
`deployment.keys."<artifact>-<file>"`.

| Artifact file option | wire key option    |
| -------------------- | ------------------ |
| `path`               | `destDir` + `name` |
| `owner`              | `user`             |
| `group`              | `group`            |
| `mode`               | `permissions`      |

The default `path` is in `/run/artifacts`, which does not persist across a
reboot. Run `wire apply keys` again after a reboot, or set `path` to a
persistent location.

## Limits

- Home Manager artifacts are not supported. wire deploys keys to NixOS machines
  only.
- wire names the helper unit of a key `<file name>-key.service`. Two keys with
  the same file name share one unit.

## How to test

This repository is also the test repository. It has an example hive with two
machines, `machine-one` and `machine-two`, in `nix/dev/examples.nix`. Each
machine has the artifact `service-password`. The two machines share the
artifact `cluster-token`.

Run all commands in the root of this repository. The directory
`unsecure-secrets` is in `.gitignore`.

1. Start the `artifacts` command with the wire backend:

   ```sh
   nix run
   ```

   Select each artifact and generate it.

2. Examine the files that the backend wrote:

   ```sh
   find unsecure-secrets -type f
   ```

   The result must be:

   ```
   unsecure-secrets/machines/machine-one/service-password/password
   unsecure-secrets/machines/machine-two/service-password/password
   unsecure-secrets/shared/cluster-token/token
   ```

3. Start `nix run` again. Each artifact must show that it exists, and the
   command must not generate it again.

4. Examine the keys that wire deploys to a machine:

   ```sh
   nix eval --json .#wire.nodes.machine-one.config.deployment._keys
   ```

   Each key has a `source` command that reads one file from step 2, for
   example `cat unsecure-secrets/shared/cluster-token/token`.

5. Run the formatter and the checks:

   ```sh
   nix fmt
   nix flake check
   ```

The example machines have no real target host. To test `wire apply`, set
`deployment.target.hosts` of a machine in `nix/dev/examples.nix` to a host that you
can reach with SSH.

## License

MIT

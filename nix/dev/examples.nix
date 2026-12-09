# Example hive: two machines with one artifact each and one shared artifact.
{ self, inputs, ... }:
let
  system = "x86_64-linux";

  mkMachine =
    machineName:
    inputs.nixpkgs.lib.nixosSystem {
      modules = [
        self.nixosModules.default
        inputs.nixos-artifacts.nixosModules.default
        (
          { pkgs, ... }:
          {
            networking.hostName = machineName;
            nixpkgs.hostPlatform = system;
            system.stateVersion = "25.05";
            boot.loader.grub.devices = [ "/dev/sda" ];
            fileSystems."/" = {
              device = "/dev/sda1";
              fsType = "ext4";
            };

            artifacts.default.backend = "wire";

            artifacts.store.service-password = {
              generator = pkgs.writers.writeBash "generate-service-password" ''
                ${pkgs.xkcdpass}/bin/xkcdpass --numwords 10 > "$out/password"
              '';
              files.password = { };
            };

            artifacts.store.cluster-token = {
              shared = true;
              generator = pkgs.writers.writeBash "generate-cluster-token" ''
                ${pkgs.openssl}/bin/openssl rand -hex 32 > "$out/token"
              '';
              files.token = {
                path = "/etc/cluster/token";
                mode = "0440";
                group = "wheel";
              };
            };
          }
        )
      ];
    };
in
{
  flake = {

    nixosConfigurations = {
      machine-one = mkMachine "machine-one";
      machine-two = mkMachine "machine-two";
    };

    wire = inputs.wire.makeHive {
      inherit (self) nixosConfigurations;
      meta.nixpkgs = import inputs.nixpkgs { localSystem = system; };
      machine-one = { };
      machine-two = { };
    };

  };
}

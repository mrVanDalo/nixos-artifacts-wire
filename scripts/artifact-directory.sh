# Resolve the directory that stores the files of the current artifact.
# Each backend script starts with this file and uses `artifact_directory`.
#
# Environment variables that the artifacts CLI provides:
#   targets           JSON file with the targets and their `artifacts.config.wire`
#   artifact          artifact name
#   artifact_context  "nixos" or "shared"

: "${targets:?targets is required}"
: "${artifact:?artifact is required}"
: "${artifact_context:?artifact_context is required}"

read_backend_option() {
  local option_name=$1
  jq --exit-status --raw-output --arg option_name "$option_name" \
    '.targets[0].config[$option_name]' "$targets" || {
    echo "wire backend: artifacts.config.wire.$option_name is not set. Import the NixOS module of nixos-artifacts-wire." >&2
    exit 2
  }
}

# A relative store directory resolves against the working directory, which
# is the flake root for the artifacts CLI and for wire.
store_directory=$(read_backend_option storeDir)

case "$artifact_context" in
  nixos)
    machine_name=$(read_backend_option machineName)
    artifact_directory="$store_directory/machines/$machine_name/$artifact"
    ;;
  shared)
    artifact_directory="$store_directory/shared/$artifact"
    ;;
  *)
    echo "wire backend: unsupported artifact context: $artifact_context" >&2
    exit 2
    ;;
esac

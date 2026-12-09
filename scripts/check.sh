# Exit 0 when the store directory has each file of the artifact.
# The artifacts CLI then skips the generator.
#
# Additional environment variable that the artifacts CLI provides:
#   inputs  directory with one metadata file for each file of the artifact

: "${inputs:?inputs is required}"

shopt -s nullglob

missing_file_count=0
for input_file in "$inputs"/*; do
  file_name=$(basename "$input_file")
  if [[ -f "$artifact_directory/$file_name" ]]; then
    echo " - ✅ $artifact/$file_name"
  else
    echo " - ❌ $artifact/$file_name"
    missing_file_count=$((missing_file_count + 1))
  fi
done

if ((missing_file_count > 0)); then
  exit 1
fi

echo "EXISTS"

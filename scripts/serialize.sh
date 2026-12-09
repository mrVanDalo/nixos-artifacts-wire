# Copy each generated file as plain text into the store directory.
#
# Additional environment variable that the artifacts CLI provides:
#   out  directory with the files that the generator created

: "${out:?out is required}"

shopt -s nullglob

mkdir --parents "$artifact_directory"

for generated_file in "$out"/*; do
  file_name=$(basename "$generated_file")
  install --mode=600 "$generated_file" "$artifact_directory/$file_name"
  echo " - 💾 $artifact/$file_name"
done

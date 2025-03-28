#!/bin/bash

# Generate hash for a file with a specific salt
# Usage: ./generate_hash.sh <input_file> <output_file> <salt>

if [ $# -ne 3 ]; then
  echo "Usage: $0 <input_file> <output_file> <salt>"
  exit 1
fi

INPUT_FILE="$1"
OUTPUT_FILE="$2"
SALT="$3"

if [ ! -f "$INPUT_FILE" ]; then
  echo "Error: Input file $INPUT_FILE does not exist"
  exit 1
fi

SHA256=$(shasum -a 256 "$INPUT_FILE" | cut -d ' ' -f 1)
CONCAT="${SHA256}${SALT}"
HASH=$(echo -n "$CONCAT" | shasum -a 256 | cut -d ' ' -f 1)

echo "Hash: $HASH"

mkdir -p "$(dirname "$OUTPUT_FILE")"

echo "$HASH" > "$OUTPUT_FILE"
echo "Hash written to $OUTPUT_FILE"
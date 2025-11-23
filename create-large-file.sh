#!/bin/bash

# Define the target size: 4 GB (4 * 1024 * 1024 * 1024 bytes)
TARGET_SIZE_MB=4096
OUTPUT_FILE="large_text_data.txt"

echo "Creating synthetic dataset ($TARGET_SIZE_MB MB). This may take a few minutes..."

# Use 'head' to read from /dev/urandom (random bytes) and pipe it to 'base64' 
# (to ensure it's text, not binary) before writing the target size using 'dd'.
# We multiply the block size by the desired MB to get the final size.
head -c $((TARGET_SIZE_MB * 1024 * 1024)) /dev/urandom | base64 > "$OUTPUT_FILE"

# Check the final file size
echo "Dataset creation complete."
echo "File size for $OUTPUT_FILE:"
du -h "$OUTPUT_FILE"

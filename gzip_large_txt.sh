
#!/bin/bash

# Compress .txt files having size >= 1 GiB
# Compatible with RHEL 9 / CentOS 9

set -Eeuo pipefail

# Directory to search (default: current directory)
TARGET_DIR="${1:-.}"

# 1 GiB = 1073741824 bytes
THRESHOLD_BYTES=$((1024 * 1024 * 1024))

# Validate target directory
if [[ ! -d "$TARGET_DIR" ]]; then
    echo "ERROR: Directory does not exist: $TARGET_DIR"
    exit 1
fi

echo "======================================"
echo "Starting TXT file compression"
echo "Target Directory: $TARGET_DIR"
echo "Minimum File Size: 1 GiB"
echo "======================================"

# Find all .txt files recursively
find "$TARGET_DIR" -type f -name '*.txt' -print0 |
while IFS= read -r -d '' file
do
    # Get file size in bytes
    if ! size=$(stat -c '%s' -- "$file"); then
        echo "ERROR: Cannot read file size: $file" >&2
        exit 1
    fi

    # Check whether file is at least 1 GiB
    if (( size >= THRESHOLD_BYTES )); then

        echo "Compressing: $file"
        echo "Original Size: $size bytes"

        # Compress the file
        if gzip -- "$file"; then
            echo "SUCCESS: $file.gz created"
        else
            echo "ERROR: Compression failed: $file" >&2
            exit 1
        fi

    else
        echo "SKIPPED: $file ($size bytes)"
    fi

done

echo "======================================"
echo "Compression process completed"
echo "======================================"

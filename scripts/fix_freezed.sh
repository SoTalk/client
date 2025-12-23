#!/bin/bash

# Script to fix freezed 3.x code generation issue
# This script formats the malformed mixin declarations in freezed files

echo "Fixing freezed generated files..."

# Find all .freezed.dart files and fix the mixin declarations
find lib -name "*.freezed.dart" -type f | while read file; do
  # Check if file contains the malformed pattern
  if grep -q "^mixin _\\\$" "$file"; then
    echo "Processing: $file"

    # Use perl to properly format the mixin getter declarations
    # Replace compact format with proper multi-line format
    perl -i -pe '
      if (/^mixin _\$/) {
        $_ .= <>;  # Read next line
        if (/^ \w/) {
          # Found malformed line, need to fix
          s/^ (\w+) get (\w+);/  $1 get $2;\n/g;
          s/@JsonKey\(([^)]+)\) (\w+) get (\w+);/  \@JsonKey($1)\n  $2 get $3;\n/g;
        }
      }
    ' "$file"
  fi
done

echo "Done fixing freezed files!"

#!/usr/bin/env bash
set -euo pipefail

echo "Formatting code with Prettier..."

CHECK_ONLY=false

for arg in "$@"; do
  case $arg in
    --check)
      CHECK_ONLY=true
      shift
      ;;
    *)
      # Unknown option
      ;;
  esac
done

PRETTIER="./node_modules/.bin/prettier"

if [ ! -x "$PRETTIER" ]; then
  echo "ERROR: prettier not installed. Run: npm install"
  exit 1
fi

GLOBS="**/*.{js,jsx,ts,tsx,json,md,yml,yaml}"

if [ "$CHECK_ONLY" = true ]; then
  echo "Checking formatting..."
  "$PRETTIER" --check "$GLOBS" --ignore-path .gitignore
else
  echo "Formatting files..."
  "$PRETTIER" --write "$GLOBS" --ignore-path .gitignore
fi

echo "Formatting complete!"


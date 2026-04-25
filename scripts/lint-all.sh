#!/usr/bin/env bash
set -euo pipefail

echo "Linting code with ESLint..."

FIX=false

for arg in "$@"; do
  case $arg in
    --fix)
      FIX=true
      shift
      ;;
    *)
      # Unknown option
      ;;
  esac
done

ESLINT="./node_modules/.bin/eslint"

if [ ! -x "$ESLINT" ]; then
  echo "ERROR: eslint not installed. Run: npm install"
  exit 1
fi

if [ "$FIX" = true ]; then
  echo "Running ESLint with auto-fix..."
  "$ESLINT" . --ext .js,.jsx,.ts,.tsx --fix
else
  echo "Running ESLint check..."
  "$ESLINT" . --ext .js,.jsx,.ts,.tsx
fi

echo "Linting complete!"


#!/usr/bin/env bash
set -euo pipefail

echo "Cleaning build artifacts..."

find . -type d -name "dist" -not -path "./node_modules/*" -exec rm -rf {} + 2>/dev/null || true
find . -type d -name "generated" -not -path "./node_modules/*" -exec rm -rf {} + 2>/dev/null || true

rm -rf .turbo 2>/dev/null || true
rm -rf .parcel-cache 2>/dev/null || true
rm -rf node_modules/.vite 2>/dev/null || true

echo "Clean completed!"


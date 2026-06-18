#!/bin/bash
set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
OUT="$SCRIPT_DIR/extract"

echo "编译中..."
swiftc "$SCRIPT_DIR/extract.swift" \
    -o "$OUT" \
    -framework Vision \
    -framework AppKit \
    -framework Foundation

echo "编译完成: $OUT"
echo ""
echo "用法:"
echo "  $OUT <图片文件夹> [输出文件]"
echo ""
echo "示例:"
echo "  $OUT ~/Pictures output.txt"

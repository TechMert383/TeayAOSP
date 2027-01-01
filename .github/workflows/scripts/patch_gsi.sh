#!/usr/bin/env bash
set -euo pipefail

IMG_PATH="$1"
DISPLAY_ID="$2"
MNT_DIR="/mnt/teay_a03s"

truncate -s +256M "$IMG_PATH"
e2fsck -fy "$IMG_PATH" || true
resize2fs "$IMG_PATH"

mkdir -p "$MNT_DIR"
mount -o loop,rw "$IMG_PATH" "$MNT_DIR"

for prop in "$MNT_DIR/system/build.prop" "$MNT_DIR/build.prop" "$MNT_DIR/product/etc/build.prop"; do
  if [ -f "$prop" ]; then
    {
      echo ""
      echo "# TeayAOSP a03s BgN"
      echo "ro.teayaosp.variant=a03s-BgN-with-vendor-product-system"
      echo "ro.build.display.id=$DISPLAY_ID"
      echo "ro.modversion=$DISPLAY_ID"
    } >> "$prop"
  fi
done

mkdir -p "$MNT_DIR/system/media/teayaosp"
[ -f assets/TeayOS.png ] && cp -f assets/TeayOS.png "$MNT_DIR/system/media/teayaosp/logo.png"
[ -f assets/wallpaper.png ] && cp -f assets/wallpaper.png "$MNT_DIR/system/media/teayaosp/wallpaper.png"

sync
umount "$MNT_DIR"
e2fsck -fy "$IMG_PATH" || true
resize2fs -M "$IMG_PATH" || true

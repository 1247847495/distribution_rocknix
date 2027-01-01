#!/bin/sh
mount -o remount,rw /flash || return 0
echo "S905X: SYSTEM image mounted" >> /flash/boot-stage.txt
{
  uname -a
  cat /proc/cmdline
  dmesg
} > /flash/kernel-initramfs.log 2>&1
if [ -r /sysroot/etc/os-release ]; then
  cp /sysroot/etc/os-release /flash/os-release.txt
fi
sync
mount -o remount,ro /flash

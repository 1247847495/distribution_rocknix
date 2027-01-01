#!/bin/sh
mount -o remount,rw /flash || return 0
echo "S905X: kernel and initramfs started" > /flash/boot-stage.txt
{
  uname -a
  cat /proc/cmdline
  dmesg
} > /flash/kernel-early.log 2>&1
sync
mount -o remount,ro /flash

# SPDX-License-Identifier: GPL-2.0-or-later
# Copyright (C) 2009-2016 Stephan Raue (stephan@openelec.tv)

PKG_NAME="xorg-launch-helper"
PKG_VERSION="4"
PKG_SHA256="cb3d050f77b219a9b98cbec325e6f9e246e15501e3255327ff470fedb4067ca2"
PKG_LICENSE="GPL-2"
PKG_SITE="https://github.com/sofar/xorg-launch-helper"
PKG_URL="https://github.com/ahkok/xorg-launch-helper/archive/refs/tags/v${PKG_VERSION}.tar.gz"
PKG_DEPENDS_TARGET="toolchain systemd"
PKG_LONGDESC="Xorg-launch-helper is a small utility that transforms the X server process (XOrg) into a daemon."
PKG_TOOLCHAIN="autotools"

pre_configure_target() {
  export LIBS="-lsystemd"
}

post_makeinstall_target() {
  # do not install systemd services
  rm -rf ${INSTALL}/usr/lib
  mkdir -p ${INSTALL}/usr/bin
  cp -P ${PKG_DIR}/scripts/xorg-launch ${INSTALL}/usr/bin
}

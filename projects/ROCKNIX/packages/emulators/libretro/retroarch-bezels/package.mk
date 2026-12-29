# SPDX-License-Identifier: GPL-2.0-or-later

PKG_NAME="retroarch-bezels"
PKG_VERSION="latest"
PKG_LICENSE="unknown"
PKG_SITE="https://github.com/AveyondFly/bezels"
PKG_DEPENDS_TARGET="retroarch"
PKG_LONGDESC="Resolution-specific bezel archives for RetroArch."
PKG_TOOLCHAIN="manual"

makeinstall_target() {
  local tag html release_json bezel_urls bezel_url

  # Resolve the latest release from the regular release pages instead of the
  # GitHub API: api.github.com is limited to 60 requests/hour per IP for
  # unauthenticated callers and CI runners regularly get HTTP 403 there.
  tag=$(curl -fsSL -o /dev/null -w '%{url_effective}' \
    https://github.com/AveyondFly/bezels/releases/latest 2>/dev/null | sed -n 's|.*/tag/||p') || tag=""

  bezel_urls=""
  if [ -n "${tag}" ]; then
    html=$(curl -fsSL --retry 3 "https://github.com/AveyondFly/bezels/releases/expanded_assets/${tag}" 2>/dev/null) || html=""
    bezel_urls=$(grep -o 'href="/AveyondFly/bezels/releases/download/[^"]*/bezels_[^"]*\.zip"' <<< "${html}" | \
      sed 's|^href="||; s|"$||; s|^|https://github.com|' | sort -u)
  fi

  if [ -z "${bezel_urls}" ]; then
    # Fallback: GitHub API (honour GITHUB_TOKEN when provided to avoid 403)
    release_json=$(curl -fsSL --retry 3 ${GITHUB_TOKEN:+-H "Authorization: Bearer ${GITHUB_TOKEN}"} \
      https://api.github.com/repos/AveyondFly/bezels/releases/latest) || \
      die "${PKG_NAME}: could not fetch the latest bezel release"
    bezel_urls=$(sed -n 's|.*"browser_download_url": "\(https://github\.com/AveyondFly/bezels/releases/download/[^"/]*/bezels_[^"/]*\.zip\)".*|\1|p' <<< "${release_json}")
  fi

  [ -n "${bezel_urls}" ] || die "${PKG_NAME}: no bezel ZIPs in the latest release"

  mkdir -p "${INSTALL}/usr/share/misc"
  while IFS= read -r bezel_url; do
    curl -fsSL --retry 3 -o "${INSTALL}/usr/share/misc/${bezel_url##*/}" "${bezel_url}" || \
      die "${PKG_NAME}: could not download ${bezel_url}"
  done <<< "${bezel_urls}"
}

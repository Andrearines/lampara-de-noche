# Maintainer: Steven
pkgname=lampara-de-noche-bin
pkgver=1.0.0
pkgrel=1
pkgdesc="Aplicación Lámpara de Noche para escritorio construida con Flutter"
arch=('x86_64')
url="https://github.com"
license=('unknown')
depends=('gtk3' 'glib2')
provides=('lampara-de-noche')
conflicts=('lampara-de-noche')

package() {
  local _root="${startdir}"

  # Instalar bundle de Flutter en /usr/lib/lampara-de-noche
  install -d "${pkgdir}/usr/lib/lampara-de-noche"
  cp -r "${_root}/build/linux/x64/release/bundle/"* "${pkgdir}/usr/lib/lampara-de-noche/"

  # Instalar ejecutable wrapper en /usr/bin
  install -Dm755 "${_root}/lampara-de-noche.sh" "${pkgdir}/usr/bin/lampara-de-noche"

  # Instalar archivo .desktop
  install -Dm644 "${_root}/lampara-de-noche.desktop" "${pkgdir}/usr/share/applications/lampara-de-noche.desktop"

  # Instalar iconos en resoluciones estándar
  for size in 16 32 48 64 128 256 512; do
    install -d "${pkgdir}/usr/share/icons/hicolor/${size}x${size}/apps"
    magick "${_root}/logo.png" -resize "${size}x${size}" "${pkgdir}/usr/share/icons/hicolor/${size}x${size}/apps/lampara-de-noche.png"
  done
}

#!/bin/bash
# Crea el .rpm con los mismos archivos que el .deb.
# Requiere rpmbuild. Ejecutar antes: flutter build linux --release && ./generate_deb_app.sh
set -e
umask 022

APP_NAME="chatanalyzer"
VERSION="$(sed -n 's/^version: *\([^+ ]*\).*/\1/p' pubspec.yaml)"
SOURCE="$PWD/${APP_NAME}_${VERSION}_amd64/usr"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

[ -d "$SOURCE" ] || { echo "Falta $SOURCE: ejecuta ./generate_deb_app.sh" >&2; exit 1; }

# AutoReqProv: no. La detección automática pediría Java (libjvm.so) por una librería
# que la app no carga en Linux, y ofrecería al sistema las librerías privadas.
# Las dependencias se piden por librería porque el nombre del paquete cambia entre
# Fedora y openSUSE.
cat >"$WORK/app.spec" <<EOF
Name: $APP_NAME
Version: $VERSION
Release: 1
Summary: Analizador de chats exportados de WhatsApp
License: GPL-3.0
URL: https://github.com/xeland314/chat_analyzer_ui
AutoReqProv: no
Requires: /bin/bash
Requires: libc.so.6(GLIBC_2.34)(64bit)
Requires: libstdc++.so.6()(64bit)
Requires: libgtk-3.so.0()(64bit)
Requires: libepoxy.so.0()(64bit)
Requires: libEGL.so.1()(64bit)
Requires: libGLESv2.so.2()(64bit)
Requires: libfontconfig.so.1()(64bit)
Requires: xdg-desktop-portal
Recommends: zenity

%description
Muestra estadísticas de participación, horarios, sentimiento y emojis.
Incluye un modo de compatibilidad para hardware antiguo (llvmpipe).

%install
mkdir -p %{buildroot}
cp -a "$SOURCE" %{buildroot}/usr

%files
%defattr(-,root,root,-)
/usr/bin/$APP_NAME
/usr/lib/$APP_NAME
/usr/share/applications/*.desktop
/usr/share/icons/hicolor/*/apps/*.png
EOF

rpmbuild -bb --quiet --target x86_64 \
  --define "_topdir $WORK" --define "_rpmdir $PWD" --define "_build_name_fmt %%{NAME}-%%{VERSION}-%%{RELEASE}.%%{ARCH}.rpm" \
  --define "debug_package %{nil}" --define "__os_install_post %{nil}" --define "_build_id_links none" \
  "$WORK/app.spec"
echo "¡Hecho! Archivo $APP_NAME-$VERSION-1.x86_64.rpm creado."

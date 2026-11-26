Name:       rustviewer
%{!?rustviewer_version:%global rustviewer_version 1.0.0}
Version:    %{rustviewer_version}
Release:    0
Summary:    RustViewer remote desktop client
License:    AGPL-3.0-only
Vendor:     RustViewer
Requires:   gtk3 libxcb1 libXfixes3 alsa-utils libXtst6 libva2 gstreamer-plugins-base gstreamer-plugin-pipewire
Recommends: libayatana-appindicator3-1 xdotool
Provides:   libdesktop_drop_plugin.so()(64bit), libdesktop_multi_window_plugin.so()(64bit), libfile_selector_linux_plugin.so()(64bit), libflutter_custom_cursor_plugin.so()(64bit), libflutter_linux_gtk.so()(64bit), libscreen_retriever_plugin.so()(64bit), libtray_manager_plugin.so()(64bit), liburl_launcher_linux_plugin.so()(64bit), libwindow_manager_plugin.so()(64bit), libwindow_size_plugin.so()(64bit), libtexture_rgba_renderer_plugin.so()(64bit)

# https://docs.fedoraproject.org/en-US/packaging-guidelines/Scriptlets/

%description
RustViewer provides remote desktop sessions and file transfer.

%prep
# we have no source, so nothing here

%build
# we have no source, so nothing here

# %global __python %{__python3}

%install

mkdir -p "%{buildroot}/usr/share/rustviewer" && cp -a "${HBB}/flutter/build/linux/x64/release/bundle/." "%{buildroot}/usr/share/rustviewer/"
mkdir -p "%{buildroot}/usr/bin"
install -Dm 644 $HBB/res/rustviewer.service -t "%{buildroot}/usr/share/rustviewer/files"
install -Dm 644 $HBB/res/rustviewer.desktop -t "%{buildroot}/usr/share/rustviewer/files"
install -Dm 644 $HBB/res/rustviewer-link.desktop -t "%{buildroot}/usr/share/rustviewer/files"
install -Dm 644 $HBB/res/128x128@2x.png "%{buildroot}/usr/share/icons/hicolor/256x256/apps/rustviewer.png"
install -Dm 644 $HBB/res/scalable.svg "%{buildroot}/usr/share/icons/hicolor/scalable/apps/rustviewer.svg"

%files
/usr/share/rustviewer/*
/usr/share/rustviewer/files/rustviewer.service
/usr/share/icons/hicolor/256x256/apps/rustviewer.png
/usr/share/icons/hicolor/scalable/apps/rustviewer.svg
/usr/share/rustviewer/files/rustviewer.desktop
/usr/share/rustviewer/files/rustviewer-link.desktop

%changelog
# let's skip this for now

%pre
# can do something for centos7
case "$1" in
  1)
    # for install
  ;;
  2)
    # for upgrade
    systemctl stop rustviewer || true
  ;;
esac

%post
cp /usr/share/rustviewer/files/rustviewer.service /etc/systemd/system/rustviewer.service
cp /usr/share/rustviewer/files/rustviewer.desktop /usr/share/applications/
cp /usr/share/rustviewer/files/rustviewer-link.desktop /usr/share/applications/
ln -sf /usr/share/rustviewer/rustviewer /usr/bin/rustviewer
systemctl daemon-reload
systemctl enable rustviewer
systemctl start rustviewer
update-desktop-database

%preun
case "$1" in
  0)
    # for uninstall
    systemctl stop rustviewer || true
    systemctl disable rustviewer || true
    rm /etc/systemd/system/rustviewer.service || true
  ;;
  1)
    # for upgrade
  ;;
esac

%postun
case "$1" in
  0)
    # for uninstall
    rm /usr/bin/rustviewer || true
    rmdir /usr/lib/rustviewer || true
    rmdir /usr/local/rustviewer || true
    rmdir /usr/share/rustviewer || true
    rm /usr/share/applications/rustviewer.desktop || true
    rm /usr/share/applications/rustviewer-link.desktop || true
    update-desktop-database
  ;;
  1)
    # for upgrade
    rmdir /usr/lib/rustviewer || true
    rmdir /usr/local/rustviewer || true
  ;;
esac

%global debug_package %{nil}
%global __os_install_post %{nil}
%global _build_id_links none
%global __provides_exclude_from ^/usr/lib/larks/.*\\.so$
# larks-settings resolves this bundled private runtime through $ORIGIN/lib.

Name:           larks
Version:        %{larks_version}
Release:        %{larks_release}
Summary:        Flutter-native Wayland compositor and desktop shell
License:        GPL-3.0-or-later AND CC-BY-SA-4.0 AND GPL-3.0-only AND OFL-1.1
URL:            https://github.com/Reixo0/larks
ExclusiveArch:  x86_64

Requires:       bash
Requires:       coreutils
Requires:       git
Requires:       dbus
Requires:       polkit
Requires:       larks-flutter-engine = 1:%{version}-%{release}
Requires:       glibc >= %{glibc_baseline}
Requires:       libEGL.so.1()(64bit)
Requires:       libpam.so.0()(64bit)
Requires:       libpulse.so.0()(64bit)
Requires:       rtkit
Requires:       xkeyboard-config
Requires:       xorg-x11-server-Xwayland
Requires:       xdg-desktop-portal
Requires:       xdg-desktop-portal-gtk
Requires:       xdg-desktop-portal-wlr
Requires:       zenity
Recommends:     google-noto-sans-cjk-vf-fonts
Recommends:     libddcutil.so.5()(64bit)
Recommends:     pipewire-pulseaudio
Recommends:     power-profiles-daemon
Recommends:     upower
Suggests:       ddcutil
Suggests:       gdm
Suggests:       iwd
Suggests:       NetworkManager
Suggests:       ModemManager
Suggests:       larks-plugin-manager = %{version}-%{release}
Conflicts:      larks-git
Requires(post): systemd
Requires(preun): systemd
Requires(postun): systemd

%description
Larks owns the Wayland desktop scene, shell, motion, and composition using
Flutter as part of the compositor foundation.

%package -n larks-flutter-engine
Epoch:          1
Summary:        Pinned Flutter Engine runtime for Larks
License:        BSD-3-Clause
Requires:       fontconfig
Requires:       glibc >= %{glibc_baseline}
Provides:       larks-flutter-engine-abi = %{flutter_engine_abi}
Conflicts:      larks-flutter-engine-git

%description -n larks-flutter-engine
Source-built Flutter Engine generation coupled to Larks's embedder ABI.

%package -n larks-plugin-manager
Summary:        Plugin development and composition tools for Larks
License:        GPL-3.0-or-later
Requires:       larks = %{version}-%{release}
Requires:       git

%description -n larks-plugin-manager
Installs the Plugin Manager app, its backend, and Larks's compiler kit.
A compatible Dart SDK must be available in PATH before compiling plugins.

%prep

%build

%install
install -d -m 0755 %{buildroot}
cp -a -- %{larks_payload}/. %{buildroot}/
cp -a -- %{engine_payload}/. %{buildroot}/
cp -a -- %{plugin_manager_payload}/. %{buildroot}/

%check
test -x %{buildroot}/usr/bin/larksd
test -x %{buildroot}/usr/bin/larksctl
test -x %{buildroot}/usr/bin/larks-portal
test -x %{buildroot}/usr/bin/larks-session
test -x %{buildroot}/usr/bin/larks-settings
test -x %{buildroot}/usr/bin/larks-plugin-manager
test -x %{buildroot}/usr/bin/larks-plugins
test -f %{buildroot}/usr/bin/larks-plugins.installation.json
test -f %{buildroot}/usr/lib/larks/plugin-build-kit/kit.json
test -f %{buildroot}/usr/lib/larks/flutter/lib/libapp.so
test -f %{buildroot}/usr/lib/larks/flutter/lib/libflutter_engine.so
test -f %{buildroot}/usr/lib/larks/settings/lib/libflutter_engine.so

%post
if [ $1 -eq 1 ] && [ -x /usr/lib/systemd/systemd-update-helper ]; then
    /usr/lib/systemd/systemd-update-helper \
        install-user-units larks-session.target larks-portal.service || :
fi

%preun
if [ $1 -eq 0 ] && [ -x /usr/lib/systemd/systemd-update-helper ]; then
    /usr/lib/systemd/systemd-update-helper \
        remove-user-units larks-session.target larks-portal.service || :
fi

%postun
if [ $1 -ge 1 ] && [ -x /usr/lib/systemd/systemd-update-helper ]; then
    /usr/lib/systemd/systemd-update-helper \
        mark-reload-user-units larks-session.target larks-portal.service || :
fi

%files
%config(noreplace) /etc/larks/outputs.conf
%config(noreplace) /etc/larks/session.conf
%config(noreplace) /etc/xdg/xdg-desktop-portal-wlr/Larks
/usr/bin/larks-session
/usr/bin/larks-settings
/usr/bin/larks-portal
/usr/bin/larksctl
/usr/bin/larksd
/usr/lib/larks/flutter/data/flutter_assets
/usr/lib/larks/flutter/lib/libapp.so
/usr/lib/larks/settings
/usr/bin/larks-polkit-agent
/usr/lib/larks/polkit
/usr/lib/systemd/user/larks-polkit-agent.service
/usr/lib/larks/flutter/.larks-ui-source.json
/usr/lib/elogind/system-sleep/larks-suspend-mode
/usr/lib/systemd/system-sleep/larks-suspend-mode
/usr/lib/systemd/user/larks-session.target
/usr/lib/systemd/user/larks-portal.service
/usr/share/dbus-1/services/org.freedesktop.impl.portal.desktop.larks.service
/usr/share/doc/larks
%license /usr/share/licenses/larks/*
/usr/share/man/man1/larks-session.1.gz
/usr/share/man/man1/larks-portal.1.gz
/usr/share/man/man1/larksctl.1.gz
/usr/share/man/man1/larksd.1.gz
/usr/share/wayland-sessions/larks.desktop
/usr/share/applications/dev.larks.Settings.desktop
/usr/share/applications/dev.larks.Welcome.desktop
/usr/share/xdg-desktop-portal/larks-portals.conf
/usr/share/xdg-desktop-portal/portals/larks.portal
%{?runtime_version_path:%{runtime_version_path}}

%files -n larks-flutter-engine
/usr/lib/larks/flutter/data/icudtl.dat
/usr/lib/larks/flutter/lib/libflutter_engine.so
/usr/share/larks/flutter-engine
/usr/share/doc/larks-flutter-engine
%license /usr/share/licenses/larks-flutter-engine/*

%files -n larks-plugin-manager
/usr/bin/larks-plugin-manager
/usr/bin/larks-plugins
/usr/bin/larks-plugins.installation.json
/usr/lib/larks/plugin-manager
/usr/lib/larks/plugin-build-kit
/usr/share/applications/dev.larks.PluginManager.desktop
/usr/share/doc/larks-plugin-manager
%license /usr/share/licenses/larks-plugin-manager/*

%changelog
* Wed Aug 12 2026 Doctor Logix <doctor.logix@gmail.com> - %{version}-%{release}
- Add the native Fedora package adapter.

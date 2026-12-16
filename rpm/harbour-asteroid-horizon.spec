# xz, not zstd: rpm on SailfishOS 3.4 can not unpack zstd payloads
%define _binary_payload w6.xzdio

# The Jolla Store build: mb2 build -- --with store. No brightness control (the store refuses
# org.nemomobile.systemsettings), so store/Brightness.qml replaces qml/pages/Brightness.qml.
%bcond_with store

Name:       harbour-asteroid-horizon
Summary:    Horizon, a level and angle meter
Version:    1.4.0
Release:    1
License:    GPLv3+
URL:        https://github.com/moWerk/asteroid-horizon
Source0:    %{name}-%{version}.tar.bz2
BuildArch:  noarch
Requires:   sailfishsilica-qt5 >= 0.10.9
Requires:   libsailfishapp-launcher
Requires:   libkeepalive
%if %{without store}
Requires:   nemo-qml-plugin-systemsettings
%endif
Requires:   qt5-qtdeclarative-import-sensors
Requires:   qt5-qtdeclarative-import-multimedia
BuildRequires:  pkgconfig(Qt5Core)
BuildRequires:  pkgconfig(Qt5Qml)
BuildRequires:  pkgconfig(Qt5Quick)
BuildRequires:  desktop-file-utils

%description
Horizon is a precision level and angle meter: two axes from the
accelerometer, each can be locked. Held upright, it shows the
horizon over the back camera's picture. Ported from AsteroidOS.

%prep
%setup -q -n %{name}-%{version}

%build
%qmake5
%make_build

%install
%qmake5_install
desktop-file-install --delete-original \
    --dir %{buildroot}%{_datadir}/applications \
    %{buildroot}%{_datadir}/applications/*.desktop
%if %{with store}
install -m 644 store/Brightness.qml %{buildroot}%{_datadir}/%{name}/qml/pages/Brightness.qml
%endif

%files
%defattr(-,root,root,-)
%{_datadir}/%{name}
%{_datadir}/applications/%{name}.desktop
%{_datadir}/icons/hicolor/*/apps/%{name}.png

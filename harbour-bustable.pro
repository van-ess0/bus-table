# Sailfish OS build. Android and iOS build from app/CMakeLists.txt instead.
TARGET = harbour-bustable
TEMPLATE = app

QT += quick qml network

# Not CONFIG += sailfishapp: it expects qml/ next to this file and would not
# install core/ and drivers/ in the same relative places.
CONFIG += link_pkgconfig c++11
PKGCONFIG += sailfishapp
INCLUDEPATH += /usr/include/sailfishapp

SOURCES += sailfish/src/main.cpp
HEADERS += shared/netguard.h
INCLUDEPATH += shared

# The spec is the one place the Sailfish version is written.
APP_VERSION = $$system(sed -n \'s/^Version: *//p\' $$shell_quote($$PWD/rpm/harbour-bustable.spec))
DEFINES += APP_VERSION=\\\"$$APP_VERSION\\\"

SHARE = /usr/share/$$TARGET

target.path = /usr/bin

ui.files = sailfish/qml
ui.path = $$SHARE/sailfish

core.files = core
core.path = $$SHARE

driverindex.files = drivers/index.js
driverindex.path = $$SHARE/drivers

license.files = LICENSE
license.path = $$SHARE

INSTALLS += target ui core driverindex license

# Each driver without its test fixtures; the template stays out.
for(dir, $$list($$files($$PWD/drivers/*))) {
    name = $$basename(dir)
    exists($$dir/driver.js):!equals(name, _template) {
        key = driver_$$replace(name, -, _)
        eval($${key}.files = $$dir/driver.js)
        eval($${key}.path = $$SHARE/drivers/$$name)
        INSTALLS += $$key
    }
}

desktop.files = sailfish/harbour-bustable.desktop
desktop.path = /usr/share/applications
INSTALLS += desktop

for(size, $$list(86x86 108x108 128x128 172x172)) {
    eval(icon$${size}.files = sailfish/icons/$$size/$${TARGET}.png)
    eval(icon$${size}.path = /usr/share/icons/hicolor/$$size/apps)
    INSTALLS += icon$$size
}

OTHER_FILES += rpm/* $$files(sailfish/qml/*.qml, true)

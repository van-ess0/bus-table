# Third-party software in Bus Table's builds

Bus Table itself is MIT licensed (see LICENSE). The repository contains no
third-party code; the built applications contain or use the following.

## Qt 6.12.1 (Android and iOS builds)

The Qt framework, Copyright (C) The Qt Company Ltd. and other contributors, used
under the GNU Lesser General Public License version 3 (licenses/LGPL-3.0.txt,
which builds on licenses/GPL-3.0.txt). Android packages contain Qt as shared
libraries; the iOS application links it statically.

- Source code: https://download.qt.io/official_releases/qt/6.12/6.12.1/
- Third-party code inside Qt: https://doc.qt.io/qt-6/licenses-used-in-qt.html

Qt is used unmodified. You may modify it and rebuild the application with your
version: the complete source and build scripts of Bus Table are at
https://github.com/van-ess0/bus-table (see "Replacing Qt" in the README).

## OpenSSL 3.5.10 (Android builds)

Copyright (C) The OpenSSL Project Authors, Apache License 2.0
(licenses/Apache-2.0.txt). Source code:
https://github.com/openssl/openssl/releases/tag/openssl-3.5.10

## AndroidX libraries and the LLVM C++ runtime (Android builds)

AndroidX, Copyright (C) The Android Open Source Project, Apache License 2.0.
libc++ from the Android NDK, Copyright (C) the LLVM Project contributors, Apache
License 2.0 with LLVM exceptions (https://llvm.org/LICENSE.txt).

## Sailfish OS builds

The package contains only Bus Table. Qt and Silica are part of Sailfish OS.

## Data

Departures come from third-party services under their own terms: BVG data
through v6.bvg.transport.rest, and EMT Madrid ("Powered by EMT de Madrid",
https://www.emtmadrid.es). Other cities use the services named in
docs/cities.md, and the app shows each one's attribution with its results.

Many cities are served through Transitous (https://transitous.org). The data
sources and their licences are listed at https://transitous.org/sources/. Map
and stop information from OpenStreetMap is (c) OpenStreetMap contributors,
https://www.openstreetmap.org/copyright.

The recorded replies in drivers/*/fixtures.js are short excerpts of transit
data under the terms of its providers; the MIT license does not cover that data.

This project is not affiliated with any of these providers.

cmake_minimum_required(VERSION 3.21)
project(bustable VERSION 0.5 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

# What the build calls itself: the release for a tagged commit, otherwise the
# release with the commit added. PROJECT_VERSION stays numeric, as iOS requires.
set(BUILD_VERSION "" CACHE STRING "Version of the build; empty: tools/version.sh decides")
set(APP_VERSION ${BUILD_VERSION})
if(NOT APP_VERSION)
    execute_process(COMMAND sh ${CMAKE_CURRENT_SOURCE_DIR}/../tools/version.sh
        OUTPUT_VARIABLE APP_VERSION OUTPUT_STRIP_TRAILING_WHITESPACE COMMAND_ERROR_IS_FATAL ANY)
    # Configure again after a commit or checkout.
    if(EXISTS ${CMAKE_CURRENT_SOURCE_DIR}/../.git/logs/HEAD)
        set_property(DIRECTORY APPEND PROPERTY CMAKE_CONFIGURE_DEPENDS
            ${CMAKE_CURRENT_SOURCE_DIR}/../.git/logs/HEAD)
    endif()
endif()
string(REGEX REPLACE "\\+.*$" "" APP_RELEASE "${APP_VERSION}")
if(NOT APP_RELEASE STREQUAL PROJECT_VERSION)
    message(FATAL_ERROR "Version ${APP_VERSION} does not match ${PROJECT_VERSION}: "
        "keep project() here and rpm/harbour-bustable.spec the same")
endif()

# SafeArea, which the pages use, came with Qt 6.9.
find_package(Qt6 6.9 REQUIRED COMPONENTS Quick QuickControls2 Sql)
qt_standard_project_setup()

qt_add_executable(bustable main.cpp backgesture.cpp backgesture.h)
target_include_directories(bustable PRIVATE ${CMAKE_CURRENT_SOURCE_DIR}/../shared)

# Encrypted account storage, one implementation per platform.
if(ANDROID)
    target_sources(bustable PRIVATE ${CMAKE_CURRENT_SOURCE_DIR}/../shared/securevault.h vault/android.cpp)
elseif(IOS)
    target_sources(bustable PRIVATE ${CMAKE_CURRENT_SOURCE_DIR}/../shared/securevault.h vault/ios.cpp)
    target_link_libraries(bustable PRIVATE "-framework Security" "-framework CoreFoundation")
    # The native style, chosen in main.cpp; it is not named in any QML file.
    target_link_libraries(bustable PRIVATE Qt6::qtquickcontrols2iosstyleplugin)
endif()

# QML and JavaScript are embedded with the repository layout intact,
# so the relative imports between app/, core/ and drivers/ keep working.
set(REPO ${CMAKE_CURRENT_SOURCE_DIR}/..)
file(GLOB_RECURSE SOURCES CONFIGURE_DEPENDS
    ${REPO}/app/qml/*.qml
    ${REPO}/core/*.js ${REPO}/core/*.qml
    ${REPO}/drivers/*.js)
# Test fixtures and the template for new drivers stay out of the app.
list(FILTER SOURCES EXCLUDE REGEX "/drivers/(_template/|[^/]+/fixtures\\.js$)")
list(APPEND SOURCES
    ${REPO}/LICENSE ${REPO}/THIRD_PARTY_NOTICES.md
    ${REPO}/licenses/LGPL-3.0.txt ${REPO}/licenses/GPL-3.0.txt ${REPO}/licenses/Apache-2.0.txt)
qt_add_resources(bustable sources PREFIX "/" BASE ${REPO} FILES ${SOURCES})

target_link_libraries(bustable PRIVATE Qt6::Quick Qt6::QuickControls2 Qt6::Sql)

# LocalStorage is only imported from JavaScript, which the QML import scanner can miss.
find_package(Qt6 REQUIRED COMPONENTS QmlLocalStorage)
target_link_libraries(bustable PRIVATE Qt6::QmlLocalStorage)

# The home screen widgets run core/widget.js outside of Qt, as one script.
if(ANDROID OR IOS)
    find_program(PYTHON3 python3 REQUIRED NO_CMAKE_FIND_ROOT_PATH)
    file(GLOB_RECURSE SCRIPTS CONFIGURE_DEPENDS ${REPO}/core/*.js ${REPO}/drivers/*.js)
    set(WIDGET_SCRIPT ${CMAKE_CURRENT_BINARY_DIR}/widget/widget.js)
    execute_process(COMMAND ${PYTHON3} ${REPO}/tools/bundle.py ${WIDGET_SCRIPT} COMMAND_ERROR_IS_FATAL ANY)
    set_property(DIRECTORY APPEND PROPERTY CMAKE_CONFIGURE_DEPENDS ${REPO}/tools/bundle.py ${SCRIPTS})
endif()

# The Android package sources, with the widget script among the assets.
if(ANDROID)
    set(ANDROID_PACKAGE ${CMAKE_CURRENT_BINARY_DIR}/android-package)
    file(GLOB_RECURSE PACKAGE_FILES CONFIGURE_DEPENDS ${CMAKE_CURRENT_SOURCE_DIR}/android/*)
    file(REMOVE_RECURSE ${ANDROID_PACKAGE})
    file(COPY ${CMAKE_CURRENT_SOURCE_DIR}/android/ DESTINATION ${ANDROID_PACKAGE})
    file(COPY ${WIDGET_SCRIPT} DESTINATION ${ANDROID_PACKAGE}/assets)
    set_property(DIRECTORY APPEND PROPERTY CMAKE_CONFIGURE_DEPENDS ${PACKAGE_FILES})
endif()

# Qt for Android ships without OpenSSL, which HTTPS needs.
# tools/build-openssl-android.sh builds it into OPENSSL_ANDROID_DIR.
if(ANDROID)
    set(OPENSSL_ANDROID_DIR "$ENV{HOME}/Android/openssl" CACHE PATH "OpenSSL built for Android")
    foreach(library crypto ssl)
        set(path ${OPENSSL_ANDROID_DIR}/${ANDROID_ABI}/lib${library}_3.so)
        if(NOT EXISTS ${path})
            message(FATAL_ERROR "${path} is missing: run tools/build-openssl-android.sh ${ANDROID_ABI}")
        endif()
        set_property(TARGET bustable APPEND PROPERTY QT_ANDROID_EXTRA_LIBS ${path})
    endforeach()
endif()

target_compile_definitions(bustable PRIVATE APP_VERSION="${APP_VERSION}")

set_target_properties(bustable PROPERTIES
    QT_ANDROID_PACKAGE_NAME io.github.van_ess0.bustable
    MACOSX_BUNDLE_GUI_IDENTIFIER io.github.van-ess0.bustable
    XCODE_ATTRIBUTE_PRODUCT_BUNDLE_IDENTIFIER io.github.van-ess0.bustable
    QT_ANDROID_APP_NAME "Bus Table"
    QT_ANDROID_VERSION_NAME ${APP_VERSION}
    QT_ANDROID_VERSION_CODE 5
    QT_QML_ROOT_PATH ${CMAKE_CURRENT_SOURCE_DIR}
    QT_ANDROID_PACKAGE_SOURCE_DIR ${CMAKE_CURRENT_BINARY_DIR}/android-package
    QT_ANDROID_APP_ICON "@mipmap/ic_launcher")

# iOS app icon: an asset catalog that Xcode compiles into the bundle.
if(IOS)
    set(IOS_ASSET_CATALOG ${CMAKE_CURRENT_SOURCE_DIR}/ios/Assets.xcassets)
    target_sources(bustable PRIVATE ${IOS_ASSET_CATALOG})
    set_source_files_properties(${IOS_ASSET_CATALOG} PROPERTIES MACOSX_PACKAGE_LOCATION Resources)
    set_target_properties(bustable PROPERTIES XCODE_ATTRIBUTE_ASSETCATALOG_COMPILER_APPICON_NAME AppIcon)
endif()

# The home screen widget: a WidgetKit extension in Swift inside the app. It reads
# the stops and accounts the app puts into a Keychain group the two share.
# Off (-DBUSTABLE_WIDGET=OFF) for a build without Xcode's Swift, which has no widget.
option(BUSTABLE_WIDGET "Build the iOS home screen widget" ON)
if(IOS AND BUSTABLE_WIDGET)
    enable_language(Swift)
    # An app group belongs to one developer account: to sign the app with your
    # own, give both of these your own names.
    set(BUSTABLE_BUNDLE_ID io.github.van-ess0.bustable CACHE STRING "Bundle identifier")
    set(BUSTABLE_APP_GROUP group.io.github.van-ess0.bustable CACHE STRING "App group of app and widget")
    set(ENTITLEMENTS ${CMAKE_CURRENT_BINARY_DIR}/ios/Shared.entitlements)
    configure_file(ios/Shared.entitlements.in ${ENTITLEMENTS} @ONLY)
    configure_file(ios/widget/Info.plist.in ${CMAKE_CURRENT_BINARY_DIR}/ios/Widget-Info.plist @ONLY)

    add_executable(bustable_widget MACOSX_BUNDLE
        ios/widget/BusTableWidget.swift ios/widget/Engine.swift ios/widget/Http.swift
        ios/widget/Shared.swift ${WIDGET_SCRIPT})
    set_source_files_properties(${WIDGET_SCRIPT} PROPERTIES MACOSX_PACKAGE_LOCATION Resources)
    set_target_properties(bustable_widget PROPERTIES
        BUNDLE_EXTENSION appex
        XCODE_PRODUCT_TYPE com.apple.product-type.app-extension
        MACOSX_BUNDLE_INFO_PLIST ${CMAKE_CURRENT_BINARY_DIR}/ios/Widget-Info.plist
        XCODE_ATTRIBUTE_PRODUCT_BUNDLE_IDENTIFIER ${BUSTABLE_BUNDLE_ID}.widget
        XCODE_ATTRIBUTE_CODE_SIGN_ENTITLEMENTS ${ENTITLEMENTS}
        XCODE_ATTRIBUTE_SWIFT_VERSION 5.0
        # Widgets that are set up in place need iOS 17.
        XCODE_ATTRIBUTE_IPHONEOS_DEPLOYMENT_TARGET 17.0
        XCODE_ATTRIBUTE_APPLICATION_EXTENSION_API_ONLY YES
        XCODE_ATTRIBUTE_SKIP_INSTALL YES
        XCODE_ATTRIBUTE_LD_RUNPATH_SEARCH_PATHS
            "@executable_path/Frameworks @executable_path/../../Frameworks")

    add_dependencies(bustable bustable_widget)
    target_compile_definitions(bustable PRIVATE APP_GROUP="${BUSTABLE_APP_GROUP}")
    set_target_properties(bustable PROPERTIES
        XCODE_ATTRIBUTE_PRODUCT_BUNDLE_IDENTIFIER ${BUSTABLE_BUNDLE_ID}
        XCODE_ATTRIBUTE_CODE_SIGN_ENTITLEMENTS ${ENTITLEMENTS}
        XCODE_EMBED_APP_EXTENSIONS bustable_widget)
elseif(IOS)
    target_compile_definitions(bustable PRIVATE APP_GROUP="group.io.github.van-ess0.bustable")
endif()

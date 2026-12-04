cmake_minimum_required(VERSION 3.21)
project(bustable VERSION 0.1.0 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

find_package(Qt6 6.5 REQUIRED COMPONENTS Quick QuickControls2 Sql)
qt_standard_project_setup()

qt_add_executable(bustable main.cpp)

# QML and JavaScript are embedded with the repository layout intact,
# so the relative imports between app/, core/ and drivers/ keep working.
set(REPO ${CMAKE_CURRENT_SOURCE_DIR}/..)
file(GLOB_RECURSE SOURCES CONFIGURE_DEPENDS
    ${REPO}/app/qml/*.qml
    ${REPO}/core/*.js ${REPO}/core/*.qml
    ${REPO}/drivers/*.js)
# Test fixtures and the template for new drivers stay out of the app.
list(FILTER SOURCES EXCLUDE REGEX "/drivers/(_template/|[^/]+/fixtures\\.js$)")
qt_add_resources(bustable sources PREFIX "/" BASE ${REPO} FILES ${SOURCES})

target_link_libraries(bustable PRIVATE Qt6::Quick Qt6::QuickControls2 Qt6::Sql)

# LocalStorage is only imported from JavaScript, which the QML import scanner can miss.
find_package(Qt6 REQUIRED COMPONENTS QmlLocalStorage)
target_link_libraries(bustable PRIVATE Qt6::QmlLocalStorage)

# Qt for Android ships without OpenSSL, which HTTPS needs. Point ANDROID_OPENSSL_DIR
# at a checkout of https://github.com/KDAB/android_openssl.
if(ANDROID)
    set(ANDROID_OPENSSL_DIR "$ENV{HOME}/Android/android_openssl" CACHE PATH "KDAB android_openssl checkout")
    include(${ANDROID_OPENSSL_DIR}/android_openssl.cmake)
    add_android_openssl_libraries(bustable)
endif()

set_target_properties(bustable PROPERTIES
    QT_ANDROID_PACKAGE_NAME io.github.bustable
    QT_ANDROID_APP_NAME "Bus Table"
    QT_ANDROID_VERSION_NAME ${PROJECT_VERSION}
    QT_ANDROID_VERSION_CODE 1
    QT_QML_ROOT_PATH ${CMAKE_CURRENT_SOURCE_DIR}
    QT_ANDROID_PACKAGE_SOURCE_DIR ${CMAKE_CURRENT_SOURCE_DIR}/android
    QT_ANDROID_APP_ICON "@mipmap/ic_launcher")

# iOS app icon: an asset catalog that Xcode compiles into the bundle.
if(IOS)
    set(IOS_ASSET_CATALOG ${CMAKE_CURRENT_SOURCE_DIR}/ios/Assets.xcassets)
    target_sources(bustable PRIVATE ${IOS_ASSET_CATALOG})
    set_source_files_properties(${IOS_ASSET_CATALOG} PROPERTIES MACOSX_PACKAGE_LOCATION Resources)
    set_target_properties(bustable PROPERTIES XCODE_ATTRIBUTE_ASSETCATALOG_COMPILER_APPICON_NAME AppIcon)
endif()

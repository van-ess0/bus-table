cmake_minimum_required(VERSION 3.21)
project(bustable VERSION 0.1 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

find_package(Qt6 6.5 REQUIRED COMPONENTS Quick QuickControls2 Sql)
qt_standard_project_setup()

qt_add_executable(bustable main.cpp)
target_include_directories(bustable PRIVATE ${CMAKE_CURRENT_SOURCE_DIR}/../shared)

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

target_compile_definitions(bustable PRIVATE APP_VERSION="${PROJECT_VERSION}")

set_target_properties(bustable PROPERTIES
    QT_ANDROID_PACKAGE_NAME io.github.van_ess0.bustable
    MACOSX_BUNDLE_GUI_IDENTIFIER io.github.van-ess0.bustable
    XCODE_ATTRIBUTE_PRODUCT_BUNDLE_IDENTIFIER io.github.van-ess0.bustable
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

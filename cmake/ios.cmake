# Shared iOS configuration for Vanilla Conquer (VanillaTD).
# Included from the top-level CMakeLists when CMAKE_SYSTEM_NAME is iOS.

message(STATUS "Configuring Vanilla Conquer for iOS (VanillaTD)")

set(VANILLA_IOS ON CACHE BOOL "Building VanillaTD for iOS" FORCE)
add_compile_definitions(VANILLA_IOS)

# Remaster DLLs and desktop-only tooling do not apply on iOS.
set(BUILD_REMASTERTD OFF CACHE BOOL "Build Tiberian Dawn remaster dll." FORCE)
set(BUILD_REMASTERRA OFF CACHE BOOL "Build Red Alert remaster dll." FORCE)
set(BUILD_TOOLS OFF CACHE BOOL "Build modding utilities." FORCE)

# First milestone targets Tiberian Dawn only.
set(BUILD_VANILLARA OFF CACHE BOOL "Build Red Alert executable." FORCE)
set(BUILD_VANILLATD ON CACHE BOOL "Build Tiberian Dawn executable." FORCE)

set(MAKE_BUNDLE ON CACHE BOOL "Create an app bundle." FORCE)
set(MAKE_BUNDLE_OPTION MACOSX_BUNDLE)
set(SDL1 OFF CACHE BOOL "Enable SDL1 video backend." FORCE)
set(SDL2 ON CACHE BOOL "Enable SDL2 video backend." FORCE)
set(DDRAW OFF CACHE BOOL "Enable DirectDraw video backend. (deprecated)" FORCE)
set(DSOUND OFF CACHE BOOL "Enable DirectSound audio. (deprecated)" FORCE)

# Minimum iOS version for SDL2 UIKit backends used by local debug builds.
if(NOT DEFINED CMAKE_OSX_DEPLOYMENT_TARGET OR CMAKE_OSX_DEPLOYMENT_TARGET STREQUAL "")
    set(CMAKE_OSX_DEPLOYMENT_TARGET "13.0" CACHE STRING "iOS deployment target" FORCE)
endif()

# Optional path to an SDL2 source tree (e.g. ios/third_party/SDL). When set,
# Vanilla Conquer builds SDL2 as a static subdirectory instead of find_package.
set(VANILLA_IOS_SDL2_DIR "" CACHE PATH "Path to SDL2 sources for iOS (see ios/SDL2.md)")

set(VANILLA_IOS_BUNDLED_ASSETS_DIR "${CMAKE_SOURCE_DIR}/assets/vanillatd"
    CACHE PATH "Local Tiberian Dawn assets to copy into the iOS app bundle")

set(VANILLA_IOS_BUNDLE_ID "com.vanilla-conquer.vanillatd"
    CACHE STRING "CFBundleIdentifier / PRODUCT_BUNDLE_IDENTIFIER for VanillaTD iOS")

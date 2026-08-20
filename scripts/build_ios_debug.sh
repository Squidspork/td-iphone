#!/usr/bin/env bash
# Build VanillaTD for iOS (simulator by default) using CMake's Xcode generator.
# Requires full Xcode on macOS. This script is a no-op helper on Linux VMs.
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
IOS_DIR="$ROOT_DIR/ios"
SDL_VERSION="2.32.10"
SDL_DIR="$IOS_DIR/third_party/SDL"
CONFIGURATION="Debug"
PLATFORM="simulator"
CMAKE_ARGS=()

if [[ "$(uname -s)" != "Darwin" ]]; then
  echo "scripts/build_ios_debug.sh must run on macOS with Xcode." >&2
  echo "On Linux, prove desktop configure with: cmake -B build -DBUILD_VANILLARA=OFF" >&2
  exit 1
fi

if [[ "$(uname -m)" == "arm64" ]]; then
  DEFAULT_SIM_ARCH="arm64"
else
  DEFAULT_SIM_ARCH="x86_64"
fi
ARCHS="$DEFAULT_SIM_ARCH"
SDK="iphonesimulator"
BUILD_DIR="$IOS_DIR/build-simulator"

usage() {
  cat <<'USAGE'
Usage: scripts/build_ios_debug.sh [options] [-- cmake-args...]

Fetch SDL2 iOS sources if needed and configure/build VanillaTD with CMake's
Xcode generator and CMAKE_SYSTEM_NAME=iOS.

Options:
  --simulator           Build for iphonesimulator (default, signing disabled)
  --device              Build for iphoneos arm64; requires VANILLA_IOS_DEVELOPMENT_TEAM
  --archs ARCHS         CMAKE_OSX_ARCHITECTURES value
  --build-dir DIR       CMake build directory
  -h, --help            Show this help

Environment:
  VANILLA_IOS_DEVELOPMENT_TEAM   Apple development team id for --device signing

Examples:
  scripts/prepare_td_assets_from_local.sh --gdi /path/gdi --nod /path/nod
  scripts/build_ios_debug.sh
  VANILLA_IOS_DEVELOPMENT_TEAM=TEAMID scripts/build_ios_debug.sh --device
USAGE
}

ensure_xcode_developer_dir() {
  if [[ -n "${DEVELOPER_DIR:-}" ]]; then
    return
  fi
  if xcrun --sdk "$SDK" --show-sdk-path >/dev/null 2>&1; then
    return
  fi

  local developer_dir
  for developer_dir in \
    "/Applications/Xcode.app/Contents/Developer" \
    "/Applications/Xcode-beta.app/Contents/Developer"; do
    if [[ -d "$developer_dir/Platforms/iPhoneSimulator.platform" && -d "$developer_dir/Platforms/iPhoneOS.platform" ]]; then
      export DEVELOPER_DIR="$developer_dir"
      return
    fi
  done
}

verify_tools() {
  command -v cmake >/dev/null 2>&1 || { echo "cmake is required." >&2; exit 1; }
  command -v xcrun >/dev/null 2>&1 || { echo "Xcode xcrun is required." >&2; exit 1; }
  ensure_xcode_developer_dir
  xcrun --sdk "$SDK" --show-sdk-path >/dev/null
}

fetch_sdl2() {
  if [[ -f "$SDL_DIR/CMakeLists.txt" && -f "$SDL_DIR/src/main/uikit/SDL_uikit_main.c" ]]; then
    return
  fi

  local third_party="$IOS_DIR/third_party"
  local archive="$third_party/SDL2-$SDL_VERSION.tar.gz"
  local extracted="$third_party/SDL2-$SDL_VERSION"

  mkdir -p "$third_party"
  if [[ ! -f "$archive" ]]; then
    curl -L "https://github.com/libsdl-org/SDL/releases/download/release-$SDL_VERSION/SDL2-$SDL_VERSION.tar.gz" -o "$archive"
  fi

  rm -rf "$extracted" "$SDL_DIR"
  tar -xzf "$archive" -C "$third_party"
  mv "$extracted" "$SDL_DIR"
}

configure_project() {
  local cmake_args=(
    cmake -S "$ROOT_DIR" -B "$BUILD_DIR" -G Xcode
    -DCMAKE_SYSTEM_NAME=iOS
    -DCMAKE_OSX_SYSROOT="$SDK"
    -DCMAKE_OSX_ARCHITECTURES="$ARCHS"
    -DCMAKE_OSX_DEPLOYMENT_TARGET=13.0
    -DBUILD_VANILLATD=ON
    -DBUILD_VANILLARA=OFF
    -DBUILD_REMASTERTD=OFF
    -DBUILD_REMASTERRA=OFF
    -DSDL2=ON
    -DSDL1=OFF
    -DVANILLA_IOS_SDL2_DIR="$SDL_DIR"
    -DVANILLA_IOS_BUNDLED_ASSETS_DIR="$ROOT_DIR/assets/vanillatd"
  )
  if ((${#CMAKE_ARGS[@]})); then
    cmake_args+=("${CMAKE_ARGS[@]}")
  fi
  "${cmake_args[@]}"
}

build_project() {
  local xcode_settings=()
  if [[ "$PLATFORM" == "simulator" ]]; then
    xcode_settings+=(CODE_SIGNING_ALLOWED=NO)
  else
    if [[ -z "${VANILLA_IOS_DEVELOPMENT_TEAM:-}" ]]; then
      echo "VANILLA_IOS_DEVELOPMENT_TEAM is required for --device builds." >&2
      exit 1
    fi
    xcode_settings+=(DEVELOPMENT_TEAM="$VANILLA_IOS_DEVELOPMENT_TEAM")
    xcode_settings+=(CODE_SIGNING_ALLOWED=YES)
  fi

  cmake --build "$BUILD_DIR" --config "$CONFIGURATION" --target VanillaTD -- "${xcode_settings[@]}"
}

print_app_path() {
  local app
  app="$(find "$BUILD_DIR" -type d -name 'vanillatd.app' -print -quit || true)"
  if [[ -z "$app" ]]; then
    app="$(find "$BUILD_DIR" -type d -name 'VanillaTD.app' -print -quit || true)"
  fi
  if [[ -n "$app" ]]; then
    echo "Built $app"
  else
    echo "Build finished; locate the .app under $BUILD_DIR" >&2
  fi
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --simulator)
      PLATFORM="simulator"
      SDK="iphonesimulator"
      ARCHS="$DEFAULT_SIM_ARCH"
      BUILD_DIR="$IOS_DIR/build-simulator"
      shift
      ;;
    --device)
      PLATFORM="device"
      SDK="iphoneos"
      ARCHS="arm64"
      BUILD_DIR="$IOS_DIR/build-device"
      shift
      ;;
    --archs)
      [[ $# -ge 2 ]] || { echo "--archs requires a value" >&2; exit 2; }
      ARCHS="$2"
      shift 2
      ;;
    --build-dir)
      [[ $# -ge 2 ]] || { echo "--build-dir requires a value" >&2; exit 2; }
      BUILD_DIR="$2"
      shift 2
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    --)
      shift
      CMAKE_ARGS=("$@")
      break
      ;;
    *)
      CMAKE_ARGS+=("$1")
      shift
      ;;
  esac
done

verify_tools
fetch_sdl2
configure_project
build_project
print_app_path

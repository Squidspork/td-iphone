# SDL2 for iOS (VanillaTD)

Vanilla Conquer already uses SDL2 on desktop. iOS builds reuse that video/input
path with a static SDL2 linked into the VanillaTD app bundle.

## Fetch SDL2 sources (local only, never committed)

`scripts/build_ios_debug.sh` downloads SDL2 into `ios/third_party/SDL` (gitignored).
You can also unpack a release yourself:

```sh
mkdir -p ios/third_party
curl -L https://github.com/libsdl-org/SDL/releases/download/release-2.32.10/SDL2-2.32.10.tar.gz \
  | tar -xz -C ios/third_party
mv ios/third_party/SDL2-2.32.10 ios/third_party/SDL
```

Point CMake at that tree:

```sh
-DVANILLA_IOS_SDL2_DIR=$PWD/ios/third_party/SDL
```

The top-level CMakeLists will `add_subdirectory` SDL2 as a static library and
link `SDL2::SDL2-static` plus `SDL2::SDL2main` into VanillaTD.

## Why SDL2main matters on iOS

UIKit requires SDL's iOS entry point (`SDL_uikit_main`). Desktop builds define
`SDL_MAIN_HANDLED` so the normal `main` in `tiberiandawn/startup.cpp` is used
directly. iOS builds leave that undef so SDL can wrap startup, then call into
the same game `main`.

## OpenAL

Apple still ships an OpenAL framework usable for local debug builds. If
`find_package(OpenAL)` fails on your Xcode SDK, configure with `-DOPENAL=OFF`
to use the null audio backend until a Soft/OpenAL solution is wired up.

## Landscape

`ios/Info.plist.in` locks the app to landscape left/right. An optional UIKit
delegate in `ios/src/ios_app_delegate.m` reinforces landscape on newer iOS
geometry APIs (same idea as the cnc-port / ra-port packaging pattern).

## Assets

Game data is not in git. Prepare freeware C&C Gold files with
`scripts/prepare_td_assets_from_local.sh`, then the iOS post-build step copies
`assets/vanillatd` into the `.app` bundle.

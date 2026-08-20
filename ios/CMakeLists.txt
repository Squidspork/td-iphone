# The iOS app is built from the repository root with CMAKE_SYSTEM_NAME=iOS.
# This file exists so `-S ios` fails with a clear message instead of a blank tree.
#
#   scripts/build_ios_debug.sh
#   cmake -S . -B ios/build-simulator -G Xcode -DCMAKE_SYSTEM_NAME=iOS ...
#
# Packaging files living here:
#   Info.plist.in          landscape VanillaTD identity
#   SDL2.md                how to fetch/link SDL2 for iOS
#   src/ios_app_delegate.m optional UIKit landscape helper

cmake_minimum_required(VERSION 3.25)
message(FATAL_ERROR
    "Configure Vanilla Conquer from the repository root with -DCMAKE_SYSTEM_NAME=iOS "
    "(see scripts/build_ios_debug.sh and ios/SDL2.md). The ios/ folder holds app "
    "packaging files only; it is not a second engine tree.")

# Build on an Older Intel Mac (macOS 13)

Official macOS releases are Apple Silicon only. This guide builds TailRemote from source on an Intel Mac that cannot be updated past macOS 13.

Tested on macOS 13.7.8 (Intel) with Swift 6.2.3 and the macOS 15.5 SDK.

## Why the Standard Build Fails

The newest Command Line Tools for macOS 13 contain Swift 5.9 and the macOS 14.2 SDK. TailRemote needs:

- **Swift 5.10 or newer.** The toolchain from swift.org runs on macOS 13.
- **The macOS 15 SDK.** Older SDKs do not have `captureDynamicRange`.

Both can sit in an ordinary folder next to the repository. Nothing is installed system-wide, and the system Swift stays as it is.

| Swift version | Result on macOS 13 |
| ------------- | ------------------ |
| 5.9 (Command Line Tools) | Too old |
| 5.10.1 | Not enough: `build.sh` passes a compiler flag it does not know |
| 6.2.3 | Works |
| 6.3.3 | Does not run: its package manager needs macOS 14 |

## Requirements

- Command Line Tools: `xcode-select --install`
- CMake, for example from Homebrew: `brew install cmake`
- About 15 GB of free disk space during setup, about 7 GB afterwards
- Source code in which `ProgressState` in `macos/Sources/TailRemote/UpdaterInstall.swift` is declared at file level. If it is declared inside a function, the swift.org compiler crashes.

Run all commands below from the repository root, in the same terminal window.

## 1. Get Swift 6.2.3

The download is about 1.7 GB.

```sh
export TOOLS="$(cd .. && pwd)/swift-6.2.3"
mkdir -p "$TOOLS"

curl -fL -o "$TOOLS/swift.pkg" https://download.swift.org/swift-6.2.3-release/xcode/swift-6.2.3-RELEASE/swift-6.2.3-RELEASE-osx.pkg
pkgutil --check-signature "$TOOLS/swift.pkg"
```

The signature must be reported as signed by a developer certificate issued by Apple, from Swift Open Source. Then unpack it:

```sh
pkgutil --expand-full "$TOOLS/swift.pkg" "$TOOLS/swift-pkg"
mv "$TOOLS/swift-pkg/swift-6.2.3-RELEASE-osx-package.pkg/Payload" "$TOOLS/toolchain"
rm -r "$TOOLS/swift-pkg" "$TOOLS/swift.pkg"
```

## 2. Get the macOS 15.5 SDK

This is the SDK package of Apple's Command Line Tools, about 60 MB, downloaded from Apple. The full Command Line Tools version that contains it does not install on macOS 13, but the SDK itself works.

```sh
curl -fL -o "$TOOLS/sdk.pkg" https://swcdn.apple.com/content/downloads/52/01/082-41241-A_0747ZN8FHV/dectd075r63pppkkzsb75qk61s0lfee22j/CLTools_macOSNMOS_SDK.pkg
echo "ba3453d62b3d2babf67f3a4a44e8073d6555c85f114856f4390a1f53bd76e24a  $TOOLS/sdk.pkg" | shasum -a 256 -c
pkgutil --check-signature "$TOOLS/sdk.pkg"
```

The checksum must be `OK` and the signature must be from Apple Software Update. Then unpack it:

```sh
pkgutil --expand-full "$TOOLS/sdk.pkg" "$TOOLS/sdk-pkg"
mv "$TOOLS/sdk-pkg/Payload/Library/Developer/CommandLineTools/SDKs/MacOSX15.5.sdk" "$TOOLS/"
rm -r "$TOOLS/sdk-pkg" "$TOOLS/sdk.pkg"
```

If Apple removes this file, copy `MacOSX15.5.sdk` from a newer Mac that has Command Line Tools 16.4.

## 3. Build Mbed TLS

Needed once, and again when the Mbed TLS version or its configuration changes. Run it before the next step, so that it uses the system compiler.

```sh
./tailrtc/scripts/build_mbedtls_min.sh
```

## 4. Build TailRemote

```sh
export SDKROOT="$TOOLS/MacOSX15.5.sdk"
export PATH="$TOOLS/toolchain/usr/bin:$PATH"

swift --version
./macos/build.sh
```

`swift --version` must print 6.2.3. The app is written to `macos/.build/TailRemote.app`.

Check it before installing:

```sh
codesign --verify --deep --strict macos/.build/TailRemote.app && echo "signature ok"
lipo -archs macos/.build/TailRemote.app/Contents/MacOS/TailRemote
```

The second command must print `x86_64`.

## 5. Install and Start

If TailRemote is already running, quit it first. Then, in the same terminal window:

```sh
./macos/install.sh
open "$HOME/Applications/TailRemote.app"
```

Allow TailRemote in **System Settings > Privacy & Security**, under both **Screen Recording** and **Accessibility**, and restart it.

Without a signing certificate the app is signed ad hoc, so macOS treats every new build as a different app. After each rebuild, grant both permissions again. If TailRemote is already in the list but does not work, remove the entry and add it again.

## Updating Later

Update from source, not from inside the app: official macOS releases do not support Intel. Get the new source, open a terminal in the repository root and run:

```sh
export TOOLS="$(cd .. && pwd)/swift-6.2.3"
./tailrtc/scripts/build_mbedtls_min.sh
export SDKROOT="$TOOLS/MacOSX15.5.sdk"
export PATH="$TOOLS/toolchain/usr/bin:$PATH"
./macos/install.sh
```

## Troubleshooting

| Message | Cause |
| ------- | ----- |
| `package ... is using Swift tools version 5.10.0 but the installed version is 5.9` | The system Swift is used. Set `PATH` as in step 4. |
| `has no member 'captureDynamicRange'` | The SDK is too old. Set `SDKROOT` as in step 4. |
| `Assertion failed: (hasIndex()), function getIndex, file Demangle.h` | `ProgressState` is declared inside a function. See Requirements. |
| `cmake is required to build minimal Mbed TLS` | Install CMake. |

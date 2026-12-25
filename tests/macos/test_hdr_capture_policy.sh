#!/usr/bin/env bash
# Run the production HDR policy tests without AppKit or the macOS SDK.
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

mkdir -p "$tmp/Sources/TailRemote" "$tmp/Tests/HostHTTPServerTests"
cp "$root/macos/Sources/TailRemote/Media/HDRCapturePolicy.swift" "$tmp/Sources/TailRemote/"
cp "$root/macos/Tests/HostHTTPServerTests/HDRCapturePolicyTests.swift" "$tmp/Tests/HostHTTPServerTests/"
cat > "$tmp/Package.swift" <<'SWIFT'
// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "HDRCapturePolicyTests",
    targets: [
        .target(name: "TailRemote"),
        .testTarget(name: "HostHTTPServerTests", dependencies: ["TailRemote"])
    ]
)
SWIFT
swift test --package-path "$tmp"

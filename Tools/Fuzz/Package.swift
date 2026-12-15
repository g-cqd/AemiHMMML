// swift-tools-version: 6.4
//
// libFuzzer targets, one per format (plan, section 5), kept out of the root manifest like the benchmarks. Build and run with a
// swift.org toolchain (Xcode's has no libFuzzer runtime):
//
//     T=~/Library/Developer/Toolchains/swift-6.4.0-RELEASE.xctoolchain/usr/bin
//     $T/swift build -c release --package-path Tools/Fuzz --scratch-path .build/fuzz \
//         -Xswiftc -sanitize=fuzzer,address -Xswiftc -parse-as-library -Xswiftc -sdk -Xswiftc "$(xcrun --show-sdk-path)"
//     .build/fuzz/release/FuzzYAML -max_total_time=600 -timeout=5 .build/fuzz-corpus/yaml
//
// Each target checks more than the absence of a crash: see its file.

import Foundation
import PackageDescription

// `-sanitize=fuzzer` links libFuzzer's `main`, so it applies only to the harness executables (a global
// `-Xswiftc` would also hit macro host tools like `ContractsMacros`).
let fuzzerFlags: [String] = ProcessInfo.processInfo.environment["AEMI_HMMML_FUZZ"] == "1" ? ["-sanitize=fuzzer"] : []
let harnessSwiftSettings: [SwiftSetting] = [
    .swiftLanguageMode(.v6),
    .unsafeFlags(["-parse-as-library"] + fuzzerFlags)
]
let harnessLinkerSettings: [LinkerSetting] = fuzzerFlags.isEmpty ? [] : [.unsafeFlags(fuzzerFlags)]

let package = Package(
    name: "AemiHMMMLFuzz",
    platforms: [.macOS(.v15)],
    dependencies: [.package(path: "../..")],
    targets: [
        .executableTarget(
            name: "FuzzYAML",
            dependencies: [
                .product(name: "AemiHMMMLCore", package: "AemiHMMML"), .product(name: "AemiYAML", package: "AemiHMMML")
            ],
            swiftSettings: harnessSwiftSettings,
            linkerSettings: harnessLinkerSettings
        ),
        .executableTarget(
            name: "FuzzTOML",
            dependencies: [.product(name: "AemiTOML", package: "AemiHMMML")],
            swiftSettings: harnessSwiftSettings,
            linkerSettings: harnessLinkerSettings
        ),
        .executableTarget(
            name: "FuzzEditorConfig",
            dependencies: [.product(name: "AemiConfigLines", package: "AemiHMMML")],
            swiftSettings: harnessSwiftSettings,
            linkerSettings: harnessLinkerSettings
        ),
        .executableTarget(
            name: "FuzzKDL",
            dependencies: [.product(name: "AemiKDL", package: "AemiHMMML")],
            swiftSettings: harnessSwiftSettings,
            linkerSettings: harnessLinkerSettings
        )
    ]
)

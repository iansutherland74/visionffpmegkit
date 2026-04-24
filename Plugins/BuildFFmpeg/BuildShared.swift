// Shared types for BuildFFmpeg plugins
import Foundation

enum PlatformType: String, CaseIterable {
    case macos, ios, isimulator, tvos, tvsimulator, xros, xrsimulator, maccatalyst, watchos, watchsimulator, android
    var minVersion: String {
        switch self {
        case .ios, .isimulator:
            return "13.0"
        case .tvos, .tvsimulator:
            return "13.0"
        case .macos:
            return "10.15"
        case .maccatalyst:
            return "14.0"
        case .watchos, .watchsimulator:
            return "6.0"
        case .xros, .xrsimulator:
            return "1.0"
        case .android:
            return "24"
        }
    }
    var name: String {
        switch self {
        case .ios, .tvos, .macos, .android:
            return rawValue
        case .tvsimulator:
            return "tvossim"
        case .isimulator:
            return "iossim"
        case .maccatalyst:
            return "maccat"
        case .watchos:
            return "watchos"
        case .watchsimulator:
            return "watchossim"
        case .xros:
            return "visionos"
        case .xrsimulator:
            return "visionossim"
        }
    }
    var frameworkName: String {
        switch self {
        case .ios:
            return "ios-arm64"
        case .maccatalyst:
            return "ios-arm64_x86_64-maccatalyst"
        case .isimulator:
            return "ios-arm64_x86_64-simulator"
        case .macos:
            return "macos-arm64_x86_64"
        case .tvos:
            return "tvos-arm64_arm64e"
        case .tvsimulator:
            return "tvos-arm64_x86_64-simulator"
        case .watchos:
            return "watchos-arm64"
        case .watchsimulator:
            return "watchossim"
        case .xros:
            return "xros-arm64"
        case .xrsimulator:
            return "xros-arm64_x86_64-simulator"
        case .android:
            return "android"
        }
    }
    var architectures: [ArchType] {
        switch self {
        case .ios, .xros, .watchos, .android:
            return [.arm64]
        case .tvos:
            return [.arm64, .arm64e]
        case .isimulator, .tvsimulator, .watchsimulator:
            return [.arm64, .x86_64]
        case .xrsimulator:
            return [.arm64]
        case .macos:
#if arch(x86_64)
            return [.x86_64, .arm64]
#else
            return [.arm64, .x86_64]
#endif
        case .maccatalyst:
            return [.arm64, .x86_64]
        }
    }
}

enum ArchType: String, CaseIterable {
        var executable: Bool {
            // On macOS, only x86_64 and arm64 are executable
            switch self {
            case .arm64, .x86_64:
                return true
            default:
                return false
            }
        }
    case arm64, x86_64, arm64e
    var cpuFamily: String {
        switch self {
        case .arm64, .arm64e:
            return "aarch64"
        case .x86_64:
            return "x86_64"
        }
    }
    var targetCpu: String {
        switch self {
        case .arm64, .arm64e:
            return "arm64"
        case .x86_64:
            return "x86_64"
        }
    }
}

enum Library: String, CaseIterable {
    case libglslang, libshaderc, vulkan, lcms2, libdovi, libdav1d, libplacebo, libfreetype, libharfbuzz, libfribidi, libass, gmp, readline, nettle, gnutls, libsmbclient, libsrt, libzvbi, libfontconfig, libbluray, FFmpeg, libmpv, openssl, libtls, boringssl, libpng, libupnp, libnfs, libsmb2
    var version: String {
        switch self {
        case .libshaderc:
            return "v2024.0"
        case .libfribidi, .libharfbuzz, .libfreetype, .libpng, .libass:
            return "v1.2.8"
        case .libsmb2:
            return "https://github.com/sahlberg/libsmb2"
        default:
            var value = rawValue
            if self != .libass, value.hasPrefix("lib") {
                value = String(value.dropFirst(3))
            }
            return "https://github.com/\(value)/\(value)"
        }
    }
}

class BaseBuild {
        @MainActor static var notRecompile: Bool = false
    @MainActor static var platforms = PlatformType.allCases.filter {
        ![.watchos, .watchsimulator, .android].contains($0)
    }
    @MainActor static var disableGPL = false
    let library: Library
    let directoryURL: URL
    init(library: Library) {
        self.library = library
        self.directoryURL = URL(fileURLWithPath: "")
    }
    func platforms() -> [PlatformType] {
        return [.xros]
    }
    func arguments(platform _: PlatformType, arch _: ArchType) -> [String] {
        return []
    }
    func ldFlags(platform: PlatformType, arch: ArchType) -> [String] {
        []
    }
    func environment(platform: PlatformType, arch: ArchType) -> [String: String] {
        return [:]
    }
    func build(platform: PlatformType, arch: ArchType, buildURL: URL) throws {
        // Default implementation does nothing
    }
    func frameworkExcludeHeaders(_ framework: String) -> [String] {
        return []
    }
    func cFlags(platform: PlatformType, arch: ArchType) -> [String] {
        []
    }
    func configure(buildURL: URL, environ: [String: String], platform: PlatformType, arch: ArchType) throws {
        // Default implementation does nothing
    }
    // Add stubs for any other methods/properties needed by plugins
}

extension PlatformType {
    func host(arch: ArchType) -> String {
        switch self {
        case .macos:
            return "\(arch.targetCpu)-apple-darwin"
        case .ios, .tvos, .watchos, .xros:
            return "\(arch.targetCpu)-\(rawValue)-darwin"
        case .isimulator, .maccatalyst:
            return PlatformType.ios.host(arch: arch)
        case .tvsimulator:
            return PlatformType.tvos.host(arch: arch)
        case .watchsimulator:
            return PlatformType.watchos.host(arch: arch)
        case .xrsimulator:
            return PlatformType.xros.host(arch: arch)
        case .android:
            return "aarch64-linux-android"
        }
    }
    var isysroot: String {
        // Dummy implementation, replace with actual logic as needed
        return "/Applications/Xcode.app/Contents/Developer/Platforms/MacOSX.platform/Developer/SDKs/MacOSX.sdk"
    }
    func deploymentTarget(arch: ArchType) -> String {
        // Dummy implementation, replace with actual logic as needed
        return "arm64-apple-macosx10.15"
    }
}

// thinDir is implemented elsewhere

func scratch(platform: PlatformType, arch: ArchType) -> URL {
    // Dummy implementation, replace with actual logic as needed
    return URL(fileURLWithPath: "./scratch/\(platform.rawValue)/\(arch.rawValue)")
}

struct Build {
    static var ffmpegConfiguers: [String] { return [] }
}

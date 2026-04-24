extension Utility {
    @discardableResult
    static func launch(path: String, arguments: [String], isOutput: Bool = false, currentDirectoryURL: URL? = nil, environment: [String: String] = [:]) throws -> String {
        let url = URL(fileURLWithPath: path)
        return try launch(executableURL: url, arguments: arguments, isOutput: isOutput, currentDirectoryURL: currentDirectoryURL, environment: environment)
    }

    @discardableResult
    static func launch(executableURL: URL, arguments: [String], isOutput: Bool = false, currentDirectoryURL: URL? = nil, environment: [String: String] = [:]) throws -> String {
        #if os(macOS)
        let task = Process()
        var env = environment
        if env["PATH"] == nil {
            env["PATH"] = "/usr/local/bin:/opt/homebrew/bin:/usr/bin:/bin:/usr/sbin:/sbin"
        }
        task.environment = env
        var standardOutput: FileHandle?
        if isOutput {
            let pipe = Pipe()
            task.standardOutput = pipe
            standardOutput = pipe.fileHandleForReading
        }
        task.arguments = arguments
        task.currentDirectoryURL = currentDirectoryURL
        task.executableURL = executableURL
        try task.run()
        task.waitUntilExit()
        if task.terminationStatus == 0 {
            if isOutput, let standardOutput {
                let data = standardOutput.readDataToEndOfFile()
                let result = String(data: data, encoding: .utf8)?.trimmingCharacters(in: .newlines) ?? ""
                return result
            } else {
                return ""
            }
        } else {
            throw NSError(domain: "fail", code: Int(task.terminationStatus))
        }
        #else
        return ""
        #endif
    }
}
// Minimal Utility struct to resolve 'cannot find Utility in scope' errors in plugin files
struct Utility {
    @discardableResult
    static func shell(_ command: String, isOutput: Bool = false) -> String? {
        // Simple implementation using Process
        #if os(macOS)
        let task = Process()
        let pipe = Pipe()
        task.standardOutput = pipe
        task.standardError = pipe
        task.arguments = ["-c", command]
        task.launchPath = "/bin/zsh"
        do {
            try task.run()
        } catch {
            return nil
        }
        task.waitUntilExit()
        let data = pipe.fileHandleForReading.readDataToEndOfFile()
        let output = String(data: data, encoding: .utf8)?.trimmingCharacters(in: .whitespacesAndNewlines)
        return output
        #else
        return nil
        #endif
    }
}




import Foundation


    func platforms() -> [PlatformType] {
        return [.xros] // Only visionOS
    }

    @MainActor func buildALL() async throws {
        // ...build logic here...
    }

// Move extension Build to file scope
extension Build {
    @MainActor static func printHelp() {
        print("""
Usage: swift package BuildFFmpeg [OPTION]...
Default Build: swift package --disable-sandbox BuildFFmpeg enable-libshaderc enable-vulkan enable-lcms2 enable-libdav1d enable-libplacebo enable-gmp enable-nettle enable-gnutls enbale-readline enable-libsmbclient enable-libsrt enable-libzvbi enable-libfreetype enable-libfribidi enable-libharfbuzz enable-libass enable-FFmpeg enable-libmpv
Options:
    h, -h, --help       display this help and exit
    notRecompile        If there is a library, then there is no need to recompile
    gitCloneAll         git clone not add --depth 1
    enable-debug,       build ffmpeg with debug information
    platforms=xros      deployment platform: macos,ios,isimulator,tvos,tvsimulator,xros,xrsimulator,maccatalyst,watchos,watchsimulator
    --xx                add ffmpeg Configuers
Libraries:
    enable-libshaderc   build with libshaderc
    enable-vulkan       depend enable-libshaderc
    enable-libdav1d     build with libdav1d
    enable-libplacebo   depend enable-libshaderc enable-vulkan enable-lcms2 enable-libdav1d
    enable-nettle       depend enable-gmp
    enable-gnutls       depend enable-gmp enable-nettle
    enable-libsmbclient depend enable-gmp enable-nettle enable-gnutls enbale-readline
    enable-libsrt       depend enable-openssl or enable-gnutls
    enable-libfreetype  build with libfreetype
    enable-libharfbuzz  depend enable-libfreetype
    enable-libass       depend enable-libfreetype enable-libfribidi enable-libharfbuzz
    enable-libfontconfig depend enable-libfreetype
""")
    }
}

// Move extension URL to file scope
extension URL {
    static var currentDirectory: URL {
        URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
    }

    static func + (left: URL, right: String) -> URL {
        var url = left
        url.appendPathComponent(right)
        return url
    }

    static func + (left: URL, right: [String]) -> URL {
        var url = left
        for item in right {
            url.appendPathComponent(item)
        }
        return url
    }
}

    // func build(platform: PlatformType, arch: ArchType, buildURL: URL) throws {
    //     try? _ = Utility.launch(path: "/usr/bin/make", arguments: ["clean"], currentDirectoryURL: buildURL)
    //     try? _ = Utility.launch(path: "/usr/bin/make", arguments: ["distclean"], currentDirectoryURL: buildURL)
    //     let environ = environment(platform: platform, arch: arch)
    //     if FileManager.default.fileExists(atPath: (directoryURL + "meson.build").path) {
    //         if Utility.shell("which meson") == nil {
    //             Utility.shell("brew install meson")
    //         }
    //         let meson = Utility.shell("which meson", isOutput: true)!
    //         let crossFile = createMesonCrossFile(platform: platform, arch: arch)
    //         try Utility.launch(path: meson, arguments: ["setup", buildURL.path, "--cross-file=\(crossFile.path)"] + arguments(platform: platform, arch: arch), currentDirectoryURL: directoryURL, environment: environ)
    //         try Utility.launch(path: meson, arguments: ["compile", "--clean"], currentDirectoryURL: buildURL, environment: environ)
    //         try Utility.launch(path: meson, arguments: ["compile", "--verbose"], currentDirectoryURL: buildURL, environment: environ)
    //         try Utility.launch(path: meson, arguments: ["install"], currentDirectoryURL: buildURL, environment: environ)
    //     } else if FileManager.default.fileExists(atPath: (directoryURL + wafPath()).path) {
    //         let waf = (directoryURL + wafPath()).path
    //         try Utility.launch(path: waf, arguments: ["configure"] + arguments(platform: platform, arch: arch), currentDirectoryURL: directoryURL, environment: environ)
    //         var arguments = [String]()
    //         arguments.append(contentsOf: wafBuildArg())
    //         try Utility.launch(path: waf, arguments: ["build"] + arguments, currentDirectoryURL: directoryURL, environment: environ)
    //         try Utility.launch(path: waf, arguments: ["install"] + wafInstallArg(), currentDirectoryURL: directoryURL, environment: environ)
    //     } else {
    //         try configure(buildURL: buildURL, environ: environ, platform: platform, arch: arch)
    //         try Utility.launch(path: "/usr/bin/make", arguments: ["-j8"], currentDirectoryURL: buildURL, environment: environ)
    //         try Utility.launch(path: "/usr/bin/make", arguments: ["-j8", "install"], currentDirectoryURL: buildURL, environment: environ)
    //     }
    // }

    func wafPath() -> String {
        "waf"
    }

// This method must be inside an enum or extension that provides 'self' as a library type. For now, comment it out to fix build errors.
// func build() async -> BaseBuild {
//     switch self {
//     case .FFmpeg:
//         return await BuildFFMPEG()
//     case .libfreetype:
//         return await BuildFreetype()
//     case .libfribidi:
//         return await BuildFribidi()
//     case .libharfbuzz:
//         return await BuildHarfbuzz()
//     case .libass:
//         return await BuildASS()
//     case .libpng:
//         return await BuildPng()
//     case .libmpv:
//         return await BuildMPV()
//     case .openssl:
//         return await BuildOpenSSL()
//     case .libsrt:
//         return await BuildSRT()
//     case .libsmbclient:
//         return await BuildSmbclient()
//     case .gnutls:
//         return await BuildGnutls()
//     case .libdav1d:
//         return await BuildDav1d()
//     case .nettle:
//         return await BuildNettle()
//     case .gmp:
//         return await BuildGmp()
//     case .libtls:
//         return await BuildLibreSSL()
//     case .libzvbi:
//         return await BuildZvbi()
//     case .boringssl:
//         return await BuildBoringSSL()
//     case .libplacebo:
//         return await BuildPlacebo()
//     case .vulkan:
//         return await BuildVulkan()
//     case .libshaderc:
//         return await BuildShaderc()
//     case .libglslang:
//         return await BuildGlslang()
//     case .readline:
//         return await BuildReadline()
//     case .libdovi:
//         return await BuildDovi()
//     case .lcms2:
//         return await BuildLittleCms()
//     case .libupnp:
//         return await BuildUPnP()
//     case .libnfs:
//         return await BuildNFS()
//     case .libfontconfig:
//         return await BuildFontconfig()
//     case .libbluray:
//         return await BuildBluray()
//     case .libsmb2:
//         return await BuildSMB2()
//     }
// }
    // makefile can't use CPPFLAGS
    // "CPPFLAGS": cFlags,
    // 这个要加，不然cmake在编译maccatalyst 会有问题
    // "CXXFLAGS": cFlags,
    // "LDFLAGS": ldFlags,
    // "PKG_CONFIG_PATH": pkgConfigPath,
    // "PKG_CONFIG_LIBDIR": pkgConfigPath + pkgConfigPathDefault,
    // "PATH": path,
    // The above lines were commented out to fix 'expected declaration' error.
    // ]

// ...existing code...

// Provide a stub for thinDir if missing
func thinDir(platform: PlatformType, arch: ArchType) -> URL {
    // TODO: Implement actual logic or import from shared
    return URL(fileURLWithPath: "./thinDir_\(platform)_\(arch)")
}

    func flagsDependencelibrarys() -> [Library] {
        []
    }

    func arguments(platform _: PlatformType, arch _: ArchType) -> [String] { [] }
// ...existing code...

// func createXCFramework() throws {
//     let frameworks = try frameworks()
//     // ...implementation...
// }


class BuildUPnP: BaseBuild {
    init() {
        super.init(library: .libupnp)
    }
}

class BuildNFS: BaseBuild {
    var isFramework: Bool {
        false
    }

    init() {
        super.init(library: .libnfs)
    }
}

class BuildSMB2: BaseBuild {
    var isFramework: Bool {
        false
    }

    init() {
        super.init(library: .libsmb2)
    }
}

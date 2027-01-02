// swift-tools-version: 6.4

import PackageDescription

#if os(Windows)
    // The helpers use POSIX APIs and have no `main` on Windows.
    let testHelperTargets: [Target] = []
#else
    let testHelperTargets: [Target] = [
        .executableTarget(
            name: "iso-9945-test-helper",
            dependencies: [
                .target(name: "ISO 9945 C Library")
            ],
            path: "Tests/Support/POSIX Helper"
        ),
        .executableTarget(
            name: "iso-9945-lock-helper",
            dependencies: [
                .target(name: "ISO 9945 Kernel Lock"),
                .target(name: "ISO 9945 Kernel File"),
                .target(name: "ISO 9945 Kernel Process"),
                .target(name: "ISO 9945 Kernel Thread"),
                .target(name: "ISO 9945"),
            ],
            path: "Tests/Support/Lock Helper"
        ),
    ]
#endif

let package = Package(
    name: "iso-9945",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [

        .library(
            name: "ISO 9945",
            targets: ["ISO 9945"]
        ),

        .library(
            name: "ISO 9945 Kernel File",
            targets: ["ISO 9945 Kernel File"]
        ),
        .library(
            name: "ISO 9945 Kernel Directory",
            targets: ["ISO 9945 Kernel Directory"]
        ),
        .library(
            name: "ISO 9945 Kernel Lock",
            targets: ["ISO 9945 Kernel Lock"]
        ),
        .library(
            name: "ISO 9945 Kernel Socket Address",
            targets: ["ISO 9945 Kernel Socket Address"]
        ),
        .library(
            name: "ISO 9945 Kernel Socket",
            targets: ["ISO 9945 Kernel Socket"]
        ),
        .library(
            name: "ISO 9945 Kernel Memory",
            targets: ["ISO 9945 Kernel Memory"]
        ),
        .library(
            name: "ISO 9945 Kernel Signal",
            targets: ["ISO 9945 Kernel Signal"]
        ),
        .library(
            name: "ISO 9945 Kernel Process",
            targets: ["ISO 9945 Kernel Process"]
        ),
        .library(
            name: "ISO 9945 Kernel Thread",
            targets: ["ISO 9945 Kernel Thread"]
        ),
        .library(
            name: "ISO 9945 Kernel Terminal",
            targets: ["ISO 9945 Kernel Terminal"]
        ),
        .library(
            name: "ISO 9945 Kernel Environment",
            targets: ["ISO 9945 Kernel Environment"]
        ),
        .library(
            name: "ISO 9945 Kernel Clock",
            targets: ["ISO 9945 Kernel Clock"]
        ),
        .library(
            name: "ISO 9945 Kernel Time",
            targets: ["ISO 9945 Kernel Time"]
        ),
        .library(
            name: "ISO 9945 Kernel System",
            targets: ["ISO 9945 Kernel System"]
        ),

        .library(
            name: "ISO 9945 C Library",
            targets: ["ISO 9945 C Library"]
        ),

        .library(
            name: "ISO 9945 Kernel Identity",
            targets: ["ISO 9945 Kernel Identity"]
        ),

        .library(
            name: "ISO 9945 Kernel Poll",
            targets: ["ISO 9945 Kernel Poll"]
        ),

        .library(
            name: "ISO 9945 Glob",
            targets: ["ISO 9945 Glob"]
        ),

        .library(
            name: "ISO 9945 Loader",
            targets: ["ISO 9945 Loader"]
        ),

        .library(
            name: "ISO 9945 Utility",
            targets: ["ISO 9945 Utility"]
        ),

        .library(
            name: "ISO 9945 Kernel Test Support",
            targets: ["ISO 9945 Kernel Test Support"]
        ),
        .library(
            name: "ISO 9945 Utility Coder",
            targets: ["ISO 9945 Utility Coder"]
        ),
        .library(
            name: "ISO 9945 Shell Command Language",
            targets: ["ISO 9945 Shell Command Language"]
        ),
        .library(
            name: "ISO 9945 Utility Write",
            targets: ["ISO 9945 Utility Write"]
        ),
        .library(
            name: "ISO 9945 Utility Syntax",
            targets: ["ISO 9945 Utility Syntax"]
        ),
        .library(
            name: "ISO 9945 Utility Syntax Test Support",
            targets: ["ISO 9945 Utility Syntax Test Support"]
        ),
    ],
    traits: [
        .trait(name: "Coder", description: "Coder integration for utility invocations and file names"),
        .trait(name: "Loader", description: "Dynamic library loader (dlopen/dlsym)"),
        .trait(name: "File", description: "Files, descriptors and their I/O"),
        .trait(name: "Socket", description: "Sockets", enabledTraits: ["File"]),
        .trait(name: "Directory", description: "Directory streams"),
        .trait(name: "Environment", description: "The process environment"),
        .trait(name: "Lock", description: "File locks", enabledTraits: ["Clock"]),
        .trait(name: "Clock", description: "Clocks"),
        .trait(name: "Terminal", description: "Terminal streams and modes"),
        .trait(name: "ShellCommandLanguage", description: "A reader of shell command text and the expansion of what is known without running it"),
        .trait(name: "UtilitySyntax", description: "The Utility Syntax Guidelines and their tokenizer"),
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/standard-library-extensions", branch: "main"),
        .package(url: "https://github.com/rule-codes/iso-publications", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-768", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-791", branch: "main"),
        .package(
            url: "https://github.com/rule-codes/carrier",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/tagged",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/loader",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/string",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/clock",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/time",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/binary",
            branch: "main",
            traits: ["Serializer"]
        ),
        .package(
            url: "https://github.com/rule-codes/space",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/terminal",
            branch: "main",
            traits: ["Error", "Input"]
        ),
        .package(
            url: "https://github.com/rule-codes/error",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/path",
            branch: "main"
        ),
        .package(url: "https://github.com/rule-codes/memory", branch: "main", traits: ["Lock", "Map", "Shared", "Cursor", "MemorySmall", "MemoryAllocatorArena", "MemoryInline"]),
        .package(
            url: "https://github.com/rule-codes/ascii",
            branch: "main",
            traits: ["Parser", "Serializer"]
        ),
        .package(
            url: "https://github.com/rule-codes/cpu",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/cardinal",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/either",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/pair",
            branch: "main"
        ),
        .package(url: "https://github.com/rule-codes/checkpoint", branch: "main"),
        .package(url: "https://github.com/rule-codes/coder", branch: "main"),
        .package(url: "https://github.com/rule-codes/cursor", branch: "main"),
        .package(url: "https://github.com/rule-codes/index", branch: "main"),
        .package(url: "https://github.com/rule-codes/text", branch: "main"),
        .package(
            url: "https://github.com/rule-codes/parser",
            branch: "main",
            traits: [
                .trait(name: "Append", condition: .when(traits: ["Coder"])), .trait(name: "Either", condition: .when(traits: ["Coder"])), .trait(name: "Iterator", condition: .when(traits: ["Coder"])),
                .trait(name: "IteratorLeaves", condition: .when(traits: ["Coder"])), .trait(name: "Map", condition: .when(traits: ["Coder"])),
                .trait(name: "Product", condition: .when(traits: ["Coder"])), .trait(name: "Skip", condition: .when(traits: ["Coder"])),
            ]
        ),
        .package(url: "https://github.com/rule-codes/serializer", branch: "main"),
        .package(url: "https://github.com/rule-codes/product", branch: "main", traits: ["Macro"]),
    ],
    targets: [
        .target(
            name: "ISO 9945 Utility Coder",
            dependencies: [
                .target(name: "ISO 9945"),
                .target(name: "ISO 9945 Utility"),
                .product(name: "Checkpoint", package: "checkpoint", condition: .when(traits: ["Coder"])),
                .product(name: "Coder", package: "coder", condition: .when(traits: ["Coder"])),
                .product(name: "Cursor", package: "cursor", condition: .when(traits: ["Coder"])),
                .product(name: "Parser", package: "parser", condition: .when(traits: ["Coder"])),
                .product(name: "Serializer", package: "serializer", condition: .when(traits: ["Coder"])),
            ]
        ),
        .testTarget(
            name: "ISO 9945 Utility Coder Tests",
            dependencies: [
                .target(name: "ISO 9945 Utility Coder"),
                .target(name: "ISO 9945"),
                .target(name: "ISO 9945 Utility"),
                .product(name: "Coder", package: "coder", condition: .when(traits: ["Coder"])),
                .product(name: "Parser", package: "parser", condition: .when(traits: ["Coder"])),
                .product(name: "Serializer", package: "serializer", condition: .when(traits: ["Coder"])),
            ]
        ),

        .target(
            name: "ISO 9945 Shell Command Language",
            dependencies: [
                .target(name: "ISO 9945", condition: .when(traits: ["ShellCommandLanguage"])),
                .target(name: "ISO 9945 Glob", condition: .when(traits: ["ShellCommandLanguage"])),
                .product(name: "Path", package: "path", condition: .when(traits: ["ShellCommandLanguage"])),
            ]
        ),
        .testTarget(
            name: "ISO 9945 Shell Command Language Tests",
            dependencies: [
                .target(name: "ISO 9945 Shell Command Language"),
                .product(name: "Path", package: "path", condition: .when(traits: ["ShellCommandLanguage"])),
                .product(name: "Standard Library Extensions Test Support", package: "standard-library-extensions", condition: .when(traits: ["ShellCommandLanguage"])),
            ]
        ),

        .target(
            name: "ISO 9945 Utility Write",
            dependencies: [
                .target(name: "ISO 9945 Shell Command Language"),
                .target(name: "ISO 9945 Utility", condition: .when(traits: ["ShellCommandLanguage"])),
                .product(name: "Path", package: "path", condition: .when(traits: ["ShellCommandLanguage"])),
            ]
        ),
        .testTarget(
            name: "ISO 9945 Utility Write Tests",
            dependencies: [.target(name: "ISO 9945 Utility Write")]
        ),

        .target(
            name: "ISO 9945 Utility Syntax",
            dependencies: [
                .target(name: "ISO 9945", condition: .when(traits: ["UtilitySyntax"])),
                .product(name: "Index", package: "index", condition: .when(traits: ["UtilitySyntax"])),
                .product(name: "Parser", package: "parser", condition: .when(traits: ["UtilitySyntax"])),
                .product(name: "Text", package: "text", condition: .when(traits: ["UtilitySyntax"])),
            ]
        ),
        .target(
            name: "ISO 9945 Utility Syntax Test Support",
            dependencies: [
                .target(name: "ISO 9945 Utility Syntax"),
                .product(name: "Index Test Support", package: "index", condition: .when(traits: ["UtilitySyntax"])),
            ],
            path: "Tests/Utility Syntax Support"
        ),
        .testTarget(
            name: "ISO 9945 Utility Syntax Tests",
            dependencies: [
                .target(name: "ISO 9945 Utility Syntax"),
                .target(name: "ISO 9945 Utility Syntax Test Support"),
            ]
        ),

        .target(
            name: "ISO 9945",
            dependencies: [
                .target(name: "ISO 9945 C Library"),
                .product(name: "ISO", package: "iso-publications"),
                .product(name: "Memory", package: "memory"),
                .product(
                    name: "Memory Allocation",
                    package: "memory"
                ),
                .product(name: "Path", package: "path"),
                .product(name: "Error", package: "error"),
                .product(name: "Carrier", package: "carrier"),
                .product(name: "Tagged", package: "tagged"),
                .product(name: "Time", package: "time"),
                .product(name: "Binary", package: "binary"),
                .product(name: "Space", package: "space"),
                .product(name: "CPU", package: "cpu"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "ASCII", package: "ascii"),
                .product(name: "String", package: "string"),
                .product(name: "Product Macro", package: "product"),
            ]
        ),

        .target(
            name: "ISO 9945 C Library",
            dependencies: []
        ),

        .target(
            name: "ISO 9945 Process Shims",
            dependencies: []
        ),
        .target(
            name: "ISO 9945 Shims",
            dependencies: [],
            // Darwin's headers are read as a module, which sees a define of the compiler and none of the file.
            cSettings: [.define("__APPLE_USE_RFC_3542")]
        ),

        .target(
            name: "ISO 9945 Kernel File",
            dependencies: [
                .target(name: "ISO 9945 C Library"),
                .product(name: "Standard Library Extensions Span", package: "standard-library-extensions"),
                .target(name: "ISO 9945"),
                .target(
                    name: "ISO 9945 Shims",
                    condition: .when(platforms: [.macOS, .iOS, .tvOS, .watchOS, .visionOS, .linux])
                ),
                .product(name: "Path", package: "path"),
                .product(name: "Either", package: "either"),
                .product(name: "Pair", package: "pair"),
                .product(name: "String", package: "string"),
                .product(name: "Tagged", package: "tagged"),
                .product(name: "Binary", package: "binary"),
                .product(name: "Coder", package: "coder", condition: .when(traits: ["Coder"])),
            ]
        ),

        .target(
            name: "ISO 9945 Kernel Directory",
            dependencies: [
                .target(name: "ISO 9945 C Library"),
                .target(name: "ISO 9945"),
                .product(name: "String", package: "string", condition: .when(traits: ["Directory"])),
            ]
        ),

        .target(
            name: "ISO 9945 Kernel Lock",
            dependencies: [
                .product(name: "Standard Library Extensions", package: "standard-library-extensions", condition: .when(traits: ["Lock"])),
                .target(name: "ISO 9945 C Library"),
                .target(name: "ISO 9945"),
                .target(name: "ISO 9945 Kernel Clock"),
                .target(name: "ISO 9945 Kernel System"),
                .product(name: "Clock", package: "clock", condition: .when(traits: ["Lock"])),
            ]
        ),

        .target(
            name: "ISO 9945 Kernel Socket Address",
            dependencies: [
                .target(name: "ISO 9945 C Library"),
                .target(name: "ISO 9945"),
                .product(name: "IETF RFC 768", package: "ietf-rfc-768"),
                .product(name: "IETF RFC 791", package: "ietf-rfc-791"),
                .product(name: "Product Macro", package: "product"),
            ]
        ),

        .target(
            name: "ISO 9945 Kernel Socket",
            dependencies: [
                .target(name: "ISO 9945 C Library"),
                .product(name: "Standard Library Extensions Span", package: "standard-library-extensions", condition: .when(traits: ["Socket"])),
                .target(name: "ISO 9945"),
                .target(name: "ISO 9945 Kernel File"),
                .target(name: "ISO 9945 Kernel Poll"),
                .target(name: "ISO 9945 Kernel Socket Address"),
                .target(
                    name: "ISO 9945 Shims",
                    condition: .when(platforms: [.macOS, .iOS, .tvOS, .watchOS, .visionOS, .linux])
                ),
                .product(name: "Pair", package: "pair", condition: .when(traits: ["Socket"])),
            ]
        ),

        .target(
            name: "ISO 9945 Kernel Memory",
            dependencies: [
                .target(name: "ISO 9945 C Library"),
                .target(name: "ISO 9945"),
                .target(
                    name: "ISO 9945 Shims",
                    condition: .when(platforms: [.macOS, .iOS, .tvOS, .watchOS, .visionOS, .linux])
                ),
                .product(name: "Memory", package: "memory"),
            ]
        ),

        .target(
            name: "ISO 9945 Kernel Signal",
            dependencies: [
                .target(name: "ISO 9945 C Library"),
                .target(name: "ISO 9945"),
            ]
        ),

        .target(
            name: "ISO 9945 Kernel Process",
            dependencies: [
                .target(name: "ISO 9945 C Library"),
                .target(name: "ISO 9945"),
                .target(
                    name: "ISO 9945 Process Shims",
                    condition: .when(platforms: [.macOS, .iOS, .tvOS, .watchOS, .visionOS, .linux])
                ),
                .product(name: "Path", package: "path"),
            ]
        ),

        .target(
            name: "ISO 9945 Kernel Thread",
            dependencies: [
                .target(name: "ISO 9945 C Library"),
                .target(name: "ISO 9945"),
                .product(name: "Error", package: "error"),
            ],
            swiftSettings: [
                .enableExperimentalFeature("BuiltinModule"),
                .enableExperimentalFeature("RawLayout"),
            ]
        ),

        .target(
            name: "ISO 9945 Kernel Terminal",
            dependencies: [
                .target(name: "ISO 9945 C Library"),
                .target(name: "ISO 9945"),
                .target(
                    name: "ISO 9945 Shims",
                    condition: .when(platforms: [.macOS, .iOS, .tvOS, .watchOS, .visionOS, .linux])
                ),
                .product(name: "Terminal", package: "terminal", condition: .when(traits: ["Terminal"])),
                .product(name: "Terminal Error", package: "terminal", condition: .when(traits: ["Terminal"])),
                .product(name: "Error", package: "error", condition: .when(traits: ["Terminal"])),
            ]
        ),

        .target(
            name: "ISO 9945 Kernel Environment",
            dependencies: [
                .target(name: "ISO 9945 C Library"),
                .target(name: "ISO 9945"),
                .target(name: "ISO 9945 Shims"),
                .product(name: "String", package: "string", condition: .when(traits: ["Environment"])),
            ]
        ),

        .target(
            name: "ISO 9945 Kernel Clock",
            dependencies: [
                .target(name: "ISO 9945 C Library"),
                .target(name: "ISO 9945"),
                .target(
                    name: "ISO 9945 Shims",
                    condition: .when(platforms: [.macOS, .iOS, .tvOS, .watchOS, .visionOS, .linux])
                ),
                .product(name: "Clock", package: "clock"),
            ]
        ),

        .target(
            name: "ISO 9945 Kernel Time",
            dependencies: [
                .target(name: "ISO 9945 C Library"),
                .target(name: "ISO 9945"),
                .product(name: "Time", package: "time"),
            ]
        ),

        .target(
            name: "ISO 9945 Kernel System",
            dependencies: [
                .target(name: "ISO 9945 C Library"),
                .target(name: "ISO 9945"),
                .product(name: "CPU", package: "cpu"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Error", package: "error"),
                .product(name: "Memory", package: "memory"),
                .product(name: "Product Macro", package: "product"),
            ]
        ),

        .target(
            name: "ISO 9945 Kernel Identity",
            dependencies: [
                .target(name: "ISO 9945 C Library"),
                .target(name: "ISO 9945"),
            ]
        ),

        .target(
            name: "ISO 9945 Kernel Poll",
            dependencies: [
                .target(name: "ISO 9945 C Library"),
                .target(name: "ISO 9945"),
            ]
        ),

        .target(
            name: "ISO 9945 Glob",
            dependencies: [
                .target(name: "ISO 9945 C Library"),
                .target(name: "ISO 9945"),
                .target(
                    name: "ISO 9945 Shims",
                    condition: .when(platforms: [.macOS, .iOS, .tvOS, .watchOS, .visionOS, .linux])
                ),
                .product(name: "String", package: "string"),
            ]
        ),

        .target(
            name: "ISO 9945 Loader",
            dependencies: [
                .target(name: "ISO 9945 C Library"),
                .target(name: "ISO 9945"),
                .target(
                    name: "ISO 9945 Shims",
                    condition: .when(platforms: [.macOS, .iOS, .tvOS, .watchOS, .visionOS, .linux])
                ),
                .product(name: "Loader", package: "loader", condition: .when(traits: ["Loader"])),
                .product(name: "String", package: "string", condition: .when(traits: ["Loader"])),
            ]
        ),

        .target(
            name: "ISO 9945 Utility",
            dependencies: [
                .target(name: "ISO 9945")
            ]
        ),

        .testTarget(
            name: "ISO 9945 Utility Tests",
            dependencies: [
                .target(name: "ISO 9945"),
                .target(name: "ISO 9945 Utility"),
            ]
        ),

        .target(
            name: "ISO 9945 Kernel Test Support",
            dependencies: [
                .target(name: "ISO 9945 C Library"),
                .target(name: "ISO 9945"),
                .target(name: "ISO 9945 Kernel File"),
                .target(name: "ISO 9945 Kernel Directory"),
                .target(name: "ISO 9945 Kernel Lock"),
                .target(name: "ISO 9945 Kernel Socket Address"),
                .target(name: "ISO 9945 Kernel Socket"),
                .target(name: "ISO 9945 Kernel Memory"),
                .target(name: "ISO 9945 Kernel Signal"),
                .target(name: "ISO 9945 Kernel Process"),
                .target(name: "ISO 9945 Kernel Thread"),
                .target(name: "ISO 9945 Kernel Terminal"),
                .target(name: "ISO 9945 Kernel Environment"),
                .target(name: "ISO 9945 Kernel Clock"),
                .target(name: "ISO 9945 Kernel Time"),
                .target(name: "ISO 9945 Kernel System"),
                .target(name: "ISO 9945 Kernel Poll"),
                .target(name: "ISO 9945 Kernel Identity"),
                .product(name: "String Test Support", package: "string", condition: .when(traits: ["Environment"])),
            ],
            path: "Tests/Support",
            exclude: ["Lock Helper", "POSIX Helper"]
        ),

        .testTarget(
            name: "ISO 9945 Tests",
            dependencies: [
                .target(name: "ISO 9945 C Library"),
                .target(name: "ISO 9945"),
                .target(name: "ISO 9945 Kernel Test Support"),
                .product(name: "Error", package: "error"),
                .product(name: "Path", package: "path"),
                .target(name: "ISO 9945 Kernel File"),
                .target(name: "ISO 9945 Kernel Lock"),
                .product(name: "Tagged", package: "tagged"),
                .product(name: "Memory", package: "memory"),
                .product(name: "String", package: "string"),
                .product(name: "Standard Library Extensions Span", package: "standard-library-extensions", condition: .when(traits: ["Environment"])),
                .product(name: "Standard Library Extensions Test Support", package: "standard-library-extensions"),
            ]
        ),
        .testTarget(
            name: "ISO 9945 Glob Tests",
            dependencies: [
                .target(name: "ISO 9945 Glob"),
                .target(name: "ISO 9945 Kernel Test Support"),
                .product(name: "Path", package: "path"),
                .product(name: "Tagged", package: "tagged"),
            ]
        ),
        .testTarget(
            name: "ISO 9945 Kernel Directory Tests",
            dependencies: [
                .target(name: "ISO 9945"),
                .target(name: "ISO 9945 C Library"),
                .target(name: "ISO 9945 Kernel Directory"),
                .target(name: "ISO 9945 Kernel Test Support"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Path", package: "path"),
                .product(name: "String", package: "string"),
            ]
        ),
        .testTarget(
            name: "ISO 9945 Kernel Poll Tests",
            dependencies: [
                .target(name: "ISO 9945"),
                .target(name: "ISO 9945 C Library"),
                .target(name: "ISO 9945 Kernel Poll"),
            ]
        ),
        .testTarget(
            name: "ISO 9945 Kernel Clock Tests",
            dependencies: [
                .target(name: "ISO 9945 Kernel Clock"),
                .target(name: "ISO 9945 Kernel Test Support"),
                .product(name: "Clock", package: "clock"),
                .product(name: "Standard Library Extensions Test Support", package: "standard-library-extensions"),
            ]
        ),
        .testTarget(
            name: "ISO 9945 Kernel Environment Tests",
            dependencies: [
                .target(name: "ISO 9945 Kernel Environment"),
                .target(name: "ISO 9945 Kernel Test Support"),
                .product(name: "Error", package: "error"),
                .product(name: "Path", package: "path"),
                .target(name: "ISO 9945 C Library"),
                .target(name: "ISO 9945"),
                .product(name: "String", package: "string"),
                .product(name: "Tagged", package: "tagged", condition: .when(traits: ["Environment"])),
                .product(name: "Standard Library Extensions Test Support", package: "standard-library-extensions"),
            ]
        ),
        .testTarget(
            name: "ISO 9945 Kernel File Tests",
            dependencies: [
                .target(name: "ISO 9945 C Library"),
                .target(name: "ISO 9945 Kernel File"),
                .target(name: "ISO 9945 Kernel Test Support"),
                .product(name: "Error", package: "error"),
                .product(name: "Path", package: "path"),
                .product(name: "Time", package: "time"),
                .target(name: "ISO 9945"),
                .product(name: "String", package: "string"),
                .product(name: "Tagged", package: "tagged"),
                .product(name: "Coder", package: "coder", condition: .when(traits: ["Coder"])),
            ]
        ),
        .testTarget(
            name: "ISO 9945 Kernel Identity Tests",
            dependencies: [
                .target(name: "ISO 9945 C Library"),
                .target(name: "ISO 9945 Kernel Identity"),
                .target(name: "ISO 9945 Kernel Test Support"),
                .target(name: "ISO 9945"),
                .product(name: "Error", package: "error"),
                .product(name: "Tagged", package: "tagged"),
                .product(name: "Standard Library Extensions Test Support", package: "standard-library-extensions"),
            ]
        ),
        .testTarget(
            name: "ISO 9945 Kernel Lock Tests",
            dependencies: [
                .target(name: "ISO 9945 Kernel Lock"),
                .target(name: "ISO 9945 Kernel Test Support"),
                .product(name: "Error", package: "error"),
                .product(name: "Path", package: "path"),
                .target(name: "ISO 9945"),
                .product(name: "Clock", package: "clock", condition: .when(traits: ["Lock"])),
                .product(name: "Tagged", package: "tagged", condition: .when(traits: ["Lock"])),
                .product(name: "Memory", package: "memory", condition: .when(traits: ["Lock"])),
            ]
        ),
        .testTarget(
            name: "ISO 9945 Kernel Memory Tests",
            dependencies: [
                .target(name: "ISO 9945 Kernel Memory"),
                .target(name: "ISO 9945 Kernel Test Support"),
                .product(name: "Error", package: "error"),
                .product(name: "Path", package: "path"),
                .target(name: "ISO 9945 C Library"),
                .target(name: "ISO 9945"),
                .product(name: "Tagged", package: "tagged"),
                .product(name: "Memory", package: "memory"),
                .product(name: "Standard Library Extensions Test Support", package: "standard-library-extensions"),
            ]
        ),
        .testTarget(
            name: "ISO 9945 Kernel Process Tests",
            dependencies: [
                .target(name: "ISO 9945 C Library"),
                .product(name: "String", package: "string"),
                .target(name: "ISO 9945 Kernel Process"),
                .target(name: "ISO 9945 Kernel Test Support"),
                .product(name: "Error", package: "error"),
                .product(name: "Path", package: "path"),
                .target(name: "ISO 9945"),
                .product(name: "Tagged", package: "tagged"),
                .product(name: "Standard Library Extensions Test Support", package: "standard-library-extensions"),
            ]
        ),
        .testTarget(
            name: "ISO 9945 Kernel Signal Tests",
            dependencies: [
                .target(name: "ISO 9945 Kernel Signal"),
                .target(name: "ISO 9945 Kernel Test Support"),
                .product(name: "Error", package: "error"),
                .product(name: "Path", package: "path"),
                .target(name: "ISO 9945 C Library"),
                .product(name: "Tagged", package: "tagged"),
                .product(name: "Standard Library Extensions Test Support", package: "standard-library-extensions"),
            ]
        ),
        .testTarget(
            name: "ISO 9945 Kernel Socket Tests",
            dependencies: [
                .target(name: "ISO 9945 C Library"),
                .target(name: "ISO 9945"),
                .target(name: "ISO 9945 Kernel Socket"),
                .target(name: "ISO 9945 Kernel Socket Address"),
                .target(name: "ISO 9945 Kernel File"),
                .product(name: "Standard Library Extensions Test Support", package: "standard-library-extensions"),
            ]
        ),
        .testTarget(
            name: "ISO 9945 Kernel Socket Address Tests",
            dependencies: [
                .target(name: "ISO 9945 Kernel Socket Address"),
                .target(name: "ISO 9945 Kernel Test Support"),
            ]
        ),
        .testTarget(
            name: "ISO 9945 Kernel System Tests",
            dependencies: [
                .target(name: "ISO 9945 C Library"),
                .target(name: "ISO 9945 Kernel System"),
                .target(name: "ISO 9945 Kernel Test Support"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Error", package: "error"),
                .product(name: "Tagged", package: "tagged"),
                .product(name: "Standard Library Extensions Test Support", package: "standard-library-extensions"),
            ]
        ),
        .testTarget(
            name: "ISO 9945 Kernel Terminal Tests",
            dependencies: [
                .target(name: "ISO 9945 C Library"),
                .target(name: "ISO 9945 Kernel Terminal"),
                .target(name: "ISO 9945 Kernel Test Support"),
                .product(name: "Error", package: "error"),
                .product(name: "Path", package: "path"),
                .target(name: "ISO 9945"),
                .target(name: "ISO 9945 Kernel File"),
                .product(name: "Tagged", package: "tagged", condition: .when(traits: ["Terminal"])),
                .product(name: "Terminal", package: "terminal", condition: .when(traits: ["Terminal"])),
                .product(name: "Standard Library Extensions Test Support", package: "standard-library-extensions"),
            ]
        ),
        .testTarget(
            name: "ISO 9945 Kernel Thread Tests",
            dependencies: [
                .target(name: "ISO 9945 C Library"),
                .target(name: "ISO 9945 Kernel Thread"),
                .target(name: "ISO 9945 Kernel Test Support"),
                .product(name: "Error", package: "error"),
                .product(name: "Path", package: "path"),
                .product(name: "Tagged", package: "tagged"),
                .product(name: "Standard Library Extensions Test Support", package: "standard-library-extensions"),
            ]
        ),
        .testTarget(
            name: "ISO 9945 Kernel Time Tests",
            dependencies: [
                .target(name: "ISO 9945 C Library"),
                .target(name: "ISO 9945 Kernel Time"),
                .target(name: "ISO 9945 Kernel Test Support"),
                .product(name: "Time", package: "time"),
                .product(name: "Standard Library Extensions Test Support", package: "standard-library-extensions"),
            ]
        ),
        .testTarget(
            name: "ISO 9945 Loader Tests",
            dependencies: [
                .target(name: "ISO 9945 C Library"),
                .target(name: "ISO 9945 Loader"),
                .target(name: "ISO 9945 Kernel Test Support"),
                .product(name: "Loader", package: "loader", condition: .when(traits: ["Loader"])),
                .product(name: "String", package: "string"),
                .target(name: "ISO 9945"),
                .product(name: "Standard Library Extensions Test Support", package: "standard-library-extensions"),
            ]
        ),
    ] + testHelperTargets,
    swiftLanguageModes: [.v6]
)

for target in package.targets where ![.system, .binary, .plugin, .macro].contains(target.type) {
    target.swiftSettings =
        (target.swiftSettings ?? []) + [
            .strictMemorySafety(),
            .enableUpcomingFeature("ExistentialAny"),
            .enableUpcomingFeature("InternalImportsByDefault"),
            .enableUpcomingFeature("MemberImportVisibility"),
            .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
            .enableUpcomingFeature("InferIsolatedConformances"),
            .enableExperimentalFeature("Lifetimes"),
            .treatAllWarnings(as: .error),
        ]
}

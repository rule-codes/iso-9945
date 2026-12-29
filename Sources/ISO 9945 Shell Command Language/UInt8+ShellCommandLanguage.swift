#if ShellCommandLanguage
    extension UInt8 {

        static let space = UInt8(ascii: " ")
        static let tab = UInt8(ascii: "\t")
        static let newline = UInt8(ascii: "\n")
        static let carriageReturn = UInt8(ascii: "\r")
        static let backslash = UInt8(ascii: "\\")
        static let apostrophe = UInt8(ascii: "'")
        static let quote = UInt8(ascii: "\"")
        static let backquote = UInt8(ascii: "`")
        static let dollar = UInt8(ascii: "$")
        static let hash = UInt8(ascii: "#")
        static let ampersand = UInt8(ascii: "&")
        static let pipe = UInt8(ascii: "|")
        static let semicolon = UInt8(ascii: ";")
        static let less = UInt8(ascii: "<")
        static let greater = UInt8(ascii: ">")
        static let opening = UInt8(ascii: "(")
        static let closing = UInt8(ascii: ")")
        static let leftBrace = UInt8(ascii: "{")
        static let rightBrace = UInt8(ascii: "}")
        static let equals = UInt8(ascii: "=")
        static let plus = UInt8(ascii: "+")
        static let exclamation = UInt8(ascii: "!")

        var isDigit: Swift::Bool {
            self >= UInt8(ascii: "0") && self <= UInt8(ascii: "9")
        }

        var isLetter: Swift::Bool {
            let lowercased = self | 0x20
            return lowercased >= UInt8(ascii: "a") && lowercased <= UInt8(ascii: "z")
        }

        var isName: Swift::Bool {
            isDigit || isLetter || self == UInt8(ascii: "_")
        }

        var isSpecialParameter: Swift::Bool {
            "@*#?-$!".utf8.contains(self)
        }

        var isDelimiter: Swift::Bool {
            switch self {
            case .space, .tab, .newline, .carriageReturn, .ampersand, .pipe, .semicolon, .less, .greater, .opening, .closing: true
            default: false
            }
        }
    }
#endif

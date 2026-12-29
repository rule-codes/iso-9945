#if ShellCommandLanguage
    extension ISO.`9945`.ShellCommandLanguage.Redirection {

        public enum Operator: Sendable, Hashable, CaseIterable {

            case input

            case output

            case append

            case clobber

            case readWrite

            case duplicateInput

            case duplicateOutput

            case hereDocument

            case hereDocumentStrippingTabs

            case hereString

            case outputAndError

            case appendOutputAndError
        }
    }

    extension ISO.`9945`.ShellCommandLanguage.Redirection.Operator {

        static let longerFirst = allCases.filter { $0.symbol.utf8.count > 1 }.sorted { $0.symbol.utf8.count > $1.symbol.utf8.count }

        public var symbol: Swift::String {
            switch self {
            case .input: "<"
            case .output: ">"
            case .append: ">>"
            case .clobber: ">|"
            case .readWrite: "<>"
            case .duplicateInput: "<&"
            case .duplicateOutput: ">&"
            case .hereDocument: "<<"
            case .hereDocumentStrippingTabs: "<<-"
            case .hereString: "<<<"
            case .outputAndError: "&>"
            case .appendOutputAndError: "&>>"
            }
        }

        var isBash: Swift::Bool {
            switch self {
            case .hereString, .outputAndError, .appendOutputAndError: true
            default: false
            }
        }
    }
#endif

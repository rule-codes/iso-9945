#if File
    public import String
    public import Binary

    extension ISO.`9945` {

        @frozen
        public struct Filename: Hashable, Sendable {

            @usableFromInline
            internal var _units: Path.Small<256>

            @inlinable
            internal init(_units units: Path.Small<256>) {
                self._units = units
            }
        }
    }

    extension ISO.`9945`.Filename {

        public static var separator: Path.Char { 0x2F }

    }

    extension ISO.`9945`.Filename.Error: CustomStringConvertible {

        public var description: Swift::String {
            switch self {
            case .empty: return "Component is empty"
            case .containsPathSeparator: return "Component contains path separator"
            case .containsControlCharacters: return "Component contains control characters"
            case .containsInteriorNUL: return "Component contains interior NUL byte"
            case .invalidUTF8: return "Component contains invalid UTF-8"
            }
        }
    }

    extension ISO.`9945`.Filename {

        @inlinable
        public init(_ string: Swift::String) throws(Error) {
            guard !string.isEmpty else { throw .empty }
            for byte in string.utf8 {
                if byte == 0 { throw .containsInteriorNUL }
                if byte == UInt8(ascii: "/") { throw .containsPathSeparator }
                if byte < 0x20 || byte == 0x7F { throw .containsControlCharacters }
            }
            do throws(Path.Error) {
                self.init(_units: try Path.Small<256>(validating: string))
            } catch {
                preconditionFailure("text already checked: \(error)")
            }
        }

        @inlinable
        public init(platformNative codeUnits: [Path.Char]) throws(Error) {
            guard !codeUnits.isEmpty else { throw .empty }
            if codeUnits.contains(0) { throw .containsInteriorNUL }
            if codeUnits.contains(Self.separator) { throw .containsPathSeparator }
            guard Swift::String(validating: codeUnits, as: UTF8.self) != nil else {
                throw .invalidUTF8
            }
            self.init(unchecked: codeUnits.span)
        }

        @inlinable
        public init(unchecked units: Swift::Span<Path.Char>) {
            self.init(_units: Path.Small<256>(units))
        }

        @inlinable
        public init(unchecked string: Swift::String) {
            do throws(Path.Error) {
                self.init(_units: try Path.Small<256>(validating: string))
            } catch {
                preconditionFailure("not a filename: \(string) (\(error))")
            }
        }
    }

    extension ISO.`9945`.Filename {

        @inlinable
        public var string: Swift::String { _units.string }

        @inlinable
        public var count: Int { _units.count }

        @inlinable
        public var view: Path.Borrowed {
            @_lifetime(borrow self) borrowing get {
                let pointer = unsafe _units.view.pointer
                let view = unsafe Path.Borrowed(pointer, count: Cardinal(UInt(_units.count)))
                return unsafe _overrideLifetime(view, borrowing: self)
            }
        }
    }

    extension Swift::String {

        @inlinable
        public init(_ filename: ISO.`9945`.Filename) {
            self = filename.string
        }
    }

    extension ISO.`9945`.Filename: CustomStringConvertible, CustomDebugStringConvertible {

        public var description: Swift::String { string }

        public var debugDescription: Swift::String {
            let prefix = "ISO.`9945`.Filename(\""
            let suffix = "\")"
            let name = string
            var result = Swift::String()
            result.reserveCapacity(prefix.utf8.count + name.utf8.count + suffix.utf8.count)
            result += prefix
            result += name
            result += suffix
            return result
        }
    }

    extension ISO.`9945`.Filename: Binary.Serializable {

        @inlinable
        public static func serialize<Buffer: RangeReplaceableCollection>(
            _ filename: borrowing Self,
            into buffer: inout Buffer
        ) where Buffer.Element == Byte {
            let view = filename.view
            let units = unsafe UnsafeBufferPointer(start: view.pointer, count: filename.count)
            unsafe buffer.append(contentsOf: units.lazy.map(Byte.init(bitPattern:)))
        }
    }
#endif

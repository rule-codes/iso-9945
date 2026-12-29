#if File
    public import String
    extension Path.`Protocol` where Self: ~Copyable {

        @inlinable
        public init(_ string: Swift::String) throws(Path.Error) {
            try self.init(validating: string)
        }
    }

    extension Path.`Protocol` where Self: ~Copyable {

        @inlinable
        public var isAbsolute: Bool {
            unsafe view.count > 0 && view.pointer[0] == ISO.`9945`.Filename.separator
        }

        @inlinable
        public var isRelative: Bool { !isAbsolute }

        @inlinable
        public var isRoot: Bool {
            unsafe view.count == 1 && view.pointer[0] == ISO.`9945`.Filename.separator
        }

        @inlinable
        public var endsWithSeparator: Bool {
            unsafe UnsafeBufferPointer(start: view.pointer, count: view.count).last == ISO.`9945`.Filename.separator
        }
    }

    extension Path.`Protocol` where Self: ~Copyable {

        @inlinable
        public var parent: Self? {
            guard let separator = _lastSeparator(before: view.count) else { return nil }
            if separator == 0 {
                if view.count == 1 { return nil }
                return prefix(1)
            }
            return prefix(Cardinal(UInt(separator)))
        }

        @inlinable
        public var lastComponent: ISO.`9945`.Filename? {
            let end = _lastNonSeparator(before: view.count)
            guard end > 0 else { return nil }
            return ISO.`9945`.Filename(
                unchecked: content.extracting(first: end).extracting(droppingFirst: _componentStart(before: end))
            )
        }

        @inlinable
        public borrowing func appending(_ component: ISO.`9945`.Filename) -> Self {
            Self.joining(
                view,
                separator: endsWithSeparator ? nil : ISO.`9945`.Filename.separator,
                component.view
            )
        }

        @inlinable
        public borrowing func appending(_ string: Swift::String) throws(ISO.`9945`.Filename.Error) -> Self {
            appending(try ISO.`9945`.Filename(string))
        }

        @inlinable
        public borrowing func appending<Other: Path.`Protocol` & ~Copyable>(_ other: borrowing Other) -> Self {
            if other.isAbsolute {
                return Self(copying: other.view)
            }
            return Self.joining(
                view,
                separator: endsWithSeparator ? nil : ISO.`9945`.Filename.separator,
                other.view
            )
        }
    }

    extension Path.`Protocol` where Self: ~Copyable {

        @inlinable
        public var components: ISO.`9945`.Components {
            ISO.`9945`.Components(Path(copying: view))
        }

        @inlinable
        public borrowing func hasPrefix<Other: Path.`Protocol` & ~Copyable>(_ other: borrowing Other) -> Bool {
            guard isAbsolute == other.isAbsolute else { return false }
            return _index(after: other) != nil
        }

        @inlinable
        public borrowing func relative<Other: Path.`Protocol` & ~Copyable>(to base: borrowing Other) -> Self? {
            guard isAbsolute == base.isAbsolute, let start = _index(after: base) else { return nil }
            guard start < view.count else {
                let dot: [Path.Char] = [0x2E]
                return Self(dot.span)
            }
            let end = _lastNonSeparator(before: view.count)
            return Self(content.extracting(first: end).extracting(droppingFirst: start))
        }
    }

    extension Path.`Protocol` {

        @inlinable
        public static func / (lhs: Self, rhs: ISO.`9945`.Filename) -> Self {
            lhs.appending(rhs)
        }

        @_disfavoredOverload
        @inlinable
        public static func / (lhs: Self, rhs: Self) -> Self {
            lhs.appending(rhs)
        }
    }

    extension Path.`Protocol` where Self: ~Copyable {

        @inlinable
        package borrowing func _index<Other: Path.`Protocol` & ~Copyable>(after prefix: borrowing Other) -> Int? {
            let units = content
            let others = prefix.content
            var mine = _firstNonSeparator(from: 0)
            var theirs = prefix._firstNonSeparator(from: 0)
            while theirs < others.count {
                while theirs < others.count, others[theirs] != ISO.`9945`.Filename.separator {
                    guard mine < units.count, units[mine] == others[theirs] else { return nil }
                    mine += 1
                    theirs += 1
                }
                guard mine == units.count || _isSeparator(at: mine) else { return nil }
                mine = _firstNonSeparator(from: mine)
                theirs = prefix._firstNonSeparator(from: theirs)
            }
            return mine
        }

        @inlinable
        package borrowing func _isSeparator(at index: Int) -> Bool {
            unsafe view.pointer[index] == ISO.`9945`.Filename.separator
        }

        @inlinable
        package borrowing func _firstSeparator(from start: Int) -> Int? {
            var index = start
            while index < view.count {
                if _isSeparator(at: index) { return index }
                index += 1
            }
            return nil
        }

        @inlinable
        package borrowing func _firstNonSeparator(from start: Int) -> Int {
            var index = start
            while index < view.count {
                if !_isSeparator(at: index) { return index }
                index += 1
            }
            return view.count
        }

        @inlinable
        package borrowing func _lastSeparator(before end: Int) -> Int? {
            var index = end
            while index > 0 {
                index -= 1
                if _isSeparator(at: index) { return index }
            }
            return nil
        }

        @inlinable
        package borrowing func _lastNonSeparator(before end: Int) -> Int {
            var index = end
            while index > 0, _isSeparator(at: index - 1) { index -= 1 }
            return index
        }

        @inlinable
        package borrowing func _componentStart(before end: Int) -> Int {
            var index = end
            while index > 0, !_isSeparator(at: index - 1) { index -= 1 }
            return index
        }
    }
#endif

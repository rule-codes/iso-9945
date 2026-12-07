#if Environment
    extension ISO.`9945`.Kernel.Environment {

        /// What `set(_:to:existing:)` does with a value the variable already has: `setenv`'s `overwrite` argument.
        public enum Existing: Sendable, Equatable {

            /// The new value replaces it; `overwrite` is 1.
            case replaced

            /// The variable keeps it; `overwrite` is 0.
            case kept
        }
    }
#endif

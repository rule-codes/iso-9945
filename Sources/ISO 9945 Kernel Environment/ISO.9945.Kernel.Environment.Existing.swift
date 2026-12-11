#if Environment
    extension ISO.`9945`.Kernel.Environment {

        public enum Existing: Sendable, Equatable {

            case replaced

            case kept
        }
    }
#endif

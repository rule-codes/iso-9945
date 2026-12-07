#if File
    extension ISO.`9945`.Kernel.Link.Symbolic {

        /// Whether a call on a path that names a symbolic link acts on the link's target or on the link itself: `AT_SYMLINK_NOFOLLOW` is absent or present.
        public enum Following: Sendable, Equatable {

            /// The call acts on the link's target.
            case followed

            /// The call acts on the link itself (`AT_SYMLINK_NOFOLLOW`).
            case unfollowed
        }
    }
#endif

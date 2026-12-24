extension ISO.`9945`.Kernel.Process.Spawn {

    public enum Step: Sendable, Equatable, Hashable, CaseIterable {

        case fork

        case signals

        case session

        case leader

        case redirect

        case supplementary

        case group

        case user

        case directory

        case execute

        case quality
    }
}

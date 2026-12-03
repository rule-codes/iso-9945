public import ISO_9945

extension ISO.`9945`.Utility.Option {

    public enum Error: Swift::Error, Equatable, Sendable {
        case invalidCharacter(Character)
    }
}

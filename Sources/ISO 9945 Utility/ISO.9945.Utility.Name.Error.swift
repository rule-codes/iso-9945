public import ISO_9945

extension ISO.`9945`.Utility.Name {

    public enum Error: Swift::Error, Equatable {
        case invalidLength(Int)
        case invalidCharacter(Character)
    }
}

extension ISO.`9945`.Utility.Name.Error: Swift.Hashable {}

internal import Cardinal

extension ISO.`9945`.Kernel.File.System {

    public enum Name {}
}

extension ISO.`9945`.Kernel.File.System.Name {

    public typealias Length = Tagged<ISO.`9945`.Kernel.File.System.Name, Cardinal>
}

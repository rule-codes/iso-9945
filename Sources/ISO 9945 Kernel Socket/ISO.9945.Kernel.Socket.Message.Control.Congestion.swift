#if Socket

    extension ISO.`9945`.Kernel.Socket.Message.Control {

        public enum Congestion: UInt8, Sendable {

            case notCapable = 0b00

            case capableOne = 0b01

            case capableZero = 0b10

            case experienced = 0b11
        }
    }
#endif

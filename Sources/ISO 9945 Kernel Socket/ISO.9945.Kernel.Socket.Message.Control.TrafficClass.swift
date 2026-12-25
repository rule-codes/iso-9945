#if Socket

    extension ISO.`9945`.Kernel.Socket.Message.Control {

        public struct TrafficClass: RawRepresentable, Sendable, Equatable, Hashable {
            public let rawValue: UInt8

            public init(rawValue: UInt8) {
                self.rawValue = rawValue
            }
        }
    }

    extension ISO.`9945`.Kernel.Socket.Message.Control.TrafficClass {

        public init(congestion: ISO.`9945`.Kernel.Socket.Message.Control.Congestion) {
            self.init(rawValue: congestion.rawValue)
        }

        public var congestion: ISO.`9945`.Kernel.Socket.Message.Control.Congestion {
            switch rawValue & 0b11 {
            case 0b01: .capableOne
            case 0b10: .capableZero
            case 0b11: .experienced
            default: .notCapable
            }
        }
    }

    extension UInt8 {

        @inlinable
        public init(_ trafficClass: ISO.`9945`.Kernel.Socket.Message.Control.TrafficClass) {
            self = trafficClass.rawValue
        }
    }
#endif

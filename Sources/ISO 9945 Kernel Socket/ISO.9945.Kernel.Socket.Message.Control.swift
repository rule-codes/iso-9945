#if Socket

    extension ISO.`9945`.Kernel.Socket.Message {

        public enum Control: Sendable {

            case trafficClass(TrafficClass, ISO.`9945`.Kernel.Socket.Address.Family)

            case packet(Packet)
        }
    }
#endif

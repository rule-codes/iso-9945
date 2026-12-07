#if File
    extension ISO.`9945`.Kernel.File.Handle {

        public consuming func close() throws(ISO.`9945`.Kernel.Close.Error) {
            try ISO.`9945`.Kernel.Close.close(self.descriptor)
        }
    }
#endif

import URI

extension URI {
    /// Whether this URI is a same-origin path that is safe to use as a post-login return
    /// destination: it must begin with `/` and not `//`.
    var isReturnPath: Bool {
        let path: String = "\(self)"
        return path.hasPrefix("/") && !path.hasPrefix("//")
    }

    /// Parses a raw post-login return path. Rejects empty or query-only strings, which
    /// ``URI/Rule`` would otherwise turn into paths on this site.
    static func returnPath(_ description: String) -> Self? {
        guard
        description.hasPrefix("/"),
        !description.hasPrefix("//"),
        let uri: Self = .init(description),
            uri.isReturnPath else {
            return nil
        }
        return uri
    }

    /// Percent-encodes this URI for embedding as a query parameter value.
    var returnPathEncoded: String {
        func hex(_ value: UInt8) -> UInt8 {
            (value < 10 ? 0x30 : 0x37) + value
        }

        var encoded: [UInt8] = []
        for byte: UInt8 in "\(self)".utf8 {
            switch byte {
            case 0x2d, 0x2e, 0x30 ... 0x39, 0x41 ... 0x5a, 0x5f, 0x61 ... 0x7a, 0x7e:
                encoded.append(byte)
            default:
                encoded.append(0x25)
                encoded.append(hex(byte >> 4))
                encoded.append(hex(byte & 0x0f))
            }
        }
        return .init(decoding: encoded, as: Unicode.ASCII.self)
    }
}

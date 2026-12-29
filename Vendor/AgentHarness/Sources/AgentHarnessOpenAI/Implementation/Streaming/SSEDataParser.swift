import Foundation

struct SSEDataParser {
    private var lineBytes: [UInt8] = []
    private var dataLines: [String] = []
    private var isFirstLine = true
    private var previousWasCR = false

    mutating func append(_ byte: UInt8) -> Data? {
        let followsCR = previousWasCR
        previousWasCR = byte == 0x0D

        switch byte {
        case 0x0A where followsCR:
            return nil

        case 0x0A, 0x0D:
            return finishLine()

        default:
            lineBytes.append(byte)
            return nil
        }
    }
}

private extension SSEDataParser {
    mutating func finishLine() -> Data? {
        // Keep the replacement character when the stream contains malformed UTF-8.
        // swiftlint:disable:next optional_data_string_conversion
        var line = String(decoding: lineBytes, as: UTF8.self)
        lineBytes.removeAll(keepingCapacity: true)
        if isFirstLine, line.first == "\u{FEFF}" {
            line.removeFirst()
        }
        isFirstLine = false

        if line == "data" {
            dataLines.append("")
        }
        else if line.hasPrefix("data:") {
            let value = line.dropFirst(5)
            dataLines.append(String(value.hasPrefix(" ") ? value.dropFirst() : value))
        }
        else if line.isEmpty, !dataLines.isEmpty {
            let data = Data(dataLines.joined(separator: "\n").utf8)
            dataLines.removeAll(keepingCapacity: true)
            return data
        }
        return nil
    }
}

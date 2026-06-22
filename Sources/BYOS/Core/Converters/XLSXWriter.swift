import Foundation

// Pure-Swift OOXML (xlsx) writer.
// Produces a valid zip-packaged xlsx with one worksheet.
struct XLSXWriter {

    struct Worksheet {
        let name: String
        let headers: [String]
        let rows: [[String]]
        let sumColumnName: String? // column to sum at the bottom
    }

    func write(worksheet: Worksheet, to url: URL) throws {
        let entries = buildEntries(ws: worksheet)
        let zipData = ZipBuilder.build(entries: entries)
        try zipData.write(to: url)
    }

    // MARK: - OOXML XML builders

    private func buildEntries(ws: Worksheet) -> [(name: String, data: Data)] {
        var strings: [String] = []
        func si(_ s: String) -> Int {
            if let i = strings.firstIndex(of: s) { return i }
            strings.append(s)
            return strings.count - 1
        }

        // Build sheet data
        var sheetRows: [[String]] = [ws.headers] + ws.rows

        // Sum row
        if let sumCol = ws.sumColumnName,
           let colIdx = ws.headers.firstIndex(of: sumCol) {
            var sumRow = Array(repeating: "", count: ws.headers.count)
            let total = ws.rows.compactMap { row -> Int? in
                guard colIdx < row.count else { return nil }
                return Int(row[colIdx].filter { $0.isNumber })
            }.reduce(0, +)
            sumRow[0] = "합계"
            sumRow[colIdx] = "\(total)"
            sheetRows.append(sumRow)
        }

        // Pre-populate shared strings
        for row in sheetRows {
            for cell in row { _ = si(cell) }
        }

        let sheetXML = buildSheetXML(rows: sheetRows, headerCount: ws.headers.count, si: si)
        let ssXML = buildSharedStrings(strings: strings)
        let wbXML = buildWorkbook(sheetName: ws.name)
        let stylesXML = buildStyles()
        let ctXML = buildContentTypes()
        let relsXML = buildRootRels()
        let wbRelsXML = buildWorkbookRels()

        func enc(_ s: String) -> Data { Data(s.utf8) }

        return [
            ("[Content_Types].xml",       enc(ctXML)),
            ("_rels/.rels",               enc(relsXML)),
            ("xl/workbook.xml",           enc(wbXML)),
            ("xl/_rels/workbook.xml.rels",enc(wbRelsXML)),
            ("xl/styles.xml",             enc(stylesXML)),
            ("xl/sharedStrings.xml",      enc(ssXML)),
            ("xl/worksheets/sheet1.xml",  enc(sheetXML)),
        ]
    }

    private func buildSheetXML(rows: [[String]], headerCount: Int, si: (String) -> Int) -> String {
        let colLetters = (0..<max(headerCount, rows.map(\.count).max() ?? 1))
            .map { colLetter($0) }

        var rowsXML = ""
        for (ri, row) in rows.enumerated() {
            let rowNum = ri + 1
            var cellsXML = ""
            for (ci, cell) in row.enumerated() {
                guard ci < colLetters.count else { continue }
                let ref = "\(colLetters[ci])\(rowNum)"
                let styleIdx = (ri == 0) ? 1 : 0   // bold header
                let idx = si(cell)
                cellsXML += "<c r=\"\(ref)\" t=\"s\" s=\"\(styleIdx)\"><v>\(idx)</v></c>"
            }
            rowsXML += "<row r=\"\(rowNum)\">\(cellsXML)</row>"
        }

        return """
        <?xml version="1.0" encoding="UTF-8" standalone="yes"?>
        <worksheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">
        <sheetData>\(rowsXML)</sheetData>
        </worksheet>
        """
    }

    private func buildSharedStrings(strings: [String]) -> String {
        let items = strings.map { "<si><t xml:space=\"preserve\">\(xmlEscape($0))</t></si>" }.joined()
        return """
        <?xml version="1.0" encoding="UTF-8" standalone="yes"?>
        <sst xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main" count="\(strings.count)" uniqueCount="\(strings.count)">\(items)</sst>
        """
    }

    private func buildWorkbook(sheetName: String) -> String {
        """
        <?xml version="1.0" encoding="UTF-8" standalone="yes"?>
        <workbook xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main"
                  xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships">
        <sheets><sheet name="\(xmlEscape(sheetName))" sheetId="1" r:id="rId1"/></sheets>
        </workbook>
        """
    }

    private func buildStyles() -> String {
        """
        <?xml version="1.0" encoding="UTF-8" standalone="yes"?>
        <styleSheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">
        <fonts count="2">
        <font><sz val="11"/><name val="Malgun Gothic"/></font>
        <font><b/><sz val="11"/><name val="Malgun Gothic"/></font>
        </fonts>
        <fills count="2">
        <fill><patternFill patternType="none"/></fill>
        <fill><patternFill patternType="gray125"/></fill>
        </fills>
        <borders count="1">
        <border><left/><right/><top/><bottom/><diagonal/></border>
        </borders>
        <cellStyleXfs count="1"><xf numFmtId="0" fontId="0" fillId="0" borderId="0"/></cellStyleXfs>
        <cellXfs count="2">
        <xf numFmtId="0" fontId="0" fillId="0" borderId="0" xfId="0"/>
        <xf numFmtId="0" fontId="1" fillId="0" borderId="0" xfId="0"/>
        </cellXfs>
        </styleSheet>
        """
    }

    private func buildContentTypes() -> String {
        """
        <?xml version="1.0" encoding="UTF-8" standalone="yes"?>
        <Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">
        <Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>
        <Default Extension="xml" ContentType="application/xml"/>
        <Override PartName="/xl/workbook.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml"/>
        <Override PartName="/xl/worksheets/sheet1.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml"/>
        <Override PartName="/xl/sharedStrings.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.sharedStrings+xml"/>
        <Override PartName="/xl/styles.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.styles+xml"/>
        </Types>
        """
    }

    private func buildRootRels() -> String {
        """
        <?xml version="1.0" encoding="UTF-8" standalone="yes"?>
        <Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
        <Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="xl/workbook.xml"/>
        </Relationships>
        """
    }

    private func buildWorkbookRels() -> String {
        """
        <?xml version="1.0" encoding="UTF-8" standalone="yes"?>
        <Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
        <Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet" Target="worksheets/sheet1.xml"/>
        <Relationship Id="rId2" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/sharedStrings" Target="sharedStrings.xml"/>
        <Relationship Id="rId3" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/styles" Target="styles.xml"/>
        </Relationships>
        """
    }

    private func colLetter(_ idx: Int) -> String {
        var result = ""
        var n = idx
        repeat {
            result = String(UnicodeScalar(UInt32(65 + n % 26))!) + result
            n = n / 26 - 1
        } while n >= 0
        return result
    }

    private func xmlEscape(_ s: String) -> String {
        s.replacingOccurrences(of: "&", with: "&amp;")
         .replacingOccurrences(of: "<", with: "&lt;")
         .replacingOccurrences(of: ">", with: "&gt;")
         .replacingOccurrences(of: "\"", with: "&quot;")
    }
}

// MARK: - Minimal ZIP builder (store/no-compression)
private struct ZipBuilder {

    static func build(entries: [(name: String, data: Data)]) -> Data {
        var archive = Data()
        var centralDir = Data()
        var localOffsets: [UInt32] = []

        for entry in entries {
            let nameData = Data(entry.name.utf8)
            let crc = crc32(entry.data)
            let size = UInt32(entry.data.count)

            localOffsets.append(UInt32(archive.count))

            // Local file header
            archive += le32(0x04034b50)
            archive += le16(20)             // version needed
            archive += le16(0)              // flags
            archive += le16(0)              // method: store
            archive += le16(0)              // mod time
            archive += le16(0)              // mod date
            archive += le32(crc)
            archive += le32(size)
            archive += le32(size)
            archive += le16(UInt16(nameData.count))
            archive += le16(0)              // extra length
            archive += nameData
            archive += entry.data

            // Central directory entry
            centralDir += le32(0x02014b50)
            centralDir += le16(20)          // version made by
            centralDir += le16(20)          // version needed
            centralDir += le16(0)
            centralDir += le16(0)
            centralDir += le16(0)
            centralDir += le16(0)
            centralDir += le32(crc)
            centralDir += le32(size)
            centralDir += le32(size)
            centralDir += le16(UInt16(nameData.count))
            centralDir += le16(0)           // extra
            centralDir += le16(0)           // comment
            centralDir += le16(0)           // disk start
            centralDir += le16(0)           // internal attrs
            centralDir += le32(0)           // external attrs
            centralDir += le32(localOffsets.last!)
            centralDir += nameData
        }

        let cdOffset = UInt32(archive.count)
        archive += centralDir

        // End of central directory
        archive += le32(0x06054b50)
        archive += le16(0)
        archive += le16(0)
        archive += le16(UInt16(entries.count))
        archive += le16(UInt16(entries.count))
        archive += le32(UInt32(centralDir.count))
        archive += le32(cdOffset)
        archive += le16(0)

        return archive
    }

    private static func le16(_ v: UInt16) -> Data {
        var x = v.littleEndian
        return Data(bytes: &x, count: 2)
    }

    private static func le32(_ v: UInt32) -> Data {
        var x = v.littleEndian
        return Data(bytes: &x, count: 4)
    }

    // CRC-32 with polynomial 0xEDB88320
    private static func crc32(_ data: Data) -> UInt32 {
        var crc: UInt32 = 0xFFFF_FFFF
        for byte in data {
            var b = UInt32(byte) ^ (crc & 0xFF)
            for _ in 0..<8 {
                b = (b & 1) == 1 ? (b >> 1) ^ 0xEDB8_8320 : b >> 1
            }
            crc = (crc >> 8) ^ b
        }
        return crc ^ 0xFFFF_FFFF
    }
}

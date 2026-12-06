import XCTest
@testable import FitnessCore

final class ImportFileTests: XCTestCase {
    private func withFile(_ data: Data, check: (URL) throws -> Void) throws {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString + ".json")
        defer { try? FileManager.default.removeItem(at: url) }
        try data.write(to: url)
        try check(url)
    }

    func testExactLimitAndMultipleChunksPreserveBytes() throws {
        let data = Data((0..<40_000).map { UInt8($0 % 251) })
        try withFile(data) { url in
            XCTAssertEqual(try ChatImport.readFile(url, maximumBytes: data.count), data)
            XCTAssertEqual(try ChatImport.readFile(url, maximumBytes: data.count + 1), data)
            XCTAssertThrowsError(try ChatImport.readFile(url, maximumBytes: data.count - 1)) {
                guard case ChatImport.FileReadError.tooLarge = $0 else { return XCTFail("Expected size rejection: \($0)") }
            }
        }
        XCTAssertEqual(ChatImport.maximumFileBytes, 50_000_000)
    }

    func testOversizedFileCannotStagePartialImportOrChangeReview() throws {
        let data = Data("[{\"id\":\"synthetic\",\"mapping\":{\"m\":{\"message\":{\"id\":\"m\",\"create_time\":1000,\"author\":{\"role\":\"user\"},\"content\":{\"parts\":[\"Synthetic seated row workout; amounts unknown\"]}}}}}]".utf8)
        var state = FitnessState()
        var reviewed = JourneyEntry(); reviewed.text = "Synthetic saved review"; reviewed.approved = true
        state.entries = [reviewed]; state.preparePreviewIfNeeded()
        let before = state
        try withFile(data) { url in
            XCTAssertThrowsError(try {
                let incoming = try ChatImport.extract(ChatImport.readFile(url, maximumBytes: data.count - 1))
                state.stageImportedEntries(incoming)
            }())
            XCTAssertEqual(state, before)
            let incoming = try ChatImport.extract(ChatImport.readFile(url, maximumBytes: data.count))
            XCTAssertEqual(state.stageImportedEntries(incoming).added, 1)
            XCTAssertEqual(state.entries?.first, reviewed)
            XCTAssertEqual(state.entries?.last?.approved, false)
        }
    }

    func testEmptyAndMissingFilesDoNotBecomeSuccessfulImports() throws {
        try withFile(Data()) { url in
            let bytes = try ChatImport.readFile(url, maximumBytes: 0)
            XCTAssertTrue(bytes.isEmpty)
            XCTAssertThrowsError(try ChatImport.extract(bytes))
        }
        let missing = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        XCTAssertThrowsError(try ChatImport.readFile(missing))
    }
}

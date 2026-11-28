import XCTest
import OnCareORT
import CryptoKit
@testable import CareSuiteNative

final class ResearchRuntimeTests: XCTestCase {
    func testBundledResearchModelRunsWithOriginalWeights() throws {
        let url = try XCTUnwrap(Bundle.main.url(forResource:"research-sleep",withExtension:"onnx"))
        let model = try Data(contentsOf:url)
        XCTAssertEqual(SHA256.hash(data:model).map{String(format:"%02x",$0)}.joined(),SleepResearch.hash)
        let session = try OCORTSession(modelPath:url.path,threads:1)
        let data = try session.runFloatTensor(Data(count:64*2998*4),shape:[1,64,2998],inputName:"log_mel",outputName:"candidate_probabilities")
        XCTAssertEqual(data.count,8)
        var result=[Float](repeating:0,count:2)
        _ = result.withUnsafeMutableBytes{data.copyBytes(to:$0)}
        XCTAssertTrue(result.allSatisfy{$0.isFinite && (0...1).contains($0)})
        XCTAssertEqual(result.reduce(0,+),1,accuracy:0.0001)
    }
    // Generated constant graph, no learned parameters or participant data.
    // This checks native runtime wiring, not clinical prediction quality.
    func testNativeRuntimeContract() throws {
        let fixture = try XCTUnwrap(Data(base64Encoded: "CAg6qwEKRBIXY2FuZGlkYXRlX3Byb2JhYmlsaXRpZXMiCENvbnN0YW50Kh8KBXZhbHVlKhMIAQgCEAEiCAAAQD8AAIA+QgFwoAEEEhhzeW50aGV0aWMtY29udHJhY3QtY2hlY2taHgoHbG9nX21lbBITChEIARINCgIIAQoCCEAKAwi2F2IpChdjYW5kaWRhdGVfcHJvYmFiaWxpdGllcxIOCgwIARIICgIIAQoCCAJCBAoAEBE="))
        let path = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString + ".onnx")
        try fixture.write(to: path); defer { try? FileManager.default.removeItem(at: path) }
        let session = try OCORTSession(modelPath: path.path, threads: 1)
        XCTAssertEqual(session.runtimeVersion, "1.20.0")
        let bytes = Data(count: 64*2998*4)
        XCTAssertThrowsError(try session.runFloatTensor(Data(count:4), shape:[1,64,2998], inputName:"log_mel", outputName:"candidate_probabilities"))
        XCTAssertThrowsError(try session.runFloatTensor(bytes, shape:[1,-64,2998], inputName:"log_mel", outputName:"candidate_probabilities"))
        let data = try session.runFloatTensor(bytes, shape:[1,64,2998], inputName:"log_mel", outputName:"candidate_probabilities")
        var probabilities = [Float](repeating: 0, count: 2)
        XCTAssertEqual(data.count, 8)
        _ = probabilities.withUnsafeMutableBytes { data.copyBytes(to: $0) }
        XCTAssertEqual(probabilities[1], 0.25, accuracy: 0.00001)
    }
}

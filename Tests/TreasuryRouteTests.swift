import XCTest
@testable import CryptoResearchKit

final class TreasuryRouteTests: XCTestCase {
 func testTreasuryOnlyAllowsStatus() throws {
  XCTAssertTrue(TradeAPI.allowedPath("v1/treasury/status"))
  for path in ["v1/treasury/report", "v1/treasury/withdraw", "v1/treasury/status?token=x"] {
   XCTAssertFalse(TradeAPI.allowedPath(path))
  }
  XCTAssertThrowsError(try TradeAPI.makeRequest(base:"https://example.invalid", token:String(repeating:"x",count:32), path:"v1/treasury/status", body:["confirmed":true]))
 }
}

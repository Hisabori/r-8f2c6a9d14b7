import XCTest
@testable import CryptoResearchKit
final class SourceSignalsTests:XCTestCase {
 let now=1_800_000_000_000.0
 func sample()->[String:Any]{["mode":"SHADOW","source":"GRAM_SIGNAL_DATABASE","status":"OBSERVED","execution_enabled":false,"realized_pnl":NSNull(),"items":[["symbol":"BTCUSDT","side":"LONG","candle_ms":now-1000,"observed_ms":now,"version":"4.7.0","flags":["OI_SHOCK"]]]]}
 func testObservationAndFreshness()throws {
  let text=try SourceSignals.format(sample(),now:now)
  XCTAssertTrue(text.contains("상승 방향 관측"));XCTAssertTrue(text.contains("최근 관측"));XCTAssertTrue(text.contains("계좌 손익·주문 지시가 아닙니다"))
  XCTAssertTrue(try SourceSignals.format(sample(),now:now+300001).contains("오래된 자료"))
 }
 func testUntrustedExecutionPnlAndFutureRejected()throws {
  var j=sample();j["execution_enabled"]=true;XCTAssertThrowsError(try SourceSignals.format(j,now:now))
  j=sample();j["realized_pnl"]="50";XCTAssertThrowsError(try SourceSignals.format(j,now:now))
  XCTAssertThrowsError(try SourceSignals.format(sample(),now:now-1))
 }
 func testNoDataAndPrivateFlags()throws {
  var j=sample();j["status"]="NO_DATA";j["items"]=[] as [[String:Any]]
  XCTAssertTrue(try SourceSignals.format(j,now:now).contains("자료가 없습니다"))
  j=sample();var rows=j["items"] as! [[String:Any]];rows[0]["flags"]=["private token should never render"];j["items"]=rows
  XCTAssertThrowsError(try SourceSignals.format(j,now:now))
 }
 func testSignalsRouteIsReadOnly()throws {
  XCTAssertTrue(TradeAPI.allowedPath("v1/research/signals"))
  XCTAssertFalse(TradeAPI.allowedPath("v1/research/signals/execute"))
  XCTAssertThrowsError(try TradeAPI.makeRequest(base:"https://example.invalid",token:String(repeating:"x",count:32),path:"v1/research/signals",body:["execute":true]))
 }
}

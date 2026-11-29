import XCTest
@testable import CryptoResearchKit
final class SourceSignalsTests:XCTestCase {
 func testNotificationControlRouteIsSeparateFromOrders()throws {
  XCTAssertTrue(TradeAPI.allowedPath("v1/notifications"))
  let r=try TradeAPI.makeRequest(base:"https://example.invalid",token:String(repeating:"r",count:32),path:"v1/notifications",body:["enabled":false,"revision":0,"confirmed":true])
  XCTAssertEqual(r.httpMethod,"POST")
  XCTAssertEqual(r.url?.path,"/v1/notifications")
  XCTAssertThrowsError(try TradeAPI.makeRequest(base:"https://example.invalid",token:String(repeating:"r",count:32),path:"v1/research/signals",body:["enabled":false]))
  XCTAssertFalse(TradeAPI.allowedPath("v1/notifications/execute"))
 }

 func testQuantDetailsAndOldCandle()throws {
  var j=sample();var rows=j["items"] as! [[String:Any]]
  rows[0]["analysis_lines"]=["BTC 상관계수: 0.52 · 베타: 6.88","위험 차원: 2/6 · 확률 점수 아님"];j["items"]=rows
  XCTAssertTrue(try SourceSignals.format(j,now:now).contains("베타: 6.88"))
  rows[0]["candle_ms"]=now-600001;j["items"]=rows
  XCTAssertTrue(try SourceSignals.format(j,now:now).contains("오래된 자료"))
  rows[0]["analysis_lines"]=["private token should never render"];j["items"]=rows
  XCTAssertThrowsError(try SourceSignals.format(j,now:now))
 }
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

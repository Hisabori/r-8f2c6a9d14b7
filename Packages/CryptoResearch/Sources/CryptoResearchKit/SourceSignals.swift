import Foundation
import CoreFoundation

enum SourceSignals {
 static func format(_ j:[String:Any], now:Double=Date().timeIntervalSince1970*1000)throws->String {
  guard j["mode"] as? String == "SHADOW",let enabled=j["execution_enabled"] as? NSNumber,CFGetTypeID(enabled)==CFBooleanGetTypeID(),!enabled.boolValue,j["realized_pnl"] is NSNull,j["source"] as? String == "GRAM_SIGNAL_DATABASE",let status=j["status"] as? String,["OBSERVED","NO_DATA","UNAVAILABLE"].contains(status),let items=j["items"] as? [[String:Any]],items.count<=20,status=="OBSERVED" || items.isEmpty else{throw StrategyError.invalid("관측 응답 확인 필요")}
  if items.isEmpty{return status=="UNAVAILABLE" ? "원본 관측 DB를 읽을 수 없습니다. 서버 설정을 확인하세요.":"관측 자료가 없습니다. 서버의 원본 DB 연결을 확인하세요."}
  var lines=["Gram 전략 관측 · SHADOW","방향 관측이며 계좌 손익·주문 지시가 아닙니다."]
  for row in items {
   guard let symbol=row["symbol"] as? String,symbol.range(of:"^[A-Z0-9]{3,24}$",options:.regularExpression) != nil,let side=row["side"] as? String,["LONG","SHORT"].contains(side),let version=row["version"] as? String,version.range(of:"^[0-9.]{1,20}$",options:.regularExpression) != nil,let stamp=row["observed_ms"] as? NSNumber,let candle=row["candle_ms"] as? NSNumber,CFGetTypeID(stamp) != CFBooleanGetTypeID(),CFGetTypeID(candle) != CFBooleanGetTypeID(),stamp.doubleValue.isFinite,candle.doubleValue.isFinite,candle.doubleValue>=0,candle.doubleValue<=stamp.doubleValue,stamp.doubleValue<=now,let flags=row["flags"] as? [String],flags.count<=64,flags.allSatisfy({$0.range(of:"^[A-Z0-9_]{1,80}$",options:.regularExpression) != nil}) else{throw StrategyError.invalid("관측 응답 확인 필요")}
   let direction=side=="LONG" ? "상승 방향 관측":"하락 방향 관측"
   let age=now-stamp.doubleValue>300000 ? "오래된 자료":"최근 관측"
   let date=Date(timeIntervalSince1970:stamp.doubleValue/1000).formatted(date:.abbreviated,time:.standard)
   lines.append("\n\(symbol) · \(direction) · \(age)\n\(date) · v\(version)\n\(flags.isEmpty ? "추가 플래그 없음":flags.joined(separator:", "))")
  }
  return lines.joined(separator:"\n")
 }
}

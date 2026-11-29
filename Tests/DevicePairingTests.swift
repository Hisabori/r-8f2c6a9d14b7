import XCTest
import Foundation
@testable import CryptoResearchKit

final class PairingProtocol:URLProtocol {
 static var handler:((URLRequest)->Data)?
 override class func canInit(with request:URLRequest)->Bool{true}
 override class func canonicalRequest(for request:URLRequest)->URLRequest{request}
 override func startLoading(){
  let bytes=Self.handler!(request)
  client?.urlProtocol(self,didReceive:HTTPURLResponse(url:request.url!,statusCode:200,httpVersion:nil,headerFields:["Content-Type":"application/json"])!,cacheStoragePolicy:.notAllowed)
  client?.urlProtocol(self,didLoad:bytes);client?.urlProtocolDidFinishLoading(self)
 }
 override func stopLoading(){}
}
final class DevicePairingTests:XCTestCase {
 let link="oncare://connect?server=https%3A%2F%2Fexample.invalid%3A8443&code=ABCDEF012345"
 func testStrictPairingLink()throws{
  let value=try TradeAPI.pairingLink(link)
  XCTAssertEqual(value.base,"https://example.invalid:8443");XCTAssertEqual(value.code,"ABCDEF012345")
  for bad in [link+"&code=ABCDEF012345",link+"&token=secret",link+"#x",link.replacingOccurrences(of:"https%3A",with:"http%3A"),link.replacingOccurrences(of:"ABCDEF012345",with:"short"),"https://example.invalid"]{XCTAssertThrowsError(try TradeAPI.pairingLink(bad))}
 }
 func testRedeemIsAnonymousPostAndReturnsValidatedConnection()async throws{
  PairingProtocol.handler={request in
   XCTAssertEqual(request.httpMethod,"POST");XCTAssertEqual(request.url?.path,"/v1/pairing/redeem")
   XCTAssertNil(request.value(forHTTPHeaderField:"Authorization"));XCTAssertNil(request.url?.query)
   return try! JSONSerialization.data(withJSONObject:["mode":"MANUAL_SPOT_TRADE_BRIDGE","role":"read","token":String(repeating:"r",count:40)])
  }
  let config=URLSessionConfiguration.ephemeral;config.protocolClasses=[PairingProtocol.self];let session=URLSession(configuration:config);defer{session.invalidateAndCancel()}
  let result=try await TradeAPI.redeemPairing(link,session:session)
  XCTAssertEqual(result.base,"https://example.invalid:8443");XCTAssertEqual(result.token,String(repeating:"r",count:40))
 }
}

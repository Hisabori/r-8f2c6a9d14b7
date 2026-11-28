import SwiftUI
import CryptoResearchKit
@main @MainActor struct InvestmentPreviewApp: App {
 @StateObject private var session=NativeInvestmentSession()
 var body:some Scene {
  WindowGroup {
   NavigationStack {
    VStack(spacing:20) {
     Image(systemName:"chart.line.uptrend.xyaxis").font(.system(size:52)).foregroundStyle(.teal)
     Text("OnCare 투자 미리보기").font(.largeTitle.bold())
     Text("통합 앱의 실제 투자 화면을 별도 앱에서 확인합니다. 건강·이동 기능과 기존 통합 앱 데이터는 포함하지 않습니다.").foregroundStyle(.secondary)
     NavigationLink("투자 화면 열기"){NativeInvestmentView().environmentObject(session)}.buttonStyle(.borderedProminent)
    }.padding(28)
   }
  }
 }
}

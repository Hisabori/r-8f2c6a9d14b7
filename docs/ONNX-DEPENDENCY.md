# 통합 iOS ONNX 의존성 복구

기존 CocoaPods `onnxruntime-c/objc 1.20.0`의 `download.onnxruntime.ai` 파일을 TLS 인증서 오류로 받을 수 없어 통합 앱 빌드가 중단되었습니다. 인증서 검증을 끄지 않습니다.

Microsoft의 공식 NuGet `Microsoft.ML.OnnxRuntime 1.20.0`에 들어 있는 iOS XCFramework를 사용합니다. 버전·두 모델 파일·모델 해시·입출력 이름·특징 추출·확률 임계값·단일 추론 스레드는 유지합니다. 기존 Objective-C Pod 대신 작은 로컬 Objective-C++ 브리지를 사용하며 실제 ONNX Runtime이 추론합니다. 모형 추론을 상수나 원격 요청으로 대체하지 않습니다.

- 공식 패키지: https://api.nuget.org/v3-flatcontainer/microsoft.ml.onnxruntime/1.20.0/microsoft.ml.onnxruntime.1.20.0.nupkg
- 패키지 SHA-256: `36dbafacb1bc532e92d02371bd70582a61105872561fc9982314854d1c7ebf72`
- 내부 `runtimes/ios/native/onnxruntime.xcframework.zip` SHA-256: `d92cacf2ec95cddff5b4b87695b7772563cba0de6cfa28c81627ed2a8f9c399c`
- 원본 NuGet의 LICENSE와 ThirdPartyNotices는 앱의 OnCareORTLicenses.bundle에 포함합니다.

빌드 순서: `python3 tool/bootstrap_ort.py`, `xcodegen generate`, `pod install --repo-update`, 기존 README의 xcodebuild 명령. 생성된 프레임워크를 Git에 올리지 않습니다. 다운로드는 TLS와 고정 해시를 모두 검사하며 ZIP 경로가 대상 폴더를 벗어나면 거부합니다.

`OCORTSession`은 float32 텐서·최대8차원·최대4,194,304개 원소로 제한하며 크기와 형태를 확인합니다. 출력은 복사해 수명을 분리하고 세션 접근을 직렬화합니다. 오류에 모델 경로·원본 입력을 넣지 않습니다. 임의 런타임 버전이 연결되면 거부합니다.

검증은 상수 그래프의 실제 추론, 잘못된 크기·형태 거부, 원래 수면 연구 모델의 해시와 실제 추론, 기존 특징 추출·오디오·탐색 회귀 검사를 포함합니다. 합성 추론 통과는 의학적 정확도나 실기기 검증이 아닙니다. 서명 없는 IPA는 별도 서명이 필요합니다.

# SNSLogin

카카오·네이버 로그인을 하나의 인증 코어에 연결하고, 같은 동작을 UIKit, UIKit + RxSwift, SwiftUI에서 비교하는 iOS 15+ 예제입니다.

> Last verified: 2026-07-11  
> 이 저장소의 코드는 공식문서를 대신하지 않습니다. 실제 적용 전 아래 공식 가이드와 릴리스 노트를 다시 확인하세요.

## 이 샘플이 보존하는 지식

- `xcconfig → Build Setting → Info.plist → AppConfiguration` 설정 주입
- 공급자 앱 로그인, 브라우저 폴백, URL Scheme 콜백 처리
- 앱 시작 시 SDK 초기화와 SceneDelegate URL 라우팅의 책임 분리
- 로그인, 로컬 로그아웃, 서버 연동 해제의 의미 차이
- 공급자 OAuth 성공과 자체 서비스 회원·세션 발급의 경계
- 사용자 취소, 설정 누락, 앱 미설치, 네트워크 실패를 정상 상태로 모델링하는 방법

2023년 예제는 Git 커밋 `9f6328a`에서 확인할 수 있습니다. 당시 사용한 `NaverThirdPartyLoginConnection`, CocoaPods 헤더 수정 스크립트, Pods xcconfig 후처리는 현재 구현 방식이 아니므로 새 코드에서는 제거했습니다.

## 공식 기준

| 공급자 | 현재 고정 버전 | 구현 가이드 | 릴리스/SDK |
| --- | ---: | --- | --- |
| Kakao | 2.28.0 | [Kakao Login for iOS](https://developers.kakao.com/docs/ko/kakaologin/ios) | [iOS SDK 시작하기](https://developers.kakao.com/docs/ko/ios/getting-started) |
| Naver | 5.1.0 | [네이버 로그인 iOS](https://developers.naver.com/docs/login/ios/ios.md) | [Swift SDK](https://github.com/naver/naveridlogin-sdk-ios-swift) |
| RxSwift | 6.10.2 | [RxSwift](https://github.com/ReactiveX/RxSwift) | [Releases](https://github.com/ReactiveX/RxSwift/releases) |

모든 패키지는 Swift Package Manager의 정확한 버전으로 고정되며, `project.yml`이 Xcode 프로젝트의 원본입니다.

## 실행 준비

1. `SNSLogin/SNSLogin/Configurations/Secrets.xcconfig.example`을 같은 폴더의 `Secrets.xcconfig`로 복사합니다.
2. Kakao Developers의 네이티브 앱 키와 Naver Developers의 Client ID, Client Secret, URL Scheme, 앱 이름을 입력합니다.
3. 각 개발자 콘솔에 `com.sookim.SNSLogin` 번들 ID와 동일한 URL Scheme을 등록합니다.
4. 프로젝트 구성이 바뀌었다면 `xcodegen generate`를 실행하고 `SNSLogin.xcodeproj`를 엽니다.

비밀 파일이 없어도 앱은 빌드됩니다. 해당 공급자 버튼은 비활성화되고 누락된 Build Setting 이름을 화면에 표시합니다.

## 보안 경계

`Secrets.xcconfig`와 `.gitignore`는 키가 Git에 커밋되는 것을 막고 환경별 값을 분리합니다. 그러나 iOS 앱에 포함된 값은 앱 번들·바이너리에서 추출할 수 있으므로 완전한 비밀 보관 방식이 아닙니다.

- 네이티브 앱 키와 Naver SDK가 요구하는 Client Secret은 공급자 설정값으로만 취급합니다.
- 서버 API 비밀, 관리자 키, 서명용 비밀은 앱에 넣지 않습니다.
- Access Token과 Refresh Token을 로그나 화면에 출력하지 않습니다.
- 실제 서비스에서는 공급자 인증 뒤 백엔드에서 사용자 연결과 자체 세션 발급을 수행합니다.
- 사용자 토큰을 직접 저장해야 한다면 UserDefaults가 아니라 Keychain 정책을 별도로 설계합니다.

## 구조

- `AppContainer`: 설정 검증, SDK 1회 초기화, URL 콜백 라우팅
- `AuthenticationCoordinator`: 공급자와 UI 패턴에 독립적인 상태 전환
- `KakaoAuthenticationService`, `NaverAuthenticationService`: 공식 SDK 어댑터
- `UIKitLoginViewController`: async/await 요청과 Combine 상태 관찰
- `RxLoginViewController`: `ControlEvent → Single` 요청과 `Driver` 상태 관찰
- `SwiftUILoginView`: `ObservableObject`와 명시적 의존성 주입

테스트에서는 `--use-mock-auth` 실행 인자로 외부 앱이나 실제 토큰 없이 세 UI 패턴을 검증합니다.

## SDK 업데이트 체크리스트

1. 공식 시작 가이드와 릴리스 노트에서 최소 iOS, Xcode, 설치 방식을 확인합니다.
2. 패키지 저장소와 제품 모듈 이름을 확인합니다.
3. 초기화, 로그인, URL callback, 로그아웃, 연동 해제 시그니처를 확인합니다.
4. Info.plist의 URL Scheme과 `LSApplicationQueriesSchemes` 요구사항을 확인합니다.
5. Privacy Manifest와 App Store 심사 관련 변경을 확인합니다.
6. `project.yml` 버전을 갱신하고 프로젝트를 재생성합니다.
7. 키 없는 빌드, 단위 테스트, Mock UI 테스트, 실제 앱/브라우저 로그인을 차례로 검증합니다.
8. 이 문서의 `Last verified` 날짜를 갱신합니다.

## AI 구현 프롬프트

```text
이 저장소의 SNS 로그인을 수정하기 전에 Kakao와 Naver의 최신 iOS 공식문서와 SDK 릴리스 노트를 확인하라.
현재 지원되는 설치 방식, 최소 iOS/Xcode, 초기화, URL callback, 로그인, 로그아웃, 연동 해제 API를 근거 링크와 함께 정리한 뒤 구현하라.
토큰이나 실제 키를 코드, 로그, 테스트, 커밋에 남기지 말고, 공급자 인증과 자체 서비스 세션을 구분하라.
```

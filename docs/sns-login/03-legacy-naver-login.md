# SNSLogin 예제: 네이버 로그인 구 SDK

## 핵심

- 예제는 CocoaPods의 [`naveridlogin-sdk-ios`](https://github.com/naver/naveridlogin-sdk-ios) `4.2.0`을 사용합니다.
- 공유 객체에 앱 정보를 설정하고, delegate를 지정한 뒤 로그인을 요청합니다.
- 인증 복귀 URL을 SDK에 전달하면 delegate에서 결과와 액세스 토큰을 확인할 수 있습니다.

2026-07-13 기준으로 구 저장소는 지원 종료 예정입니다. 후속 SDK는 [`naveridlogin-sdk-ios-swift`](https://github.com/naver/naveridlogin-sdk-ios-swift)이지만, 이 문서에서는 예제에 사용된 구 SDK만 설명합니다.

## 필요한 설정

```ruby
target 'SNSLogin' do
  use_frameworks!
  pod 'naveridlogin-sdk-ios'
end
```

`Podfile`에는 버전 제한이 없고 `Podfile.lock`에 `4.2.0`이 기록되어 있습니다.

| 위치 | 값 |
| --- | --- |
| `APIKeyConfig.xcconfig` | `NAVER_SERVICE_APP_NAME`, `NAVER_APP_URL_SCHEME`, `NAVER_CONSUMER_KEY`, `NAVER_CONSUMER_SECRET` |
| `CustomConfigurations.naverAppName` | `$(NAVER_SERVICE_APP_NAME)` |
| `CustomConfigurations.naverAppURLScheme` | `$(NAVER_APP_URL_SCHEME)` |
| `CustomConfigurations.naverConsumerKey` | `$(NAVER_CONSUMER_KEY)` |
| `CustomConfigurations.naverConsumerSecret` | `$(NAVER_CONSUMER_SECRET)` |
| URL Types | `$(NAVER_APP_URL_SCHEME)` |
| Queried URL Schemes | `naversearchapp`, `naversearchthirdlogin` |

URL 스킴은 네이버 개발자 센터에 등록한 값과 같아야 합니다.

## 구현 흐름

### 1. SDK 설정

```swift
import NaverThirdPartyLogin

let naverLogin = NaverThirdPartyLoginConnection.getSharedInstance()
naverLogin?.isNaverAppOauthEnable = true
naverLogin?.isInAppOauthEnable = true
naverLogin?.serviceUrlScheme = SNSConfigurations.getValueFor(.naverAppURLScheme)
naverLogin?.consumerKey = SNSConfigurations.getValueFor(.naverConsumerKey)
naverLogin?.consumerSecret = SNSConfigurations.getValueFor(.naverConsumerSecret)
naverLogin?.appName = SNSConfigurations.getValueFor(.naverAppName)
```

### 2. 로그인 요청

```swift
let naverLogin = NaverThirdPartyLoginConnection.getSharedInstance()
naverLogin?.delegate = self
naverLogin?.requestThirdPartyLogin()
```

### 3. 인증 복귀 URL 전달

```swift
func scene(
    _ scene: UIScene,
    openURLContexts URLContexts: Set<UIOpenURLContext>
) {
    guard let url = URLContexts.first?.url else { return }
    NaverThirdPartyLoginConnection.getSharedInstance()?.receiveAccessToken(url)
}
```

### 4. 결과 처리

```swift
extension SNSLoginViewController: NaverThirdPartyLoginConnectionDelegate {
    func oauth20ConnectionDidFinishRequestACTokenWithAuthCode() {
        guard let accessToken = loginInstance?.accessToken else { return }
        _ = accessToken
    }

    func oauth20Connection(
        _ oauthConnection: NaverThirdPartyLoginConnection!,
        didFailWithError error: Error!
    ) {
        print(error.localizedDescription)
    }

    func oauth20ConnectionDidFinishRequestACTokenWithRefreshToken() {}
    func oauth20ConnectionDidFinishDeleteToken() {}
}
```

## 예제의 범위

예제는 사용자 정보 조회와 자체 서비스 세션 발급을 구현하지 않습니다. 또한 아래 원본 코드는 재사용하면 안 됩니다.

- 토큰 삭제 완료 콜백에서 `requestDeleteToken()`을 다시 호출하는 코드
- Pods 내부 헤더를 직접 수정하는 Build Phase

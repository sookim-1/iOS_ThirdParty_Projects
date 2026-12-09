# SNSLogin 예제: 카카오 로그인

## 핵심

- 네이티브 앱 키로 SDK를 초기화합니다.
- 카카오톡 설치 여부에 따라 카카오톡 로그인과 웹 로그인을 나눕니다.
- 카카오톡 인증 후 돌아온 URL을 SDK에 전달하고 completion으로 결과를 받습니다.

예제는 Swift Package Manager의 [`kakao-ios-sdk`](https://github.com/kakao/kakao-ios-sdk)를 사용합니다. 버전 태그 대신 `master` 브랜치의 revision `5840447aabb9512d0ead90f672724e558731abc1`에 고정되어 있습니다.

## 필요한 설정

구현에서 `KakaoSDKCommon`, `KakaoSDKAuth`, `KakaoSDKUser` 모듈을 사용합니다.

| 위치 | 값 | 용도 |
| --- | --- | --- |
| `APIKeyConfig.xcconfig` | `KAKAO_NATIVE_APP_KEY=네이티브_앱_키` | 앱 키 관리 |
| `CustomConfigurations.kakaoAPIkey` | `$(KAKAO_NATIVE_APP_KEY)` | Swift에서 앱 키 조회 |
| URL Types | `kakao$(KAKAO_NATIVE_APP_KEY)` | 카카오톡 인증 후 앱 복귀 |
| Queried URL Schemes | `kakaokompassauth` | 카카오톡 실행 가능 여부 확인 |

URL 스킴과 SDK 초기화에는 같은 네이티브 앱 키를 사용해야 합니다.

## 구현 흐름

### 1. SDK 초기화

```swift
import KakaoSDKCommon

KakaoSDK.initSDK(
    appKey: SNSConfigurations.getValueFor(.kakaoAPIkey)
)
```

### 2. 로그인 요청

```swift
import KakaoSDKUser

if UserApi.isKakaoTalkLoginAvailable() {
    UserApi.shared.loginWithKakaoTalk { oauthToken, error in
        guard error == nil else { return }
        _ = oauthToken
    }
} else {
    UserApi.shared.loginWithKakaoAccount { oauthToken, error in
        guard error == nil else { return }
        _ = oauthToken
    }
}
```

### 3. 카카오톡 로그인 복귀 처리

```swift
import KakaoSDKAuth

func scene(
    _ scene: UIScene,
    openURLContexts URLContexts: Set<UIOpenURLContext>
) {
    guard let url = URLContexts.first?.url,
          AuthApi.isKakaoTalkLoginUrl(url) else { return }

    _ = AuthController.handleOpenUrl(url: url)
}
```

웹 로그인 결과는 위 URL 분기가 아니라 `loginWithKakaoAccount`의 completion에서 받습니다.

## 예제의 범위

이 예제는 `OAuthToken`을 받는 단계까지만 구현합니다. 사용자 정보 조회, 백엔드 검증, 자체 서비스 세션 발급은 포함하지 않습니다.

# xcconfig로 iOS API 키 관리하기

## 핵심

- API 키는 `xcconfig`에 작성하고 실제 파일은 Git에서 제외합니다.
- `Info.plist`에서 `$(변수명)`으로 값을 받아 Swift에서 읽습니다.
- `xcconfig`는 소스 코드와 값을 분리할 뿐, 앱 안에서 키를 숨기거나 암호화하지는 않습니다.

SNSLogin 예제의 전달 흐름은 다음과 같습니다.

```text
APIKeyConfig.xcconfig
  → Podfile이 CocoaPods xcconfig에 #include 추가
  → Info.plist의 $(변수명) 치환
  → SNSConfigurations가 Bundle.main에서 읽기
  → 카카오·네이버 SDK 초기화
```

## 1. APIKeyConfig.xcconfig 작성

`SNSLogin/SNSLogin/APIKeyConfig.xcconfig`에 필요한 값을 작성합니다.

```xcconfig
BASE_URL=YOUR_BASE_URL
KAKAO_NATIVE_APP_KEY=YOUR_KAKAO_NATIVE_APP_KEY
NAVER_SERVICE_APP_NAME=YOUR_NAVER_SERVICE_NAME
NAVER_APP_URL_SCHEME=YOUR_NAVER_APP_URL_SCHEME
NAVER_CONSUMER_KEY=YOUR_NAVER_CONSUMER_KEY
NAVER_CONSUMER_SECRET=YOUR_NAVER_CONSUMER_SECRET
```

이 예제의 빌드 스크립트는 파일을 셸 변수처럼 읽으므로 `KEY=VALUE` 형식으로 작성합니다.

실제 파일은 Git에서 제외합니다.

```gitignore
SNSLogin/SNSLogin/APIKeyConfig.xcconfig
```

팀에서는 실제 값이 없는 `APIKeyConfig.xcconfig.example`을 함께 커밋하는 편이 좋습니다.

## 2. Podfile에서 xcconfig 연결

SNSLogin 앱 Target은 CocoaPods가 만든 `Pods-SNSLogin.debug.xcconfig`와 `Pods-SNSLogin.release.xcconfig`를 기본 설정으로 사용합니다.

그래서 `Podfile`의 `post_install`에서 CocoaPods 설정 파일 끝에 `APIKeyConfig.xcconfig`의 `#include`를 추가했습니다.

```ruby
target 'SNSLogin' do
  use_frameworks!
  pod 'naveridlogin-sdk-ios'
end

post_install do |installer|
  installer.generated_projects.each do |project|
    project.targets.each do |target|
      target.build_configurations.each do |config|
        xcconfig_path = config.base_configuration_reference.real_path
        custom_xcconfig_relative_path = File.join(
          '..', '..', '..', 'SNSLogin', 'APIKeyConfig.xcconfig'
        )

        xcconfig_string = File.read(xcconfig_path)
        xcconfig_string << "\n#include \"#{custom_xcconfig_relative_path}\""
        File.open(xcconfig_path, 'w') do |file|
          file.write(xcconfig_string)
        end
      end
    end
  end
end
```

`pod install` 뒤 생성된 설정 파일에는 다음 줄이 들어갑니다.

```xcconfig
#include "../../../SNSLogin/APIKeyConfig.xcconfig"
```

이 방식은 CocoaPods의 생성 경로에 의존합니다. 새 프로젝트에서는 앱이 관리하는 `Debug.xcconfig`와 `Release.xcconfig`에서 Pods 설정과 비밀 설정을 포함하는 구성을 우선 검토합니다.

## 3. Info.plist에 값 전달

`Info.plist`에서 xcconfig 변수를 사용합니다.

```xml
<key>CustomConfigurations</key>
<dict>
    <key>baseURL</key>
    <string>$(BASE_URL)</string>
    <key>kakaoAPIkey</key>
    <string>$(KAKAO_NATIVE_APP_KEY)</string>
    <key>naverAppName</key>
    <string>$(NAVER_SERVICE_APP_NAME)</string>
    <key>naverAppURLScheme</key>
    <string>$(NAVER_APP_URL_SCHEME)</string>
    <key>naverConsumerKey</key>
    <string>$(NAVER_CONSUMER_KEY)</string>
    <key>naverConsumerSecret</key>
    <string>$(NAVER_CONSUMER_SECRET)</string>
</dict>
```

URL 스킴에도 같은 값을 재사용합니다.

```xml
<string>kakao$(KAKAO_NATIVE_APP_KEY)</string>
<string>$(NAVER_APP_URL_SCHEME)</string>
```

## 4. Swift에서 값 사용

`SNSConfigurations`가 `Info.plist`의 `CustomConfigurations`를 읽습니다.

```swift
import Foundation

final class SNSConfigurations {
    enum Key: String {
        case kakaoAPIkey
        case baseURL
        case naverAppURLScheme
        case naverConsumerKey
        case naverConsumerSecret
        case naverAppName
    }

    static func getValueFor(_ key: Key) -> String {
        guard let values = Bundle.main.object(
            forInfoDictionaryKey: "CustomConfigurations"
        ) as? [String: String],
              let value = values[key.rawValue] else {
            fatalError("Key 값을 찾아오지 못했습니다.")
        }

        return value
    }
}
```

앱 시작 시 이 값을 SDK에 전달합니다.

```swift
KakaoSDK.initSDK(
    appKey: SNSConfigurations.getValueFor(.kakaoAPIkey)
)

let naver = NaverThirdPartyLoginConnection.getSharedInstance()
naver?.serviceUrlScheme = SNSConfigurations.getValueFor(.naverAppURLScheme)
naver?.consumerKey = SNSConfigurations.getValueFor(.naverConsumerKey)
naver?.consumerSecret = SNSConfigurations.getValueFor(.naverConsumerSecret)
naver?.appName = SNSConfigurations.getValueFor(.naverAppName)
```

## 장점과 한계

| 구분 | 내용 |
|---|---|
| 장점 | 실제 키를 Swift 소스에서 분리할 수 있습니다. |
| 장점 | 같은 값을 `Info.plist`, URL 스킴, SDK 초기화에 재사용할 수 있습니다. |
| 장점 | Debug·Release 또는 개발자별 값을 나누기 쉽습니다. |
| 한계 | `Info.plist`와 앱 바이너리에 들어간 값은 추출할 수 있습니다. |
| 한계 | `.gitignore`는 이미 커밋된 키를 Git 기록에서 지우지 않습니다. |
| 한계 | 이 예제의 `post_install`은 CocoaPods 생성 파일과 상대 경로에 의존합니다. |

`xcconfig`는 Git 노출을 줄이는 설정 관리 방법입니다. 서버 관리자 키나 토큰 서명 키처럼 외부에 공개되면 안 되는 값은 앱에 넣지 않고 백엔드에서 관리해야 합니다.

로그인 후 발급받은 사용자 토큰은 `xcconfig`가 아니라 Keychain 같은 런타임 보안 저장소에 보관합니다.

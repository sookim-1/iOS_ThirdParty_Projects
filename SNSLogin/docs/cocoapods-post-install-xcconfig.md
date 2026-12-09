# CocoaPods `post_install`에서 xcconfig 연결하기

`post_install`을 사용하면 `pod install`이 끝난 뒤 CocoaPods가 생성한 Xcode 프로젝트와 xcconfig를 수정할 수 있습니다. 다만 앱 설정을 연결하려는 목적이라면 생성 파일을 직접 수정하기보다 앱이 관리하는 xcconfig를 사용하는 편이 안전합니다.

## `post_install`이란

`post_install`은 컴파일 전처리기가 아닙니다. CocoaPods가 의존성 설치와 프로젝트 생성을 마친 다음 실행하는 후처리 훅입니다.

```ruby
post_install do |installer|
  # CocoaPods가 만든 프로젝트나 빌드 설정을 수정한다.
end
```

주로 다음 작업에 사용합니다.

- 특정 Pod 타깃의 빌드 설정 변경
- 배포 타깃 버전 통일
- 경고 또는 컴파일 옵션 조정
- CocoaPods가 생성한 xcconfig 보정

## xcconfig에 다른 설정 파일 포함하기

xcconfig의 `#include`는 다른 xcconfig를 함께 읽습니다.

```xcconfig
#include "../../../SNSLogin/APIKeyConfig.xcconfig"
```

이를 `post_install`에서 생성된 xcconfig에 추가할 수도 있습니다.

```ruby
post_install do |installer|
  installer.generated_projects.each do |project|
    project.targets.each do |target|
      target.build_configurations.each do |config|
        xcconfig_path = config.base_configuration_reference.real_path
        include_line = '#include "../../../SNSLogin/APIKeyConfig.xcconfig"'
        contents = File.read(xcconfig_path)

        unless contents.include?(include_line)
          File.open(xcconfig_path, "a") { |file| file.puts include_line }
        end
      end
    end
  end
end
```

이 코드는 CocoaPods가 만든 **모든 타깃의 Debug·Release xcconfig**를 순회합니다. 따라서 앱용 `Pods-SNSLogin.debug.xcconfig`뿐 아니라 `naveridlogin-sdk-ios.debug.xcconfig`에도 같은 include가 추가됩니다.

Pod 타깃 자체에서 해당 값이 필요한 것이 아니라면 이처럼 전체 타깃을 수정할 필요가 없습니다. 또한 생성된 xcconfig는 `pod install` 때 다시 만들어지므로 중복 추가를 막는 처리도 필요합니다.

## 앱 설정에는 별도 xcconfig 사용하기

앱의 API 키나 환경값을 전달하는 목적이라면 앱이 관리하는 Debug·Release 설정 파일을 두는 방법이 더 명확합니다.

```xcconfig
// Debug.xcconfig
#include "../Pods/Target Support Files/Pods-SNSLogin/Pods-SNSLogin.debug.xcconfig"
#include "APIKeyConfig.xcconfig"
```

```xcconfig
// Release.xcconfig
#include "../Pods/Target Support Files/Pods-SNSLogin/Pods-SNSLogin.release.xcconfig"
#include "APIKeyConfig.xcconfig"
```

Xcode에서 앱 타깃의 `Base Configuration`을 각각 `Debug.xcconfig`와 `Release.xcconfig`로 지정합니다.

```text
SNSLogin 앱 타깃
  → Debug.xcconfig 또는 Release.xcconfig
      ├─ CocoaPods 빌드 설정
      └─ APIKeyConfig.xcconfig
```

`APIKeyConfig.xcconfig`에는 앱에서 사용할 값을 정의합니다.

```xcconfig
KAKAO_NATIVE_APP_KEY = YOUR_KEY
NAVER_CONSUMER_KEY = YOUR_KEY
NAVER_CONSUMER_SECRET = YOUR_SECRET
```

API 키 파일은 `.gitignore`에 추가하고 저장소에는 예제 파일만 올립니다. xcconfig 값을 `Info.plist`에 넣으면 최종 앱 번들에서 읽을 수 있으므로 실제 비밀을 안전하게 보관하는 수단은 아닙니다.

## SNSLogin 프로젝트의 결론

이 프로젝트의 네이버 SDK는 Pod을 빌드할 때 API 키를 요구하지 않습니다. 앱이 `Info.plist`에서 값을 읽고 `AppDelegate`에서 네이버 SDK에 직접 전달합니다.

```text
APIKeyConfig.xcconfig
  → Info.plist
  → SNSConfigurations
  → AppDelegate
  → NaverThirdPartyLoginConnection
```

따라서 `naveridlogin-sdk-ios.debug.xcconfig`와 `naveridlogin-sdk-ios.release.xcconfig`에 `APIKeyConfig.xcconfig`를 include할 필요가 없습니다. Podfile에는 SDK 설치 선언만 있으면 됩니다.

```ruby
target 'SNSLogin' do
  use_frameworks!
  pod 'naveridlogin-sdk-ios'
end
```

앱의 CocoaPods 설정과 API 키 설정은 별도의 Debug·Release xcconfig에서 합치는 것이 좋습니다.


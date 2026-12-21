# 📲 i9eRun 앱 다운로드 & 자동 업데이트 허브 (`app-releases`)

앞으로 개발되는 모든 안드로이드 앱의 **공식 APK 다운로드 및 인앱 자동 업데이트 전용 Public 저장소**입니다.  
소스 코드 저장소가 Private이거나 여러 개로 나뉘어도, 모든 앱을 이 저장소 한 곳에서 안전하게 내려받고 자동 업데이트할 수 있습니다.

- **🌐 모바일 전용 앱 다운로드 페이지 (GitHub Pages):**  
  https://i9eRun.github.io/app-releases/

---

## 📱 등록된 앱 목록

| 앱 이름 | 앱 ID | 최신 버전 | 업데이트 매니페스트 | APK 바로 다운로드 |
|---|---|---|---|---|
| 🐉 **민준이의 방학 영어 모험** | `minjun-english-quest` | `v2.1.0` | [latest.json](https://raw.githubusercontent.com/i9eRun/app-releases/main/apps/minjun-english-quest/latest.json) | [📲 minjun-english-quest.apk](https://github.com/i9eRun/app-releases/releases/download/minjun-english-quest-v2.1.0/minjun-english-quest.apk) |

---

## 🧩 멀티 앱 자동 업데이트 구조

각 앱은 서로 충돌하지 않도록 고유 `appId` 폴더의 `latest.json`을 조회합니다.

```text
app-releases/
├── index.html                           # 모바일 앱 스토어 스타일 다운로드 웹페이지
├── catalog.json                         # 전체 등록 앱 목록
├── apps/
│   └── <appId>/
│       └── latest.json                  # 해당 앱 전용 최신 버전 & APK URL 매니페스트
└── scripts/
    └── publish-app.ps1                  # 새 앱/새 버전 1줄 자동 발행 스크립트
```

### `latest.json` 표준 스키마 (앞으로 만들 모든 앱 공통)
```json
{
  "appId": "minjun-english-quest",
  "appName": "민준이의 영어모험",
  "versionName": "2.1.0",
  "versionCode": 4,
  "releaseTag": "minjun-english-quest-v2.1.0",
  "apkDownloadUrl": "https://github.com/i9eRun/app-releases/releases/download/minjun-english-quest-v2.1.0/minjun-english-quest.apk",
  "releasePageUrl": "https://github.com/i9eRun/app-releases/releases/tag/minjun-english-quest-v2.1.0",
  "releaseNotes": "변경 사항 요약",
  "apkSizeBytes": 2873000,
  "updatedAt": "2026-12-21T05:00:00Z"
}
```

---

## 🚀 새 앱 또는 새 버전 등록 방법

### 방법 1) 로컬에서 1줄 명령으로 바로 배포 (`scripts/publish-app.ps1`)
```powershell
.\scripts\publish-app.ps1 `
  -AppId "my-new-app" `
  -AppName "우리집 새 앱" `
  -Icon "🚀" `
  -Description "새로운 안드로이드 앱" `
  -VersionName "1.0.0" `
  -VersionCode 1 `
  -ApkPath "C:\path\to\app-release.apk" `
  -ReleaseNotes "첫 번째 버전 출시!"
```

### 방법 2) 개별 앱의 GitHub Actions에서 자동 발행
개발 저장소(예: `minjun-english-quest`)의 **Settings → Secrets → Actions**에 `app-releases` 쓰기 권한이 있는 GitHub PAT를 `RELEASE_HUB_TOKEN`으로 등록하면, 태그 푸시만으로 빌드된 APK가 자동으로 이 저장소에 발행됩니다!

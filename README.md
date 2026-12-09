# update

연구용으로 따로 지정한 앱들의 **자동 업데이트 전용 공개 저장소**입니다. 소스 코드는 각 앱의 비공개 저장소에 있고, 여기에는 배포 파일과 목록만 둡니다.

## 동작

- 앱은 고정 주소 `https://raw.githubusercontent.com/cocochrispark/update/main/updates.json` 을 주기적으로 읽습니다.
- 자기 항목(`apps.<앱 이름>`)의 `version` 이 지금보다 높으면 `url` 의 파일을 받습니다.
- 받은 파일의 `size`·`sha256` 을 확인한 뒤 스스로를 바꿉니다.
- 실행 파일은 이 저장소의 릴리스(`<앱>-v<버전>` 태그)에 올립니다.

## updates.json

```json
{
  "schema": 1,
  "apps": {
    "cm2win": {
      "version": "0.1.5",
      "url": "https://github.com/cocochrispark/update/releases/download/cm2win-v0.1.5/cm2win.exe",
      "sha256": "소문자 64자리",
      "size": 19419136,
      "notes": "바뀐 점 한 줄",
      "published": "2026-12-09"
    }
  }
}
```

## 새 버전 올리기

```powershell
.\publish.ps1 -App cm2win -Version 0.1.6 -File C:\path\cm2win.exe -Notes "바뀐 점"
```

이 명령 하나로 다음을 모두 처리합니다.

1. 릴리스 `cm2win-v0.1.6` 을 만들고 파일을 올립니다.
2. 해시와 크기를 계산해 `updates.json` 을 고칩니다.
3. 바뀐 내용을 커밋하고 푸시합니다.

푸시한 뒤 몇 분 안에 각 PC의 앱이 새 버전을 받습니다. raw 주소는 최대 5분 정도 캐시됩니다.

## 등록된 앱

| 이름 | 설명 |
|---|---|
| cm2win | CM2 for Windows |

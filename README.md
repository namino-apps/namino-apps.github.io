# NaMiNo Apps 홈페이지

https://namino-apps.github.io 의 원본이다. `main`에 푸시하면 GitHub Pages가 Jekyll로 만들어 바로 공개한다.

## 주소

| 주소 | 내용 | 파일 |
| --- | --- | --- |
| `/` | 언어 선택. 전에 고른 언어 → 브라우저의 첫 번째 언어 → 영어 순서로 자동 이동 | `index.html` |
| `/ko/` | 언어별 첫 화면 | `ko/index.html` |
| `/ko/metalledger/` | 앱 소개 | `ko/metalledger/index.html` |
| `/ko/metalledger/privacy/` | 앱의 각 페이지 | `ko/metalledger/privacy.html` |
| `/ko/metalledger/guide/` | 가이드의 최신 판으로 자동 이동(iPad는 iPad용) | `ko/metalledger/guide.html` |
| `/ko/metalledger/guide/v1/` | 가이드 1판, iPhone | `ko/metalledger/guide/v1.html` |
| `/ko/metalledger/guide/v1/ipad/` | 가이드 1판, iPad | `ko/metalledger/guide/v1/ipad.html` |

`ja`, `en`, `ko`가 같은 모양이다. 앱에 없는 언어의 페이지는 만들지 않으며 `_data/apps.yml`의 `page_languages`에 있는 언어만 적는다(귀금속 앱은 `ja`, `ko`). 언어 메뉴, 검색엔진용 언어 연결(hreflang), 관련 페이지 카드는 파일이 있으면 자동으로 만들어진다.

## 폴더

- `_data/languages.yml` 언어 목록 / `_data/apps.yml` 앱 정보와 App Store 주소 / `_data/text/언어.yml` 공통 문구와 앱 소개
- `_layouts`, `_includes` 모든 페이지가 함께 쓰는 틀 / `assets` 디자인(`site.css`), 스크립트와 그림
- `ja`, `en`, `ko` 언어별 본문
- `_data/legacy.yml`, `_legacy` 예전 주소 / `_tools/check.rb` 검사

## 자주 하는 일

**본문 고치기** 해당 언어의 파일만 고친다. 개인정보처리방침은 나라별 법에 맞춰 쓴 글이므로 다른 언어의 번역으로 덮어쓰지 않는다. 내용이 바뀌면 파일 위쪽의 `date`도 바꾼다.

**언어 추가** (예: 중국어 `zh`)
1. `_data/languages.yml`에 한 줄을 더한다.
2. `_data/text/ko.yml`을 `zh.yml`로 복사해 번역하고, 모든 언어 파일의 `stores`에 `zh`를 더한다.
3. `ko` 폴더를 `zh`로 복사해 본문을 번역하고, 위쪽의 `redirect_from` 줄은 지운다.
4. 아래 검사를 실행한다. 빠진 문구와 페이지가 모두 나온다.

App Store 배지는 Apple이 제공하는 그림을 `assets/app-store/zh.svg`에 둔다. 없으면 글자 버튼으로 나온다.

**앱 추가** `_data/apps.yml`과 각 `_data/text/언어.yml`의 `apps`에 앱을 더하고, `assets/앱/`에 아이콘과 스크린샷을, 언어별 폴더에 본문을 넣는다.

**페이지 추가** 언어마다 `앱/페이지.html`을 만들고 `_data/apps.yml`의 `pages`와 각 문구 파일의 `pages`에 더한다.

**출시 전 앱의 페이지** 약관과 개인정보처리방침만 먼저 공개할 때는 `_data/apps.yml`에 `hidden: true`로 앱을 더한다. 첫 화면과 다른 앱의 페이지에 나오지 않고 검색엔진에도 올리지 않으며, 주소를 아는 사람만 연다. 출시할 때는 `hidden` 줄을 지우고 `store`, `store_default`, `screens`, `shots`와 문구의 `pills`, `store_lead`, `shots`, 언어별 `index.html`과 `support.html`(`pages`에도 추가)을 채운다. 빠진 것은 아래 검사에서 나온다.

**가이드의 새 판 만들기** 앱을 낼 때마다가 아니라 화면이나 사용법이 크게 바뀔 때만 만든다. 작은 수정은 지금 판을 고친다. 개인정보처리방침과 면책사항은 판을 나누지 않는다.
1. 언어마다 `guide/v2.html`과 `guide/v2/ipad.html`, 그림 폴더 `assets/metalledger/guide/v2`를 만든다. `v1`은 이전 앱이 쓰므로 지우지 않는다.
2. 언어마다 `guide.html`의 `forward`와 `forward_ipad`를 `v2`로 바꾼다. 판이 없는 주소와 예전 주소가 새 판으로 이어진다.
3. `support.html`의 가이드 링크도 `v2`로 바꾼다.

**귀금속 앱 한국 출시 뒤** `_data/apps.yml`의 `metalledger` → `store`에 `ko: https://apps.apple.com/kr/app/id6847201492` 한 줄을 더하면 한국 링크와 '출시됨'으로 바뀐다. `languages`에 `ko`를, 한국어 스크린샷이 있으면 `screens`에 `ko: ko`를 더하고, `_data/text/ko.yml`의 `store_lead`도 고친다.

## 예전 주소를 지우면 안 되는 이유

이미 설치된 앱과 App Store가 `/privacy/metalledger/`, `/support/barohead/ko/` 같은 예전 주소를 연다. 본문 파일의 `redirect_from`, `_legacy`와 `_data/legacy.yml`을 지우면 앱에서 개인정보처리방침이 열리지 않는다. 공개한 주소를 또 바꿀 때는 `redirect_from`과 `legacy.yml`에 지금 주소를 더한다.

## 미리 보기와 검사

GitHub Pages와 같은 버전(Ruby 3.3)으로 만든다.

```bash
bundle config set --local path vendor
bundle install
bundle exec jekyll serve   # http://localhost:4000 에서 미리 보기
```

푸시하기 전에는 새로 만들어 검사한다.

```bash
bundle exec jekyll build
ruby _tools/check.rb
```

검사는 빠진 번역과 페이지, 끊어진 링크와 위치, 언어 연결, 예전 주소를 확인한다. `문제 없음`이 나온 뒤 푸시한다.

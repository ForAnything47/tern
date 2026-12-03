# tern

코딩 에이전트(Codex, Claude Code 등)를 다루는 Rust + [GPUI](https://gpui.rs) 데스크톱 클라이언트예요.

> tern은 [T3 Code](https://github.com/pingdotgg/t3code) 소스 코드를 기반으로 만든 **비공식** 파생 프로젝트예요. T3 Tools, Inc.와 제휴하거나 보증받거나 함께 관리하는 프로젝트가 아니에요.

## 상태

초기 골격 단계예요. 다음 순서로 진행해요.

1. GPUI 클라이언트가 upstream Node 서버에 붙어서, 스레드 목록, 채팅, 승인처럼 직접 쓰는 화면부터 동작하게 만들어요.
2. 클라이언트와 서버가 함께 쓰는 와이어 타입을 `crates/protocol`로 옮겨요.
3. 서버 기능을 하나씩 `crates/server`로 옮겨서 Node 서버를 대체해요.

## 구조

[![tern 코드 지도](https://raw.githubusercontent.com/terndotdev/tern/crate-map/crate-map.svg)](https://raw.githubusercontent.com/terndotdev/tern/crate-map/crate-map.svg)

블록 넓이는 코드 줄 수예요. 파일 블록 안의 가는 선 하나가 실제 코드 한 줄이에요. 들여쓰기와 길이도 그 줄 그대로예요. 오른쪽 아래는 그림을 그린 커밋과 날짜예요.

- 왼쪽은 데스크톱 앱이에요. 위에서부터 App(`crates/app`), Feature, 그 아래 Core와 Foundation이 있어요.
- Feature는 기능마다 로직, 뷰, 인터페이스 크레이트가 한 묶음이에요.
- 의존성은 아래로만 흘러요. 규칙은 `docs/crates.md`에 있고, CI가 `scripts/check-layers.py`로 검사해요.
- 오른쪽은 upstream 서버를 Rust로 옮기는 `crates/server`예요. 공급자 어댑터를 돌리는 Node 브리지(`bridge/`)도 함께 표시했어요.

그림은 `scripts/crate-map.py`가 만들어요. main에 머지될 때마다 CI가 다시 그려서 `crate-map` 브랜치에 올려요.

```text
UPSTREAM_REF   포팅 기준점인 opficdev/t3code 커밋 SHA
upstream/      기준점 커밋의 체크아웃 (gitignore, scripts/fetch-upstream.sh로 받음)
```

## 실행

Rust 버전은 `rust-toolchain.toml`을 따라 rustup이 맞춰 줘요.

### Linux 데스크톱

KDE Wayland에서 대화, 한글 입력, 터미널과 파일 열기를 검증했어요. X11은 Xvfb에서 창이 뜨는 것까지 확인했어요. 빌드에는 C/C++ 빌드 도구와 Python 3이, 실행에는 그래픽 세션과 Vulkan 드라이버가 필요해요. 기본 앱으로 파일을 열 때는 `xdg-open`을 사용해요. Ubuntu 빌드에 사용하는 시스템 패키지는 [CI 설정](.github/workflows/ci.yml)에 있어요.

저장소 루트에서 다음 명령을 실행하세요.

```sh
./scripts/install-linux.sh
```

`tern`과 로컬 프록시 `tern-server`가 `~/.local/bin`에 함께 설치돼요. 앱 메뉴에서 **tern**을 선택하거나 `~/.local/bin/tern`을 실행하세요. 런처 파일은 `$XDG_DATA_HOME/applications`(기본 `~/.local/share/applications`)에 설치돼요. 개발용 빌드는 설치 명령에 `--debug`를 붙여요.

### macOS

Xcode와 Metal 셰이더 컴파일러가 필요해요. 저장소 루트에서 `cargo run -p tern`으로 실행해요.

### 서버 연결

로컬에서 실행 중인 T3 서버가 있으면 자동으로 페어링해요. 설정에서 로컬 서버 자동 시작을 켜면 설치된 `t3` CLI로 서버를 시작할 수 있어요. 에이전트와 대화하려면 서버 쪽에 사용할 공급자 CLI와 로그인이 필요해요. 원격 서버는 연결 화면에 페어링 링크를 붙여 넣으세요. 개발 중에는 `TERN_SERVER`와 `TERN_TOKEN`으로 연결 대상을 지정할 수도 있어요.

빌드에는 upstream 코드가 필요 없어요. 포팅할 때 참고하려면 `./scripts/fetch-upstream.sh`로 받아 주세요.

## upstream 기준점

`UPSTREAM_REF`에 적힌 커밋이 "upstream의 어느 커밋까지 따라왔는지"를 나타내요. `./scripts/fetch-upstream.sh`는 그 커밋을 `upstream/`에 shallow로 받아요. `upstream/`은 gitignore돼 있어요.

upstream 변경을 반영할 때는 기준점을 올리는 커밋을 따로 만들어요.

```sh
./scripts/fetch-upstream.sh --bump
git commit -am "chore(upstream): bump to $(git -C upstream rev-parse --short HEAD)"
```

submodule을 쓰지 않는 이유는, upstream에 `.gitmodules` 항목이 없는 gitlink가 있어서 재귀 submodule clone이 실패하기 때문이에요.

## 기여 규칙

- `main`에는 PR로만 반영하고, 스쿼시 머지만 허용해요. PR 제목이 그대로 커밋 제목이 돼요.
- PR 제목은 upstream처럼 `fix(app): ...`, `feat(protocol): ...` 형식을 따라요.
- CI는 `cargo fmt --check`, `cargo clippy -D warnings`, `cargo test`를 돌려요.

## 라이선스

[MIT](LICENSE). upstream T3 Code의 저작권 표기를 함께 유지해요. T3 Code의 이름, 로고, 아이콘 같은 브랜드 자산은 쓰지 않아요([upstream TRADEMARK.md](https://github.com/pingdotgg/t3code/blob/main/TRADEMARK.md)).

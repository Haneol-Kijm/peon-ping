# Codex Overlay

## Fork Notice

이 저장소는 원본 [`PeonPing/peon-ping`](https://github.com/PeonPing/peon-ping)을 바탕으로 운영 중인 개인 fork이며, 그 위에 실험적 변경과 로컬 overlay를 얹어 관리한다.

유지보수는 best-effort 기준으로만 이뤄진다. 안정성, API 호환성, 업스트림과의 동기화 수준을 보장하지 않으며, 이 저장소의 변경에는 AI-assisted 작업이 포함된다.

원본 저장소의 저작권 및 라이선스 고지는 계속 존중한다. 별도 명시가 없는 한 이 fork 역시 같은 MIT 라이선스 조건을 따른다. 자세한 내용은 저장소의 `LICENSE`를 기준으로 본다.

원격 구성 원칙:

- `origin`: 개인 fork
- `upstream`: `PeonPing/peon-ping`

이 폴더는 upstream `peon-ping` 위에 따로 유지하는 Codex 전용 사설 변경을 보관한다.

현재 보관 대상:

- `codex_notify_wrapper.sh`
  - Codex 실행 경로에서 `SSH_*` 환경 전파가 빠지는 경우를 보정한다.
  - `PLATFORM=ssh`, `PEON_RELAY_HOST=localhost`, `PEON_RELAY_PORT=19998`를 강제로 넣은 뒤 upstream `adapters/codex.sh`를 호출한다.

- `apply.sh`
  - wrapper를 실제 런타임 경로 `~/.claude/hooks/peon-ping/adapters/`에 복사한다.
  - `~/.codex/config.toml`의 `notify` 설정이 기대값과 맞는지 점검한다.

운영 원칙:

- 이 레포는 저장소다. 실운영 경로로 직접 쓰지 않는다.
- 실운영 경로는 계속 `~/.claude/hooks/peon-ping`이다.
- upstream 갱신 후에는 `install.sh`로 재설치하고, 그 다음 `overlay/codex/apply.sh`를 다시 실행한다.

권장 순서:

1. upstream 기준 런타임 재설치
2. `bash overlay/codex/apply.sh`
3. `~/.codex/config.toml`의 `notify`가 wrapper를 가리키는지 확인
4. 원격 세션에서 `curl -sf http://127.0.0.1:19998/health && echo OK || echo FAIL`
5. Codex 알림 스모크 테스트

메모:

- 이 overlay는 코드 패치만 다룬다.
- `~/.codex/config.toml`, `~/.claude/hooks/peon-ping/config.json` 같은 파일은 운영 설정이지 overlay 코드 자체는 아니다.

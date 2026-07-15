# PLANiT MCP

PLANiT Institute의 연구 콘텐츠(보고서·인사이트·팀·섹터·방법론·지식그래프)를
Claude 등 AI 클라이언트에서 직접 조회하는 공개 [MCP](https://modelcontextprotocol.io) 서버입니다.

> Public read-only MCP server for [PLANiT Institute](https://planit.institute) research content — reports, insights, team, sectors, methodology, and the knowledge graph. Bilingual (EN/KO). No auth required.

```
https://planit.institute/mcp
```

- **read-only** — 웹사이트에 공개된 콘텐츠만 노출, 인증 불필요
- 사이트와 동일한 데이터베이스에서 실시간으로 읽음
- 한/영 이중 언어 (`*_en` / `*_ko` 필드)

---

## 설치

클라이언트마다 등록 위치가 **다릅니다**. 아래에서 본인이 쓰는 것만 따라 하면 됩니다.

| 쓰는 것 | 설정 위치 | 적용 범위 |
|---|---|---|
| **claude.ai / Claude Desktop 앱** | 계정 커넥터 (웹 UI에서 1회) | 그 계정의 **모든 챗** (웹+데스크톱) |
| **Claude Code** (터미널) | `claude mcp add` (1회) | 이 컴퓨터의 **모든 프로젝트** |
| 기타 MCP 클라이언트 | 각자 설정 파일 | 클라이언트별 |

> ⚠️ 세 곳은 서로 설정을 공유하지 않습니다. claude.ai에 등록해도 Claude Code에는 안 생기고, 그 반대도 마찬가지입니다.

### 1) claude.ai / Claude Desktop 앱 — 모든 챗에서 쓰기

**한 번만 등록하면 그 계정의 모든 챗(웹+데스크톱 앱)에서 영구적으로 사용됩니다.**

1. [claude.ai](https://claude.ai) → 좌하단 프로필 → **Settings** → **Connectors**
   (Connectors가 "Customize"로 이동했다는 안내가 나오면 그 링크를 따라가세요)
2. 우측 상단 **Add ▾** 버튼 → **Add custom connector**
3. 입력 후 **Add**:
   - **Name:** `PLANiT`
   - **Remote MCP server URL:** `https://planit.institute/mcp`
4. **Claude Desktop 앱을 쓴다면 완전 재시작 (⌘Q 후 재실행)**
5. **새 챗**을 열고 물어보세요: *"PLANiT 섹터 목록 보여줘"*

#### ⚠️ 흔한 함정 (실제로 겪은 것들)

| 증상 | 원인 / 해결 |
|---|---|
| 커넥터 검색/디렉토리에 "PLANiT"이 없음 | **정상입니다.** 공개 카탈로그에 등록된 앱이 아니라 커스텀 커넥터입니다. 검색하지 말고 **Add ▾ → Add custom connector**로 URL을 직접 입력하세요. |
| 등록했는데 챗에서 "연결된 커넥터 없음" | **기존에 열려 있던 챗에는 자동으로 붙지 않습니다.** 앱 완전 재시작 → **새 챗**에서 시도. 입력창 옆 ➕ → Connectors에서 PLANiT 토글도 확인. |
| Desktop 앱 설정 파일(`claude_desktop_config.json`)에 넣어야 하나? | **아니요.** 그 파일은 로컬 실행형(stdio) 서버용입니다. 계정 커넥터로 등록하면 데스크톱 앱에도 자동 반영됩니다. 이중 등록하지 마세요. |

### 2) Claude Code (터미널) — 모든 프로젝트에서 쓰기

아무 폴더에서나 한 줄:

```bash
claude mcp add --transport http --scope user planit https://planit.institute/mcp
```

또는 자동 검증까지 해주는 설치 스크립트:

```bash
curl -fsSL https://raw.githubusercontent.com/PLANiT-Institute/mcp/main/install.sh | bash
```

확인:

```bash
claude mcp list   # → planit: https://planit.institute/mcp (HTTP) - ✓ Connected
```

팀 저장소에서 공유하려면 프로젝트 루트 `.mcp.json`:

```json
{
  "mcpServers": {
    "planit": {
      "type": "http",
      "url": "https://planit.institute/mcp"
    }
  }
}
```

### 3) 기타 MCP 클라이언트 (Cursor 등)

Streamable HTTP 원격 서버를 지원하는 클라이언트라면 위 `.mcp.json`과 같은 형식으로
`https://planit.institute/mcp` 를 등록하면 됩니다.

---

## 제공 툴

| 툴 | 설명 |
|---|---|
| `search_content` | 한/영 키워드 검색 — 제목·요약·본문 전체 |
| `list_sectors` | 연구 섹터 + 섹터별 보고서/인사이트 수 |
| `list_works` / `get_work` | 보고서 목록·상세 (본문 + PDF 링크) |
| `list_insights` / `get_insight` | 인사이트 목록·상세 |
| `list_team` / `get_team_member` | 팀 프로필 + 해당 팀원의 저작물 |
| `get_methodology` | 방법론 영역, 오픈소스 저장소, 관련 저작물 |
| `get_about` | 기관 소개 |
| `get_ontology` | [planit.institute/map](https://planit.institute/map)과 동일한 지식그래프 |

## 예시 프롬프트

- "PLANiT 섹터별로 보고서가 몇 개씩 있는지 정리해줘"
- "Summarize PLANiT's work on agrivoltaics"
- "PLANiT에서 수소 관련 자료 찾아서 요약해줘"
- "PLANiT 온톨로지에서 해운 섹터에 연결된 것들 보여줘"

## 동작 확인 (개발자용)

서버가 살아있는지 curl로 직접 확인:

```bash
curl -s -X POST https://planit.institute/mcp \
  -H 'Content-Type: application/json' \
  -H 'Accept: application/json, text/event-stream' \
  -d '{"jsonrpc":"2.0","id":1,"method":"tools/call","params":{"name":"list_sectors","arguments":{}}}'
```

8개 섹터가 JSON으로 돌아오면 정상입니다.

---

문의: [contact@planit.institute](mailto:contact@planit.institute) · 웹사이트: [planit.institute](https://planit.institute)

# TriDev 2.0

Bộ quy tắc lập trình tiếng Việt cho Codex, Claude Code và Antigravity. Phát triển từ [multica-ai/andrej-karpathy-skills](https://github.com/multica-ai/andrej-karpathy-skills). Đây là hướng dẫn cho trợ lý lập trình. Các quy tắc không tự chạy test hay chặn thao tác như CI.

## Cài cho một dự án trên Windows

Mở PowerShell tại nơi muốn tải TriDev. Thay đường dẫn ví dụ bằng thư mục dự án đã tồn tại.

```powershell
git clone https://github.com/kmthanh1096-cmd/TriDev.git
Set-Location TriDev
.\install.ps1 -Project "D:\Code\My App" -WhatIf
.\install.ps1 -Project "D:\Code\My App"
```

- Lệnh có -WhatIf chỉ xem trước. Bộ cài sao chép nội dung [AGENTS.md](AGENTS.md) thành AGENTS.md cho Codex và Antigravity, CLAUDE.md cho Claude Code. Không cần cài plugin gốc.
- Nếu tệp đã tồn tại, chương trình bỏ qua tệp đó. So sánh và ghép thủ công các quy tắc cần dùng, giữ hướng dẫn riêng của dự án. Nếu PowerShell chặn script, có thể sao chép thủ công theo cách trên.
- Mở phiên mới tại thư mục dự án. Hỏi “Hãy tóm tắt quy tắc TriDev đang áp dụng và nêu nguồn đã đọc”. Nếu công cụ chưa nhận, yêu cầu đọc trực tiếp AGENTS.md.
- Chỉnh AGENTS.md trong fork để cá nhân hóa. Bản đã cài là bản sao tĩnh. Khi cập nhật, xem diff và ghép thay đổi vào cả hai tệp. Khi gỡ, chỉ xóa tệp do lần cài tạo nếu chưa có sửa đổi khác.
- Fork công khai. Giữ thông tin dự án nội bộ và dữ liệu thật ở máy của bạn.

### Kiểm tra bản đã cài, không ghi tệp

```powershell
.\install.ps1 -Project "D:\Code\My App" -Check
```

- `MATCH`: nội dung giống mẫu trong bản TriDev đang chạy, bỏ qua BOM và kiểu xuống dòng.
- `DIFFERENT`: khác mẫu. Có thể là bản cũ **hoặc** tệp đã tùy chỉnh; hãy xem diff trước khi ghép.
- `MISSING`, `NOT_A_FILE`, `UNREADABLE`: chưa có tệp, đường dẫn là thư mục hoặc không đọc được.
- `-Check` không cài và không cập nhật tệp. Khác với `-WhatIf` (xem trước thao tác cài), chế độ này đối chiếu nội dung hiện tại. Cảnh báo về tệp quy tắc khác ở gốc dự án chỉ là gợi ý; kết quả không xác nhận IDE đang nạp tệp nào.

## Câu lệnh mẫu

- “Audit luồng gửi biểu mẫu. Chưa sửa code. Xếp lỗi theo tác động và chỉ rõ cách tái hiện.”
- “Sửa lỗi tạo hai bản ghi khi thử lại sau timeout. Viết test hồi quy và báo kết quả.”
- “Đọc kế hoạch hiện tại, đối chiếu mã nguồn và tiếp tục mục chưa hoàn thành đầu tiên.”

## Tài liệu gốc

Phần tiếng Anh dưới đây mô tả bản upstream. Các lệnh cài plugin bên dưới trỏ tới bản gốc. Dùng hướng dẫn PowerShell ở trên để cài bản TriDev.

---

# Karpathy-Inspired Claude Code Guidelines

> Check out my new project [Multica](https://github.com/multica-ai/multica) — an open-source platform for running and managing coding agents with reusable skills.
>
> Follow me on X: [https://x.com/jiayuan_jy](https://x.com/jiayuan_jy)

A single `CLAUDE.md` file to improve Claude Code behavior, derived from [Andrej Karpathy's observations](https://x.com/karpathy/status/2015883857489522876) on LLM coding pitfalls.

English | [简体中文](./README.zh.md)

## The Problems

From Andrej's post:

> "The models make wrong assumptions on your behalf and just run along with them without checking. They don't manage their confusion, don't seek clarifications, don't surface inconsistencies, don't present tradeoffs, don't push back when they should."

> "They really like to overcomplicate code and APIs, bloat abstractions, don't clean up dead code... implement a bloated construction over 1000 lines when 100 would do."

> "They still sometimes change/remove comments and code they don't sufficiently understand as side effects, even if orthogonal to the task."

## The Solution

Four principles in one file that directly address these issues:

| Principle | Addresses |
|-----------|-----------|
| **Think Before Coding** | Wrong assumptions, hidden confusion, missing tradeoffs |
| **Simplicity First** | Overcomplication, bloated abstractions |
| **Surgical Changes** | Orthogonal edits, touching code you shouldn't |
| **Goal-Driven Execution** | Leverage through tests-first, verifiable success criteria |

## The Four Principles in Detail

### 1. Think Before Coding

**Don't assume. Don't hide confusion. Surface tradeoffs.**

LLMs often pick an interpretation silently and run with it. This principle forces explicit reasoning:

- **State assumptions explicitly** — If uncertain, ask rather than guess
- **Present multiple interpretations** — Don't pick silently when ambiguity exists
- **Push back when warranted** — If a simpler approach exists, say so
- **Stop when confused** — Name what's unclear and ask for clarification

### 2. Simplicity First

**Minimum code that solves the problem. Nothing speculative.**

Combat the tendency toward overengineering:

- No features beyond what was asked
- No abstractions for single-use code
- No "flexibility" or "configurability" that wasn't requested
- No error handling for impossible scenarios
- If 200 lines could be 50, rewrite it

**The test:** Would a senior engineer say this is overcomplicated? If yes, simplify.

### 3. Surgical Changes

**Touch only what you must. Clean up only your own mess.**

When editing existing code:

- Don't "improve" adjacent code, comments, or formatting
- Don't refactor things that aren't broken
- Match existing style, even if you'd do it differently
- If you notice unrelated dead code, mention it — don't delete it

When your changes create orphans:

- Remove imports/variables/functions that YOUR changes made unused
- Don't remove pre-existing dead code unless asked

**The test:** Every changed line should trace directly to the user's request.

### 4. Goal-Driven Execution

**Define success criteria. Loop until verified.**

Transform imperative tasks into verifiable goals:

| Instead of... | Transform to... |
|--------------|-----------------|
| "Add validation" | "Write tests for invalid inputs, then make them pass" |
| "Fix the bug" | "Write a test that reproduces it, then make it pass" |
| "Refactor X" | "Ensure tests pass before and after" |

For multi-step tasks, state a brief plan:

```
1. [Step] → verify: [check]
2. [Step] → verify: [check]
3. [Step] → verify: [check]
```

Strong success criteria let the LLM loop independently. Weak criteria ("make it work") require constant clarification.

## Install

**Option A: Claude Code Plugin (recommended)**

From within Claude Code, first add the marketplace:
```
/plugin marketplace add forrestchang/andrej-karpathy-skills
```

Then install the plugin:
```
/plugin install andrej-karpathy-skills@karpathy-skills
```

This installs the guidelines as a Claude Code plugin, making the skill available across all your projects.

**Option B: CLAUDE.md (per-project)**

New project:
```bash
curl -o CLAUDE.md https://raw.githubusercontent.com/forrestchang/andrej-karpathy-skills/main/CLAUDE.md
```

Existing project (append):
```bash
echo "" >> CLAUDE.md
curl https://raw.githubusercontent.com/forrestchang/andrej-karpathy-skills/main/CLAUDE.md >> CLAUDE.md
```

## Using with Cursor

This repository includes a committed Cursor project rule ([`.cursor/rules/karpathy-guidelines.mdc`](.cursor/rules/karpathy-guidelines.mdc)) so the same guidelines apply when you open the project in Cursor. See **[CURSOR.md](CURSOR.md)** for setup, using the rule in other projects, and how this relates to Claude Code.

## Key Insight

From Andrej:

> "LLMs are exceptionally good at looping until they meet specific goals... Don't tell it what to do, give it success criteria and watch it go."

The "Goal-Driven Execution" principle captures this: transform imperative instructions into declarative goals with verification loops.

## How to Know It's Working

These guidelines are working if you see:

- **Fewer unnecessary changes in diffs** — Only requested changes appear
- **Fewer rewrites due to overcomplication** — Code is simple the first time
- **Clarifying questions come before implementation** — Not after mistakes
- **Clean, minimal PRs** — No drive-by refactoring or "improvements"

## Customization

These guidelines are designed to be merged with project-specific instructions. Add them to your existing `CLAUDE.md` or create a new one.

For project-specific rules, add sections like:

```markdown
## Project-Specific Guidelines

- Use TypeScript strict mode
- All API endpoints must have tests
- Follow the existing error handling patterns in `src/utils/errors.ts`
```

## Tradeoff Note

These guidelines bias toward **caution over speed**. For trivial tasks (simple typo fixes, obvious one-liners), use judgment — not every change needs the full rigor.

The goal is reducing costly mistakes on non-trivial work, not slowing down simple tasks.

## License

MIT

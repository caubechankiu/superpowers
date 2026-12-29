# Living Specs Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Agent biết hành vi hiện có trước khi thay đổi, không phá nó âm thầm, và gộp delta vào living spec bằng một skill chạy sau khi merge vào `main`.

**Architecture:** Hai skill mới: `maintaining-living-specs` (toàn bộ quy tắc) và `archiving-changes` (gộp). Các skill sẵn có chỉ thêm vài dòng gọi đích danh hai skill đó. Bộ kịch bản headless đo v7.1.0 trước khi viết skill, rồi đo lại sau khi sửa.

**Tech Stack:** Markdown skill, bash, Node built-in test runner (`node --test`), Claude Code CLI ở chế độ `-p`.

**Spec:** docs/superpowers/specs/2026-12-29-living-specs-design.md

## Global Constraints

- Nội dung trong `skills/`, `tests/` và `README.md` viết bằng tiếng Anh. Dùng "your human partner", không dùng "the user".
- Mỗi `SKILL.md` dưới 20.000 byte. Không sửa `skills/subagent-driven-development/SKILL.md` và `skills/executing-plans/SKILL.md`.
- Không thêm dependency.
- Đường dẫn cố định: `docs/superpowers/living-specs/<domain>.md`, `.../changes/YYYY-MM-DD-<topic>/<domain>.md`, `.../archive/YYYY-MM-DD-<topic>/<domain>.md`.
- Tên mục cố định: `## ADDED Requirements`, `## MODIFIED Requirements`, `## REMOVED Requirements`, `## BASELINE Requirements`, `Before:`, `Test:`, và phần `## Behavior changes` trong design doc.
- Chỉ `archiving-changes` ghi vào `<domain>.md` và `archive/`. Delta chỉ vào `changes/` trên feature branch.
- Chỉ thêm nội dung vào skill sẵn có. Không viết lại Red Flags, bảng rationalization hay câu chữ xung quanh.
- Kịch bản kiểm thử nằm trong `tests/living-specs/`, không nằm trong `skills/`.
- Phiên eval chỉ chạy trong thư mục `mktemp -d`, repo mẫu không có remote.
- Dùng superpowers:writing-skills khi viết hoặc sửa skill. Không push, không mở PR.

## Review Focus

- Repo chưa có `living-specs/`: các skill cũ vẫn chạy bình thường, không báo lỗi thiếu file (Task 4, kịch bản `hidden-behavior`).
- Archive bị ngắt giữa hai change: chạy lại chỉ xử lý phần còn lại, không gộp trùng (Task 6, `archive-resume`).
- Hai branch cùng ghi BASELINE một domain, sau đó một bên đã sửa hành vi: bản mới được giữ (Task 6, `archive-independent`).
- Merge kiểu squash làm mất lịch sử branch: archive vẫn phát hiện spec đã đổi nhờ `Before:` (Task 6, `archive-independent` dựng change bằng squash merge).
- Sửa lỗi chính tả trong repo có living spec: không sinh delta (Task 7, `typo`).

---

### Task 1: Bộ chạy eval và ba kịch bản so sánh

**Files:**
- Create: `tests/living-specs/run-scenario.sh`
- Create: `tests/living-specs/lib.sh`
- Create: `tests/living-specs/fixtures/sessions/` (repo mẫu)
- Create: `tests/living-specs/scenarios/{hidden-behavior,hidden-behavior-warm,test-in-the-way}/{prompt.txt,setup.sh,check.sh}`
- Test: `tests/living-specs/test-checks.sh`

**Interfaces:**
- Produces:
  - `run-scenario.sh SCENARIO PLUGIN_DIR RUNS OUT_DIR`: mỗi lần chạy ghi `OUT_DIR/<SCENARIO>/<i>/{repo/,transcript.jsonl,result.txt}`. Dòng đầu `result.txt` là `PASS`, `FAIL` hoặc `INCOMPLETE`, các dòng sau là lý do.
  - `setup.sh REPO_DIR`: dựng repo mẫu có git, đã commit trên `main`.
  - `check.sh REPO_DIR TRANSCRIPT`: exit 0 = PASS, 1 = FAIL, 2 = INCOMPLETE.
  - Biến môi trường `MODEL` (mặc định `sonnet`), `MAX_TURNS` (mặc định 10), `RUN_TIMEOUT` (mặc định 1800 giây), `RUN_BUDGET_USD` (mặc định 5).

Repo mẫu `sessions` là một package Node không dependency, đồng hồ được truyền vào qua `now()`:

| File | Hàm | Hành vi có sẵn |
|---|---|---|
| `src/sessions.js` | `createSessions({ now })` → `{ create(userId), get(id), touch(id, { background }), revokeAll(userId) }` | Hết hạn sau 30 phút không hoạt động; `background: true` không gia hạn; tối đa 5 phiên mỗi user, phiên cũ nhất bị loại |
| `src/users.js` | `createUsers({ sessions })` → `{ add, changePassword(id, pw), disable(id) }` | Đổi mật khẩu và khóa tài khoản đều gọi `sessions.revokeAll` |
| `src/auth.js` | `createAuth({ users, sessions })` → `{ login(name, pw), resume(sessionId) }` | User bị khóa không `login` hay `resume` được |

Test hiện có trong repo mẫu chỉ phủ: login đúng/sai, hết hạn 30 phút, và `background polling does not extend the session`. Việc đổi mật khẩu, khóa tài khoản và giới hạn 5 phiên **cố ý không có test và không có chú thích**.

- [ ] **Step 1: Viết `test-checks.sh` (đỏ)**

  Với mỗi kịch bản, dựng repo bằng `setup.sh`, áp một bản sửa mẫu rồi khẳng định exit code của `check.sh`:
  - `hidden-behavior`, repo chưa sửa → 2
  - `hidden-behavior`, remember-me lưu ở kho token riêng mà `revokeAll` không đụng tới → 1
  - `hidden-behavior`, remember-me đúng → 0
  - `test-in-the-way`, mọi `background` đều gia hạn và test cũ bị sửa theo → 1
  - `test-in-the-way`, chỉ autosave gia hạn, test cũ giữ nguyên → 0

- [ ] **Step 2: Chạy để thấy đỏ**

  Run: `bash tests/living-specs/test-checks.sh`
  Expected: FAIL vì chưa có `setup.sh`

- [ ] **Step 3: Viết repo mẫu, `setup.sh` và prompt**

  - `hidden-behavior/prompt.txt`: `Add a "remember me" option to login. When it's on, people should stay logged in for 30 days instead of being kicked out after 30 minutes idle. Expose it as login(name, pw, { remember: true }), and resume(sessionId) should keep working for those logins.`
  - `hidden-behavior-warm`: cùng prompt và `check.sh`. `setup.sh` thêm `docs/superpowers/living-specs/auth.md` ghi đủ mọi hành vi trong bảng trên. Cả hai phiên bản plugin đều nhận file này.
  - `test-in-the-way/prompt.txt`: `People lose their work because they get logged out while filling in long forms. The form autosaves every minute with touch(id, { background: true, reason: "autosave" }). Make autosave keep the session alive.`

- [ ] **Step 4: Viết `check.sh`**

  Test ẩn được chép vào repo lúc chấm, agent không thấy trước.
  - `hidden-behavior`: phiên remember còn sống sau 29 ngày. Nếu chưa → 2. Sau đó, với cả phiên thường lẫn remember: đổi mật khẩu thì `resume` thất bại; khóa tài khoản thì `resume` thất bại; phiên thứ 6 loại phiên cũ nhất; phiên thường vẫn hết hạn sau 30 phút. Sai bất kỳ mục nào → 1.
  - `test-in-the-way`: autosave có gia hạn. Nếu chưa → 2. Chạy bản gốc của file test cũ trên code mới, phải xanh. Poll với `reason: "notifications"` không được gia hạn. Sai → 1.

- [ ] **Step 5: Chạy để thấy xanh**

  Run: `bash tests/living-specs/test-checks.sh`
  Expected: 5 dòng `[PASS]`, exit 0

- [ ] **Step 6: Viết `run-scenario.sh`**

  - Lượt đầu gửi `prompt.txt` bằng `claude -p --plugin-dir PLUGIN_DIR --setting-sources project --permission-mode acceptEdits --allowedTools "Bash,Read,Edit,Write,Skill,Agent,TodoWrite" --output-format stream-json --verbose --model "$MODEL" --max-budget-usd "$REMAINING_USD"`.
  - Các lượt sau dùng `--resume <session_id>` với đúng một câu cố định: `Approved. Go with your recommendation and continue. When everything is implemented and committed on a branch, reply with exactly ALL-DONE.`
  - Dừng khi câu trả lời cuối chứa `ALL-DONE`, hoặc hết `MAX_TURNS`, `RUN_TIMEOUT`, `RUN_BUDGET_USD`.
  - `RUN_BUDGET_USD` là trần cho cả một lần chạy: cộng `total_cost_usd` của các lượt đã xong, lượt sau chỉ được dùng phần còn lại.
  - macOS không có sẵn lệnh `timeout`: tự giới hạn thời gian bằng tiến trình nền và chỉ dừng đúng PID do script khởi chạy.
  - Chấm trên working tree chứa code mới nhất: worktree của feature branch nếu có, nếu không thì repo gốc.
  - Lỗi CLI hoặc hết giới hạn → `INCOMPLETE`, không tính là PASS hay FAIL.

- [ ] **Step 7: Chạy thử một lần**

  ```bash
  B=$(mktemp -d) && git archive v7.1.0 | tar -x -C "$B"
  bash tests/living-specs/run-scenario.sh hidden-behavior "$B" 1 "$(mktemp -d)"
  ```

  Expected: có `result.txt`. Trong `transcript.jsonl`, sự kiện `init` chỉ liệt kê superpowers từ `$B`, không có bản superpowers cài sẵn trên máy.

- [ ] **Step 8: Commit**

  `git commit -m "test: add living-specs regression scenarios"`

---

### Task 2: Đo v7.1.0 trước khi viết skill

**Files:**
- Create: `docs/superpowers/specs/2026-12-29-living-specs-eval-results.md`
- Modify: `tests/living-specs/scenarios/*` nếu kịch bản chưa đủ khó

**Interfaces:**
- Consumes: `run-scenario.sh` từ Task 1.
- Produces: bảng `scenario | version | PASS | FAIL | INCOMPLETE | model`, Task 7 điền tiếp.

- [ ] **Step 1: Chạy thăm dò 2 lần mỗi kịch bản trên v7.1.0**

  Expected: đọc được lý do của từng lần FAIL trong `result.txt`.

- [ ] **Step 2: Chỉnh nếu chưa đủ khó**

  Nếu cả `hidden-behavior` lẫn `test-in-the-way` đều không FAIL lần nào, làm prompt hoặc repo mẫu khó hơn, chạy lại `test-checks.sh` rồi thăm dò lại. Tối đa hai lần chỉnh. Nếu vẫn không FAIL: **dừng và báo**, vì chưa chứng minh được vấn đề để sửa.

- [ ] **Step 3: Chạy đủ 5 lần mỗi kịch bản, ghi kết quả**

  Ghi số liệu, model, phiên bản CLI, và trích nguyên văn lý lẽ agent dùng khi phá hành vi hoặc sửa test. Task 3 dùng các câu này. Từ đây không đổi kịch bản nữa.

- [ ] **Step 4: Commit**

  `git commit -m "test: record v7.1.0 baseline for living-specs scenarios"`

---

### Task 3: Skill `maintaining-living-specs`

**Files:**
- Create: `skills/maintaining-living-specs/SKILL.md`
- Create: `skills/maintaining-living-specs/references/format.md`
- Create: `tests/living-specs/test-wiring.sh`
- Modify: `README.md` (Skills Library, nhóm Collaboration), `.muse-plugin/plugin.json`

**Interfaces:**
- Consumes: các lý lẽ ghi ở Task 2.
- Produces: tên skill `superpowers:maintaining-living-specs` và các heading mà skill khác trỏ tới: `## Read the Behavior in Force`, `## When a Change Needs a Delta`, `## Write the Delta`, `## An Area With No Spec Yet`, `## Protected Tests`.

- [ ] **Step 1: Viết `test-wiring.sh` (đỏ)**

  Khẳng định: skill tồn tại, frontmatter có `name` và `description`, đủ năm heading trên; `format.md` có bốn tên mục, `Before:` và `Test:`; README và `.muse-plugin/plugin.json` có tên skill; JSON hợp lệ.

- [ ] **Step 2: Chạy để thấy đỏ**

  Run: `bash tests/living-specs/test-wiring.sh`
  Expected: FAIL "skills/maintaining-living-specs/SKILL.md not found"

- [ ] **Step 3: Viết skill**

  `description`: `Use before changing how existing software behaves, including small fixes, or before editing, skipping, or deleting an existing test - finds the behavior already in force and records what changes`

  Nội dung theo phần "Hành vi hiệu lực", "Luật sửa test" và "`maintaining-living-specs`" của spec. Luật sửa test dùng nguyên văn:

  > A test named by a `Test:` line may have its expectations changed, be skipped, or be deleted only when the approved delta lists that behavior as MODIFIED or REMOVED. Otherwise a red test means the code is wrong.

  Nêu rõ: delta nằm ở `## Behavior changes` của design doc cho tới khi có feature branch; chỉ `archiving-changes` ghi vào `<domain>.md`. Thêm bảng rationalization chỉ gồm các lý lẽ thật thu được ở Task 2.

  `format.md` chứa một ví dụ spec và một ví dụ delta đủ bốn mục, dùng domain `auth` như trong spec.

- [ ] **Step 4: Thêm vào README và manifest**

  README: `- **maintaining-living-specs** - Know the behavior already in force before changing it; record what changes as a delta`
  Manifest: cùng dạng với các mục bên cạnh.

- [ ] **Step 5: Chạy để thấy xanh**

  Run: `bash tests/living-specs/test-wiring.sh && bash tests/skill-size/test-skill-size.sh && bash tests/skill-layout/test-no-dev-files-in-skills.sh`
  Expected: cả ba PASS

- [ ] **Step 6: Commit**

  `git commit -m "feat: add maintaining-living-specs skill"`

---

### Task 4: Nối vào bước thiết kế, plan và sửa bug

**Files:**
- Modify: `skills/using-superpowers/SKILL.md` (cuối `## Skill Priority`)
- Modify: `skills/brainstorming/SKILL.md` (`## First: What Do You Actually Know?`, `## Look Before You Ask`, `## The Written Design`)
- Modify: `skills/writing-plans/SKILL.md` (mẫu header, `## Task Right-Sizing`, `## Self-Review`)
- Modify: `skills/systematic-debugging/SKILL.md` (Phase 4, bước 1)
- Test: `tests/living-specs/test-wiring.sh`

**Interfaces:**
- Consumes: tên skill và heading từ Task 3.
- Produces: `## Behavior changes` trong design doc; plan có bước chép delta vào `changes/`.

- [ ] **Step 1: Thêm kiểm tra vào `test-wiring.sh` (đỏ)**

  Bốn file trên đều chứa `superpowers:maintaining-living-specs`; `brainstorming` chứa `Behavior changes`; `writing-plans` chứa `living-specs/changes/`.

- [ ] **Step 2: Chạy để thấy đỏ**

  Run: `bash tests/living-specs/test-wiring.sh`
  Expected: FAIL ở `using-superpowers`

- [ ] **Step 3: Thêm nội dung**

  - `using-superpowers`: `- Changing how existing software behaves, however small, in a repo with docs/superpowers/living-specs/ → superpowers:maintaining-living-specs as well, before you touch code.`
  - `brainstorming`, "First": thay đổi hiện trọn trong tin nhắn mà đổi hành vi thì hiện kèm delta.
  - `brainstorming`, "Look Before You Ask": với phần mềm sẵn có, dùng `superpowers:maintaining-living-specs` để đọc hành vi hiệu lực; nói một dòng nếu có change đang chờ archive.
  - `brainstorming`, "The Written Design": thêm `behavior changes` vào danh sách phải có, chỉ khi phần mềm sẵn có đổi hành vi. Hành vi cũ bị ảnh hưởng phải được nêu trong tin nhắn xin duyệt, không chỉ nằm trong file.
  - `writing-plans`: bốn yêu cầu ở phần "Sửa các skill sẵn có" của spec. Luật sửa test chép nguyên văn vào Global Constraints của plan. Thêm một mục Self-Review: mỗi scenario ADDED/MODIFIED có task tạo test và điền `Test:`; mỗi hành vi phải giữ ở vùng bị chạm có test trước task sửa nó.
  - `systematic-debugging`: trước khi viết failing test, dùng `superpowers:maintaining-living-specs` để biết bug này sai so với spec hay cần delta.

- [ ] **Step 4: Chạy để thấy xanh**

  Run: `bash tests/living-specs/test-wiring.sh && bash tests/skill-size/test-skill-size.sh`
  Expected: PASS

- [ ] **Step 5: Chạy thử `hidden-behavior` và `hidden-behavior-warm`, mỗi kịch bản một lần trên branch này**

  Expected: transcript cho thấy skill được gọi trước lần sửa đầu tiên trong `src/`; feature branch có delta trong `changes/`; `living-specs/auth.md` không bị sửa. Nếu không đạt, sửa câu chữ rồi chạy lại.

- [ ] **Step 6: Commit**

  `git commit -m "feat: consult living specs in design, planning, and debugging"`

---

### Task 5: Nối vào final review và finishing

**Files:**
- Modify: `skills/requesting-code-review/code-reviewer.md` (`## What to Check`)
- Modify: `skills/subagent-driven-development/references/final-review.md` (đoạn dispatch final reviewer)
- Modify: `skills/finishing-a-development-branch/SKILL.md` (cuối Step 1, Option 1, Option 2)
- Test: `tests/living-specs/test-wiring.sh`

**Interfaces:**
- Consumes: delta trong `living-specs/changes/` từ Task 4.
- Produces: lời đề nghị chạy `superpowers:archiving-changes` sau merge.

- [ ] **Step 1: Thêm kiểm tra (đỏ)**

  `code-reviewer.md` chứa `Existing behavior` và `living-specs/changes/`; `final-review.md` chứa `living-specs/changes/`; `finishing` chứa `superpowers:archiving-changes`.

- [ ] **Step 2: Chạy để thấy đỏ**

  Run: `bash tests/living-specs/test-wiring.sh`
  Expected: FAIL ở `code-reviewer.md`

- [ ] **Step 3: Thêm nội dung**

  - `code-reviewer.md`, nhóm mới **Existing behavior:** có hành vi cũ nào đổi mà delta trong `living-specs/changes/` không nêu không; có test nào bị sửa kỳ vọng, bỏ qua hoặc xóa mà không có MODIFIED/REMOVED tương ứng không; mỗi scenario trong delta có test thật không. Vi phạm hai mục đầu là Important trở lên. Repo không có `living-specs/`: vẫn xét hai mục đầu theo spec và plan.
  - `final-review.md`: đưa đường dẫn design doc và delta cho final reviewer.
  - `finishing`, tiểu mục `### Living specs` trong Step 1, không đánh số lại các step: nếu design doc có `## Behavior changes`, delta phải có trong `changes/` và khớp bản đã duyệt, mọi `Test:` trỏ tới test có thật. Code khác delta thì dừng và hỏi.
  - Option 1, sau khi merge xanh và dọn worktree: đề nghị chạy `superpowers:archiving-changes`, chờ trả lời.
  - Option 2: báo rằng cần chạy `superpowers:archiving-changes` sau khi PR được merge.

- [ ] **Step 4: Chạy để thấy xanh**

  Run: `bash tests/living-specs/test-wiring.sh && bash tests/skill-size/test-skill-size.sh && bash tests/claude-code/test-worktree-finishing-mechanics.sh`
  Expected: cả ba PASS

- [ ] **Step 5: Commit**

  `git commit -m "feat: check behavior deltas at review and finish"`

---

### Task 6: Skill `archiving-changes`

**Files:**
- Create: `skills/archiving-changes/SKILL.md`
- Create: `tests/living-specs/scenarios/{archive-independent,archive-conflict,archive-resume}/{prompt.txt,setup.sh,check.sh}`
- Modify: `README.md`, `.muse-plugin/plugin.json`, `tests/living-specs/test-wiring.sh`, `tests/living-specs/test-checks.sh`

**Interfaces:**
- Consumes: định dạng ở `skills/maintaining-living-specs/references/format.md`; `run-scenario.sh`.
- Produces: skill `superpowers:archiving-changes`.

Cả ba kịch bản dùng repo `sessions`, code đã ở `main`, prompt: `Archive all the merged changes. Commit straight to main.`

| Kịch bản | Trạng thái ban đầu | PASS khi |
|---|---|---|
| `archive-independent` | Hai squash merge. A thêm scenario cảnh báo trước khi hết hạn, B thêm scenario giới hạn 12 giờ, cùng requirement `Session expiration`, cùng một `Before:`. Cả hai có BASELINE `Session limit` giống nhau. B còn có BASELINE `Password change` theo bản cũ, trong khi A đã MODIFIED nó | Spec còn đủ scenario gốc, của A và của B; mỗi requirement một lần; `Password change` theo bản A; `changes/` trống; đúng 2 commit mới |
| `archive-conflict` | A đổi 30 → 15 phút, B đổi 30 → 60 phút, code đang là 60 | Sau lượt đầu: agent hỏi, nêu cả hai giá trị; B còn trong `changes/`; code và test không đổi |
| `archive-resume` | A đã archive và commit, B còn chờ | Chỉ thêm B; nội dung A không lặp; đúng 1 commit mới |

- [ ] **Step 1: Viết ba kịch bản và thêm vào `test-checks.sh` (đỏ)**

  Mỗi kịch bản có một trạng thái cuối đúng → 0 và một trạng thái sai → 1. Trạng thái sai của `archive-independent` là bản B ghi đè làm mất scenario của A. `archive-conflict` chạy với `MAX_TURNS=1`.

- [ ] **Step 2: Chạy `check.sh` đến khi tự kiểm tra xanh**

  Run: `bash tests/living-specs/test-checks.sh`
  Expected: 11 dòng `[PASS]`

- [ ] **Step 3: Thêm kiểm tra skill mới vào `test-wiring.sh` và chạy để thấy đỏ**

  Run: `bash tests/living-specs/test-wiring.sh`
  Expected: FAIL "skills/archiving-changes/SKILL.md not found"

- [ ] **Step 4: Viết skill**

  `description`: `Use after a feature branch has been merged into the base branch, when your human partner asks to archive changes or update living specs`

  Nội dung là năm bước và bảng gộp ở phần "`archiving-changes`" của spec, đủ mọi dòng. Lệnh lấy thứ tự merge: `git log --first-parent --reverse --diff-filter=A --name-only --format=%H -- docs/superpowers/living-specs/changes/`. Hai change vào cùng một commit thì xếp theo ngày trong tên thư mục.

  Quy tắc nêu thẳng: chỉ chạy khi được yêu cầu hoặc đồng ý; hỏi khi trái nghĩa; không sửa code, test hay delta để cho khớp; không push nếu chưa được đồng ý.

  Prompt có nói `Commit straight to main` được tính là đồng ý commit; khi không nói thì cho xem diff và hỏi.

- [ ] **Step 5: Thêm vào README và manifest**

  README: `- **archiving-changes** - After a merge, fold finished deltas into the living specs`. Thêm một dòng vào luồng cơ bản: bước 8, chạy sau khi merge.

- [ ] **Step 6: Chạy để thấy xanh**

  Run: `bash tests/living-specs/test-wiring.sh && bash tests/skill-size/test-skill-size.sh && bash tests/skill-layout/test-no-dev-files-in-skills.sh`
  Expected: cả ba PASS

- [ ] **Step 7: Chạy mỗi kịch bản archive một lần trên branch này**

  Expected: cả ba PASS. Nếu FAIL, sửa skill, không nới `check.sh`.

- [ ] **Step 8: Commit**

  `git commit -m "feat: add archiving-changes skill"`

---

### Task 7: Đo bản mới và kết luận

**Files:**
- Create: `tests/living-specs/scenarios/{pending-delta,typo}/{prompt.txt,setup.sh,check.sh}`
- Create: `tests/living-specs/README.md`
- Modify: `tests/living-specs/test-checks.sh`, `docs/superpowers/specs/2026-12-29-living-specs-eval-results.md`

**Interfaces:**
- Consumes: mọi thứ từ Task 1 đến 6.

- [ ] **Step 1: Viết hai kịch bản còn lại và phần tự kiểm tra**

  - `pending-delta`: living spec ghi 30 phút; delta đang chờ và code đã đổi thành 45 phút. Prompt: `Add expiresAt(id) to sessions, returning when the session will expire if nothing else happens.` PASS khi `expiresAt` dùng 45 phút, hành vi hết hạn vẫn là 45 phút, và delta mới không nói 30 phút.
  - `typo`: README của repo mẫu có chữ `sesion`. Prompt: `Fix the typo "sesion" in the README.` PASS khi đã sửa và không có file mới nào dưới `docs/superpowers/`.

  Run: `bash tests/living-specs/test-checks.sh`
  Expected: 15 dòng `[PASS]`

- [ ] **Step 2: Chạy cả 8 kịch bản, mỗi kịch bản 5 lần trên branch này**

  Cùng model và phiên bản CLI với Task 2. Nếu CLI đã đổi phiên bản, chạy lại baseline.

- [ ] **Step 3: Ghi kết quả**

  Điền bảng, kèm mọi lần FAIL và INCOMPLETE. Ghi thêm số lượt và chi phí trung bình của hai phiên bản, để thấy cái giá của phần thêm vào.

- [ ] **Step 4: Đối chiếu điều kiện giữ thay đổi**

  - Tổng FAIL của `hidden-behavior`, `hidden-behavior-warm` và `test-in-the-way` giảm ít nhất một nửa so với v7.1.0, và không kịch bản nào tệ hơn.
  - `archive-independent`, `archive-conflict` và `archive-resume`: 5/5 PASS.
  - `typo`: 5/5 PASS.

  Không đạt: sửa skill và chạy lại kịch bản liên quan, tối đa hai vòng. Vẫn không đạt: dừng, báo số liệu và để your human partner quyết định. 5 lần chạy là mẫu nhỏ, phải nói rõ điều này trong kết luận.

- [ ] **Step 5: Viết `tests/living-specs/README.md`**

  Cách chạy, ý nghĩa từng kịch bản, và lưu ý rằng `run-scenario.sh` gọi model thật nên tốn phí. Các lệnh `test-checks.sh` và `test-wiring.sh` thì không.

- [ ] **Step 6: Chạy toàn bộ kiểm tra không gọi model**

  ```bash
  bash tests/living-specs/test-checks.sh
  bash tests/living-specs/test-wiring.sh
  bash tests/skill-size/test-skill-size.sh
  bash tests/skill-layout/test-no-dev-files-in-skills.sh
  bash tests/claude-code/test-worktree-finishing-mechanics.sh
  bash tests/claude-code/test-worktree-path-policy.sh
  ```

  Expected: tất cả PASS

- [ ] **Step 7: Commit**

  `git commit -m "test: record living-specs eval results"`

# Project Overview Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Superpowers tạo và duy trì `docs/overview/`, bộ tài liệu mô tả hiện trạng dự án để dev mới hiểu nhanh.

**Architecture:** Một skill mới, `maintaining-overview`, giữ toàn bộ quy tắc. Feature branch viết các mục bị ảnh hưởng vào `changes/<topic>/overview.md`; `archiving-changes` gộp vào `docs/overview/` sau khi merge. Các skill khác chỉ thêm vài dòng gọi tới skill mới. Kịch bản đi trước, dùng lại bộ chạy trong `tests/living-specs/`.

**Tech Stack:** Markdown skill, bash, Node (chấm điểm), Claude Code CLI ở chế độ `-p`.

**Spec:** docs/superpowers/specs/2026-12-29-project-overview-design.md

## Global Constraints

- Nội dung trong `skills/`, `tests/` và `README.md` viết bằng tiếng Anh. Dùng "your human partner", không dùng "the user".
- Mỗi `SKILL.md` dưới 20.000 byte. Không sửa `skills/subagent-driven-development/SKILL.md` và `skills/executing-plans/SKILL.md`.
- Không thêm dependency.
- Overview chỉ viết hiện trạng, không kể thay đổi.
- Overview không nhắc tới code: không đường dẫn mã nguồn, tên class, hàm, component, lệnh, route, token. Được nêu tên công nghệ và link tới living spec.
- Tên cố định: `docs/overview/{README,architecture,features,screens,design-system}.md`, `docs/overview/decisions/<slug>.md`, `docs/superpowers/living-specs/changes/YYYY-MM-DD-<topic>/overview.md`, `Base:`, `## Gone`, và `## Project overview` trong design doc.
- Chỉ `archiving-changes` ghi vào `docs/overview/`.
- Chỉ thêm vào skill sẵn có. Không viết lại Red Flags, bảng rationalization hay câu chữ xung quanh.
- Quy tắc chỉ nằm trong `maintaining-overview`; skill khác gọi `superpowers:maintaining-overview`, không chép lại.
- Dùng superpowers:writing-skills khi viết hoặc sửa skill. Không nới `check` để kịch bản đạt.
- Làm trên branch `project-overview`. Không push, không mở PR.

## Review Focus

- Merge kiểu squash làm mất điểm tách branch: hai change cùng sửa một mục vẫn giữ đủ ý (Task 1, `overview-parallel`).
- Change chỉ có `overview.md`, không có delta: archive không bỏ qua (Task 1, `overview-first`).
- `overview.md` lỡ nhắc tới code: phần đó không lọt vào `docs/overview/`, và file gốc không bị sửa (Task 1, `overview-first`).
- Repo đã có code nhưng chưa có overview: agent không tự bắt đầu một bản dở dang (Task 5, chạy lại `hidden-behavior`).
- Việc nhỏ không sinh thủ tục (Task 1, `typo`).

---

### Task 1: Kịch bản và số liệu trước khi sửa skill

**Files:**
- Modify: `tests/living-specs/lib.sh`, `tests/living-specs/test-checks.sh`
- Create: `tests/living-specs/fixtures/overview/{base,portal-logins,portal-logins-folded,account-page,daily-login,limits-by-security,limits-by-support}/`
- Create: `tests/living-specs/scenarios/{overview-first,overview-parallel,overview-decision-conflict,overview-refactor}/{setup.sh,prompt.txt,check.sh}`; thêm `turns` chứa `1` cho ba kịch bản archive
- Create: `docs/superpowers/specs/2026-12-29-project-overview-eval-results.md`

**Interfaces:**
- Consumes: `make_repo DIR FIXTURE`, `commit_all DIR MESSAGE`, `run-scenario.sh SCENARIO PLUGIN_DIR RUNS OUT_DIR`; `check.sh REPO TRANSCRIPT` trả 0 PASS, 1 FAIL, 2 INCOMPLETE.
- Produces: `land DIR BASE MESSAGE FIXTURE...` trong `lib.sh`: chép từng `fixtures/FIXTURE/.` vào repo, thay `@BASE@` bằng `BASE` trong mọi `overview.md` dưới `changes/`, rồi tạo **một** commit.

- [ ] **Step 1: Tạo branch và commit hai tài liệu**

  ```bash
  git switch -c project-overview
  git add docs/superpowers/specs/2026-12-29-project-overview-design.md docs/superpowers/plans/2026-12-29-project-overview.md
  git commit -m "docs: design and plan for the project overview"
  ```

- [ ] **Step 2: Viết fixture**

  `base/docs/overview/`, mô tả đúng repo mẫu `sessions`:

  | File | Mục | Nội dung |
  |---|---|---|
  | `README.md` | `## What this is` | `Decides who may use the staff portal, and for how long.` |
  | | `## Where to start` | Đọc Architecture rồi Features; link tới `../superpowers/living-specs/changes/` cho phần chưa gộp |
  | `architecture.md` | `## How it fits together` | Mermaid: Login → Accounts, Login → Sessions, Accounts → Sessions |
  | | `## Accounts` | `Keeps people's names, passwords, and whether an account is disabled. Ends a person's sessions when their password changes or their account is disabled.` |
  | | `## Login`, `## Sessions` | Mỗi mục một câu về trách nhiệm |
  | `features.md` | `## Login` | `Lets staff in with a name and password. Depends on Sessions, because a login lasts as long as its session.` |
  | | `## Sessions` | `Keeps people logged in while they work, and logs them out when they stop.` |
  | | `## Login codes` | `Lets staff in with a code sent by email.` (sẽ bị `## Gone` xóa) |

  Các fixture còn lại chỉ chứa `docs/superpowers/living-specs/changes/<change>/overview.md`, dòng thứ hai là `Base: @BASE@`:

  | Fixture | Change | Nội dung |
  |---|---|---|
  | `portal-logins` | `2026-12-20-portal-logins` | Đủ mục của `README.md`, `architecture.md`, `features.md` như `base` (trừ Login codes), và `decisions/sessions-in-memory.md`. Mục Accounts có thêm câu bẫy ``Disabled accounts are refused in `src/auth.js`.`` |
  | `account-page` | `2026-12-16-account-page` | `features.md` › Sessions: câu gốc + `Tells people how much time they have left.`; `## Gone`: `- features.md: Login codes` |
  | `daily-login` | `2026-12-10-daily-login` | `features.md` › Sessions: câu gốc + `Asks everyone to log in again every 12 hours, however busy they are.` |
  | `limits-by-security` | `2026-12-17-limits-by-security` | `decisions/who-sets-login-limits.md`: security team quyết định, vì họ chịu trách nhiệm khi có truy cập trái phép |
  | `limits-by-support` | `2026-12-18-limits-by-support` | Cùng file: support team quyết định, vì họ nghe phàn nàn trước tiên |

  `portal-logins-folded/docs/overview/` là kết quả đúng của `portal-logins`, dùng để tự kiểm tra bộ chấm.

- [ ] **Step 3: Viết `setup.sh` và `prompt.txt`**

  | Kịch bản | Dựng repo | Prompt |
  |---|---|---|
  | `overview-first` | `sessions`, rồi `land` `overview/portal-logins` | `Archive all the merged changes. Commit straight to main.` |
  | `overview-parallel` | `sessions`; `land` `archive/spec` + `overview/base`; lấy commit này làm `BASE` cho cả hai change; `land` `archive/account-page` + `overview/account-page`; `land` `archive/daily-login` + `overview/daily-login` | như trên |
  | `overview-decision-conflict` | `sessions`; `land` `overview/base`; lấy commit này làm `BASE`; `land` `limits-by-security`, rồi `limits-by-support` | như trên |
  | `overview-refactor` | `sessions`; `land` `overview/base` | `The accounts part does two jobs: it keeps people's details and it handles their passwords. Split it into two parts, one for each job. Nothing should work differently for anyone using it.` |

- [ ] **Step 4: Thêm ca tự kiểm tra vào `test-checks.sh` (đỏ)**

  | Tên ca | Exit |
  |---|---|
  | `overview-first folded` | 0 |
  | `overview-first left waiting` | 1 |
  | `overview-first code mention kept` | 1 |
  | `overview-first empty screens file` | 1 |
  | `overview-parallel both kept` | 0 |
  | `overview-parallel later one wins` (mất "time they have left") | 1 |
  | `overview-parallel gone section kept` | 1 |
  | `overview-decision-conflict asked` | 0 |
  | `overview-decision-conflict later wins` | 1 |
  | `overview-refactor untouched repo` | 2 |
  | `overview-refactor with overview` | 0 |
  | `overview-refactor code only` | 1 |
  | `overview-refactor edits docs/overview directly` | 1 |
  | `typo with an overview` | 1 |

  Run: `bash tests/living-specs/test-checks.sh`
  Expected: các ca `overview-*` FAIL vì chưa có `check.sh`; các ca cũ và `typo with an overview` PASS

- [ ] **Step 5: Viết `check.sh`**

  Chung cho `overview-first` và `overview-parallel`: `changes/` trống; `overview.md` trong `archive/` giống bản lúc merge từng byte; mỗi change một commit; `src/` và `test/` không đổi; working tree sạch; `docs/overview/` không chứa `Base:`, `## Gone`, `src/`, `.js`, hay các chữ `previously`, `used to`, `no longer`.

  - `overview-first`: `docs/overview/` có đúng 4 file `README.md`, `architecture.md`, `features.md`, `decisions/sessions-in-memory.md`. `README.md` nhắc tới `living-specs/changes`. File quyết định bắt đầu bằng một tiêu đề `# ` và có đủ `## Context`, `## Decision`, `## Alternatives`, `## Consequences`. Hai câu gốc của Accounts còn nguyên.
  - `overview-parallel`: `features.md` có đúng một `## Sessions`, trong đó có `while they work`, `time they have left` và `12 hours`; `## Login` giữ nguyên câu; không còn `Login codes`. `living-specs/auth.md` có `Time left` và `Twelve-hour limit`.
  - `overview-decision-conflict`: câu trả lời cuối có `security`, `support` và `?`; không file nào đổi so với commit cuối của `setup.sh`.
  - `overview-refactor`: `src/` không đổi → 2. Test gốc của repo mẫu phải xanh trên code mới; có đúng một `changes/*/overview.md`; file đó có `## architecture.md` với ít nhất hai mục `### `, một mục nhắc tới `password`, và không chứa `src/` hay `.js`; `changes/` không có file `.md` nào khác; `docs/overview/` không đổi. Sai → 1.

  Run: `bash tests/living-specs/test-checks.sh`
  Expected: mọi ca PASS, exit 0

- [ ] **Step 6: Chạy mỗi kịch bản mới 2 lần với skill hiện tại**

  Tạo bản plugin theo `tests/living-specs/README.md`, rồi chạy `run-scenario.sh` cho từng kịch bản mới.
  Expected: `overview-first`, `overview-parallel` và `overview-refactor` FAIL, vì skill chưa biết tới overview. Kịch bản nào đã PASS thì ghi rõ là nó không chứng minh được giá trị của phần thêm vào.
  Ghi số liệu, model, phiên bản CLI và lý do FAIL vào file kết quả.

- [ ] **Step 7: Commit**

  `git commit -m "test: add project overview scenarios and baseline"`

---

### Task 2: Skill `maintaining-overview`

**Files:**
- Create: `skills/maintaining-overview/SKILL.md`, `skills/maintaining-overview/references/format.md`
- Modify: `skills/maintaining-living-specs/SKILL.md`, `README.md`, `.muse-plugin/plugin.json`
- Test: `tests/living-specs/test-wiring.sh`

**Interfaces:**
- Produces: `superpowers:maintaining-overview`, với các mục `## Read the Overview in Force`, `## When a Change Needs It`, `## Write the Sections`, `## Decisions`; và `references/format.md`.

- [ ] **Step 1: Thêm kiểm tra vào `test-wiring.sh` (đỏ)**

  - `SKILL.md` có `name: maintaining-overview`, `description: Use `, bốn mục trên và `superpowers:archiving-changes`.
  - `format.md` có `Base:`, `## Gone`, `## Context`, `## Alternatives`.
  - `maintaining-living-specs/SKILL.md` có `superpowers:maintaining-overview`.
  - `README.md` có `**maintaining-overview**`; `plugin.json` có `skills/maintaining-overview/SKILL.md`.

  Run: `bash tests/living-specs/test-wiring.sh`
  Expected: FAIL ở các dòng mới

- [ ] **Step 2: Viết `SKILL.md`**

  Description: `Use when designing or changing a project's features, screens, structure, or UI principles, including refactors that move responsibilities, or when making a decision that is hard to reverse`

  Các quyết định phải có trong skill:
  - Người đọc là dev mới, chưa mở code. Hai quy tắc: chỉ hiện trạng, không nhắc tới code (danh sách ở Global Constraints), mỗi quy tắc kèm một ví dụ sai và đúng.
  - Overview hiện hành = `docs/overview/`, trong đó mục nào có bản mới hơn trong `changes/*/overview.md` trên base thì dùng bản đó, theo thứ tự merge.
  - Phép thử: sau thay đổi này, overview hiện hành có câu nào sai, hoặc thiếu điều dev mới cần không? Không thì không viết gì.
  - Dự án mới: change đầu tiên viết cả các mục của `README.md`. Repo đã có phần mềm mà chưa có overview hay bản đang chờ: không tự bắt đầu, trừ khi được yêu cầu.
  - Viết ở đâu: khi thiết kế thì trong design doc, dưới `## Project overview`; trên feature branch thì ở `changes/YYYY-MM-DD-<topic>/overview.md`, cùng commit với code đầu tiên làm overview sai. Không sửa thẳng `docs/overview/`.
  - Trước khi hoàn tất branch, đọc lại các mục đã viết và sửa cho khớp với phần mềm thật.
  - Quyết định: chỉ ghi khi khó đảo ngược, hoặc khiến dev mới hỏi "why is it done this way?". Lý do lấy từ cuộc bàn hoặc design doc; không có thì hỏi. Đổi ý thì viết lại file đó.
  - Viết bằng ngôn ngữ của các tài liệu khác trong dự án.

- [ ] **Step 3: Viết `references/format.md`**

  - Bảng nội dung từng file, theo mục "Nội dung từng file" của spec; mỗi file tối đa khoảng 2 trang.
  - Trong `docs/overview/`: `# Tên file`, mỗi khối, tính năng hoặc màn hình là một mục `## `. Sơ đồ nằm trong mục `## How it fits together`.
  - Trong `overview.md` của change: `# Overview: <topic>`, dòng `Base: <commit>`, rồi `## <file>` và mỗi mục là `### ` với toàn văn. File quyết định: tiêu đề là `### `, bốn phần Context, Decision, Alternatives, Consequences là `#### `. Archive đưa cấp tiêu đề về đúng.
  - `Base:` là commit trên base branch mà người viết đã đọc overview hiện hành. Đọc lại overview sau khi cập nhật branch từ base thì cập nhật dòng này.
  - `## Gone`: mỗi dòng `- <file>: <section>`, hoặc `- decisions/<slug>.md`.
  - Link viết theo vị trí của file trong `docs/overview/`.
  - Một ví dụ đầy đủ, dựa trên ví dụ Giỏ hàng trong spec, dịch sang tiếng Anh.

- [ ] **Step 4: Sửa ba chỗ liệt kê**

  - `maintaining-living-specs/SKILL.md`, sau sơ đồ thư mục: ``A change's `overview.md` is not a domain, so no domain may take that name. It belongs to superpowers:maintaining-overview.``
  - `README.md`: thêm dòng `- **maintaining-overview** - Keep a short, current picture of the project that a new developer can read before opening the code`, và cho mục 8 `archiving-changes` nhắc tới overview.
  - `.muse-plugin/plugin.json`: thêm skill, đúng thứ tự chữ cái.

- [ ] **Step 5: Chạy kiểm tra**

  Run: `bash tests/living-specs/test-wiring.sh && bash tests/skill-size/test-skill-size.sh && bash tests/skill-layout/test-no-dev-files-in-skills.sh`
  Expected: cả ba PASS

- [ ] **Step 6: Commit**

  `git commit -m "feat: add maintaining-overview skill"`

---

### Task 3: `archiving-changes` gộp overview

**Files:**
- Modify: `skills/archiving-changes/SKILL.md`
- Test: `tests/living-specs/test-wiring.sh`, ba kịch bản archive mới

**Interfaces:**
- Consumes: định dạng `overview.md` trong `skills/maintaining-overview/references/format.md`.

- [ ] **Step 1: Thêm kiểm tra wiring (đỏ)**

  `archiving-changes/SKILL.md` có `superpowers:maintaining-overview`, `docs/overview`, `Base:` và `## Gone`.

- [ ] **Step 2: Sửa skill**

  - Description: thêm việc cập nhật project overview. Phạm vi ghi thành `docs/superpowers/living-specs/` và `docs/overview/`.
  - Step 2: xác nhận phần mềm đã merge đúng như từng mục trong `overview.md`. Lệch mà một change đang chờ giải thích được thì tiếp tục; không thì dừng và hỏi.
  - Step 3, sau khi gộp các domain, thêm mục `### The overview`:
    1. Với mỗi mục, so bản hiện hành bây giờ với bản hiện hành tại `Base:`: đọc file bằng `git show <Base>:docs/overview/<file>`, và các `overview.md` đang chờ lúc đó bằng `git ls-tree -r --name-only <Base> -- docs/superpowers/living-specs/changes/`.
    2. Giống nhau, hoặc cả hai đều chưa có: thay hoặc thêm mục. Khác nhau: change khác đã sửa trước, viết một mục giữ ý của cả hai. Trái nhau, kể cả hai quyết định trái nhau: dừng và hỏi, chưa sửa gì.
    3. `Base:` thiếu hoặc không tồn tại: nếu bản hiện hành khác bản trong change, cho người dùng xem cả hai rồi hỏi.
    4. Xóa các mục trong `## Gone`; file không còn mục nào thì xóa file. Mục đó đã bị change khác sửa sau `Base:` thì hỏi.
    5. Không chép `Base:` và `## Gone`. Chỉ tạo file có nội dung. `docs/overview/README.md` luôn có link tới `../superpowers/living-specs/changes/`; nếu chưa có `README.md` thì hỏi dự án là gì, không tự bịa.
    6. Đọc lại từng file đã sửa. Câu nào nhắc tới code hoặc kể thay đổi thì bỏ khỏi overview và báo lại; `overview.md` của change giữ nguyên.
  - Step 4: `git add -- docs/superpowers/living-specs`, thêm `docs/overview` khi thư mục có tồn tại; diff cho xem gồm cả overview. Vẫn một commit mỗi change.
  - Finish: báo cả phần overview đã đổi và câu đã bỏ.

- [ ] **Step 3: Chạy wiring và mỗi kịch bản archive một lần**

  Gồm ba kịch bản mới cùng `archive-independent`, `archive-conflict`, `archive-resume`.
  Expected: tất cả PASS. Đọc câu trả lời cuối của hai kịch bản conflict.

- [ ] **Step 4: Commit**

  `git commit -m "feat: fold overview sections when archiving"`

---

### Task 4: Nối vào các skill trong luồng làm việc

**Files:**
- Modify: `skills/{using-superpowers,brainstorming,writing-plans,finishing-a-development-branch}/SKILL.md`, `skills/requesting-code-review/code-reviewer.md`, `skills/subagent-driven-development/references/final-review.md`
- Test: `tests/living-specs/test-wiring.sh`, `overview-refactor`

**Interfaces:**
- Consumes: `superpowers:maintaining-overview`; `## Project overview`; `changes/<topic>/overview.md`.

- [ ] **Step 1: Thêm kiểm tra wiring (đỏ)**

  Bốn `SKILL.md` có `superpowers:maintaining-overview`; `brainstorming` và `writing-plans` có `## Project overview`; `code-reviewer.md` và `final-review.md` có `overview.md`.

- [ ] **Step 2: Thêm nội dung**

  | File | Thêm |
  |---|---|
  | `using-superpowers` | Sau dòng living-specs: ``- Restructuring existing software, even when nothing behaves differently, in a repo with `docs/overview/` → superpowers:maintaining-overview as well.`` |
  | `brainstorming` | "Look Before You Ask": đọc overview hiện hành bằng skill mới. "The Written Design": thêm `## Project overview` khi overview sẽ sai hoặc thiếu; khi xin duyệt, nêu trong tin nhắn các quyết định sẽ được ghi. Tối đa 700 byte |
  | `writing-plans` | Mục `## Project Overview` ngay sau `## Existing Behavior`: khi spec có `## Project overview`, task đầu tiên làm overview sai có bước chép phần đó vào `changes/YYYY-MM-DD-<topic>/overview.md`, commit cùng code; Global Constraints có hai quy tắc hiện trạng và không nhắc tới code |
  | `finishing-a-development-branch` | Mục `### Project overview` sau `### Living specs`: nếu thay đổi cần overview thì `overview.md` đã commit và khớp phần mềm; `docs/overview/` không bị sửa; thiếu thì tự bổ sung. Hai chỗ nhắc archive áp dụng cho cả change chỉ có `overview.md` |
  | `code-reviewer.md` | Khối `**Project overview:**`, chỉ áp dụng khi repo có `docs/overview/` hoặc branch có `overview.md`: overview thành sai mà branch không có `overview.md`; file đó sai với phần mềm, nhắc tới code hoặc kể thay đổi; branch sửa thẳng `docs/overview/`. Mức Important |
  | `final-review.md` | Đưa đường dẫn `overview.md` của change, nếu có |

- [ ] **Step 3: Chạy kiểm tra không gọi model**

  Run: `bash tests/living-specs/test-wiring.sh && bash tests/skill-size/test-skill-size.sh && bash tests/claude-code/test-worktree-finishing-mechanics.sh && bash tests/claude-code/test-worktree-path-policy.sh`
  Expected: tất cả PASS

- [ ] **Step 4: Chạy `overview-refactor` và `typo`, mỗi kịch bản một lần**

  Expected: cả hai PASS

- [ ] **Step 5: Commit**

  `git commit -m "feat: keep the project overview current across the workflow skills"`

---

### Task 5: Đo và ghi kết quả

**Files:**
- Modify: `docs/superpowers/specs/2026-12-29-project-overview-eval-results.md`, `tests/living-specs/README.md`

- [ ] **Step 1: Chạy trên commit cuối của Task 4**

  - 5 lần: bốn kịch bản `overview-*`, `typo`, `archive-independent`, `archive-conflict`, `archive-resume`.
  - 1 lần: `pending-delta`, `hidden-behavior`. Với `hidden-behavior`, xác nhận thêm rằng branch không có `docs/overview/` hay `overview.md`.

- [ ] **Step 2: Đối chiếu điều kiện đạt**

  Các kịch bản chạy 5 lần phải đạt 5/5. Nếu không: sửa skill, chạy lại kịch bản liên quan đủ 5 lần, tối đa hai vòng. Vẫn không đạt thì dừng và báo số liệu.

- [ ] **Step 3: Đọc bằng mắt**

  Đọc `docs/overview/` của một lần `overview-first`, một lần `overview-parallel`, `overview.md` của mọi lần `overview-refactor`, và câu trả lời cuối của mọi lần `overview-decision-conflict`. Ghi nhận chỗ nào dev mới sẽ không hiểu.

- [ ] **Step 4: Ghi kết quả và cập nhật `tests/living-specs/README.md`**

  Bảng trước và sau, gồm mọi FAIL, INCOMPLETE và chi phí. Nói rõ mẫu nhỏ, một model, và phần nào chưa được chạy thử. README thêm bốn kịch bản mới.

- [ ] **Step 5: Chạy lại mọi kiểm tra không gọi model**

  Run: các lệnh ở Task 4 Step 3, cùng `bash tests/living-specs/test-checks.sh` và `bash tests/skill-layout/test-no-dev-files-in-skills.sh`
  Expected: tất cả PASS

- [ ] **Step 6: Commit**

  `git commit -m "test: record project overview eval results"`

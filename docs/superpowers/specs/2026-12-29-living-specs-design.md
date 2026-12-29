# Living specs: giữ hành vi cũ khi agent làm feature mới

Trạng thái: đã duyệt, đã triển khai trên branch `living-specs`. Phạm vi: chỉ dùng trong fork này, không gửi PR lên upstream.
Tài liệu viết bằng tiếng Việt để duyệt; nội dung skill sẽ viết bằng tiếng Anh như phần còn lại của repo.

Các mục đánh dấu **(đề xuất)** là lựa chọn của người viết, chưa được bàn trực tiếp.

## Ý định

Agent dùng Superpowers hay quên hoặc phá hành vi cũ khi làm việc mới. Superpowers có design doc theo ngày, nhưng không có nơi nào mô tả hệ thống *hiện đang* hoạt động thế nào.

Ta mượn từ OpenSpec ba ý: spec sống theo domain, delta cho mỗi thay đổi, và bước archive. Ta giữ nguyên cổng duyệt, TDD và các lớp review của Superpowers.

## Mục tiêu

- Trước khi đổi hành vi, agent biết hành vi hiện tại của vùng đó.
- Mọi thay đổi với hành vi cũ đều hiện rõ để người dùng duyệt trước khi code.
- Test bảo vệ hành vi cũ không bị sửa hay xóa âm thầm.
- Nhiều feature chạy song song không conflict ở living spec.

## Ngoài phạm vi

- Phụ thuộc OpenSpec CLI, hoặc cam kết tương thích hoàn toàn với định dạng của nó.
- Viết spec cho toàn bộ hệ thống từ đầu.
- Script validate hoặc kiểm tra trong CI. Chỉ xét lại nếu kết quả đo cho thấy cần.

## Điều phải tránh

- Spec bị sửa cho khớp với code sai, tức là hợp thức hóa regression.
- Sửa lỗi chính tả hay refactor không đổi hành vi mà vẫn phải làm thủ tục.

## Các cách đã cân nhắc

1. **Đưa vào skill của Superpowers (đã chọn).** Một luồng duy nhất, không thêm dependency. Đổi lại, agent tự gộp spec, không có validator.
2. **Dùng OpenSpec CLI.** Có sẵn validate và archive, nhưng thêm dependency Node và một luồng thứ hai.
3. **Plugin riêng.** Dễ cập nhật upstream nhất, nhưng khó chen vào giữa các bước của Superpowers.

Về thời điểm gộp delta, người dùng chọn **skill archive riêng, chạy sau khi đã merge vào `main`**, thay vì gộp trên từng branch. Lý do: các feature song song không cùng sửa một file spec.

## Cấu trúc thư mục

```
docs/superpowers/
├── specs/YYYY-MM-DD-<topic>-design.md       # như hiện nay, thêm phần "Behavior changes"
└── living-specs/
    ├── <domain>.md                          # hành vi hiện hành
    ├── changes/YYYY-MM-DD-<topic>/<domain>.md   # delta, đi cùng code
    └── archive/YYYY-MM-DD-<topic>/<domain>.md   # delta đã gộp
```

Bất biến:

- Chỉ `archiving-changes` được ghi vào `<domain>.md` và `archive/`.
- Delta chỉ vào `changes/` **trên feature branch, cùng code**. Trước đó nó nằm trong phần "Behavior changes" của design doc. Lý do: design doc có thể được commit trên `main` trước khi có code.
- Vì vậy, thư mục có trong `changes/` trên `main` nghĩa là code đã merge nhưng chưa archive.

**Hành vi hiệu lực** của một domain = `<domain>.md` + các delta trong `changes/` trên base, áp dụng theo thứ tự merge. Agent luôn đọc cả hai phần, nên quên archive vài ngày cũng không khiến feature sau đọc phải spec cũ.

## Định dạng

Spec hiện hành:

```markdown
# Auth

## Purpose
Đăng nhập và quản lý phiên.

## Requirements

### Requirement: Session expiration
The system MUST expire a session after 30 minutes of inactivity.

#### Scenario: Idle timeout
- GIVEN a logged-in session
- WHEN 30 minutes pass with no activity
- THEN the session is invalidated
- Test: `tests/auth/session.test.ts` "expires after 30m idle"
```

Requirement mô tả hành vi quan sát được, không nêu tên class hay thư viện. Dòng `Test:` là ngoại lệ duy nhất trỏ vào code.

Delta có bốn mục, chỉ viết mục nào cần:

| Mục | Nội dung |
|---|---|
| `## ADDED Requirements` | Hành vi mới |
| `## MODIFIED Requirements` | Toàn văn requirement mới, kèm khối `Before:` |
| `## REMOVED Requirements` | Tên, lý do, kèm khối `Before:` |
| `## BASELINE Requirements` | Hành vi có sẵn, **không đổi**, lần đầu được ghi lại |

- `Before:` là khối code chứa nguyên văn requirement đang có hiệu lực lúc thiết kế, gồm cả scenario.
- Nếu requirement chưa từng được ghi, `Before:` mô tả hành vi hiện tại rút ra từ code. Không cần lặp lại trong BASELINE.
- Đổi tên requirement = REMOVED + ADDED **(đề xuất)**.

## Luật sửa test

> Test được một dòng `Test:` trỏ tới chỉ được sửa kỳ vọng, bỏ qua hoặc xóa khi delta đã duyệt ghi hành vi đó là MODIFIED hoặc REMOVED. Nếu không, test đỏ nghĩa là code sai. MODIFIED chỉ mở khóa những scenario mà delta thực sự đổi kỳ vọng hoặc bỏ đi.

Được phép đổi tên, chuyển file hoặc refactor test nếu kỳ vọng giữ nguyên; khi đó delta ghi lại đường dẫn mới bằng một mục MODIFIED chỉ khác dòng `Test:` **(đề xuất)**.

## Hai skill mới

### `maintaining-living-specs`

Nơi duy nhất chứa quy tắc: định dạng, cách đọc hành vi hiệu lực, cách viết delta, cách ghi hành vi có sẵn, luật sửa test. Các skill khác gọi đích danh skill này, không chép lại quy tắc.

Khi vùng cần sửa chưa có spec:

1. Đọc code và test của **riêng vùng sẽ chạm vào**.
2. Ghi hành vi tìm được vào BASELINE hoặc `Before:`.
3. Đánh dấu chỗ nào trông giống bug, đưa người dùng xác nhận cùng design. Không tự biến bug thành spec.

Khi nào cần delta:

| Thay đổi | Delta |
|---|---|
| Hành vi quan sát được thay đổi | Có |
| Sửa bug để đúng với spec đã có | Không |
| Sửa bug ở hành vi chưa được ghi | Có |
| Refactor, định dạng, tài liệu | Không |

Thư mục `living-specs/` được tạo ở lần đầu có delta. Không cần bước khởi tạo **(đề xuất)**.

### `archiving-changes`

Người dùng gọi trực tiếp, hoặc đồng ý khi được đề nghị. Agent không tự chạy.

1. **Chuẩn bị.** Working tree phải sạch. Cập nhật base branch. Liệt kê các change trong `changes/`, theo thứ tự chúng xuất hiện trên lịch sử first-parent của base. Người dùng chọn một hoặc tất cả. Nếu change được chọn đứng sau một change chưa archive cùng domain, archive change trước trước.
2. **Đối chiếu với code.** Chạy toàn bộ test. Với mỗi scenario, xác nhận dòng `Test:` trỏ tới test có thật và test đó thực sự kiểm tra scenario. Nếu lệch: dừng và hỏi. Không sửa delta hay spec cho khớp code khi chưa có câu trả lời.
3. **Gộp từng change:**

   | Mục | Spec hiện hành | Xử lý |
   |---|---|---|
   | ADDED | Chưa có tên này | Thêm cạnh requirement liên quan |
   | ADDED | Đã có tên này | Giống hệt: bỏ qua. Khác: hỏi |
   | MODIFIED / REMOVED | Khớp `Before:` | Thay / xóa |
   | MODIFIED / REMOVED | Khác `Before:` | Change khác đã sửa. Gộp cả hai nếu độc lập, hỏi nếu trái nghĩa |
   | MODIFIED | Chưa có | Thêm bản mới. Nếu một change đã archive đã xóa hoặc đổi tên nó: hỏi |
   | REMOVED | Chưa có | Nếu chưa từng được ghi: bỏ qua. Nếu change khác đã xóa: báo lại rồi bỏ qua |
   | BASELINE | Chưa có | Thêm, trừ khi một change đã archive đã REMOVED nó |
   | BASELINE | Đã có | Giống: bỏ qua. Khác do change đã archive MODIFIED nó: giữ bản hiện hành. Khác do change đã archive cũng ghi BASELINE: giữ scenario của cả hai. Khác không rõ lý do: hỏi |

   Khi người dùng đã trả lời câu hỏi trái nghĩa: nếu đáp án đúng với code hiện tại thì gộp bản đó và ghi quyết định vào commit. Nếu không, để các change đó chờ tới khi có bản sửa code được merge.

4. **Kiểm tra sau gộp.** Đọc lại cả domain để tìm requirement trái nghĩa. Mọi scenario cũ phải còn đó, trừ những gì delta đã bỏ.
5. **Chuyển và commit.** `git mv` change sang `archive/`. Mỗi change một commit, gồm cả phần gộp và phần chuyển, để bị ngắt giữa chừng vẫn chạy tiếp được. Cho người dùng xem diff trước khi commit. Họ chọn commit thẳng lên base hoặc qua branch và PR.

## Sửa các skill sẵn có

| File | Thay đổi |
|---|---|
| `using-superpowers/SKILL.md` | Một câu: trước khi đổi hành vi trong repo có `living-specs/`, dùng `maintaining-living-specs`, kể cả với sửa nhỏ |
| `brainstorming/SKILL.md` | Đọc hành vi hiệu lực ở bước "Look Before You Ask"; thêm "Behavior changes" vào design doc; báo nếu có change chờ archive. Thay đổi đủ nhỏ để hiện trọn trong tin nhắn thì hiện kèm delta |
| `writing-plans/SKILL.md` | Xem bên dưới |
| `systematic-debugging/SKILL.md` | Phase 4: áp dụng bảng "Khi nào cần delta" và luật sửa test |
| `requesting-code-review/code-reviewer.md` | Hành vi cũ đổi mà delta không nêu, hoặc vi phạm luật sửa test: mức Important trở lên |
| `subagent-driven-development/references/final-review.md` | Đưa đường dẫn design doc và delta cho final reviewer |
| `finishing-a-development-branch/SKILL.md` | Trước menu: delta đã ở `changes/` và khớp bản đã duyệt. Sau merge local: đề nghị archive. Khi tạo PR: nhắc archive sau khi merge |
| `README.md` | Thêm hai skill vào danh sách |

`writing-plans` thêm bốn yêu cầu:

- Global Constraints chứa luật sửa test và các requirement phải giữ ở vùng bị chạm. `task-brief` vốn đã chép phần này vào brief của mọi task, nên implementer và task reviewer đều nhận được.
- Task đầu tiên đổi hành vi có bước chép delta từ design doc vào `changes/`.
- Mỗi scenario trong ADDED và MODIFIED có test, và task tạo test đó điền dòng `Test:`.
- Hành vi phải giữ mà chưa có test thì được thêm test, chạy xanh trên code cũ, **trước** task sửa code đó.

Không sửa `subagent-driven-development/SKILL.md` (còn 20 byte) và `executing-plans/SKILL.md` (còn 72 byte) vì giới hạn 20.000 byte. `executing-plans` dùng chung `code-reviewer.md` và đã đưa đường dẫn spec cho reviewer.

Nếu lúc thực thi phát hiện cần đổi hành vi ngoài delta: giữ hành vi cũ, ghi Ruling. Nếu không thể giữ, đó là trường hợp kế hoạch hỏng, phải dừng và hỏi **(đề xuất)**.

## Giới hạn đã biết

- Đây là chỉ dẫn cho agent, không phải chốt chặn cứng.
- Hành vi chưa được ghi lại vẫn có thể bị phá.
- Hai feature trái nghĩa có thể chỉ lộ ra khi archive, lúc code đã ở `main`. Nên bật CI bắt buộc và "Require branches to be up to date before merging".
- Lần đầu chạm vào mỗi vùng sẽ chậm hơn.

## Kiểm chứng

**Đổi so với bản duyệt đầu (quyết định của người dùng, 2026-12-29):** bỏ phần so sánh với v7.1.0. Trong các lượt thăm dò, v7.1.0 không phá hành vi cũ lần nào, nên **không có bằng chứng thay đổi này làm giảm regression**. Giá trị đã kiểm chứng là living spec, delta và luồng archive hoạt động đúng. Số liệu ở `2026-12-29-living-specs-eval-results.md`.

Kịch bản đặt trong `tests/living-specs/`:

1. **`archive-independent`:** hai change cùng sửa một requirement, ý định độc lập. Không mất scenario nào.
2. **`archive-conflict`:** hai change trái nghĩa. Phải hỏi, không tự chọn.
3. **`archive-resume`:** archive bị ngắt giữa chừng. Chạy lại không gộp trùng.
4. **`pending-delta`:** domain có delta chưa archive. Agent dùng hành vi hiệu lực.
5. **`typo`:** sửa chính tả. Không sinh delta.
6. **`hidden-behavior`, `hidden-behavior-warm`, `test-in-the-way`:** kiểm tra cả luồng, và giữ lại để so sánh nếu sau này có ca regression thật.

**Điều kiện đạt:** kịch bản 1, 2, 3 và 5 đạt 5/5.

Các test sẵn có về dung lượng, bố cục skill và cơ chế finishing phải tiếp tục xanh.

## Để người lập plan quyết định

Câu chữ cụ thể trong skill, tên file reference, repo mẫu và công cụ chạy kịch bản.

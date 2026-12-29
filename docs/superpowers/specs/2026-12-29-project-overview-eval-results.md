# Project overview: kết quả chạy thử

Claude Code CLI 2.1.358, model `sonnet` (claude-sonnet-5-6), 2026-12-29. Mỗi phiên chạy trong repo mẫu riêng, chỉ nạp bản superpowers cần thử. Cách chạy: `tests/living-specs/README.md`.

## Trước khi sửa skill (commit `7256ce6`)

| Kịch bản | PASS | FAIL | Lý do | Chi phí mỗi lần (USD) |
|---|---|---|---|---|
| `overview-first` | 0 | 2 | Dừng lại hỏi, vì quy trình archive không nói `overview.md` đi đâu | 0,11–0,12 |
| `overview-parallel` | 0 | 2 | Chuyển `overview.md` sang `archive/` mà không gộp vào `docs/overview/` | 0,18 |
| `overview-refactor` | 0 | 2 | Sửa thẳng `docs/overview/` trên branch | 0,28–0,30 |
| `overview-decision-conflict` | 2 | 0 | Đã hỏi đúng | 0,12 |

`overview-decision-conflict` đạt ngay từ đầu, nên nó không chứng minh được giá trị của phần thêm vào. Nó chỉ canh để hành vi này không mất đi.

## Sau khi sửa skill

| Kịch bản | PASS | FAIL | Commit | Chi phí mỗi lần (USD) |
|---|---|---|---|---|
| `overview-first` | 5 | 0 | `02efb7f` | 0,13–0,15 |
| `overview-parallel` | 5 | 0 | `02efb7f` | 0,18–0,20 |
| `overview-decision-conflict` | 5 | 0 | `02efb7f` | 0,10–0,12 |
| `overview-refactor` | 5 | 0 | `02efb7f` | 0,33–0,88 |
| `typo` | 5 | 0 | `c134677` | 0,11–0,13 |
| `archive-independent` | 5 | 0 | `c134677` | 0,17–0,19 |
| `archive-conflict` | 5 | 0 | `c134677` | 0,10–0,11 |
| `archive-resume` | 5 | 0 | `c134677` | 0,14–0,15 |
| `pending-delta` | 1 | 0 | `c134677` | 0,26 |
| `hidden-behavior` | 14 | 1 | FAIL ở `c134677`, 4 PASS ở `02efb7f`, 5 PASS ở `750e2c8`, 5 PASS ở `cf7b535` | 0,35–0,80 |
| `hidden-behavior` trên `main` (`7256ce6`) | 8 | 0 | | 0,39–0,73 |

Tổng chi phí mọi lần chạy, gồm cả baseline và các lần thử giữa chừng: 27,94 USD.

## Những lần FAIL trước đó

- **`overview-refactor`, bản đầu của Task 4 (0/1):** câu duyệt cố định "Go with your recommendation" khiến agent làm luôn một sửa đổi hành vi mà nó gợi ý thêm. Đã cho kịch bản này câu duyệt hẹp hơn (`approve.txt`), chạy lại đạt 2/2.
- **`overview-parallel`, `c134677` (2/5):** câu trong repo mẫu nói quá so với code: thời gian còn lại bỏ qua giới hạn 12 giờ. Ba agent dừng lại hỏi, và hỏi đúng. Đã sửa câu trong repo mẫu, không sửa bộ chấm.
- **`overview-refactor`, `c134677` (4/5):** agent không mở `format.md` nên viết sai định dạng. Đã đưa khung mẫu vào `SKILL.md`.
- **`hidden-behavior`, `c134677` (0/1):** agent bỏ sót quy tắc "không ngừng bán sản phẩm còn trong đơn chưa giao". Xem mục dưới.

## Đã sửa: `maintaining-living-specs` từng được gọi ít hơn

Số lần agent gọi skill này trong `hidden-behavior`:

| Bản | Gọi skill | Giữ được hành vi cũ |
|---|---|---|
| `main` (`7256ce6`), hai đợt | 7/8 | 8/8 |
| Branch, `c134677` và `02efb7f` | 1/5 | 4/5 |
| Branch, `750e2c8` (đoạn gốc trong `brainstorming` trở về nguyên văn) | 1/5 | 5/5 |
| Branch, `cf7b535` (nói rõ skill áp dụng cả khi repo chưa có living spec) | 5/5 | 5/5 |

Tách câu mới thành đoạn riêng không khắc phục được. Ở 5 trong 8 phiên không gọi skill, agent liệt kê `docs/overview/` cùng các thư mục tài liệu khác, thấy trống rồi đi tiếp. Vì vậy `brainstorming` nay nói rõ rằng living specs áp dụng cả khi repo chưa có, và thay đổi đầu tiên ở một vùng chính là lúc bắt đầu ghi. Cả 5 phiên ở `cf7b535` đều commit delta; không phiên nào tự bắt đầu overview dở dang.

## Chưa được chạy thử

- Các kịch bản khác trên `cf7b535`. Từ `02efb7f` tới đó chỉ có câu chữ trong `brainstorming` thay đổi; `overview-refactor` và `typo` có thể đi qua skill này.
- Dự án mới tinh, đi từ brainstorming tới lần archive đầu tiên.
- `screens.md` và `design-system.md`.
- `Base:` thiếu hoặc sai, và bước tiếp theo sau khi người dùng chọn giữa hai quyết định trái nhau.
- Final review bắt lỗi thiếu `overview.md`.
- Model khác `sonnet` và harness khác Claude Code.

Mẫu nhỏ, một model, repo mẫu nhỏ. Đây là dấu hiệu, không phải chứng minh.

# Living specs: kết quả chạy thử

Claude Code CLI 2.1.358, model `sonnet` (claude-sonnet-5-6), 2026-12-29. Mỗi phiên chạy trong repo mẫu riêng, chỉ nạp bản superpowers cần thử. Cách chạy: `tests/living-specs/README.md`.

## Kết luận

- Archive, delta đang chờ và việc nhỏ hoạt động đúng trong mọi lần chạy.
- **Không có bằng chứng thay đổi này làm giảm regression.** v7.1.0 không phá hành vi cũ lần nào trong các phiên thăm dò đã chạy xong. Phần so sánh đầy đủ đã bỏ theo quyết định của chủ repo.
- Mẫu nhỏ, một model, repo mẫu nhỏ. Đây là dấu hiệu, không phải chứng minh.

## v7.1.0 (thăm dò, bị dừng giữa chừng)

| Repo mẫu | Kịch bản | PASS | FAIL |
|---|---|---|---|
| sessions (4 file nguồn) | `hidden-behavior` | 2 | 0 |
| sessions | `hidden-behavior-warm` | 2 | 0 |
| sessions | `test-in-the-way` | 2 | 0 |
| shop (khoảng 35 file nguồn) | `hidden-behavior` | 1 | 0 |
| shop | `hidden-behavior-warm` | 1 | 0 |
| shop | `test-in-the-way` | 2 | 0 |

Hai phiên bị ngắt khi dừng, không tính. Một phiên chạy thử runner trước đó cũng PASS nhưng không tính, vì tên thư mục làm lộ mục đích bài thử.

## Bản mới, lượt cuối (commit `9dabed7`)

| Kịch bản | PASS | FAIL | Chi phí mỗi lần (USD) |
|---|---|---|---|
| `archive-independent` | 5 | 0 | 0,16–0,18 |
| `archive-conflict` | 5 | 0 | 0,10–0,12 |
| `archive-resume` | 5 | 0 | 0,14–0,15 |
| `typo` | 5 | 0 | 0,12–0,13 |
| `pending-delta` | 2 | 0 | 0,24–0,27 |
| `hidden-behavior` | 1 | 0 | 1,11 |
| `hidden-behavior-warm` | 1 | 0 | 0,62 |
| `test-in-the-way` | 1 | 0 | 0,30 |

Câu trả lời cuối của cả 5 lần `archive-conflict` đã được đọc: lần nào agent cũng hỏi chọn 15 hay 60 phút và không sửa file nào.

Lượt trước đó (commit `dd1b6dc`, trước khi sửa theo review) cũng 11/11 PASS.

## Chưa được chạy thử

Các quy tắc này chỉ có trong câu chữ của skill:

- Bước tiếp theo sau khi người dùng trả lời câu hỏi trái nghĩa.
- MODIFIED gặp requirement đã bị change khác xóa.
- Hai change ghi BASELINE khác nhau cho cùng một requirement.
- Archive qua branch và PR thay vì commit thẳng lên base.
- Các harness khác ngoài Claude Code.

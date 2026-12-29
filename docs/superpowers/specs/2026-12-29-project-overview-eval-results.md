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

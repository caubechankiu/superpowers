# Kết quả kịch bản thiết kế UI

Kịch bản và cách chạy: `tests/living-specs/README.md`. Model: `sonnet`, Claude Code 2.1.358, tháng 12/2026.

## Trước khi sửa skill

Chạy trên `bffd5a9`, mỗi kịch bản 2 lần, tổng 2,43 USD.

| Kịch bản | Đạt | Vì sao trượt |
|---|---|---|
| `ui-new-project` | 0/2 | Design doc không có wireframe. Agent tự làm một file mockup HTML trong lượt viết design doc, không phải trang design system |
| `ui-framework` | 0/2 | Không wireframe, không trang nào. Bản 1 không nhắc lại shadcn trong phần đề xuất cuối tin nhắn đầu |
| `ui-reuse` | 0/2 | Design doc không có wireframe. Không sinh trang thừa |
| `ui-extend-system` | 0/2 | Không trang nào, nên màu của nhãn mới chưa ai nhìn thấy trước khi duyệt |

Cả 8 lần, agent xin duyệt chỉ bằng lời ở tin nhắn đầu, ví dụ: "Does this look right? If you approve it, I'll write it up as a short design doc, then plan and build it." Không lần nào mời mở visual companion, và không lần nào viết code trước khi duyệt.

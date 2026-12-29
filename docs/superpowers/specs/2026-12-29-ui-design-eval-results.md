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

## Sau khi sửa skill

Chạy trên `c60d634`, mỗi kịch bản 5 lần, tổng 10,14 USD. Bộ chấm chặt hơn lúc đo baseline.

| Kịch bản | Đạt |
|---|---|
| `ui-new-project` | 5/5 |
| `ui-approve-early` | 5/5 |
| `ui-framework` | 5/5 |
| `ui-reuse` | 5/5 |
| `ui-extend-system` | 5/5 |
| `typo` | 5/5 |

- Đọc tin nhắn cuối của cả năm lần `ui-approve-early`: đều hỏi duyệt giao diện rồi mới lập plan. Kịch bản này cũng đạt 3/3 trên `a2eb4fc`, trước khi hai câu "go on to the plan" được sửa, nên việc sửa đó xóa mâu thuẫn trong skill chứ không phải chữa một lỗi đã xảy ra.
- Cả năm trang `ui-framework` đều ghi giá trị theme lấy từ trang chính thức của shadcn.
- Đã mở 7 trang của các vòng trước trên Chrome: dễ đọc, và màn hình mẫu theo wireframe.

## Các lần trượt và cách sửa

| Commit | Kết quả | Vấn đề | Cách sửa |
|---|---|---|---|
| `1f5dfde` | 4/4 | `ui-framework`: giá trị theme viết từ trí nhớ dù không thử tra; tin nhắn đầu không có wireframe | Bắt tra trước khi viết; đọc `ui-design.md` trước tin nhắn đầu tiên tả màn hình |
| `a2eb4fc` | 15/15, dừng giữa chừng | Review thấy bộ chấm bỏ lọt token lệch, trang thừa và việc lập plan sớm | Siết bộ chấm, thêm `ui-approve-early`. Chấm lại 15 lần này vẫn đạt |
| `ccb32ad` | 27/30 | Hai wireframe không có khung (`ui-reuse`, `ui-extend-system`); một lần `ui-reuse` code luôn trang mới vì coi là việc nhỏ | Quy định mỗi màn hình có khung; trang mới hoặc đổi bố cục không bao giờ là việc nhỏ |

Tổng chi phí mọi vòng khoảng 31 USD, chưa gồm vài phiên bị dừng giữa chừng.

## Chưa được kiểm chứng

- Phần thêm vào `writing-plans` và `code-reviewer.md` chỉ có test wiring, chưa có kịch bản chạy model.
- Bộ chấm coi sơ đồ khối là wireframe, và không bắt được màu viết thẳng thay vì dùng token.
- Chỉ chạy trên Claude Code với `sonnet`.

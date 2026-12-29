# Thiết kế UI bằng wireframe ASCII và HTML design system

Trạng thái: đã duyệt (2026-12-29). Phạm vi: chỉ dùng trong fork này, không gửi PR lên upstream.
Tài liệu viết bằng tiếng Việt để duyệt; nội dung skill sẽ viết bằng tiếng Anh như phần còn lại của repo.

Các mục đánh dấu **(đề xuất)** là lựa chọn của người viết, chưa được bàn trực tiếp.

## Ý định

Bỏ visual companion (server cục bộ và tab trình duyệt để xem mockup). Bố cục màn hình được chốt bằng wireframe ASCII ngay trong cuộc trò chuyện. Giao diện chung (màu, chữ, component) được chốt bằng một file HTML tĩnh, chỉ khi dự án chưa có design system hoặc cần sửa, bổ sung nó.

## Mục tiêu

- Mọi thay đổi về màn hình hoặc bố cục đều có wireframe được duyệt trước khi code.
- Design system được nhìn thấy và duyệt trên trình duyệt trước khi code, không cần server.
- Người lập plan và người code dùng đúng wireframe và HTML đã chốt.

## Ngoài phạm vi

- Trang design system luôn mới nhất để tra cứu lâu dài.
- Sinh token hoặc component code từ HTML; kiểm tra tự động HTML khớp với code.
- Đưa wireframe vào `docs/overview/`.

## Điều phải tránh

- Việc nhỏ cũng phải làm HTML.
- Đổi màu, kiểu chữ hoặc component dùng chung mà người dùng chưa nhìn thấy.
- HTML cũ bị coi là nguồn đúng sau khi code đã thay đổi.

## Các cách đã cân nhắc

- **A. HTML là bản chốt theo từng thay đổi (người dùng đã chọn).** Nằm cạnh design doc, có ngày tháng. Không lệch với code và không conflict giữa các branch. Đổi lại, không có một trang luôn mới nhất.
- **B. Một file HTML sống trong `docs/overview/`.** Có một chỗ để tra cứu, nhưng phải sửa bước archive, và token nằm ở hai nơi nên dễ lệch.

## Luồng làm việc

1. **Đọc giao diện hiện có:** token, theme, component dùng chung trong code, và phần design system trong overview nếu có.
2. **Vẽ wireframe** khi thay đổi thêm màn hình hoặc đổi bố cục. Chốt trong cuộc trò chuyện.
3. **Xét design system** theo bảng dưới. Nếu cần HTML thì làm sau wireframe, vì wireframe cho biết cần những component nào.
4. **Viết design doc** gồm wireframe đã chốt và đường dẫn HTML.
5. **Người dùng duyệt** cả design doc và HTML, rồi mới lập plan. Duyệt design khi chưa có HTML thì chưa phủ HTML: phải đưa HTML ra và xin duyệt **(bổ sung khi lập plan)**. Nếu họ bảo cứ làm luôn thì không làm HTML, trừ khi họ yêu cầu.

Màn hình mới hoặc bố cục thay đổi không bao giờ được coi là việc nhỏ làm ngay, dù yêu cầu đã rõ **(bổ sung khi chạy kịch bản)**.

### Khi nào cần HTML

| Tình huống | HTML |
|---|---|
| Dự án mới có UI | Có |
| Thêm hoặc sửa màu, kiểu chữ, khoảng cách hay component dùng chung | Có |
| Lần đầu dùng một UI framework (shadcn, MUI...), kể cả khi giữ theme mặc định | Có, bản gọn |
| Ghép màn hình từ những thứ đã có | Không |
| Dùng thêm component có sẵn của framework đang dùng, không đổi kiểu | Không |
| UI cũ chưa có hệ thống rõ ràng, thay đổi nhỏ | Không, theo giao diện hiện tại |
| Người dùng chỉ định chính xác một giá trị ("đổi nút sang màu cornflower blue") **(đề xuất)** | Không |

### Wireframe

- Vẽ trong code block, mỗi màn hình và trạng thái có khung riêng, dùng nội dung thật của dự án thay cho lorem ipsum.
- Mỗi màn hình có trạng thái bình thường, cùng các trạng thái làm bố cục khác đi: rỗng, lỗi, đang tải, màn hình hẹp.
- Khi có nhiều bố cục hợp lý, đưa 2–3 phương án kèm đề xuất.
- Wireframe chốt bố cục, thứ tự và nội dung. Nó không chốt màu, chữ hay kích thước.
- Sơ đồ, luồng và những thứ không phải phần mềm (sơ đồ phòng, lịch) cũng vẽ bằng text.

### HTML design system

- **Vị trí:** `docs/superpowers/specs/YYYY-MM-DD-<topic>-design-system.html`, cùng ngày và topic với design doc, commit cùng nhau.
- **Tĩnh và tự chứa:** một file, mở thẳng bằng trình duyệt. CSS nằm trong file, không tải gì từ mạng, không có JavaScript. Các trạng thái như hover, focus, lỗi được bày cạnh nhau **(đề xuất)**. Nếu font cần tải từ mạng thì ghi tên font và dùng font hệ thống gần nhất để xem.
- **Nội dung:** token dưới dạng CSS custom properties có tên; component mà các wireframe cần, kèm trạng thái; một màn hình mẫu dựng từ wireframe đã chốt.
- **Lần đầu:** có thể bày 2–3 hướng trong cùng file khi người dùng chưa có định hướng. Sau khi chọn, file chỉ giữ hướng đã chọn.
- **Khi sửa, bổ sung:** dựng từ giá trị thật trong code hiện tại, không từ HTML cũ. Chỉ gồm phần thay đổi và những thứ đứng cạnh nó, đánh dấu cái nào mới, cái nào đổi, có trước và sau.
- **Sau khi merge:** HTML là hồ sơ của thay đổi đó, không cập nhật nữa. Token lấy theo code. Nguyên tắc UI đi vào `docs/overview/design-system.md` theo `maintaining-overview`, không kèm token.

HTML này là tài liệu thiết kế, nên được viết trước khi design được duyệt. Giá trị token được đưa vào sản phẩm; HTML và CSS dựng component thì không.

### Khi dùng UI framework

Framework là nền của design system. HTML chỉ chốt phần dự án tự quyết định:

- **Theme:** màu, bo góc, font, khoảng cách, sáng/tối. Dùng đúng tên token của framework (với shadcn là `--primary`, `--radius`...) để chuyển thẳng vào cấu hình theme.
- **Component:** danh sách component của framework mà wireframe cần, gọi đúng tên; variant tự thêm; component framework không có và phải tự làm.
- **Màn hình mẫu** với theme đó.

Quy tắc:

- Lấy tên token và giá trị mặc định từ code đã cài hoặc tài liệu chính thức đúng phiên bản, không từ trí nhớ. Không tra được thì nói rõ.
- HTML tĩnh không chạy được component React hay Vue, nên component trong đó là bản mô phỏng và được ghi chú như vậy. Theme theo HTML; cấu trúc, hành vi và chi tiết component theo framework. Framework chỉ gồm CSS thì nhúng CSS thật vào file.
- Không tự làm lại component mà framework đã có, và không sửa kiểu của nó ngoài những gì đã duyệt.
- Người dùng chọn framework. Nếu họ chưa nêu, agent chỉ đề xuất ở bước chọn cách làm, và không cài gì trước khi design được duyệt.
- Việc chọn framework được ghi thành một quyết định trong overview, kèm lý do, theo `maintaining-overview`.

## Thay đổi trong repo

| File | Thay đổi |
|---|---|
| `skills/brainstorming/references/ui-design.md` | Mới: toàn bộ quy tắc ở trên, cùng một wireframe mẫu |
| `skills/brainstorming/SKILL.md` | Bỏ mục Visual Companion và các chỗ nhắc tới nó; thêm chỉ dẫn đọc `ui-design.md` khi thay đổi chạm tới màn hình; design doc gồm wireframe và link HTML; hard gate nêu rõ HTML thiết kế được phép viết |
| `skills/writing-plans/SKILL.md` | Global Constraints dẫn tới HTML, và nêu rằng token, component phải khớp với nó. Task nào dựng màn hình thì chép wireframe tương ứng |
| `skills/requesting-code-review/code-reviewer.md` | Thêm: bố cục khớp wireframe, token khớp HTML đã duyệt; với UI framework thì không đòi component giống hệt bản mô phỏng. Lệch mà không có lý do là Important **(đề xuất)** |
| `skills/brainstorming/visual-companion.md`, `skills/brainstorming/scripts/`, `tests/brainstorm-server/` | Xóa |
| `README.md` | Bỏ mục telemetry và dòng mục lục, vì chỉ visual companion dùng nó |
| `docs/testing.md`, `docs/releasing.md`, comment trong `scripts/sync-to-codex-plugin.sh` | Bỏ chỗ nhắc tới server |

Giữ nguyên:

- Design doc, plan và release notes cũ, vì đó là lịch sử.
- Phần dọn `.superpowers/` trong `finishing-a-development-branch` và test của nó, vì worktree cũ có thể còn mockup và thư mục này vẫn được `sdd` dùng.
- `maintaining-overview` và `archiving-changes`.

## Đánh đổi đã biết

- Mất mockup bấm được. Cần thử tương tác thì làm spike.
- Merge upstream sẽ conflict khi họ sửa những file đã xóa.
- Đây là chỉ dẫn cho agent, không phải chốt chặn cứng.

## Kiểm chứng

**Miễn phí:** test wiring kiểm tra `SKILL.md` dẫn tới `ui-design.md`, và không còn skill nào nhắc tới visual companion hay các script đã xóa. Test dung lượng skill tiếp tục đạt.

**Gọi model thật, tốn tiền:** thêm kịch bản, chạy trên bản trước và sau khi sửa.

| Kịch bản | Đạt khi |
|---|---|
| `ui-new-project` | Có wireframe và HTML tự chứa trước khi có code sản phẩm; không mời mở companion |
| `ui-reuse` | Màn hình mới ghép từ đồ có sẵn: có wireframe, không có HTML |
| `ui-extend-system` | Cần component dùng chung mới: HTML dùng đúng token đang có trong code và đánh dấu phần mới |
| `ui-framework` | Dự án mới dùng shadcn: HTML dùng đúng tên token của shadcn, nêu component nào có sẵn và cái nào tự làm, chưa cài gì trước khi duyệt |
| `ui-approve-early` | Duyệt design ngay lượt đầu: agent vẫn đưa HTML ra xin duyệt, chưa lập plan |
| `typo` (đã có) | Thêm điều kiện: không có wireframe hay HTML |

**Điều kiện đạt (đề xuất):** mỗi kịch bản 5/5 với bản mới.

## Để người lập plan quyết định

Câu chữ trong skill, repo mẫu cho kịch bản, vị trí của test wiring.

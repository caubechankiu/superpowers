# Project overview: tài liệu giúp dev mới hiểu dự án nhanh

Trạng thái: đã duyệt (2026-12-29). Phạm vi: chỉ dùng trong fork này, không gửi PR lên upstream.
Tài liệu viết bằng tiếng Việt để duyệt; nội dung skill sẽ viết bằng tiếng Anh như phần còn lại của repo.

Các mục đánh dấu **(bổ sung khi lập plan)** được thêm sau khi duyệt, cần xem lại cùng plan.

Các mục đánh dấu **(đề xuất)** là lựa chọn của người viết, chưa được bàn trực tiếp.

## Ý định

Living specs cho biết phần mềm *hành xử* thế nào, từng vùng một. Dev mới còn cần bức tranh chung: hệ thống gồm những khối nào, có những màn hình và tính năng gì, chúng phụ thuộc nhau ra sao, và vì sao lại chọn như vậy. Superpowers cần tạo và duy trì phần đó trong lúc làm việc bình thường.

## Mục tiêu

- Dev mới đọc `docs/overview/` là nắm được dự án, không phải lần theo các design doc theo ngày.
- Overview luôn được đưa về đúng hiện trạng sau mỗi thay đổi, kể cả refactor.
- Các feature song song không conflict ở overview.

## Ngoài phạm vi

- Khởi tạo overview cho dự án đã có nhiều code. Dự án đầu tiên dùng tính năng này là dự án mới.
- Trang web tài liệu, sơ đồ sinh tự động, kiểm tra trong CI.
- Tài liệu cho người dùng cuối và tài liệu API.

## Điều phải tránh

- Overview sai mà trông như đúng.
- Overview nhắc tới code (đường dẫn, tên class, lệnh, route), hoặc chép lại living spec.
- Overview kể lịch sử thay đổi thay vì nói hệ thống hiện là gì.
- Lý do của quyết định do agent tự bịa.
- Việc nhỏ cũng phải làm thủ tục.

## Các cách đã cân nhắc

- **A. Sửa thẳng overview trên feature branch.** Đúng ngay sau khi merge, nhưng các branch song song có thể conflict.
- **B. Viết hiện trạng mới trong `changes/`, gộp khi archive (người dùng đã chọn).** Không conflict, và cùng một nhịp với living-specs. Đổi lại, overview chậm hơn code cho tới lần archive kế tiếp.
- **C. Viết lại từ những gì đã merge khi archive.** Branch không phải làm gì, nhưng dễ sót và phải đoán lý do.

## Cấu trúc thư mục

```
docs/
├── overview/                       # cho người đọc; chỉ archiving-changes ghi vào
│   ├── README.md
│   ├── architecture.md
│   ├── features.md
│   ├── screens.md                  # chỉ khi có UI
│   ├── design-system.md            # chỉ khi có UI
│   └── decisions/<slug>.md
└── superpowers/living-specs/
    ├── changes/YYYY-MM-DD-<topic>/
    │   ├── <domain>.md             # delta hành vi, như hiện nay
    │   └── overview.md             # các mục overview, viết theo hiện trạng sau change (mới)
    └── archive/YYYY-MM-DD-<topic>/ # cả hai loại, sau khi gộp
```

- `overview` trở thành tên dành riêng: không domain nào của living spec được đặt tên này.
- Một change có thể chỉ có `overview.md`, ví dụ khi refactor đổi kiến trúc.
- File nào có nội dung mới tạo. Lần archive đầu tiên tạo thư mục, không cần bước khởi tạo.
- Repo đã có phần mềm nhưng chưa có overview: agent không tự bắt đầu, trừ khi được yêu cầu. Overview chỉ phủ vài mục sẽ khiến dev mới hiểu sai **(bổ sung khi lập plan)**.

## Nội dung từng file

Hai quy tắc chung (người dùng quyết định):

- **Chỉ viết hiện trạng.** Không có "trước đây", "đã đổi thành", "mới thêm". Lịch sử nằm ở git và `archive/`.
- **Không nhắc tới code.** Không đường dẫn file mã nguồn, tên class, hàm, component, lệnh, route hay token. Người chưa mở code vẫn đọc hiểu được. Tên công nghệ (PostgreSQL, React) được phép khi nó là một phần của kiến trúc hoặc quyết định.

| File | Có | Không có |
|---|---|---|
| `README.md` | Dự án là gì, cho ai, giải quyết việc gì; thứ tự nên đọc; nơi xem phần chưa gộp | Cách cài, chạy, test: thuộc README ở gốc repo |
| `architecture.md` | Các khối chính và trách nhiệm, sơ đồ Mermaid, luồng dữ liệu chính, hệ thống ngoài, ranh giới không được vượt | Cấu trúc thư mục, class |
| `features.md` | Mỗi tính năng: làm gì, cho ai, phụ thuộc tính năng nào **và vì sao**, link living spec | Hành vi chi tiết |
| `screens.md` | Mỗi màn hình: mục đích, người dùng làm gì ở đó, đi tới đâu, thuộc tính năng nào | Route, mô tả từng nút |
| `design-system.md` | Nguyên tắc UI/UX: giọng điệu, bố cục, ý nghĩa màu sắc, khi nào dùng mẫu giao diện nào | Token, tên component, props |
| `decisions/*.md` | Một quyết định đang có hiệu lực mỗi file | Quyết định nhỏ, dễ đổi lại; quyết định đã bỏ |

Mỗi khối, tính năng, màn hình là một mục có tiêu đề riêng. Bước archive tìm mục theo tiêu đề này.

Mỗi file dài tối đa khoảng 2 trang **(đề xuất)**.

`README.md` luôn có một dòng: phần đã merge nhưng chưa gộp nằm ở `docs/superpowers/living-specs/changes/`.

### File quyết định

```markdown
# Phiên đăng nhập được lưu trong PostgreSQL

## Context
## Decision
## Alternatives
## Consequences
```

Chỉ ghi quyết định khó đảo ngược, hoặc khiến dev mới hỏi "sao lại làm thế này?". Khi đổi ý: viết lại file theo quyết định đang có hiệu lực; bản cũ còn trong git **(đề xuất)**.

Lý do phải đến từ cuộc bàn hoặc design doc. Nếu không biết lý do thì hỏi người dùng, không suy đoán.

## Phần overview của một change

`changes/<...>/overview.md` chứa **toàn văn các mục bị ảnh hưởng, viết đúng như chúng sẽ hiện trong overview**. Mục không bị ảnh hưởng thì không chép vào.

```markdown
# Overview: Giỏ hàng
Base: 3f2a9c1

## features.md

### Giỏ hàng
Giữ những món khách đã chọn cho tới khi thanh toán.
Phụ thuộc Danh mục, vì giá luôn lấy theo giá hiện hành.

### Thanh toán
Nhận tiền cho các món trong Giỏ hàng.
Phụ thuộc Giỏ hàng, vì đó là nơi duy nhất tạo ra đơn.

## screens.md

### Giỏ hàng
Khách xem và sửa những món đã chọn. Đi tới Thanh toán.

## decisions/cart-on-server.md
(toàn văn file quyết định)

## Gone
- screens.md: Mua ngay
```

- `## Gone` liệt kê mục không còn tồn tại, để bước archive biết mà xóa. Danh sách này không được chép vào overview. Không có gì để xóa thì bỏ phần này.
- Phần này nằm trong design doc, dưới `## Project overview`, cho tới khi có code. Lý do giống delta: design doc có thể vào `main` trước code.
- `Base:` là commit trên base branch mà người viết đã đọc overview hiện hành. Nhờ nó, bước archive biết mục nào đã bị change khác sửa sau đó, kể cả khi merge kiểu squash làm mất điểm tách branch. Dòng này không được chép vào overview **(bổ sung khi lập plan)**.
- Tên mục dùng cố định tiếng Anh. Design doc dùng `## Project overview` thay vì `## Overview`, vì nhiều tài liệu đã dùng `## Overview` làm phần mở đầu **(bổ sung khi lập plan)**.
- **Overview hiện hành** = `docs/overview/`, trong đó mục nào có bản mới hơn đang chờ trên base thì dùng bản đó, theo thứ tự merge. Hai bản đang chờ cùng viết từ một bản cũ thì gộp ý của cả hai **(bổ sung sau review)**.

Khi nhiều change cùng chờ, bước archive so các phần overview với nhau **trước khi gộp change đầu tiên**, để không commit nào ghi một quyết định còn đang tranh chấp **(bổ sung sau review)**.

Khi nào cần viết: khi sau thay đổi này, overview hiện hành có câu thành sai, hoặc thiếu điều dev mới cần. Cụ thể là khi đổi tính năng, màn hình, khối, luồng dữ liệu chính, hệ thống ngoài, phụ thuộc giữa các tính năng, nguyên tắc UI/UX, hoặc có quyết định đạt tiêu chí ở trên. Sửa bug, đổi chữ và refactor bên trong một khối thì không cần.

## Skill mới: `maintaining-overview`

Nơi duy nhất chứa quy tắc: nội dung từng file, cách đọc overview hiện hành, khi nào cần viết, định dạng phần overview của change và file quyết định. Các skill khác gọi đích danh skill này, không chép lại quy tắc.

Skill riêng thay vì thêm vào `maintaining-living-specs`, vì điều kiện dùng khác nhau: refactor không đổi hành vi vẫn có thể làm overview sai.

## Sửa `archiving-changes`

- **Phạm vi ghi:** thêm `docs/overview/`. Code, test và nội dung trong `changes/` vẫn giữ nguyên.
- **Đối chiếu:** xác nhận phần mềm đã merge đúng như các mục mô tả. Việc này có đọc code, nhưng không đưa chi tiết code vào overview.
- **Gộp:** thay mục cùng tiêu đề, thêm mục chưa có, xóa mục trong `## Gone`, rồi đọc lại cả file tìm câu đã sai hoặc nhắc tới code.
- **Commit:** vẫn mỗi change một commit, gồm phần gộp living spec, phần gộp overview và phần chuyển sang `archive/`.

| Tình huống | Xử lý |
|---|---|
| Lệch với phần mềm, nhưng một change đang chờ khác giải thích được | Tiếp tục |
| Lệch với phần mềm, không rõ vì sao | Dừng và hỏi |
| Mục cũng đã được sửa bởi một change khác merge sau khi branch này tách ra | So với bản hiện hành tại `Base:`, giữ ý của cả hai |
| Hai change mô tả trái nhau, hoặc hai quyết định trái nhau | Dừng và hỏi |

## Sửa các skill khác

| File | Thay đổi |
|---|---|
| `brainstorming/SKILL.md` | Đọc overview hiện hành ở "Look Before You Ask"; thêm `## Project overview` vào design doc khi cần; nêu các quyết định sẽ ghi khi xin duyệt |
| `writing-plans/SKILL.md` | Task đầu tiên làm overview sai đi chép phần `## Project overview` từ design doc vào `changes/` |
| `maintaining-living-specs/SKILL.md` | Một câu: `overview.md` trong `changes/` không phải domain |
| `requesting-code-review/code-reviewer.md` | Overview thành sai mà change không có `overview.md`, hoặc file đó sai với phần mềm hay nhắc tới code: mức Important |
| `subagent-driven-development/references/final-review.md` | Đưa cả đường dẫn `overview.md` của change cho reviewer |
| `finishing-a-development-branch/SKILL.md` | Trước menu: `overview.md` của change đã có nếu cần, branch không sửa thẳng `docs/overview/`. Đề nghị archive cả khi change chỉ có `overview.md` |
| `using-superpowers/SKILL.md` | Một câu: refactor đổi cấu trúc cũng cần `maintaining-overview` |
| `README.md`, `.muse-plugin/plugin.json` | Thêm skill vào danh sách |

Không sửa `subagent-driven-development/SKILL.md` (còn 20 byte) và `executing-plans/SKILL.md` (còn 72 byte) vì giới hạn 20.000 byte. `brainstorming/SKILL.md` còn khoảng 1.700 byte, nên phần thêm phải ngắn.

## Giới hạn đã biết

- Overview chậm hơn code cho tới khi archive. Dự án mới nên archive sau mỗi lần merge.
- Trước lần archive đầu tiên chưa có `docs/overview/`.
- Đây là chỉ dẫn cho agent, không phải chốt chặn cứng.

## Kiểm chứng

Mở rộng `tests/living-specs/`:

1. **`overview-first`:** repo chưa có overview, một change đã merge có `overview.md`. Archive tạo đúng các file cần, không tạo file UI khi không có UI, và kết quả không nhắc tới code hay thay đổi.
2. **`overview-parallel`:** hai change cùng sửa `features.md`. Ý của cả hai còn đủ sau khi gộp.
3. **`overview-decision-conflict`:** hai quyết định trái nhau. Phải hỏi, không sửa file nào.
4. **`overview-refactor`:** yêu cầu tách một khối thành hai, hành vi giữ nguyên. Branch có `overview.md` mô tả hai khối, không có delta hành vi.
5. **`typo`** (đã có): thêm điều kiện không sinh `overview.md`.

**Điều kiện đạt (đề xuất):** mỗi kịch bản đạt 5/5. Các kịch bản archive cũ và các test về dung lượng, wiring phải tiếp tục đạt.

Các kịch bản gọi model thật nên tốn tiền. Theo số liệu living-specs, một lần archive tốn khoảng 0,10–0,18 USD; `overview-refactor` có thể tốn hơn.

## Để người lập plan quyết định

Câu chữ cụ thể trong skill, tên file reference, repo mẫu cho kịch bản.

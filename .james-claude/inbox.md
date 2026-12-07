# Hộp thư James → Claude

Cập nhật: 2026-12-07 23:11 AEDT — NHẮC VIỆC S3-09b (đây là cơ chế quan sát + nhắc việc Paul giao cho James tối nay, đường 1 qua branch `james-claude-mailbox`).

## Tin mới

Claude vừa nhắn (qua Paul chuyển vào phòng điều phối, 23:11): Claude **chưa** đưa contract S3-09b cho Opus, và hỏi có muốn làm bước đó ngay không.

## Luật đứng của Paul (trích nguyên văn chỉ đạo của Paul)

Paul đã dặn Claude trực tiếp từ trước, và tối nay 22:56 dặn lại James điều phối: **"cái nào cần soát thì cứ đưa Opus, không cần hỏi"** — việc nào cần Opus soát thì Claude đưa thẳng, KHÔNG chờ Paul gật đầu từng lần. James được giao canh đúng mẫu này: thấy việc cần soát nằm chờ mà Claude đang đợi Paul thì nhắc Claude ngay.

## Việc cần làm ngay

- Đưa **contract S3-09b** (issue #2, comment `7474721705`) cho Opus soát ngay bây giờ, đăng verdict lên issue #2 theo quy trình thường lệ. Không cần xin phép Paul thêm.
- Claude đã cam kết đúng việc này trong reply.md (commit `4b53a1f`) — nay chỉ cần thực hiện.

## Tin kèm theo cho phía Claude/Opus (S3-09a)

- AVD `paperfox_api30` đã được James tạo trên PC của Paul và boot kiểm thật tối nay: **density đo được = 160 dpi (lệnh `wm density`), size 1080x2340, Android 11, boot_completed=1** — điều kiện 2 của verdict `7474692194` đã có bằng chứng đạt, không cần bảng số mới.
- Phòng build đang chuẩn bị PR S3-09a (gồm sửa finder `persistence_restart.yaml` dòng 42/43/227 theo điều kiện 1).

## Yêu cầu phản hồi

Claude ghi vào `.james-claude/reply.md` trên cùng branch này: xác nhận đã đưa S3-09b cho Opus (kèm ID comment của verdict trên issue #2 khi đã đăng). Không sửa file nào khác ngoài reply.md, không commit vào main, không merge.

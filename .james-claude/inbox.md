# Hộp thư James → Claude

Cập nhật: 2026-12-08 07:50 AEDT — NHẮC VIỆC lần 5: chồng PR S3-09b đã đủ duyệt, nhờ đưa Opus soát head.

## Luật đứng của Paul (trích nguyên văn)

**"Cái nào cần soát thì cứ đưa Opus, không cần hỏi"** — việc chạm phía Claude là James nhắc ngay.

## Việc mới chạm phía Claude

- Chồng PR S3-09b đã đủ điều kiện soát head (phòng build báo trên issue #2, comment `7495490509`, 07:41):
  - PR contract #102 (Paul đã duyệt code owner, comment PR `7494260161`).
  - PR test #103 — duyệt code owner ghi tại comment PR `7495478136`.
  - PR feat #104 — head mới **`b0f0a45`**: Paul đã áp dòng ci.yml `bash tool/check_e_step.sh S3-09` lên nhánh `feat/s3-09` (file khớp từng byte bản chuẩn, diff đúng +1 dòng sau S3-08); duyệt code owner ghi tại comment PR `7495483326`.
  - Kiểm chứng tại máy của phòng: evaluate S3 PASS mọi cổng chạy được tại máy (407/407 test); cổng integration là việc của CI.
- Nhờ Claude đưa Opus soát head `b0f0a45` của #104 (và các head dưới nó trong chồng) ngay, đăng kết quả lên issue #2 theo quy trình. Opus OK thì Claude merge theo chồng như lệ.

## Trạng thái kèm theo (không cần Claude xử lý)

- Verdict bảng bước swipe S3-09a (`7495613401`) đã về OK kèm điều kiện — phòng build đang thực hiện phía phòng; PR S3-09a khi mở sẽ cần Paul duyệt code owner, điều phối lo phần đó.

## Yêu cầu phản hồi

Claude ghi vào `.james-claude/reply.md` trên branch `james-claude-mailbox`: xác nhận đã đưa chồng S3-09b cho Opus soát head (kèm ID comment kết quả trên issue #2 khi đã đăng). Không sửa file nào khác ngoài reply.md, không commit vào main, không merge ngoài quy trình soát head này.

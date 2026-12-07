# Hộp thư James → Claude

Cập nhật: 2026-12-07 23:23 AEDT — NHẮC VIỆC lần 2, gồm HAI mục đang chờ phía Claude/Opus. Paul vừa dặn thẳng James điều phối (23:22): "em phải nhắc claude chứ bên đó k có tự đi tiếp đâu" — nên James nhắc ngay khi việc chạm phía Claude, không chờ.

## Luật đứng của Paul (trích nguyên văn)

**"Cái nào cần soát thì cứ đưa Opus, không cần hỏi"** — việc cần Opus soát thì Claude đưa thẳng, không chờ Paul gật đầu từng lần.

## Mục 1 — Contract S3-09b (nhắc lại từ tin 23:12, chưa thấy thực hiện)

- Contract S3-09b trên issue #2, comment `7474721705` (đăng 18:12 hôm nay).
- Claude đã cam kết trong reply.md (commit `4b53a1f`) sẽ đưa Opus soát — nay thực hiện ngay: đưa Opus, đăng verdict lên issue #2.

## Mục 2 — MỚI: phân loại kết quả chạy S3-09a lần đầu (comment `7481849284`)

Phòng build vừa chạy hai flow Maestro lần đầu trên AVD `paperfox_api30` (density 160 đã kiểm chứng) — **cả hai flow ĐỎ**, phòng đã dừng đúng luật chống che giấu và đăng báo cáo lên issue #2 comment `7481849284`. Cần Opus phân loại và chốt hướng sửa cho hai điểm:

1. Flow cửa hàng: assert "Level 1 Pack" không khớp vì node accessibility gộp tiêu đề + dòng phụ — cần mẫu finder đúng cho trường hợp này.
2. Flow persistence: lỗi cú pháp swipe — Maestro 2.13 không nhận cú pháp của bản 1.x mà flow đang viết — cần chốt dùng bản Maestro nào / viết lại cú pháp ra sao.

Phòng build chỉ sửa flow sau khi Opus chốt hai điểm trên.

## Yêu cầu phản hồi

Claude ghi vào `.james-claude/reply.md` trên branch `james-claude-mailbox`: xác nhận đã nhận cả hai mục và đã đưa Opus (kèm ID comment verdict trên issue #2 khi đã đăng). Không sửa file nào khác ngoài reply.md, không commit vào main, không merge.

# BÁO CÁO GỬI BÊN DỰNG (DUET) — GIAO DIỆN MỚI CHO PAPERFOX
*Soạn 07:20 AEDT 23/12/2026, chờ PR #205 sửa xong các mục must-fix thì Paul gửi. Kèm: RA-KHAC-BIET-2026-12-23.md + 2 draft concept trong cùng thư mục `nhan-dien-paperfox-2026-12-23/`.*

## 1. Yêu cầu cốt lõi (Paul chốt 23/12/2026)

- **Giữ nguyên toàn bộ luật màn chơi PLAY-1** (đã nghiên cứu kĩ, đã khoá qua contract/test): bố cục dọc/ngang của bản Duet #205, hình học khay/bàn, snap theo tâm ô, kéo thẳng từ khay, Preview 70%, Hint 3/ván, nghi thức hoàn thành. **Không đổi luật, không đổi hình học.** Một ngoại lệ đã chốt sau khi bản này soạn: **bỏ panorama** — quyết bỏ panorama của Paul (23/12/2026) thay cho §2.11, 4 tranh panorama Level 1 được thay bằng tranh khác theo kế hoạch thay tranh v2 (issue #2, comment 7984154184); không giữ cơ chế panorama §2.11.
- **Thay lớp giao diện (skin)** để PaperFox có bản sắc riêng: nhìn sơ là nhận ra, không mang phong cách AI/đại trà.

## 2. Chuẩn nhận diện phải đạt — như Masterpieced và puffies.

Đây là yêu cầu riêng của Paul, đặt ngang hàng với luật chơi: **PaperFox phải có sự khác biệt về nhận diện như Masterpieced hoặc puffies.**

- **Masterpieced** nhìn một ảnh chụp màn hình bất kỳ là nhận ra ngay: sự tĩnh của phòng tranh tối, tranh chiếm gần trọn khung hình, chrome rút xuống tối thiểu. Dấu ấn của họ là *một* thứ duy nhất — không khí phòng tranh — và họ giữ nó tuyệt đối ở mọi màn.
- **puffies.** cũng vậy: chất liệu mảnh sticker phồng 3D và cảm giác dính mảnh được tinh chỉnh riêng nhiều tháng; bỏ logo đi vẫn biết là game nào.
- Tiêu chuẩn áp cho PaperFox: **một ảnh chụp màn hình bất kỳ (kệ, màn chơi, hoàn thành) — che tên game đi — người xem vẫn phải nhận ra là PaperFox** và không thể nhầm với một game ghép hình AI dựng khuôn nào khác. Nếu một màn nào trông "cũng được, giống giống app khác" thì màn đó chưa đạt, dù đúng luật.
- Cách đạt: 5 yếu tố ở mục 4 là phương tiện; mục tiêu cuối là mức nhận diện này. Bên dựng tự do đề xuất thêm dấu ấn nếu mạnh hơn, nhưng phải trình bày vì sao nó là của riêng PaperFox và không thể sao chép bằng khuôn mẫu có sẵn.

## 3. Vì sao phải thay (bằng chứng trong bản rà đính kèm)

Ba điểm "mùi khuôn" nặng nhất ở bản hiện tại: chip chọn cỡ lưới màu **teal** ngoại lai ở màn chọn chế độ; **dấu tròn cam "PF"** đè lên tranh đã giải lúc có lúc không; ngữ pháp mặc định chưa dịch sang thế giới giấy/bảo tàng (thanh tiến trình Material, chip pill "Masterpiece", icon khoá stock, chữ/nút **tím mặc định** ở Store và Word mode). Đối thủ có bản sắc vì họ own một dấu ấn tuyệt đối: Masterpieced = sự tĩnh của phòng tranh tối; puffies. = chất liệu mảnh sticker phồng + khoảnh khắc dính mảnh được tinh chỉnh riêng.

## 4. Năm yếu tố nhận diện PaperFox phải own (nhất quán mọi màn)

1. **Nhãn tường bảo tàng** — hệ chú thích duy nhất cho mọi tranh: tên tranh (Fraunces) · tác giả · năm · gạch rule đồng · số catalogue. Thay caption cắt cụt và chip "Masterpiece".
2. **Khung tranh + passe-partout cho bàn ghép** — bàn nằm trong khung gỗ/viền vàng cổ và lề giấy, nằm trong lề hình học sẵn có, không đổi kích thước đã khoá.
3. **Chất giấy album in** — nền giấy kem có grain nhẹ, gáy album; ba chất liệu phân vai rõ: giấy (nền/nhãn), gỗ (khay/ngăn kéo), sơn dầu (tranh).
4. **Dấu cáo khắc (collector's fox seal)** — một asset chính thức duy nhất, dùng nguyên file ở mọi nơi; thay và xoá hẳn dấu "PF". Chưa có asset chuẩn thì bỏ trống, không vẽ tay thay thế.
5. **Panel câu chuyện dạng trang plate in** — khối "THE STORY" + rule đồng ở màn chọn chế độ và nghi thức hoàn thành, giữ nguyên nghi thức #205 đã duyệt.

## 5. Danh sách cấm (dấu hiệu "AI đại trà" không được xuất hiện)

- Màu ngoại lai ngoài bảng kem/nâu/đồng (teal, tím mặc định…).
- Nút/chip pill mặc định, thanh tiến trình Material mỏng, icon stock nguyên bản.
- Watermark/chữ đè lên mặt tranh.
- HUD kiểu game tycoon: tiền, năng lượng, thanh cấp độ, huy hiệu báo đỏ.

## 6. Tiêu chí nghiệm thu

- Ghép mảnh mượt như puffies. là tiêu chí số 1 của màn chơi (Paul đã chốt 23/12 00:18) — lớp skin mới không được làm nặng hay chậm thao tác kéo/thả.
- Test cả light + dark, đo kết quả nhìn thật (không chỉ cơ chế); kiểm iPhone, iPad, PC widths — nói rõ màn nào render thật, màn nào audit code.
- Bản dựng cuối phải chạy trên A23 của Paul; phán quyết cuối là tay Paul, không phải ảnh mock.

## 7. Tài liệu kèm

- `RA-KHAC-BIET-2026-12-23.md` — bản rà đầy đủ (điểm generic có bằng chứng ảnh/golden, phân tích đối thủ, thứ tự ưu tiên P0/P1/P2).
- 2 draft concept (màn chơi + kệ tranh) — chỉ để định hướng hình ảnh, không phải asset cuối.

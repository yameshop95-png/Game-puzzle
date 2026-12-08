# UX rubric — thang chấm của Evaluator (LLM)

Chỉ chấm **sau khi mọi cổng tất định đã pass** (xem tool/evaluate.sh).
Mỗi mục chấm 4 / 6 / 8 / 10 theo mô tả dưới đây. **Đạt = cả 4 mục ≥ 8**
(pass_score trong thresholds.yaml). Dưới ngưỡng ở bất kỳ mục nào = FAIL vòng đó.

## 1. Độ sâu sản phẩm (Product depth)

- **4:** Chỉ có khung màn hình; luồng chính đứt đoạn hoặc phải đoán mới dùng được.
- **6:** Luồng chính chạy được nhưng thiếu trạng thái phụ (rỗng, lỗi, đang tải, đã khóa).
- **8:** Luồng chính + các trạng thái phụ đầy đủ theo contract; không có nút chết,
  không có màn hình cụt.
- **10:** Như 8, cộng xử lý tình huống biên mà contract chưa liệt kê (xoay máy,
  thoát giữa chừng, dữ liệu cũ) một cách nhất quán với phần còn lại của app.

## 2. Chức năng (Functionality)

- **4:** Có tính năng hiển thị nhưng không hoạt động đúng với thao tác thật.
- **6:** Hoạt động đúng ở đường vui vẻ (happy path); sai ở thao tác lặp lại,
  thao tác nhanh, hoặc thứ tự thao tác khác thường.
- **8:** Đúng ở cả thao tác lặp/hủy/giữa chừng; kết quả khớp với dữ liệu đã lưu
  sau khi khởi động lại app.
- **10:** Như 8, cộng phản hồi tức thì và rõ ràng cho mọi thao tác (không có
  khoảng lặng không giải thích trên 300 ms ở thao tác chính).

## 3. Thiết kế hình ảnh (Visual design)

- **4:** Lệch lưới, tràn chữ, tương phản kém, khoảng cách tùy tiện.
- **6:** Gọn gàng nhưng thiếu nhất quán (cỡ chữ, khoảng đệm, trạng thái nút
  thay đổi giữa các màn hình).
- **8:** Nhất quán toàn app; không tràn ở cỡ chữ 200% và màn 320 dp; vùng chạm
  đạt chuẩn; trạng thái khóa/mở phân biệt rõ mà không chỉ dựa vào màu.
- **10:** Như 8, cộng bản sắc thị giác riêng (không giống template mặc định)
  và chuyển động có chủ đích, không gây chóng mặt, tắt được khi hệ thống yêu cầu.

## 4. Chất lượng code (Code quality)

- **4:** Logic nằm trong widget; engine import Flutter; số liệu hardcode
  (giá, ngưỡng, dung sai) rải trong code.
- **6:** Tách lớp đúng nhưng còn trùng lặp rõ rệt hoặc tên gọi gây hiểu nhầm;
  test chỉ phủ đường vui vẻ.
- **8:** Engine thuần Dart, mọi hằng số từ config, test phủ cả biên và lỗi;
  `flutter analyze` sạch với lint strict.
- **10:** Như 8, cộng code đọc như tài liệu: contract ID truy được từ test,
  không cần comment giải thích lại điều code đã nói rõ.

## 5. Cổng UI/UX (design gate — verdict 7516341004)

Mục này áp cho các bước UI-1..UI-4 của cổng thiết kế UI/UX. Mục 1–4 và
`pass_score` giữ nguyên; cổng UI/UX chấm **sau** lớp tất định ở 5.1.

### 5.1 Lớp tất định (pass/fail, không chấm điểm)

- **Token duy nhất:** một `ThemeExtension` chứa mọi màu của cả hai theme;
  đổi theme chỉ đổi màu. Cổng grep: cấm `Color(0x…)` và `Colors.` trong
  `lib/features/**` ngoài file token.
- **Tương phản tính từ file token** (unit test tất định, ngưỡng trong
  thresholds.yaml): chữ thân ≥ 7,0; chữ lớn ≥ 4,5; biên thành phần UI
  chức năng (khe bàn, viền điều khiển) ≥ 3,0. Xô thơm không bao giờ là
  màu chữ trên nền sáng; chữ đè lên tranh phải có đĩa giấy đục lót sau;
  trạng thái khóa/mở/đã giải phải có tín hiệu không chỉ bằng màu.
- **Bất biến giữa hai theme:** cây semantics và layout giống hệt nhau
  giữa Sáng và Tối (test so sánh tự động).
- **Cơ học:** vùng chạm và khoảng cách theo thresholds.yaml; kiểm các
  bề rộng 320 / 390 / 834 / 1112 dp; chữ 200% ở 320 dp với font thật
  (Fraunces cho tiêu đề, Atkinson Hyperlegible cho thân); nhãn TalkBack
  đầy đủ cho mảnh, ô, hành động chính; các flow Maestro đang khóa phải
  xanh **không sửa**.

### 5.2 Lớp chấm (cộng với mục 1–4)

- **Screenshot test:** cắt logo và tên — ảnh chụp màn hình vẫn phải nhận
  ra PaperFox nhờ chất liệu folio (dấu mộc, mép giấy, bề mặt credit,
  Kệ), không nhờ bảng màu đơn thuần.
- **Vòng cung phiên:** nhịp 1 — quay lại puzzle gần nhất tối đa 1 chạm
  từ màn hình đầu; nhịp 4 — khoảnh khắc hoàn thành gồm tranh + truyện +
  dấu mộc trong trần `ritual_max_ms`.
- **Hồ sơ lý do 5 trường** (quyết định / lý do / nguyên tắc tâm lý /
  nhịp phiên / phương án đã loại) bắt buộc trong contract của mỗi bước UI.

### 5.3 Cổng máy thật (chặn khóa hex và phát hành lên track; không chặn merge từng lát)

- Theme Tối: quy trình phòng tối (< 20 lux đo được, thích nghi 5 phút,
  tắt Night Light / Extra dim, hai mức sáng màn hình, kịch bản cố định).
  Tiền điều kiện CI: nền Tối có L ≤ `dark_bg_luminance_max`, không
  `#FFFFFF` cho chữ hay mảng lớn, không chớp sáng khi chuyển trang.
- Theme Sáng: nghiệm thu phòng sáng và ngoài trời.
- PERF-03 chạy lại; PERF-04 (nghi thức hoàn thành) p90 ≤ `perf_04_p90_ms`
  ở profile mode, Impeller bật và tắt; TalkBack thủ công; meminfo PSS.
- **Phán quyết của Paul trên máy thật là cuối cùng** (ghi model máy,
  bản Android, ngày nghiệm thu khi khóa hex chính thức).

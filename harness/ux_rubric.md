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
`pass_score` giữ nguyên. Cách chấm của mục 5: **5.1 và 5.3 là pass/fail**
(không chấm điểm); **5.2 chấm theo thang 4/6/8/10 như mục 1–4, đạt khi
mọi mục con ≥ 8** (`pass_score` trong thresholds.yaml). Cổng UI/UX chỉ
chấm sau khi 5.1 đã pass.

### 5.1 Lớp tất định (pass/fail, không chấm điểm)

- **Token duy nhất:** một `ThemeExtension` chứa mọi màu của cả hai theme;
  đổi theme chỉ đổi màu. Cổng grep: cấm `Color(0x…)` và `Colors.` trong
  `lib/features/**` ngoài file token. **Ngoại lệ giữ nguyên văn theo
  contract:** viền Hint `#FFD600`/đen và viền chọn `#1565C0`/trắng bị
  S2-02 §8 và S3-08 §5.5 khóa nguyên văn — giữ giá trị cho tới khi Paul
  quyết khác (xem verdict `7516921097`).
- **Tương phản tính từ file token** (unit test tất định, ngưỡng trong
  thresholds.yaml): chữ thân ≥ 7,0; chữ lớn ≥ 4,5; biên thành phần UI
  chức năng (khe bàn, viền điều khiển) ≥ 3,0. Xô thơm không bao giờ là
  màu chữ trên nền sáng; chữ đè lên tranh phải có đĩa giấy đục lót sau;
  trạng thái khóa/mở/đã giải phải có tín hiệu không chỉ bằng màu.
- **Bất biến giữa hai theme:** cây semantics và layout giống hệt nhau
  giữa Sáng và Tối (test so sánh tự động).
- **Cơ học:** vùng chạm và khoảng cách theo thresholds.yaml (56 dp chỉ
  cho điều khiển, không áp cho ô bàn hay mảnh); kiểm các bề rộng
  320 / 390 / 834 / 1112 dp; cỡ chữ ở mức `text_scale_test` của
  thresholds.yaml tại 320 dp với font thật (Fraunces cho tiêu đề; **chữ
  thân theo quyết định của Paul: Atkinson Hyperlegible theo spec, hoặc
  Roboto và sửa spec**); nhãn TalkBack đầy đủ cho mảnh, ô, hành động
  chính (`talkback_labels_required`); các flow Maestro đang khóa phải
  xanh **không sửa**.

### 5.2 Lớp tâm lý và vòng cung phiên (chấm 4/6/8/10, mọi mục con ≥ 8)

**Bảy nguyên tắc tâm lý (mọi phát hiện ở lớp này phải nêu số nguyên tắc):**

- **P1 — Nơi trú ẩn:** không áp lực địa vị hay thành tích; không điểm số,
  không streak, không đếm ngược; giọng điệu nhẹ nhàng, tôn trọng.
- **P2 — Flow bất biến:** không bao giờ kẹt; tiến bộ luôn nhìn thấy được;
  độ khó khớp khả năng (3×3 / 4×4 / 6×6).
- **P3 — Danh mục cảm xúc mỗi level:** thư giãn là chính; tối đa 2 điểm
  hưng phấn cao, không kề nhau, không ở vị trí chốt; ảnh chốt là ảnh
  nghỉ; masterpiece ở vị trí 24 là khoảnh khắc đỉnh–kết.
- **P4 — Truyện:** một câu hook trước khi chơi; truyện đầy đủ là phần
  thưởng sau khi hoàn thành.
- **P5 — Minh bạch trả phí tuyệt đối:** một lần mua, không coin, không
  bất ngờ — "sự yên tĩnh vĩnh viễn".
- **P6 — Khớp kỳ vọng:** icon, listing và màn hình đầu hứa đúng điều
  game làm được.
- **P7 — Công thái học người lớn tuổi:** Sáng là mặc định, Tối là tuỳ
  chọn người chơi tự bật; tương phản và vùng chạm theo lớp cơ học.

**Vòng cung phiên (mọi cửa sổ chơi 5–30 phút phải đủ cả 4 nhịp):**

- **Nhịp 1 (0–30 giây):** vào không ma sát; quay lại puzzle gần nhất
  tối đa 1 chạm từ màn hình đầu.
- **Nhịp 2 (phút 0–5):** hạ nhịp — hình ảnh êm, đặt được mảnh đầu tiên
  trong phút đầu.
- **Nhịp 3 (phút 5–10):** một đỉnh nhỏ trọn vẹn — ít nhất một lần hoàn
  thành trong phiên (3×3 phiên ngắn, 4×4 chuẩn, 6×6 dài).
- **Nhịp 4 (kết phiên trên khoảnh khắc hoàn thành):** tranh trọn vẹn +
  truyện + dấu mộc trong trần `ritual_max_ms`. Bất biến của nghi thức:
  chạm để bỏ qua; `disableAnimations` hoặc TalkBack đang bật thì hiện
  ngay trạng thái cuối; node "Completed" và "Play again" có mặt từ
  khung đầu; thang hạ cấp: lật trang → cross-fade → chỉ dấu mộc.

**Mục con chấm điểm (mỗi mục con chấm riêng theo thang 4/6/8/10, đạt
khi ≥ 8):**

- (a) Screenshot test — cắt logo và tên, ảnh chụp vẫn nhận ra PaperFox
  nhờ chất liệu folio (dấu mộc, mép giấy, bề mặt credit, Kệ), không
  nhờ bảng màu đơn thuần. 4 = không nhận ra; 6 = nhận ra chỉ khi có
  thêm màu; 8 = nhận ra nhờ chất liệu ở bề rộng điện thoại; 10 = nhận
  ra ở mọi bề rộng của cổng.
- (b) Vòng cung phiên đủ 4 nhịp như trên. 4 = thiếu từ 2 nhịp; 6 =
  thiếu 1 nhịp; 8 = đủ 4 nhịp trong cửa sổ 5–30 phút; 10 = đủ 4 nhịp
  và có bằng chứng trên máy thật.
- (c) Hồ sơ lý do 5 trường (quyết định / lý do / nguyên tắc tâm lý theo
  số / nhịp phiên / phương án đã loại) có mặt và nhất quán trong
  contract của bước. 4 = thiếu hồ sơ; 6 = có nhưng thiếu trường; 8 =
  đủ 5 trường và nhất quán; 10 = đủ, và phương án đã loại có lý do
  kiểm chứng được.
- (d) Tuân thủ P1–P7: **4 = vi phạm P1 hoặc P5** (hai nguyên tắc không
  thương lượng); 6 = vi phạm một nguyên tắc khác (P2/P3/P4/P6/P7);
  8 = không vi phạm nguyên tắc nào; 10 = không vi phạm và hồ sơ lý do
  đối chiếu từng nguyên tắc cho các màn chính. Mọi phát hiện ở lớp này
  phải nêu số nguyên tắc.

### 5.3 Cổng máy thật (pass/fail; chặn khóa hex và phát hành lên track; không chặn merge từng lát)

- Theme Tối: quy trình phòng tối — phòng < 20 lux (đo bằng lux kế hoặc
  máy thứ hai), thích nghi 5 phút, tắt Night Light và Extra dim; hai
  mức sáng màn hình (tự động và 30%); kịch bản cố định: khởi động nguội,
  chơi 6×6 trong 2 phút, giải 3×3 qua nghi thức hoàn thành, mở store,
  đổi theme, đưa app xuống nền rồi mở lại. Tiền điều kiện CI: nền Tối
  có L ≤ `dark_bg_luminance_max`, không `#FFFFFF` cho chữ hay mảng
  lớn, không chớp sáng khi chuyển trang.
- Theme Sáng: nghiệm thu phòng sáng và ngoài trời.
- PERF-03 chạy lại; PERF-04 (nghi thức hoàn thành) p90 ≤ `perf_04_p90_ms`
  ở profile mode — luật cổng phương án A (đề xuất Opus, comment `7611246740`;
  Paul quyết 11/12/2026, contract UI-3 §0.8): cổng tính ở renderer mặc định
  (Impeller bật) bằng trung vị của 5 lượt xác nhận mới, cùng commit, cùng
  phiên, lấy 5 lượt hợp lệ đầu tiên, trung vị tính riêng cho build p90 và
  rasterizer p90; ít nhất một lượt Impeller tắt vẫn đo, ghi số và phân pha
  nhưng không chặn cổng; nghỉ ≥ 3 phút giữa mọi lượt, ghi nhiệt độ pin từng
  lượt; TalkBack thủ công; meminfo PSS.
- **Phán quyết của Paul trên máy thật là cuối cùng** (ghi model máy,
  bản Android, ngày nghiệm thu khi khóa hex chính thức).

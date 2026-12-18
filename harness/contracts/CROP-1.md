# Contract CROP-1 — Crop focal chọn lọc cho tranh jigsaw bị méo vuông/bé quá, vẫn đủ chủ thể

**Trạng thái: PHẠM VI ĐÃ KHÉP THEO PHÁN QUYẾT PAUL 18/12 (§0) — ĐÃ ÁP OPUS CHỈNH 5 (`7831574630`) + PAUL XÁC NHẬN §0/CÁCH (i) 16:49 + DUYỆT BẢNG FOCAL 16:59 + GIỮ ĐÚNG 9/16/36 MẢNH CHO NHÓM 34 LÚC 17:12 — PAUL XÁC NHẬN LẠI TRONG CHAT 17:58 (§0 câu 11) — ĐÃ ÁP CHỈNH 8 (`7832926778`) VÀ CHỈNH 4 VÒNG SOÁT `180e67bd`, CHỜ OPUS OK TRÊN HEAD MỚI; CÂU (2) THEO HASH BẢNG CHỜ PR MANG BẢNG (§7 mục 2). Theo phán quyết của Paul 16:18 (§0 câu 7, thay câu 6): cả 125 tranh không còn tranh nào méo — bảng rà 91 crop focal đủ chủ thể / 34 original tỉ lệ thật đã được Paul duyệt (§0 câu 9).** Chưa Opus OK thì không viết PR test, không sửa code/test đã khoá, không khoá dữ liệu focal/manifest.

Main nền kiểm trên remote 18/12/2026: `118761602a0b8530fb74799704b7ecc3ca9e4a06`. Hồ sơ đo: `crop-1-2026-12-18/REPORT.md` + contact sheet `worst18-full-vs-centercrop.png` (phòng build, 18/12/2026).

## §0 — Nguyên văn Paul (mười một câu; câu 7 thay thế câu 6; câu 8 xác nhận §0 + chọn cách (i); câu 9 duyệt bảng focal; câu 10 giữ đúng số mảnh nhóm 34; câu 11 xác nhận lại các quyết định CROP-1)

Sau mock tranh méo (gốc / giãn vuông / crop), 18/12/2026 AEDT, Paul nói:

1. 15:29 — **"Crop nhé"**
2. 15:31 — **"Crop focal theo chủ thể"**
3. Câu bổ sung cùng lúc 15:31 — **"Crop tranh nào bị vuông hoặc bé quá thôi , vẫn phải đủ chủ thể"**
4. 15:57, sau khi xem bảng 21 tranh crop vuông không đủ chủ thể — **"Vậy mấy tấm này cứ để original đi"**
5. 15:57, xác nhận khi được hỏi original tỉ lệ thật hay để nguyên méo vuông — **"Original tỉ lệ thật, không méo"**
6. 16:15 — **"52 tranh còn lại để nguyên"** — ĐÃ BỊ THAY THẾ bởi câu 7, không còn hiệu lực.
7. 16:18, sau khi nhìn mock 6 tranh méo nhất của nhóm 52 — **"52 tranh còn lại: crop focal nếu đủ chủ thể, không đủ thì original tỉ lệ thật"**
8. 16:49, sau verdict Opus CHỈNH 5 (`7831574630`) — **"Anh xác nhận §0 CROP-1, làm 91 tranh crop trước, 34 tranh tỉ lệ thật gộp PLAY-1"** — tức Paul xác nhận §0 và chọn **cách (i)** ở §2.4 mục 4, chấp nhận ngoại lệ tạm: 34 tranh giữ `full` tới PR thi công nhóm 34 gộp PLAY-1.
9. 16:59, sau khi xem trang tiêu biểu của bảng focal — **"Anh duyệt bảng focal CROP-1"** (đã ghi issue #2 comment `7831814323`).
10. 17:12, sau mock nhóm 34 với ô gần vuông nhưng số mảnh lệch đích (ví dụ Westminster 10 thay 9, Peaceable Kingdom 35 thay 36), khi được hỏi duyệt mock đó hay giữ đúng số mảnh — **"Giữ đúng 9/16/36 mảnh cho nhóm 34"**. Nghĩa thi công ở §2.4.2: lưới vẫn 3×3 / 4×4 / 6×6 trên bàn chữ nhật đúng tỉ lệ thật, nên ô/mảnh là chữ nhật ở tranh không vuông; luật cols/rows ô-gần-vuông lệch số mảnh trước đó không còn hiệu lực.
11. 17:58 18/12/2026, trong chat điều phối — **"Anh xác nhận các quyết định CROP-1: làm 91 crop trước, duyệt bảng focal, giữ 9/16/36"** — xác nhận của chính Paul cho nội dung câu (1) Opus yêu cầu ở CHỈNH 8 (§0 câu 8–10); Paul nói trong chat điều phối, không phải bài Paul tự đăng trên GitHub (lệch kênh so với verdict, kê khai ở §8 mục 6). Câu (2) xác nhận bảng focal theo hash vẫn chờ PR mang bảng.

Câu 4, 5 và 7 khép phạm vi: **cả 125 tranh không còn tranh nào méo** — crop focal nếu đủ chủ thể, không đủ thì original tỉ lệ thật. Câu 7 thay thế (supersede) câu 6. Bảng rà của phòng theo tiêu chí cứng cho **91 crop focal / 34 original** (nhóm >20%: 52/21; nhóm ≤20% rà thêm: 39/13) — bảng này đã được Paul duyệt ở câu 9. Số mảnh nhóm 34 đã chốt ở câu 10; cỡ bàn/layout cụ thể của nhóm 34 thuộc PR thi công gộp PLAY-1. Mười một câu trên do phòng thuật lại nguyên văn từ chat; câu 8 và câu 11 (17:58 18/12/2026) là lời xác nhận của chính Paul trong chat điều phối sau khi Opus yêu cầu. Opus ở CHỈNH 8 yêu cầu Paul tự đăng câu (1) trên GitHub; trạng thái thật là Paul đã xác nhận bằng lời của mình trong chat điều phối, chưa tự đăng trên GitHub — lệch kênh này kê khai ở §8 mục 6, không tự đăng thay Paul và không coi bản thuật lại này là khoá duyệt code-owner. Câu (2) theo hash bảng focal vẫn chờ PR mang bảng.

## §1 — Hiện trạng đo được (main 11876160 + REPORT 18/12)

- Bàn jigsaw luôn vuông. `JigsawBoardPainter._srcDst` (`lib/features/jigsaw_play/jigsaw_board_painter.dart:419-449`) ánh xạ **toàn ảnh** vào bàn vuông: `cellW = img.width/gridSize`, `cellH = img.height/gridSize`, clamp vào toàn ảnh. Đây là đường vẽ mảnh duy nhất cho bàn, khay và mảnh đang kéo. Hệ quả đo trên 125 `play.webp` thật: 121/125 tranh méo, trung vị giãn dọc 26%, cực trị 142%; 114 ngang / 11 dọc.
- Preview (`jigsaw_play_screen.dart:931`) là `Image(fit: BoxFit.fill)` trên đúng `layout.boardRect` — méo cùng kiểu với bàn.
- Đường focal đã có sẵn một nửa: manifest `focal: [x,y]`, mỗi trục [-1,1] (`content_pipeline/manifest.schema.json:29`) → `PuzzleAsset.focalX/focalY`, vắng mặt = (0,0), ngoài khoảng bị clamp lúc load, sai hình dạng ném `FormatException` (`lib/services/asset_loader.dart:53-61,223-247`). Thumbnail/kệ đã cover-crop theo focal (UI-5 §2.8). `JigsawPlayScreen` đã cầm `widget.asset` nhưng chưa truyền focal vào painter/preview.
- Focal hiện có **chưa đủ cho crop vuông**: chỉ 15/125 tranh có focal, 9 tranh khác 0, biên độ nhỏ (±0,25, tuyển cho thumbnail 16:10). 64/73 tranh mất >20% diện tích khi crop vuông chưa có focal.
- Mất diện tích nếu crop vuông (số đo, không phải quyết định crop): trung vị 22,7%, trung bình 23,8%; >20%: 73 tranh; >30%: 29; >40%: 7; >50%: 3 (Westminster 59%, Niagara masterpiece 54%, Horse Fair 52%); chỉ 5 tranh mất ≤10%. Cạnh ngắn `play.webp` 660–1551px.
- Center crop trần hỏng thấy rõ (bằng chứng mắt trong REPORT): Ruins of the Parthenon (landmarks_1_20, đền ở mép trái — center crop mất chủ thể), Eiffel Tower (landmarks_1_06, cắt nửa tháp), London/Westminster (landmarks_1_08), Noah's Ark (a1p23, cắt đầu tàu), Stage Fort (landscapes_1_14). Đây là bằng chứng phòng dùng khi đề xuất focal theo chủ thể thay center crop trần.
- Completion / Words / ModeSelect dùng `BoxFit.contain` toàn tranh. Save/lưới/RAMP-1/khay/hint/snap không phụ thuộc vùng ảnh nguồn.

## §2 — Hành vi sau bước

### 2.1 Phân loại đã khép theo phán quyết Paul (§0)

Cho mỗi tranh, từ kích thước `play.webp` thật (w,h): `r = max(w,h)/min(w,h)`; % diện tích mất nếu crop vuông = `1 − 1/r`. Ngưỡng rà mất **>20%** (`r > 1,25`) cho 73 tranh; phạm vi thi công đã khép theo §0 câu 1–5 và 7 (câu 7 thay câu 6); bảng rà đề xuất:

- **91 tranh `focal_crop` (đề xuất)**: crop focal vuông chứa đủ chủ thể chính theo §2.3 (52 nhóm mất >20% + 39 nhóm ≤20%, gồm 22 bản in Cellarius mà lòng in nhỏ hơn khung vuông nhờ lề giấy, 5 bản đồ, 12 tranh khác).
- **34 tranh `original_ratio` (đề xuất)**: crop vuông không đủ chủ thể (21 + 13); original tỉ lệ thật, không méo (§2.4).
- **Đích cuối: không tranh launch nào `full` méo**: `full` chỉ còn là mặc định tương thích cho manifest cũ/tranh chưa rà ngoài 125 tranh launch. Thời điểm 34 tranh `original_ratio` hết méo theo phán §2.4 mục 4.

Runtime không tự suy lớp từ ngưỡng: lớp từng tranh ghi tường minh vào manifest (§2.6) sau cổng bảng §2.5. Mỗi tranh đúng một lớp `full` / `focal_crop` / `original_ratio`; bảng đủ 125 tranh.

### 2.2 Hình vuông crop và ánh xạ

Chỉ áp cho tranh `focal_crop`:

1. Cạnh crop `c = min(w,h)` của ảnh đã giải mã. Vị trí theo ngữ nghĩa `Alignment` hiện có: `left = (1+focalX)/2 × (w−c)`, `top = (1+focalY)/2 × (h−c)`, với focal đã clamp [-1,1] ở loader. Tranh ngang chỉ `left` di chuyển được; tranh dọc chỉ `top`.
2. `JigsawBoardPainter` nhận thêm framing + `focalX/focalY`, mặc định `full`/(0,0) để mọi bề mặt và test cũ không đổi hành vi khi không truyền. `shouldRepaint` phải gồm các trường mới.
3. `_srcDst` tính trên **hình chữ nhật nguồn S**: S = toàn ảnh nếu `full`, S = hình vuông crop nếu `focal_crop`. `cellW = S.width/gridSize`, `cellH = S.height/gridSize`; src cộng offset `S.left/S.top`, tab depth giữ nguyên công thức, clamp vào **S** (không phải toàn ảnh); dst suy lại từ src đã clamp **trừ offset của S trước khi chia cellW/cellH**, để tranh liên tục qua tab và không lệch đúng bằng offset crop. Mảnh biên không bao giờ lộ vùng ngoài S.
4. Preview khớp bàn theo lớp: `focal_crop` → `BoxFit.cover` + `Alignment(focalX, focalY)` trên đúng `boardRect`; `full` → giữ nguyên `BoxFit.fill` hiện tại. Độ mờ 0,7 và hình học overlay không đổi.
5. Crop lúc chạy, không cắt file asset, không mất dữ liệu gốc, đảo ngược được bằng dữ liệu manifest.

### 2.3 Tiêu chí đề xuất cho "đủ chủ thể" (phòng đề xuất, Paul phán trên bảng)

1. Bảng §2.5 nêu tên **chủ thể chính** của từng ứng viên và hộp bao chủ thể (bbox) theo toạ độ chuẩn hoá [0,1] của toàn tranh. Tranh nhiều chủ thể ngang hàng, bản đồ, panorama hay bố cục mà chính bố cục là nội dung: bbox là hộp bao của toàn bộ phần mang nghĩa đó, không được thu hẹp bbox để "cho vừa" hình vuông.
2. `focal_crop` chỉ hợp lệ khi tồn tại hình vuông cạnh `c` **chứa 100% bbox chủ thể chính** — không cắt qua chủ thể, không mất đầu/đuôi/tháp/tàu/nhân vật chính. Phần nền/phụ bị mất phải kê trong bảng (mất gì, ở mép nào).
3. Trong các vị trí crop chứa đủ bbox, chọn vị trí đưa tâm bbox gần tâm khung nhất (clamp trong khoảng hợp lệ); focal ghi vào bảng suy từ vị trí đó theo công thức §2.2.1, không gán cảm tính rồi mới kiểm.
4. Chủ thể vốn chạm mép tranh gốc thì được chạm mép crop ở phía đó; ngoài trường hợp này, crop cắt sát chủ thể tới mức nhìn như lỗi là điểm Paul phán trên contact sheet, không tự coi là đạt chỉ vì bbox vừa khít.

### 2.4 Nhóm 34 tranh — original tỉ lệ thật (Paul chốt hướng; hình học dưới đây là đề xuất phòng)

Paul: "Vậy mấy tấm này cứ để original đi" + "Original tỉ lệ thật, không méo" (§0). Nghĩa thi công: toàn tranh hiện trên bàn đúng tỉ lệ w/h của `play.webp`, không crop, không giãn, không thay tranh. Danh sách 21 theo bảng rà: a1p2, a1p10, a1p12, a1p13, a1p15, a1p17, a1p23, a1p24, landmarks_1_01, landmarks_1_08, landmarks_1_23, landmarks_1_24, maps_1_02, maps_1_05, maps_1_08, maps_1_12, maps_1_18, maps_1_19, maps_1_21, maps_1_25, space_1_11 (tỉ lệ w/h 0,77–2,42). Nhóm ≤20% rà thêm 13: a1p8, landmarks_1_21, maps_1_01, maps_1_03, maps_1_09, maps_1_10, maps_1_14, maps_1_16, maps_1_17, maps_1_20, maps_1_22, maps_1_23, maps_1_24 — đa số bản đồ lòng in vượt khung vuông (đo bbox mực in, không ước mắt); ca biên maps_1_20 vượt 26px. Tổng nhóm original 34, đa số bản đồ/bản in.

**Phương án đề xuất: bàn chữ nhật theo tỉ lệ + lưới cột×hàng, KHÔNG letterbox mảnh trống.** Letterbox trong bàn vuông bị bác ở mức đề xuất vì mảnh viền gần đơn sắc và tranh bé lại (panorama 2,42 trong ô vuông 352dp chỉ cao ~145dp). Cụ thể:

1. **Lớp runtime mới `original_ratio`** trong `jigsaw_framing` (§2.6). Nguồn S = toàn ảnh; bàn là hình chữ nhật lớn nhất đúng tỉ lệ w/h trong **vùng bàn được cấp lại** (định nghĩa bằng số đo ở PR nhóm 34, §7 mục 6(a)), căn giữa vùng đó. Preview `BoxFit.fill` trên đúng bàn chữ nhật (bàn đã đúng tỉ lệ w/h nên không méo); test pixel so preview với bàn.
2. **Lưới giữ nguyên một `gridSize`, đúng 9/16/36 mảnh (Paul chốt §0 câu 10):** với **mọi** cỡ g mà ModeSelect cho chọn (`GameConfig.gridSizes`, hiện 3/4/6), lưới là đúng **g×g** (3×3=9, 4×4=16, 6×6=36), cỡ mặc định vẫn theo RAMP-1 theo vị trí (1–8 → 3, 9–17 → 4, từ 18 → 6, nên masterpiece vị trí 24 → 6). Bàn là chữ nhật đúng tỉ lệ w/h (§2.4.1) nên mỗi ô có cùng tỉ lệ w/h với toàn tranh — ô/mảnh chữ nhật rõ ở tranh lệch vuông (cực trị nhóm 34: tỉ lệ ô 2,42 ở Westminster, 0,77 ở tranh dọc nhất). Đây là hệ quả tất yếu của phán quyết câu 10; mock Paul đã xem là mock ô-gần-vuông bị bác, nên PR thi công nhóm 34 phải trình mock ô chữ nhật ca cực trị cho Paul thấy trước khi khoá layout. Luật cols/rows ô-gần-vuông, ràng buộc tăng ngặt và bảng cols×rows của bản trước **không còn hiệu lực**, không thi công. Nhãn số mảnh ở ModeSelect/UI giữ 9/16/36 như hiện tại, đúng số mảnh thật. Engine không cần tách `cols`/`rows` cho bước này; phần đổi của nhóm 34 là hình học bàn/khay/mảnh kéo theo ô chữ nhật, gộp PLAY-1 theo cách (i). Cổng chơi được vẫn giữ: PR thi công nhóm 34 phải đo A23 dọc/ngang ca cực trị 2,42/0,77 (ô bàn, vùng chạm khay, mảnh kéo) — mảnh quá mỏng/không chạm được thì dừng báo Paul/Opus, không tự đổi số mảnh.
3. **Save:** số mảnh và chỉ số mảnh không đổi (§2.4.2), nên ván dở cũ của 34 tranh **không mặc nhiên bị bỏ**. PR thi công nhóm 34 phải đối chiếu schema save thật và chứng minh bằng test một trong hai: (a) save chỉ mang chỉ số/trạng thái theo g nên mở lại nguyên vẹn trên bàn chữ nhật, giữ ván dở + tiến độ; hoặc (b) có trường hình học thật sự không tương thích — khi đó kê khai trường đó, xin Opus phân xử và trình Paul trước khi bỏ bất kỳ ván dở nào. Không vẽ sai lặng lẽ, không mất tranh đã hoàn thành/best trong mọi trường hợp. Tranh `focal_crop`/`full` giữ save nguyên vẹn như §2.7.
4. **Thứ tự với PLAY-1 — điểm Paul phán (repo chưa có contract PLAY-1):** hình học nhóm 34 (bàn chữ nhật, ô chữ nhật, layout, khay; save theo mục 3) chạm layout/khay, là việc riêng. Paul chọn một trong ba cách: (i) CROP-1 ship 91 tranh `focal_crop` trước; 34 tranh giữ `full` (vẫn méo như hôm nay) tới PR thi công nhóm 34 (gộp PLAY-1). Đây là ngoại lệ tạm với §0 "không còn tranh nào méo", chỉ hợp lệ khi chính Paul chấp nhận. (ii) CROP-1 thi công luôn nhóm 34 độc lập: vùng bàn hiện tại nới theo trục còn trống, khay cuộn hiện tại giữ nguyên, và cổng đo phải chứng minh ô bàn + vùng chạm khay chơi được ở A23 dọc/ngang cho ca cực trị 2,42/0,77 — không đạt thì dừng, không ship bàn bé. (iii) Chưa phát hành CROP-1 tới khi nhóm 34 xong cùng PLAY-1. Với mọi cách: manifest chỉ ghi `original_ratio` trong PR mà runtime đã vẽ được lớp đó; không có giai đoạn nào manifest mang `original_ratio` khi app chưa hiểu lớp này. Khuyến nghị kỹ thuật của Opus: (i) — 91 tranh hết méo sớm nhất, engine/save/layout chỉ đổi một lần.
   **Đã phán: Paul chọn cách (i)** (§0 câu 8, 16:49 18/12: "Anh xác nhận §0 CROP-1, làm 91 tranh crop trước, 34 tranh tỉ lệ thật gộp PLAY-1").
5. **Khay/mảnh kéo/hint/snap:** mảnh mang đúng tỉ lệ ô chữ nhật g×g của tranh (không ép vuông trong khay); đích snap theo tâm ô chữ nhật; tab depth theo cạnh ô tương ứng từng trục. Completion/Words/thumbnail không đổi (vốn toàn tranh/focal riêng).

Hệ quả nói thẳng: đây không còn là sửa một đường vẽ — chạm painter, layout, khay và golden jigsaw của nhóm 34 (engine lưới/số mảnh/nhãn giữ nguyên theo §0 câu 10; save theo §2.4.3). Vì vậy Paul đã chọn gộp PLAY-1 theo cách (i) (§0 câu 8): phần 91 tranh đi theo §7 mục 1–5, nhóm 34 đi ở PR riêng theo §7 mục 6.

### 2.5 Cổng bảng focal — đề xuất phòng: Paul phán/duyệt trước khi khoá

1. Bảng trình Paul đủ 125 dòng, trong đó cả 125 tranh có rà focal/chủ thể chi tiết (73 nhóm mất >20% + 52 nhóm ≤20% rà theo §0 câu 7): id, tiêu đề, w×h, `r`, % diện tích mất nếu crop, % méo nếu để nguyên, lớp đề xuất, chủ thể chính, bbox, focal đề xuất, hình vuông crop, % chủ thể giữ lại, phần phụ bị mất, thumbnail trước/sau nếu focal đổi, cột phán của Paul.
2. Kèm contact sheet trước/sau đọc được bằng mắt (gốc có vẽ khung crop + kết quả vuông), chia đợt theo mức rủi ro: ngoại lệ và mất >30% trước, còn lại sau. Paul duyệt/sửa/bác từng tranh; sửa focal của Paul thắng đề xuất của phòng, nhưng nếu focal đã sửa không còn chứa đủ bbox thì tranh quay lại §2.4, không khoá lặng.
3. Focal dùng chung với thumbnail/kệ: focal cực trị cho crop vuông sẽ đổi crop thumbnail cùng hướng. Mọi tranh đổi focal phải có thumbnail trước/sau trong bảng để Paul thấy cả hai hệ quả trong một lần duyệt; không tách focal jigsaw/thumbnail trong bước này trừ khi bảng cho thấy xung đột thật và Opus/Paul phán erratum.
4. Bảng đã duyệt là nguồn sự thật của dữ liệu: bản sao bảng chốt vào repo cùng PR dữ liệu/test (đường dẫn do Opus soát ghim), test dữ liệu đối chiếu manifest với bảng đó. Không khoá manifest từ bảng chưa duyệt.

### 2.6 Dữ liệu manifest

- Trường tuỳ chọn mới `jigsaw_framing`, vắng mặt = `full` (manifest cũ và tranh chưa rà không đổi hành vi). Tập giá trị hợp lệ ghim theo giai đoạn:
  - PR 91 tranh (§7 mục 3–4): chỉ `"full" | "focal_crop"`. Giá trị `"original_ratio"` là giá trị dành sẵn. Ở giai đoạn này, schema/validator bác nó và loader ném `FormatException`, y như giá trị lạ.
  - PR nhóm 34 (§7 mục 6): mở `"original_ratio"` trong cùng PR với runtime vẽ được nó. Schema, validator, loader và test nhận/bác đổi cùng lúc, không PR nào mở trước.
- Áp cho mọi giai đoạn: sự hiện diện của `focal` **không** được dùng làm cờ crop, vì focal còn phục vụ thumbnail. Giá trị lạ (ngoài tập hợp lệ của giai đoạn đang áp) hoặc sai kiểu: validator bác, loader ném `FormatException` theo lệ `_focalField`.
- `exception` trong hồ sơ rà = 34 tranh nhóm §2.4. Ở PR dữ liệu 91 tranh, 34 tranh này giữ `full` (vắng trường hoặc `"full"`), không mang `original_ratio` và không mang `focal_crop`. Chỉ PR nhóm 34 (§7 mục 6) đổi chúng sang `original_ratio`, kê khai từng tranh. Không ghi chữ `exception` vào manifest.
- Cập nhật đồng bộ: `content_pipeline/manifest.schema.json` (schema đang `additionalProperties: false`), validator/test pipeline nếu chạm, `lib/services/asset_loader.dart`, `content/manifest.json` chỉ ở PR dữ liệu sau cổng §2.5. Không đổi trường nội dung/quyền/nguồn nào khác; diff manifest phải kê khai được từng tranh đổi `jigsaw_framing`/`focal`.

### 2.7 Không đổi

Với tranh `full`/`focal_crop`: lưới/số mảnh/RAMP-1, save và ván dở (mở lại nguyên vẹn, chỉ hình trong mảnh đổi với `focal_crop`), hình học bàn/khay LAND-1. Nhóm `original_ratio` đổi đúng phần §2.4 kê (bàn chữ nhật/ô chữ nhật; lưới g×g, số mảnh và nhãn giữ nguyên; save theo §2.4.3). Thứ tự khay theo luật hiện hành, hint, snap, dáng mảnh S3-08, Completion + Words + ModeSelect contain toàn tranh (hoàn thành vẫn là phần thưởng thấy toàn tranh + truyện), logic thumbnail/kệ ngoài hệ quả focal đã kê ở §2.5.3, file asset ảnh, analytics, quyền Android. Quan sát asset riêng: maps_1_04 play.webp còn thanh màu hiệu chuẩn mép dưới — xử lý asset riêng, ngoài contract này. Không thêm nhãn "detail crop" hay chữ UI mới trừ khi Paul yêu cầu riêng.

## §3 — Ngoài phạm vi

Giữ tỉ lệ/lưới theo tỉ lệ cho **mọi** tranh (chỉ nhóm 34 §2.4); PLAY-1 (thứ tự với nhóm 34 theo phán §2.4 mục 4); đổi tỉ lệ thumbnail; thay tranh; Words; tách focal jigsaw/thumbnail khi chưa có xung đột đo được; iOS.

## §4 — Test viết trước (đỏ theo thiết kế, đo kết quả nhìn thấy)

File test riêng (vd `test/features/jigsaw_play/jigsaw_crop_test.dart` + test dữ liệu riêng) để không sửa test đã khoá ngoài phần kê khai:

1. **CROP-T1-01 pixel/không méo:** ảnh kiểm soát có dấu mốc màu ở góc/mép, tranh ngang tỉ lệ ~2,42 và dọc ~0,60 — mảnh góc chứa đúng vùng crop, không chứa vùng bị cắt; tỉ lệ src mỗi ô vuông (không giãn), đo trên pixel render thật chứ không chỉ assert tham số painter.
2. **CROP-T1-02 preview = bàn:** so pixel preview với hình vuông crop kỳ vọng ở focal lệch (-1,0), (1,0) và center; tranh `full` preview/bàn vẫn toàn ảnh như cũ.
3. **CROP-T1-03 focal biên:** x=-1 lấy mép trái, x=1 mép phải, y tương tự cho tranh dọc, vắng focal = giữa, focal ngoài [-1,1] bị clamp ở loader; `full` bỏ qua focal cho bàn/preview dù focal khác 0 (bắt rò cờ crop).
4. **CROP-T1-04 tab/biên:** tranh liên tục qua biên mảnh và qua tab trong crop; mảnh biên không lộ pixel ngoài S; offset crop khác 0 không làm lệch dst (ca bắt lỗi quên trừ `S.left/S.top`).
5. **CROP-T1-05 save cũ:** ván dở tạo trước crop mở lại: mảnh đã đặt/vị trí khay/đồng hồ/tiến độ nguyên vẹn, chơi tiếp và đặt mảnh được.
6. **CROP-T1-06 dữ liệu:** manifest khớp bảng Paul đã duyệt từng tranh (lớp + focal); mọi `focal_crop` chứa 100% bbox trong bảng theo công thức §2.2.1. Phép kiểm tính bằng chính giá trị `focal` đã ghi trong manifest, không dùng focal chưa làm tròn của bảng, với sai số ≤1px mỗi cạnh ở pixel ảnh gốc. Tập tranh mang `focal_crop` trong manifest bằng đúng tập 91 tranh lớp `focal_crop` của bảng (không thiếu, không thừa). Đối chiếu bảng cho 34 tranh nhóm §2.4: không tranh nào mang `focal_crop` hay `original_ratio`; mỗi tranh vắng `jigsaw_framing` hoặc mang `"full"`; bàn, preview, lưới g×g và số mảnh của chúng y như main `11876160`. `jigsaw_framing` lạ và `"original_ratio"` (giá trị dành sẵn, §2.6) bị bác ở validator và loader. Bàn chữ nhật, ô chữ nhật, 9/16/36 mảnh trên bàn chữ nhật và save nhóm 34 không thuộc test của bước này mà ghim ở §7 mục 6.
7. **CROP-T1-07 bề mặt:** light và dark, dọc/ngang, phone/tablet — hình học bàn không đổi, chủ thể trong khung ở ca mẫu; nói rõ bề mặt nào render thật, bề mặt nào audit. Golden jigsaw sinh lại theo lệ và kê khai từng file; golden kệ chỉ đổi ở tranh focal đổi và kê khai từng file — diff golden ngoài kê khai là lỗi phạm vi.
8. **Mutant bắt buộc trước khi nộp (§12.2):** bỏ crop (toàn ảnh) đỏ; center thay focal đỏ ở ca focal lệch; preview `fill` cho tranh crop đỏ; clamp vào toàn ảnh thay vì S đỏ; quên trừ offset S ở dst đỏ; crop cả tranh `full` đỏ; gán `focal_crop` cho một tranh nhóm 34 (lệch bảng) đỏ ở CROP-T1-06; đưa một tranh trong tập 91 về `full` đỏ ở CROP-T1-06; schema/loader chấp nhận `"original_ratio"` ở bước này đỏ. Mutant xanh = test rỗng, chưa được nộp.

**Sửa-khoá có kiểm soát (kê khai trước):** `content_pipeline/tests/test_validate_manifest.py` ca `test_ui5_t2_02_shipped_manifest_focal_set` đang ghim tập tranh có `focal` đúng bằng `FRONT_15` (15 tranh mặt tiền). Bước này thêm focal cho tranh khác, nên trong PR test chỉ thay phép so `focal_ids == FRONT_15` bằng so với tập tranh có `focal` trong bảng đã duyệt (§6); giữ nguyên tên ca và mọi assert khác, khoá lại hash theo lệ. Pytest này chạy trong cổng UI-5 và job Content pipeline, nên không kê khai thì CI đỏ.

Nếu một test cũ đã khoá đỏ ngoài dự kiến trên, dừng xin Opus phân xử, không tự sửa-khoá.

## §5 — Nghiệm thu

- Phần 91 tranh (nghiệm thu của bước này), §6.1 giả lập/render + §6.2 A23 thật:
  - Ca crop: Parthenon, Eiffel, một tranh dọc, một tranh nhóm ≤20% crop (Cellarius), và một tranh `focal_crop` có focal lệch xa tâm (phòng chọn từ bảng đã duyệt, ghi id trong báo cáo nghiệm thu). Yêu cầu: chủ thể đủ trong khung, preview khớp bàn, đặt mảnh bình thường, ván dở cũ mở lại được, cả light và dark, dọc và ngang.
  - Ca đối chứng không crop: Niagara `landmarks_1_24` (nhóm original, không phải ca crop) và một tranh nhóm 34. Yêu cầu: bàn, preview, số mảnh và ván dở y như main.
  - Mắt Paul là phán cuối; dữ liệu/tiến độ A23 giữ nguyên nếu sideload.
- Nhóm 34 không thuộc nghiệm thu bước này. Bản đồ original và ca cực trị (Westminster 2,42, Masterpiece Niagara 2,15, một bản đồ, tranh dọc 0,77) nghiệm thu ở PR nhóm 34 theo §7 mục 6. Step 9 của CROP-1 đóng được mà không cần phần này.
- Cạnh ngắn nhỏ nhất 660px: kiểm độ nét crop trên tablet trong nghiệm thu, không chỉ suy từ dp.

## §6 — Phạm vi file và cổng

Dự kiến, theo từng PR ở §7. **Phần 91 tranh `focal_crop`:** `lib/features/jigsaw_play/jigsaw_board_painter.dart`, `lib/features/jigsaw_play/jigsaw_play_screen.dart` (chỉ truyền framing/focal + preview), `lib/services/asset_loader.dart`, `content_pipeline/manifest.schema.json` (+ validator/test pipeline nếu chạm thật), `content/manifest.json` (chỉ sau cổng bảng), bảng đã duyệt `content_pipeline/crop1_framing_table.json` (khoá trong `harness/tests.lock` như `content_pipeline/words_final_125.json`), test mới, sửa-khoá kê khai ở §4, golden kê khai, `harness/tests.lock`, `harness/progress.md`. **Phần hình học 34 tranh `original_ratio`** chạm thêm layout bàn/khay/mảnh kéo và các test đã khoá đi kèm (lưới g×g giữ nguyên nên `Board.square`/engine chỉ chạm nếu PR thi công chứng minh cần thật; save chỉ chạm theo §2.4.3); danh sách file + sửa-khoá của phần này ghim ở contract/erratum của PR thi công nó theo phán §2.4 mục 4, không ở đây. **Cổng SAVE-1** trong `tool/check_e_step.sh` hiện chặn mọi diff nhánh chạm `content/` và `lib/engine/`: PR dữ liệu phải kèm erratum lọc cho phép đúng `content/manifest.json` (theo mẫu ngoại lệ `.maestro/store_fake_purchase.yaml` của MENU-1), PR thi công nhóm 34 kê khai tương tự cho đúng file engine nó chạm. Không cần nhánh cổng e-step CROP-1 hay dòng ci.yml riêng: test dữ liệu CROP-T1-06, validator, pytest (đã chạy trong cổng UI-5 và job Content pipeline) và tests.lock đủ khoá. PR contract này chỉ gồm chính file contract, theo lệ PR #163/#164.

## §7 — Thứ tự và điều kiện merge

1. Contract này: Opus soát → OK trên đúng head.
2. **Cổng bảng §2.5:** phạm vi đã khép §0 câu 7 (đề xuất 91/34); Paul đã duyệt bảng focal (§0 câu 9, 16:59) và đã phán mock nhóm 34: giữ đúng 9/16/36 mảnh (§0 câu 10, 17:12), nhóm 34 gộp PLAY-1 theo cách (i). Chi tiết layout nhóm 34 ở PR thi công PLAY-1, không chặn phần 91 tranh. Cổng này chỉ khép khi có câu (2) do chính Paul tự đăng trên PR mang bảng, trỏ đúng path `content_pipeline/crop1_framing_table.json` và sha256 của bảng (§8 mục 6). §0 câu 9 và câu 11 duyệt hướng và nội dung, không thay câu (2). Chưa có câu (2) thì không khoá phần đối chiếu bảng của CROP-T1-06 cùng hai mutant lệch bảng ở §4.8, không khoá bảng vào `harness/tests.lock`, không khoá `content/manifest.json`. PR test (mục 3) được khoá trước các test không phụ thuộc bảng: CROP-T1-01…05, 07, phần bác `jigsaw_framing` lạ/`"original_ratio"` của CROP-T1-06, và mutant tương ứng. Phần phụ thuộc bảng khoá sau câu (2): trong cùng PR test nếu câu (2) đến trước khi khoá hash, hoặc ở PR test bổ sung có Opus soát. Bảng đổi sau hash đã duyệt thì Paul phải đăng lại câu (2) cho hash mới.
3. PR test viết trước/khoá hash (stub feat tối thiểu để biên dịch sạch theo §12.3, mutant §4.8) → Opus OK.
4. PR feat + dữ liệu manifest đã duyệt: suite xanh, diff test/lock chỉ phần kê khai, CI 5/5 trên đúng head, Opus OK + duyệt code-owner đủ 3 khoá → Claude merge. Đọc ngược byte thật sau mọi lần push qua connector, không pre-base64.
5. Xong bước: Step 9 + nghiệm thu §5 phần 91 tranh, mắt Paul chấp nhận trên A23. Nhóm 34 không chặn Step 9 của bước này.
6. **PR nhóm 34 (gộp PLAY-1, cách (i)).** Contract riêng hoặc phụ lục contract PLAY-1; Opus soát OK trên đúng head trước PR test. Tối thiểu phải ghim:
   (a) Ngưỡng cổng đo A23 bằng số, ghim trước khi đo:
       - cạnh ô nhỏ nhất (dp) và vùng chạm tối thiểu của mảnh (dp), theo dạng máy và hướng;
       - "vùng bàn được cấp lại" định nghĩa bằng số đo, thay tham chiếu ở §2.4 mục 1.
       Phòng đề xuất số; Paul/Opus chốt. Không chỉnh ngưỡng sau khi thấy kết quả đo.
   (b) Mock ô chữ nhật trình Paul trước thi công, tối thiểu gồm:
       - 6×6 Westminster 2,42 và 6×6 Masterpiece Niagara 2,15, cả dọc máy và ngang máy;
       - tranh dọc 0,77 và một bản đồ;
       - kèm cạnh ô (dp) tính được cho từng ca. Tham chiếu với 352dp dọc máy: Westminster 6×6 ≈24dp, Niagara 6×6 ≈27dp, 4×4 ≈36dp.
       Ca nào dưới ngưỡng (a) thì dừng, trình Paul; không tự hạ ngưỡng, không tự đổi số mảnh (§0 câu 10).
   (c) Mở enum `"original_ratio"` theo §2.6 trong cùng PR với runtime vẽ được nó. Schema, validator, loader và test nhận/bác đổi cùng lúc. Manifest đổi đúng 34 tranh từ `full` sang `original_ratio`, kê khai từng tranh.
   (d) Test và mutant nhóm 34. Test:
       - bàn đúng tỉ lệ w/h trong sai số pixel ghim bằng số;
       - toàn tranh không mất mép;
       - g=3/4/6 có đúng 9/16/36 mảnh, lưới g×g;
       - ô chữ nhật tỉ lệ đúng W/H;
       - preview `fill` khớp bàn;
       - save cũ theo §2.4.3 (mở lại nguyên vẹn nếu schema cho phép, không vẽ sai lặng lẽ, tiến độ giữ).
       Mutant: bàn vuông đỏ, ô vuông đỏ, cắt mép đỏ, save cũ mất tiến độ đỏ. Golden kê khai từng file.
   (e) Nếu chạm file engine hoặc save (`Board.square`, `fromMap`, schema DAO), PR mang kèm erratum SAVE-1 cho đúng file đó và Opus soát. Không chạm thì ghi rõ "không chạm".
   (f) Quy trình như mục 3–4: test viết trước/khoá hash → feat, CI 5/5 trên đúng head, Opus OK, đủ 3 khoá, rồi Claude merge. Step 9 của PR đó gồm nghiệm thu nhóm 34 đã tách ở §5.

## §8 — Checklist §12 đã chạy cho bản nộp này

1. Verdict đã áp:
   - CHỈNH 5 (comment `7831574630`): C2b, C2c, C3, C5a, C5b nguyên văn. C2a và C4 có điều chỉnh theo §0 câu 10. C1 không áp vì bị §0 câu 10 thay thế (§2.4 mục 2).
   - Vòng này (CHỈNH 8, comment `7832926778`): khối 1–6 và 8a/8b nguyên văn; 7d nguyên văn; 7a/7b chỉnh factual cho khớp trạng thái thật (§0 nay mười một câu sau câu 11 của Paul 17:58, và 7c không áp nguyên văn); 7c viết theo sự thật ở mục 6 dưới đây, lệch verdict được kê khai tường minh. Ghi chú không chặn chưa áp.
   - Vòng soát head `180e67bd` (comment `7833065466`): CHỈNH 1–4 nguyên văn.
2. Mutant ghim ở §4.8 cho PR test, gồm ca dữ liệu nhóm 34 (khối 4).
3. Stub feat ghim ở §7.3.
4. Từng chuỗi Cũ của CHỈNH 8 đã được kiểm trên file thật trước khi thay: mỗi chuỗi xuất hiện đúng 1 lần; các khối nêu trên thay nguyên văn, 7a/7b/7c theo kê khai factual; đọc ngược byte sau push. Hiện trạng §1 đối chiếu code main `11876160` thật, không chép từ nháp.
5. Định nghĩa siết một cách đọc: `r`, phân loại 91-34 theo §0 câu 7 và câu 9 (§0 có mười một câu nguyên văn kèm giờ), câu 7 thay câu 6, công thức crop/offset/clamp, bbox 100%, lớp `full`/`focal_crop`/`original_ratio` (`exception` chỉ là nhãn trong hồ sơ rà, §2.6).
6. Quyết định Paul ghi nguyên văn kèm giờ ở §0, Opus đã yêu cầu (CHỈNH 5 và CHỈNH 8) hai xác nhận của chính Paul trên GitHub. Trạng thái thật, lệch verdict ở kênh xác nhận câu (1): Paul đã xác nhận trực tiếp lúc 17:58 18/12/2026 trong chat điều phối — "Anh xác nhận các quyết định CROP-1: làm 91 crop trước, duyệt bảng focal, giữ 9/16/36" (§0 câu 11), tức nội dung câu (1) Opus yêu cầu cho §0 câu 8–10, bằng lời chính Paul; Paul chưa tự đăng câu này trên GitHub và phòng/James không đăng thay. Câu (2) xác nhận bảng focal theo hash vẫn chờ PR mang bảng; chưa có câu (2) thì chưa khoá test dữ liệu/manifest theo hash bảng. Opus phán lệch kênh (soát head `180e67bd`): câu 11 thoả câu (1) cho mục đích merge PR #169, vì câu (1) là yêu cầu kênh của Opus chặt hơn lệ ghi §0 từ chat kèm giờ, và contract không khoá dữ liệu. Điều kiện merge PR #169 là Opus OK trên đúng head và đủ 3 khoá theo lệ; duyệt code-owner là khoá riêng, câu 11 không thay nó. Câu 11 **không** thay câu (2): duyệt bảng theo path + sha256 phải là bài chính Paul tự đăng trên PR mang bảng, không nhận qua chat (§7 mục 2).

Điểm Paul đã phán sau vòng CHỈNH 5: bảng focal duyệt (§0 câu 9); mock §2.4 — giữ đúng 9/16/36 mảnh, ô chữ nhật (§0 câu 10); nhóm 34 gộp PLAY-1 cách (i) (§0 câu 8). Ván dở nhóm 34 theo §2.4.3, chỉ trình lại Paul nếu schema save thật sự không tương thích. Điểm đã xin Opus phán, Opus đã phán ở CHỈNH 8 ((a)–(e) giữ phán vòng trước, siết thêm ở khối 1–4; (f) xem §7 mục 6): (a) định nghĩa/công thức §2.1-2.3 có đủ chặt để thi công không; (b) trường `jigsaw_framing` thay vì suy từ focal/ngưỡng; (c) focal dùng chung thumbnail/jigsaw; (d) cần cổng e-step/ci.yml riêng không; (e) đường dẫn bảng focal đã duyệt trong repo; (f) §2.4.2 sau phán quyết giữ đúng 9/16/36 (ô chữ nhật, cổng đo A23 cực trị) và §2.4.3 save.

# Contract CROP-1 — Crop focal chọn lọc cho tranh jigsaw bị méo vuông/bé quá, vẫn đủ chủ thể

**Trạng thái: CHỜ OPUS SOÁT BẢN CẬP NHẬT + PAUL PHÁN NGƯỠNG/52 TRANH ≤20% (§2.1). 21 tranh không crop được đã được Paul phán giữ original tỉ lệ thật (§0, §2.4).** Chưa Opus OK thì không viết PR test, không sửa code/test đã khoá, không khoá dữ liệu focal/manifest.

Main nền kiểm trên remote 18/12/2026: `118761602a0b8530fb74799704b7ecc3ca9e4a06`. Hồ sơ đo: `crop-1-2026-12-18/REPORT.md` + contact sheet `worst18-full-vs-centercrop.png` (phòng build, 18/12/2026).

## §0 — Nguyên văn Paul (năm câu)

Sau mock tranh méo (gốc / giãn vuông / crop), 18/12/2026 AEDT, Paul nói:

1. 15:29 — **"Crop nhé"**
2. 15:31 — **"Crop focal theo chủ thể"**
3. Câu bổ sung cùng lúc 15:31 — **"Crop tranh nào bị vuông hoặc bé quá thôi , vẫn phải đủ chủ thể"**
4. 15:57, sau khi xem bảng 21 tranh crop vuông không đủ chủ thể — **"Vậy mấy tấm này cứ để original đi"**
5. 15:57, xác nhận khi được hỏi original tỉ lệ thật hay để nguyên méo vuông — **"Original tỉ lệ thật, không méo"**

Câu 4–5 chốt **hướng** cho 21 tranh đó: toàn tranh, tỉ lệ thật, không crop, không kéo méo. Paul **chưa** chốt thuật toán lưới/cỡ bàn/số mảnh cụ thể ở §2.4 (đề xuất của phòng, Opus soát, mock/máy thật trình Paul), **chưa** chốt ngưỡng mất >20%, và **chưa** duyệt việc để nguyên méo 52 tranh mất ≤20% (chúng vẫn méo tới 25% nếu để nguyên). Ngưỡng, việc rà chỉ 73 tranh và phân loại 52/21/52 ở §2.1 vẫn là **đề xuất của phòng, chờ Paul phán**; riêng hướng xử lý nhóm 21 đã có câu 4–5. Năm câu trên do phòng thuật lại nguyên văn từ chat; theo AGENT-BRIEF §12.6, nếu Opus/Claude yêu cầu xác nhận của chính Paul trên GitHub thì phòng đưa Paul câu sẵn để tự đăng trên đúng PR/head, không tự đăng thay và không coi bản thuật lại này là khoá duyệt code-owner.

## §1 — Hiện trạng đo được (main 11876160 + REPORT 18/12)

- Bàn jigsaw luôn vuông. `JigsawBoardPainter._srcDst` (`lib/features/jigsaw_play/jigsaw_board_painter.dart:419-449`) ánh xạ **toàn ảnh** vào bàn vuông: `cellW = img.width/gridSize`, `cellH = img.height/gridSize`, clamp vào toàn ảnh. Đây là đường vẽ mảnh duy nhất cho bàn, khay và mảnh đang kéo. Hệ quả đo trên 125 `play.webp` thật: 121/125 tranh méo, trung vị giãn dọc 26%, cực trị 142%; 114 ngang / 11 dọc.
- Preview (`jigsaw_play_screen.dart:931`) là `Image(fit: BoxFit.fill)` trên đúng `layout.boardRect` — méo cùng kiểu với bàn.
- Đường focal đã có sẵn một nửa: manifest `focal: [x,y]`, mỗi trục [-1,1] (`content_pipeline/manifest.schema.json:29`) → `PuzzleAsset.focalX/focalY`, vắng mặt = (0,0), ngoài khoảng bị clamp lúc load, sai hình dạng ném `FormatException` (`lib/services/asset_loader.dart:53-61,223-247`). Thumbnail/kệ đã cover-crop theo focal (UI-5 §2.8). `JigsawPlayScreen` đã cầm `widget.asset` nhưng chưa truyền focal vào painter/preview.
- Focal hiện có **chưa đủ cho crop vuông**: chỉ 15/125 tranh có focal, 9 tranh khác 0, biên độ nhỏ (±0,25, tuyển cho thumbnail 16:10). 64/73 tranh mất >20% diện tích khi crop vuông chưa có focal.
- Mất diện tích nếu crop vuông (số đo, không phải quyết định crop): trung vị 22,7%, trung bình 23,8%; >20%: 73 tranh; >30%: 29; >40%: 7; >50%: 3 (Westminster 59%, Niagara masterpiece 54%, Horse Fair 52%); chỉ 5 tranh mất ≤10%. Cạnh ngắn `play.webp` 660–1551px.
- Center crop trần hỏng thấy rõ (bằng chứng mắt trong REPORT): Ruins of the Parthenon (landmarks_1_20, đền ở mép trái — center crop mất chủ thể), Eiffel Tower (landmarks_1_06, cắt nửa tháp), London/Westminster (landmarks_1_08), Noah's Ark (a1p23, cắt đầu tàu), Stage Fort (landscapes_1_14). Đây là bằng chứng phòng dùng khi đề xuất focal theo chủ thể thay center crop trần.
- Completion / Words / ModeSelect dùng `BoxFit.contain` toàn tranh. Save/lưới/RAMP-1/khay/hint/snap không phụ thuộc vùng ảnh nguồn.

## §2 — Hành vi sau bước

### 2.1 Đề xuất của phòng về ngưỡng/phân loại — CHỜ PAUL PHÁN, không phải phạm vi Paul đã chốt

Cho mỗi tranh, từ kích thước `play.webp` thật (w,h): `r = max(w,h)/min(w,h)`; % diện tích mất nếu crop vuông = `1 − 1/r`. Phòng **đề xuất** ngưỡng rà là mất **>20%** (`r > 1,25`), rà chỉ **73 tranh** đó, và phân loại đề xuất như sau — Paul chưa chốt ngưỡng này, chưa duyệt phân loại này:

- **52 tranh** trong 73 tranh: phòng đánh giá crop focal vuông chứa đủ chủ thể chính theo tiêu chí đề xuất §2.3 (`focal_crop` đề xuất).
- **21 tranh** còn lại trong 73: crop vuông không đủ chủ thể (§2.4). Paul đã phán **original tỉ lệ thật, không méo** (§0 câu 4–5); hình học chơi được ở §2.4 là đề xuất của phòng.
- **52 tranh còn lại** mất ≤20%: nhãn "không cần crop" là **nhãn phòng dùng**, không phải phán quyết của Paul. Nếu để nguyên đường hiện tại, chúng **vẫn méo tới 25%** (`r` tới 1,25) — Paul chưa duyệt việc để nguyên méo nhóm này. Paul có thể phán ngưỡng khác (thấp hơn/cao hơn), crop thêm một phần/toàn bộ nhóm này, hoặc giữ nguyên; bảng §2.5 phải trình đủ số méo của nhóm này để Paul phán có dữ liệu.

Runtime không tự suy lớp từ ngưỡng: lớp cuối của từng tranh chỉ có sau khi Paul phán ngưỡng + bảng (§2.5), rồi ghi tường minh vào manifest (§2.6). Đổi ngưỡng lúc phán thì đổi bảng/phân loại, không đổi code. Trong hồ sơ, mỗi tranh thuộc đúng một lớp đề xuất: `full`, `focal_crop`, hoặc `exception` (§2.4, chưa có đường chạy trong contract này); bảng đủ 125 tranh để không tranh nào bị bỏ sót khỏi quyết định.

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

### 2.4 Nhóm 21 tranh — original tỉ lệ thật (Paul chốt hướng; hình học dưới đây là đề xuất phòng)

Paul: "Vậy mấy tấm này cứ để original đi" + "Original tỉ lệ thật, không méo" (§0). Nghĩa thi công: toàn tranh hiện trên bàn đúng tỉ lệ w/h của `play.webp`, không crop, không giãn, không thay tranh. Danh sách 21 theo bảng rà: a1p2, a1p10, a1p12, a1p13, a1p15, a1p17, a1p23, a1p24, landmarks_1_01, landmarks_1_08, landmarks_1_23, landmarks_1_24, maps_1_02, maps_1_05, maps_1_08, maps_1_12, maps_1_18, maps_1_19, maps_1_21, maps_1_25, space_1_11 (tỉ lệ w/h 0,77–2,42; 19 ngang, 2 dọc).

**Phương án đề xuất: bàn chữ nhật theo tỉ lệ + lưới cột×hàng, KHÔNG letterbox mảnh trống.** Letterbox trong bàn vuông bị bác ở mức đề xuất vì mảnh viền gần đơn sắc và tranh bé lại (panorama 2,42 trong ô vuông 352dp chỉ cao ~145dp). Cụ thể:

1. **Lớp runtime mới `original_ratio`** trong `jigsaw_framing` (§2.6). Nguồn S = toàn ảnh; bàn là hình chữ nhật lớn nhất đúng tỉ lệ w/h trong **vùng bàn được cấp lại** (mục 4), căn giữa vùng đó. Preview `BoxFit.fill` trên đúng bàn chữ nhật (đã đúng tỉ lệ nên không méo) hoặc contain cùng rect — test pixel quyết, hai cách phải trùng kết quả.
2. **Lưới không còn một `gridSize`:** engine/painter/save nhận `cols` và `rows` riêng. Số mảnh đích N giữ theo RAMP-1 theo vị trí (9 cho 1–8, 16 cho 9–17, 36 từ 18, masterpiece 24 đích 36), nhưng số mảnh thật được phép lệch đích để ô gần vuông. Luật đề xuất để Opus soát: xét mọi (cols, rows) nguyên ≥2, chọn cặp tối thiểu hoá `|ln((w/h)·rows/cols)| + 0,5·|ln(cols·rows/N)|`, hoà thì số mảnh gần N hơn, rồi cols nhỏ hơn. Bảng 21 tranh phải in ra cols×rows/số mảnh/tỉ lệ ô từng tranh trong hồ sơ PR test và ghim bằng test dữ liệu — ví dụ tính trước: Niagara 2,15 đích 36 → 9×4=36; Westminster 2,42 đích 9 → lưới ít hàng kiểu 5×2=10; nhóm 1,29–1,40 đích 36 → khoảng 7×5=35. Nhãn số mảnh ở ModeSelect/UI phải hiện **số mảnh thật** của tranh đó, không hiện 9/16/36 cứng. Nếu Opus/Paul muốn giữ đúng N tuyệt đối thì ô sẽ chữ nhật rõ ở nhiều tranh — điểm này xin Opus phán và trình Paul trên mock trước PR test.
3. **Save:** ván dở cũ của 21 tranh này được tạo với lưới vuông cũ nên **không tương thích hình học**. Save phải mang cols/rows (hoặc version framing); save thiếu trường = lưới vuông cũ. Mở ván dở cũ của tranh `original_ratio`: không được vẽ sai lặng lẽ — đề xuất bỏ ván dở đó và bắt đầu ván mới đúng tỉ lệ, **giữ nguyên tiến độ đã hoàn thành/best**, có test; đây là hệ quả cần Paul thấy rõ khi duyệt (tối đa ván dở của 21 tranh, không mất tranh đã xong). Tranh `focal_crop`/`full` giữ save nguyên vẹn như §2.7.
4. **Cấp lại không gian bàn/khay — gộp PLAY-1:** bàn chữ nhật đổi bài toán layout (panorama dọc: bàn rộng hết màn nhưng thấp, khay được thêm chiều cao; tranh dọc 0,77: bàn cao, khay hẹp lại; ngang máy: panorama hợp màn, tranh dọc bị bóp). Phòng đề xuất **thi công hình học nhóm 21 trong cùng vòng layout PLAY-1** (khay lưới mọi mảnh hiện, luật trần bàn, chạm ≥48dp) thay vì vá layout hai lần; CROP-1 khoá dữ liệu/lớp/công thức nguồn, PLAY-1 nhận bàn chữ nhật + cols/rows làm đầu vào bắt buộc. Nếu Opus/Paul muốn CROP-1 đi trước độc lập, điều kiện tối thiểu: vùng bàn hiện tại được nới theo trục còn trống, khay cuộn hiện tại giữ nguyên, và cổng đo phải chứng minh ô bàn + vùng chạm khay chơi được ở A23 dọc/ngang cho ca cực trị 2,42/0,77 — không đạt thì dừng, không ship bàn bé.
5. **Khay/mảnh kéo/hint/snap:** mảnh mang đúng tỉ lệ ô cols×rows của tranh (không ép vuông trong khay); đích snap theo tâm ô chữ nhật; tab depth theo cạnh ô tương ứng từng trục. Completion/Words/thumbnail không đổi (vốn toàn tranh/focal riêng).

Hệ quả nói thẳng: đây không còn là sửa một đường vẽ — chạm engine lưới, painter, layout, khay, save, nhãn số mảnh và golden jigsaw của nhóm 21. Đó là lý do đề xuất gộp PLAY-1 và xin Opus phán thứ tự ở §7.

### 2.5 Cổng bảng focal — đề xuất phòng: Paul phán/duyệt trước khi khoá

1. Bảng trình Paul đủ 125 dòng, trong đó 73 tranh mất >20% có rà focal/chủ thể chi tiết theo đề xuất §2.1, và 52 tranh mất ≤20% ghi rõ % méo hiện tại (tới 25%) để Paul phán ngưỡng: id, tiêu đề, w×h, `r`, % diện tích mất nếu crop, % méo nếu để nguyên, lớp đề xuất, chủ thể chính, bbox, focal đề xuất, hình vuông crop, % chủ thể giữ lại, phần phụ bị mất, thumbnail trước/sau nếu focal đổi, cột phán của Paul.
2. Kèm contact sheet trước/sau đọc được bằng mắt (gốc có vẽ khung crop + kết quả vuông), chia đợt theo mức rủi ro: ngoại lệ và mất >30% trước, còn lại sau. Paul duyệt/sửa/bác từng tranh; sửa focal của Paul thắng đề xuất của phòng, nhưng nếu focal đã sửa không còn chứa đủ bbox thì tranh quay lại §2.4, không khoá lặng.
3. Focal dùng chung với thumbnail/kệ: focal cực trị cho crop vuông sẽ đổi crop thumbnail cùng hướng. Mọi tranh đổi focal phải có thumbnail trước/sau trong bảng để Paul thấy cả hai hệ quả trong một lần duyệt; không tách focal jigsaw/thumbnail trong bước này trừ khi bảng cho thấy xung đột thật và Opus/Paul phán erratum.
4. Bảng đã duyệt là nguồn sự thật của dữ liệu: bản sao bảng chốt vào repo cùng PR dữ liệu/test (đường dẫn do Opus soát ghim), test dữ liệu đối chiếu manifest với bảng đó. Không khoá manifest từ bảng chưa duyệt.

### 2.6 Dữ liệu manifest

- Trường tuỳ chọn mới đề xuất: `jigsaw_framing: "full" | "focal_crop" | "original_ratio"`, vắng mặt = `full` (manifest cũ và tranh chưa rà không đổi hành vi). Sự hiện diện của `focal` **không** được dùng làm cờ crop, vì focal còn phục vụ thumbnail. Giá trị lạ/sai kiểu: validator bác, loader ném `FormatException` theo lệ `_focalField`.
- `exception` trong hồ sơ rà = `original_ratio` khi khoá manifest (§2.4); không ghi chữ `exception` vào manifest.
- Cập nhật đồng bộ: `content_pipeline/manifest.schema.json` (schema đang `additionalProperties: false`), validator/test pipeline nếu chạm, `lib/services/asset_loader.dart`, `content/manifest.json` chỉ ở PR dữ liệu sau cổng §2.5. Không đổi trường nội dung/quyền/nguồn nào khác; diff manifest phải kê khai được từng tranh đổi `jigsaw_framing`/`focal`.

### 2.7 Không đổi

Với tranh `full`/`focal_crop`: lưới/số mảnh/RAMP-1, save và ván dở (mở lại nguyên vẹn, chỉ hình trong mảnh đổi với `focal_crop`), hình học bàn/khay LAND-1. Nhóm `original_ratio` đổi đúng phần §2.4 kê (bàn/lưới/save ván dở/nhãn số mảnh). Thứ tự khay theo luật hiện hành, hint, snap, dáng mảnh S3-08, Completion + Words + ModeSelect contain toàn tranh (hoàn thành vẫn là phần thưởng thấy toàn tranh + truyện), logic thumbnail/kệ ngoài hệ quả focal đã kê ở §2.5.3, file asset ảnh, analytics, quyền Android. Không thêm nhãn "detail crop" hay chữ UI mới trừ khi Paul yêu cầu riêng.

## §3 — Ngoài phạm vi

Giữ tỉ lệ/lưới theo tỉ lệ cho **mọi** tranh (chỉ nhóm 21 §2.4); PLAY-1 ngoài phần đầu vào bàn chữ nhật §2.4.4; đổi tỉ lệ thumbnail; thay tranh không qua §2.4(d); Words; tách focal jigsaw/thumbnail khi chưa có xung đột đo được; iOS.

## §4 — Test viết trước (đỏ theo thiết kế, đo kết quả nhìn thấy)

File test riêng (vd `test/features/jigsaw_play/jigsaw_crop_test.dart` + test dữ liệu riêng) để không sửa test đã khoá ngoài phần kê khai:

1. **CROP-T1-01 pixel/không méo:** ảnh kiểm soát có dấu mốc màu ở góc/mép, tranh ngang tỉ lệ ~2,42 và dọc ~0,60 — mảnh góc chứa đúng vùng crop, không chứa vùng bị cắt; tỉ lệ src mỗi ô vuông (không giãn), đo trên pixel render thật chứ không chỉ assert tham số painter.
2. **CROP-T1-02 preview = bàn:** so pixel preview với hình vuông crop kỳ vọng ở focal lệch (-1,0), (1,0) và center; tranh `full` preview/bàn vẫn toàn ảnh như cũ.
3. **CROP-T1-03 focal biên:** x=-1 lấy mép trái, x=1 mép phải, y tương tự cho tranh dọc, vắng focal = giữa, focal ngoài [-1,1] bị clamp ở loader; `full` bỏ qua focal cho bàn/preview dù focal khác 0 (bắt rò cờ crop).
4. **CROP-T1-04 tab/biên:** tranh liên tục qua biên mảnh và qua tab trong crop; mảnh biên không lộ pixel ngoài S; offset crop khác 0 không làm lệch dst (ca bắt lỗi quên trừ `S.left/S.top`).
5. **CROP-T1-05 save cũ:** ván dở tạo trước crop mở lại: mảnh đã đặt/vị trí khay/đồng hồ/tiến độ nguyên vẹn, chơi tiếp và đặt mảnh được.
6. **CROP-T1-06 dữ liệu:** manifest khớp bảng Paul đã duyệt từng tranh (lớp + focal); mọi `focal_crop` chứa 100% bbox trong bảng theo công thức §2.2.1; 21 tranh §2.4 mang đúng `original_ratio` và không tranh nào trong nhóm mang `focal_crop`; cols/rows từng tranh khớp bảng ghim; bàn render đúng tỉ lệ w/h trong sai số pixel, toàn tranh không mất mép; save vuông cũ của nhóm 21 không vẽ sai (ván mới, tiến độ giữ); `jigsaw_framing` lạ bị bác ở validator và loader.
7. **CROP-T1-07 bề mặt:** light và dark, dọc/ngang, phone/tablet — hình học bàn không đổi, chủ thể trong khung ở ca mẫu; nói rõ bề mặt nào render thật, bề mặt nào audit. Golden jigsaw sinh lại theo lệ và kê khai từng file; golden kệ chỉ đổi ở tranh focal đổi và kê khai từng file — diff golden ngoài kê khai là lỗi phạm vi.
8. **Mutant bắt buộc trước khi nộp (§12.2):** bỏ crop (toàn ảnh) đỏ; center thay focal đỏ ở ca focal lệch; preview `fill` cho tranh crop đỏ; clamp vào toàn ảnh thay vì S đỏ; quên trừ offset S ở dst đỏ; crop cả tranh `full` đỏ. Mutant xanh = test rỗng, chưa được nộp.

Nếu một test cũ đã khoá đỏ ngoài dự kiến trên, dừng xin Opus phân xử, không tự sửa-khoá.

## §5 — Nghiệm thu

- §6.1 giả lập/render + §6.2 A23 thật: Parthenon, Eiffel, Niagara, một tranh dọc, một tranh nhóm mất ≤20% theo phán quyết của Paul, và ca cực trị nhóm 21 (Westminster 2,42, Niagara, một bản đồ, tranh dọc 0,77) — chủ thể đủ trong khung, preview khớp bàn, đặt mảnh bình thường, ván dở cũ mở lại được, cả light và dark, dọc và ngang. Mắt Paul là phán cuối; dữ liệu/tiến độ A23 giữ nguyên nếu sideload.
- Cạnh ngắn nhỏ nhất 660px: kiểm độ nét crop trên tablet trong nghiệm thu, không chỉ suy từ dp.

## §6 — Phạm vi file và cổng

Dự kiến, theo từng PR ở §7: `lib/features/jigsaw_play/jigsaw_board_painter.dart`, `lib/features/jigsaw_play/jigsaw_play_screen.dart` (chỉ truyền framing/focal + preview), `lib/services/asset_loader.dart`, `content_pipeline/manifest.schema.json` (+ validator/test pipeline nếu chạm thật), `content/manifest.json` (chỉ sau cổng bảng), test mới, golden kê khai, bảng focal đã duyệt, `harness/tests.lock`, `harness/progress.md`. PR contract này chỉ gồm chính file contract, theo lệ PR #163/#164. Opus soát quyết có cần nhánh cổng e-step CROP-1 + dòng ci.yml riêng hay test/golden/validator hiện có là đủ; phòng không tự thêm dòng CI khi chưa được phán (ci.yml nếu cần thì qua Chrome của Paul theo lệ).

## §7 — Thứ tự và điều kiện merge

1. Contract này: Opus soát → OK trên đúng head.
2. **Cổng bảng §2.5:** Paul phán ngưỡng >20% hay ngưỡng khác và số phận **52 tranh mất ≤20% (méo tới 25% nếu để nguyên — CHƯA CHỐT)**, duyệt bảng/contact sheet focal, và xem mock hình học nhóm 21 (số mảnh lệch đích, bỏ ván dở cũ của nhóm 21, gộp PLAY-1 hay đi độc lập). Hướng original tỉ lệ thật đã chốt §0; chi tiết §2.4 chờ Opus soát + mock. Chưa xong cổng này thì không khoá test dữ liệu/manifest.
3. PR test viết trước/khoá hash (stub feat tối thiểu để biên dịch sạch theo §12.3, mutant §4.8) → Opus OK.
4. PR feat + dữ liệu manifest đã duyệt: suite xanh, diff test/lock chỉ phần kê khai, CI 5/5 trên đúng head, Opus OK + duyệt code-owner đủ 3 khoá → Claude merge. Đọc ngược byte thật sau mọi lần push qua connector, không pre-base64.
5. Xong bước: Step 9 + nghiệm thu §5, mắt Paul chấp nhận trên A23.

## §8 — Checklist §12 đã chạy cho bản nộp này

1. Không áp text verdict nào (bản đầu). 2. Mutant ghim sẵn ở §4.8 cho PR test. 3. Stub feat ghim ở §7.3. 4. Không có text Opus để kiểm lại ở vòng này; hiện trạng §1 đối chiếu code main `11876160` thật, không chép từ nháp. 5. Định nghĩa siết một cách đọc: `r`, ngưỡng >20%/phân loại 52-21-52 ghi rõ là đề xuất phòng chờ Paul phán, §0 năm nguyên văn, công thức crop/offset/clamp, bbox 100%, lớp `full`/`focal_crop`/`exception`. 6. Quyết định Paul ghi nguyên văn kèm giờ ở §0, kèm đường xác nhận của chính Paul trên GitHub nếu Opus yêu cầu.

Điểm chờ Paul phán (Opus soát tính chặt, không phán thay Paul): ngưỡng mất >20%; **52 tranh mất ≤20% vẫn méo tới 25% nếu để nguyên — chưa chốt**; mock §2.4 (số mảnh lệch đích RAMP, ván dở cũ nhóm 21, gộp PLAY-1). Hướng 21 tranh original tỉ lệ thật đã chốt. Điểm xin Opus phán rõ: (a) định nghĩa/công thức §2.1-2.3 có đủ chặt để thi công sau khi Paul phán không; (b) trường `jigsaw_framing` thay vì suy từ focal/ngưỡng; (c) focal dùng chung thumbnail/jigsaw; (d) cần cổng e-step/ci.yml riêng không; (e) đường dẫn bảng focal đã duyệt trong repo; (f) luật cols/rows §2.4.2 và gộp PLAY-1 §2.4.4 hay CROP-1 độc lập.

# Contract CROP-1 — Crop focal chọn lọc cho tranh jigsaw bị méo vuông/bé quá, vẫn đủ chủ thể

**Trạng thái: CHỜ OPUS SOÁT.** Chưa Opus OK thì không viết PR test, không sửa code/test đã khoá, không khoá dữ liệu focal/manifest.

Main nền kiểm trên remote 18/12/2026: `118761602a0b8530fb74799704b7ecc3ca9e4a06`. Hồ sơ đo: `crop-1-2026-12-18/REPORT.md` + contact sheet `worst18-full-vs-centercrop.png` (phòng build, 18/12/2026).

## §0 — Quyết định Paul (nguyên văn)

Sau mock tranh méo (gốc / giãn vuông / crop), 18/12/2026 AEDT:

1. 15:29 — **"Crop nhé"**
2. 15:31 — **"Crop focal theo chủ thể"**
3. 15:31 — **"Crop tranh nào bị vuông hoặc bé quá thôi , vẫn phải đủ chủ thể"**

Áp vào contract này, không nới rộng:

- **Crop chọn lọc, không crop mù cả 125 tranh:** chỉ tranh hiện bị kéo/méo thành vuông rõ rệt, hoặc nếu giữ toàn tranh trong bàn vuông thì tranh/chủ thể bé quá, mới là ứng viên crop (§2.1). Tranh gần vuông giữ nguyên đường hiện tại.
- **Focal theo chủ thể, không center crop trần:** khung crop đặt theo chủ thể của từng tranh (§2.2–2.3).
- **"Vẫn phải đủ chủ thể" là tiêu chí cứng, không phải mục tiêu mềm:** tranh mà mọi hình vuông crop đều cắt mất một phần chủ thể chính thì **KHÔNG ép crop**. Tranh đó vào danh sách dừng/ngoại lệ riêng kèm phương án cho Paul phán trước khi khoá bất cứ thứ gì (§2.4, §7).
- Dữ liệu focal/phân loại là **dữ liệu Paul duyệt trên bảng + contact sheet trước khi khoá manifest** (§2.5). Phòng đề xuất; Paul là người chốt từng tranh. Chưa có duyệt đó thì không có PR test/feat khoá dữ liệu này.
- Ba câu trên là quyết định Paul trong chat do phòng thuật lại nguyên văn. Theo AGENT-BRIEF §12.6, nếu Opus/Claude yêu cầu xác nhận của chính Paul trên GitHub thì phòng đưa Paul câu sẵn để tự đăng trên đúng PR/head, không tự đăng thay và không coi bản thuật lại này là khoá duyệt code-owner.

## §1 — Hiện trạng đo được (main 11876160 + REPORT 18/12)

- Bàn jigsaw luôn vuông. `JigsawBoardPainter._srcDst` (`lib/features/jigsaw_play/jigsaw_board_painter.dart:419-449`) ánh xạ **toàn ảnh** vào bàn vuông: `cellW = img.width/gridSize`, `cellH = img.height/gridSize`, clamp vào toàn ảnh. Đây là đường vẽ mảnh duy nhất cho bàn, khay và mảnh đang kéo. Hệ quả đo trên 125 `play.webp` thật: 121/125 tranh méo, trung vị giãn dọc 26%, cực trị 142%; 114 ngang / 11 dọc.
- Preview (`jigsaw_play_screen.dart:931`) là `Image(fit: BoxFit.fill)` trên đúng `layout.boardRect` — méo cùng kiểu với bàn.
- Đường focal đã có sẵn một nửa: manifest `focal: [x,y]`, mỗi trục [-1,1] (`content_pipeline/manifest.schema.json:29`) → `PuzzleAsset.focalX/focalY`, vắng mặt = (0,0), ngoài khoảng bị clamp lúc load, sai hình dạng ném `FormatException` (`lib/services/asset_loader.dart:53-61,223-247`). Thumbnail/kệ đã cover-crop theo focal (UI-5 §2.8). `JigsawPlayScreen` đã cầm `widget.asset` nhưng chưa truyền focal vào painter/preview.
- Focal hiện có **chưa đủ cho crop vuông**: chỉ 15/125 tranh có focal, 9 tranh khác 0, biên độ nhỏ (±0,25, tuyển cho thumbnail 16:10). 64/73 tranh mất >20% diện tích khi crop vuông chưa có focal.
- Mất diện tích nếu crop vuông (số đo, không phải quyết định crop): trung vị 22,7%, trung bình 23,8%; >20%: 73 tranh; >30%: 29; >40%: 7; >50%: 3 (Westminster 59%, Niagara masterpiece 54%, Horse Fair 52%); chỉ 5 tranh mất ≤10%. Cạnh ngắn `play.webp` 660–1551px.
- Center crop trần hỏng thấy rõ (bằng chứng mắt trong REPORT): Ruins of the Parthenon (landmarks_1_20, đền ở mép trái — center crop mất chủ thể), Eiffel Tower (landmarks_1_06, cắt nửa tháp), London/Westminster (landmarks_1_08), Noah's Ark (a1p23, cắt đầu tàu), Stage Fort (landscapes_1_14). Đây là lý do §0 ghim focal + đủ chủ thể.
- Completion / Words / ModeSelect dùng `BoxFit.contain` toàn tranh. Save/lưới/RAMP-1/khay/hint/snap không phụ thuộc vùng ảnh nguồn.

## §2 — Hành vi sau bước

### 2.1 Phân loại chọn lọc (định nghĩa một cách đọc — §12.5)

Cho mỗi tranh, từ kích thước `play.webp` thật (w,h): `r = max(w,h)/min(w,h)`. `r` đồng thời là hệ số méo khi kéo vuông và nghịch đảo tỉ lệ cạnh ngắn nếu chứa toàn tranh trong bàn vuông (tranh bé đi).

- **Đề xuất trình Opus/Paul, chưa phải số Paul đã chốt:** `r ≤ 1,05` = gần vuông (méo ≤5%), mặc định **không crop**; `r > 1,05` = ứng viên crop. Ngưỡng này chỉ để lập bảng §2.5; **bảng Paul duyệt là chốt cuối cho từng tranh** và được ghi tường minh vào manifest (§2.6), runtime không tự suy lại từ ngưỡng. Nếu Opus/Paul đổi ngưỡng lúc soát bảng thì đổi bảng, không đổi code.
- Mỗi tranh trong bảng thuộc đúng một lớp: `full` (giữ đường hiện tại), `focal_crop` (đủ chủ thể theo §2.3), hoặc `exception` (§2.4, chưa có đường chạy trong contract này). Không tranh nào bị bỏ sót: bảng đủ 125 tranh, kể cả tranh gần vuông ghi `full` tường minh trong hồ sơ rà.

### 2.2 Hình vuông crop và ánh xạ

Chỉ áp cho tranh `focal_crop`:

1. Cạnh crop `c = min(w,h)` của ảnh đã giải mã. Vị trí theo ngữ nghĩa `Alignment` hiện có: `left = (1+focalX)/2 × (w−c)`, `top = (1+focalY)/2 × (h−c)`, với focal đã clamp [-1,1] ở loader. Tranh ngang chỉ `left` di chuyển được; tranh dọc chỉ `top`.
2. `JigsawBoardPainter` nhận thêm framing + `focalX/focalY`, mặc định `full`/(0,0) để mọi bề mặt và test cũ không đổi hành vi khi không truyền. `shouldRepaint` phải gồm các trường mới.
3. `_srcDst` tính trên **hình chữ nhật nguồn S**: S = toàn ảnh nếu `full`, S = hình vuông crop nếu `focal_crop`. `cellW = S.width/gridSize`, `cellH = S.height/gridSize`; src cộng offset `S.left/S.top`, tab depth giữ nguyên công thức, clamp vào **S** (không phải toàn ảnh); dst suy lại từ src đã clamp **trừ offset của S trước khi chia cellW/cellH**, để tranh liên tục qua tab và không lệch đúng bằng offset crop. Mảnh biên không bao giờ lộ vùng ngoài S.
4. Preview khớp bàn theo lớp: `focal_crop` → `BoxFit.cover` + `Alignment(focalX, focalY)` trên đúng `boardRect`; `full` → giữ nguyên `BoxFit.fill` hiện tại. Độ mờ 0,7 và hình học overlay không đổi.
5. Crop lúc chạy, không cắt file asset, không mất dữ liệu gốc, đảo ngược được bằng dữ liệu manifest.

### 2.3 Tiêu chí cứng "đủ chủ thể"

1. Bảng §2.5 nêu tên **chủ thể chính** của từng ứng viên và hộp bao chủ thể (bbox) theo toạ độ chuẩn hoá [0,1] của toàn tranh. Tranh nhiều chủ thể ngang hàng, bản đồ, panorama hay bố cục mà chính bố cục là nội dung: bbox là hộp bao của toàn bộ phần mang nghĩa đó, không được thu hẹp bbox để "cho vừa" hình vuông.
2. `focal_crop` chỉ hợp lệ khi tồn tại hình vuông cạnh `c` **chứa 100% bbox chủ thể chính** — không cắt qua chủ thể, không mất đầu/đuôi/tháp/tàu/nhân vật chính. Phần nền/phụ bị mất phải kê trong bảng (mất gì, ở mép nào).
3. Trong các vị trí crop chứa đủ bbox, chọn vị trí đưa tâm bbox gần tâm khung nhất (clamp trong khoảng hợp lệ); focal ghi vào bảng suy từ vị trí đó theo công thức §2.2.1, không gán cảm tính rồi mới kiểm.
4. Chủ thể vốn chạm mép tranh gốc thì được chạm mép crop ở phía đó; ngoài trường hợp này, crop cắt sát chủ thể tới mức nhìn như lỗi là điểm Paul phán trên contact sheet, không tự coi là đạt chỉ vì bbox vừa khít.

### 2.4 Điều kiện dừng — tranh crop vuông không chứa đủ chủ thể

- Ứng viên nào không thoả §2.3.2 (bbox rộng/cao hơn `c`, hoặc mọi hình vuông đều cắt chủ thể/nghĩa của tranh) là `exception`: **dừng với tranh đó, không ép crop, không tự thay nội dung, không tự chọn phương án**.
- Danh sách ngoại lệ nộp Paul riêng, mỗi tranh kèm ảnh gốc + các phương án nhìn được cạnh nhau: (a) giữ tỉ lệ/letterbox trong bàn vuông (toàn tranh, có nền), (b) lưới/bàn theo tỉ lệ riêng cho tranh đó, (c) giữ nguyên kéo vuông hiện tại, (d) thay tranh — kèm hệ quả thật của từng phương án (hình học bàn/khay, save, số mảnh, preview, công sức). Paul phán từng tranh hoặc phán một luật chung.
- **Contract này không tự cấp phép thi công (a) hay (b):** letterbox/lưới riêng đổi hình học nên cần erratum contract được Opus soát trước PR test. Nếu Paul phán (c)/(d) cho mọi ngoại lệ thì ghi rõ và đi tiếp trong phạm vi này. Chưa có phán quyết ngoại lệ thì chưa khoá manifest/test dữ liệu (§7).

### 2.5 Cổng bảng focal — Paul duyệt trước khi khoá

1. Phòng rà **mọi ứng viên `r > 1,05`** (không chỉ 73 tranh mất >20%: tiêu chí đủ chủ thể áp cho mọi tranh bị crop), lập bảng đủ 125 dòng: id, tiêu đề, w×h, `r`, % diện tích mất nếu crop, lớp đề xuất, chủ thể chính, bbox, focal đề xuất, hình vuông crop, % chủ thể giữ lại (phải 100% với `focal_crop`), phần phụ bị mất, thumbnail trước/sau nếu focal đổi, cột phán của Paul.
2. Kèm contact sheet trước/sau đọc được bằng mắt (gốc có vẽ khung crop + kết quả vuông), chia đợt theo mức rủi ro: ngoại lệ và mất >30% trước, còn lại sau. Paul duyệt/sửa/bác từng tranh; sửa focal của Paul thắng đề xuất của phòng, nhưng nếu focal đã sửa không còn chứa đủ bbox thì tranh quay lại §2.4, không khoá lặng.
3. Focal dùng chung với thumbnail/kệ: focal cực trị cho crop vuông sẽ đổi crop thumbnail cùng hướng. Mọi tranh đổi focal phải có thumbnail trước/sau trong bảng để Paul thấy cả hai hệ quả trong một lần duyệt; không tách focal jigsaw/thumbnail trong bước này trừ khi bảng cho thấy xung đột thật và Opus/Paul phán erratum.
4. Bảng đã duyệt là nguồn sự thật của dữ liệu: bản sao bảng chốt vào repo cùng PR dữ liệu/test (đường dẫn do Opus soát ghim), test dữ liệu đối chiếu manifest với bảng đó. Không khoá manifest từ bảng chưa duyệt.

### 2.6 Dữ liệu manifest

- Trường tuỳ chọn mới đề xuất: `jigsaw_framing: "full" | "focal_crop"`, vắng mặt = `full` (manifest cũ và tranh chưa rà không đổi hành vi). Sự hiện diện của `focal` **không** được dùng làm cờ crop, vì focal còn phục vụ thumbnail. Giá trị lạ/sai kiểu: validator bác, loader ném `FormatException` theo lệ `_focalField`.
- `exception` không phải giá trị runtime trong contract này (§2.4). Nếu erratum thêm letterbox/lưới riêng thì mở rộng enum ở erratum đó.
- Cập nhật đồng bộ: `content_pipeline/manifest.schema.json` (schema đang `additionalProperties: false`), validator/test pipeline nếu chạm, `lib/services/asset_loader.dart`, `content/manifest.json` chỉ ở PR dữ liệu sau cổng §2.5. Không đổi trường nội dung/quyền/nguồn nào khác; diff manifest phải kê khai được từng tranh đổi `jigsaw_framing`/`focal`.

### 2.7 Không đổi

Lưới/số mảnh/RAMP-1, save và ván dở (mở lại nguyên vẹn, chỉ hình trong mảnh đổi với tranh `focal_crop`), thứ tự khay, hint, snap, dáng mảnh S3-08, hình học bàn/khay LAND-1, Completion + Words + ModeSelect contain toàn tranh (hoàn thành vẫn là phần thưởng thấy toàn tranh + truyện), logic thumbnail/kệ ngoài hệ quả focal đã kê ở §2.5.3, file asset ảnh, analytics, quyền Android. Không thêm nhãn "detail crop" hay chữ UI mới trừ khi Paul yêu cầu riêng.

## §3 — Ngoài phạm vi

Giữ tỉ lệ/lưới theo tỉ lệ cho mọi tranh (chỉ còn là phương án ngoại lệ §2.4 do Paul phán); PLAY-1 layout; đổi tỉ lệ thumbnail; thay tranh không qua §2.4(d); Words; tách focal jigsaw/thumbnail khi chưa có xung đột đo được; iOS.

## §4 — Test viết trước (đỏ theo thiết kế, đo kết quả nhìn thấy)

File test riêng (vd `test/features/jigsaw_play/jigsaw_crop_test.dart` + test dữ liệu riêng) để không sửa test đã khoá ngoài phần kê khai:

1. **CROP-T1-01 pixel/không méo:** ảnh kiểm soát có dấu mốc màu ở góc/mép, tranh ngang tỉ lệ ~2,42 và dọc ~0,60 — mảnh góc chứa đúng vùng crop, không chứa vùng bị cắt; tỉ lệ src mỗi ô vuông (không giãn), đo trên pixel render thật chứ không chỉ assert tham số painter.
2. **CROP-T1-02 preview = bàn:** so pixel preview với hình vuông crop kỳ vọng ở focal lệch (-1,0), (1,0) và center; tranh `full` preview/bàn vẫn toàn ảnh như cũ.
3. **CROP-T1-03 focal biên:** x=-1 lấy mép trái, x=1 mép phải, y tương tự cho tranh dọc, vắng focal = giữa, focal ngoài [-1,1] bị clamp ở loader; `full` bỏ qua focal cho bàn/preview dù focal khác 0 (bắt rò cờ crop).
4. **CROP-T1-04 tab/biên:** tranh liên tục qua biên mảnh và qua tab trong crop; mảnh biên không lộ pixel ngoài S; offset crop khác 0 không làm lệch dst (ca bắt lỗi quên trừ `S.left/S.top`).
5. **CROP-T1-05 save cũ:** ván dở tạo trước crop mở lại: mảnh đã đặt/vị trí khay/đồng hồ/tiến độ nguyên vẹn, chơi tiếp và đặt mảnh được.
6. **CROP-T1-06 dữ liệu:** manifest khớp bảng Paul đã duyệt từng tranh (lớp + focal); mọi `focal_crop` chứa 100% bbox trong bảng theo công thức §2.2.1; không tranh `exception` nào mang `focal_crop`; `jigsaw_framing` lạ bị bác ở validator và loader.
7. **CROP-T1-07 bề mặt:** light và dark, dọc/ngang, phone/tablet — hình học bàn không đổi, chủ thể trong khung ở ca mẫu; nói rõ bề mặt nào render thật, bề mặt nào audit. Golden jigsaw sinh lại theo lệ và kê khai từng file; golden kệ chỉ đổi ở tranh focal đổi và kê khai từng file — diff golden ngoài kê khai là lỗi phạm vi.
8. **Mutant bắt buộc trước khi nộp (§12.2):** bỏ crop (toàn ảnh) đỏ; center thay focal đỏ ở ca focal lệch; preview `fill` cho tranh crop đỏ; clamp vào toàn ảnh thay vì S đỏ; quên trừ offset S ở dst đỏ; crop cả tranh `full` đỏ. Mutant xanh = test rỗng, chưa được nộp.

Nếu một test cũ đã khoá đỏ ngoài dự kiến trên, dừng xin Opus phân xử, không tự sửa-khoá.

## §5 — Nghiệm thu

- §6.1 giả lập/render + §6.2 A23 thật: Parthenon, Eiffel, Niagara, một tranh dọc, một tranh `full` gần vuông, và mọi lớp ngoại lệ theo phán quyết §2.4 — chủ thể đủ trong khung, preview khớp bàn, đặt mảnh bình thường, ván dở cũ mở lại được, cả light và dark, dọc và ngang. Mắt Paul là phán cuối; dữ liệu/tiến độ A23 giữ nguyên nếu sideload.
- Cạnh ngắn nhỏ nhất 660px: kiểm độ nét crop trên tablet trong nghiệm thu, không chỉ suy từ dp.

## §6 — Phạm vi file và cổng

Dự kiến, theo từng PR ở §7: `lib/features/jigsaw_play/jigsaw_board_painter.dart`, `lib/features/jigsaw_play/jigsaw_play_screen.dart` (chỉ truyền framing/focal + preview), `lib/services/asset_loader.dart`, `content_pipeline/manifest.schema.json` (+ validator/test pipeline nếu chạm thật), `content/manifest.json` (chỉ sau cổng bảng), test mới, golden kê khai, bảng focal đã duyệt, `harness/tests.lock`, `harness/progress.md`. PR contract này chỉ gồm chính file contract, theo lệ PR #163/#164. Opus soát quyết có cần nhánh cổng e-step CROP-1 + dòng ci.yml riêng hay test/golden/validator hiện có là đủ; phòng không tự thêm dòng CI khi chưa được phán (ci.yml nếu cần thì qua Chrome của Paul theo lệ).

## §7 — Thứ tự và điều kiện merge

1. Contract này: Opus soát → OK trên đúng head.
2. **Cổng bảng §2.5 + danh sách ngoại lệ §2.4:** Paul duyệt bảng/contact sheet và phán ngoại lệ. Cần letterbox/lưới riêng thì erratum contract qua Opus trước khi đi tiếp. Chưa xong cổng này thì không khoá test dữ liệu/manifest.
3. PR test viết trước/khoá hash (stub feat tối thiểu để biên dịch sạch theo §12.3, mutant §4.8) → Opus OK.
4. PR feat + dữ liệu manifest đã duyệt: suite xanh, diff test/lock chỉ phần kê khai, CI 5/5 trên đúng head, Opus OK + duyệt code-owner đủ 3 khoá → Claude merge. Đọc ngược byte thật sau mọi lần push qua connector, không pre-base64.
5. Xong bước: Step 9 + nghiệm thu §5, mắt Paul chấp nhận trên A23.

## §8 — Checklist §12 đã chạy cho bản nộp này

1. Không áp text verdict nào (bản đầu). 2. Mutant ghim sẵn ở §4.8 cho PR test. 3. Stub feat ghim ở §7.3. 4. Không có text Opus để kiểm lại ở vòng này; hiện trạng §1 đối chiếu code main `11876160` thật, không chép từ nháp. 5. Định nghĩa siết một cách đọc: `r`, ngưỡng đề xuất tách khỏi chốt của Paul, công thức crop/offset/clamp, bbox 100%, lớp `full`/`focal_crop`/`exception`. 6. Quyết định Paul ghi nguyên văn kèm giờ ở §0, kèm đường xác nhận của chính Paul trên GitHub nếu Opus yêu cầu.

Điểm xin Opus phán rõ: (a) ngưỡng `r ≤ 1,05` không crop; (b) trường `jigsaw_framing` thay vì suy từ focal/ngưỡng; (c) focal dùng chung thumbnail/jigsaw; (d) cần cổng e-step/ci.yml riêng không; (e) đường dẫn bảng focal đã duyệt trong repo.

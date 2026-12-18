# Contract PLAY-1 — Khay lưới hiện đủ mảnh, bàn chữ nhật tỉ lệ thật cho 54 original, snap theo ô chứa tâm

**Trạng thái 18/12/2026 tối: PR CONTRACT DRAFT, trình Opus soát. Paul đã chốt gói A + snap mới cho mọi tranh (§0.1); ba gói §0.2–§0.4 là ĐỀ XUẤT CỦA PHÒNG, Paul CHƯA phán riêng. Contract này KHÔNG merge, không viết PR test, cho tới khi Paul phán §0.2–§0.4 và duyệt §0 bằng comment của chính Paul trên đúng head (AGENT-BRIEF §12.6).** Main nền kiểm trên remote lúc soạn: `94bd90ff1e2befc048f9faab38256f979b04e897` (CROP-1 dữ liệu 71 focal_crop #176 đã merge; NO-ANALYTICS-1 #172 còn draft, chưa vào main). Code ở §1 đối chiếu trực tiếp trên main đó qua GitHub connector, không chép từ worktree cũ.

Nguồn số đo: hồ sơ phòng 17–18/12/2026 — hình học khay vuông (`geometry.py`/`geometry.json`, 10 mock), hình học original (`geometry_original.py` + `geometry-output.txt`, mock ảnh thật Westminster/Niagara/space_1_02/maps_1_18, light+dark cho Niagara). Bảng lớp tranh: `content_pipeline/crop1_framing_table.json`, sha256 `eef62e7175866b3c188e88537fc660dd1a9afc111a1b8b7f07bd00b6fea11c2a` (71 `focal_crop` / 54 `original_ratio`). Giả định chưa đo trên máy, ghi thẳng: A23 ~384×856dp, status 24 + AppBar 56, nav cử chỉ inset 0 → body dọc 384×776, ngang 856×304; panel khay cách mép 8, đệm 6, khe bàn–khay 12, bàn cách mép 8. Mọi số dp dưới đây theo giả định đó; nghiệm thu A23 (§6) là số thật cuối.

## §0 — Quyết định của Paul và điểm chờ Paul

### §0.1 ĐÃ CHỐT (nguyên văn, kèm giờ)

1. 18/12/2026 22:35 AEDT — **"PLAY-1 gói A, snap mới cho mọi tranh"**. Gói A như đã trình Paul kèm mock/số đo: giữ đúng 9/16/36 mảnh, **không ép hướng màn, không giới hạn lưới** theo tỉ lệ tranh; **bỏ trần "thân khay ≤ ô bàn" cho nhóm original** (mảnh khay được to hơn ô bàn); **snap mới = ô chứa tâm mảnh kéo + sáng ô đích trong lúc kéo**, áp **mọi tranh** (vuông, focal_crop, original — một luật); mảnh đang kéo phóng **tối đa 1,5× ô bàn**; **zoom/pan bàn chỉ xét lại nếu A23 trượt cổng ghim trước ở §6.2** (Niagara thả ≥18/20 trúng ô định, vớ mảnh ≥19/20) — không nhét zoom vào PLAY-1.
2. 18/12/2026 17:12 (CROP-1 §0 câu 10) — **"Giữ đúng 9/16/36 mảnh cho nhóm 34"**, nay áp nhóm 54: lưới g×g (g ∈ `GameConfig.gridSizes`, hiện 3/4/6) trên bàn chữ nhật, ô chữ nhật cùng tỉ lệ tranh.
3. 18/12/2026 15:57 (CROP-1 §0 câu 5) — **"Original tỉ lệ thật, không méo"**; 20:19 câu 12 — **"71 crop, 54 original theo số đo"**. Cách (i): 71 crop đã ship trước, 54 original gộp PLAY-1 (CROP-1 §2.4 mục 4, §7 mục 6 là yêu cầu tối thiểu của phần nhóm 54; contract này là contract riêng đó).

Các câu trên do phòng thuật lại nguyên văn từ chat điều phối. Theo §12.6, chúng không thay comment §0 của chính Paul trên đúng PR/head; head đổi là duyệt lại. Câu sẵn dán ở §8.

### §0.2 CHỜ PAUL PHÁN — gói hình học chung (đề xuất phòng, chưa chốt)

Phòng đề xuất, Paul duyệt gộp hoặc bác từng điểm: (a) khay **tai chồng tai** (chỉ tai đè tai, thân không bao giờ chồng thân) thay không-chồng/thu-bàn — A23 dọc vuông 36 mảnh thân 46,6dp, bàn giữ 352, chạm 58,1×58,0; (b) ngang **giữ AppBar, bàn vuông 288 có lề** (ô 48,0) — nói thẳng là **nhỏ hơn code hiện tại 304** (ô 50,7, bàn chạm mép body), đổi lấy lề + khay 536×288 hiện đủ 36; không bỏ AppBar, không chrome mới; (c) tablet **trần bàn 640** + nguyên tắc "bàn không nuốt khay" làm luật chung theo tỉ lệ (§2.3 — trần tuyệt đối 640 không áp mù lên PC); (d) ngang original: bàn lớn nhất sao cho chạm khay ≥48dp từng chiều và `gm(thân khay) ≥ 0,85·gm(ô bàn)` (Westminster A23 ngang → bàn ~405, ô 67,5×27,8, thân khay 57,5×23,7; số kiểm lại bằng script 18/12: 405 cho tỉ số gm 0,853, 410 tụt 0,831); (e) tai ô chữ nhật theo **trung bình nhân** §2.5 (Paul đã nhìn mock theo luật này, nhưng chưa phán riêng công thức).

*Paul phán: ______*

### §0.3 CHỜ PAUL PHÁN — gói hành vi khay (đề xuất phòng, chưa chốt)

(a) Ván mới **gom màu**: sáng→tối, trong dải sáng thì ấm/lạnh; **không tách mảnh viền** ở v1; một thảm duy nhất. Mock hiện có là sáng→tối thuần — ấm/lạnh chưa có mock riêng, Paul muốn nhìn trước thì phòng dựng trước khi ghim. (b) Ô trống **chấm giấy mờ**, không mảnh ma; **chỉ dồn khi trống cả một track** (hàng/cột theo trục lưới), kèm cổng mô phỏng §5 — mô phỏng chết thì trình lại, không ship cơ chế chết. (c) **Nâng mảnh kéo trên ngón**: cơ chế ở §2.6, số (ứng viên quanh 32dp) **hoãn khoá tới probe A23**, tay Paul chọn. (d) Thứ tự khay **bền qua save** (cơ chế save hiện có đã lưu nguyên hoán vị); **ván cũ giữ thứ tự cũ**, chỉ ván mới gom màu; không migration. (e) So le tổ ong chỉ dùng khi **thắng đo**; lưới đều thắng thì dùng lưới đều (đo thật so le chỉ +3% dọc / +6% ngang, vài ca lưới đều nhỉnh hơn). (f) Bắt mảnh khay **không còn long-press** (long-press hiện tại chỉ để phân biệt cuộn dải; hết cuộn thì kéo sau ngưỡng trượt, chạm ngắn vẫn là tap) — đây là hệ quả hành vi phải Paul biết, không lọt như chi tiết cơ học.

*Paul phán: ______*

### §0.4 CHỜ PAUL PHÁN — máy nhỏ / split-screen / text scale 200% (đề xuất phòng, chưa chốt)

Thứ tự suy giảm ngoài phong bì §2.4: **hiện đủ + không cuộn giữ trước**, thân mảnh nhỏ đi, chạm <48dp là thứ cuối cùng hy sinh và **kê khai từng ca** trong PR test; không âm thầm bật lại cuộn. Preview giữ phủ đúng rect bàn, không phủ khay.

*Paul phán: ______*

## §1 — Hiện trạng kiểm từ code main `94bd90ff` (không phải worktree cũ)

- **Một nguồn hình học** `lib/features/jigsaw_play/jigsaw_layout.dart` (bất biến I4 LAND-1): `jigsawLayoutFor(body, gridSize)` → `boardSide`/`cell` vô hướng, ngưỡng khay cạnh `H < W+88` (dẫn xuất từ dải 112dp cũ), dọc bàn `W−32` + dải cuộn 112, ngang bàn `min(H, (W−24)·g/(g+1))` + cột cuộn rộng một ô, `slotRect(slot, trayScroll)`/`maxTrayScroll`. **Layout hiện không nhận ảnh/tỉ lệ**: screen tính layout trong `LayoutBuilder`, còn `_uiImage` decode bất đồng bộ sau (`didChangeDependencies`), đồng hồ bắt đầu khi ảnh decode lần đầu, lỗi decode thì painter vẽ màu phẳng. PLAY-1 phải ghim đường tỉ lệ trước/sau decode (§2.2), không giả định ar có sẵn lúc build đầu.
- **Framing**: `enum JigsawFraming { full, focalCrop }` (`asset_loader.dart`); `"original_ratio"` hiện bị loader ném `FormatException`, schema `manifest.schema.json` chỉ nhận `full|focal_crop`. 71 tranh đã `focal_crop`, 54 còn `full` (méo vuông) đúng như CROP-1 cách (i). `PuzzleAsset` không mang w/h ảnh.
- **Painter** `jigsaw_board_painter.dart`: `_srcDst(pieceId, origin, cell)` tính nguồn S (toàn ảnh / vuông crop), tai nguồn `kTabDepth` ô **mỗi trục**, clamp vào S, đích theo một `cell` vô hướng; khay vẽ `kTrayShapeScale = 1/1,4` quanh tâm ô dải; mảnh kéo cỡ ô bàn tại `_dragCenter`; hint/selection theo silhouette; **không có target highlight**. Cổng S3-08 trong `tool/check_e_step.sh` đang grep bắt buộc chuỗi `kTrayShapeScale` trong painter — bỏ cơ chế này là erratum cổng có kê khai (§7).
- **Tai** `piece_path.dart`: `s = cellRect.width` cho cả 4 cạnh (sâu 0,20, đầu 0,32, cổ 0,18 của `s`; cạnh đứng cũng dài `s`). Ô chữ nhật đưa thẳng vào sẽ vỡ: tai sâu 0,20·rộng = 48% chiều cao ô Westminster dọc. Cache path key `(seed, gridSize, cell)`.
- **Snap cũ**: `Board.snapTarget(x, y, toleranceRatio)` (`lib/engine/jigsaw/board.dart`, E2) — tâm mảnh theo đơn vị ô, ô gần nhất theo Euclid nếu khoảng cách ≤ `snapToleranceRatio = 0,2` (`config/game_config.json`, đọc ở `lib/app.dart` `_snapToleranceRatio()`, mặc định 0,2; screen nhận tham số, mặc định 0,2). Chuẩn hoá hai trục cho ô chữ nhật thì dung sai dọc Westminster 6×6 = **4,8dp**, Niagara **5,4dp** — điểm nghẽn số 1, và là lý do §0.1 đổi luật. `_dragCenter` = điểm ngón + `_grabOffset` (tâm mảnh lúc bắt trừ điểm chạm), chưa có độ nâng.
- **Cử chỉ hiện tại** (`jigsaw_play_screen.dart`): mảnh bàn kéo ngay; mảnh khay phải **long-press**, di chuyển >18dp trước long-press thì thành cuộn khay; tap ≤18dp = chọn mảnh / đặt mảnh đã chọn vào **ô trống chứa điểm chạm** (floor, không snapTarget; tap không bao giờ đặt lên ô bận). Thả mảnh bàn lên khay = `UnplacePiece`; thả lên ô bận qua `PlacePiece` = swap (S3-07). Hint sáng silhouette ô nhà của mảnh chưa đặt đầu tiên theo thứ tự khay, 1200ms. Semantics: node ô trống + node mảnh theo rect layout, số `TrayOrder.indexOf+1`. Preview `Opacity 0,7` trên `boardRect` (cover+focal cho crop, fill cho full). AppBar `kToolbarHeight`, Preview/Hint/Sound.
- **Save** (`progress_dao.dart`, SAVE-1): khoá `(imageId, gridSize)`, `placed` = `Board.toMap()` (gridSize + map mảnh→[row,col]), `tray_order` = nguyên hoán vị JSON, `elapsedMs`; **không lưu hình học/framing/tỉ lệ**. `tryDecodeInProgressSave` kiểm hoán vị/độ dài/grid, hỏng → null (fail-soft, ván mới). Đây là chứng cứ §2.4.3 của CROP-1 nhánh (a): ván dở 54 tranh mở lại được trên bàn chữ nhật, không migration — test vẫn phải chứng minh (§4). Ván mới hiện `TrayOrder.shuffled` trong `initState`, **trước khi ảnh decode** — gom màu (§0.3) vì vậy cần đường chia bài sau decode ghim rõ (§2.7). `GAME_SEED` (Maestro) hiện gieo rng xáo trộn.
- **Ramp/masterpiece**: mặc định theo vị trí manifest (`rampDefaultGridSize` ở shell, 1–8→3, 9–17→4, ≥18→6), masterpiece khoá lưới lớn nhất ở ModeSelect (SA-MP-4). Ca bị ép duy nhất: **Niagara `landmarks_1_24` 6×6, ô dọc 58,7×27,2dp**. Westminster `landmarks_1_08` vị trí 8 mặc định 3×3 (ô 117,3×48,4); 6×6 ô 58,7×24,2 là người chơi tự chọn — đã cho chọn thì phải chơi được.
- **Cổng SAVE-1** trong `check_e_step.sh` chặn diff nhánh chạm `lib/engine/`, `content/` (trừ đúng `content/manifest.json`), `config/`, `.maestro/` (trừ một file MENU-1). PLAY-1 chạm `board.dart` (snap) và có thể `config/game_config.json` → erratum lọc cho đúng file, theo CROP-1 §7 mục 6(e) (§7).

### Số đo quyết định (A23 dọc 6×6, bàn vừa khung 352; từ `geometry-output.txt`)

54 original: 47 ngang (w/h 1,15–2,42), 7 dọc (0,60–0,84), trung vị 1,32. Bảng CROP-1 lưu `r` = cạnh dài/cạnh ngắn — `space_1_02` 962×1600 là w/h **0,601**, không phải 1,66; runtime cấm dùng `r` thay w/h. Chỉ 3/54 có chiều ô nhỏ nhất <32dp ở 6×6 dọc; 4×4 chỉ Westminster <40dp (36,3); 3×3 không tranh nào <40dp.

| Tranh | w/h | Bàn dọc 6×6 | Ô bàn | Thân khay | Chạm khay |
|---|---|---|---|---|---|
| Westminster `landmarks_1_08` | 2,424 | 352×145,2 | 58,7×24,2 | 85,9×35,4 (3×12) | 122,7×50,2 |
| Niagara `landmarks_1_24` (masterpiece) | 2,153 | 352×163,5 | 58,7×27,2 | 74,8×34,7 (4×9) | 92,0×64,9 |
| Horse Fair `a1p2` | 2,073 | 352×169,8 | 58,7×28,3 | 74,6×36,0 | 92,0×64,2 |
| Heart of the Andes `landscapes_1_08` | 1,820 | 352×193,4 | 58,7×32,2 | 73,8×40,6 | 92,0×61,6 |
| Harmonia `space_1_02` | 0,601 | 211,6×352 | 35,3×58,7 | 31,7×52,8 (6×6) | 61,3×66,0 |
| Noah's Ark `a1p23` | 1,584 | 352×222,2 | 58,7×37,0 | 68,5×43,2 | 92,0×58,4 |
| Thường `maps_1_18` | 1,399 | 352×251,7 | 58,7×41,9 | 57,9×41,4 (5×8) | 73,6×62,0 |

Ép ngang panorama đã đo và bị số bác (nền của gói A): Westminster 6×6 ngang bàn 405 thì thân khay tụt 85,9×35,4 → 57,5×23,7; bàn 480 → 46,7×19,3; bàn 540+ chạm ≥48 hai chiều bất khả thi cho 36 mảnh. Dọc là hướng chính của panorama vì khay nhận chiều cao bàn nhường lại; ngang vẫn phải đúng và chơi được, không ép, không gợi ý xoay. Tablet dọc Westminster ô 106,7×44,0; PC 1280 ô 114,7×47,3; iPhone 390 dọc ô 59,7×24,6 (như A23).

## §2 — Hành vi sau bước

### 2.1 Định nghĩa chặt (một cách đọc)

- **Body** = vùng dưới AppBar sau SafeArea, từ constraints thật. Hình học là hàm thuần của `(body, gridSize, framing, ar, tập mảnh còn trong khay)`; **cấm hằng số theo tên máy**. Một nguồn hình học duy nhất (I4 giữ nguyên): painter, hit test, semantics, Preview, target highlight cùng đọc một object; cấm bản sao số học thứ hai.
- **ar** = `w/h` của ảnh `play.webp` đã decode cho `original_ratio`; `ar = 1` cho `focal_crop`/`full` (bàn vuông như hiện tại). Không hằng số theo tranh, không đọc `r` của bảng.
- **Thân mảnh** = rect mang ảnh chưa kể tai; **vùng chạm** = rect ô khay (pitch rect), không gắn vào hình mảnh. **Chạm ≥48dp** = mọi ô có mảnh có rect nằm trọn trong body, rộng ≥48−0,001 và cao ≥48−0,001 từng chiều, các rect pairwise không chồng. **Không cuộn** = không scrollable/offset/cử chỉ vuốt khay; mọi mảnh chưa đặt có thân nằm trọn trong panel ở mọi thời điểm kể cả giữa animation dồn. `eps = 0,5dp` chỉ cho assert hình học suy ra, không mượn để qua chuẩn 48.
- `gm(rect) = sqrt(rộng·cao)`. Bàn original đúng tỉ lệ: `|bw/bh − ar|` trong dung sai suy từ 0,5dp mỗi cạnh, test ghim công thức chứ không ghim số đã làm tròn.

### 2.2 Tỉ lệ ảnh và trạng thái trước decode

Layout nhận `ar` tường minh. Tranh `original_ratio` chưa decode xong: **không vẽ bàn vuông rồi nhảy** — màn chơi giữ trạng thái chờ ảnh hiện có (không mảnh tương tác được, đồng hồ chưa chạy như hiện tại), layout chữ nhật tính khi có kích thước ảnh thật; decode lỗi thì giữ đường fail-soft hiện tại (màu phẳng, không crash) với `ar` dự phòng kê khai trong PR test, không bịa tỉ lệ theo tranh. Vuông/crop không đổi đường hiện tại. Nếu feat chứng minh lấy được kích thước ảnh trước decode đầy đủ bằng API thật của SDK, được dùng, nhưng phải có test ca chờ/lỗi; không thêm w/h vào manifest trong bước này trừ khi Opus phán cần và kê khai diff dữ liệu.

### 2.3 Bàn và panel (công thức ứng viên — cổng quét §5 trước PR test)

Hằng số có tên, một chỗ: lề bàn/panel 8, đệm panel 6, khe 12 (giả định draft; đổi số nào là đổi mọi số §1). Ngưỡng xếp ứng viên: **khay cạnh khi `W > H`**, còn lại xếp dọc — thay `H < W+88` vì cơ sở 112dp đã mất; ngưỡng **không phụ thuộc tranh/ar** (cùng một máy không nhảy bố cục theo tranh). Bảng quét §5 phải kiểm dải gần vuông/split-screen; ngưỡng không đứng được thì dừng trình lại, không tự xoay trong feat.

- **Xếp dọc:** khung bàn `F = min(W−32, 640, 0,62·H)` (640/0,62 theo §0.2(c) nếu Paul duyệt; A23 F=352, tablet 834×1032 F≈640, iPhone 358). Bàn là rect tỉ lệ `ar` lớn nhất trong `F×F`, căn giữa ngang, mép trên 8; **khay lấy toàn bộ chiều cao còn lại**, không khoảng chết. Tranh dọc không kéo bàn cao hơn khung (`space_1_02` bàn cao 440 cho ô to hơn nhưng thân khay tụt 31,7×52,8 → 24,3×40,4 — không đáng).
- **Xếp ngang, vuông/crop:** `S = min(H−16, 0,575·W)` (A23 288 theo §0.2(b); tablet 1112×754 ≈639; PC 1280×720 = 704 — không bị trần 640 thu bàn). **Original:** cao bàn ≤ `H−16`; bàn lớn nhất đúng `ar` thoả chạm khay ≥48 trong phong bì và `gm(thân khay) ≥ 0,85·gm(ô bàn)` (§0.2(d)); tranh dọc ngang máy bị chặn bởi chiều cao (`space_1_02` bàn 173×288, ô 28,9×48 — tệ hơn dọc, chấp nhận, không ép hướng). Tìm bàn lớn nhất bằng thuật toán xác định (không vòng lặp phụ thuộc khung hình), chi phí đo ở §2.10.
- Công thức trên là **ứng viên ghim để quét**, chưa phải số đã chứng minh mọi bề rộng. Điều kiện trước PR test (§5): bảng quét liên tục `body × ar ∈ [0,55, 2,5] × g`, assert đơn điệu (màn to lên bàn không nhảy ngược ngoài điểm đổi lưới kê khai), khay chứa đủ ô hợp lệ trong phong bì, và tái tạo các ca §0/§1 hoặc giải trình từng chênh lệch.

### 2.4 Phong bì và suy giảm

Phong bì đạt đủ chuẩn (hiện đủ + không cuộn + chạm ≥48 + thân không chồng) định nghĩa bằng quét §5, tối thiểu bao: A23 dọc/ngang (cử chỉ + nav 3 nút), iPhone 390×844 hai chiều, tablet 834×1112 hai chiều, PC 1280×800, text scale 1,0/1,3/2,0 ở ca điện thoại. Nav 3 nút A23 đã có số draft vẫn đạt ≥48 (dọc khay 368×348, tai chồng tai thân 43,1; ngang thân 47,2 chồng tai) — không dùng nó làm cớ bật cuộn. **Text scale 200% chưa đo**: kiểm kê AppBar thật làm gì ở 2,0 (giãn/cắt/tràn) là hồ sơ §5; hình học là hàm của body thật nên khay tự co, điều phải chứng minh là chuẩn nào còn giữ và Preview/Hint/Sound còn chạm ≥48. Ngoài phong bì: thứ tự suy giảm §0.4 nếu Paul duyệt, mọi ca tụt chuẩn nằm trong bảng kê khai PR test.

### 2.5 Khay lưới và tai mảnh

Thuật toán chọn lưới, cho panel trong, `n` = tổng số mảnh ván (ô trống giữ chỗ), ô bàn, `ar`:

1. Ứng viên: mode {lưới đều, so le hàng, so le cột} × số cột hợp lý; hàng = `ceil(n/cột)`. Tai chồng tai theo §0.2(a); **thân-thân không bao giờ chồng, mọi mode**. Phương trình pitch từng mode (gồm tai lọt khe khi so le: khe phải > bề rộng tai, assert chứ không giả định) ghim trong hồ sơ §5 trước PR test — nháp draft chỉ kiểm mô hình vuông + lưới đều chữ nhật, không trình phương trình so le chữ nhật chưa kiểm như đã xong.
2. **Lọc cứng trước tối ưu:** chạm ≥48 từng chiều (trừ suy giảm §2.4), mọi rect trong panel, thân trong panel. Bài học draft: tối ưu thân trước cho A23 dọc 5×8 thân 42,4 nhưng chạm 46,4 — app cấm lặp lại thứ tự đó; mutant bắt buộc.
3. Tối đa `gm(thân)`; hoà trong 1dp của tốt nhất thì chạm nhỏ nhất lớn hơn thắng, rồi ít ô thừa, rồi thứ tự mode xác định ghim ở PR test (ca thật: Niagara 3×12 chạm 122,7×48,7 và 4×9 chạm 92×64,9 gần cùng thân — phải chọn 4×9). Cùng input → cùng lưới; nhiễu body ±1dp không nhảy lưới trừ điểm ghim.
4. Trần thân: **original không trần ô bàn** (§0.1); vuông/crop giữ trần ô bàn trừ khi §0.2 đổi. Trần dồn cuối ván cho original đề xuất **1,6× ô bàn từng chiều** để mảnh không phình vô lý ở 3×3/khay gần trống — số đề xuất, kiểm bằng mô phỏng §5 trước khoá. Pitch giãn lấp panel; thân chạm trần thì căn giữa cụm, ngưỡng giãn tối đa đo ở 9/16 mảnh và cuối ván, không bịa số ở đây.

**Tai ô chữ nhật** (§0.2(e)): `u = sqrt(cellW·cellH)`; sâu tai `0,20u`, đầu `0,32u`, cổ `0,18u`, tâm cạnh thật, độ dài cạnh là cạnh thật, điểm điều khiển Bézier hiện tại (0,22/0,05) cũng theo `u`. Vuông thì `u = cell` → **không đổi hình học hiện tại**. Westminster dọc tai 7,5dp (31% chiều cao ô) thay 11,7dp (48%) theo chiều rộng hay 4,8dp gần mất tai theo chiều nhỏ. Painter nguồn: tai ngang `0,20u/cellW` ô, tai dọc `0,20u/cellH` ô, clamp trong S; hai mảnh kề khớp tai/lõm chính xác, ảnh liên tục qua tai. Cache path key đổi `cell` → `(cellW, cellH)`. Khay/mảnh kéo dùng cùng luật theo thân của chúng (tai tỉ lệ theo thân, không theo ô bàn).

### 2.6 Kéo-thả, snap mới, ô đích (§0.1 — mọi tranh)

- Bắt chạm theo **ô khay**, không theo hình mảnh: tai mảnh kề đè lên ô này thì chạm vào đó chọn **chủ ô**. Z-order vẽ xác định, ổn định. Long-press khay bỏ theo §0.3(f) nếu Paul duyệt: kéo bắt đầu sau ngưỡng trượt hiện có (18dp), tap ≤18dp giữ nguyên luật tap; mảnh bàn như hiện tại.
- Mảnh kéo: tỉ lệ `ar`, hệ số so ô bàn = `clamp(gm(thân nguồn)/gm(ô bàn), 1,0, 1,5)` — tức không nhỏ hơn ô bàn (giữ hành vi vuông hiện tại), không vượt 1,5× (§0.1); mảnh từ bàn = 1,0. Nổi trên ngón: tâm thị giác = điểm ngón + grabOffset − `(0, L)`, `L` là độ nâng dọc duy nhất, số khoá sau probe A23 (§0.3(c); ứng viên 0/16/32/48dp, định nghĩa này là định nghĩa đo, không còn hai cách đọc "32dp từ đâu"). Bóng theo ngôn ngữ hiện có; ô gốc hiện chấm giấy trong lúc kéo.
- **Ô đích = ô chứa tâm thị giác mảnh kéo** nếu tâm nằm trong rect bàn **nới 12dp mỗi phía**; tâm trong vùng nới thì kẹp về bàn rồi floor theo `(cellW, cellH)` (ô nửa-mở, mép phải/dưới thuộc ô cuối); ngoài vùng nới thì không đích. **Ô đích sáng viền trong lúc kéo, đúng ô sẽ đặt, bất kể đúng/sai và bất kể ô bận/trống — không lộ đáp án.** Highlight và thả dùng **cùng một hàm đích** của nguồn hình học duy nhất, không hai công thức. Màu/độ dày viền từ token hiện có, đo pixel light+dark (§4); không token mới nếu chưa có lý do đo được.
- Thả có đích: qua cùng `PlacePiece` (ô bận = swap S3-07, thông báo/âm SNAP-1/SOUND-1 không đổi). Không đích mà tâm trong panel khay và mảnh từ bàn: `UnplacePiece` như hiện tại; **bàn nới 12dp thắng khay** khi hai vùng chạm nhau (khe là 12). Còn lại: mảnh về đúng ô của nó, không đổi thứ tự. Animation về ô: thời lượng ghim ở PR test sau khi nhìn thật, không bịa ở đây.
- `snapToleranceRatio` 0,2 **không còn là luật thả** ở bất kỳ đường nào; không để hai luật cùng sống. Số phận khoá config/tham số screen/`Board.snapTarget` (xoá hay giữ chết) xin Opus phán ở vòng này, theo kiểm kê test khoá §4 — phòng khuyến nghị xoá đường dùng và erratum E2 tường minh, không giữ luật chết lặng lẽ. Tap-to-place giữ nguyên (ô trống chứa điểm chạm, chỉ đổi `cell` → `(cellW, cellH)`); Hint viền silhouette chữ nhật; gỡ mảnh, thắng, đồng hồ không đổi hành vi.

### 2.7 Thứ tự màu, ô trống, dồn (§0.3 — chờ Paul)

- **Sinh thứ tự ván mới, một lần, sau khi ảnh decode** (code hiện chia bài trong `initState` trước decode — feat phải dời điểm chia bài ván mới tới lúc có pixel, ván restore không chờ màu): màu trung bình từng mảnh từ **vùng thân trong nguồn S** (crop thì trong vuông crop, không toàn ảnh; không gồm tai). Công thức ứng viên để Opus soát: `Y = 0,2126R+0,7152G+0,0722B` trên sRGB trung bình, ấm `= R−B`, dải sáng cỡ `gridSize` mảnh, hoà thì `pieceId` tăng dần. Chưa kiểm ngoài mock: trước khi ghim phải chạy trên tranh thật (trời nhạt, biển, đêm, ít tương phản, bản đồ) và nhìn kết quả; tranh gần đơn sắc suy giảm êm (thứ tự ổn định, không lỗi). Decode lỗi/không pixel: dự phòng `TrayOrder.shuffled` với rng hiện có (giữ `GAME_SEED` cho đường dự phòng; flow Maestro nào phụ thuộc thứ tự xáo trộn phải kê khai ở PR test). Tính màu không chặn khung hình đầu; thời gian nằm trong phép đo mở màn §2.10. Engine `TrayOrder` giữ thuần: màu tính ở tầng có ảnh, engine nhận hoán vị.
- **Ô trống:** chấm giấy mờ tại tâm ô, màu suy từ token với alpha ghim bằng đo pixel hai mode (bài học SHELF-VIS-1: alpha cố định hành xử khác light/dark — test đo độ hiện thật). Chạm ô trống không vớ mảnh kề.
- **Dồn:** track theo trục lưới đang dùng; chỉ track trống **toàn bộ** mới bỏ, tính lại thân với track còn lại, giữ vị trí tương đối và ô trống trong track còn lại, trần §2.5, animation ~350ms ứng viên (ghim sau khi nhìn thật). Hệ quả bắt buộc: (a) gỡ mảnh về khay khi track đã dồn mất → track hiện lại, thân co lại; (b) trạng thái dồn **dẫn xuất** từ tập mảnh còn lại, không lưu save; (c) không dồn giữa lúc đang kéo; (d) mở ván dở nhiều track trống → áp một lần, không animation dây chuyền.

### 2.8 Preview, bề mặt khác, semantics, light/dark

Preview phủ đúng rect bàn chữ nhật: original toàn tranh đúng tỉ lệ (fill trên bàn đã đúng tỉ lệ = không méo), crop như hiện tại, mờ 0,7 giữ nguyên; không phủ khay. Completion/Words/ModeSelect hiện `contain` toàn tranh (CROP-1 §1); shelf/thumbnail focal riêng — **kiểm kê trước PR test** bề mặt nào còn vuông-méo cho 54 tranh; PLAY-1 chỉ sửa màn chơi + preview, bề mặt khác nếu méo thì kê khai việc riêng trình Paul, không lặng lẽ mở phạm vi. Semantics: node mảnh = rect chạm thật, node ô trống = ô chữ nhật thật, số/nhãn ổn định như hiện tại, ô trống khay không tạo node ma; TalkBack không phụ thuộc cỡ ô. Light+dark là công dân hạng nhất (luật Paul 15/12): panel, chấm giấy, viền đích, bóng, viền mảnh đo kết quả nhìn thấy cả hai mode, không assert token thay pixel; tranh không bị veil trong khay.

### 2.9 Dữ liệu và ván dở cũ

Mở `"original_ratio"` trong **cùng PR feat với runtime vẽ được nó** (CROP-1 §2.6): schema, validator, loader, test nhận/bác đổi cùng lúc; manifest đổi **đúng 54 tranh** theo bảng khoá ở đầu file, kê khai từng tranh, 71 crop và focal sẵn có không đụng (8 tranh original có focal thumbnail giữ nguyên). Giá trị lạ vẫn lỗi cứng. **Không migration**: ván dở cũ (đang méo vuông) mở lại thành bàn chữ nhật, cùng grid/placed/`tray_order`/đồng hồ; tiến độ/unlock/best nguyên. Đây cũng là lý do không giới hạn lưới. Save hỏng giữ fail-soft. Không đổi schema Drift.

### 2.10 Hiệu năng

Một lần decode dùng lại cho khay/bàn/mảnh kéo/màu (không decode lại khi nhấc/dồn); kéo một mảnh không vẽ lại toàn bộ nếu tách được bằng `RepaintBoundary` mà không phá I4; không filter/shader bị cổng LAND-1 cấm. **Ngưỡng số chưa ghim vì chưa có baseline**: đo baseline màn chơi hiện tại trên A23 trước feat (mở màn, frame time khi kéo, bộ nhớ ảnh), PR test ghim "không tệ hơn baseline quá X" với X có lý do — cấm ghim ms bịa.

## §3 — Ngoài phạm vi

Zoom/pan (chỉ xét lại nếu trượt §6.2), ép hướng, giới hạn lưới, gợi ý xoay panorama, tách viền nếu §0.3 không chọn, chrome/AppBar mới, Preview phủ khay, tranh-khay, Words/Daily/Mystery/Custom Photo, sửa shelf/completion ngoài kiểm kê §2.8, token/font/asset mới, migration, iOS nghiệm thu máy (hình học vẫn đúng ở bề rộng iPhone), đổi số mảnh/nhãn ModeSelect, luật thắng/RAMP-1/unlock.

## §4 — Test viết trước, khoá hash, mutant, blast radius

Đo **kết quả thật — rect, hit test, pixel, trạng thái ván** — không đếm lệnh hay assert cơ chế (SHELF-VIS-1, SNAP-1). ID `PLAY-T1-xx` khai đúng một lần; file test mới riêng (hình học thuần + widget + dữ liệu) để hạn chế sửa test khoá; stub feat tối thiểu cho PR test biên dịch sạch (§12.3). Nhóm ca tối thiểu, PR test đánh số và ghim từng ca:

1. **Hình học quét + danh nghĩa:** `ar × body × g` (§2.3/§2.4) — bàn đúng ar, hiện đủ ô, chạm ≥48 trong phong bì, rect pairwise không chồng, thân-thân không chồng kể cả chồng tai, thân trong panel, không offset cuộn trong API mới; ca Westminster/Niagara/space/thường/vuông khớp công thức; ngưỡng xếp không phụ thuộc ar.
2. **Chọn lưới:** A23 dọc không chọn 5×8 chạm 46,4; Niagara chọn 4×9 không 3×12; tie-break ổn định; lưới đều được chọn khi thắng thật.
3. **Pixel không méo:** ảnh tổng hợp biết trước, lấy mẫu pixel mảnh so nguồn ở ar 2,42/0,60; toàn tranh không mất mép; tai kề khớp, ảnh liên tục qua tai; vuông hồi quy hình học như cũ; preview khớp bàn cả ba lớp.
4. **Snap mới mọi tranh:** tâm trong từng ô (kể cả ô cao 24,2dp, sát mép, mép phải/dưới) → đúng ô; trong nới 12dp → ô mép; ngoài → không đặt; ô bận → swap; viền đích đúng ô sẽ đặt ở cùng một trạng thái kéo (đo pixel viền + kết quả thả); đích theo tâm thị giác gồm độ nâng, không theo điểm ngón (ca biên ngón/tâm khác ô); tap giữ luật cũ.
5. **Hit test thật trên widget:** tâm và góc trong từng rect ô chọn đúng mảnh; ô trống không chọn; vùng tai chồng chọn chủ ô; ô sát mép chạm trọn; qua gesture thật, không gọi hàm hình học rồi tự khẳng định.
6. **Kéo-thả/dồn:** cỡ mảnh kéo theo §2.6 (vuông = ô bàn, original ≤1,5×), độ nâng đúng định nghĩa đã khoá; thả sai về đúng ô; trống một phần track không gì di chuyển; trống cả track dồn đúng một lần, trần giữ; gỡ mảnh track hiện lại; mở ván dở không animation dây chuyền; Hint/SNAP-1 hook không hồi quy.
7. **Màu/thứ tự/save:** ảnh tổng hợp (phẳng, hoà, đơn sắc, crop lệch focal) → hoán vị đúng công thức, xác định; ván mới gom màu, ván cũ giữ thứ tự; save dựng sẵn 6×6 Westminster/Niagara mở lại đúng placed/thứ tự/đồng hồ trên bàn chữ nhật, chơi tiếp được; xoay máy không đổi thứ tự; decode lỗi dự phòng không crash.
8. **Dữ liệu:** manifest đúng 54/71 theo bảng khoá, focal 8 tranh original nguyên, framing lạ lỗi cứng ở loader+validator, `original_ratio` chỉ nhận từ bước này.
9. **Pixel light+dark + golden:** chấm giấy thấy được mà không giả mảnh (tương phản hai phía, ngưỡng ghim PR test), viền đích thấy được cả hai mode, không veil, mảnh khay là ảnh đúng mảnh. Golden mới: Westminster dọc+ngang, Niagara light+dark, space_1_02, tranh thường, vuông dọc/ngang, giữa ván ô trống+đã dồn, tablet; golden cũ màn chơi sinh lại có kê khai từng file, diff golden ngoài màn chơi là lỗi phạm vi.
10. **Semantics/scale/nav:** node đúng số/rect sau đặt/dồn; scale 1,0/1,3/2,0 không exception, nút AppBar chạm được; body nav 3 nút đạt chuẩn.

**Mutant bắt buộc trước khi nộp (§12.2), mỗi mutant đỏ đúng ca:** bỏ lọc chạm ≥48; thân chồng thân một ít; hit test theo hình mảnh; snap 0,2 cũ; đích theo điểm ngón; highlight lệch một ô so với thả; dùng `r` cạnh-dài thay w/h (space thành tranh ngang); tai theo `width`; trần khay = ô bàn cho original; preview vuông; dồn từng mảnh; xáo lại thứ tự khi restore; chấm giấy alpha 0 ở dark; bật lại cuộn/offset ẩn; gán `original_ratio` lệch bảng.

**Blast radius thật (main `94bd90ff`):** lib — `jigsaw_layout.dart`, `jigsaw_play_screen.dart`, `jigsaw_board_painter.dart`, `piece_path.dart`, `lib/engine/jigsaw/board.dart` (snap), `lib/app.dart` (đường tolerance), `asset_loader.dart`, có thể `config/game_config.json`, file màu mới ở tầng có ảnh; dữ liệu — `content/manifest.json` 54 dòng, `manifest.schema.json`, validator. Test khoá chạm thật, chạy lại và kê khai từng ca đỏ: `jigsaw_landscape_test.dart` (hình học LAND-1 cũ — chắc chắn có ca erratum), `jigsaw_play_test.dart`, `jigsaw_restore_test.dart`, `jigsaw_crop_test.dart`, `jigsaw_shape_paint_test.dart`, `piece_path_test.dart`, `snap_feedback_test.dart`, `sound_hook_test.dart`, `test/engine/jigsaw/{snap,board,place_piece,unplace_piece,tray_order}_test.dart`, integration `jigsaw_snap_test.dart`/`jigsaw_tap_place_test.dart`/`perf_*`, flow đi qua màn chơi (completion/ramp/unlock/shelf-continue), pytest manifest. Ca cũ đỏ ngoài kê khai → dừng xin Opus phân xử. Contract erratum: LAND-1 (khay, ngưỡng, cuộn), S1-04 §8, E2 (snap), E3 (thứ tự khay), S3-08 §4–§5 (tai, `kTrayShapeScale`), S2-02 (cử chỉ khay/long-press nếu §0.3(f) duyệt), CROP-1 §2.6/§7 mục 6 (mở original), SAVE-1 §8 (lọc diff). PR test liệt kê điều khoản nào thay, điều khoản nào giữ.

## §5 — Cổng trước PR test

1. Paul phán §0.2–§0.4 + comment §0 của chính Paul trên đúng head; mock bổ sung nếu Paul cần nhìn ấm/lạnh hay ca nào khác.
2. Hồ sơ số: công thức §2.3 + phương trình pitch §2.5 + bảng quét phong bì (gồm ar, text scale 2,0, nav 3 nút, split-screen, iPhone ngang, tablet/PC 9/16) + mô phỏng dồn (thứ tự ngẫu nhiên có seed/theo màu/khung trước/theo vùng × ca máy chính × 36/16; thân theo số mảnh còn lại, số lần dồn, so trần lý thuyết) + baseline hiệu năng A23 + kiểm kê bề mặt §2.8 và test khoá §4. Thiếu hồ sơ nào thì PR test chưa mở.
3. Probe A23 (bản tạm không vào main, không đụng dữ liệu): độ nâng `L`, vớ mảnh tai chồng tai cỡ thật, snap mới ở Niagara — tay Paul chọn số, mock màn hình khác không thay A23.

## §6 — Nghiệm thu

- **6.1 Render/audit:** phone dọc/ngang, tablet dọc/ngang, PC, bề rộng iPhone; light+dark; 9/16/36; đầu/giữa/cuối ván; nav 3 nút, text scale 2,0. Nói rõ bề mặt nào render thật, bề mặt nào chỉ audit số (lệ iPhone/iPad/PC của Paul). Hiện tại mock đã render thật A23 dọc/ngang + tablet dọc vuông; iPhone/PC/tablet ngang original mới tính số.
- **6.2 A23 thật, ngưỡng ghim trước khi cầm máy** (Paul là phán cuối, số để không dời cột gôn): Niagara 6×6 dọc đặt thử 20 lần kéo vào ô định trước gồm hàng mép — **≥18/20 trúng ô định**, không lần nào đặt nhầm hàng mà không thấy ô đích sáng trước; Westminster 6×6 dọc cùng bài, ghi số thật kể cả dưới ngưỡng. Vớ mảnh: 20 lần mảnh chỉ định ở Niagara + space_1_02 — **≥19/20 đúng mảnh**, gồm ô sát mép và vùng tai chồng. Paul xác nhận đọc được mảnh khay đầu ván Niagara/space ở khoảng cầm thường, light và dark; bàn thấp panorama chấp nhận được hay không là phán mắt. Xoay máy giữa ván, thoát/vào lại, ván dở cũ, nav cử chỉ không nuốt kéo mép, không giật khi kéo/dồn; dữ liệu/tiến độ nguyên trước-sau sideload; bằng chứng công khai đã lọc định danh máy. **Trượt ngưỡng: dừng, trình số + phương án zoom/giới hạn lưới lại cho Paul** (§0.1), không ship rồi sửa sau, không tự hạ ngưỡng.

## §7 — Phạm vi file và cổng CI

PR contract này: đúng một file `harness/contracts/PLAY-1.md`. Bước đầy đủ dự kiến: lib/dữ liệu §4, test mới + golden màn chơi + `harness/tests.lock` (chỉ dòng kê khai), `tool/check_e_step.sh` nhánh PLAY-1 + erratum kê khai từng assert (LAND-1, S3-08 `kTrayShapeScale`, SAVE-1 lọc đúng `lib/engine/jigsaw/board.dart` và `config/game_config.json` nếu chạm), `ci.yml` +1 dòng PLAY-1 qua Chrome của Paul trên từng nhánh cần dòng, `harness/progress.md`. Cổng PLAY-1 tối thiểu (Opus soát danh sách cuối): không còn `maxTrayScroll`/`_trayScroll`/scrollable dưới `lib/features/jigsaw_play/`; không đường dùng `snapToleranceRatio` cho thả; hình học một nguồn; ID `PLAY-T1` đúng một lần mỗi ca; không hằng số tên máy; schema Drift không đổi; manifest 54/71 theo bảng. Push qua connector: plain content không pre-base64, paths-file từ diff đầy đủ so base, đọc lại cây/byte remote sau push (bài học PR #135/#139, S2-04a).

## §8 — Điều kiện merge, điều kiện dừng, checklist §12

**Merge:** lệ chung — Paul §0 bằng comment của chính Paul trên đúng head; Opus OK contract/test/feat; test khoá hash; feat suite xanh, diff test/lock chỉ phần kê khai, CI xanh toàn bộ trên đúng head, duyệt code-owner đủ 3 khoá → merge theo uỷ quyền hiện hành của Paul (Claude hết usage thì James merge tạm đủ 3 khoá theo uỷ quyền 19:04 18/12, ghi rõ từng lần). **Contract draft này không merge khi §0.2–§0.4 chưa phán.** Xong bước: Step 9 + §6.2.

Câu §0 sẵn dán cho Paul (điền phán §0.2–§0.4 và head cuối trước khi đăng): *"Paul duyệt §0 PLAY-1 trên head <head>: gói A, snap mới cho mọi tranh; §0.2 hình học chung <duyệt/sửa>; §0.3 hành vi khay <duyệt/sửa>; §0.4 máy nhỏ/split-screen <duyệt/sửa>."*

**Dừng và trình lại khi:** mô phỏng dồn chết hoặc thân nửa sau ván không to lên đáng kể; công thức không tái tạo ca §0 hoặc phong bì nhỏ hơn máy thật dự kiến; probe/nghiệm thu A23 trượt §6.2; test khoá đỏ ngoài kê khai; hiệu năng tệ hơn ngưỡng ghim; phải đổi schema/token/chrome ngoài §0; bề mặt ngoài màn chơi hoá ra méo cho 54 tranh ở mức phải sửa cùng bước.

**Checklist §12 cho bản nộp này:** (1) không có verdict trước để áp — bản này gộp nháp v1/v2, chỗ mâu thuẫn v2/gói A thắng, số Westminster ngang kiểm lại bằng script; (2) mutant ghim §4 cho PR test; (3) stub feat ghim §4; (4) hiện trạng §1 đối chiếu code main `94bd90ff` thật qua connector (layout, painter, piece_path, screen, board, commands, tray_order, asset_loader, progress_dao, app.dart đường tolerance, schema, cổng LAND-1/S3-08/SAVE-1) — ba phát hiện mới so nháp đã gấp vào: layout chưa có ar trước decode (§2.2), ván mới chia bài trước decode (§2.7), cổng S3-08/SAVE-1 chặn cơ học (§7); (5) định nghĩa siết: ar, chạm ≥48 một phía, ô đích/nới 12dp/ưu tiên bàn-khay, độ nâng `L`, hệ số mảnh kéo, ngưỡng xếp không phụ thuộc ar; (6) nguyên văn Paul kèm giờ ở §0.1, §0.2–§0.4 ghi rõ chưa phán, câu sẵn dán ở trên, phòng không đăng thay Paul.

**Xin Opus phán riêng:** (a) công thức ứng viên §2.3 + cổng quét §5 có đủ chặt cho contract, hay phải có bảng quét trước khi contract OK; (b) số phận `snapToleranceRatio`/`Board.snapTarget`; (c) đường ar trước decode §2.2; (d) chia bài sau decode + `GAME_SEED`; (e) hệ số mảnh kéo `clamp(...,1,0,1,5)` và nới 12dp; (f) cổng e-step/ci.yml và danh sách erratum; (g) ngưỡng §6.2 có đúng là cổng zoom như §0.1 không.

# Contract LAND-1 — Màn Jigsaw ở hướng ngang: bàn + khay cùng thấy, chơi được trọn ván

Bước riêng **LAND-1** đã chốt tên và thứ tự từ trước (không phải câu hỏi
của PR này): Opus chốt bước riêng LAND-1 ở verdict `7602104588` (ghi ở
WORDS-1 §0.8/§10); **Paul quyết thứ tự WORDS-1 → LAND-1 → UI-4 Shelf**
trong chat điều phối 10:40 AEDT 11/12/2026, phòng ghi lại ở comment
`7604285098`, Paul xác nhận ở lời duyệt WORDS-1 §0.8. WORDS-1 đã merge
(main `9ebccef`) nên LAND-1 là bước kế tiếp. Mọi số hình học trong bản
này đo/audit tại main `9ebccef` (worktree words1-step9); mọi số triệu
chứng lấy từ hồ sơ ma trận giả lập 11/12/2026 trên main `0b02228`
(`~/workspace/puzze-game/emulator-matrix-2026-12-11-main-0b02228/RESULTS.md`)
và hồ sơ hàng đợi `~/workspace/puzze-game/ui-queue-tablet-landscape.md`.

## §0 — Quyết định

### 0.1 Đã chốt từ trước (không mở lại ở PR này)

1. **Tên/đánh số bước:** LAND-1, tiền tố test `LAN-`, nhánh cổng
   `check_e_step.sh LAND-1`, một dòng ci.yml LAND-1 (Paul áp qua web UI
   như lệ). Không đổi số UI-4.
2. **Rubric §5 áp cho LAND-1** (tuyên bố như WORDS-1 §0.1): hồ sơ lý
   do ở §11.
3. **Dọc không đổi:** bố cục dọc hiện tại của màn jigsaw là hành vi đã
   khóa bởi test/golden hiện có (§1.4); bước này chỉ thêm bố cục ngang,
   không sửa một công thức dọc nào.
4. **Cơ chế chơi không đổi:** engine, tap-to-place (S2-02), kéo-thả
   (S1-04), semantics overlay (S2-04), hình bóng mảnh (S3-08) giữ
   nguyên cơ chế; chỉ hình học bố cục (kích thước bàn, vị trí khay) ở
   hướng ngang là mới.
5. **Máy chuẩn:** Galaxy A23 của Paul (đã xác nhận ở UI-3/WORDS-1);
   nghiệm thu máy thật theo §6.

### 0.2 Chờ Paul/Opus chốt trên PR contract này (mỗi điểm: lựa chọn + đề xuất của phòng)

1. **Phương án bố cục ngang — điểm chốt chính.** Ba phương án ở §2.2:
   - **A — Bàn co theo chiều cao, khay vẫn nằm dưới bàn** (đổi ít nhất).
   - **B — Bàn trái theo chiều cao, khay thành cột dọc bên phải** (bàn
     to nhất có thể ở mọi bề mặt ghim).
   - **C — Giữ bàn theo bề rộng, cuộn dọc cả vùng chơi** (phòng đề
     xuất LOẠI, lý do ở §2.2).
   **Phòng đề xuất B.** Lý do số: ô (cell) nhỏ nhất trên các bề mặt
   ngang ghim × lưới {3,4,6} của B là **50,7 dp** (800×360, lưới 6 —
   vẫn ≥ 48 dp), trong khi A tụt xuống **46,0 dp** (lưới 4) và
   **30,7 dp** (lưới 6) ở cùng bề mặt — dưới ngưỡng chạm 48 dp mà dự
   án đã dùng cho chip Words. Bảng cell đầy đủ ở §2.2. Nếu Opus xét
   blast radius của B (khay đổi trục cuộn) là quá lớn cho một bước,
   A là phương án dự phòng đã đặc tả sẵn ở §2.6 — hợp đồng này viết
   §2 theo B, §2.6 giữ A ở dạng đủ để lật khi §0 chốt A.
2. **Vị trí hàm điểm gãy ngang của jigsaw.** §2.3 đề xuất hàm mới
   `bool jigsawUsesSideTray(Size bodySize)` (trigger `H < W + 88`
   theo §2.3) trong file mới
   `lib/features/jigsaw_play/jigsaw_layout.dart` (cùng khuôn
   `word_play_layout.dart` của WORDS-1). **Không** dùng lại
   `wordPlayUsesTwoColumns` làm trigger (lý do số ở §2.3: ô 800×600
   của hàm đó trả `false` nhưng màn jigsaw ở 800×600 vẫn tràn 344 dp).
   Chờ Opus xác nhận tách hàm là đúng, hay yêu cầu cơ chế khác.
3. **Phía của cột khay (chỉ áp dụng nếu chốt B):** phải (đề xuất —
   bàn giữ neo trái ở x = 16 như hiện tại, chỉ khay di chuyển) hay
   trái.
4. **Golden Tối cho hướng ngang:** §5 đề xuất chỉ thêm 2 golden Sáng
   ngang; golden Tối ngang để sau (hình học không phụ thuộc theme;
   UI2-T5-13 + theme invariance đang giữ phía Tối). Chờ Opus xác
   nhận đủ, hay bắt thêm `jigsaw_play_landscape_dark.png` ngay bước
   này.
5. **Câu hỏi trần bề rộng nội dung PC** (hoãn từ WORDS-1 §2.3 vào
   hàng đợi LAND-1): phòng đề xuất **đóng cho màn jigsaw ở bước này**
   — ở cả hai phương án A/B, cạnh bàn ở hướng ngang bị chặn bởi
   chiều cao thân màn nên bề rộng lớn không làm bàn phình; câu hỏi
   chỉ còn sống cho các màn khác, không thuộc LAND-1. Chờ Paul/Opus
   xác nhận đóng, hay giữ mở sang UI-4.
6. **Kiểm ngang trên A23:** §6 ghim cổng máy thật là A23 **dọc**
   (hồi quy — điện thoại của Paul dùng dọc là chính; không có máy
   tính bảng thật trong tay). A23 xoay ngang cho dp suy ra
   856×384 (hồ sơ sideload 11/12/2026: 1080×2408 px, 450 dpi) — sát
   ô ghim 844×390. Đề xuất: liệt kê kiểm ngang A23 là **kiểm tùy
   chọn, không chặn** trong §6; chờ Paul xác nhận.

**Lời duyệt thống nhất của Paul trên PR contract này (dùng nguyên
câu này ở mọi chỗ dẫn chiếu — §7, §10): "Paul duyệt §0.1 và §0.2,
gồm phương án bố cục đã chọn"** — khi duyệt, Paul ghi rõ phương án
(A hay B) trong comment duyệt; phương án được ghi là phương án thi
hành của §2.

## §1 — Hiện trạng đo được

### 1.1 Bằng chứng triệu chứng (ma trận giả lập 11/12/2026, main `0b02228`)

- **Jigsaw ngang FAIL trên cả 5 thiết bị** (paperfox_api30 1080×2340 dp,
  paperfox_test 411×914 dp, điện thoại nhỏ 360×800 dp, Tab A11
  711×1191 dp, Tab S12 Ultra 1232×1973 dp): bàn size theo bề rộng nên
  chiều cao tràn viewport ngang — chỉ thấy hàng 1 (điện thoại) hoặc
  hàng 1–2 (tablet); **hàng còn lại và toàn bộ khay nằm dưới fold;
  màn không cuộn dọc được** (đã thử swipe dọc: ảnh sau cuộn giống hệt
  ảnh trước; Maestro xác nhận node "Piece 1, in tray, not placed"
  không visible). Ảnh bằng chứng: `api30_landscape_jigsaw.png`,
  `test_landscape_jigsaw.png`, `small_landscape_jigsaw.png`,
  `a11_landscape_jigsaw.png`, `s12_landscape_jigsaw.png` (+ các ảnh
  `_scrolled` cùng thư mục `shots/`).
- **Dạng lỗi cũ (APK `fcebaef`, hồ sơ `ui-queue-tablet-landscape.md`:
  render theo chiều rộng dọc, dồn trái, vùng đen phải) ĐÃ HẾT** trên
  main `0b02228` ở mọi kích cỡ. Lỗi còn lại thuần túy là tràn dọc của
  bàn jigsaw. LAND-1 chỉ chữa lỗi này.
- Mọi màn khác PASS ngang trên cả 5 thiết bị (Shelf, puzzle select,
  mode select — ngang điện thoại phải cuộn nhưng cuộn được, Words —
  nay đã có bố cục hai cột của WORDS-1, hoàn thành, Settings). Dọc:
  mọi màn PASS trên cả 5 thiết bị, gồm jigsaw (bàn + khay cùng màn,
  giải trọn 9/9 trong một phiên).
- Giới hạn bằng chứng: emulator không thay máy thật; density của hai
  máy Samsung trong hồ sơ cũ là ppi vật lý làm tròn (Samsung không
  công bố logical densityDpi) — xem §6.

### 1.2 Audit code hiện tại (main `9ebccef`) — vì sao tràn và vì sao không cuộn

Màn jigsaw: `lib/features/jigsaw_play/jigsaw_play_screen.dart`
(656 dòng) + `lib/features/jigsaw_play/jigsaw_board_painter.dart`
(436 dòng). Toàn bộ hình học suy từ **một** nguồn — bề rộng màn hình:

- `jigsaw_play_screen.dart:225–227`:
  `_screenWidth => MediaQuery.sizeOf(context).width`;
  `_boardSide => _screenWidth - 32`; `_cell => _boardSide / gridSize`.
  Cạnh bàn **chỉ** theo bề rộng, không hề nhìn chiều cao.
- Painter tự tính lại cùng công thức trong `paint()`:
  `jigsaw_board_painter.dart:143` `boardSide = size.width - 32`,
  `:145` `trayTop = boardSide + trayGap`; hằng số ở `:114–116`:
  `boardLeft = 16`, `trayGap = 8`, `trayHeight = 112`. Bàn là hình
  vuông tại (16, 0) (`:150`); khay là dải ngang (0, trayTop, bề rộng,
  112) (`:164–167`); ô khay (slot) có pitch = cell, tâm slot ở
  `trayTop + trayHeight/2` (screen `:240–249` `_slotCentre`), hình
  bóng mảnh thu theo `kTrayShapeScale = 1/1.4`
  (`piece_path.dart:21`) quanh tâm slot (painter `:191–194`).
- **Chiều cao nội dung cần = boardSide + 8 + 112 = bề rộng − 32 +
  120.** Thân màn (dưới AppBar 56 dp) ở hướng ngang luôn thấp hơn số
  này trên mọi bề mặt ghim (§1.3) — phần dưới bị `Stack` cắt mất.
- **Không có widget cuộn nào:** `build()` (screen `:587–655`) là
  `Stack` gồm `CustomPaint` `Positioned.fill` (`:603–619`), overlay
  Preview (`:622–633`, cũng size boardSide × boardSide tại (16, 0)),
  một `Listener` `Positioned.fill` (`:634–643`) và lớp semantics
  (`:647`). Canvas bị clip trong thân màn; hit-test
  (`_hitTest`, `:257–276`) chỉ nhận điểm trong rect bàn
  (dy < boardSide) hoặc dải khay (trayTop ≤ dy < trayTop + 112) —
  phần bị cắt không vẽ được, không chạm được, node semantics của nó
  nằm ngoài viewport (khớp quan sát Maestro ở §1.1).
- Màn **không có `SafeArea`** (grep `SafeArea` trong
  `lib/features/jigsaw_play/` = rỗng): hình học dùng thẳng
  `MediaQuery.sizeOf`, không trừ inset nào.
- Khay cuộn **ngang** bằng cơ chế tay trong pointer machine:
  `_trayScroll` + `_maxTrayScroll => _cell * totalPieces - _boardSide`
  (screen `:251`); cử chỉ khay đi ngang quá 18 dp trước long-press thì
  thành cuộn khay (screen `:313–324`). Trục cuộn này là một phần của
  cơ chế hiện tại mà phương án B phải quay trục (§2.4).
- Lỗi **không phụ thuộc gridSize**: cạnh bàn do bề rộng quyết định
  trước khi chia lưới; lưới 4×4/6×6 (mode select, `lib/app.dart:479`
  `gridSizes`; màn mặc định `gridSize = 3`, screen `:74`) tràn đúng
  bằng lưới 3×3.

### 1.3 Bảng tràn theo bề mặt ghim (công thức §1.2, chữ 100%, inset 0)

Thân màn H_body = cao bề mặt − 56 (AppBar). "Hàng thấy" = H_body /
cell ở lưới 3×3.

| Bề mặt ngang | Cạnh bàn nay (W−32) | Cần (cạnh+120) | Thân màn | Tràn | Hàng thấy (3×3) |
|---|---|---|---|---|---|
| 800×360 (đt nhỏ) | 768 | 888 | 304 | **584** | 1,19 |
| 844×390 (đt) | 812 | 932 | 334 | **598** | 1,23 |
| 1191×711 (Tab A11) | 1159 | 1279 | 655 | **624** | 1,70 |
| 1973×1232 (Tab S12 Ultra) | 1941 | 2061 | 1176 | **885** | 1,82 |
| 1112×834 (iPad Pro 10.5") | 1080 | 1200 | 778 | **422** | 2,16 |

Dọc trên cùng các máy: cần ≤ thân màn ở cả 5 (dư nhỏ nhất 134 dp ở
834×1112 dọc) — vì sao dọc PASS và vì sao §2 ghim "dọc không đổi"
khả thi: ở dọc, số dư H_body − (W − 32 + 120) = H − W − 144 ≥ 134
trên mọi bề mặt ghim.

### 1.4 Điều khoản đã khóa bị chạm

| Điều khoản gốc | Thay bằng ở bước này | Giữ nguyên |
|---|---|---|
| S1-04 §8: bàn vuông tại (16, 0), cạnh `size.width - 32`; khay tại `boardSide + 8`, cao 112 | Chỉ ở **hướng ngang**: cạnh bàn và vị trí khay theo §2 (phương án đã chốt ở §0.2.1) | Ở **hướng dọc**: mọi công thức, hằng số (16/8/112) và tọa độ giữ đúng byte hình học hiện tại |
| S1-04 §8 + MUSE_STEPS §6: khay cuộn ngang bằng `_trayScroll` | Nếu chốt B: ở ngang, khay cuộn **dọc** theo cùng cơ chế offset tay (§2.4) | Ở dọc: cuộn ngang như hiện tại; slot ổn định theo TrayOrder, mảnh đã đặt để lại khoảng trống (S1-04 §8 clarification) |
| S2-02/S2-04: hit-test và node semantics suy từ boardSide/cell/trayTop | Ở ngang, cùng bộ máy suy từ hình học ngang của §2 (hàm hình học là nguồn tọa độ duy nhất cho painter, hit-test, overlay) | Mọi nhãn, hành vi tap-to-place, drag, long-press, thông báo — không đổi ngữ nghĩa |
| UI2-T5-13 golden `jigsaw_play_dark.png` (chụp ở 390×844 **dọc**, `ui2_dark_goldens_test.dart:384–398`, khuôn `shot()` ở 390×844) | Không thay | Golden này **không được đổi byte** — nó là chốt chặn "dọc không đổi" phía golden (§5) |
| Test khóa `test/features/jigsaw_play/jigsaw_play_test.dart` (tests.lock dòng 23) và `jigsaw_shape_paint_test.dart` (dòng 14), chạy ở bề mặt dọc 1080×2340 và 320×568 | Không thay | Toàn bộ phải xanh nguyên văn ở PR feat — bằng chứng dọc không đổi ở tầng test |

## §2 — Đặc tả

Ký hiệu dùng trong §2: thân màn là vùng dưới AppBar **sau SafeArea**
(§2.5), kích thước **W × H** (dp logic). Lưới **g** ∈ {3, 4, 6},
tổng số mảnh **N = g²**. Mọi công thức tính trên W, H này — test
widget đo đúng các rect suy từ chúng (§4). Trong toàn contract,
"hướng ngang"/"bố cục ngang" nghĩa là `jigsawUsesSideTray(Size(W, H))`
trả `true`; "hướng dọc"/"bố cục dọc" nghĩa là trả `false` (§2.3).
Hướng vật lý của máy không quyết định bố cục.

### 2.1 Bất biến chung (mọi phương án, không chờ chốt)

- **I1 — Không tràn:** ở mọi bề mặt và mọi lưới, rect bàn và rect
  khay nằm **trọn** trong thân màn; `takeException()` null. Không
  còn phần nội dung nào dưới fold.
- **I2 — Cùng thấy, không cuộn vùng chơi:** bàn và khay hiện đồng
  thời trong một khung hình; vùng chơi **không** nằm trong widget
  cuộn nào (không `SingleChildScrollView`/`ListView`/
  `CustomScrollView` bọc vùng chơi). Mọi mảnh trong khay tới được
  bằng cơ chế cuộn khay hiện tại (offset tay), không bằng cuộn màn.
- **I3 — Dọc không đổi:** khi `jigsawUsesSideTray` trả `false`
  (H ≥ W + 88, §2.3), mọi rect bằng đúng công thức hiện tại (§1.4):
  cạnh = W − 32, khay tại cạnh + 8, cao 112, tâm slot như
  `_slotCentre` hiện tại. Đây đúng là tập bề mặt mà bố cục dọc hiện
  tại đã vừa — gồm mọi bề mặt dọc ghim (§1.3) và mọi bề mặt của hai
  file test khóa (§1.4).
- **I4 — Một nguồn hình học:** `jigsaw_layout.dart` ghim thêm
  `JigsawLayout jigsawLayoutFor(Size body, int gridSize)`, hàm thuần.
  Lớp bất biến `JigsawLayout` có `==`/`hashCode` theo giá trị và
  các trường sau:
  - `bool sideTray` (= `jigsawUsesSideTray(body)`);
  - `double boardSide`, `double cell` (= boardSide / g);
  - `Rect boardRect` (= (16, 0, boardSide, boardSide));
  - `Rect trayRect` (dọc: (0, boardSide + 8, W, 112);
    ngang-B: (W − cell, 0, cell, H));
  - `double maxTrayScroll` (dọc: cell·N − boardSide;
    ngang-B: max(0, cell·N − H));
  - phương thức `Rect slotRect(int slot, double trayScroll)`
    (dọc: (16 + cell·slot − trayScroll,
           boardSide + 8 + (112 − cell)/2, cell, cell);
     ngang-B: (W − cell, cell·slot − trayScroll, cell, cell)).
  Screen dựng một `JigsawLayout` mỗi build từ constraints (§2.5).
  Hit-test, `_inTray`, `_slotCentre` (= slotRect.center), overlay
  và Preview chỉ đọc đối tượng đó. `JigsawBoardPainter` thêm trường
  `final JigsawLayout? layout`. Khi trường này null (painter dựng
  trực tiếp trong test khóa), `paint()` dùng
  `jigsawLayoutFor(size, board.gridSize)`. Không còn biểu thức
  `size.width - 32` hay `_screenWidth - 32` nào. Painter là cửa sổ
  test của layout (`painter.layout`).
- **I5 — Cơ chế chơi nguyên vẹn:** tap-to-place, kéo-thả +
  long-press khay, drop về khay để gỡ mảnh (S3-07 §4), Preview,
  Hint, stopwatch, thông báo hoàn thành — chạy ở hình học ngang
  như ở dọc. Xoay máy giữa ván **không** dựng lại ván: State giữ
  nguyên, chỉ hình học tính lại; offset khay kẹp về khoảng hợp lệ
  của trục mới (§2.4).

### 2.2 Ba phương án bố cục ngang

**Phương án A — bàn co theo chiều cao, khay dưới bàn.**
Cạnh bàn `S = min(W − 32, H − 120)`; bàn tại (16, 0); khay giữ
nguyên dạng dải ngang (0, S + 8, W, 112), slot pitch = cell, cuộn
ngang như hiện tại. Đổi ít nhất: chỉ công thức cạnh + nguồn hình
học chung (I4). Giá: ở điện thoại ngang, bàn bị chiều cao bóp
mạnh — cell lưới 6 còn 30,7 dp (bảng dưới).

**Phương án B — bàn trái, khay cột phải (PHÒNG ĐỀ XUẤT).**
- Cạnh bàn: **S = min(H, (W − 24)·g/(g + 1))**. (Số 24 = lề trái
  16 + khe 8 giữa bàn và cột khay; dạng (W − 24)·g/(g+1) là
  nghiệm đóng của ràng buộc 16 + S + 8 + cell ≤ W với
  cell = S/g.) Trên cả 5 bề mặt ngang ghim, nhánh **H thắng**
  (bàn cao bằng đúng thân màn) — kiểm ở bảng dưới.
- Bàn tại (16, 0) như hiện tại. **Cột khay:** rect
  **(W − cell, 0, cell, H)** — sát mép phải, cao bằng thân màn,
  nền `tokens.tray` như dải khay hiện tại. Slot i (theo TrayOrder):
  rect (W − cell, cell·i − trayScroll, cell, cell); hình bóng thu
  `kTrayShapeScale = 1/1.4` quanh tâm slot — đúng cơ chế hiện tại,
  quay 90°.
- Cuộn khay dọc: `trayScroll ∈ [0, max(0, cell·N − H)]`; ở offset
  tối đa, slot cuối nằm trọn trong thân màn (đáy slot = H).
- Hệ quả: bàn to nhất mà ràng buộc cho phép; cell nhỏ nhất trên
  các bề mặt ghim là 50,7 dp. Giá: khay đổi trục — painter, hit-test,
  overlay và nhánh cuộn khay trong pointer machine đều phải nhận
  hình học theo trục (§2.4, blast radius §2.7).

**Phương án C — cuộn dọc cả vùng chơi (ĐỀ XUẤT LOẠI).** Giữ cạnh
theo bề rộng, bọc Stack trong scroll view. Loại vì: (i) vi phạm I2
— bàn và khay không cùng thấy, người chơi kéo mảnh tới hàng đang
ngoài khung hình là thao tác mù; (ii) xung đột arena cử chỉ: kéo
mảnh dọc và cuộn màn dọc giành cùng một cử chỉ (khay hiện tại đã
phải phân định cuộn/nghỉ bằng ngưỡng 18 dp + long-press trên trục
ngang — thêm trục cuộn dọc của màn nhân đôi bề mặt xung đột);
(iii) toàn bộ tọa độ body-local (dragCenter, hit-test, overlay)
đang ghim theo thân màn cố định — cuộn làm mọi công thức đó phải
cộng offset cuộn, blast radius lớn hơn B mà trải nghiệm kém hơn.

**Bảng cell (dp) theo phương án — bề mặt ngang ghim, lưới 3/4/6:**

| Bề mặt ngang | A: S → cell 3/4/6 | B: S → cell 3/4/6 |
|---|---|---|
| 800×360 | 184 → 61,3 / 46,0 / **30,7** | 304 → 101,3 / 76,0 / **50,7** |
| 844×390 | 214 → 71,3 / 53,5 / 35,7 | 334 → 111,3 / 83,5 / 55,7 |
| 1191×711 | 535 → 178,3 / 133,8 / 89,2 | 655 → 218,3 / 163,8 / 109,2 |
| 1973×1232 | 1056 → 352,0 / 264,0 / 176,0 | 1176 → 392,0 / 294,0 / 196,0 |
| 1112×834 | 658 → 219,3 / 164,5 / 109,7 | 778 → 259,3 / 194,5 / 129,7 |

Ngưỡng đối chiếu: 48 dp — kích thước chạm tối thiểu dự án đã dùng
(chip Words tối thiểu 48×48, WORDS-1 §1). A vi phạm ngưỡng ở
800×360 (lưới 4 và 6) và 844×390 (lưới 6); B không vi phạm ở ô
nào. Đây là căn cứ số của đề xuất B ở §0.2.1.

### 2.3 Điểm gãy ngang — hàm riêng, không dùng lại hàm của Words

- Bố cục ngang (cột khay) áp dụng khi bố cục dọc hiện tại **không
  vừa** thân màn: `jigsawUsesSideTray(Size(W, H))` trả `true` khi và
  chỉ khi **H < W + 88** (bố cục dọc cần chiều cao (W − 32) + 8 + 112
  = W + 88; vừa khít tính là vừa → dọc). Mọi W > H đều là ngang;
  thêm vùng gần vuông W ≤ H < W + 88 (chia màn, foldable), nơi bố
  cục dọc hiện tại tràn tới 88 dp. Bảng biên ghim (theo W×H của thân
  màn): **834×922 → dọc** (vừa khít); **834×921 → ngang**;
  **834×834 → ngang**; **800×544 → ngang** (đây là thân màn của bề
  mặt 800×600); **390×788 → dọc**; **1112×778 → ngang**;
  **834×1056 → dọc** (thân màn iPad 834×1112 dọc).
- Hàm ghim tên/chữ ký/đường dẫn (chờ xác nhận ở §0.2.2):
  `bool jigsawUsesSideTray(Size bodySize)` trong
  **`lib/features/jigsaw_play/jigsaw_layout.dart`** (file mới, cùng
  khuôn `word_play_layout.dart`). Mọi nơi cần biết "ngang hay dọc"
  của màn jigsaw gọi đúng hàm này; test gọi trực tiếp hàm này.
- **Vì sao không dùng `wordPlayUsesTwoColumns`** (hàm của WORDS-1,
  `lib/features/word_play/word_play_layout.dart:26–29`, call site
  `word_play_screen.dart:513`): hàm đó trả lời câu hỏi khác ("Words
  có hai cột không") và ô biên của nó không an toàn cho jigsaw —
  ở bề mặt 800×600 (thân 800×544) nó trả `false` (W < 834 và
  H ≥ 480) trong khi bố cục dọc của jigsaw cần 888 dp > 544 dp,
  tức dùng nó làm trigger thì lỗi tràn còn nguyên ở bề mặt đó.
  Hai hàm cùng khuôn (hàm thuần trên `Size`, bảng biên unit-test)
  nhưng hai câu hỏi khác nhau; LAND-1 **không sửa** hàm của Words
  (đường dẫn/tên của nó đã ghim ở WORDS-1 §2.3).

### 2.4 Cơ chế khay ở hướng ngang (nếu chốt B)

- Cuộn khay bằng offset tay như hiện tại, đổi trục. Điều kiện chuyển
  giữ nguyên code: cử chỉ bắt đầu trong `trayRect` và có
  `(pos − downPos).distance > 18` trước khi long-press kích hoạt
  (hoặc bắt đầu trên nền khay trống) thì thành cuộn khay. Chỉ công
  thức offset đổi trục:
  `next = (downTrayScroll + downPos.dy − pos.dy).clamp(0, layout.maxTrayScroll)`
  — vuốt lên làm tăng offset, slot sau đi lên. Thành phần dx bị bỏ
  qua. Kéo mảnh từ khay vẫn bằng long-press; kéo mảnh trên bàn vẫn
  trực tiếp.
- Drop mảnh trên bàn xuống cột khay = gỡ mảnh về khay (S3-07 §4)
  — `_inTray` ở ngang là rect cột khay của §2.2-B.
- Khi xoay máy: offset khay giữ nguyên giá trị vô hướng, kẹp về
  `[0, maxTrayScroll]` của trục/hình học mới; không reset ván (I5).
- Preview: rect = rect bàn đúng bằng công thức ngang (hiện tại
  overlay ở screen `:622–633` dùng boardSide — theo I4 nó đọc
  cùng nguồn hình học nên tự đúng; test LAN-T1-09 ghim rect
  Preview ⊆ thân màn và bằng rect bàn).

### 2.5 SafeArea

Hình học §2 tính trên thân màn **sau SafeArea**, cài đúng một cách:
`body:` của Scaffold là `SafeArea(child: LayoutBuilder(...))`, và
LayoutBuilder dựng `Stack` vùng chơi hiện tại. W, H là
`constraints.maxWidth/maxHeight` của LayoutBuilder đó. Gốc tọa độ
body-local (painter, `Listener.localPosition`, hit-test, overlay,
Preview) là góc trên-trái vùng an toàn. Màn jigsaw không còn đọc
`MediaQuery.sizeOf` cho hình học. Hiện tại màn không có SafeArea
nào (§1.2), nên ở ngang cột khay cao bằng thân màn có thể chạm
thanh điều hướng cạnh bên trên máy thật. Ở dọc với inset trái/phải
bằng 0, SafeArea chỉ giảm H (đáy); W và gốc không đổi, nên rect
bằng đúng §1.4 trên mọi bề mặt có H ≥ W + 88.

### 2.6 Phương án A ở dạng rút gọn (chỉ thi hành nếu §0.2.1 chốt A)

Nếu chốt A: §2.2-A là đặc tả thi hành; §2.3 giữ nguyên (trigger
H < W + 88, hàm `jigsawUsesSideTray` hiểu là "đang ở bố cục ngang");
§2.4 thay bằng: khay giữ dạng dải ngang dưới bàn, cuộn ngang đúng
điều kiện chuyển và công thức offset của code hiện tại (không đổi
trục), `maxTrayScroll = max(0, cell·N − (W − 32))` (bề rộng nhìn
thấy của dải là W − 32 như code hiện tại; ở dọc W − 32 = S nên
trùng công thức cũ; ở ngang W − 32 > S nên không được thay bằng S,
nếu không slot sẽ bị cuộn ra x < 0 trong khi dải còn trống);
§2.5 không đổi; §2.1 không đổi trừ I4: mọi nhánh "ngang-B"
của I4 đọc là "ngang-A" như sau, với S = min(W − 32, H − 120):
`boardSide = S`; `boardRect = (16, 0, S, S)`;
`trayRect = (0, S + 8, W, 112)`; `maxTrayScroll = max(0, cell·N − (W − 32))`;
`slotRect(slot, trayScroll) = (16 + cell·slot − trayScroll,
S + 8 + (112 − h)/2, cell, h)` với `h = min(cell, 112)` — tức tâm
slot đúng công thức dọc với S thay W − 32 (tâm y = S + 64), chiều
cao slot kẹp trong dải khay để node khay nằm trọn trong thân màn
khi cell > 112 (ở A, nhánh H thắng thì đáy khay = H, slot cao cell
sẽ vượt H một đoạn cell/2 − 56); hình bóng là hình mảnh đồng dạng
(không méo), cạnh `kTrayShapeScale · h` với h = min(cell, 112),
đặt tâm tại tâm slot — khi cell ≤ 112 trùng hình hiện tại, khi
cell > 112 hình thu theo h để không vẽ ra ngoài dải khay/thân
màn; `sideTray`
vẫn = `jigsawUsesSideTray(body)`. Các test §4 viết theo bất biến +
công thức của phương án đã chốt; ca nào phụ thuộc dạng khay
(LAN-T1-03/04/05) viết theo dạng khay của phương án đó. Cell nhỏ
nhất 30,7 dp ở 800×360 lưới 6 là **chi phí đã biết và được Paul
chấp nhận khi chốt A** — ghi vào comment duyệt, không để ngầm.

### 2.7 Blast radius

**Chạm tới (chỉ màn jigsaw):**
- `lib/features/jigsaw_play/jigsaw_play_screen.dart` — nguồn hình
  học, hit-test, pointer machine (nhánh cuộn khay), overlay
  semantics, Preview.
- `lib/features/jigsaw_play/jigsaw_board_painter.dart` — paint
  theo hình học chung (bàn, khay, slot, hint/selection/drag).
- `lib/features/jigsaw_play/jigsaw_layout.dart` — file mới (§2.3).
- `lib/app.dart` — **không đổi call site** (màn tự đọc constraints);
  nếu feat cần chạm app.dart ngoài dự kiến này thì dừng và báo
  (lệ các bước trước).

**Không được đổi:**
- Hướng dọc của chính màn jigsaw (§1.4) — gồm golden
  `jigsaw_play_dark.png` và hai file test khóa jigsaw.
- `lib/engine/**` (Board, TrayOrder, PlacePiece/UnplacePiece),
  `piece_path.dart`/`piece_shape.dart` (hình bóng + `kTabDepth`,
  `kTrayShapeScale` giữ nguyên giá trị).
- Màn Words và hàm `wordPlayUsesTwoColumns` (WORDS-1), màn hoàn
  thành (UI-3), Shelf/puzzle select/mode select/Settings (đã PASS
  ngang ở §1.1 — mode select ngang điện thoại cuộn được là hành
  vi đã chấp nhận, không thuộc bước này).
- `content/`, `config/`, `.maestro/`, analytics, DAO/lưu trữ.

## §3 — Ngoài phạm vi

- UI-4 Shelf + thẻ Continue (bước sau, thứ tự đã chốt).
- Khôi phục ván jigsaw dở khi vào lại màn (quan sát phụ ở hồ sơ
  11/12: vào lại mở ván mới — persistence hiện chỉ giữ số puzzle
  đã solved; đây là tính năng riêng, không phải lỗi ngang).
- Mode select: nguồn ảnh thumb 600 (mục hàng đợi §0.5(b) của
  WORDS-1) và việc mode select ngang điện thoại phải cuộn (PASS
  có ghi chú ở §1.1 — không phải lỗi).
- Trần cache ảnh + evict (mục hàng đợi §0.5(c) của WORDS-1).
- Trần bề rộng nội dung cho các màn khác ngoài jigsaw (§0.2.5).
- Đổi lưới (3/4/6), đổi engine, đổi hình bóng mảnh, âm thanh/
  haptic, Daily/Mystery/v1.1.
- Publish/build phát hành; sửa `harness/ux_rubric.md`/
  `harness/thresholds.yaml` (không ngưỡng mới nào ở bước này —
  §6 không đặt cổng PERF mới).

## §4 — Test mới (viết trước, ID tiền tố LAN- — theo §0.1)

File mới ghim cứng tên:
**`test/features/jigsaw_play/jigsaw_landscape_test.dart`**.
**Mỗi test ghi lỗi cài sẵn (mutant) nó phải bắt** (bài học verdict
UI-3/WORDS-1: test không nêu mutant là test có nguy cơ xanh rỗng).

**Vệ sinh trạng thái giữa các test (như WORDS-1 §4):** flutter_test
không tự trả `tester.view` giữa các test; mọi ca đặt bề mặt/DPR/
padding/textScale phải trả lại bằng `addTearDown`. Mọi ca có kích
thước ghim đặt bề mặt tường minh, không dựa vào bề mặt mặc định
800×600. Dữ liệu: asset thật `a1p1` + `MemoryImage` 1px + rng gieo
hạt cố định (khuôn UI2-T5-13) cho ca hình học/golden; ca chơi trọn
ván dùng cùng khuôn gieo hạt để thứ tự khay xác định.

Bề mặt ghim (bề mặt đầy đủ; thân màn = bề mặt − 56 dp AppBar,
inset 0 trừ ca ghi riêng): ngang **800×360, 844×390, 1191×711,
1973×1232, 1112×834**; dọc giữ **390×844, 360×800, 834×1112**.

- LAN-T1-01 — **Bất biến hình học ngang (I1, I4):** ở từng bề mặt
  ngang ghim × lưới {3, 4, 6}, dựng màn và assert:
  - `painter.layout == jigsawLayoutFor(Size(W, H), g)`;
  - `layout.boardSide` bằng công thức §2.2 của phương án đã chốt
    (dung sai ≤ 0,01 dp);
  - `boardRect` và `trayRect` nằm trọn trong (0, 0, W, H);
  - rect node semantics của mọi ô trống bằng ô tương ứng trong
    `boardRect`;
  - rect node "Piece k, in tray…" bằng `slotRect(k − 1, 0)`;
  - `takeException()` null.
  *Mutant:* cạnh quay về W − 32 → đỏ ở mọi bề mặt; khay để dưới
  bàn ở ngang (nếu chốt B) → `trayRect` tràn → đỏ; overlay tự tính
  rect khay theo công thức dọc → rect node lệch `slotRect` → đỏ.
- LAN-T1-02 — **Bảng biên điểm gãy (§2.3):** unit test gọi trực
  tiếp hàm điểm gãy, assert đúng từng ô: 834×922 → dọc;
  834×921 → ngang; 834×834 → ngang; 800×544 → ngang; 390×788 → dọc; 1112×778 → ngang;
  834×1056 → dọc. Cộng hai ca widget: bề mặt 800×600 (thân
  800×544) và bề mặt 834×890 (thân 834×834). Ở cả hai, bố cục
  ngang đang bật (cạnh bàn = công thức ngang), rect bàn và rect
  khay nằm trọn trong thân màn, `takeException()` null.
  *Mutant:* dùng `<=` thay `<` (834×922 thành ngang) → đỏ;
  trigger quay về `W > H` (834×834 và 834×921 thành dọc, tràn
  88 dp và 1 dp) → đỏ; dùng lại `wordPlayUsesTwoColumns` làm
  trigger (800×544 thành dọc) → đỏ.
- LAN-T1-03 — **Khay tới được hết (I2):** ở hai bề mặt, lưới 3:
  844×390 (thân 844×334) và 834×890 (thân 834×834). Ở mỗi bề mặt:
  slot 0 có node trong viewport ở offset 0; thực hiện cử chỉ
  cuộn khay tới tối đa, assert slot cuối (vị trí N−1 trong
  TrayOrder) có node nằm trọn trong thân màn và
  `trayScrollOffset` đọc qua painter bằng đúng
  `layout.maxTrayScroll` của phương án đã chốt (B:
  `max(0, cell·N − H)` = 668 ở thân 844×334 và 988,5 ở thân
  834×834; ±0,01). *Mutant:* maxScroll tính theo công thức dọc
  (cell·N − cạnh bàn) → ở thân 834×834 cho 1822,5 − 607,5 = 1215
  ≠ 988,5 → đỏ. (Ở thân 844×334 mutant này tương đương vì nhánh H
  thắng, cạnh bàn = H; bề mặt 834×890 là nơi bắt nó.)
- LAN-T1-04 — **Tap-to-place trọn ván ở ngang:** ở 844×390 và
  1191×711, lưới 3, rng gieo hạt: giải trọn ván chỉ bằng
  semantics tap: chọn node mảnh trong khay, rồi chạm node ô trống
  đích. Trước MỖI lần kích hoạt một node khay, nếu rect node chưa
  nằm trọn trong (0, 0, W, H) thì cuộn khay bằng cử chỉ con trỏ thật
  (`tester.dragFrom` trong `trayRect`, theo §2.4), rồi assert rect
  node nằm trọn trong (0, 0, W, H). Kích hoạt node ngoài khung là
  test sai. Cuối ca assert `onCompleted` bắn đúng một lần và board
  hoàn thành qua cửa sổ painter. Đây là ca đối ứng
  trực tiếp của bằng chứng Maestro §1.1 (mảnh khay không visible
  → không chơi được). *Mutant:* hit-test khay giữ dải dọc cũ →
  chạm node khay không chọn được mảnh → đỏ; overlay node khay
  đặt theo công thức dọc → đỏ.
- LAN-T1-05 — **Kéo-thả ở ngang:** ở 1191×711, lưới 3: (a)
  long-press kéo một mảnh từ khay tới ô nhà của nó, assert đã
  đặt qua painter; (b) kéo một mảnh đã đặt thả lên vùng khay,
  assert mảnh về khay (S3-07 §4 ở hình học ngang). *Mutant:*
  `_inTray` giữ dải ngang cũ → nửa (b) đỏ; tâm slot tính theo
  công thức dọc → nửa (a) đỏ.
- LAN-T1-06 — **Dọc không đổi (I3):** ở 390×844 và 360×800:
  assert cạnh bàn == W − 32 **chính xác**, trayTop == cạnh + 8,
  trayHeight == 112, tâm slot đầu == công thức `_slotCentre`
  hiện tại; ở 834×1112 dọc (thân 834×1056): cạnh vẫn == W − 32 và
  `layout.sideTray == false`. *Mutant:* áp công thức ngang-B cho
  cả dọc → 390×788: cạnh = min(788, 366·3/4) = 274,5 ≠ 358 → đỏ;
  cột khay bật ở dọc → `trayRect` ≠ (0, cạnh + 8, W, 112) → đỏ.
  (Trần H − 120 trong nhánh dọc không phải mutant quan sát được:
  nhánh dọc luôn có H ≥ W + 88.)
- LAN-T1-07 — **Chữ 200% + inset giả lập (§2.5):** ở 844×390,
  textScale 2.0, view padding giả lập trái 44, phải 0, trên 0,
  dưới 24 (bất đối xứng có chủ đích). Thân an toàn W×H = 800×310.
  Assert:
  (1) `layout == jigsawLayoutFor(Size(800, 310), 3)`;
  (2) rect toàn cục (`tester.getRect` của CustomPaint
      `jigsaw-board-painter` cộng rect body-local) của bàn và
      của cột khay nằm trọn trong [44, 844] × [56, 366];
  (3) một semantics tap vào node "Piece 1, in tray, not placed"
      chọn đúng mảnh đó;
  (4) `takeException()` null.
  *Mutant:* hình học đọc `MediaQuery.sizeOf` → (1) và (2) đỏ;
  trừ bề rộng inset nhưng không dịch gốc x → cột khay lấn qua
  mép phải → (2) đỏ.
- LAN-T1-08 — **Xoay giữa ván (I5):** dựng ở 390×844, đặt 2
  mảnh bằng tap, cuộn khay (cử chỉ ngang) tới tối đa — assert
  `trayScrollOffset == 716` (±0,01). Đổi bề mặt sang 844×390
  (`tester.view`), assert:
  - board giữ nguyên 2 mảnh đã đặt (qua painter);
  - `painter.layout == jigsawLayoutFor(Size(844, 334), 3)`;
  - `trayScrollOffset == layout.maxTrayScroll` của phương án đã
    chốt (B: 668 = (334/3)·9 − 334; A: 0 = max(0, (214/3)·9 −
    (844 − 32)) vì 642 ≤ 812; ±0,01; việc kẹp xảy ra trong build
    khi layout đổi).
  Đổi lại 390×844: hình học dọc, ván giữ nguyên,
  `trayScrollOffset` giữ đúng giá trị vừa kẹp (B: 668; A: 0 — đều
  ≤ 716 nên hợp lệ, không đổi). **Chỉ khi chốt A, bổ sung bước
  (max ngang-A ở lưới 3 bằng 0 nên không phân biệt kẹp với reset):**
  dựng ván lưới 6 ở 390×844, cuộn khay bằng cử chỉ ngang (kéo lặp
  tới khi offset không tăng) — assert `trayScrollOffset == 1790`
  (= (358/6)·36 − 358, ±0,01); đổi sang 844×390 — assert
  `trayScrollOffset == 472` (= (214/6)·36 − (844 − 32), ±0,01).
  *Mutant:* State bị dựng lại khi đổi bề mặt (ván reset) → đỏ;
  offset khay giữ giá trị vượt max của trục mới → đỏ; offset bị
  đặt về 0 khi layout đổi thay vì kẹp → đỏ (B: 0 ≠ 668; A: 0 ≠
  472 ở bước lưới 6); kẹp theo S thay W − 32 ở nhánh A → đỏ
  (A lưới 6: 1284 − 214 = 1070 ≠ 472).
- LAN-T1-09 — **Preview + Hint ở ngang:** ở 844×390: nhấn giữ
  Preview → rect overlay == rect bàn và nằm trong thân màn;
  thả → overlay mất. Bấm Hint → `hintCell` qua painter khác
  null. *Mutant:* Preview size theo W − 32 cũ → rect tràn
  thân màn → đỏ.
- LAN-T1-10 — **Golden ngang (§5):** hai ca golden của §5.1
  theo đúng khuôn chụp của chúng. *Chốt chặn:* golden sinh từ
  feat thật ở PR feat, không vẽ tay (§5.2).

## §5 — Golden và tests.lock (sửa có kiểm soát, phạm vi ghim)

### 5.1 Golden mới (2 file, cả hai Sáng)

- `test/goldens/jigsaw_play_landscape.png` — bề mặt **844×390**,
  Sáng, asset `a1p1`, rng `Random(42)`, ảnh `MemoryImage` 1px,
  font thật nạp ở `setUpAll` (khuôn `shot()` của
  `ui2_dark_goldens_test.dart` chuyển sang file test mới): bề
  mặt ngang chật nhất — nơi phương án A/B khác nhau rõ nhất.
- `test/goldens/jigsaw_play_landscape_tablet.png` — bề mặt
  **1191×711** (Tab A11 ngang), cùng khuôn: bề mặt tablet nhỏ
  nhất trong ma trận §6.
- Golden Tối ngang: **không** ở bước này (§0.2.4 chờ chốt).

### 5.2 Quy tắc khóa

- `harness/tests.lock` cộng đúng 3 mục: file test mới §4 và 2
  golden §5.1. Không sửa mục nào đang có.
- **Không golden có sẵn nào được đổi byte** — đặc biệt
  `jigsaw_play_dark.png` (chốt chặn dọc, §1.4). Golden có sẵn
  đổi byte = DỪNG và báo issue #2 (lệ WORDS-1 §8).
- Golden mới sinh từ feat thật ở chồng feat bằng
  `--update-goldens`, đẩy qua tree-sync PC như lệ (connector
  không đẩy được PNG); hash đọc ngược đối chiếu sau khi đẩy.
- Danh sách đỏ kỳ vọng ở PR test: toàn bộ LAN-T1 đỏ vì chưa có
  hình học ngang (hàm `jigsaw_layout.dart` chưa tồn tại — lỗi
  biên dịch file test được chấp nhận là dạng đỏ của chồng test,
  như lệ WORDS-1); suite cũ giữ nguyên trạng (xanh ở dọc, gồm
  hai golden jigsaw hiện có).

## §6 — Giả lập và máy thật

### 6.1 Ma trận giả lập (chạy lại đúng khuôn 11/12/2026)

- 5 AVD như lượt 11/12: `paperfox_api30` (1080×2340 dp),
  `paperfox_test` (411×914 dp), Medium_Phone_API_37.0 +
  `wm density 480` (360×800 dp), `paperfox_tab_a11`
  (711×1191 dp), `paperfox_tab_s12_ultra` (1232×1973 dp);
  APK **profile + `--dart-define=GAME_SEED=42`** build từ main
  chứa LAND-1 (cơ chế E2E chính thức, như lượt trước); Maestro
  theo nhãn semantics + `adb screencap`, xoay bằng
  `adb emu rotate`; boot bằng
  `-gpu swiftshader_indirect -no-audio -no-window` (GPU mặc
  định crash emulator — bài học đã ghi ở hồ sơ 11/12).
- Cả hai hướng × mọi màn như bảng kết quả 11/12. **Chuẩn PASS
  của bước này:** Jigsaw ngang **PASS 5/5**. Trên mỗi thiết bị,
  không cuộn gì, Maestro `assertVisible` đồng thời
  "Empty cell, row 3 column 3" và "Piece 1, in tray, not placed",
  kèm ảnh chụp; thêm giải trọn 9/9 trong một phiên
  bằng tap-to-place trên ít nhất điện thoại (paperfox_test) và
  Tab A11; các màn còn lại **không hồi quy** so với bảng
  RESULTS.md 11/12 (dọc PASS toàn bộ; ngang PASS toàn bộ trừ
  jigsaw nay phải thành PASS).
- Ảnh chụp đặt tên theo cùng quy ước `<thiết bị>_<hướng>_<màn>`
  để đối chiếu trực tiếp với `shots/` của lượt 11/12; hồ sơ
  kết quả ghi cạnh hồ sơ cũ, không ghi đè.
- **Giới hạn phải ghi trong hồ sơ:** emulator không thay máy
  thật; density của AVD Samsung là cấu hình giả lập (và trong
  hồ sơ cũ là ppi vật lý làm tròn) — số dp của ma trận là số
  của AVD, không phải số đo trên tablet Samsung thật.

### 6.2 Máy thật (A23 của Paul)

- **Cổng máy thật của bước này là A23 dọc:** hồi quy — jigsaw
  dọc trên A23 giữ nguyên hành vi (mở ván, đặt mảnh, hoàn
  thành) trên bản sideload từ main chứa LAND-1; đây là khả
  năng máy thật hiện có (Paul không có tablet thật; A23 là
  điện thoại dùng dọc).
- A23 ngang (856×384 dp suy ra, §0.2.6): kiểm tùy chọn không
  chặn — nếu Paul xoay máy thử, ghi kết quả vào hồ sơ §6.1;
  không có kết quả này thì hồ sơ ghi rõ "ngang chưa nghiệm
  thu trên máy thật, chỉ có widget test + giả lập".
- PERF: không đặt cổng PERF mới; PERF-03 chạy lại indicative
  trên AVD như lệ các bước UI (ghi số trong PR feat, không
  chặn).

## §7 — Phạm vi file theo PR + CODEOWNERS

Paul là code owner duy nhất (như lệ); lời duyệt tính cho đúng
head lúc đăng.

| PR | Đường chạm chính | Paul duyệt gì trên PR đó |
|---|---|---|
| Contract | `harness/contracts/LAND-1.md` | Lời duyệt thống nhất ở §0 ("Paul duyệt §0.1 và §0.2, gồm phương án bố cục đã chọn") — ghi rõ phương án A hay B |
| Test | `test/features/jigsaw_play/jigsaw_landscape_test.dart`, 2 golden §5.1 (tree-sync PC), `harness/tests.lock` | Danh sách đỏ kỳ vọng §5.2 và các ca §4 (gồm bảng biên §2.3) |
| Feat | `lib/features/jigsaw_play/jigsaw_play_screen.dart`, `lib/features/jigsaw_play/jigsaw_board_painter.dart`, `lib/features/jigsaw_play/jigsaw_layout.dart` (mới), `tool/check_e_step.sh` nhánh LAND-1 (§8) + `tool/evaluate.sh` một dòng, `harness/MUSE_STEPS.md`, `harness/progress.md` | Nội dung feat đúng contract + phương án đã chốt ở PR contract; một dòng ci.yml LAND-1 áp qua web UI trên nhánh feat (phòng gửi file hoàn chỉnh + link edit đúng nhánh như lệ) |

Không PR nào của bước này sửa `.github/CODEOWNERS`,
`harness/ux_rubric.md`, `harness/thresholds.yaml`.

## §8 — Nhánh cổng `check_e_step.sh LAND-1`

( Cùng khuôn nhánh WORDS-1/UI-3; feat cài đúng định nghĩa này,
không tự nới. Nếu §0.2.1 chốt C — phương án phòng đề xuất loại —
nhánh cổng này phải viết lại cùng PR contract sửa, không áp
nguyên dạng dưới đây.)

- File phải tồn tại: `lib/features/jigsaw_play/jigsaw_play_screen.dart`,
  `lib/features/jigsaw_play/jigsaw_board_painter.dart`,
  `lib/features/jigsaw_play/jigsaw_layout.dart`,
  `test/features/jigsaw_play/jigsaw_landscape_test.dart`,
  `test/goldens/jigsaw_play_landscape.png`,
  `test/goldens/jigsaw_play_landscape_tablet.png`.
- Không test bị skip trong file test mới (cùng grep
  `skip:`/`@Skip(`/`markTestSkipped(` như UI-2/UI-3/WORDS-1).
- Mọi ID `LAN-T1-01`..`LAN-T1-10` có mặt trong file test mới.
- Cấm `SingleChildScrollView|ListView|CustomScrollView|NestedScrollView`
  trong `lib/features/jigsaw_play/` (bất biến I2 — vùng chơi
  không nằm trong widget cuộn); cấm
  `BackdropFilter|ImageFilter|MaskFilter.blur|ShaderMask|FragmentShader`
  trong `lib/features/jigsaw_play/` (lệ C4 của UI-3/WORDS-1);
  cấm `Color(0x`/`Colors.` trong `lib/features/` (cổng UI-1 giữ
  nguyên).
- Cấm `size.width - 32`, `_screenWidth` và `MediaQuery.sizeOf` trong
  `lib/features/jigsaw_play/` (I4, §2.5 — một nguồn hình học).
- `harness/tests.lock` có mục cho file test mới và từng golden
  nêu tên ở trên.
- Không giá cứng trong `lib/` (cổng đứng yên).
- Xanh thì in đúng `check_e_step: OK for LAND-1`.

## §9 — Điều kiện xong bước này

CI 5/5 trên PR feat và trên main sau merge; `check_e_step.sh
LAND-1` OK; `verify_tests_lock` OK; **diff `test/` + `tests.lock`
giữa nhánh test và nhánh feat rỗng** (lệ chồng UI-1/UI-2/UI-3/
WORDS-1); **golden có sẵn đổi byte thì DỪNG và báo issue #2**
(§5.2); hai file test khóa jigsaw (§1.4) xanh nguyên văn; Maestro
hai flow hiện có xanh không sửa; ma trận giả lập §6.1 đạt chuẩn
PASS (jigsaw ngang 5/5) và hồ sơ ghi cạnh hồ sơ 11/12; bước 9
trên main PASS. Hàng đợi trong `harness/MUSE_STEPS.md` cập
nhật: LAND-1 xong → kế tiếp **UI-4 Shelf**; hai mục hàng đợi của
WORDS-1 (mode select §0.5(b), trần cache + evict §0.5(c)) giữ
nguyên vị trí, không rơi. Nghiệm thu máy thật §6.2 (A23 dọc;
ngang tùy chọn) là cổng phát hành, không chặn merge. Giao diện
vào build kế tiếp theo quyết định build của Paul/điều phối,
không tự publish.

## §10 — Bảng duyệt (tóm tắt cổng người)

| Cổng | Ai | Ở đâu | Điều kiện qua |
|---|---|---|---|
| Contract | Paul (code owner) | PR contract | Comment duyệt nguyên câu §0, ghi rõ phương án A/B |
| Test | Opus soát → Paul duyệt | PR test | Opus OK trên đúng head; Paul duyệt danh sách đỏ kỳ vọng + sửa khóa §5 |
| Feat | Opus soát → Paul duyệt + áp ci.yml | PR feat | Opus OK trên đúng head; Paul duyệt (gồm golden ngang sinh từ feat); CI 5/5 |
| Merge | Theo luồng game đã chốt (Claude merge / ủy quyền khi còn hiệu lực) | — | Ba khóa đủ: Opus OK + Paul duyệt đúng head + CI 5/5 |
| Phát hành | Paul | A23 + build kế tiếp | Nghiệm thu §6.2; không tự publish |

## §11 — Hồ sơ lý do (5 trường, rubric §5.2(c))

- **Quyết định:** màn jigsaw thêm bố cục ngang riêng: bàn bị
  chặn bởi chiều cao thân màn và khay chuyển thành cột dọc bên
  phải (phương án B, chờ chốt §0.2.1), để bàn + khay cùng thấy
  và chơi trọn ván ở mọi bề mặt ngang; dọc giữ nguyên từng công
  thức.
- **Lý do:** bằng chứng §1.1 — jigsaw ngang FAIL 5/5 thiết bị
  trong ma trận 11/12: người chơi cầm tablet/điện thoại ngang
  (cách cầm tự nhiên của tablet) gặp một ván không chơi được —
  khay ngoài màn hình, không cuộn tới được. Audit §1.2 cho thấy
  gốc lỗi là một công thức: cạnh bàn chỉ theo bề rộng trong khi
  nội dung xếp dọc theo chiều cao. Số §2.2 cho thấy phương án
  rẻ nhất (A) đẩy cell xuống 30,7 dp ở lưới 6 trên điện thoại
  ngang — dưới ngưỡng chạm của chính dự án — nên phòng đề xuất
  B dù blast radius lớn hơn.
- **Nguyên tắc tâm lý theo số** (rubric §5.2): **P2 — Flow bất
  biến** (tiến bộ luôn nhìn thấy: bàn và khay cùng hiện trong
  một khung hình ở cả hai hướng — I2; xoay máy giữa ván không
  mất ván — I5); **P7 — Công thái học người lớn tuổi** (cell ở
  ngang ≥ 50,7 dp theo phương án B trên mọi bề mặt ghim × mọi
  lưới, so với ngưỡng 48 dp của dự án; A vi phạm ở 3 ô của bảng
  §2.2); **P6 — Khớp kỳ vọng** (game chạy trên tablet thì cầm
  ngang phải chơi được như cầm dọc — hiện tại lời hứa đó gãy
  đúng ở màn chơi chính). Không chạm P1/P3/P4/P5.
- **Nhịp phiên:** nhịp 2 và nhịp 3 (phần chơi chính của phiên)
  — lỗi ngang chặn đứng cả hai nhịp trên tablet; sửa ngang là
  sửa điều kiện tồn tại của phiên chơi trên thiết bị đó, không
  phải trang trí.
- **Phương án đã loại:** C — cuộn dọc vùng chơi (lý do §2.2:
  vi phạm cùng-thấy, xung đột arena kéo/cuộn, blast radius
  tọa độ lớn hơn B); giữ nguyên hiện trạng (FAIL 5/5 — không
  phải lựa chọn); dùng `wordPlayUsesTwoColumns` làm trigger
  (§2.3 — ô 800×600 để lỗi sống); trần bề rộng PC riêng cho
  jigsaw (§0.2.5 — cạnh bàn đã bị chiều cao chặn ở cả hai
  phương án, trần bề rộng không thêm tác dụng cho màn này);
  gộp sửa mode select/trần cache vào bước này (đã tách từ
  WORDS-1, giữ hàng đợi); khôi phục ván dở (tính năng riêng,
  §3).

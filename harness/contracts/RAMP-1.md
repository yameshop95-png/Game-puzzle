# Contract RAMP-1 — "Leo núi": cỡ lưới mặc định tăng theo vị trí bức

Bước **RAMP-1** đổi đúng một hành vi: khi mở màn chọn mode
(ModeSelectScreen, đường jigsaw), chip cỡ lưới được chọn sẵn
(theo SA-PS-7 hiện là cỡ đầu danh sách) sẽ là **mặc định theo
vị trí của bức trong theme** — vị trí càng sâu, lưới mặc định
càng lớn — để người chơi mới có cảm giác chinh phục tăng dần
như leo núi. Người chơi vẫn đổi chip tự do trước khi vào ván;
mặc định chỉ là gợi ý dẫn dắt.

Nguồn quyết định:

- **Paul chốt hướng 07:50 AEDT 13/12/2026** qua chat điều
  phối (bản ghi hàng đợi:
  `~/workspace/puzze-game/queue-ramp-1.md`): ba dải vị trí
  1–8 → 3×3, 9–17 → 4×4, 18–25 → 6×6; mặc định là gợi ý,
  không khóa cứng, không bỏ cỡ nào. Lý do của Paul: 3×3 xong
  trong 30 giây–1 phút, sợ người mới thấy dễ quá bỏ game;
  khách lớn tuổi vẫn cần 3×3 nên không tước tùy chọn.
- **Cổng thiết kế Opus — phán quyết 14/12/2026** (hồ sơ
  phòng: `~/workspace/puzze-game/api-review-ramp1-gate/verdict-1.md`):
  Q1 OK (giữ biên, viết "≥ 18"); Q2 chọn phương án (a) giữ
  SA-MP-4; Q3 CHỈNH (hàm thuần dùng chung, truyền
  `defaultGridSize`); Q4 CHỈNH (`RAMP_LEVELS = {1}`); Q5 OK
  (không đổi UI); Q6 OK có điều kiện (14 ca, §4.2). Chín
  ràng buộc bắt buộc ở cuối verdict được áp nguyên vẹn vào
  §2/§4 của contract này.
- **Paul xác nhận Q2 ngày 14/12/2026**: masterpiece **khóa
  cứng 6×6** theo SA-MP-4 giữ nguyên (phương án (a)); câu
  chữ chốt ở §0.2/§2.2. (Paul chọn (b) lúc 11:55 rồi đổi ý
  ngay sau đó — bản chốt là (a).)

Mọi số/code trong contract này audit tại main
`abd438027012a620ed1abbcb84c802b300b8676e` (UI-3.1 đã khép,
PR #141). UI-3.1 §6.2 đã ĐẠT tại main `64006a26`. Những gì
chưa có nguồn nằm ở §9.3 và **không** được viết thành đặc
tả trong §2.

## §0 — Quyết định đã chốt

Lời duyệt thống nhất đề xuất cho PR contract này:
**"Paul duyệt §0.1–§0.4 của RAMP-1"** — bao trọn các mục
dưới đây theo đúng nội dung đã ghim, không hậu tố. Lời
duyệt không khớp nguyên văn dạng trên thì coi như chưa
duyệt và hỏi lại. Chưa có lời duyệt thì chưa mở PR test.

### 0.1 Đã chốt từ trước (không mở lại)

- Ba dải vị trí và ánh xạ cỡ (Paul, 13/12/2026): vị trí
  1–8 → 3, 9–17 → 4, ≥ 18 → 6 (viết "≥ 18" theo Q1 của
  cổng — không viết "18–25", để không có lỗ nếu một theme
  có hơn 25 bức Level 1).
- Mặc định chỉ là gợi ý: mọi chip luôn enabled ở bức
  thường, người chơi đổi cỡ tự do trước khi bắt đầu ván;
  không cỡ nào bị bỏ khỏi danh sách config.
- SA-J3-3 (contract S2-03 §4): **không lưu lựa chọn cỡ** —
  mỗi lần mở màn chọn mode là mở ở mặc định. RAMP-1 chỉ
  đổi *điểm bắt đầu*, không phá SA-J3-3.
- SA-PS-7 (contract S3-04): màn chọn mode mở ở cỡ đầu
  danh sách `gridSizes` — đây là hành vi nền mà RAMP-1
  thay bằng mặc định theo vị trí trong các trường hợp
  §2.1 áp dụng, và là fallback ở §2.6.
- Vị trí bức là giá trị suy ra từ thứ tự manifest (xem
  §1.3), không phải trường dữ liệu; manifest chỉ được
  append (luật §8 của dự án) nên vị trí ổn định.

### 0.2 Masterpiece — SA-MP-4 giữ nguyên (Paul xác nhận 14/12/2026)

Câu chữ chốt, ghi nguyên văn vào luật §2.2:

> **Luôn đổi được cỡ lưới, trừ bức masterpiece theo
> SA-MP-4 (giữ nguyên).**

SA-MP-4 (contract S3-04a §5) — bức có cờ masterpiece mở ở
cỡ lớn nhất và **khóa cứng** (chip khác disabled) — giữ
nguyên từng chữ, không sửa ở bước này. Muốn nới khóa
masterpiece là một bước riêng sửa SA-MP-4, không gộp vào
RAMP-1 (phương án (b) đã bị loại ở cổng + quyết định của
Paul).

### 0.3 Kiến trúc đã qua cổng (Q3/Q4 của verdict)

- Một hàm thuần duy nhất định nghĩa vị trí:
  `positionInLevel` (§2.3). `computePuzzleCards` phải gọi
  chính hàm này; shell cũng gọi hàm này. Cấm nhân đôi
  logic đếm vị trí ở nơi thứ hai.
- Một hàm thuần `rampDefaultGridSize` (§2.4) quyết định
  mặc định; hằng `RAMP_LEVELS = {1}`.
- Shell truyền **`defaultGridSize`** vào ModeSelectScreen;
  màn **không** nhận position, **không** chứa logic ramp.

### 0.4 Không đổi giao diện (Q5 của verdict)

Không thêm chữ, nhãn, toast hay animation mới; không đổi
trạng thái enable của chip ở bức thường. Chip selected tự
nó là tín hiệu đủ. Golden chỉ được cập nhật theo điều
kiện §4.3.

## §1 — Hiện trạng đo thật (main `abd43802`)

### 1.1 Màn chọn mode hôm nay

- `ModeSelectScreen`
  (`lib/features/mode_select/mode_select_screen.dart`):
  constructor hiện nhận `asset`, `image`, `gridSizes`,
  `isMasterpiece` (mặc định false), hai callback
  (:63–75). Chưa có tham số mặc định theo vị trí.
- `initState` (:93–98): `_gridSize = isMasterpiece ?
  _largestSize : gridSizes.first` (danh sách rỗng → null,
  nút Jigsaw disable theo fail-closed của config). Doc
  comment :20–23 ghi SA-J3-3: lựa chọn không được lưu,
  màn luôn mở ở cỡ đầu.
- Chip đổi được ở bức thường (:158–167); masterpiece thì
  chip khác bị vô hiệu (`onSelected: null`, :163–165)
  theo SA-MP-4.
- Danh sách cỡ đến từ config: shell truyền
  `_gameConfig.gridSizes` (`lib/app.dart:599-602`), đọc
  từ `config/game_config.json` (`"gridSizes": [3, 4, 6]`)
  qua `GameConfig.fromJson`
  (`lib/services/game_config.dart:41-57`); hằng dự phòng
  trong code `const [3, 4, 6]` (:24); config hỏng →
  fail-closed danh sách rỗng (:31-32).
  `test/services/game_config_test.dart:14` ghim config
  đang ship = [3, 4, 6].

### 1.2 Luồng bắt đầu ván

- Shelf → theme → puzzle select; chạm tile gọi shell
  `_openPuzzle` (`lib/app.dart:548`); shell nạp lại
  `themeAssets` của theme (:560–565, **chưa lọc level**)
  rồi push `ModeSelectScreen` (:598–622) với
  `isMasterpiece: asset.masterpiece`.
- Jigsaw: `onJigsawSelected(gs)` →
  `_startJigsaw` (`app.dart:687`) tra save đúng
  `(asset.id, gridSize)` (:700), popup Continue/New game
  nếu có save, rồi push màn chơi với cỡ đã chọn.
- Words: `onWordsSelected` push thẳng màn words
  (`app.dart:605-622`) — **không mang cỡ lưới**; words
  không có khái niệm cỡ lưới (doc comment
  mode_select_screen.dart:14–16).
- Đường Continue (thẻ ở Shelf, UI-4): `_openContinue`
  (`app.dart:352+`) bỏ qua mode select hoàn toàn, vào
  thẳng board ở cỡ của save đang dở.

### 1.3 Định nghĩa vị trí hiện tại

- `PuzzleAsset` **không có** trường vị trí/thứ tự
  (`lib/services/asset_loader.dart:24-66`); loader trả
  danh sách đúng thứ tự mảng manifest (:88–95).
- `computePuzzleCards`
  (`lib/features/puzzle_select/puzzle_progress.dart:65`)
  gán `position: cards.length + 1` (:119) — 1-based, chỉ
  đếm asset **Level 1 của theme, theo thứ tự manifest**
  (doc :11–13). Tile hiển thị đúng số này.
- Free trial dùng **cùng một định nghĩa**:
  `accessiblePuzzleIds`
  (`lib/services/accessible_puzzles.dart`) lọc
  `level == 1`, giữ thứ tự manifest, lấy `freeCount` bức
  đầu. Phòng đã đối chiếu trực tiếp code hai nơi (điểm
  cổng Opus ghi "không xác minh được từ gói" — đã khép:
  hai định nghĩa trùng nhau, vị trí trial 1–2 = vị trí
  ramp 1–2, cùng dải 3).

### 1.4 Lưu trữ và analytics (không đổi ở bước này)

- Save đang chơi khóa theo **(puzzle, gridSize)**: bảng
  `InProgress` khóa chính `{imageId, gridSize}`
  (`lib/data/app_database.dart:46-56`); một bức có thể
  có nhiều save song song, mỗi cỡ một save; đổi cỡ không
  phá save cỡ khác (`lib/data/progress_dao.dart:253-262,
  271-280, 330-337`).
- Hoàn thành ghi theo **(puzzle, mode)**, không theo cỡ
  (`progress_dao.dart:175-198`) — ngưỡng mở level 19/25
  không phụ thuộc cỡ người chơi chọn.
- Analytics: `puzzle_start`/`puzzle_complete` mang
  `grid_size` thật ở đường jigsaw; words không có khóa
  `grid_size` (`lib/services/analytics_events.dart:44-47,
  48-82`). Đo hiệu quả ramp bằng analytics hiện có là
  khả thi, không cần instrumentation mới.

### 1.5 Test đã khóa bị đụng (tests.lock 112 mục tại `abd43802`)

- `test/features/mode_select/masterpiece_mode_select_test.dart`:
  **WID-MP-03** (:64 — masterpiece khóa cỡ lớn nhất, chip
  khác disabled), WID-MP-04 (masterpiece vẫn cho Words),
  **WID-MP-05** (:106 — không cờ masterpiece thì giữ hành
  vi SA-PS-7).
- `test/features/mode_select/mode_select_hook_test.dart`
  (:72 bơm `gridSizes: [3, 4, 6]`; WID-MS-04).
- Golden `test/goldens/mode_select_dark.png` qua
  UI2-T5-11 (`test/theme/ui2_dark_goldens_test.dart:346`):
  bơm trực tiếp ModeSelectScreen với asset `space_1_07`
  (vị trí 7 — dải 1–8), không qua shell.
- Shell: `test/features/app_shell/masterpiece_flow_test.dart:136`,
  `unlock_flow_test.dart:540-544`,
  `analytics_flow_test.dart`, `word_play_test.dart:667-671`.
- `computePuzzleCards`:
  `test/features/puzzle_select/puzzle_view_model_test.dart`
  (:83, :123, :143).

## §2 — Đặc tả

### 2.1 Luật ramp (luật chính)

Với bức **jigsaw, không phải masterpiece**, thuộc
**Level 1**, khi mở ModeSelectScreen, cỡ được chọn sẵn là:

| Vị trí trong level | Cỡ mặc định |
|---|---|
| 1–8 | 3 |
| 9–17 | 4 |
| ≥ 18 | 6 |

- "Cỡ" là giá trị nguyên của cỡ lưới (3/4/6), không phải
  chỉ số trong danh sách config. Cỡ đích chỉ áp dụng khi
  có mặt trong `gridSizes` của config (§2.6).
- Đây **chỉ là điểm bắt đầu** của `_gridSize`. Mọi chip
  của bức thường luôn enabled; người chơi đổi chip tự
  do trước khi bấm Jigsaw, đúng hành vi hiện tại.
- Luật chỉ áp cho đường vào ván qua ModeSelectScreen.
  Đường Continue (§1.2) không qua màn này và không đổi.

### 2.2 Masterpiece — ưu tiên trước ramp, theo cờ

- Thứ tự ưu tiên khi mở màn: **(1) SA-MP-4 → (2) ramp
  §2.1 → (3) SA-PS-7** (cỡ đầu danh sách).
- Kiểm masterpiece bằng **cờ `asset.masterpiece`**, cấm
  suy từ vị trí 24. Bức có cờ ở bất kỳ vị trí nào cũng
  khóa cứng theo SA-MP-4; bức ở vị trí 24 mà không có cờ
  (nếu dữ liệu thay đổi) thì theo ramp như bức thường.
- Câu chữ luật (Paul xác nhận 14/12/2026, §0.2): **Luôn
  đổi được cỡ lưới, trừ bức masterpiece theo SA-MP-4
  (giữ nguyên).**
- WID-MP-03 phải xanh mà **không sửa một dòng nào** (§4.3).

### 2.3 Hàm thuần `positionInLevel` — định nghĩa vị trí duy nhất

- Chữ ký: `int? positionInLevel(List<PuzzleAsset>
  themeAssets, String puzzleId, int level)`.
- Ngữ nghĩa: duyệt `themeAssets` **đúng thứ tự được
  truyền vào** (thứ tự manifest như loader trả), chỉ đếm
  asset có `asset.level == level`; trả **vị trí 1-based
  của asset có `id == puzzleId`** trong dãy đã lọc; trả
  `null` nếu không tìm thấy.
- Đặt cạnh `computePuzzleCards` trong
  `lib/features/puzzle_select/puzzle_progress.dart`.
  `computePuzzleCards` **phải được tách** để gọi chính
  hàm này cho trường `position` của mỗi card (level = 1
  như hiện tại); output của `computePuzzleCards` không
  được thay đổi một giá trị nào (ghim bởi RAMP-T1-14).
- Cấm định nghĩa vị trí thứ hai ở bất kỳ đâu (shell,
  mode select, nơi khác) — cổng tĩnh §7 gác bằng grep.

### 2.4 Hàm thuần `rampDefaultGridSize` + `RAMP_LEVELS`

- Chữ ký (ghim cứng; PR test và PR feat không được đổi):
  `int? rampDefaultGridSize({required int level,
  required int? position, required List<int> gridSizes})`
  — tham số **đặt tên**, kiểu trả `int?`. Ký pháp
  `rampDefaultGridSize(level, position, gridSizes) → int`
  ở verdict Q3 là ký pháp ngữ nghĩa, không ghim dạng tham
  số; contract chọn tham số đặt tên vì `level` và
  `position` cùng kiểu `int`, gọi theo vị trí thì tráo đối
  số vẫn biên dịch được. Kiểu trả `int?` để danh sách rỗng
  có giá trị định nghĩa (mục 1 dưới). Trong `lib/` chỉ tồn
  tại đúng một hàm tên này; tên hàm và hằng là ghim.
- Hằng `RAMP_LEVELS = {1}` đặt cùng file §2.3.
- Ngữ nghĩa, theo thứ tự:
  1. `gridSizes` rỗng → trả `null` (giữ fail-closed hiện
     tại: shell truyền thẳng `null` làm `defaultGridSize`,
     màn giữ `_gridSize = null`, nút Jigsaw disable).
  2. `level ∉ RAMP_LEVELS` hoặc `position == null` →
     `gridSizes.first`.
  3. Ngược lại, cỡ đích theo bảng §2.1 (1–8 → 3;
     9–17 → 4; ≥ 18 → 6): đích **có** trong `gridSizes`
     → trả đích; đích **không có** trong `gridSizes` →
     `gridSizes.first`.
- Mở rộng ramp sang level khác: chỉ thêm level vào
  `RAMP_LEVELS` kèm test, và **chỉ khi Paul quyết
  riêng** — contract này không kích hoạt sẵn và không
  suy diễn cho Level 2–5.

### 2.5 Shell truyền `defaultGridSize`; màn không biết ramp

- `ModeSelectScreen` thêm tham số tùy chọn
  `defaultGridSize` kiểu `int?`, mặc định `null`.
- Khởi tạo `_gridSize` ở bức thường: dùng
  `defaultGridSize` khi nó khác null **và** có mặt
  trong `gridSizes`; ngược lại giữ đúng SA-PS-7
  (`gridSizes.first`, danh sách rỗng → null). Nhánh
  masterpiece của `initState` không đổi một ký tự
  ngữ nghĩa (§2.2).
- Shell `_openPuzzle` (`lib/app.dart`): sau khi nạp
  `themeAssets`, tính
  `position = positionInLevel(themeAssets, asset.id,
  asset.level)` rồi
  `resolved = rampDefaultGridSize(level: asset.level,
  position: position, gridSizes: _gameConfig.gridSizes)`
  và truyền `defaultGridSize: resolved` khi push
  ModeSelectScreen — kể cả khi asset có cờ masterpiece
  (màn bỏ qua giá trị này ở nhánh masterpiece, §2.2). Khi
  `gridSizes` rỗng hàm trả `null` (§2.4 mục 1) nên shell
  truyền thẳng kết quả, không rẽ nhánh riêng.
- ModeSelectScreen **không** nhận position, **không**
  import/gọi `positionInLevel`, `rampDefaultGridSize`
  hay `RAMP_LEVELS` (cổng tĩnh §7 gác bằng grep).
- Mọi lối mở ModeSelectScreen khác (test, golden, nơi
  gọi trực tiếp) không truyền `defaultGridSize` thì giữ
  hành vi SA-PS-7 nguyên vẹn — đây là lý do golden
  §4.3 không đổi.

### 2.6 Bảng fallback (ghim đầy đủ)

| Trường hợp | Mặc định mở màn |
|---|---|
| Masterpiece (theo cờ) | Cỡ lớn nhất, khóa cứng (SA-MP-4) |
| Level 1, vị trí 1–8, cỡ 3 ∈ config | 3 |
| Level 1, vị trí 9–17, cỡ 4 ∈ config | 4 |
| Level 1, vị trí ≥ 18, cỡ 6 ∈ config | 6 |
| Cỡ đích ∉ config | `gridSizes.first` |
| `position == null` (không tìm thấy id) | `gridSizes.first` |
| Level ∉ `RAMP_LEVELS` (hiện: level ≠ 1) | `gridSizes.first` |
| Config rỗng (fail-closed) | Như hiện tại (null, Jigsaw disable) |

### 2.7 Giữ nguyên (không đổi ở bước này)

- SA-J3-3: không lưu lựa chọn cỡ ở bất kỳ đâu (không
  thêm trường lưu trữ, không đọc lựa chọn cũ).
- Đường Continue ở Shelf; mode words (kể cả việc hàng
  chip hiện nhưng bị bỏ qua khi chọn Words); analytics
  (không thêm/bớt khóa hay sự kiện).
- Schema save/completion và mọi DAO/DB — **không
  migration**. Save song song theo (puzzle, gridSize)
  giữ nguyên ngữ nghĩa.
- Giao diện ModeSelectScreen ngoài chip selected ban
  đầu: không thêm chữ/nhãn/toast/animation (§0.4).
- Ngưỡng mở level, free trial, entitlement: không đổi
  (chỉ đối chiếu ở §1.3/§1.4, không sửa code).

## §3 — Phạm vi / không phạm vi

**Trong phạm vi:** `lib/features/puzzle_select/puzzle_progress.dart`
(tách `positionInLevel`, thêm `rampDefaultGridSize` +
`RAMP_LEVELS`), `lib/app.dart` (tính + truyền
`defaultGridSize` trong `_openPuzzle`),
`lib/features/mode_select/mode_select_screen.dart`
(tham số `defaultGridSize` + khởi tạo `_gridSize`),
test theo §4/§4.3, nhánh cổng RAMP-1 trong
`tool/check_e_step.sh`, `harness/tests.lock`,
`harness/MUSE_STEPS.md` + `harness/progress.md`.

**Ngoài phạm vi:**

- Sửa SA-MP-4 hay bất kỳ luật khóa masterpiece nào;
  sửa contract S2-03/S3-04/S3-04a.
- Màn chơi jigsaw/words, màn hoàn thành, Shelf/puzzle
  select (ngoài việc `computePuzzleCards` gọi hàm dùng
  chung — output không đổi), thẻ Continue.
- Đổi dữ liệu/manifest/config (`gridSizes` giữ
  [3, 4, 6]); validator; migration DB; analytics;
  RevenueCat.
- Kích hoạt ramp cho Level 2–5 (§2.4); Daily/Mystery/
  v1.1; SOUND-1; mode select §0.5(b) và trần cache
  §0.5(c) của WORDS-1 (giữ nguyên hàng đợi).
- Thêm tín hiệu UI kiểu nhãn "gợi ý" (Q5 đã bác); xử lý
  UX cho save dở ở cỡ khác mặc định mới (§9.2 — bước
  riêng nếu Paul muốn).
- Publish/build phát hành.

## §4 — Test viết trước (tiền tố RAMP-)

### 4.1 File

| File | Chứa |
|---|---|
| `test/features/puzzle_select/ramp_position_test.dart` (mới) | Unit: `positionInLevel`, `rampDefaultGridSize`, hồi quy `computePuzzleCards` — RAMP-T1-01/02/03/04/07/08/09/12/14 |
| `test/features/mode_select/ramp_mode_select_test.dart` (mới) | Widget ModeSelectScreen: RAMP-T1-05/06/10 |
| `test/features/app_shell/ramp_shell_test.dart` (mới) | Luồng shell `_openPuzzle` → ModeSelectScreen: RAMP-T1-11/13 |

PR test mang **stub tối thiểu** để suite biên dịch sạch
(theo lệ UI-3.1): `positionInLevel` → luôn `null`;
`rampDefaultGridSize` → `gridSizes.isEmpty ? null :
gridSizes.first`; `RAMP_LEVELS = {1}`; tham số
`defaultGridSize` có trên ModeSelectScreen nhưng chưa
được dùng trong `initState`. PR test **không** sửa thân
`computePuzzleCards` và không sửa `lib/app.dart`; việc
tách hàm và nối shell thuộc PR feat.
Đỏ thiết kế kỳ vọng: 01 (tổ hợp gridSizes [6, 4, 3]),
02, 03, 04, 06, 10, 11, 12, 13 đỏ; 05, 07, 08, 09, 14
xanh ngay trên stub (05 xanh vì nhánh masterpiece của
`initState` hiện có đã đúng — ca này ghim ưu tiên, bị
giết bởi mutant §5). PR test ghi rõ danh sách đỏ này;
lệch danh sách thì dừng và báo.

### 4.2 Danh sách ca (14 ca bắt buộc theo Q6 của verdict)

| ID | Ca | Kỳ vọng |
|---|---|---|
| RAMP-T1-01 | Vị trí 1 và 8, mỗi vị trí với gridSizes [3, 4, 6] và với gridSizes [6, 4, 3] (unit) | Mặc định 3 ở cả bốn tổ hợp — tổ hợp [6, 4, 3] để ca phân biệt được ramp với `gridSizes.first` |
| RAMP-T1-02 | Vị trí 9 và 17 (unit) | Mặc định 4 |
| RAMP-T1-03 | Vị trí 18 và 25 (unit) | Mặc định 6 |
| RAMP-T1-04 | Vị trí > 25 (unit, theme Level 1 có 27 bức dựng giả) | Mặc định 6 |
| RAMP-T1-05 | Widget: bơm ModeSelectScreen với `isMasterpiece: true`, `gridSizes: [3, 4, 6]`, `defaultGridSize: 3` (giá trị shell sẽ tính cho asset có cờ ở vị trí 2) | Mở ở 6 (cỡ lớn nhất), chip 3 và 4 disabled — cờ thắng mặc định ramp (SA-MP-4); WID-MP-03 vẫn là ca gốc, ca này ghim *ưu tiên theo cờ* khi màn nhận `defaultGridSize` khác cỡ lớn nhất |
| RAMP-T1-06 | Bức thường vị trí 18 (widget) | 6 selected, **mọi chip enabled và đổi được** sang 3 rồi vào ván ở 3 |
| RAMP-T1-07 | `level: 2` với `position: 10` và `position: 20`, gridSizes [3, 4, 6] (unit) | 3 (`gridSizes.first`) cả hai — vị trí được chọn để kết quả nếu áp ramp (4, 6) khác `gridSizes.first` |
| RAMP-T1-08 | `puzzleId` không có trong `themeAssets` (unit) | `positionInLevel` → null; mặc định `gridSizes.first` |
| RAMP-T1-09 | Config thiếu cỡ đích, `level: 1` (unit) — bốn tổ hợp: gridSizes [3, 6] ở vị trí 10; gridSizes [6, 3] ở vị trí 10; gridSizes [3, 4] ở vị trí 20; gridSizes [4, 3] ở vị trí 20 | `gridSizes.first` ở cả bốn, tức lần lượt 3, 6, 3, 4 — tổ hợp [6, 3] và [4, 3] để ca phân biệt được `gridSizes.first` với hằng 3 và với "cỡ có mặt gần đích nhất" |
| RAMP-T1-10 | SA-J3-3: mở bức vị trí 10 → đổi chip sang 3 → đóng → mở lại cùng bức (widget) | Lần mở lại chọn sẵn 4 |
| RAMP-T1-11 | Qua shell: mở bức vị trí 5 rồi đóng, mở bức vị trí 20 (shell) | Lần lượt 3 rồi 6 selected; không rò trạng thái giữa hai lần mở |
| RAMP-T1-12 | `themeAssets` theo thứ tự [A (L1), B (L1), C (L2), D (L1), E (L2)] (unit; gọi đúng dạng vị trí §2.3) | `positionInLevel(themeAssets, 'D', 1) == 3`; `positionInLevel(themeAssets, 'E', 2) == 2`; `positionInLevel(themeAssets, 'B', 1) == 2` — asset Level 2 xen giữa không làm lệch dãy Level 1, Level 2 đếm dãy riêng |
| RAMP-T1-13 | Bức vị trí 10 có save dở ở cỡ 3 (shell) | Mode select mở ở 4; save cỡ 3 không bị đụng; người chơi chọn lại 3 thì vào đúng nhánh save hiện tại (popup Continue/New game như hôm nay) |
| RAMP-T1-14 | `computePuzzleCards` sau khi tách hàm (unit) | Dãy `position` và mọi trường card y hệt trước khi tách (đối chiếu với kỳ vọng đã ghim từ hành vi hiện tại) |

### 4.3 Sửa khóa có kiểm soát + golden (phạm vi ghim)

Chỉ các mục sau được sửa trong `harness/tests.lock`
kèm ghi rõ vào PR test; ngoài danh sách này, file test
đã khóa **không** được đổi một byte:

- **WID-MP-05** (`masterpiece_mode_select_test.dart`):
  tham số hóa theo vị trí/mặc định **nếu** cách bơm màn
  của ca hiện tại bị ảnh hưởng bởi tham số
  `defaultGridSize`; nếu ca hiện tại bơm trực tiếp
  ModeSelectScreen không truyền mặc định (giữ hành vi
  SA-PS-7) thì **giữ nguyên không sửa** và PR test ghi
  rõ căn cứ. Không được đổi kỳ vọng của WID-MP-05 sang
  hành vi ramp — ca đó ghim đường không-ramp.
- Các ca shell đang assert mặc định cỡ đầu
  (`masterpiece_flow_test.dart`, `unlock_flow_test.dart`,
  `analytics_flow_test.dart`, `word_play_test.dart` —
  chỉ đúng những dòng assert bị hành vi mới làm đỏ
  thật, PR test liệt kê từng dòng và lý do).
- **Golden `mode_select_dark.png`: KHÔNG được đổi một
  byte** — asset chụp `space_1_07` ở vị trí 7 (dải 1–8)
  và ca golden bơm trực tiếp ModeSelectScreen không qua
  shell, không truyền `defaultGridSize` (§1.5, §2.5),
  nên mọi thay đổi byte là hồi quy. Bước này không sinh
  lại golden vì bất kỳ lý do nào; golden đỏ hoặc file
  ảnh đổi byte ở PR test hay PR feat thì DỪNG và báo
  Paul (§8).

**TUYỆT ĐỐI không sửa:** WID-MP-03 và toàn bộ
`masterpiece_mode_select_test.dart` ngoài WID-MP-05 có
điều kiện ở trên; mọi test đường Continue
(`mode_select_continue_golden_test.dart` và các ca
Continue ở shell); `puzzle_view_model_test.dart` (ca
hồi quy `computePuzzleCards` hiện có phải xanh nguyên
văn — RAMP-T1-14 là ca *thêm* ở file mới, không sửa
file này).

## §5 — Cổng CI + mutant bắt buộc

**Cổng CI (như lệ mọi bước):** PR contract/test/feat
đều phải xanh **5/5 job** trên đúng head được duyệt:
Static gates; Unit tests + coverage; Content pipeline;
Android integration tests; Release AAB trial build.
`verify_tests_lock` OK; `check_e_step.sh RAMP-1` OK
(nhánh cổng §7).

**Mutant bắt buộc** (test xanh mà mutant sống thì ca
coi như rỗng — luật §12): PR feat phải tự chạy **từng
mutant riêng lẻ** (mỗi lần đúng một đột biến, trên cùng
head feat), ghi trong PR bảng: mã mutant → diff đột biến
→ ca đỏ thực tế. Ca được nêu dưới đây phải đỏ; mutant
nào sống thì DỪNG và báo. Biên viết theo dạng `<=`; nếu
code feat dùng phép so sánh khác thì mutant là dịch đúng
biên đó ±1 cho ra cùng hệ quả ghi trong ngoặc.

- M-B1 — biên dải 1 `<= 8` → `<= 7` (vị trí 8 ra 4):
  RAMP-T1-01 phải đỏ.
- M-B2 — biên dải 1 `<= 8` → `<= 9` (vị trí 9 ra 3):
  RAMP-T1-02 phải đỏ.
- M-B3 — biên dải 2 `<= 17` → `<= 16` (vị trí 17 ra 6):
  RAMP-T1-02 phải đỏ.
- M-B4 — biên dải 2 `<= 17` → `<= 18` (vị trí 18 ra 4):
  RAMP-T1-03 phải đỏ.
- M-04a — trong `rampDefaultGridSize`, thay giá trị trả
  về ở nhánh mà RAMP-T1-04 khẳng định bằng
  `gridSizes.first`: RAMP-T1-04 phải đỏ.
- M-04b — cùng nhánh đó, trả cỡ của dải kề (dải 3 ↔ 4,
  dải 4 ↔ 6): RAMP-T1-04 phải đỏ. PR feat ghi rõ dòng
  của nhánh đã đột biến.
- M-06a — thay giá trị trả về ở nhánh dải 18–25 (nhánh
  mà RAMP-T1-03 và RAMP-T1-06 khẳng định) bằng
  `gridSizes.first`: RAMP-T1-03 phải đỏ. RAMP-T1-06 chỉ
  được tính là ca giết mutant này nếu ca 06 lấy
  `defaultGridSize` bằng lời gọi `rampDefaultGridSize`;
  PR test ghi rõ ca 06 lấy `defaultGridSize` từ đâu.
- M-06b — cùng nhánh đó, trả cỡ của dải kề: RAMP-T1-03
  phải đỏ (cùng điều kiện về RAMP-T1-06 như M-06a). PR
  feat ghi rõ dòng của nhánh đã đột biến.
- M-07 — bỏ kiểm `RAMP_LEVELS` (áp ramp cho mọi level):
  RAMP-T1-07 phải đỏ.
- M-09a — thiếu cỡ đích thì trả cỡ lớn nhất của
  `gridSizes`: RAMP-T1-09 phải đỏ.
- M-09b — thiếu cỡ đích thì trả hằng `3`: RAMP-T1-09
  phải đỏ.
- M-09c — thiếu cỡ đích thì trả cỡ có mặt gần đích
  nhất: RAMP-T1-09 phải đỏ.
- M-10 — màn khởi `_gridSize` từ cỡ người chơi chọn lần
  trước (biến static/singleton) thay vì
  `defaultGridSize`: RAMP-T1-10 phải đỏ.
- M-12 — bỏ lọc `level == level` trong
  `positionInLevel`: RAMP-T1-12 phải đỏ.
- M-05 — đảo thứ tự ưu tiên trong `initState` (dùng
  `defaultGridSize` trước nhánh masterpiece):
  RAMP-T1-05 phải đỏ (ca bơm `defaultGridSize: 3` theo
  §4.2).
- M-11a — shell truyền `gridSizes.first` thay vì kết quả
  ramp: RAMP-T1-11 và RAMP-T1-13 phải đỏ.
- M-11b — shell tính `resolved` một lần rồi dùng lại cho
  lần mở sau: RAMP-T1-11 phải đỏ.
- M-13 — shell truyền cỡ của save dở làm
  `defaultGridSize` khi bức có save: RAMP-T1-13 phải đỏ.
- M-14a — `computePuzzleCards` tự đếm lại thay vì gọi
  `positionInLevel`: cổng tĩnh §7 (grep) phải FAIL;
  RAMP-T1-14 giữ xanh là chưa đủ.
- M-14b — `computePuzzleCards` gọi `positionInLevel`
  nhưng gán `position` lệch 1 (kết quả − 1): RAMP-T1-14
  phải đỏ.

## §6 — Cổng máy thật + nghiệm thu

**Không có cổng PERF riêng cho RAMP-1.** Lý do ghi rõ:
bước này không đổi bề mặt vẽ, animation hay đường
render nào — chỉ đổi giá trị khởi tạo của chip selected
trên ModeSelectScreen và thêm hai hàm thuần + một phép
tính vị trí ở shell. Trần `perf_04_p90_ms` và luật
§0.5(6) của UI-3.1 không bị kích hoạt; nếu PR feat bị
phát hiện có đụng đường render thì dừng và trình lại
cổng này.

### 6.1 Giả lập (sau merge, khuôn các bước trước)

Chạy trên AVD chuẩn: mở một theme, vào các bức ở vị
trí 1, 8, 9, 17, 18, 24, 25 — kiểm chip chọn sẵn đúng
§2.1/§2.2 và đổi chip được (trừ 24); chụp màn làm hồ
sơ. PASS khi 7/7 vị trí khớp.

### 6.2 Máy thật A23 — nghiệm thu của Paul (không chặn merge)

Trên A23 (máy chuẩn của dự án), Paul mở thử trong một
theme bất kỳ:

- Vị trí 8 → mở ở 3; vị trí 9 → mở ở 4; vị trí 17 → mở
  ở 4; vị trí 18 → mở ở 6 và **đổi xuống 3 được**;
  vị trí 25 → mở ở 6.
- Vị trí 24 (masterpiece): mở ở 6, chip khác **bị
  khóa** như hôm nay.
- Một bức có save dở ở cỡ khác mặc định: mở màn vẫn
  theo ramp; chọn lại cỡ của save thì gặp popup
  Continue như hôm nay.

Nghiệm thu ghi vào §6 này bằng PR docs sau merge như
lệ UI-3.1 (PR #141). Trải nghiệm thực tế (chip có dễ
nhận ra là gợi ý không) do Paul cảm nhận; thay đổi UI
vì nghiệm thu là bước riêng, không thuộc contract này.

## §7 — Phạm vi file theo PR + nhánh cổng RAMP-1

Paul là code owner duy nhất; lời duyệt tính cho đúng
head lúc đăng (lệ đứng yên).

| PR | Đường chạm chính | Paul duyệt gì |
|---|---|---|
| Contract | `harness/contracts/RAMP-1.md` (file này) | §0.1–§0.4 theo lời duyệt thống nhất §0 |
| Test | 3 file test mới §4.1; sửa khóa §4.3 (chỉ các mục đã liệt kê); stub tối thiểu §4.1 chỉ ở `lib/features/puzzle_select/puzzle_progress.dart` (thêm `positionInLevel`, `rampDefaultGridSize`, `RAMP_LEVELS` dạng stub; không sửa thân `computePuzzleCards`) và `lib/features/mode_select/mode_select_screen.dart` (thêm tham số `defaultGridSize`, không đọc trong `initState`); không chạm `lib/app.dart`; `harness/tests.lock` | Danh sách đỏ kỳ vọng §4.1 + 14 ca §4.2 + phạm vi sửa khóa §4.3 + đúng hai file stub nêu ở cột trái |
| Feat | `lib/features/puzzle_select/puzzle_progress.dart` (§2.3/§2.4), `lib/app.dart` (§2.5), `lib/features/mode_select/mode_select_screen.dart` (§2.5); `tool/check_e_step.sh` nhánh RAMP-1 (dưới đây) + `tool/evaluate.sh` một dòng, `harness/MUSE_STEPS.md`, `harness/progress.md` | Nội dung feat đúng contract; một dòng ci.yml RAMP-1 theo lệ ci.yml hiện hành (phòng tự dán + commit qua Chrome của Paul, đọc lại hash khớp byte) |

Không PR nào của bước này sửa `.github/CODEOWNERS`,
`harness/ux_rubric.md`, `content/`, `config/`, DAO/DB,
`lib/engine/**`, `lib/data/**`, `lib/services/**`
(trừ khi §2.3 đặt hàm khác — đã ghim đặt ở
puzzle_progress.dart, nên `lib/services/**` không đổi),
`integration_test/**`, thresholds.

**Nhánh `check_e_step.sh RAMP-1`** (feat cài đúng định
nghĩa này, không tự nới):

- File phải tồn tại: `lib/features/puzzle_select/puzzle_progress.dart`,
  `lib/app.dart`,
  `lib/features/mode_select/mode_select_screen.dart`,
  3 file test mới §4.1.
- Không test bị skip trong 3 file test mới (grep
  `skip:`/`@Skip(`/`markTestSkipped(` như lệ).
- Mọi ID `RAMP-T1-01`..`RAMP-T1-14` có mặt đúng một
  lần trong đúng file §4.1 của chúng.
- `positionInLevel` được định nghĩa đúng một lần
  trong `lib/` (grep định nghĩa trên toàn `lib/`: đúng
  1 kết quả, nằm ở puzzle_progress.dart).
- Thân `computePuzzleCards` (trích bằng awk từ dòng khai
  báo `computePuzzleCards(` tới dòng đầu tiên khớp `^}`
  sau đó — hàm top-level) phải thỏa cả ba:
  (i) có ≥ 1 lời gọi `positionInLevel(`;
  (ii) không còn khớp `length\s*\+\s*1`;
  (iii) trường `position:` của card được gán từ kết quả
  lời gọi đó: hoặc có dòng khớp
  `position:\s*positionInLevel\(`, hoặc lấy tên biến
  `X` từ dòng khớp `(\w+)\s*=\s*positionInLevel\(` và có
  dòng khớp `position:\s*X\b`.
  Thiếu bất kỳ điều kiện nào → FAIL. Nếu khai báo
  `computePuzzleCards` không phải hàm top-level thì
  nhánh cổng phải trích thân theo cặp ngoặc tương ứng
  và PR feat ghi rõ cách trích.
- `rampDefaultGridSize` và `RAMP_LEVELS` xuất hiện
  trong puzzle_progress.dart.
- `defaultGridSize` xuất hiện trong
  mode_select_screen.dart; ba định danh
  `positionInLevel`/`rampDefaultGridSize`/`RAMP_LEVELS`
  **không** xuất hiện trong mode_select_screen.dart.
- `harness/tests.lock` có mục cho 3 file test mới.
- Xanh thì in đúng `check_e_step: OK for RAMP-1`.

## §8 — Điều kiện merge / xong bước

Theo luồng merge của dự án tại thời điểm chạy chồng
(Claude merge, hoặc ủy quyền tạm khi còn hiệu lực — ba
khóa: Opus OK trên đúng head, Paul duyệt code owner
trên đúng head, CI 5/5 trên head đó):

- CI 5/5 trên PR feat và trên main sau merge;
  `check_e_step.sh RAMP-1` OK; `verify_tests_lock` OK.
- **Diff `test/` + `tests.lock` giữa nhánh test và
  nhánh feat rỗng** — trừ đúng các mục sửa khóa §4.3 đã
  duyệt ở PR test mà cả hai nhánh cùng mang.
- **Golden ngoài §4.3 đổi byte thì DỪNG và báo
  issue #2.**
- Toàn suite tại máy xanh (số ca ghi trong PR);
  validator manifest 0 error (bước này không đụng dữ
  liệu — chạy để chứng minh không hồi quy pipeline).
- Maestro các flow hiện có xanh không sửa một byte.
- Bước 9 trên main PASS; §6.1 giả lập đạt; §6.2 nghiệm
  thu A23 của Paul ghi bổ sung sau (không chặn merge).
- Hàng đợi `harness/MUSE_STEPS.md` cập nhật: RAMP-1
  xong → kế tiếp **mode select** (§0.5(b) của WORDS-1),
  rồi **trần cache + evict** (§0.5(c)); SOUND-1 sau khi
  xong hết phần UI.

## §9 — Ghi nhận

### 9.1 Kiểm xung đột đã làm khi viết contract

- **Free trial ↔ vị trí ramp:** đối chiếu code
  `accessible_puzzles.dart` với `puzzle_progress.dart`
  — cùng định nghĩa (lọc Level 1, thứ tự manifest) nên
  không lệch (khép điểm "không xác minh được" của
  verdict cổng Q1).
- **Ngưỡng mở level 19/25:** completion không theo cỡ
  (§1.4) nên ramp không thể làm người chơi kẹt mở
  level; dải 6×6 bắt đầu ở 18, ngay trước mốc 19 —
  cổng Q1 đã cân nhắc và giữ biên vì chip luôn đổi
  được.
- **SA-MP-4 ↔ "luôn đổi được":** hòa bằng câu chữ §0.2
  do Paul xác nhận 14/12/2026; khóa theo cờ, không theo
  vị trí (RAMP-T1-05 ghim).
- **SA-J3-3 ↔ mặc định theo vị trí:** không xung đột —
  SA-J3-3 cấm *lưu lựa chọn*, RAMP-1 chỉ đổi *điểm bắt
  đầu* mỗi lần mở (RAMP-T1-10 ghim).

### 9.2 Nợ và rủi ro giữ nguyên (không thuộc bước này)

- **Save dở ở cỡ khác mặc định mới** (verdict cổng, mục
  rủi ro): người chơi có save 3×3 ở bức vị trí 10, sau
  RAMP-1 màn mở ở 4 và họ có thể vô tình bắt đầu ván 4
  mới trong khi save 3 vẫn nằm đó. Mode select hiện
  không báo cỡ nào đang có save. RAMP-T1-13 ghim hành
  vi không phá save; xử lý UX (nếu cần) là bước riêng.
- **Theo dõi "bức tường 6×6" ở vị trí 18–19** bằng
  analytics `grid_size` sẵn có (tỷ lệ hạ chip, tỷ lệ
  bỏ giữa ván) — chỉ là gợi ý theo dõi sau phát hành,
  không instrumentation, không thuộc bước này.
- Nợ test mức shell cho cờ masterpiece của UI-3.1 và
  các nợ đã ghi ở các contract trước: giữ nguyên hàng
  đợi, không gộp vào bước này.

### 9.3 Chưa có nguồn — cấm tự điền

- Số bức mỗi level của Level 2–5 (chưa mở) — contract
  không giả định; `RAMP_LEVELS = {1}` là hệ quả trực
  tiếp (§2.4).
- Hành vi người chơi thật với mặc định mới (tỷ lệ đổi
  chip) — chưa có dữ liệu; §9.2 ghi cách theo dõi,
  contract không khẳng định hiệu quả giữ chân.

### 9.4 Sự kiện đã kiểm chứng (sự kiện → nguồn)

| Sự kiện | Nguồn |
|---|---|
| Ba dải vị trí + nguyên tắc gợi ý | Paul chốt 07:50 AEDT 13/12/2026, `queue-ramp-1.md` |
| Cổng thiết kế Q1–Q6 + 9 ràng buộc | Verdict Opus 14/12/2026, `api-review-ramp1-gate/verdict-1.md` |
| Masterpiece khóa cứng (phương án (a)) | Paul xác nhận 14/12/2026 qua điều phối (chọn (b) 11:55 rồi đổi ý ngay — bản chốt (a)) |
| Mặc định hiện tại = `gridSizes.first`; SA-J3-3 | mode_select_screen.dart:93–98 + doc :20–23; S2-03.md:87 |
| SA-MP-4 khóa cỡ lớn nhất theo cờ | S3-04a.md:157; mode_select_screen.dart:93–95, 163–165 |
| Vị trí = index manifest Level 1, 1-based | puzzle_progress.dart:65, 119 + doc :11–13 |
| Free trial cùng định nghĩa vị trí | accessible_puzzles.dart (lọc level 1, thứ tự manifest) đối chiếu puzzle_progress.dart |
| Save theo (puzzle, gridSize); completion theo (puzzle, mode) | app_database.dart:46–56; progress_dao.dart:175–198, 253–262 |
| Audit tại main | `abd438027012a620ed1abbcb84c802b300b8676e` |

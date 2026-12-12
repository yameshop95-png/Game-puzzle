# Contract UI-4 — Shelf skin + thẻ Continue

Bước **UI-4** là bước cuối của cổng thiết kế UI/UX: verdict cổng
Opus `7516341004` chốt thứ tự triển khai Step 0 (harness) → UI-1
(token/font) → UI-2 (theme Tối + Settings) → UI-3 (nghi thức hoàn
thành) → **UI-4 "Shelf skin + Continue card"**. UI-1/UI-2/UI-3 đã
đóng; WORDS-1, LAND-1 và **SAVE-1** chen vào trước theo quyết định
thứ tự của Paul và cả ba đã merge — main hiện tại
`34368dfc88b3c9eb5351f9fbce4e05c466ea5440` (SAVE-1 merge ở PR
#129). Mọi số/code trong contract này audit tại main `34368dfc`
(worktree ui4-contract). Các sự kiện và nguồn của chúng liệt kê ở
mục "Sự kiện đã kiểm chứng" cuối file; những gì chưa có nguồn nằm
ở mục "Chưa có nguồn — cấm tự điền" và **không** được viết thành
đặc tả trong §2.

## §0 — Quyết định

### 0.1 Đã chốt từ trước (không mở lại ở PR này)

1. **Tên/đánh số bước:** UI-4, tiền tố test `UI4-`, nhánh cổng
   `check_e_step.sh UI-4`, một dòng ci.yml UI-4 (Paul áp qua web
   UI như lệ). UI-4 là bước cuối của cổng UI/UX (UI-2.md:125 "Kệ
   + Continue (UI-4)"; UI-3 §11 cùng ghi nhận).
2. **Bản thiết kế A "Tập tranh bảo tàng"** là hướng đã chốt cho
   toàn cổng (Paul chốt 08/12/2026 trên mẫu thử; bản A được mô tả
   trong `~/workspace/puzze-game/design-gate-uiux-2026-12-08.md`):
   giấy ấm & mực nâu, cáo cam điểm nhấn, Fraunces cho tiêu đề,
   chất liệu giấy + dấu mộc + **Kệ sưu tập (Shelf)**. UI-4 không
   mở lại hướng thiết kế.
3. **Rubric §5 áp cho UI-4** như mọi bước UI-1..UI-4
   (ux_rubric.md §5): token duy nhất, tương phản theo thresholds,
   bất biến hai theme, vùng chạm 56 dp cho điều khiển, bề rộng
   cổng 320/390/834/1112, chữ 200% ở 320 dp, nhãn TalkBack đầy
   đủ, flow Maestro khóa xanh không sửa.
4. **Token đã có sẵn từ UI-1/UI-2, UI-4 không định nghĩa token
   màu mới:** `PaperFoxTokens` (`lib/theme/paper_fox_tokens.dart`)
   — trong đó hai token sinh ra để dành cho bước này:
   `progressFill`/`progressTrack` (UI-1 D4) và `disc` (đĩa giấy
   lót dấu mộc/icon đè thumbnail); thêm `surface`/`card`/`edge`
   cho chất liệu folio (§2.2).
5. **Widget nấc tiến độ "19 of 25" thuộc UI-4:** UI-1 D4 ghim
   "số đặt NGOÀI fill, không đè lên fill" (ghi chú verdict
   `7527186574`); UI-1 chỉ định nghĩa token, UI-3 §11 chuyển hẳn
   widget này sang UI-4.
6. **Máy chuẩn:** Galaxy A23 của Paul (thresholds.yaml
   `reference_device`: SM-A235F/DS, Android 14, RAM 4 GB);
   nghiệm thu máy thật theo §6 là cổng phát hành, không chặn
   merge (rubric §5.3).
7. **OP-1 = B và SAVE-1 đi trước — ĐÃ THI HÀNH XONG:** khôi
   phục ván dở thật đã làm ở bước riêng **SAVE-1** và đã merge
   (main `34368dfc`, PR #129; contract `harness/contracts/SAVE-1.md`).
   UI-4 dùng đúng tầng dữ kiện của SAVE-1, không xây tầng lưu
   mới: `latestInProgress()`/`allInProgress()`/`inProgressFor()`/
   `deleteInProgress()` và hàm `inProgressPercent()` của
   `lib/data/progress_dao.dart` (§1.2). Định nghĩa % là của
   SAVE-1 §2.6 (mảnh đúng ô nhà / tổng, làm tròn xuống) — UI-4
   không định nghĩa lại.
8. **Hiển thị hoàn thành theme theo hướng lai "tuyến đường sáng
   dần" (Paul duyệt 16:31 AEDT 12/12/2026):** giữ khung album
   của bản A — 25 tranh của một theme nối thành một tuyến theo
   thứ tự manifest: tranh đã solved **sáng lên + dấu mộc**,
   tranh chưa tới **mờ + khung viền**, đích cuối tuyến là
   masterpiece vị trí 24. Paul loại bản đồ kho báu thật vì
   **khó cho người lớn tuổi**; hướng lai lấy cảm giác "đi dọc
   tuyến, sáng dần tới đích" mà không đổi mô hình điều hướng
   album đã chốt. Bề mặt của tuyến là màn puzzle select (nơi 25
   tranh của theme hiển thị — §2.3); số đo/hình dạng đường nối
   chưa có nguồn — không tự điền (mục chưa có nguồn #4).
9. **Mẫu Continue đã chốt (Paul, theo đề xuất của phòng từ bộ
   mẫu nghiên cứu):** thẻ Continue riêng với **số % chữ lớn**
   (Mẫu 2 của `~/workspace/puzze-game/ui4-progress-patterns/PATTERNS.md`,
   độ hợp 5/5) + **badge % trên tile tranh** (Mẫu 3, 5/5). Thẻ
   nằm yên trong Shelf như thẻ thường trực ở đầu danh sách —
   **không** làm popup nổi che màn (lưu ý của Mẫu 2 trong
   PATTERNS.md). Nhiều ván dở cùng lúc: SAVE-1 OP-4(a) đã chốt
   một bản lưu mỗi (puzzle, grid) và thẻ Continue chỉ trỏ ván
   mới nhất; các ván còn lại hiện qua badge % trên tile (§2.3).

### 0.2 ĐÃ CHỐT — Paul chốt 12/12/2026 qua chat điều phối

Mọi điểm dưới đây đã quyết xong; PR contract này ghi chúng thành
đặc tả thi hành, không còn điểm §0 nào chờ chốt. Lời duyệt của
Paul trên PR contract xác nhận §0.1 + §0.2 như đã ghi.

1. **OP-1 — Ngữ nghĩa thẻ Continue = B (đã thi hành ở SAVE-1).**
   Thẻ Continue trỏ **ván dở mới nhất** do SAVE-1 lưu **trong số
   các bản lưu hợp lệ có `imageId` thuộc tập truy cập được của
   §2.1** (thứ tự theo định nghĩa của SAVE-1 `latestInProgress`
   — `updated_at` lớn nhất, khóa phụ tất định (imageId, gridSize)
   tăng dần khi hòa — áp **sau** khi lọc theo tập truy cập được;
   bản lưu mới hơn nhưng ngoài tập không chặn thẻ trỏ tới bản
   hợp lệ kế tiếp; % theo §2.6 của SAVE-1). Phương án A (đích
   suy từ lần solved gần nhất) và OP-7 (quy tắc đích của A)
   **hết hiệu lực**, chỉ giữ làm hồ sơ ở bản nháp tiền thân của
   contract này. Chi tiết thi hành: §2.1.
2. **OP-2 — Skin Shelf = (iii):** skin folio áp cho **cả hai**
   màn: thẻ theme ở màn chọn theme (Shelf) **và** thẻ puzzle ở
   puzzle select; cộng widget nấc tiến độ D4 **chỉ trên thẻ
   theme**. Không đặt nấc tiến độ ở puzzle select — màn đó đã có
   sẵn dòng chữ "`<solved>` of `<total>` solved" ở header
   (puzzle_select_screen.dart:119–126), thêm nấc là trùng tín
   hiệu; thẻ puzzle chỉ đổi skin + mang tín hiệu solved/badge
   (§2.3).
3. **OP-3 — Chưa có ván dở thì ẩn thẻ Continue = (a).** Đọc theo
   ngữ nghĩa B: khi không tồn tại bản lưu ván dở hợp lệ nào
   trỏ tới puzzle đang truy cập được (§2.1), màn đầu **không
   có** thẻ Continue — Shelf chỉ gồm 5 thẻ theme. Không có thẻ
   "bắt đầu" giả danh Continue (sai kỳ vọng, P6).
4. **OP-4 — Hết đích Continue thì ẩn thẻ = (a), đọc theo ngữ
   nghĩa B.** Khi không còn bản lưu hợp lệ + truy cập được,
   thẻ ẩn — trường hợp "solved hết Level 1" nằm trong đó: ván
   jigsaw đã hoàn thành không còn bản lưu (SAVE-1 §2.4 xóa bản
   lưu khi ván jigsaw solved), nên solved hết Level 1 mà
   không còn ván dở nào thì không có thẻ. **Diễn giải đã xác
   nhận (verdict Opus phần A):** mọi bản lưu hợp lệ mà
   `imageId` nằm trong tập truy cập được định nghĩa ở §2.1
   (đúng tập `accessiblePuzzleIds` trả về tại thời điểm tính
   thẻ) là ván dở thật của người chơi — thẻ hiện cho ván đó,
   bất kể puzzle thuộc level nào; ẩn nó sẽ mâu thuẫn chính
   OP-1 = B. Việc level cao hơn 1 có nằm trong tập đó hay
   không là hành vi hiện có của `accessiblePuzzleIds`, UI-4
   không mở rộng/thu hẹp. Không trỏ sang puzzle ngoài tập đó,
   không trỏ masterpiece làm nút "chơi lại" mặc định.
5. **OP-5 — Dấu mộc + ngày hoàn thành = (a), làm đủ ở UI-4.**
   Puzzle đã solved mang dấu mộc (vẽ bằng token, cùng ngôn ngữ
   UI-3 §2.4) + ngày hoàn thành lấy từ cột `solved_at` (lần
   solved **đầu tiên** — ngữ nghĩa cột, xem §1.3). Cần thêm một
   hàm đọc DAO thuần (không migration) — ghim ở §2.4.
   **Định dạng ngày Paul chốt: "12 Dec 2026"** — mẫu
   `d MMM yyyy`, tháng viết tắt tiếng Anh (Jan…Dec), ngày không
   có số 0 dẫn đầu, năm 4 chữ số, locale en. `pubspec.yaml`
   hiện **không** có gói `intl` — định dạng cài bằng hàm thuần
   của dự án (§2.4), không thêm dependency.
6. **OP-6 — Bộ golden theo đề xuất của phòng:** tạo lại
   `theme_select.png` + `theme_select_dark.png` (byte chắc chắn
   đổi vì skin đổi màn này), **thêm** golden mới cho trạng thái
   Shelf có thẻ Continue ở cả hai theme, và — hệ quả của OP-2
   (iii) — tạo lại 6 golden puzzle_select (§5.1). Mọi tạo lại
   theo cách (a) Paul đã chốt ở UI-1 §0: tạo lại trong chồng,
   khóa hash mới, Paul duyệt.

## §1 — Hiện trạng đo được (main `34368dfc`)

### 1.1 Màn đầu hiện tại là màn chọn theme — chưa có "Shelf", chưa có Continue

- Home của app là `ThemeSelectScreen` (`lib/app.dart:269–283`:
  `home:` là Builder dựng `ThemeSelectScreen` với
  `AssetThemeProgressProvider`). Tên "Shelf/Kệ" trong các
  contract (UI-1 §6, UI-2:125, UI-3 §11) chỉ màn này.
- Cấu trúc hiện tại
  (`lib/features/theme_select/theme_select_screen.dart`):
  AppBar chỉ có 3 nút (Store, Privacy Policy, Settings — UI-2
  thêm bánh răng); thân là `ListView.separated` 5 thẻ theme;
  mỗi thẻ là `Card` Material mặc định: tên theme (`titleLarge`),
  dòng phụ "`<n>` solved" chỉ khi n > 0, icon khóa
  `Icons.lock` ở góc trên-phải khi gate level kế tiếp chưa mở.
  **Không thumbnail, không nấc tiến độ, không dấu mộc, không
  thẻ Continue ở bất cứ đâu** (grep `shelf|Shelf|Continue`
  trong `lib/` chỉ trúng `ContinueGameDialog` của SAVE-1 ở
  `lib/features/mode_select/` và đường `_startJigsaw` —
  không có bề mặt Continue nào trên màn đầu).
- Thẻ theme mang một node semantics duy nhất: nhãn
  "`<Name>` theme[, `<n>` solved][, locked]" (SA-S5-6/SA-UI-7,
  `_ThemeCard._label` trong theme_select_screen.dart) — nhãn
  này đã khóa bởi test hiện có (§1.4); skin đổi hình, không
  đổi nhãn.
- Màn hình này nhận dữ kiện qua interface
  `ThemeProgressProvider` (`loadThemes()` —
  theme_progress.dart). **Interface này không được thêm
  method:** ~10 file test đã khóa có fake `implements
  ThemeProgressProvider` (theme_select_test.dart:13,
  ui2_dark_goldens_test.dart:77, theme_invariance_test.dart:76
  và các file store/settings/privacy/text_scale khác) — thêm
  method là phá mọi fake đó. Dữ kiện Continue đi qua provider
  riêng, tùy chọn, theo đúng tiền lệ callback tùy chọn của
  chính màn này (AppBar chỉ hiện khi có callback — §2.1).

### 1.2 Dữ kiện ván dở đã có sẵn (SAVE-1, main `34368dfc`)

- Bảng `in_progress` (app_database.dart, `schemaVersion => 2`
  tại :72): khóa chính (image_id, grid_size); cột `placed`
  (JSON `Board.toMap()`), `tray_order`, `elapsed_ms`,
  `updated_at`. Một bản lưu mỗi (puzzle, grid) — SAVE-1
  OP-4(a).
- DAO (`lib/data/progress_dao.dart`) — toàn bộ hàm hiện có:
  `markSolved` (:161), `isSolved` (:189), `solvedIds` (:201),
  `getSetting` (:211), `setSetting` (:220),
  `saveInProgress` (:253), `inProgressFor` (:269),
  `allInProgress` (:296), `latestInProgress` (:306),
  `deleteInProgress` (:324); kiểu `InProgressSave` (:25) mang
  `imageId`, `gridSize`, `placed`, `trayOrder`, `elapsedMs`,
  `updatedAt`.
- `allInProgress()` trả **mọi bản lưu hợp lệ** (hàng hỏng bị bỏ
  qua ở tầng DAO — `_validSaveFromRow` :283 áp kiểm chéo
  SAVE-1 §2.5); doc comment của hàm ghi đích danh "UI-4 lists
  them from here" (SAVE-1 §2.8). Thứ tự trả về **không** được
  sắp xếp — nơi dùng phải tự sắp theo `updatedAt`.
  `latestInProgress()` trả bản lưu hợp lệ có `updatedAt` lớn
  nhất, hòa thì khóa phụ (imageId, gridSize) tăng dần — đây là
  quy tắc "mới nhất" mà §2.1 dùng, có lọc truy cập thêm ở tầng
  view model.
- `inProgressPercent(placed)` (:79) là hàm % duy nhất: floor
  (100 × mảnh đúng ô nhà / tổng), toàn trị (không bao giờ ném
  — verdict PR #129 phần 2 §C); doc comment ghi "One definition
  for every surface (Continue card, tile badge) — UI-4 never
  recomputes it from raw data".
- Đường khôi phục đã có: `_startJigsaw`
  (lib/app.dart:565) nhận (asset, gridSize), hỏi
  `inProgressFor`, hiện `ContinueGameDialog` (mode_select) khi
  có bản lưu, và đẩy `JigsawPlayScreen` với `initialSave`.
  SAVE-1 §2.8: sự kiện `logPuzzleStart` bắn ở điểm điều hướng
  cho cả ván khôi phục — Continue là một lần bắt đầu thường.

### 1.3 Dữ kiện tiến độ đã có + một hàm đọc còn thiếu

- `ThemeViewModel` (theme_progress.dart): mỗi theme có
  `puzzleCount` (đếm từ manifest), `solvedCount` (solved ở
  **either mode** — hợp jigsaw ∪ word theo lệ E5),
  `nextLevelLocked` (gate 75% trên tập level-1 sở hữu;
  thresholds.yaml `gate_threshold: 0.75`).
  `computeThemeViewModel` là hàm thuần có test gọi trực tiếp —
  khuôn cho hàm tính thẻ Continue ở §2.1.
- `PuzzleCardViewModel` (puzzle_progress.dart:8): từng puzzle
  level 1 theo thứ tự manifest, có `position` (1-based),
  `solved` (either mode), `locked` (ngoài tập truy cập được —
  `accessiblePuzzleIds`, `lib/services/accessible_puzzles.dart:25`).
- Màn puzzle select: header "`<solved>` of `<total>` solved"
  (puzzle_select_screen.dart:119–126); thẻ puzzle
  (`_PuzzleCard`, :163 trở đi) có thumbnail thật
  (`ResizeImage(AssetImage('content/<thumb>'), width: 600)`),
  badge trên-phải (khóa khi locked, `Icons.check_circle` khi
  solved), pill "Masterpiece" trên-trái + viền 2px cho
  masterpiece (S3-04a), nhãn semantics
  "`Puzzle {n}, {title}[, masterpiece][, locked|, solved]`"
  — dạng locked thắng khi cả hai.
- Bảng `progress` (app_database.dart:13–25): khóa chính
  (image_id, mode); cột `solved_at` giữ lần solved **đầu
  tiên** cho từng (image, mode) (`markSolved` upsert không
  ghi đè `solved_at`, progress_dao.dart:161–188). Ngày hoàn
  thành của một puzzle = `solved_at` **sớm nhất trong hai
  mode** (puzzle solved ở either mode theo E5 — ngày trưng
  là ngày người chơi hoàn thành nó lần đầu, ở bất kỳ mode
  nào).
- **DAO vẫn chưa có hàm đọc `solved_at`** — kiểm lại trên
  main `34368dfc`: danh sách hàm ở §1.2 là toàn bộ; chỉ đọc
  được danh sách id đã solved. Hàm đọc cần thêm ghim ở §2.4
  (đọc thuần, không migration, không đổi schema).

### 1.4 Điều khoản/test đã khóa bị chạm

`harness/tests.lock` hiện có 99 dòng. Các mục liên quan:

| Điều khoản gốc | Thay bằng ở bước này | Giữ nguyên |
|---|---|---|
| `test/features/theme_select/theme_select_test.dart` (tests.lock dòng 1) + `theme_view_model_test.dart` (dòng 76) | Chỉ sửa có kiểm soát nếu skin/Continue đổi nhãn hoặc cấu trúc mà các test này ghim — phạm vi sửa ghim ở PR test theo §0 đã chốt, không sửa trước. Dòng chữ phụ "`<n>` solved" trên thẻ theme được widget D4 thay thế về mặt hiển thị (§2.2) — assert khóa nào ghim đúng dòng chữ đó thì sửa có kiểm soát ở PR test | Mọi assert không liên quan tới phần đổi |
| Golden `test/goldens/theme_select.png` (dòng 36) + `theme_select_dark.png` (dòng 5) | **Byte đổi** vì skin đổi màn — tạo lại theo OP-6 (§5) | Mã test golden (`theme_select_test.dart:308`, `ui2_dark_goldens_test.dart:187`) và ngưỡng so khớp không đổi |
| 6 golden puzzle_select (tests.lock dòng 48, 67, 69, 87, 94, 95) | **Byte đổi** vì OP-2 (iii) skin thẻ puzzle — tạo lại theo §5 | Mã test golden (`puzzle_select_test.dart:271` và các ca golden cùng file) không đổi |
| Nhãn semantics thẻ theme SA-S5-6 ("`<Name>` theme[, n solved][, locked]") | Không đổi | Một node semantics duy nhất trên thẻ |
| Nhãn semantics thẻ puzzle ("`Puzzle {n}, {title}[, masterpiece][, locked\|, solved]`") | **Cộng có kiểm soát một hậu tố mới** (§2.3): "`, in progress, <percent> percent`" — chỉ xuất hiện khi puzzle có bản lưu ván dở, không locked, không solved. Khẳng định "không test khóa nào dựng puzzle select với bản lưu" phải được PR test chứng minh bằng grep `saveInProgress\|InProgressSave\|initialSave` trên mọi file trong `harness/tests.lock` tại main `34368dfc`, dán kết quả vào PR; file nào trúng mà dựng puzzle select thì liệt kê vào bảng này trước khi sửa. Hậu tố mới do test §4 gác | Thứ tự hậu tố cũ và luật "locked thắng" không đổi |
| UI-1 §4 luật cứng: trạng thái khóa/mở/đã giải có tín hiệu không chỉ bằng màu; icon khóa/đã giải màu `ink`; icon/dấu mộc đè thumbnail bắt buộc có đĩa `disc` lót; ngày trên dấu mộc dùng `ink` hoặc `foxTextBody` | Áp nguyên cho Shelf + puzzle select | Toàn bộ bảng token và giá trị của chúng |
| UI-3 §2.4: dấu mộc hoàn thành vẽ bằng token (`disc` + vòng `tertiaryFox` + monogram "PF"), `ExcludeSemantics`, không `Image` mới, không asset nhị phân — hiện là widget riêng `_CompletionSeal` (completion_screen.dart:481, 56×56 dp) | Dấu mộc trên tile puzzle **dùng lại cùng ngôn ngữ vẽ** đó, không chế hình mộc thứ hai; kích thước trên tile do golden/widget test khóa ở chồng test/feat (chưa có nguồn số — mục chưa có nguồn #4) | Dấu mộc của màn hoàn thành không đổi |
| Flow Maestro khóa (persistence + các flow điều hướng qua màn đầu) | Không sửa flow; feat phải giữ các nhãn/điểm chạm mà flow đang assert. Thẻ Continue đứng đầu danh sách làm lệch chỉ số/vị trí mọi thẻ theme khi có bản lưu: PR test liệt kê mọi bước trong `.maestro/` chạm/assert màn đầu theo `index`, tọa độ hoặc thứ tự (không theo nhãn), và chỉ rõ flow nào có thể tới màn đầu khi đang còn bản lưu (đặc biệt flow persistence của SAVE-1); nếu có bước như vậy, feat phải giữ nó xanh mà không sửa flow — không được thì dừng, báo Paul | Toàn bộ `.maestro/` |

**Mở rộng (phân xử PR #131):** ba ca sau cũng bị D4/§2.3 chạm,
sửa có kiểm soát cùng khuôn WID-TS-01b (đổi assert đích danh,
giữ nhãn semantics, comment dẫn mục này, khóa lại hash, có
trong danh sách đỏ kỳ vọng của PR test): (1)
`test/features/app_shell/completion_flow_test.dart:324`
(INT-CS-03); (2)
`test/features/app_shell/word_completion_flow_test.dart:269`
(INT-WP-03) — `find.text('1 solved')` thay bằng nhãn semantics
"`… theme, 1 solved`" + chữ hiển thị "`1 of <M>`"; (3)
`test/features/puzzle_select/puzzle_select_test.dart:176` —
`find.byIcon(Icons.check_circle)` thay bằng monogram dấu mộc
`find.text('PF')`. Không ca nào khác ngoài ba ca này được sửa
theo mục này.

## §2 — Đặc tả

Chỉ viết những gì §0 đã chốt hoặc nguồn đã có. Mọi mục ghi rõ
điều kiện OP của nó.

### 2.1 Thẻ Continue (OP-1 = B, OP-3 (a), OP-4 (a))

- **Vị trí:** trên màn đầu (ThemeSelect/Shelf), là **thẻ đầu
  tiên của danh sách**, trên cả 5 thẻ theme (Mẫu 2 của
  PATTERNS.md: "đặt thành thẻ đầu Shelf"). Thẻ là bề mặt tĩnh
  trong danh sách cuộn — không popup, không nổi che màn.
- **Đích — quy tắc chọn (ghim):** trong các bản lưu hợp lệ do
  `allInProgress()` trả về, chỉ xét bản lưu thỏa **cả hai**:
  (1) `imageId` nằm trong `accessibleIds` — bản production
  truyền đúng tập do `accessiblePuzzleIds`
  (`lib/services/accessible_puzzles.dart:25`) trả về với cùng
  đầu vào entitlement/config mà puzzle select dùng để tính
  `locked` (một nguồn duy nhất cho "truy cập được", để thẻ
  và tile không bao giờ bất đồng); feat không chế kiểm tra
  mới; (2) `imageId` có trong `assets` (manifest hiện tại) —
  bản lưu trỏ tới puzzle không còn trong manifest bị bỏ qua,
  không crash, không xóa. Trạng thái solved **không** lọc
  thẻ: bản lưu jigsaw hợp lệ còn tồn tại là ván dở thật
  (OP-1 = B), kể cả khi puzzle đã solved ở mode/grid khác —
  khác với badge tile (§2.3), bất đối xứng này là chủ ý và
  được test UI4 ghim một ca. Trong tập đã lọc: chọn bản lưu
  có `updatedAt` lớn nhất; hòa thì khóa phụ (imageId,
  gridSize) tăng dần — đúng quy tắc của `latestInProgress()`,
  cộng thêm hai lớp lọc trên. Không còn bản lưu nào sau lọc →
  **không có thẻ** (OP-3 (a) / OP-4 (a), §0.2).
- **Hàm tính (ghim):** hàm thuần trong
  `lib/features/theme_select/theme_progress.dart`, cùng khuôn
  `computeThemeViewModel` (test gọi trực tiếp, không qua
  widget):
  `computeContinueCard({required List<PuzzleAsset> assets, required List<InProgressSave> saves, required Set<String> accessibleIds})`
  trả `ContinueCardViewModel?` — null khi không có đích.
  `ContinueCardViewModel` mang: `imageId`, `title` (từ
  manifest, như mọi màn khác — không bịa tên hiển thị mới),
  `themeId` + tên theme hiển thị (từ `themeCatalog`),
  `gridSize`, `percent` (= `inProgressPercent(save.placed)`
  — không tính lại), `thumbPath` (để dựng ảnh như
  `_thumbImage` ở app.dart: thumb 600 dưới `content/`).
- **Nối dây (ghim):** `ThemeSelectScreen` nhận thêm hai tham
  số **tùy chọn**: một `ContinueProgressProvider` (interface
  riêng với một method `Future<ContinueCardViewModel?> loadContinueCard()`)
  và callback `ValueChanged<ContinueCardViewModel> onContinueSelected`.
  Cả hai null → màn dựng **y hệt hiện tại** (đúng tiền lệ
  callback AppBar của chính màn này, §1.1). `ThemeProgressProvider`
  **không đổi** (§1.1). Bản production của provider đặt cạnh
  `AssetThemeProgressProvider` trong theme_progress.dart;
  app.dart (home Builder, :269–283) dựng nó từ loader + DAO +
  entitlement/config như provider theme hiện tại.
- **Nội dung thẻ (theo Mẫu 2 đã chốt):** thumbnail của puzzle,
  tên puzzle, và **số % chữ lớn** ("`<percent>%`"). Nhãn phụ
  ngoài các mục này (dòng chữ phụ, hiển thị grid trên mặt thẻ)
  **chưa có nguồn chốt** — không tự thêm (mục chưa có nguồn
  #2).
- **Một chạm tới ván khôi phục (ghim — giải quyết điểm dừng
  của nhịp 1 cho nhánh B):** chạm thẻ = app.dart tra
  `PuzzleAsset` theo `imageId` từ cùng loader manifest mà
  home Builder đang dùng, **đọc lại**
  `inProgressFor(imageId, gridSize)` ngay tại lúc chạm (cấm
  dùng bản `InProgressSave` chụp lúc tải danh sách — bản đó
  có thể đã cũ nếu ván được chơi tiếp qua đường puzzle
  select), rồi đẩy thẳng `JigsawPlayScreen` cho (asset,
  gridSize) với `initialSave` là kết quả đọc lại đó —
  **không qua mode select, không hiện `ContinueGameDialog`
  lần nữa** (thẻ chính là bề mặt Continue; bắt người chơi
  xác nhận thêm một lần là 2 chạm, trượt nhịp 1 của rubric
  §5.2 và trái Mẫu 2 "1 chạm vào thẳng ván dở"). Đọc lại trả
  null (bản lưu đã bị xóa/lọc giữa lúc tải và lúc chạm) →
  đẩy `JigsawPlayScreen` ván mới cùng (asset, gridSize) với
  `initialSave` null, không popup, không crash, không kẹt;
  bản lưu hỏng ở tầng màn chơi xử lý theo SAVE-1 §2.5 như
  đường popup hiện tại. Đường mode select → popup của SAVE-1
  §2.3 giữ nguyên cho đường vào qua puzzle select.
  `logPuzzleStart` bắn ở điểm điều hướng như mọi lần bắt đầu
  (SAVE-1 §2.8). **Làm tươi (ghim):** khi màn chơi được pop
  về Shelf hoặc puzzle select, thẻ Continue và badge % được
  nạp lại cùng lúc với dữ kiện tiến độ hiện có của màn đó
  (cơ chế nạp lại hiện tại của hai màn không xác minh được
  từ gói — feat dùng đúng cơ chế đó, không thêm cơ chế thứ
  hai); test UI4 ghim một ca: chơi tiếp qua puzzle select,
  quay về Shelf, % trên thẻ là % mới.
- **Nhãn TalkBack (ghim):** thẻ có đúng một node semantics,
  nhãn dạng "`Continue, {title}, {percent} percent`" (khuôn
  nhãn SA-S5-6: chữ thường, số % đọc thành chữ "percent").
  Dạng nhãn chính xác khóa ở PR test theo ca UI4-T1-05.
- **Không có nút xóa ván trên thẻ ở bước này:** SAVE-1 §2.4.3
  để bề mặt xóa cho UI-4 quyết nếu nằm trên Shelf, nhưng Paul
  chưa chốt hành vi xóa (vuốt/nút thùng rác) — không cài, ghi
  ở mục chưa có nguồn #6.

### 2.2 Skin Shelf — thẻ theme (OP-2 (iii))

- Chất liệu folio thay card trắng + bóng Material mặc định:
  bề mặt giấy (token `surface`/`card`), viền mép giấy (token
  `edge`) — đúng mô tả bản A (cổng thiết kế §2 mục 2; nghiên
  cứu 01/12 dòng 183). Cách dựng cụ thể (widget nào, độ dày
  viền bao nhiêu dp) **chưa có nguồn số** — feat chọn trong
  khuôn token và golden khóa lại; contract không bịa số.
- Tên theme giữ Fraunces (tiêu đề — UI-1 D3); chữ thân
  Atkinson Hyperlegible. Không font mới, không token màu mới,
  không `Color(0x…)`/`Colors.` trong `lib/features/**` (cổng
  UI-1 giữ nguyên).
- **Widget nấc tiến độ D4 trên thẻ theme:** fill
  `progressFill` trên track `progressTrack`, **số
  "`<solvedCount>` of `<puzzleCount>`" đặt ngoài fill** (UI-1
  D4 — bất biến, không phải lựa chọn; "19 of 25" chỉ là ví dụ
  khi `puzzleCount` = 25, không hằng số hóa 25); tỉ lệ fill =
  solvedCount / puzzleCount của theme (hai số đã có ở §1.3),
  kẹp trong [0, 1], và bằng 0 khi `puzzleCount` = 0 (không
  chia cho 0, không ném); nghĩa do số gánh, track chỉ là
  trang trí `ExcludeSemantics` (UI-1 §4). Widget hiện cả khi
  solvedCount = 0 ("0 of `<puzzleCount>`"). Dòng chữ phụ
  "`<n>` solved" hiện tại được widget này thay thế trên mặt
  thẻ; nhãn semantics giữ nguyên (§1.4).
- Trạng thái khóa: giữ icon khóa `ink` hiện có — tín hiệu
  **không chỉ bằng màu** (UI-1 §4 + rubric §5.1).
- Bố cục hai theme giống hệt nhau, chỉ màu token khác (bất
  biến UI-2); thẻ theme giữ một node semantics duy nhất
  (§1.4).

### 2.3 Puzzle select — tuyến sáng dần + badge % + dấu mộc ngày (OP-2 (iii), OP-5 (a))

Bề mặt của hướng lai §0.1.8 là lưới tile của puzzle select —
25 tile theo thứ tự manifest (`position` 1–25) chính là tuyến:

- **Tile đã solved:** ảnh ở độ sáng đầy đủ + **dấu mộc kèm
  ngày hoàn thành** (§2.4) đè trên ảnh. Dấu mộc dùng lại ngôn
  ngữ vẽ UI-3 §2.4 (đĩa `disc` lót, vòng `tertiaryFox`,
  monogram, `ExcludeSemantics` — trang trí, không tạo node
  semantics mới); ngày dùng `ink` hoặc `foxTextBody` (luật
  UI-1 §4). Badge `Icons.check_circle` hiện tại ở góc
  trên-phải được dấu mộc thay thế ở vị trí tín hiệu solved
  (một tín hiệu solved duy nhất trên tile — không chồng hai
  dấu). Nhãn semantics giữ hậu tố "`, solved`" như cũ.
- **Tile chưa solved:** ảnh **mờ** dưới một lớp phủ token +
  **khung viền** quanh tile (token `edge`) — đọc là "ô album
  chưa dán" (Mẫu 7 của PATTERNS.md: dùng ảnh làm mờ thay
  silhouette thuần). Cấm `ImageFilter`/`BackdropFilter`/
  `ShaderMask`/`MaskFilter.blur` trong hai thư mục feature
  bị chạm (§8) — lớp mờ dựng bằng widget/token thường.
- **Masterpiece vị trí 24** là đích cuối tuyến: giữ nguyên
  pill "Masterpiece" + viền phân biệt hiện có (S3-04a); khi
  nó solved, nó mang dấu mộc + ngày như mọi tile solved.
- **Badge % trên tile có ván dở (Mẫu 3 đã chốt):** tile của
  puzzle có bản lưu hiện badge "`<percent>%`" đè trên ảnh
  (vị trí/kích thước do golden + widget test khóa — chưa có
  nguồn số, mục chưa có nguồn #4). % là của **bản lưu mới
  nhất của chính puzzle đó** (sắp theo `updatedAt` giảm dần,
  khóa phụ gridSize tăng dần khi hòa — cùng nguyên tắc mới
  nhất của §2.1) và tính bằng `inProgressPercent` — một
  puzzle có thể dở ở nhiều grid, badge chỉ hiện một số: của
  ván mới nhất. Badge chỉ hiện khi tile **không locked và
  chưa solved** (theo trường `solved` either-mode của view
  model; tile locked mà hiện % là hứa sai — I5; trường hợp
  biên solved-ở-Words-còn-bản-lưu-jigsaw xem mục chưa có
  nguồn #8). Badge là
  trang trí `ExcludeSemantics`; thông tin đi vào nhãn qua
  hậu tố mới ở §1.4: "`, in progress, <percent> percent`"
  (sau các hậu tố cũ, luật locked-thắng giữ nguyên).
- **Dữ kiện cho tile (ghim):** `PuzzleCardViewModel` cộng hai
  trường **tham số có tên, tùy chọn, mặc định null**: `int?
  inProgressPercent` (null = không có bản lưu; tên trùng hàm
  toàn cục là chủ ý — trường là *kết quả đã tính* của hàm đó
  cho puzzle này) và `DateTime? solvedAt` (null = chưa có
  hàng trong `solvedAts()`; ngày sớm nhất trong hai mode,
  §1.3). Nếu lớp có `==`/`hashCode`/`toString` tự viết thì
  hai trường mới được cộng vào đó. `computePuzzleCards`
  (puzzle_progress.dart) nhận thêm hai tham số **có tên, tùy
  chọn**: `List<InProgressSave> saves = const []` và
  `Map<String, DateTime> solvedAts = const {}` — mọi lời gọi
  hiện có trong test khóa biên dịch và cho kết quả y nguyên
  (hai trường mới = null); vẫn là hàm thuần có test gọi trực
  tiếp. Dữ kiện mới tới màn puzzle select **không** được đi
  qua method mới trên bất kỳ interface nào đã có fake
  `implements` trong test khóa (cùng luật §1.1). Màn này
  nhận dữ kiện qua `PuzzleProgressProvider.loadPuzzles`
  (PR test kiểm bằng grep `implements` trên các file trong
  tests.lock và ghi kết quả); dữ kiện mới đi **trong giá trị
  trả về sẵn có** của method đó — hai trường tùy chọn
  `inProgressPercent`/`solvedAt` của `PuzzleCardViewModel` ở
  trên — do `AssetPuzzleProgressProvider.loadPuzzles` nạp
  (`allInProgress()` + `solvedAts()`) rồi chuyển cho
  `computePuzzleCards`. Chữ ký interface không đổi, không
  thêm provider thứ hai; fake trong test khóa không sửa và
  trả hai trường null → màn dựng như với puzzle không có bản
  lưu và không có ngày hoàn thành.

### 2.4 Hàm đọc `solved_at` + hàm định dạng ngày (OP-5 (a))

- **DAO (ghim tên/dạng):** thêm vào `ProgressDao`
  (`lib/data/progress_dao.dart`):
  `Future<Map<String, DateTime>> solvedAts()` — trả về, cho
  mỗi image có ít nhất một hàng trong bảng `progress`, giá
  trị `solved_at` **sớm nhất trong các mode** của image đó.
  Đọc thuần một lượt quét bảng `progress`; không migration,
  không đổi schema, không đổi `markSolved`. Tên/dạng theo
  khuôn `solvedIds` hiện có.
- **Định dạng (ghim):** hàm thuần
  `String formatSolvedDate(DateTime date)` trong
  `lib/features/puzzle_select/puzzle_progress.dart`, mẫu
  `d MMM yyyy` locale en theo §0.2 OP-5: ngày không số 0 dẫn
  đầu, tháng trong bảng viết tắt cố định
  (Jan, Feb, Mar, Apr, May, Jun, Jul, Aug, Sep, Oct, Nov,
  Dec), năm 4 chữ số — ví dụ `DateTime(2026, 12, 12)` →
  `"12 Dec 2026"`. Ngày lấy theo các trường lịch của giá trị
  đọc về (cột `solved_at` đọc về có thể là giờ địa phương —
  ghi chú ở app_database.dart:13–25; hiển thị đúng ngày lịch
  của giá trị đó, không chuyển đổi múi giờ thêm). Không thêm
  dependency (`intl` không có trong pubspec — §0.2 OP-5).

### 2.5 Bất biến chung (mọi mục)

- **I1 — Không đổi dữ liệu:** UI-4 không migration, không đổi
  schema, không đổi `markSolved`/gate 75%/tập truy cập được/
  tầng lưu SAVE-1. Ngoại lệ duy nhất đã kê: hàm đọc
  `solvedAts()` thuần (§2.4).
- **I2 — Không đổi điều hướng cũ:** 5 thẻ theme và đường
  theme → puzzle → mode → chơi giữ nguyên nhãn, thứ tự,
  guard; Continue là đường cộng thêm, không thay đường cũ.
  Popup Continue của SAVE-1 ở mode select giữ nguyên.
- **I3 — Nhãn đã khóa giữ nguyên** trừ cộng hậu tố tile ở
  §1.4/§2.3 và được Paul duyệt ở PR test.
- **I4 — Một chạm thật:** từ màn đầu, một lần chạm thẻ
  Continue tới được ván khôi phục (§2.1) — không dừng ở
  puzzle select/mode select/popup rồi bắt chạm tiếp.
- **I5 — Không hứa quá (P6):** thẻ/badge không hiện puzzle
  khóa, không hiện % của bản lưu đã hỏng (tầng DAO đã lọc —
  §1.2), không hiện level ngoài phạm vi phát hành.

### 2.6 Ngoài đặc tả (không có nguồn — không cài)

Xem mục "Chưa có nguồn — cấm tự điền": nhãn phụ/hiển thị grid
trên mặt thẻ Continue, hành vi xóa ván trên Shelf, trạng thái
"theme hoàn thành" đổi giao diện, số dp của skin/badge/mộc
trên tile, âm thanh/haptic — không mục nào được tự điền ở PR
test/feat khi chưa có chốt.

## §3 — Ngoài phạm vi

- Tầng lưu/khôi phục ván dở — **đã xong ở SAVE-1**; UI-4 chỉ
  đọc dữ kiện của nó (§1.2), không sửa hành vi lưu/khôi phục.
- Mode select: nguồn ảnh thumb 600 (hàng đợi WORDS-1 §0.5(b))
  — giữ nguyên vị trí hàng đợi, không gộp vào UI-4.
- Trần cache ảnh + evict (hàng đợi WORDS-1 §0.5(c)) — giữ
  nguyên.
- UI-3.1 (tranh hoàn thành ~50% chiều cao + mộc nhỏ lại) —
  bước riêng sau UI-4 theo hàng đợi đã chốt.
- Daily/Mystery/v1.1; đổi lưới/engine; publish/build phát
  hành.
- Sửa `harness/ux_rubric.md`/`harness/thresholds.yaml` (không
  ngưỡng mới nào có nguồn cho bước này).

## §4 — Test mới (viết trước, ID tiền tố UI4- — theo §0.1)

Hai file mới (tên ghim ở contract này):
**`test/features/theme_select/shelf_continue_test.dart`**
(UI4-T1-01..12) và **`test/data/solved_at_dao_test.dart`**
(UI4-T1-13). **Mỗi test ghi lỗi cài sẵn (mutant) nó phải bắt**
(bài học verdict UI-3/WORDS-1: test không nêu mutant là test
có nguy cơ xanh rỗng).

**Vệ sinh trạng thái (như WORDS-1 §4/LAND-1 §4):** mọi ca đặt
bề mặt/DPR/textScale phải `addTearDown` trả lại; dữ liệu tiến
độ qua DAO/provider giả lập theo khuôn
`theme_view_model_test.dart`/`puzzle_view_model_test.dart`
hiện có; thứ tự manifest, tập solved, tập bản lưu và tập truy
cập ghim tường minh trong từng ca, không dựa vào dữ liệu thật
của app.

- UI4-T1-01 — **Đích Continue = ván dở mới nhất (§2.1):** unit
  test trên `computeContinueCard`: dựng ≥ 3 bản lưu ở các
  puzzle/grid khác nhau với `updatedAt` lệch nhau → đích là
  bản lưu mới nhất (đúng imageId + gridSize + percent theo
  `inProgressPercent`); hai bản lưu hòa `updatedAt` → khóa
  phụ (imageId, gridSize) tăng dần quyết định. *Mutant:* chọn
  bản lưu cũ nhất → đỏ; chọn theo thứ tự danh sách
  `allInProgress` trả về thay vì `updatedAt` → đỏ; tính %
  bằng số mảnh đã đặt thay vì mảnh đúng ô nhà → đỏ ở fixture
  có mảnh đặt sai ô.
- UI4-T1-02 — **Lọc truy cập (I5):** bản lưu mới nhất thuộc
  puzzle ngoài tập truy cập được → đích lùi xuống bản lưu
  mới nhất còn lại trong tập; mọi bản lưu đều ngoài tập →
  null (không thẻ). *Mutant:* bỏ lớp lọc → đỏ ở cả hai nửa.
- UI4-T1-03 — **Hai đầu biên (OP-3 (a)/OP-4 (a)):** (a) không
  có bản lưu hợp lệ nào (danh sách `allInProgress` rỗng) →
  `computeContinueCard` trả null và widget màn đầu không có
  thẻ Continue (chỉ 5 thẻ theme); (b) chiều ngược — có đúng
  một bản lưu hợp lệ + truy cập được → thẻ hiện (gác phía ẩn
  quá tay). *Mutant:* hiện thẻ khi không có đích → đỏ ở (a);
  ẩn thẻ khi có đích → đỏ ở (b).
- UI4-T1-04 — **Một chạm tới ván khôi phục (I4, nhịp 1):**
  widget test dựng **widget gốc của `lib/app.dart`** (không
  dựng riêng `ThemeSelectScreen` với callback tự viết — nối
  dây thật là đối tượng của ca này), tiêm provider Continue
  giả lập có đích + DAO trên DB thật mở bằng `NativeDatabase`
  trên file tạm (khuôn S1-02; không in-memory) chứa đúng bản
  lưu đó qua điểm tiêm ghim ở §2; một `tap` duy nhất lên thẻ →
  `JigsawPlayScreen` mở với đúng puzzle + gridSize của bản
  lưu và trạng thái khôi phục — assert qua nhãn semantics
  từng mảnh khớp bản lưu (khuôn SAVE-1), fixture có ≥ 1 mảnh
  đã đặt và ≥ 1 mảnh còn ở khay; assert **không** qua
  `ModeSelectScreen`, **không** có `ContinueGameDialog`.
  *Mutant (đều đặt ở `app.dart`):* chạm thẻ mở mode select →
  đỏ; chạm thẻ hiện popup → đỏ; đẩy màn chơi ván mới (không
  initialSave) → đỏ.
- UI4-T1-05 — **Nhãn TalkBack của thẻ Continue:** thẻ có đúng
  một node semantics, nhãn đúng dạng §2.1
  ("`Continue, {title}, {percent} percent`" — dạng chính xác
  khóa ở PR test); bấm bằng semantics tap tới được ván khôi
  phục như UI4-T1-04. *Mutant:* nhãn thiếu tên puzzle hoặc
  thiếu % → đỏ; hai node semantics chồng nhau → đỏ.
- UI4-T1-06 — **Nấc tiến độ D4 (OP-2 (iii)):** fixture ghim
  tường minh: theme có solvedCount = 19, puzzleCount = 25,
  và số solved level-1-sở-hữu = 12 (khác 19). Assert số hiển
  thị là "19 of 25"; rect của số **không giao** rect của fill
  (tìm fill/track bằng Key ghim tại đây, vá khoảng trống §2:
  track `ValueKey('theme-progress-track-<themeId>')`, fill
  `ValueKey('theme-progress-fill-<themeId>')`; feat bắt buộc
  gắn đúng hai Key này, không ràng buộc loại widget); bề rộng fill / bề rộng
  track = 19/25 với dung sai ±1 dp logic. *Mutant:* số đè lên
  fill → đỏ; fill tính theo solved level-1-sở-hữu (12/25)
  thay vì solvedCount hiển thị → đỏ.
- UI4-T1-07 — **Bất biến hai theme:** cây semantics và layout
  của Shelf (gồm thẻ Continue khi hiện) ở Sáng **bằng** Tối
  (khuôn UI2-T2-09). *Mutant:* một node/chiều cao chỉ có ở
  một theme → đỏ.
- UI4-T1-08 — **Chữ 200% ở 320 dp:** (a) Shelf + thẻ Continue
  (tên puzzle dài nhất trong manifest) và (b) puzzle select
  có đồng thời một tile solved mang dấu mộc + ngày, một tile
  mang badge %, một tile chưa solved — không overflow, mọi
  thẻ/tile vẫn chạm được (khuôn UI1-OVF/text_scale; tiền lệ
  thẻ theme phải cao tối thiểu co giãn được — S1-06
  WID-FS-01). *Mutant:* ghim chiều cao cố định cho thẻ
  Continue → đỏ ở (a); ghim chiều cao cố định cho vùng
  ngày/badge của tile → đỏ ở (b).
- UI4-T1-09 — **Tuyến sáng dần + tín hiệu solved không chỉ
  bằng màu (rubric §5.1):** ở puzzle select: tile solved có
  dấu mộc (widget mộc theo §2.3) và tile chưa solved có
  khung viền + lớp mờ — assert qua cấu trúc widget, không
  qua pixel màu; nhãn tile giữ "`, solved`" cho tile solved.
  *Mutant:* bỏ dấu mộc, chỉ đổi độ sáng → đỏ; bỏ khung viền
  ở tile chưa solved → đỏ.
- UI4-T1-10 — **Badge % trên tile (§2.3):** fixture ghim bốn
  tile: (i) puzzle có hai bản lưu ở hai grid với % khác nhau
  (bản mới nhất có mảnh đặt sai ô) → badge hiện % của bản
  lưu mới nhất theo `inProgressPercent`; (ii) puzzle không
  bản lưu → không badge; (iii) puzzle locked có bản lưu →
  không badge; (iv) puzzle solved ở mode word còn bản lưu
  jigsaw dở → không badge, có dấu mộc (đúng §2.3). Hậu tố
  nhãn "`, in progress, <percent> percent`" xuất hiện đúng ở
  (i) và vắng ở (ii)(iii)(iv). *Mutant:* badge lấy bản lưu
  cũ nhất → đỏ ở (i); % tính bằng số mảnh đã đặt → đỏ ở (i);
  badge hiện trên tile locked → đỏ ở (iii); badge hiện trên
  tile đã solved → đỏ ở (iv).
- UI4-T1-11 — **Ngày hoàn thành trên tile (OP-5 (a)):**
  puzzle solved ở jigsaw ngày X rồi solved ở word ngày Y
  (Y sau X) → ngày hiện là X (sớm nhất trong hai mode, đúng
  §1.3/§2.4), định dạng qua `formatSolvedDate` — ca đơn vị
  riêng cho hàm định dạng: `DateTime(2026, 12, 12)` →
  "12 Dec 2026", `DateTime(2026, 1, 3)` → "3 Jan 2026".
  Phần ngày-trên-tile chạy qua `ProgressDao` thật trên DB
  thật mở bằng `NativeDatabase` trên file tạm (khuôn S1-02) (không provider giả lập trả ngày sẵn), X và Y là
  hằng cố định năm 2025 (khác ngày chạy test). *Mutant:* đọc
  lần solved mới nhất / ngày hôm nay → đỏ; định dạng có số 0
  dẫn đầu ở ngày → đỏ.
- UI4-T1-12 — **Golden Shelf có thẻ Continue (§5.1 mục
  "Mới"):** đúng hai lần so golden —
  `theme_select_continue.png` (Sáng) và
  `theme_select_continue_dark.png` (Tối) — trong một ca test
  duy nhất mang ID này, theo khuôn chụp của
  `theme_select_test.dart:308`/`ui2_dark_goldens_test.dart:187`.
  8 golden tạo lại của §5.1 do các ca có sẵn trong file test
  cũ so, **không** được so lại ở UI4-T1-12 (cấm hai ca so một
  PNG). *Mutant:* thẻ Continue vắng khỏi màn → đỏ. *Chốt
  chặn:* PNG sinh bằng code feat thật, không vẽ tay; PNG +
  hash được commit trên **nhánh test** rồi rebase nhánh feat,
  để diff `test/` + `tests.lock` giữa hai nhánh rỗng (§9).
- UI4-T1-13 — **DAO `solvedAts()` (§2.4)** (file
  `test/data/solved_at_dao_test.dart`): image A solved jigsaw
  ngày X rồi word ngày Y > X → X; image B solved word ngày X
  rồi jigsaw ngày Y > X → X (chiều ngược); image solved một
  mode (word) → ngày của mode đó; image chưa solved → vắng
  khỏi map; gọi lại sau `markSolved` lần hai (mode khác) →
  ngày không đổi. Ngày gieo là hằng cố định; nếu `markSolved`
  không nhận tham số thời điểm thì gieo ngày bằng ghi trực
  tiếp vào bảng progress trong ca test (chỉ trong test).
  *Mutant:* trả ngày muộn nhất → đỏ; ghi đè theo lần solved
  sau → đỏ; luôn lấy ngày của mode jigsaw → đỏ ở image B.

**Danh sách đỏ kỳ vọng ở PR test:** toàn bộ UI4-T1 đỏ vì hành
vi chưa có (skin chưa đổi, thẻ Continue chưa tồn tại, badge/
mộc-ngày chưa có, `solvedAts()` chưa có); cộng các mục khóa
sửa có kiểm soát ở §1.4 nếu có ca nào đỏ vì chúng; cộng đúng
các ca golden so với 8 PNG tạo lại ở §5.1 (`theme_select.png`,
`theme_select_dark.png`, 6 golden `puzzle_select_*`) — đỏ vì
PNG trên nhánh test đã sinh từ code feat (§5.2) trong khi code
nhánh test chưa có skin. PR test liệt kê tên từng ca golden
này (file + tên ca) trong mô tả PR. Suite cũ ngoài danh sách
đó phải xanh nguyên — đỏ ngoài danh sách là DỪNG và báo issue
#2 (lệ các bước trước).

## §5 — Golden và tests.lock (sửa có kiểm soát, phạm vi ghim)

### 5.1 Golden (theo OP-6 đã chốt, §0.2)

- **Tạo lại (byte đổi, có kiểm soát):**
  `test/goldens/theme_select.png` (Sáng) và
  `test/goldens/theme_select_dark.png` (Tối) — màn này là
  đối tượng skin, byte đổi là hệ quả bắt buộc, theo cách (a)
  Paul đã chốt ở UI-1 §0: tạo lại trong chồng test/feat, khóa
  hash mới, Paul duyệt PR test.
- **Mới:** golden Shelf ở trạng thái có thẻ Continue —
  `test/goldens/theme_select_continue.png` (Sáng) và
  `test/goldens/theme_select_continue_dark.png` (Tối), đặt
  tên theo tiền lệ `mode_select_continue*.png` của SAVE-1;
  bề mặt và khuôn chụp theo khuôn các golden theme_select
  hiện có (`theme_select_test.dart:308`,
  `ui2_dark_goldens_test.dart:187` — chụp trên widget màn
  hình, chỉ so trên Linux; bề mặt chính xác đọc từ các file
  test đó ở PR test, contract này không tự ghim bề mặt mới). Fixture của hai golden này: một bản lưu ván dở
  hợp lệ (puzzle + % tường minh trong ca test).
- **Tạo lại (hệ quả OP-2 (iii)):** 6 golden puzzle_select —
  `puzzle_select_owned.png`, `puzzle_select_owned_dark.png`,
  `puzzle_select_unowned.png`,
  `puzzle_select_unowned_dark.png`,
  `puzzle_select_masterpiece.png`,
  `puzzle_select_masterpiece_dark.png` — thẻ puzzle đổi skin
  + tuyến sáng dần (§2.3) nên byte đổi; cùng cơ chế tạo lại.

### 5.2 Quy tắc khóa

- `harness/tests.lock`: cộng mục cho hai file test mới §4 và
  hai golden mới; cập nhật hash của golden tạo lại và của
  file test khóa bị sửa có kiểm soát (§1.4). Không sửa mục
  nào khác.
- Ràng buộc cho feat để không chạm file khóa ngoài §1.4: hai
  trường mới của view model puzzle select và mọi hàm mới
  trên interface provider phải có giá trị mặc định/cài đặt
  mặc định sao cho các fake và fixture trong file test đã
  khóa (`puzzle_view_model_test.dart`,
  `ui2_dark_goldens_test.dart`, các file golden puzzle_select)
  biên dịch và chạy không sửa. Nếu không làm được thì DỪNG và
  báo issue #2 để mở rộng §1.4 — không tự sửa.
- Mọi fixture golden có tile solved/ngày/% dùng hằng cố định
  (không `DateTime.now()`); nếu fixture cũ không có ngày thì
  mặc định ở trên phải cho ra trạng thái tất định (không hiện
  ngày, hoặc ngày hằng) — PR test ghi rõ trạng thái nào.
- **Golden ngoài danh sách §5.1 đổi byte = DỪNG và báo
  issue #2** (lệ WORDS-1 §8/LAND-1 §5.2).
- Golden sinh từ feat thật bằng `--update-goldens` (chạy cả
  file test — bài học LAND-1 về cache ảnh) trên checkout của
  nhánh feat, rồi commit PNG + hash vào **nhánh test** và
  rebase nhánh feat lên đó (giữ diff `test/` rỗng, §9); đẩy
  qua tree-sync PC như lệ (connector không đẩy được PNG);
  hash đọc ngược đối chiếu sau khi đẩy. Chạy cả file sẽ ghi
  lại cả golden khác trong cùng file — mọi PNG ngoài §5.1 phải
  ra byte y hệt, lệch là DỪNG (gạch trên).

## §6 — Giả lập và máy thật

### 6.1 Ma trận giả lập (khuôn LAND-1 §6.1)

- 5 AVD như các lượt trước (paperfox_api30, paperfox_test,
  điện thoại nhỏ 360×800, Tab A11, Tab S12 Ultra); APK
  profile + `--dart-define=GAME_SEED=42` build từ main chứa
  UI-4; Maestro theo nhãn semantics + `adb screencap`, cả
  hai hướng × mọi màn như bảng kết quả LAND-1.
- **Chuẩn PASS của bước này:**
  - Màn đầu (Shelf) ở cả hai hướng × 5 thiết bị: 5 thẻ theme
    hiện đủ với nấc D4, không tràn.
  - Kịch bản Continue trên giả lập (nối tiếp kịch bản SAVE-1
    §6): chơi dở một puzzle (đặt ≥ 1 mảnh đúng ô) → thoát +
    force-stop → mở lại: thẻ Continue hiện ở đầu Shelf với
    đúng tên puzzle và đúng %; **một chạm Maestro** lên thẻ
    → ván khôi phục đúng trạng thái trước force-stop (đối
    chiếu nhãn semantics từng mảnh như SAVE-1 §6).
  - Puzzle select của theme đó: tile của puzzle dở hiện
    badge % khớp thẻ Continue (cùng ván mới nhất của
    puzzle); tile đã solved hiện dấu mộc + ngày.
  - Không force-stop: từ ván khôi phục đặt thêm ≥ 1 mảnh đúng
    ô → back về Shelf → thẻ Continue hiện % mới (không phải %
    cũ); chơi xong ván đó → về Shelf → thẻ Continue biến mất
    hoặc trỏ ván dở mới nhất còn lại.
  - Trạng thái cài mới (xóa dữ kiện): không có thẻ Continue
    (OP-3 (a)).
  - Các màn còn lại **không hồi quy** so với bảng RESULTS.md
    của LAND-1. Giới hạn giả lập ghi như LAND-1 §6.1 (không
    thay máy thật; số dp là số của AVD).

### 6.2 Máy thật (A23 của Paul) — cổng phát hành, không chặn merge

- Kịch bản nhịp 1 trên máy thật: khởi động nguội → màn đầu →
  **một chạm** thẻ Continue → vào được ván dở đang chơi trên
  máy (đây là bằng chứng máy thật cho rubric §5.2(b) ở mức
  10). Nếu máy chưa có ván dở: chơi dở một puzzle, thoát,
  mở lại rồi mới chạy kịch bản.
- Quy trình phòng tối/phòng sáng của rubric §5.3 áp cho màn
  đầu mới như mọi màn (theme Tối: nền L ≤
  `dark_bg_luminance_max` — tiền điều kiện CI; nghiệm thu
  của Paul là cuối cùng).
- PERF-03 chạy lại indicative như lệ các bước UI (ghi số
  trong PR feat, không chặn); **không đặt cổng PERF mới**
  (không ngưỡng mới nào có nguồn).
- TalkBack thủ công trên màn đầu: đọc được thẻ Continue và 5
  thẻ theme theo đúng nhãn (rubric §5.3); ở puzzle select,
  đọc được hậu tố in-progress trên tile có ván dở.

## §7 — Phạm vi file theo PR + CODEOWNERS

Paul là code owner duy nhất (như lệ); lời duyệt tính cho đúng
head lúc đăng. Đường dẫn dưới đây là **dự kiến theo audit
§1** — PR contract chốt lại theo §0; feat chạm file ngoài
bảng này thì dừng và báo (lệ các bước trước).

| PR | Đường chạm chính | Paul duyệt gì trên PR đó |
|---|---|---|
| Contract | `harness/contracts/UI-4.md` | §0.1 + §0.2 như đã ghi (gồm điểm diễn giải OP-4 ở §0.2.4) |
| Test | hai file test mới §4, golden §5 (tree-sync PC), `harness/tests.lock`, sửa khóa có kiểm soát §1.4 nếu có | Danh sách đỏ kỳ vọng §4 + các ca §4 + phạm vi golden §5 |
| Feat | `lib/features/theme_select/theme_select_screen.dart` (skin + thẻ Continue + D4), `lib/features/theme_select/theme_progress.dart` (hàm tính đích Continue + view model + provider production), `lib/features/puzzle_select/puzzle_select_screen.dart` (skin tile + tuyến + badge + mộc/ngày), `lib/features/puzzle_select/puzzle_progress.dart` (hai trường view model mới + `formatSolvedDate`), `lib/data/progress_dao.dart` (chỉ hàm đọc `solvedAts()` §2.4), `lib/app.dart` (nối dây provider Continue + callback vào thẳng ván khôi phục — đúng khuôn callback sẵn có của màn); `tool/check_e_step.sh` nhánh UI-4 (§8) + `tool/evaluate.sh` một dòng, `harness/MUSE_STEPS.md`, `harness/progress.md` | Nội dung feat đúng contract + §0 đã chốt; một dòng ci.yml UI-4 áp qua web UI trên nhánh feat (phòng gửi file hoàn chỉnh + link edit đúng nhánh như lệ) |

Không PR nào của bước này sửa `.github/CODEOWNERS`,
`harness/ux_rubric.md`, `harness/thresholds.yaml`,
`lib/engine/**`, `content/`, `config/`, `.maestro/`.

## §8 — Nhánh cổng `check_e_step.sh UI-4` (chốt ở PR contract này)

(Cùng khuôn nhánh UI-3/LAND-1/SAVE-1; feat cài đúng định
nghĩa đã chốt, không tự nới.)

- File phải tồn tại:
  `lib/features/theme_select/theme_select_screen.dart`,
  `lib/features/theme_select/theme_progress.dart`,
  `lib/features/puzzle_select/puzzle_select_screen.dart`,
  `lib/features/puzzle_select/puzzle_progress.dart`,
  hai file test mới §4, và mọi golden nêu tên ở §5.1.
- Không test bị skip trong hai file test mới (grep
  `skip:`/`@Skip(`/`markTestSkipped(` như UI-2/UI-3/LAND-1/
  SAVE-1).
- Mọi ID `UI4-T1-01`..`UI4-T1-12` có mặt đúng một lần trong
  `test/features/theme_select/shelf_continue_test.dart` và
  `UI4-T1-13` đúng một lần trong
  `test/data/solved_at_dao_test.dart` (đếm theo khai báo ca
  test như lệ SAVE-1 §8); không ID `UI4-T1-*` nào xuất hiện
  ở file kia hay ở file nào khác dưới `test/`.
- Giới hạn "chỉ so golden trên Linux" của UI4-T1-12 phải dùng
  đúng cơ chế của `theme_select_test.dart:308`; nếu cơ chế đó
  chứa `skip:` thì PR test dừng và báo để chốt ngoại lệ grep
  cho riêng ca UI4-T1-12 — không tự nới grep.
- Cấm `Color(0x`/`Colors.` trong `lib/features/` (cổng UI-1
  giữ nguyên); cấm
  `BackdropFilter|ImageFilter|MaskFilter.blur|ShaderMask|FragmentShader`
  trong `lib/features/theme_select/` và
  `lib/features/puzzle_select/` (lệ C4 của UI-3, mở cho cả
  hai thư mục bị chạm ở bước này).
- `harness/tests.lock` có mục cho hai file test mới và từng
  golden nêu tên ở §5.1.
- Không giá cứng trong `lib/` (cổng đứng yên).
- Xanh thì in đúng `check_e_step: OK for UI-4`.

## §9 — Điều kiện xong bước này

CI 5/5 trên PR feat và trên main sau merge; `check_e_step.sh
UI-4` OK; `verify_tests_lock` OK; **diff `test/` +
`tests.lock` giữa nhánh test và nhánh feat rỗng** (lệ chồng
UI-1/UI-2/UI-3/WORDS-1/LAND-1/SAVE-1); **golden ngoài §5.1
đổi byte thì DỪNG và báo issue #2**; hai file test khóa
theme_select (§1.4) được phép đỏ-đúng-danh-sách sửa có kiểm
soát đã duyệt **chỉ ở PR test**, và phải xanh toàn bộ ở PR
feat và trên main; Maestro các flow hiện có xanh không sửa; ma
trận giả lập §6.1 đạt chuẩn PASS và hồ sơ ghi cạnh hồ sơ
LAND-1/SAVE-1; bước 9 trên main PASS. Hàng đợi trong
`harness/MUSE_STEPS.md` cập nhật: UI-4 xong → cổng UI/UX
đóng; kế tiếp **UI-3.1**; hai mục hàng đợi của WORDS-1 (mode
select §0.5(b), trần cache + evict §0.5(c)) giữ nguyên vị
trí. Nghiệm thu máy thật §6.2 là cổng phát hành, không chặn
merge. Giao diện vào build kế tiếp theo quyết định build của
Paul/điều phối, không tự publish.

## §10 — Bảng duyệt (tóm tắt cổng người)

| Cổng | Ai | Ở đâu | Điều kiện qua |
|---|---|---|---|
| Contract | Paul (code owner) | PR contract | Comment duyệt xác nhận §0.1 + §0.2 như đã ghi, gồm điểm diễn giải OP-4 (§0.2.4) |
| Test | Opus soát → Paul duyệt | PR test | Opus OK trên đúng head; Paul duyệt danh sách đỏ kỳ vọng + sửa khóa §1.4/§5 |
| Feat | Opus soát → Paul duyệt + áp ci.yml | PR feat | Opus OK trên đúng head; Paul duyệt (gồm golden sinh từ feat); CI 5/5 |
| Merge | Theo luồng game đã chốt (Claude merge / ủy quyền khi còn hiệu lực) | — | Ba khóa đủ: Opus OK + Paul duyệt đúng head + CI 5/5 |
| Phát hành | Paul | A23 + build kế tiếp | Nghiệm thu §6.2; không tự publish |

## §11 — Hồ sơ lý do (5 trường, rubric §5.2(c))

- **Quyết định:** màn đầu (chọn theme) thành Shelf theo bản
  A — chất liệu folio, nấc tiến độ D4 trên thẻ theme, thẻ
  Continue một chạm trỏ **ván dở mới nhất** của SAVE-1 với số
  % chữ lớn; puzzle select thành tuyến sáng dần: tile solved
  sáng + dấu mộc + ngày hoàn thành (từ `solved_at`), tile
  chưa solved mờ + khung viền, tile có ván dở mang badge %
  của ván mới nhất của puzzle đó.
- **Lý do:** màn đầu hiện là 5 thẻ Card Material mặc định,
  không mang chất liệu folio mà rubric §5.2(a) đòi (nhận ra
  PaperFox nhờ chất liệu, không nhờ màu), và đường quay lại
  ván đang dở tốn ≥ 3 chạm (theme → puzzle → mode → popup)
  trong khi rubric nhịp 1 ghim ≤ 1 chạm. SAVE-1 đã xây xong
  tầng dữ kiện ván dở và ghim sẵn hai bề mặt này ("One
  definition for every surface (Continue card, tile badge)"
  — progress_dao.dart); UI-1 đã sinh token
  `progressFill`/`progressTrack`/`disc` để dành cho đúng các
  màn này mà chưa widget nào dùng. Đây là bước cuối còn
  thiếu của cổng.
- **Nguyên tắc tâm lý theo số** (rubric §5.2): **P2 — Flow
  bất biến** (tiến bộ luôn nhìn thấy: nấc tiến độ + số ngoài
  fill trên từng theme; Continue đưa người chơi về đúng mạch
  đang dở — Zeigarnik của Mẫu 2/3 trong PATTERNS.md);
  **P6 — Khớp kỳ vọng** (màn đầu là lời hứa của icon/listing
  — folio + kệ sưu tập; thẻ Continue không trỏ puzzle khóa,
  không hiện khi không có ván dở — I5/OP-3); **P1 — Nơi trú
  ẩn** (tiến độ trình bày như số tờ đã đóng dấu + ngày đóng
  dấu, không điểm số/streak/đếm ngược — nghiên cứu 01/12
  dòng 183; ô album chưa dán tự lên tiếng theo Mẫu 7);
  **P7 — Công thái học** (vùng chạm 56 dp, chữ 200% ở 320
  dp, tín hiệu không chỉ bằng màu, số % chữ lớn cho mắt
  người lớn tuổi). Không chạm P3/P4/P5.
- **Nhịp phiên:** nhịp 1 (0–30 giây: vào không ma sát, quay
  lại ván dở nhất ≤ 1 chạm) là nhịp đích trực tiếp của thẻ
  Continue; skin Shelf phục vụ cùng nhịp (màn đầu nhận ra
  ngay) và §5.2(a) screenshot test.
- **Phương án đã loại:** đích Continue suy từ lần solved
  (OP-1 A + OP-7 — Paul đã loại khi chốt B, và SAVE-1 đã
  thi hành B); thẻ "bắt đầu" giả danh Continue cho người
  mới (OP-3 (b) — sai kỳ vọng P6); nhân đôi nấc tiến độ ở
  puzzle select (đã có dòng chữ "N of M solved" — trùng tín
  hiệu); chế hình mộc riêng cho tile (dùng lại ngôn ngữ mộc
  UI-3); bản đồ kho báu thật cho tuyến theme (Paul loại —
  khó cho người lớn tuổi, §0.1.8); gộp mode select/trần
  cache vào bước này (hàng đợi riêng đã chốt).

## Sự kiện đã kiểm chứng (sự kiện → nguồn)

1. UI-4 = "Shelf skin + Continue card", bước cuối của cổng
   UI/UX; thứ tự Step 0 → UI-1 → UI-2 → UI-3 → UI-4 do
   verdict cổng Opus `7516341004` chốt →
   `harness/contracts/UI-2.md:125`; `harness/contracts/UI-3.md`
   đầu file + §11; `harness/ux_rubric.md` §5 (dòng 47–49).
   Toàn văn verdict không có bản local (xem mục chưa có
   nguồn #1) — các contract đã merge dẫn lại nhất quán.
2. Paul chốt bản A "Tập tranh bảo tàng" 08/12/2026 → bản mô
   tả + mẫu thử bản A trong
   `~/workspace/puzze-game/design-gate-uiux-2026-12-08.md`
   (§2 + mục mẫu thử); MEMORY.md của phòng.
3. Hình "kệ": puzzle đã xong nằm trên kệ theo theme với dấu
   mộc + ngày hoàn thành; tiến độ level như thước giấy gấp
   dần / số tờ đã đóng dấu, không điểm số/streak →
   `~/workspace/puzze-game/competitor-uiux-research-2026-12-01.md:183`;
   cổng thiết kế `design-gate-uiux-2026-12-08.md` §2 mục 2.
4. Nhịp 1: "quay lại puzzle gần nhất tối đa 1 chạm từ màn
   hình đầu" → `harness/ux_rubric.md` §5.2, vòng cung phiên,
   nhịp 1.
5. Token `progressFill`/`progressTrack` + luật số ngoài fill
   (D4) → `harness/contracts/UI-1.md` §2 D4 + §4 (bảng
   token); widget chuyển hẳn sang UI-4 →
   `harness/contracts/UI-3.md` §11. Token thật ở
   `lib/theme/paper_fox_tokens.dart` (`progressFill` :78,
   `progressTrack` :81, `disc` :74, `edge` :84).
6. Luật cứng UI-1 §4 (tín hiệu không chỉ bằng màu; icon
   `ink`; đĩa `disc` lót dưới icon/dấu mộc đè thumbnail;
   ngày trên dấu mộc dùng `ink`/`foxTextBody`) →
   `harness/contracts/UI-1.md` §4.
7. Dấu mộc UI-3 vẽ bằng token, `ExcludeSemantics`, không
   `Image` mới → `harness/contracts/UI-3.md` §2.4; code thật:
   `_CompletionSeal`, `lib/features/completion/completion_screen.dart:481`
   (56×56 dp, đĩa `disc`, vòng `tertiaryFox`, monogram "PF").
8. Home = ThemeSelectScreen; điều hướng theme → puzzle →
   mode → chơi → `lib/app.dart:269–283` (home), `:476–483`
   (mode select + `onJigsawSelected`), `:565` (`_startJigsaw`)
   tại main `34368dfc`.
9. Cấu trúc thẻ theme hiện tại (Card mặc định, tên + dòng
   solved + icon khóa, nhãn SA-S5-6, không thumbnail/tiến
   độ/Continue) → `lib/features/theme_select/theme_select_screen.dart`
   trọn file; interface `ThemeProgressProvider` +
   `computeThemeViewModel` +
   `AssetThemeProgressProvider` →
   `lib/features/theme_select/theme_progress.dart` trọn file.
10. Dữ kiện ván dở (SAVE-1 đã merge): bảng `in_progress`,
    `schemaVersion => 2`, DAO có
    `allInProgress`/`latestInProgress`/`inProgressFor`/
    `deleteInProgress`, hàm `inProgressPercent` toàn trị,
    quy tắc mới nhất + % §2.6 → `lib/data/app_database.dart`
    (:72 schemaVersion; bảng InProgress), `lib/data/progress_dao.dart`
    (:25, :79, :117, :253–330), `harness/contracts/SAVE-1.md`
    §0 OP-4(a)/OP-5, §2.4, §2.6, §2.8, §3.
11. Dữ kiện tiến độ (solvedCount either-mode, gate 75%,
    puzzleCount, locked theo tập truy cập) →
    `lib/features/theme_select/theme_progress.dart`,
    `lib/features/puzzle_select/puzzle_progress.dart`,
    `lib/services/accessible_puzzles.dart:25`,
    `harness/thresholds.yaml` (`gate_threshold: 0.75`).
12. Puzzle select đã có dòng "N of M solved" + thumbnail
    600 + badge solved/khóa + nhãn tile →
    `lib/features/puzzle_select/puzzle_select_screen.dart:84, 119–126, 163–194`
    và `_PuzzleCard` cùng file.
13. Schema progress: (image_id, mode) + `solved_at` giữ lần
    đầu + `best_time`; **DAO chưa có hàm đọc `solved_at`**
    trên main `34368dfc` (danh sách hàm §1.2 là toàn bộ) →
    `lib/data/app_database.dart:13–25`,
    `lib/data/progress_dao.dart:161–188` (`markSolved`).
14. Mẫu Continue + hoàn thành theme: Mẫu 2 (thẻ riêng, %
    chữ lớn, 5/5), Mẫu 3 (badge % trên tile, 5/5), Mẫu 7
    (album ô trống → ô đầy, 5/5), Mẫu 8 (phân số "x/25",
    4/5) → `~/workspace/puzze-game/ui4-progress-patterns/PATTERNS.md`;
    bằng chứng hands-on 3 đối thủ giữ ván dở thật →
    `~/workspace/puzze-game/ui4-competitor-research/hands-on/HANDS-ON.md`.
15. Hàng đợi: SAVE-1 → UI-4 → UI-3.1; mode select §0.5(b)
    và trần cache §0.5(c) giữ vị trí →
    `harness/MUSE_STEPS.md:253` (mục SAVE-1).
16. Test/golden đã khóa của hai màn bị chạm:
    `theme_select_test.dart` (tests.lock dòng 1),
    `theme_view_model_test.dart` (dòng 76),
    `theme_select.png` (dòng 36), `theme_select_dark.png`
    (dòng 5), 6 golden puzzle_select (dòng 48, 67, 69, 87,
    94, 95) → `harness/tests.lock` (99 dòng);
    `test/goldens/` (27 file).
17. Ngưỡng cổng đứng yên: contrast 7,0/4,5/3,0; touch 56
    dp; spacing 12; viewports [320, 390, 834, 1112];
    text_scale 2.0; `dark_bg_luminance_max: 0.03`; máy
    chuẩn A23 → `harness/thresholds.yaml`;
    `harness/ux_rubric.md` §5.1/§5.3.
18. Quyết định §0.2 (OP-2 (iii), OP-3 (a), OP-4 (a), OP-5
    (a) + định dạng ngày "12 Dec 2026", OP-6 theo đề xuất)
    → Paul chốt 12/12/2026 qua chat điều phối; OP-1 = B +
    hướng lai tuyến sáng dần → Paul chốt 12/12/2026 (hồ sơ
    ở bản nháp tiền thân của contract này +
    `~/workspace/puzze-game/ui4-contract-draft/OPEN-POINTS.md`).

## Chưa có nguồn — cấm tự điền

1. **Toàn văn verdict cổng `7516341004`** không có bản local
   đầy đủ (chỉ có trích dẫn trong các contract đã merge và
   ghi chú soạn UI-3: `~/workspace/puzze-game/ui3-contract-notes.md`
   nói rõ verdict lấy nguyên văn từ issue #2 qua connector).
   Mọi câu chữ cụ thể của verdict về UI-4 ngoài "Shelf skin
   + Continue card" và thứ tự triển khai **chưa kiểm chứng
   được từ file local** — khi mở PR contract phải đối chiếu
   lại trên issue #2.
2. **Nhãn phụ trên mặt thẻ Continue** (dòng chữ phụ kiểu
   "Đang tiến hành", hiển thị grid, thời gian đã chơi): Mẫu
   2 có dòng "Đang tiến hành" nhưng bản dịch/ngữ liệu cho
   PaperFox chưa ai chốt. §2.1 chỉ ghim thumbnail + tên + %
   chữ lớn; phần còn lại mở ở PR contract để Opus/Paul phán.
3. **Trạng thái "theme hoàn thành" đổi giao diện** (Mẫu 8:
   đủ 25/25 thì nấc hóa dấu ✓ "Complete"): PATTERNS.md xếp
   4/5 nhưng Paul chưa chốt áp cho thẻ theme — không cài ở
   bước này; mở ở PR contract.
4. **Số đo skin** (độ dày viền mép giấy, bo góc, chiều cao
   thẻ, khoảng cách, kích thước badge % và dấu mộc trên
   tile, độ mờ của lớp phủ tile chưa solved): không nguồn
   số nào — bản A chỉ mô tả chất liệu, PATTERNS chỉ mô tả
   mẫu. Không được bịa số vào §2; golden + widget test khóa
   lại ở chồng test/feat.
5. **Hình dạng đường nối của tuyến** (vẽ line/nối giữa các
   tile hay chỉ là trình tự thị giác theo thứ tự manifest):
   quyết định của Paul ở §0.1.8 chốt *ý trình bày*; §2.3 thi
   hành dạng tối thiểu (thứ tự manifest + trạng thái
   sáng/mờ theo solved) — nếu Paul muốn đường nối vẽ thật,
   đó là chốt thêm ở PR contract, không tự vẽ.
6. **Hành vi xóa ván dở trên Shelf** (nút thùng rác/vuốt
   trên thẻ Continue hoặc tile): SAVE-1 §2.4.3 ghi bề mặt
   xóa thuộc UI-4 nếu nằm trên Shelf và đối thủ (Magic,
   Crown) đều có icon xóa trên thẻ ván dở, nhưng Paul chưa
   chốt có làm ở UI-4 hay không — §2.1 ghi không cài; mở ở
   PR contract.
7. **Âm thanh/haptic khi chạm thẻ** — không nguồn nào nhắc;
   không cài.
8. **Puzzle đã solved ở mode Words mà vẫn còn bản lưu
   jigsaw dở:** trạng thái có thể xảy ra (SAVE-1 chỉ xóa bản
   lưu khi ván *jigsaw* hoàn thành; solved của tile là
   either-mode theo E5). §2.3 ghim badge ẩn trong trường hợp
   này (tile đã mang dấu mộc + ngày), trong khi thẻ Continue
   (§2.1, không lọc theo solved) vẫn trỏ ván jigsaw dở đó —
   hai bề mặt đọc hai tín hiệu khác nhau là chủ ý tạm thời,
   chưa có nguồn nào phán; mở ở PR contract nếu Paul/Opus
   muốn thống nhất khác.

## Phụ lục — Ghi nhận đã duyệt (Paul, 13/12/2026)

Ba ghi nhận từ verdict soát feat UI-4 phần 2, Paul đã duyệt
chấp nhận như hạn chế đã biết / giữ nguyên hiện trạng:

1. **Thẻ Continue có thể cũ sau nhánh Play again:** route bàn
   chơi bị `pushReplacement` bằng màn hoàn thành nên
   `_reloadThemes` chạy ngay khi tới màn hoàn thành; nếu người
   chơi Play again rồi back, thẻ có thể thiếu/cũ cho tới lần
   reload kế tiếp. Dữ liệu không hỏng — lúc chạm thẻ luôn đọc
   lại bản lưu. Sửa triệt để để bước sau nếu cần.
2. **Không hỏi lại quyền sở hữu lúc chạm Continue:** thẻ dựa
   vào bộ lọc của provider tại thời điểm Shelf load; rủi ro
   chỉ khi gói bị hoàn tiền giữa lúc load và lúc chạm. Chấp
   nhận.
3. **Tile vừa `locked` vừa `solved`:** badge và nhãn là ổ
   khóa, ảnh không phủ mờ, không khung `edge`, dòng ngày vẫn
   hiện (cả ba phụ thuộc `card.solved`). Giữ nguyên.

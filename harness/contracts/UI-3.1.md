# Contract UI-3.1 — Màn hoàn thành: tranh lớn ~50% + mộc nhỏ neo theo tranh render + bộ ba Masterpiece

Bước **UI-3.1** gồm hai phần đã chốt nguồn riêng:

- **Phần gốc** — góp ý của Paul khi nghiệm thu UI-3 trên máy thật
  (22:03–22:06 AEDT 11/12/2026): dấu mộc PF **quá to, che tranh**;
  tranh hoàn thành phải **to hơn — cỡ nửa màn hình** — để người
  chơi ngắm tranh rồi cuộn xuống đọc. Paul quyết 22:06 AEDT
  11/12/2026: việc này để sau UI-4, thành bước UI-3.1 (hàng đợi
  ghi ở `harness/MUSE_STEPS.md` sau UI-4 và sau WORDS-2:
  "UI-3.1 — tranh hoàn thành ~50% chiều cao màn + dấu mộc PF
  nhỏ lại").
- **Phần Masterpiece** — Paul chốt 07:55 AEDT 13/12/2026 qua
  chat điều phối (bản ghi phạm vi:
  `~/workspace/puzze-game/queue-ui31-scope.md`): bức vị trí 24
  mỗi theme là "special one" với ba điểm — (1) nhận diện trước
  khi chơi bằng dấu hiệu riêng, (2) mộc vàng kim riêng theo tile
  vĩnh viễn sau khi hoàn thành, (3) nghi thức hoàn thành riêng
  ấn tượng hơn, có **trần riêng** và **cổng hiệu năng riêng** —
  không tự phá trần 2.500 ms của bức thường khi chưa qua cổng.

Mọi số/code trong contract này audit tại main
`dac76aa29df51e743af6e735b4223e7373e54d50` (WORDS-2 đã merge,
PR #135; worktree ui31-contract). UI-3 đã đóng (PR #117, main
`0b022280`), UI-4 đã đóng (PR #132, main `efef6e8`), SAVE-1 đã
đóng (PR #129, main `34368dfc`). Những gì chưa có nguồn nằm ở
§9.3 và **không** được viết thành đặc tả trong §2.

## §0 — Quyết định trình Paul

Lời duyệt thống nhất đề xuất cho PR contract này:
**"Paul duyệt §0.1–§0.8 của UI-3.1"** — bao trọn các mục dưới
đây theo **các mặc định ghim sẵn** sau, Paul không cần nêu
thêm: (1) mộc vàng phương án **(a) chữ, vòng kép** (§0.4);
(2) **không** sàn dp cho hộp tranh (§0.2); (3) nghi thức
masterpiece áp cho **cả hai đường hoàn thành** jigsaw và words
(§0.5). Muốn khác mặc định, Paul dùng lời duyệt kèm hậu tố
tường minh, mỗi hậu tố thay đúng một mặc định:
**"…, mộc vàng (b)"**, **"…, sàn hộp N dp"** (N là số),
**"…, masterpiece chỉ jigsaw"** — có thể ghép nhiều hậu tố.
Phòng ghi lựa chọn vào §2 tương ứng (§2.4 / §2.1 / §2.5)
trước PR test. Lời duyệt không khớp nguyên văn một trong các
dạng trên thì coi như chưa duyệt và hỏi lại. Chưa có lời duyệt
thì chưa mở PR test.

### 0.1 Đã chốt từ trước (không mở lại)

1. **Tên/đánh số bước:** UI-3.1, tiền tố test `UI31-`, nhánh
   cổng `check_e_step.sh UI-3.1`, một dòng ci.yml UI-3.1 do
   Paul áp qua web UI như lệ (dạng `bash tool/check_e_step.sh
   UI-3.1` — bài học WORDS-2: mọi dòng trong khối S4 pre-checks
   đều gọi qua `bash tool/…`, script không có bit thực thi).
2. **Phần gốc là góp ý nghiệm thu của chính Paul** (trên) —
   không phải đề xuất của phòng: tranh to ~50% chiều cao màn,
   mộc nhỏ lại, chữ cuộn đọc sau. Theo đúng cơ chế UI-3 từng
   sửa S4-05 (contract sau ghi rõ điều khoản trước thay bằng
   gì), UI-3.1 thay ĐÚNG các điều khoản sau và không điều
   khoản đã khóa nào khác:
   (i) UI-3 §2.2 — hộp tranh 240 dp → hộp 50% vùng cuộn (§2.1);
   (ii) UI-3 §2.4 — mộc 56×56 neo góc hộp inset 10 → mộc 36×36
   neo rect render inset 8 (§2.2), cộng biến thể vàng cho
   masterpiece (§2.4);
   (iii) UI-3 §2.3 — trần 2.500 ms chỉ còn áp cho bức thường;
   masterpiece theo trần `ritual_masterpiece_max_ms` (§2.5);
   (iv) UI-4 §2.3 — `_TileSeal` thường chỉ còn áp cho tile
   không masterpiece; tile masterpiece solved mang mộc vàng
   (§2.4);
   (v) S3-04a SA-MP-3 — màu viền/pill `colorScheme.primary`
   → bộ màu §2.3 (hình thức, vị trí, nhãn giữ nguyên).
3. **Nguồn sự thật "là masterpiece"** đã có sẵn và duy nhất:
   cờ `masterpiece` trong manifest (xem §1.3) — UI-3.1 không
   định nghĩa cách nhận biết thứ hai (không suy từ vị trí,
   không suy từ tên/ảnh).
4. **Bất biến UI-3 giữ nguyên** trừ các điểm (i)–(iii) ở mục 2: thứ tự
   cuộn tranh → tên → truyện → Time; không "Best"; một node
   `Completed`; hai nút ghim đáy bấm được từ khung đầu; chạm
   để bỏ qua; `disableAnimations`/TalkBack → trạng thái cuối
   từ khung đầu; cấm `BackdropFilter`/`ImageFilter`/
   `MaskFilter.blur`/`ShaderMask`/`FragmentShader` trong
   `lib/features/completion/`; không token màu mới **ngoài**
   token vàng ở §0.4; không `Color(0x…)`/`Colors.` trong
   `lib/features/**`.
5. **Máy chuẩn:** Galaxy A23 của Paul (thresholds.yaml
   `reference_device`: SM-A235F/DS, Android 14, RAM 4 GB);
   nghiệm thu máy thật theo §6 là cổng phát hành, không chặn
   merge (rubric §5.3) — trừ cổng hiệu năng nghi thức
   masterpiece (PERF-05) và lượt đo lại PERF-04 cho bức thường
   ở §0.5/§6.2: đây là các cổng có luật riêng theo phương án A
   của PERF-04, hạ nấc theo luật hạ nấc chung §0.5.

### 0.2 Tỉ lệ hộp tranh 50% — định nghĩa đề xuất

- **Đề xuất:** chiều cao hộp tranh = **50% chiều cao vùng cuộn
  khả dụng** của màn hoàn thành — tức chiều cao của vùng
  `Expanded` chứa `SingleChildScrollView` (màn trừ AppBar và
  trừ khối hai nút ghim đáy), đo bằng `LayoutBuilder` trên
  chính vùng đó: `boxHeight = constraints.maxHeight * 0.5`,
  không làm tròn; test so với tolerance 0,5 dp. Vì đo trên
  vùng thật nên mọi thứ làm vùng co lại (status bar/SafeArea
  trên máy, khối nút cao lên ở textScaler 2,0) đều làm hộp co
  theo — đó là hành vi đúng, không phải lỗi. Hộp **rộng bằng bề ngang nội dung** (màn trừ
  padding 24 dp hai bên như hiện tại); tranh vẽ
  `BoxFit.contain` trong hộp; **rect tranh render thật** suy
  từ tỉ lệ khung hình của ảnh đã giải mã và rect hộp theo
  đúng phép contain (rộng-hay-cao chạm biên trước).
- Hệ quả đọc được ngay (số ước lượng trên bề mặt test không
  padding hệ thống; số chốt do test hình học PR test đo): điện thoại dọc 390×844 → hộp ≈ 330 dp
  (so với 240 dp hiện tại); iPad dọc 834×1112 → hộp ≈ 480 dp;
  bề ngang là biên chạm trước với tranh ngang rộng, chiều cao
  là biên chạm trước với tranh dọc — rect render thật khác
  rect hộp ở các ca đó, và đó chính là lý do §0.3 neo mộc theo
  rect render.
- **Không** ghim sàn/trần dp phụ trong đề xuất này: ở bề mặt
  stress 320×568 hộp ≈ 215 dp (nhỏ hơn 240 dp hiện tại một
  chút — chấp nhận được vì đó là bề mặt stress chữ 200%,
  không phải bề mặt ngắm tranh); ở ngang điện thoại (cao
  ~390 dp) hộp ≈ 150 dp và tranh bị biên chiều cao
  contain giới hạn — người chơi vẫn cuộn được tới chữ. Mặc
  định của lời duyệt §0 là **không sàn**; nếu Paul muốn sàn
  tối thiểu, dùng hậu tố "sàn hộp N dp" của lời duyệt §0 và
  phòng ghi số N vào §2.1 trước PR test.

### 0.3 Dấu mộc thường — kích thước và neo mới (đề xuất)

- **Kích thước: 56 → 36 dp** (bằng đúng mộc trên tile của
  UI-4 `_TileSeal` 36×36 — một kích thước mộc duy nhất trong
  app, tỉ lệ trên tranh 330 dp ≈ 11% chiều cao, so với 23%
  hiện tại trên tranh 240 dp).
- **Neo: theo rect tranh render thật**, không theo hộp: mộc
  nằm **bên trong** góc dưới-phải của rect render, cách hai
  cạnh của rect render **8 dp**. Khi tranh chạm biên hộp ở cả
  hai chiều (tỉ lệ khớp hộp) thì rect render trùng rect hộp và
  mộc nằm trong góc dưới-phải của hộp, cách hai cạnh hộp 8 dp
  — vị trí này **khác** neo cũ (UI-3 §2.4: 56×56, inset 10),
  không suy từ toạ độ cũ. Khi letterbox thì mộc đi theo tranh,
  không bám góc hộp trống. Oracle test duy nhất: `sealRect =
  Rect.fromLTWH(render.right - 8 - 36, render.bottom - 8 - 36,
  36, 36)`, với `render` là rect render thật theo phép contain
  §0.2, tolerance 0,5 dp.
- Key giữ nguyên `ValueKey('completion-seal')`;
  `ExcludeSemantics`; vẫn không `Image` mới (WID-CP-09 đếm
  đúng một `Image`); thiếu ảnh/ảnh lỗi → không mộc (luật
  UI-3 §2.4 giữ nguyên), hộp lỗi giữ chiều cao theo §0.2.

### 0.4 Token vàng + hình mộc vàng — đề xuất (mặc định (a), đổi bằng hậu tố lời duyệt §0)

Hiện **không có màu vàng nào** trong `PaperFoxTokens` (20
trường; xem §1.4): viền/pill masterpiece hiện tại dùng
`colorScheme.primary` (xanh mực sâu ở Sáng, xanh nhạt ở Tối)
— không phải vàng. Bước này cần **một token mới**:

- **Tên:** `masterpieceGold` (trường 21 của `PaperFoxTokens`,
  cộng vào cả hai bộ Sáng/Tối + `copyWith` + `lerp`).
- **Luật dùng (theo luật UI-1 §4 cho `tertiaryFox`):** vàng là
  màu **đồ họa/UI** — viền, vòng mộc, nền pill không mang chữ
  nhỏ trực tiếp trên vàng. Pill "Masterpiece" theo §2.3 đổi
  sang nền `disc` + viền `masterpieceGold` 1,5 px + chữ `ink`
  (cặp `ink`/`disc` được PR test ghim bằng ca contrast
  `contrast_body` ở cả hai bộ token), không đặt chữ nhỏ lên
  nền vàng đặc. Ngoài cặp với `disc`, PR test cộng ca contrast
  `masterpieceGold` với token nền mà viền tile 2 px thực sự
  nằm trên ở puzzle select, ngưỡng `contrast_ui` cả hai bộ.
- **Giá trị đề xuất** (phòng tính tỉ lệ WCAG tại máy theo đúng
  công thức thresholds dùng; số chốt cuối ghim ở PR test bằng
  các ca contrast trong file token test — §4):
  - Sáng: `0xFFA97A0F` — tỉ lệ với `disc` Sáng (`0xFFFAF5EA`)
    = **3,53** (qua `contrast_ui: 3.0`).
  - Tối: `0xFFE3B341` — tỉ lệ với `disc` Tối (`0xFF241C14`)
    = **8,62**.
  - Ứng viên bị loại có số đo: `0xFFB8860B` ở Sáng chỉ đạt
    2,99 với disc — dưới ngưỡng 3.0, không dùng.
- **Hình mộc vàng — hai phương án; mặc định (a) theo lời duyệt
  §0, chỉ dùng (b) khi lời duyệt mang hậu tố "mộc vàng (b)":**
  - **(a) Chữ (đề xuất):** giữ nguyên ngôn ngữ mộc UI-3/UI-4
    (đĩa `disc` + vòng + monogram "PF"), đổi vòng và monogram
    sang `masterpieceGold`, cộng **một vòng trong mỏng thứ
    hai** cùng màu vàng (vòng kép) làm dấu phân biệt hình học
    ngoài màu — vẽ bằng hai `BoxDecoration` lồng nhau, không
    CustomPaint, không asset. Tín hiệu không chỉ bằng màu:
    tile masterpiece solved khác tile thường ở **vòng kép +
    pill + viền tile**, tile thường giữ vòng đơn.
  - **(b) Vòng nguyệt quế:** mộc vàng vẽ bằng `CustomPainter`
    (hai nhánh lá đối xứng quanh đĩa). Đẹp hơn nhưng là
    painter mới: golden nhạy từng pixel, rủi ro raster riêng
    phải đo lại, và không có tiền lệ painter trang trí nào
    trong app. Chỉ chọn khi Paul muốn rõ rệt; nếu chọn (b),
    PR test phải ghim đặc tả hình học nguyệt quế (số lá, góc,
    bán kính) thành số trước khi viết test.
- Quan hệ hai mộc (ghim cho **cả (a) và (b)**): mộc vàng
  **thay thế** mộc thường trên cùng một vị trí tín hiệu — tile
  solved masterpiece mang mộc vàng (không chồng cả hai); màn
  hoàn thành của masterpiece mang mộc vàng ở cùng Key/vị trí
  neo §0.3. Bức thường giữ mộc thường ở mọi bề mặt. Ở cả hai
  phương án, mộc vàng chiếm đúng hộp layout 36×36 như mộc
  thường (§0.3; tile theo UI-4 §2.3) — trang trí vàng không
  làm đổi kích thước layout hay vị trí neo.
- **"Trang trí vàng"** (thuật ngữ dùng ở §0.5/§2.4/§2.5) là
  phần hình học vàng phân biệt mộc vàng với mộc thường ngoài
  màu: ở (a) là **vòng trong thứ hai** (vòng kép, hai
  `BoxDecoration` lồng nhau); ở (b) là **vành nguyệt quế**
  (`CustomPainter`, hình học ghim số theo §0.4 (b)). Tín hiệu
  không chỉ bằng màu áp cho cả hai: tile masterpiece solved
  khác tile thường ở **trang trí vàng + pill + viền tile**;
  tile thường giữ mộc vòng đơn.

### 0.5 Trần nghi thức masterpiece + luật cổng (đề xuất)

- **Trần riêng đề xuất: 3.000 ms** — khóa mới trong
  `harness/thresholds.yaml`: `ritual_masterpiece_max_ms:
  3000` (PR test cộng, dẫn lời duyệt §0 này). Trần bức thường
  `ritual_max_ms: 2500` **không đổi**; controller bức thường
  giữ 1.800 ms.
- **Cấu trúc đề xuất** (một `AnimationController` riêng cho
  masterpiece, tổng 2.800 ms, trong trần 3.000): ép phẳng
  0–600 (như thường) → mộc vàng đóng 600–1.200 → truyện lộ
  1.200–1.900 → **lớp riêng: trang trí vàng "sáng lên"**
  1.900–2.500 → lắng 2.500–2.800 đứng yên trước trần.
  Lớp "sáng lên" = scale **trang trí vàng** (§0.4: vòng kép ở
  (a), vành nguyệt quế ở (b)) 1,0 → 1,10 → 1,0, opacity đĩa
  giữ nguyên; chỉ `Transform`/`Opacity` bọc ngoài, cấm filter
  như UI-3. Ở (b), painter nguyệt quế **không** nhận giá trị
  animation làm tham số (không truyền `repaint:`,
  `shouldRepaint` trả `false` khi tham số hình học không đổi)
  — chuyển động chỉ đến từ `Transform` bọc ngoài. Scale 1,10
  được tràn hình ảnh khỏi hộp 36×36 nhưng không đổi layout/
  vị trí neo. Ba nấc hạ cấp tương ứng ba nấc UI-3
  (pageTurn/crossFade/sealOnly) áp cho cả hai loại bức;
  masterpiece dùng CHUNG `configuredTier` với bức thường
  (hiện `crossFade`) — không có tier riêng. Lớp "sáng lên" có
  mặt ở `pageTurn` và `crossFade`, **bị bỏ ở `sealOnly`** (ở
  `sealOnly` trang trí vàng hiện tĩnh ở scale 1,0 cùng lúc mộc
  vàng đóng); ngoài lớp này, nấc chỉ đổi lớp ép phẳng và
  đường lộ truyện như UI-3. Trạng thái cuối của masterpiece
  **giống hệt nhau ở mọi nấc** (scale trang trí vàng kết thúc
  ở 1,0 ở mọi nấc) và khác trạng thái cuối bức thường đúng một
  điểm: biến thể mộc (vàng/thường).
- **Đo lại PERF-04 cho bức thường (đề xuất):** vì hộp tranh
  lớn hơn đổi tải raster của nghi thức thường, §6 chạy lại
  PERF-04 ở `configuredTier` hiện hành với hộp §2.1 theo đúng
  luật phương án A; trượt → áp **luật hạ nấc chung** (gạch
  đầu dòng cuối của mục này), không nới trần.
- **Cổng hiệu năng riêng (PERF-05)** đo lại ở §6.2 theo đúng
  luật cổng phương án A của PERF-04 (Paul quyết 16:52 AEDT
  11/12/2026, §0.8 của UI-3): renderer mặc định (Impeller
  bật), **trung vị của 5 lượt** đo xác nhận — tính riêng cho
  build p90 và rasterizer p90 — mỗi trung vị ≤
  `perf_04_p90_ms` (16 ms); ≥ 1 lượt Impeller tắt đo/ghi/
  phân pha, không chặn; nghỉ ≥ 3 phút giữa mọi lượt, ghi
  nhiệt độ pin. Trượt cổng → áp **luật hạ nấc chung** (gạch
  đầu dòng dưới), theo thang §2.5, không tự nới trần.
- **Luật hạ nấc chung (một `configuredTier` cho hai cổng):**
  (1) chạy PERF-04 (bức thường) và PERF-05 (masterpiece) ở
  cùng `configuredTier` hiện hành; (2) nếu **một trong hai**
  trượt → hạ `configuredTier` đúng một nấc. Việc hạ áp cho
  **cả hai** loại bức, kể cả loại đang đạt — đây là hệ quả
  chấp nhận của việc không có tier riêng; báo cáo §6 ghi rõ
  cổng nào kéo nấc xuống; (3) sau mỗi lần hạ, chạy lại **cả
  hai** cổng ở nấc mới — không mang số đạt của nấc cũ sang;
  (4) lặp tới khi cả hai cổng đạt ở cùng một nấc; nấc đó là
  `configuredTier` chốt; (5) **nấc cuối:** nếu ở `sealOnly`
  cổng nào vẫn trượt thì **dừng**. Không có nấc dưới
  `sealOnly`, và không được: nới trần, tự cắt thêm hiệu ứng
  ngoài thang §2.5, hay tách tier riêng cho masterpiece. Ghi
  đủ số 5 lượt, lượt Impeller tắt, phân pha build/raster và
  nhiệt độ pin vào §6 rồi trình Paul quyết. Cổng phát hành
  của UI-3.1 giữ trạng thái trượt tới khi có quyết định của
  Paul.
  (6) Hiệu lực môi trường của phiên đo (bổ sung theo phán
  quyết §6.2 UI-3.1, Paul phê chuẩn). Một phiên đo cổng
  PERF-04/PERF-05 chỉ hợp lệ khi có đối chứng cùng phiên:
  chạy kịch bản PERF-04 đã khóa trên mã đối chứng — SHA
  `742d86124b3549f5ffc299a05ad271a8d975f0d2`, dùng chính
  file test của SHA đó và driver đã khóa (hoặc mã đối
  chứng khác do Paul chỉ định bằng văn bản) — đúng phương
  án A (5 lượt renderer mặc định, trung vị tính riêng
  build p90 và rasterizer p90, nghỉ ≥ 3 phút giữa mọi
  lượt, ghi nhiệt độ pin); một khối đối chứng ở đầu phiên
  trước lượt đo cổng đầu tiên và một khối ở cuối phiên sau
  lượt đo cổng cuối cùng, trên cùng máy chuẩn, cùng PC,
  cùng toolchain.
  Phiên HỢP LỆ khi và chỉ khi cả hai khối đối chứng đều
  có hai trung vị ≤ `perf_04_p90_ms`. Nếu một khối đối
  chứng trượt hoặc thiếu, phiên là KHÔNG HỢP LỆ DO MÔI
  TRƯỜNG, và:
    (a) mọi số đo của phiên vẫn ghi đủ vào §6, không được
    xóa hay bỏ bớt;
    (b) phiên không tạo kết quả ĐẠT, không tạo kết quả
    TRƯỢT, không kích hoạt hạ nấc và không khóa nấc nào;
    `configuredTier` giữ nguyên giá trị trước phiên;
    (c) cổng phát hành giữ nguyên trạng thái trước phiên
    và trình Paul.
  Mỗi phiên (hợp lệ hay không) ghi kèm vân tay môi
  trường: `ro.build.fingerprint` và bản vá bảo mật của
  máy, `flutter --version` (framework + engine), chế độ
  tần số quét màn hình, trạng thái tiết kiệm pin/hiệu
  năng.
  Điều (6) không thay đổi `perf_04_p90_ms`, không thay
  đổi thang nấc §2.5, không cho tách nấc riêng cho
  masterpiece; mọi điều cấm ở bước (5) giữ nguyên hiệu
  lực.
- Nghi thức masterpiece áp cho **cả hai đường hoàn thành**
  (jigsaw và words): cờ lấy từ bản ghi puzzle, không theo
  mode (mặc định của lời duyệt §0; hậu tố "masterpiece chỉ
  jigsaw" đổi thành chỉ áp cho đường jigsaw, đường words giữ
  nghi thức bức thường).

### 0.6 Nhãn "Masterpiece" + semantics (giữ nguyên văn)

- Nhãn pill giữ nguyên văn **`Masterpiece`** (đã ship từ
  S3-04a SA-MP-3); hậu tố semantics giữ nguyên
  "`, masterpiece`" ngay sau tiêu đề, trước hậu tố trạng thái
  (luật locked-thắng giữ nguyên). UI-3.1 **không** đổi một ký
  tự nhãn nào — chỉ đổi màu viền sang vàng, đổi bộ màu pill
  theo §2.3 (nền `disc`, viền vàng, chữ `ink`) và mộc
  solved sang biến thể vàng (§2.4). Mọi nhãn đã khóa của
  UI-4/S3-04a giữ nguyên.

### 0.7 Bề mặt Shelf (chọn theme) — không cộng dấu masterpiece

Shelf là màn chọn theme: chỉ có thẻ theme + thẻ Continue,
**không tồn tại tile puzzle** trên màn này (§1.4). Đề xuất:
UI-3.1 **không** cộng dấu masterpiece lên thẻ theme (không có
bề mặt tile để gắn, và theme nào cũng có đúng một masterpiece
nên dấu trên thẻ theme không mang thông tin phân biệt). Nhận
diện trước khi chơi sống ở puzzle select như hiện tại. Nếu
Paul muốn dấu trên thẻ theme, đó là tín hiệu mới cần chốt
riêng — ghi mở ở §9.3.

### 0.8 Ngoài §0

Âm thanh/haptic cho nghi thức (kể cả masterpiece) vẫn ngoài
phạm vi — SOUND-1 là bước riêng sau khi xong hết UI (Paul
chốt 13/12/2026). Đổi lưới/engine, Daily/Mystery, publish —
ngoài phạm vi (§3).

## §1 — Hiện trạng đo thật (main `dac76aa`)

### 1.1 Màn hoàn thành hiện tại

File duy nhất: `lib/features/completion/completion_screen.dart`
(526 dòng). Cấu trúc: `Semantics(container, 'Completed')` →
`Scaffold` (AppBar rỗng) → `Column` [ `Expanded`(`Listener`
chạm-bỏ-qua → `SingleChildScrollView` → `Column` [khối tranh,
tên, truyện, `Time: m:ss`]) , khối hai nút ghim đáy ngoài vùng
cuộn ]. Constructor giữ `bestSeconds` deprecated không render
(UI-3 §2.1); hai call site ở `lib/app.dart:860` (đường jigsaw)
và `lib/app.dart:960` (đường words) — cả hai đều có `asset`
trong tầm vực, đều truyền `image` (ResizeImage 1080 của
`asset.playPath`) + `story` (`asset.textEn`).

- **Hộp tranh 240 dp:** `_artworkBlock` (dòng 380–415):
  `Image(height: 240, fit: BoxFit.contain)`,
  `errorBuilder` → `SizedBox(height: 240)`. Hộp là chính
  widget `Image` (chỉ ghim chiều cao; bề ngang do tỉ lệ ảnh
  quyết định qua RenderImage) bọc trong `Stack`; lớp ép phẳng
  là `Transform.scale` quanh cả Stack (trừ nấc sealOnly).
- **Mộc PF hiện tại:** `_CompletionSeal` (dòng 481–526):
  56×56 dp, `ValueKey('completion-seal')`, đĩa `disc`, vòng
  `tertiaryFox` dày 3, monogram "PF" (`titleLarge`,
  `TextScaler.noScaling`), bóng `edge` offset (0,2) không
  blur. Neo bằng `Positioned(right: 10, bottom: 10)` trong
  Stack — tức **neo theo góc hộp widget ảnh**, inset 10 dp;
  trên tranh cao 240 dp, mộc chiếm ~23% chiều cao tranh.
  `showSeal = image != null && !imageFailed`; luồng ảnh lỗi
  được theo dõi qua `_trackImage` (dòng ~230–262) — listener
  hiện **dispose `imageInfo` ngay** mà không đọc kích thước.
- **Cuộn hiện tại:** toàn bộ nội dung (tranh + tên + truyện +
  Time) nằm trong một `SingleChildScrollView`; hai nút ngoài
  vùng cuộn. Paul's góp ý "cuộn xuống đọc" đã đúng cơ chế
  hiện tại — phần đổi là tỉ lệ tranh trong vùng cuộn (§0.2).

### 1.2 Nghi thức hiện tại

- Một `AnimationController`, `ritualTotalMs = 1800` (dòng 27):
  ép phẳng 0–600 (scale 1,04→1,0), mộc 600–1.100 (opacity
  0→1, scale 1,25→1,0), truyện 1.100–1.800 (opacity + affine
  2D tùy nấc). Trần bất biến `ritual_max_ms: 2500`
  (thresholds.yaml, Paul xác nhận ở PR #115).
- Ba nấc `CompletionRitualTier { pageTurn, crossFade,
  sealOnly }`; `configuredTier = crossFade` (hạ nấc ngày
  11/12/2026 sau khi PERF-04 trên A23 trượt rasterizer p90 ở
  cả hai chế độ Impeller — hồ sơ ở UI-3 §2.3/progress);
  điểm tiêm test `debugRitualTierOverride`
  (`@visibleForTesting`).
- Bất biến: chạm nội dung → nhảy trạng thái cuối;
  `disableAnimations`/`accessibleNavigation` → trạng thái
  cuối từ khung đầu; opacity luôn
  `alwaysIncludeSemantics: true`; trạng thái cuối giống hệt
  ở ba nấc (UI3-T1-12 khóa).

### 1.3 Nguồn sự thật masterpiece — ĐÃ CÓ, ghim một nguồn duy nhất

- **Manifest:** trường tùy chọn `masterpiece` (boolean) ở cấp
  bản ghi — `content_pipeline/manifest.schema.json:28`
  (`"masterpiece": { "type": "boolean" }`). Tại main
  `dac76aa` có **đúng 5 bản ghi** mang `masterpiece: true`,
  mỗi bản ghi đứng **vị trí 24** trong thứ tự manifest của
  theme mình: `a1p24` (animals), `landscapes_1_06`
  (landscapes), `space_1_24` (space), `maps_1_24` (maps),
  `landmarks_1_24` (landmarks). Không bản ghi nào mang khóa
  với giá trị khác `true`.
- **Validator** (`content_pipeline/validate_manifest.py`):
  `check_masterpiece` (SA-MP-2, dòng 386): mỗi nhóm
  (theme, level) **tối đa một** cờ, và cờ phải ở vị trí 24;
  `check_masterpiece_complete` (SA-CI-3): nhóm đủ 25 bản ghi
  phải có **đúng một** cờ ở vị trí 24
  (`MASTERPIECE_POSITION = 24`, dòng 60). Vị trí là chỉ số
  1-based trong nhóm theo thứ tự manifest — cùng `position`
  mà puzzle select hiển thị.
- **Loader/model:** `PuzzleAsset.masterpiece`
  (`lib/services/asset_loader.dart:42–46`, nạp tại
  :167–190): vắng khóa → `false`; có mặt mà không phải bool
  → `FormatException`. Đây là trường mà mode select
  (`lib/app.dart:603` truyền `isMasterpiece: asset.masterpiece`)
  và puzzle select (`card.asset.masterpiece`) đang đọc.
- **GHIM:** cả ba điểm của phần Masterpiece (nhận diện tile,
  mộc vàng, nghi thức riêng) chỉ đọc **`PuzzleAsset.masterpiece`**.
  Cấm suy từ vị trí 24, cấm suy từ image_id/tên. Vị trí 24 là
  luật dữ liệu do validator gác, không phải nguồn nhận diện
  lúc chạy.

### 1.4 Bề mặt masterpiece + mộc hiện có (S3-04a, UI-4)

- **Puzzle select** (`lib/features/puzzle_select/puzzle_select_screen.dart`,
  `_PuzzleCard` dòng ~186–390; Key `puzzle-card-<imageId>`):
  - SA-MP-3 (S3-04a): tile masterpiece có **pill "Masterpiece"**
    ở góc trên-trái (nền `colorScheme.primary`, chữ
    `onPrimary` 12 dp w600, padding 8×4, bo 999) +
    **viền 2 px `colorScheme.primary` ở mọi trạng thái** +
    hậu tố semantics "`, masterpiece`" ngay sau tiêu đề.
    Nhãn đầy đủ: "`Puzzle {n}, {title}[, masterpiece][,
    locked|, solved][, in progress, <percent> percent]`"
    (UI-4 §2.3 cộng hậu tố cuối).
  - Tile solved (UI-4 §2.3): ảnh sáng đầy đủ + **`_TileSeal`**
    36×36 ở góc trên-phải (đĩa `disc`, vòng `tertiaryFox`
    dày 2, "PF" `titleMedium` noScaling — cùng ngôn ngữ
    UI-3 §2.4) + ngày hoàn thành dưới tiêu đề
    (`formatSolvedDate`, `ink`). Tile chưa solved: lớp phủ
    `surface` alpha 0,45 + khung `edge` 1 px (masterpiece
    giữ viền riêng 2 px thay khung này). Badge % ở góc
    trên-phải khi có ván dở (không locked, không solved).
  - **Chưa có gì là vàng:** `colorScheme.primary` của Sáng là
    `0xFF2E4C54` (xanh mực sâu), của Tối là `0xFFB0C29D`
    (xanh nhạt) — qua `PaperFoxTokens.primary` (dòng 50).
- **Mode select** (SA-MP-4): masterpiece bị khóa lưới ở cỡ
  lớn nhất (chip khác bị disable) — hành vi, **không** có
  dấu hiệu vàng/hình riêng. UI-3.1 không đụng bề mặt này.
- **Shelf / chọn theme** (`lib/features/theme_select/`): chỉ
  thẻ theme (skin UI-4 + nấc D4) và thẻ Continue (thumbnail
  của puzzle dở) — **không có tile puzzle**, không bề mặt nào
  mang cờ masterpiece (§0.7).
- **Token:** `PaperFoxTokens` có 20 trường màu/bool
  (`lib/theme/paper_fox_tokens.dart`); không trường vàng.
  Hằng tĩnh `hintInner = 0xFFFFD600` là hằng **bàn chơi** đã
  khóa từ S2-02 (viền gợi ý), không phải token theme và
  không được dùng làm vàng masterpiece. Hai file test token
  đã khóa (`test/theme/paper_fox_tokens_test.dart`,
  tests.lock dòng 21; `test/theme/paper_fox_tokens_dark_test.dart`,
  dòng 77) ghim từng giá trị của hai bộ + các ca contrast kiểu
  UI1-T1-20/21.

### 1.5 Test UI3 đã khóa bị đụng + golden hiện có

`harness/tests.lock` hiện 106 dòng. Các mục liên quan trực
tiếp (sửa có kiểm soát ở PR test theo §4.3, không sửa lặng):

| File / ca | Ghim hiện tại | Bị đụng vì |
|---|---|---|
| `test/features/completion/completion_ritual_test.dart` (lock dòng 20) — UI3-T1-01..12 | Thứ tự F2, mộc có mặt từ khung đầu + opacity cuối = 1 (helper "resting state" dòng ~206–236), T1-02 vùng ~379 bình luận "240dp box" + ca ảnh lỗi không mộc, T1-07 pump `ritual_max_ms`, T1-11 golden Sáng, T1-12 ba nấc cùng trạng thái cuối | Hộp 240 → ~50% (§2.1), mộc 56 → 36 + neo render (§2.2): assert nào đo rect/kích thước hộp/mộc hoặc chụp golden sẽ đỏ đúng danh sách §4.3 |
| `test/theme/ui2_dark_goldens_test.dart` — UI2-T5-12 `completion_dark` (dòng 364) | Golden `completion_dark.png` ở trạng thái cuối | Byte đổi vì hộp + mộc đổi → tạo lại (§4.3) |
| `test/theme/ui2_dark_goldens_test.dart` — UI2-T5-04 `puzzle_select_masterpiece_dark` (dòng 239) | Golden tile masterpiece Tối | Byte đổi vì viền/pill sang vàng → tạo lại |
| `test/features/puzzle_select/masterpiece_card_test.dart` (S3-04a) | Pill + viền + nhãn masterpiece; golden `puzzle_select_masterpiece.png` (dòng 169); `find.text('PF')` cho tile solved (dòng 179) | Viền/pill đổi màu → golden tạo lại; mộc solved của masterpiece thành biến thể vàng — assert `find.text('PF')` còn đúng nếu phương án (a) giữ monogram "PF" |
| `test/features/puzzle_select/puzzle_select_test.dart` (UI4) | `_TileSeal` thường + badge + nhãn (WID-PS-03 `find.text('PF')`, UI4-T1-09/10) | Chỉ tile masterpiece đổi; tile thường giữ nguyên — ca nào dựng masterpiece solved phải liệt kê ở PR test nếu đỏ |
| `test/features/completion/completion_screen_test.dart` (lock dòng 87) + `completion_story_test.dart` (dòng 37) | Bố cục S1-05/S4-05, `errorBuilder` hộp 240, truyện dài nhất cuộn tới Time | Hộp lỗi theo luật chiều cao mới (§2.1); ca nào ghim 240 sẽ liệt kê ở PR test |
| `test/theme/paper_fox_tokens_test.dart` + `paper_fox_tokens_dark_test.dart` (lock dòng 21, 77) | Ghim mọi giá trị token hai bộ + contrast | Cộng trường `masterpieceGold` → cộng assert giá trị + contrast có kiểm soát (§4.2) |

**Golden completion hiện có (toàn bộ):**
`test/goldens/completion_light.png` (UI3-T1-11, lock dòng
22) và `test/goldens/completion_dark.png` (UI2-T5-12, lock
dòng 99) — cả hai **tạo lại** ở PR feat. Golden tile
masterpiece: `puzzle_select_masterpiece.png` +
`puzzle_select_masterpiece_dark.png` — **tạo lại**. Golden
ngoài danh sách này đổi byte = DỪNG và báo issue #2 (lệ
UI-3 §8/UI-4 §5.2).

### 1.6 Dữ kiện cho neo theo tranh render

Manifest **không** mang chiều rộng/cao của ảnh (trường
`image` chỉ có file/phash/sha256/short_side_px) — tỉ lệ khung
hình chỉ có từ ảnh đã giải mã. Màn hoàn thành đã có sẵn luồng
theo dõi ảnh (`_trackImage`, ImageStream) nhưng đang dispose
`imageInfo` ngay; feat giữ lại `imageInfo.image.width/height`
để tính rect render (§2.2) — không thêm phụ thuộc dữ liệu
nào, không đọc file ảnh trực tiếp.

## §2 — Đặc tả

Chỉ viết những gì §0 đã chốt/đề xuất được duyệt hoặc nguồn
đã có. Mọi số chưa có nguồn nằm ở §9.3.

### 2.1 Hộp tranh ~50% (phần gốc)

- `CompletionScreen` tính chiều cao hộp tranh từ
  `LayoutBuilder` trên vùng cuộn khả dụng (vùng `Expanded`
  hiện tại): `boxHeight = 0.5 × viewportHeight` của vùng đó
  (§0.2). Hộp rộng bằng bề ngang nội dung (sau padding 24 dp
  hai bên). `Image` vẽ `BoxFit.contain` trong hộp
  (`SizedBox`/`Container` ghim cả hai chiều thay cho
  `height: 240` hiện tại).
- `errorBuilder` giữ hộp cùng kích thước (thay
  `SizedBox(height: 240)` bằng hộp theo luật trên); thiếu ảnh
  (tham số `image == null`) giữ bố cục S1-05 như UI-3 §2.2.
- Thứ tự cuộn, nút ghim đáy, vùng chạm, semantics: **không
  đổi** (UI-3 §2.2 giữ nguyên). Tranh lớn hơn đẩy tên/truyện/
  Time xuống dưới nếp cuộn ở bề mặt điện thoại — đúng ý Paul
  (ngắm tranh trước, cuộn xuống đọc); `SingleChildScrollView`
  hiện tại đã gánh việc này, không đổi cơ chế cuộn.
- Luật này áp cho **mọi** bức (thường và masterpiece, cả hai
  đường jigsaw/words).

**Erratum 14/12/2026 — nhánh ngang hai cột (sửa §2.1 này,
cộng §4.4, §5, §6.2, §9.6).** Nguồn: Paul bắt lỗi khi
nghiệm thu UI-3.1 trên A23 thật 14/12/2026 (ở chiều ngang
điện thoại, tranh bị ép còn 126×96 và truyện khuất hoàn
toàn dưới nếp gấp); hồ sơ điều tra + số đo:
`ui31-landscape-bug-2026-12-14/REPORT.md` (workspace
phòng; code xét tại main `a7100cb0`). Ngoài các khoản
dưới đây, §2.1 gốc giữ nguyên.

(1) **Luật 50% là luật của nhánh cột đơn (Cũ → Mới).**
- Cũ (gạch 1): "Hộp rộng bằng bề ngang nội dung (sau
  padding 24 dp hai bên)."
- Cũ (gạch 3): "Thứ tự cuộn, nút ghim đáy, vùng chạm,
  semantics: **không đổi** (UI-3 §2.2 giữ nguyên)."
- Cũ (gạch 4): "Luật này áp cho **mọi** bức (thường và
  masterpiece, cả hai đường jigsaw/words)."
- Mới (gạch 1): "Hộp rộng bằng bề ngang nội dung (sau
  padding 24 dp hai bên) **ở nhánh cột đơn**; ở nhánh
  ngang, bề rộng hộp theo khoản (3) của erratum này."
- Mới (gạch 3): "Thứ tự cuộn, nút ghim đáy, vùng chạm,
  semantics: **không đổi ở nhánh cột đơn** (UI-3 §2.2
  giữ nguyên). Ở nhánh ngang, thứ tự đọc giữ nguyên
  tranh → tên → truyện → Time nhưng cơ chế cuộn tách
  theo khoản (3); nút ghim đáy, vùng chạm, nhãn
  semantics và thứ tự đọc semantics (tranh → tên →
  truyện → Time → nút) không đổi ở cả hai nhánh; khác
  biệt duy nhất được phép ở nhánh ngang là cây semantics
  có thêm vùng cuộn của cột phải."
- Mới (gạch 4): "Luật hộp 50% áp cho **mọi** bức
  (thường và masterpiece, cả hai đường jigsaw/words)
  **ở nhánh cột đơn**; ở nhánh ngang, cùng các bức đó
  theo khoản (2)–(7) của erratum này."

(2) **Điều kiện kích hoạt nhánh ngang (ghim):** quyết
định theo **kích thước màn hình** (`MediaQuery.sizeOf` —
đúng tiền lệ `wordPlayUsesTwoColumns` của WORDS: hàm
thuần nhận `Size` màn hình, `LayoutBuilder` chỉ cấp số
đo vùng cho công thức hộp):
`landscape = size.width > size.height && size.height < 480`.
Điều kiện kép, thiếu một vế là sai: tablet ngang
1180×834 (cao 834 ≥ 480) ở nhánh cột đơn; bề mặt mặc
định của flutter_test 800×600 (cao 600 ≥ 480) ở nhánh
cột đơn — không bề mặt đã khóa nào lật nhánh (mọi bề
mặt test hiện hữu của màn hoàn thành là dọc hoặc có
chiều cao ≥ 480). Hàm quyết định là hàm thuần có test
đơn vị (cùng khuôn `wordPlayUsesTwoColumns`/
`jigsawLayoutFor` của các bước trước), ghim ở
UI31-T1-18, chữ ký chốt:
`bool completionUsesTwoColumns(Size screenSize)`,
public, khai báo trong
`lib/features/completion/completion_screen.dart`.
Khóa widget chốt cho nhánh ngang: `Row` hai cột mang
`Key('completion-landscape-row')`;
`SingleChildScrollView` của cột phải mang
`Key('completion-landscape-text-scroll')`. Nhánh cột
đơn không mang hai khóa này. PR test/feat không tự
đổi tên (lệ §4.1). Lưu ý đo: ngưỡng 480 so trên chiều cao
**màn hình**, không so trên chiều cao vùng cuộn —
vùng cuộn ở 800×600 chỉ cao ~408 dp, so ở đó sẽ lật
bề mặt mặc định và phá tính an toàn của ngưỡng.

(3) **Bố cục nhánh ngang (ghim):** trong vùng cuộn
(cùng padding hiện tại: 24 dp hai bên, 24 trên, 16
dưới), một `Row`:
- **Cột trái = hộp tranh:** `boxHeight = max(0, regionHeight − 40)`
  (regionHeight = chiều cao vùng cuộn; −40 là padding
  dọc 24 + 16; sàn 0 bắt buộc vì nhánh ngang không có
  sàn chiều cao màn và chrome tăng theo textScale),
  `boxWidth = max(0, (regionWidth − 48) × 0.5)`
  (một nửa bề ngang nội dung sau padding). Tranh vẽ
  `BoxFit.contain` trong hộp như §2.1 gốc; rect render
  thật suy theo §2.2 như mọi nhánh.
- **Cột phải = phần còn lại** (`Expanded`): tên →
  truyện → Time trong `SingleChildScrollView` **riêng
  của cột phải**, cuộn độc lập với cột trái; cột trái
  không cuộn. Khoảng cách ngang giữa hai cột không
  phải số contract (nằm trong phần còn lại; golden
  UI31-T1-19 khóa hình thức).
- **Cụm nút ghim đáy:** giữ nguyên toàn bề ngang,
  ngoài vùng cuộn — không đụng luật nút ghim đáy đã
  khóa của S4-05.
- **Số kỳ vọng (theo REPORT, bề mặt 856×384 — vùng
  cuộn 856×192 sau AppBar 56 + cụm nút 136):** hộp =
  404×152; tranh tỉ lệ 1.3158 (1600×1216,
  `landscapes_1_02`) render contain ≈ **200×152**
  (biên chiều cao chạm trước: 152 × 1.3158 ≈ 200) —
  so với 126×96 của luật cũ ở cùng bề mặt. UI31-T1-17
  ghim các số này.

(4) **Mộc ở nhánh ngang:** cơ chế §2.2/§2.4 giữ
nguyên — mộc (thường 36 dp; vàng cho masterpiece) neo
theo **rect render thật** bằng oracle §0.3, chỉ khác
hộp đầu vào. Điều tra đã đo sai lệch của mộc so với
rect render = 0,0/0,0 ở cả hai chiều với luật hộp cũ:
neo mộc không phải phần lỗi; erratum không sửa
§2.2/§2.4.

(5) **Nghi thức ở nhánh ngang:** nghi thức hoàn thành
chạy **y hệt** nhánh cột đơn ở mọi nấc
`configuredTier` — bức thường (controller 1.800 ms,
trần 2.500 ms) và masterpiece (controller 2.800 ms,
trần `ritual_masterpiece_max_ms`, gồm lớp sáng
`completion-seal-glow`) theo §2.5; lớp truyện chạy
trong cột phải; trạng thái cuối giống hệt (mộc đúng
biến thể, đúng vị trí; truyện opacity 1). Mọi bất
biến §2.5 (chạm bỏ qua; reduced-motion/TalkBack →
trạng thái cuối từ khung đầu; `Completed` + `Play
again` có từ khung đầu) áp nguyên ở nhánh ngang.
UI31-T1-20 ghim.

(6) **Hộp lỗi / thiếu ảnh ở nhánh ngang:** gạch 2 của
§2.1 gốc (`errorBuilder` giữ hộp cùng kích thước;
thiếu ảnh giữ bố cục S1-05 như UI-3 §2.2) áp ở nhánh
ngang với kích thước hộp của khoản (3); cột phải vẫn
là tên → truyện → Time.

(7) **Hành vi dọc là ràng buộc cứng:** mọi bề mặt
không thỏa khoản (2) giữ bố cục, hình học và **golden
dọc đã khóa nguyên từng byte** — Paul đã nghiệm thu
dọc. UI31-T1-01 không sửa một chữ (mọi bề mặt nó bơm
đều ở nhánh cột đơn nên vẫn ghim đúng luật 50%).
Golden dọc đổi byte ở bất kỳ PR nào của erratum này
là DỪNG và báo issue #2 (theo §8).

**Erratum-2 14/12/2026 — tranh ngang to hơn: cụm nút
vào đáy cột phải (sửa khoản (1) và (3) của erratum
trên, cộng §4.5, hàng mutant §5, bổ sung §6.2, phạm
vi §7, ghi nhận §9.7).** Nguồn: Paul nghiệm thu §6.2
bổ sung của erratum trên trên A23 thật (phiên
14/12/2026, main `e5961161`; hồ sơ
`ui31-landfix-accept-2026-12-14/RESULT.md`): nhánh
ngang ĐẠT luật erratum trên nhưng tranh vẫn chưa đủ
lớn. **Paul quyết 21:35 AEDT 14/12/2026: ở ngang,
tranh phải "to hơn nữa, gần bằng nửa màn hình".**
Chẩn đoán (số đo thật): ở bề mặt A23 ngang 856×384,
chiều cao bị ăn theo tầng — AppBar 56 + cụm nút ghim
đáy toàn bề ngang 136 → vùng nội dung (vùng cuộn
theo erratum trên) chỉ còn 192 dp; hộp theo khoản
(3) của erratum trên = 192 − 40 = **152 dp**; tranh
phong cảnh tỉ lệ 1.3158 (1600×1216) render contain =
**200×152 dp** — đúng luật, nhưng chỉ chiếm 23% bề
ngang màn và 40% chiều cao màn nên mắt thường vẫn
thấy nhỏ. Cụm nút ghim đáy là phần chrome duy nhất
còn thu hồi được ở nhánh ngang: nó không cần toàn
bề ngang, vì cột phải đang trống đúng vị trí đó.
Cổng thiết kế (Opus qua API) soát bản thảo
erratum-2: verdict **CHỈNH** với 9 mục C1–C9 + phán
4 điểm mở (a)–(d) của bản thảo — toàn bộ đã áp vào
các khoản dưới đây và §4.5/§5/§6.2/§7 (hồ sơ cổng:
`api-review-ui31-landfix2-gate/`, workspace phòng).
Ngoài các khoản dưới đây, erratum trên và toàn bộ
contract này giữ nguyên.

(1) **Cụm nút ở nhánh ngang (sửa gạch 3 của khoản
(1) erratum trên, Cũ → Mới).**
- Cũ (một phần của "Mới (gạch 3)" ở khoản (1)
  erratum trên): "Ở nhánh ngang, thứ tự đọc giữ
  nguyên tranh → tên → truyện → Time nhưng cơ chế
  cuộn tách theo khoản (3); **nút ghim đáy**, vùng
  chạm, nhãn semantics và thứ tự đọc semantics
  (tranh → tên → truyện → Time → nút) **không đổi ở
  cả hai nhánh**; khác biệt duy nhất được phép ở
  nhánh ngang là cây semantics có thêm vùng cuộn
  của cột phải."
- Mới: "Ở nhánh ngang, thứ tự đọc giữ nguyên tranh →
  tên → truyện → Time nhưng cơ chế cuộn tách theo
  khoản (3); vùng chạm, nhãn, callback và thứ tự đọc
  semantics (tranh → tên → truyện → Time → nút)
  không đổi ở cả hai nhánh. **Cụm nút là khác biệt
  vị trí duy nhất được phép cộng thêm ở nhánh
  ngang:** ở nhánh cột đơn, cụm nút giữ nguyên là
  dải ghim đáy toàn bề ngang, ngoài vùng cuộn (luật
  S4-05, không đổi một byte); ở nhánh ngang, cùng
  cụm nút đó — cùng hai widget, cùng thứ tự Play
  again → Back to themes, cùng callback — **ghim ở
  đáy cột phải** theo khoản (3) của erratum-2, không
  còn dải toàn bề ngang. Cây semantics ở nhánh ngang
  vì vậy khác nhánh cột đơn ở đúng hai điểm: vùng
  cuộn của cột phải, và cụm nút nằm trong cây con
  của cột phải (thứ tự tài liệu nút vẫn sau truyện,
  như dump §6.2 phiên 14/12/2026 đã ghi: [Completed]
  → [Back] → [story] → [Play again] → [Back to
  themes])."

(2) **Điều kiện kích hoạt: KHÔNG ĐỔI.** Predicate
`completionUsesTwoColumns(Size screenSize)` của
khoản (2) erratum trên giữ nguyên từng ký tự — chữ
ký, ngưỡng, và bảng chân trị đã khóa ở UI31-T1-18
không đụng. Hai khóa `completion-landscape-row` /
`completion-landscape-text-scroll` giữ nguyên tên
và vị trí. Erratum-2 chỉ đổi **bố cục bên trong**
nhánh ngang và **định nghĩa regionHeight** mà công
thức hộp đọc.

(3) **Bố cục nhánh ngang mới (sửa khoản (3) của
erratum trên, Cũ → Mới từng gạch).**
- Cũ (gạch đầu): "trong vùng cuộn (cùng padding
  hiện tại: 24 dp hai bên, 24 trên, 16 dưới), một
  `Row`".
  Mới: "trong vùng nội dung (cùng padding hiện tại:
  24 dp hai bên, 24 trên, 16 dưới), một `Row`. **Vùng
  nội dung ở nhánh ngang là toàn bộ chiều cao dưới
  AppBar** — vì cụm nút không còn nằm dưới vùng
  (khoản (1)), `regionHeight` trong công thức hộp
  của nhánh ngang là chiều cao của vùng `Expanded`
  thân màn, tại bề mặt chuẩn 856×384 = 384 − 56 =
  **328 dp** (luật cũ: 192 dp, sau khi trừ
  tiếp 136 dp của dải nút). Định nghĩa này là phần
  Cũ → Mới cốt lõi của erratum-2: công thức hộp
  không đổi một ký tự, số đầu vào của nó đổi vì
  chrome đã dọn."
- Cũ (gạch cột trái): "`boxHeight = max(0,
  regionHeight − 40)`, `boxWidth = max(0,
  (regionWidth − 48) × 0.5)`".
  Mới: giữ nguyên công thức, đọc với regionHeight
  mới của gạch trên: tại 856×384, hộp = **404×288**
  (erratum trên: 404×152). Tranh vẽ `BoxFit.contain`
  trong hộp như §2.1 gốc; rect render thật suy theo
  §2.2 như mọi nhánh. Kích thước hộp lấy từ hàm
  thuần `completionLandscapeBoxSize` (UI31-T1-24,
  §4.5): widget ngang **phải** gọi hàm này để lấy
  kích thước hộp.
- Cũ (gạch cột phải): "**Cột phải = phần còn lại**
  (`Expanded`): tên → truyện → Time trong
  `SingleChildScrollView` **riêng của cột phải**,
  cuộn độc lập với cột trái; cột trái không cuộn."
  Mới: "**Cột phải = phần còn lại** (`Expanded`), là
  một cột dọc hai tầng: **tầng trên** là tên →
  truyện → Time trong `SingleChildScrollView`
  **riêng của cột phải** (khóa
  `completion-landscape-text-scroll` giữ nguyên),
  là con `Expanded` của cột nên nhận toàn bộ chiều
  cao còn lại sau tầng dưới (được phép co tới 0 dp),
  cuộn độc lập với cột trái và với tầng dưới; **tầng
  dưới là cụm nút** (Play again, khoảng 8 dp, Back
  to themes — đúng cây widget của dải ghim đáy hiện
  tại, gồm cả thứ tự và callback; không mang theo
  đệm 8/24 của dải toàn bề ngang), ghim ở **đáy cột
  phải**: cạnh dưới của Back to themes trùng cạnh
  dưới của vùng nội dung sau padding dưới 16 dp
  (±1 dp) — khi có ảnh, cạnh này trùng cạnh dưới
  hộp tranh. Cụm nút **không nằm trong** vùng cuộn
  của cột phải, nên cuộn truyện không kéo nút đi.
  Cụm nút cũng **không nằm trong lớp `Listener` bỏ
  qua nghi thức**; đây là bất biến của luật nút hiện
  tại: chạm nút là hành vi của nút, không kèm bỏ qua
  nghi thức. Hộp tranh và tầng trên (tên → truyện →
  Time) vẫn nằm trong `Listener`, nên chạm vào đó
  vẫn bỏ qua nghi thức như hiện hành. Cụm nút luôn
  hiện trọn trong cột và không phát sinh lỗi tràn ở
  đúng ba tổ hợp: 856×384 với textScale 1,0; 856×384
  với textScale 2,0; 800×220 với textScale 1,0. Khi
  tầng trên còn ít chỗ thì nó cuộn, còn cụm nút giữ
  nguyên kích thước. Chiều cao tầng cuộn = chiều cao
  cột − chiều cao cụm nút. Số này không phải số
  contract (chiều cao nút theo theme) và được khóa
  hình thức bằng golden UI31-T1-19 mới. Cột trái
  không cuộn. Cột phải rộng bằng phần còn lại sau
  hộp và khoảng giữa hai cột. Khoảng giữa hai cột
  giữ đúng như erratum-1 khoản (3): **không phải số
  contract**, và không test nào được assert giá trị
  tuyệt đối của khoảng này hay của bề rộng cột
  phải."
- Cũ (gạch cụm nút): "**Cụm nút ghim đáy:** giữ
  nguyên toàn bề ngang, ngoài vùng cuộn — không
  đụng luật nút ghim đáy đã khóa của S4-05."
  Mới: "**Cụm nút:** ở nhánh ngang, theo gạch cột
  phải ở trên (ghim đáy cột phải, ngoài vùng cuộn
  của cột phải). Luật nút ghim đáy của S4-05 giữ
  nguyên ở nhánh cột đơn và giữ nguyên về nội dung
  ở cả hai nhánh: hai nút luôn hiện, luôn bấm được,
  nhãn và callback không đổi. S4-05 không có luật
  nào ghim *vị trí toàn bề ngang* cho nhánh ngang —
  vị trí đó là hệ quả của cây thân cột đơn, không
  phải luật riêng; erratum-2 ghi rõ điểm này theo
  bản thảo đã qua cổng."
- **Số kỳ vọng mới (bề mặt 856×384, regionHeight
  328):** hộp = **404×288**; tranh tỉ lệ 1.3158
  (1600×1216, `landscapes_1_02`) render contain ≈
  **379×288** (288 × 1600/1216 = 378,9; biên chiều
  cao chạm trước) — hộp chiếm 47,2% bề ngang màn,
  render chiếm 44,3% bề ngang và **75% chiều cao
  màn** (erratum trên: 200×152 = 23% × 40%). Tranh
  vuông 1:1 render **288×288**, tâm hộp (lệch trái
  trong hộp = (404 − 288)/2 = 58 dp). UI31-T1-17
  (sửa khóa) và UI31-T1-22/23 (ca mới) ghim các số
  này; UI31-T1-24 ghim công thức hộp.

(4) **Mộc ở nhánh ngang: KHÔNG ĐỔI cơ chế.**
§2.2/§2.4 giữ nguyên: mộc thường 36 dp / mộc vàng
masterpiece neo theo **rect render thật** bằng
oracle §0.3, chỉ khác hộp đầu vào (lớn hơn). Hình
học mộc trên rect render mới được ghim lần đầu
bằng assert số (trước đây chỉ có golden) ở
UI31-T1-22.

(5) **Nghi thức ở nhánh ngang: KHÔNG ĐỔI.** Khoản
(5) của erratum trên giữ nguyên: nghi thức chạy y
hệt nhánh cột đơn ở mọi nấc `configuredTier`
(thường 1.800 ms / trần 2.500 ms; masterpiece
2.800 ms / trần `ritual_masterpiece_max_ms`, gồm
lớp `completion-seal-glow`); lớp truyện chạy trong
tầng cuộn của cột phải; trạng thái cuối giống hệt.
UI31-T1-20 giữ nguyên không sửa một chữ và phải
xanh lại ở feat. Bất biến nút ngoài `Listener` và
rào chạm hộp tranh/tầng chữ vẫn bỏ qua nghi thức
do UI31-T1-21 khóa (§4.5).

(6) **Hộp lỗi / thiếu ảnh ở nhánh ngang.** Khoản
(6) của erratum trên áp với kích thước hộp mới
của khoản (3): `errorBuilder` giữ hộp 404×288 tại
bề mặt chuẩn; cột phải vẫn là tên → truyện → Time.
Khi `image == null`: cột trái giữ nguyên bề rộng
50% vùng nội dung nhưng không vẽ hộp tranh. Cụm
nút vẫn ghim đáy cột phải, với cạnh dưới của Back
to themes trùng cạnh dưới vùng nội dung sau
padding dưới 16 dp (±1 dp). Đây là cùng mốc với
nhánh có ảnh, không suy ra từ hộp tranh.
UI31-T1-21 khóa mốc này ở cả hai nhánh
`image != null` và `image == null`.

(7) **Hành vi dọc là ràng buộc cứng: GIỮ NGUYÊN.**
Mọi bề mặt không thỏa khoản (2) giữ bố cục, hình
học, cụm nút dải đáy toàn bề ngang, và **golden
dọc đã khóa nguyên từng byte** — Paul đã nghiệm
thu dọc. Ở nhánh cột đơn, `regionHeight` vẫn là
chiều cao vùng cuộn sau khi trừ dải nút (luật 50%
gốc không đổi). Golden dọc đổi byte ở bất kỳ PR
nào của erratum-2 là DỪNG và báo issue #2 (theo
§8). UI31-T1-01..16 không sửa một chữ.

### 2.2 Mộc thường nhỏ lại + neo theo rect render (phần gốc)

- Kích thước mộc hoàn thành: **36×36 dp** (§0.3), vòng dày 3
  giữ nguyên tỉ lệ trên đĩa 36 (PR test khóa rect bằng test
  hình học, không bằng pixel).
- Rect render thật: khi ảnh đã giải mã, tỉ lệ
  `aspect = imageWidth / imageHeight` từ ImageStream
  (§1.6). Điều kiện tiên quyết: `ResizeImage` ở hai call site
  `lib/app.dart:860,960` chỉ ghim MỘT chiều (hoặc dùng policy
  giữ tỉ lệ) để ảnh giải mã giữ đúng tỉ lệ gốc; PR feat kiểm
  call site và PR test cộng ca khẳng định aspect giải mã bằng
  aspect file nguồn ở một ảnh không vuông. Rect render = phép `BoxFit.contain` của (hộp, aspect)
  — cài bằng hàm thuần có test đơn vị (cùng khuôn
  `wordPlayUsesTwoColumns`/`jigsawLayoutFor` của các bước
  trước): đầu vào (Size hộp, double aspect) → Rect tương đối
  trong hộp. Trước khi ảnh giải mã xong (hoặc ảnh lỗi): rect
  render = toàn hộp (trạng thái tạm — mộc chỉ hiện khi có ảnh
  và chưa lỗi, theo luật `showSeal` hiện tại; khi aspect tới,
  mộc về đúng vị trí render trong cùng khung rebuild).
- **Kiểm điều kiện tiên quyết tại main `dac76aa` (khi áp
  verdict soát contract): ĐÃ THỎA.** Cả hai call site truyền
  đúng một chiều, nguyên văn: `lib/app.dart:869–872` —
  `ResizeImage(AssetImage('content/${asset.playPath}'), width: 1080)`
  và `lib/app.dart:968–971` — cùng biểu thức `width: 1080`;
  không truyền `height`, không truyền `policy` ở cả hai nơi.
  Chỉ ghim một chiều nên ảnh giải mã giữ tỉ lệ gốc bất kể
  policy mặc định — điều kiện tiên quyết đã thỏa tại
  `dac76aa`, PR feat không phải sửa call site; PR test chỉ
  cộng ca khẳng định aspect như trên.
- Vị trí mộc: góc dưới-phải của **rect render**, inset 8 dp
  từ mỗi cạnh của rect render (thay `Positioned(right: 10,
  bottom: 10)` theo hộp). Monogram "PF" đổi kiểu chữ sang
  `titleMedium` `TextScaler.noScaling` — trùng `_TileSeal`
  36×36, một kích thước một kiểu chữ mộc duy nhất. Mọi thứ khác của mộc giữ nguyên:
  Key `completion-seal`, `ExcludeSemantics`, đĩa `disc`,
  vòng `tertiaryFox`, bóng không blur, lớp
  opacity/scale của nghi thức.

### 2.3 Nhận diện masterpiece trước khi chơi (Masterpiece 1)

- Bề mặt: **puzzle select** (bề mặt duy nhất có tile puzzle;
  §0.7 cho Shelf). Giữ nguyên toàn bộ hình thức SA-MP-3 —
  pill "Masterpiece" trên-trái, viền 2 px mọi trạng thái,
  hậu tố semantics, vị trí, kích thước chữ 12 dp w600, padding
  8×4, bo 999 — chỉ đổi màu và cộng viền pill: viền tile 2 px
  từ `colorScheme.primary` sang `masterpieceGold`; pill đổi
  thành **nền `disc` + viền `masterpieceGold` 1,5 px + chữ
  `ink`**, thay cho chữ `onPrimary` trên nền primary. Lý do:
  theo luật UI-1 §4, `masterpieceGold` là màu đồ họa/UI,
  không làm nền chữ nhỏ (§0.4); cặp `ink`/`disc` được PR test
  ghim contrast `contrast_body` ở cả hai bộ token.
- Tile thường: **không đổi một byte hình thức** (khung `edge`
  1 px khi chưa solved, không pill, mộc thường khi solved).
- Mode select: không đổi (SA-MP-4 là hành vi khóa lưới).

### 2.4 Mộc vàng trên tile + màn hoàn thành (Masterpiece 2)

- Theo phương án §0.4 được duyệt (mặc định (a) khi Paul duyệt
  §0): biến thể vàng của cùng ngôn ngữ mộc —
  - **Trên tile** (thay `_TileSeal` cho tile masterpiece
    solved): đĩa `disc` 36×36, **vòng kép** vàng (vòng ngoài
    dày 2 + vòng trong dày 1, cùng `masterpieceGold`, cách
    nhau 2 dp giấy), monogram "PF" màu `masterpieceGold`.
    Vị trí giữ nguyên góc trên-phải; ngày hoàn thành dưới
    tiêu đề giữ nguyên (UI-4 §2.3).
  - **Trên màn hoàn thành:** `_CompletionSeal` của
    masterpiece dùng cùng biến thể vàng (vòng kép tỉ lệ theo
    đĩa 36: vòng ngoài 3, khe giấy 2 dp, vòng trong 1,5).
    Widget ngoài cùng giữ `ValueKey('completion-seal')` (mọi
    test hiện có tìm mộc vẫn trúng); con trực tiếp của nó mang
    `ValueKey('completion-seal-masterpiece')` chỉ ở biến thể
    vàng. Tương tự trên tile: mộc vàng mang
    `ValueKey('tile-seal-masterpiece')`, `_TileSeal` thường
    không mang Key này — test phân biệt hai biến thể bằng Key,
    không đọc pixel.
- Quan hệ: **thay thế, không chồng** — một tile/màn chỉ mang
  một mộc: vàng nếu `PuzzleAsset.masterpiece`, thường nếu
  không. Mộc vàng là vĩnh viễn theo cùng nghĩa UI-4: nó suy
  từ (cờ masterpiece × solved) mỗi lần dựng, không lưu thêm
  trạng thái nào (không migration, không cột mới).
- Phân biệt không chỉ bằng màu (luật UI-1 §4): vòng kép là
  dấu hình học; pill + viền tile là hai tín hiệu cộng thêm.
- Nhánh theo lời duyệt §0: nếu lời duyệt mang hậu tố "mộc vàng
  (b)", trang trí vàng là vành nguyệt quế vẽ bằng `CustomPainter`
  nằm trong hộp layout 36×36; trước khi viết test, PR test ghim
  thành số: số lá mỗi nhánh, góc quét mỗi nhánh (độ), bán kính
  trong/ngoài của vành (dp), độ dày nét (px) — và dùng các số
  này làm khẳng định của test hình học/golden. Nếu không có
  hậu tố, trang trí vàng là vòng trong thứ hai (vòng kép) bằng
  hai `BoxDecoration` lồng nhau, không `CustomPaint`, không asset.

### 2.5 Nghi thức masterpiece (Masterpiece 3)

- `CompletionScreen` cộng tham số tùy chọn
  `isMasterpiece` (mặc định `false`) — cùng tiền lệ
  `bestSeconds` (UI-3 §2.1): cộng tham số tùy chọn không phá
  5 file test khóa đang dựng màn này. Hai call site
  `lib/app.dart:860,960` truyền `isMasterpiece:
  asset.masterpiece`.
- Khi `isMasterpiece == false`: nghi thức **y nguyên** UI-3
  (controller 1.800 ms, `configuredTier = crossFade`, trần
  2.500 ms).
- Khi `isMasterpiece == true`: controller riêng tổng
  **2.800 ms** theo §0.5 (ép phẳng 600 → mộc vàng 600 →
  truyện 700 → trang trí vàng sáng lên 600 → lắng 300), trần
  `ritual_masterpiece_max_ms = 3000` (thresholds, §0.5).
  Lớp "sáng lên" = scale **trang trí vàng** (§0.4: vòng kép ở
  (a), vành nguyệt quế ở (b)) 1,0 → 1,10 → 1,0, opacity đĩa
  giữ nguyên; chỉ `Transform`/`Opacity` bọc ngoài, cấm filter
  như UI-3 §2.3. Masterpiece dùng chung
  `configuredTier` (hiện `crossFade`) và chung điểm tiêm
  `debugRitualTierOverride`; lớp "sáng lên" có mặt ở
  `pageTurn` và `crossFade`, **bị bỏ ở `sealOnly`** (ở
  `sealOnly` trang trí vàng hiện tĩnh ở scale 1,0 cùng lúc mộc
  vàng đóng).
  Ba nấc hạ cấp áp song
  song: nấc chỉ đổi đường đi; **trạng thái cuối của
  masterpiece giống hệt ở ba nấc** (mộc vàng đứng yên, hộp
  §2.1, truyện/Time đủ). Hạ nấc theo **luật hạ nấc chung
  §0.5** (một `configuredTier` cho cả hai loại bức; hạ do bất
  kỳ cổng nào trượt; đo lại cả hai cổng sau mỗi lần hạ; dừng
  và trình Paul nếu `sealOnly` vẫn trượt). Ở `sealOnly`, lớp
  "sáng lên" của trang trí vàng bị bỏ (trang trí vàng tĩnh ở
  scale 1,0).
- Bất biến UI-3 áp nguyên cho cả hai loại: chạm bỏ qua,
  reduced-motion/TalkBack → trạng thái cuối từ khung đầu,
  `Completed` + `Play again` có từ khung đầu, không sự kiện
  analytics mới, `markSolved` trước push giữ nguyên.

### 2.6 Token vàng

- `PaperFoxTokens` cộng trường `masterpieceGold` (trường 21)
  vào constructor + `copyWith` + `lerp` + cả hai bộ hằng;
  giá trị theo §0.4 được duyệt, ghim ở PR test bằng assert
  giá trị + contrast (gold với `disc` và với `surface` của
  chính bộ ≥ `contrast_ui` 3.0; gold không được dùng làm màu
  chữ — luật chính là assert chạy thật UI31-T1-08(c) +
  pill-chữ-`ink` ở UI31-T1-05; cổng grep §7 là lớp phụ, mẫu
  ghim ở §7 là `TextStyle\(.*masterpieceGold` trong hai thư
  mục bị chạm, theo đúng cách cổng UI-1 gác `tertiaryFox`
  là màu đồ họa).
- Ngoài trường này: không token mới, không đổi giá trị token
  nào đã khóa.

## §3 — Phạm vi / không phạm vi

**Trong phạm vi:** `lib/features/completion/completion_screen.dart`
(hộp, mộc, nghi thức), `lib/features/puzzle_select/puzzle_select_screen.dart`
(viền/pill vàng, mộc tile vàng), `lib/theme/paper_fox_tokens.dart`
(trường vàng), `lib/app.dart` (hai dòng truyền cờ), thresholds
(khóa trần masterpiece ở PR test), test + golden theo §4/§4.3,
nhánh cổng UI-3.1, PERF-05 (§6.2).

**Ngoài phạm vi:**
- Shelf/chọn theme (không cộng dấu masterpiece — §0.7); thẻ
  Continue; mode select (kể cả SA-MP-4); màn chơi jigsaw/words.
- Đổi dữ liệu/manifest/validator (cờ masterpiece đã đủ —
  §1.3); migration DB; analytics; RevenueCat.
- Âm thanh/haptic (SOUND-1, bước riêng); RAMP-1; Daily/
  Mystery/v1.1; publish/build phát hành.
- **Nợ test nhánh từ chối của `_creationYearField`** (chuỗi
  rỗng/bool/double — ghi nhận ở verdict gói chốt WORDS-2):
  **không thuộc bước này**, giữ nguyên vị trí hàng đợi riêng.
- Sửa `harness/ux_rubric.md`; sửa thresholds ngoài khóa
  `ritual_masterpiece_max_ms`.

## §4 — Test viết trước (tiền tố UI31-)

### 4.1 File mới

- `test/features/completion/completion_layout_test.dart` —
  UI31-T1-01..04 (hộp + mộc thường).
- `test/features/puzzle_select/masterpiece_gold_test.dart` —
  UI31-T1-05..07 (tile vàng trước/sau chơi).
- `test/features/completion/completion_masterpiece_test.dart` —
  UI31-T1-08..14 (nghi thức + mộc vàng màn hoàn thành; T1-12
  và T1-13 dựng cả puzzle select trong cùng file này vì ca
  phủ hai màn — mỗi ID vẫn chỉ ở đúng một file). (Tên file
  và phân bổ ID chốt ở đây; PR test không tự đổi.)
- Cộng có kiểm soát vào hai file token test đã khóa:
  UI31-T1-15 (Sáng) trong `paper_fox_tokens_test.dart`,
  UI31-T1-16 (Tối) trong `paper_fox_tokens_dark_test.dart`.
- `integration_test/perf_masterpiece_test.dart` — PERF-05
  (§6.2), thuộc PR test như PERF-04 của UI-3 (giữ
  `reportKey: 'timeline'`, không sửa driver đã khóa).

Mọi ca đặt bề mặt/DPR/textScale phải `addTearDown` trả lại
(lệ WORDS-1/LAND-1 §4). **Mỗi ca ghi mutant nó phải bắt**
(§5 tóm thành bảng; ca không nêu mutant là ca chưa đạt để
nộp soát — lệ UI-4 §4).

### 4.2 Danh sách ca

- **UI31-T1-01 — Hộp = 50% vùng cuộn:** dựng màn hoàn thành
  (bức thường, có ảnh) ở 390×844 và 834×1112: rect khối tranh
  có chiều cao = 0,5 × chiều cao vùng cuộn khả dụng (dung sai
  ±1 dp), bề ngang = bề ngang nội dung; thứ tự tranh → tên →
  truyện → Time giữ nguyên. *Mutant:* giữ 240 dp → đỏ ở cả
  hai bề mặt; tính theo chiều cao toàn màn (gồm AppBar/nút)
  → đỏ ở ít nhất một bề mặt.
- **UI31-T1-02 — Mộc neo theo rect render:** hai fixture ảnh
  tỉ lệ khác nhau (ngang rộng 2:1 và dọc 1:2, ảnh test sinh
  tại chỗ như khuôn UI3): ở trạng thái cuối, rect mộc nằm
  trọn trong rect tranh render thật, cách cạnh phải và cạnh
  dưới của rect render đúng 8 dp (±1), và **không** trùng vị
  trí neo theo hộp ở ca letterbox. Kích thước mộc = 36×36.
  *Mutant:* neo theo hộp → đỏ ở ca letterbox; giữ 56 dp → đỏ.
- **UI31-T1-03 — Thiếu ảnh / ảnh lỗi:** không mộc; hộp lỗi
  giữ đúng chiều cao §2.1; bố cục tên → truyện → Time không
  lỗi ở 320×568. *Mutant:* hộp lỗi quay về 240 → đỏ.
- **UI31-T1-04 — Bức thường không hồi quy nghi thức:** bức
  thường settle trong `ritual_max_ms` (đọc từ thresholds như
  UI3-T1-07), trạng thái cuối có mộc thường (Key
  `completion-seal`, không có Key masterpiece), ba nấc cho
  cùng trạng thái cuối như UI3-T1-12. *Mutant:* bức thường
  mà chạy controller masterpiece 2.800 ms → đỏ ở pump trần.
- **UI31-T1-05 — Nhận diện tile trước khi chơi:** puzzle
  select với fixture có masterpiece chưa solved: viền tile
  có màu đúng token `masterpieceGold` của theme đang dựng
  (đọc qua cây widget — BorderSide của Card), pill
  "Masterpiece" có mặt với chữ `ink` trên nền `disc` + viền
  vàng; nhãn semantics đúng dạng đã khóa (hậu tố
  "`, masterpiece`" đúng vị trí). *Mutant:* giữ primary → đỏ;
  bỏ hậu tố → đỏ.
- **UI31-T1-06 — Tile thường không đổi:** tile thường chưa
  solved: khung `edge` 1 px, không pill, không viền vàng;
  tile thường solved: mộc thường (vòng đơn, "PF"
  `tertiaryFox`), ngày hiện như UI-4. *Mutant:* áp vàng cho
  mọi tile → đỏ.
- **UI31-T1-07 — Mộc vàng sau hoàn thành (tile):** masterpiece
  solved → tile mang biến thể vàng (widget mộc có vòng kép —
  assert cấu trúc hai vòng, không đọc pixel), ngày hoàn
  thành vẫn hiện; masterpiece chưa solved → không mộc nào;
  masterpiece vừa locked vừa solved → ổ khóa thắng, không mộc
  vàng (phụ lục UI-4). *Mutant:* solved mà vẫn mộc thường →
  đỏ; chưa solved mà có mộc vàng → đỏ; locked+solved hiện
  mộc vàng → đỏ.
- **UI31-T1-08 — Nghi thức masterpiece trong trần riêng:**
  dựng `CompletionScreen(isMasterpiece: true)` ở nấc mặc
  định: (a) tại mốc pump = 50% thời lượng nghi thức của nấc
  đang dựng, cây widget dưới mộc có lớp vòng sáng (Key
  vòng sáng có mặt; số lớp Transform/Opacity trên mộc nhiều
  hơn đúng số lớp của mộc thường ở cùng mốc — số cụ thể đã
  ghim: số lớp của mộc masterpiece bằng số lớp của mộc
  thường CỘNG ĐÚNG 1 (hiệu = 1, không hơn không kém), và
  lớp cộng thêm duy nhất đó là lớp vòng sáng mang Key
  `completion-seal-glow` (xem "Glow layer key" dưới đây);
  (b) pump `ritual_masterpiece_max_ms` (đọc từ
  thresholds) → trạng thái cuối, sau đó không còn frame hẹn
  (như UI3-T1-07); mộc ở trạng thái cuối là biến thể vàng
  (Key masterpiece); (c) ở trạng thái cuối, mọi `RichText`
  trên màn (duyệt toàn bộ span) không có màu bằng
  `masterpieceGold` của theme đang dựng (luật §2.6).
  *Mutant:* nghi thức masterpiece kéo dài 3.200 ms → đỏ ở
  (b) (còn frame hẹn sau pump trần); masterpiece chạy nghi
  thức thường không vòng sáng → đỏ ở (a); tên/chữ trên màn
  hoàn thành tô `masterpieceGold` → đỏ ở (c).
  **Glow layer key (pinned by UI-3.1 test PR #137, binding on feat).**
  - The masterpiece glow layer MUST carry `Key('completion-seal-glow')`.
  - When `isMasterpiece == true`: at the 50% pump mark of UI31-T1-08(a), exactly one widget with that key exists, as a descendant of the seal (`Key('completion-seal')`).
  - When `isMasterpiece == false`: at every pump mark of UI31-T1-08 (a) and (b), zero widgets with that key exist.
  - Layer count means the number of Transform/Opacity widgets under the seal, counted as in UI31-T1-08(a) at the same pump mark. The masterpiece seal's layer count equals the normal seal's layer count + 1; the extra layer lies within the keyed glow subtree and nothing else. Any change to the key name or the +1 difference requires a contract amendment, not only a test edit.
- **UI31-T1-09 — Ba nấc masterpiece cùng đích:** tiêm ba nấc
  qua `debugRitualTierOverride` với `isMasterpiece: true`:
  mỗi nấc settle được và trạng thái cuối giống hệt nhau
  (thứ tự dọc, cây semantics, mộc vàng ở trạng thái cuối) —
  khuôn UI3-T1-12. *Mutant:* một nấc cho trạng thái cuối
  khác (thiếu mộc vàng) → đỏ.
- **UI31-T1-10 — Reduced motion / TalkBack:** `disableAnimations`
  và `accessibleNavigation` với masterpiece → trạng thái
  cuối từ khung đầu, mộc vàng có mặt, nút bấm được (khuôn
  UI3-T1-05/06). *Mutant:* vẫn chạy controller → đỏ.
- **UI31-T1-11 — Golden hoàn thành masterpiece:** hai golden
  mới `completion_masterpiece.png` (Sáng) +
  `completion_masterpiece_dark.png` (Tối) ở trạng thái cuối,
  khuôn chụp UI3-T1-11 (390×844, dpr 1,0, font thật,
  `pumpAndSettle` sau `shot(...)`). *Mutant (ở feat):* trạng
  thái cuối masterpiece vẽ mộc thường → golden đỏ.
- **UI31-T1-12 — Chữ 200% ở 320 dp:** màn hoàn thành (thường
  + masterpiece) và puzzle select có tile masterpiece: không
  overflow, nút/tile vẫn chạm được (khuôn UI3-T1-08/09,
  UI4-T1-08); cộng assert hình học: rect chữ "Masterpiece"
  nằm trọn trong rect pill, và nút cuối màn hoàn thành cuộn
  tới được (`scrollUntilVisible` rồi tap). *Mutant:* màn hoàn
  thành bỏ cuộn (Column thường) → đỏ do overflow; pill bọc
  chiều cao cố định → đỏ ở assert rect chữ trong pill.
- **UI31-T1-13 — Hai theme cùng hình học:** cây semantics +
  layout (rect hộp, rect mộc, rect tile masterpiece) Sáng =
  Tối trừ màu token (khuôn UI2-T2-09/UI4-T1-07). *Mutant:*
  một rect chỉ có ở một theme → đỏ.
- **UI31-T1-14 — Đường words cũng là masterpiece:** dựng màn
  hoàn thành với cờ masterpiece qua cùng constructor (điểm
  tiêm là widget, hai call site đọc cùng cờ — ca này ghim
  hành vi widget; nối dây app.dart do ca flow hiện có +
  grep ở cổng §7 gác). *Mutant:* chỉ đường jigsaw truyền cờ
  → cổng §7 đỏ (grep hai call site).
- **UI31-T1-15/16 — Token vàng ghim giá trị + contrast:**
  Sáng `masterpieceGold == 0xFFA97A0F`, Tối `== 0xFFE3B341`
  (hoặc giá trị Paul duyệt ở §0.4 nếu khác — PR test ghim
  đúng giá trị đã duyệt); tỉ lệ gold/disc và gold/surface
  của chính bộ ≥ 3,0 tính bằng cùng hàm contrast các ca
  UI1-T1 đang dùng. *Mutant:* dùng lại `0xFFB8860B` ở Sáng
  → đỏ ở assert contrast (2,99 < 3,0).

**Danh sách đỏ kỳ vọng ở PR test:** toàn bộ UI31-T1 đỏ vì
hành vi chưa có (hộp vẫn 240, chưa token vàng, chưa biến thể
mộc, chưa nghi thức masterpiece); cộng các ca khóa ở §4.3
đỏ đúng danh sách đó. Suite cũ ngoài danh sách phải xanh
nguyên — đỏ ngoài danh sách là DỪNG và báo issue #2.

### 4.3 Sửa khóa có kiểm soát + golden (phạm vi ghim)

Đúng các mục sau, không hơn; mọi sửa nằm trong cùng chồng,
khóa lại hash, Paul duyệt PR test:

1. `completion_ritual_test.dart`: chỉ các assert bị §2.1/§2.2
   làm lệch (kích thước/neo mộc, bình luận + ca "240dp box"
   ở T1-02, golden T1-11) — PR test liệt kê từng assert sửa
   kèm dòng; assert không liên quan giữ nguyên byte.
2. `ui2_dark_goldens_test.dart`: không sửa mã; golden
   `completion_dark.png` + `puzzle_select_masterpiece_dark.png`
   tạo lại ở PR feat rồi tree-sync vào nhánh test như lệ.
3. `masterpiece_card_test.dart`: không sửa mã (audit §1.5:
   ca này ghim pill/viền/nhãn + golden, không ghim mã màu);
   nếu ở PR test ca này đỏ ngoài golden thì DỪNG và báo
   issue #2 — golden `puzzle_select_masterpiece.png` tạo lại.
4. `completion_screen_test.dart` / `completion_story_test.dart`:
   chỉ ca ghim hộp lỗi 240 nếu có (PR test grep `240` và
   liệt kê trước khi sửa).
5. Hai file token test: cộng UI31-T1-15/16 (§4.2), không sửa
   assert cũ.
6. `harness/thresholds.yaml`: cộng
   `ritual_masterpiece_max_ms: 3000` kèm chú thích dẫn lời
   duyệt §0.5 (chỉ khi Paul duyệt đúng số này; số khác thì
   ghi số đã duyệt).
7. Golden tạo lại/mới (toàn bộ danh sách): `completion_light.png`,
   `completion_dark.png`, `puzzle_select_masterpiece.png`,
   `puzzle_select_masterpiece_dark.png` (tạo lại);
   `completion_masterpiece.png`, `completion_masterpiece_dark.png`
   (mới, UI31-T1-11). Sinh bằng `--update-goldens` chạy **cả
   file test** trên checkout nhánh feat (bài học LAND-1),
   PNG qua tree-sync PC, hash đọc ngược đối chiếu.
8. `harness/tests.lock`: cộng file test mới + golden mới +
   `integration_test/perf_masterpiece_test.dart`; cập nhật
   hash các mục ở trên. Không xóa mục nào khác.

### 4.4 Erratum 14/12/2026 — ca ngang bổ sung (chỉ cộng, không sửa khóa)

- File mới: `test/features/completion/completion_landscape_test.dart`
  — UI31-T1-17..20. (Tên file và phân bổ ID chốt ở đây;
  PR test không tự đổi — lệ §4.1.) Mọi ca đặt bề mặt/DPR/
  textScale phải `addTearDown` trả lại (lệ §4.1). Mỗi ca
  ghi mutant nó phải bắt (§5 cộng hàng tương ứng).
- **UI31-T1-17 — Hình học ngang 856×384:** dựng màn hoàn
  thành (bức thường, ảnh fixture tỉ lệ 1600×1216 =
  1.3158 như `landscapes_1_02` trong REPORT — ảnh test
  sinh tại chỗ như khuôn UI3): nhánh hai cột kích hoạt;
  rect hộp = 404×152 (±1 dp); rect render = 200×152
  (±1 dp, biên chiều cao chạm trước); rect mộc = oracle
  §0.3 áp trên rect render ngang (mộc nằm trọn trong
  rect render, cách cạnh phải và cạnh dưới đúng 8 dp);
  dòng đầu của truyện nằm trọn trong khung nhìn của cột
  phải **không cần cuộn**: với vị trí cuộn của
  `Key('completion-landscape-text-scroll')` bằng 0, top
  của truyện ≥ top vùng cuộn và top của truyện +
  (fontSize × height của TextStyle truyện thật) ≤ đáy
  vùng cuộn; cột phải cuộn độc lập: maxScrollExtent của
  cột phải > 0 với truyện fixture ~760 ký tự, và sau
  `tester.drag` cột phải lên 100 dp thì rect hộp tranh
  không đổi (±0,5 dp). *Mutant:* giữ cột đơn ở ngang →
  đỏ (render còn ~126×96, truyện ngoài khung); boxWidth
  không trừ padding (ra 428) → đỏ; boxHeight theo 50%
  vùng cuộn (ra 96) → đỏ; cột trái nằm chung một
  `SingleChildScrollView` với cột phải → đỏ (hộp dịch
  khi kéo).
- **UI31-T1-18 — Biên ngưỡng 480 (hàm thuần + widget):**
  800×479 → hai cột; 800×480 → cột đơn và hộp đúng luật
  50% của vùng cuộn; 1180×834 → cột đơn, hộp đúng luật
  50%; 400×479 (rộng < cao, cao < 480) → cột đơn;
  800×220 → hai cột, `tester.takeException()` là null,
  rect hộp cao đúng 0.
  *Mutant:* bỏ vế `height < 480` → đỏ ở 800×480 và
  1180×834; bỏ vế `width > height` → đỏ ở 400×479;
  ngưỡng `<= 480` → đỏ ở 800×480; bỏ sàn `max(0, …)`
  → đỏ ở 800×220.
- **UI31-T1-19 — Golden ngang:** hai golden mới ở
  856×384, trạng thái cuối, khuôn chụp UI31-T1-11 (dpr
  1,0, font thật, `pumpAndSettle` sau `shot(...)`):
  `completion_landscape.png` (Sáng, bức thường) và
  `completion_masterpiece_landscape.png` (Sáng,
  masterpiece — mộc vàng + vòng kép trong hộp ngang).
  Golden masterpiece ngang là **chốt có**, không để
  "cân nhắc": biến thể vàng kết thúc trong hộp ngang
  mới là bề mặt chưa golden nào phủ, và golden thường
  không bắt được hồi quy vàng ở nhánh ngang (REPORT §4
  mục 3 nêu điểm này; erratum chốt theo đó). *Mutant
  (ở feat):* masterpiece ngang vẽ mộc thường → golden
  đỏ; hộp ngang theo luật cũ → cả hai golden đỏ.
- **UI31-T1-20 — Nghi thức ở ngang:** ở 856×384, bức
  thường settle trong `ritual_max_ms` và masterpiece
  settle trong `ritual_masterpiece_max_ms` (đọc từ
  thresholds như UI31-T1-04/08), trạng thái cuối giống
  hệt nhánh cột đơn (mộc đúng biến thể, truyện opacity
  1, không còn frame hẹn sau pump trần); masterpiece
  cộng nấc `sealOnly` qua `debugRitualTierOverride`
  (nấc bỏ lớp glow — nấc nhạy nhất với cây layout mới).
  *Mutant:* ở ngang bỏ nghi thức (trạng thái cuối từ
  khung đầu khi không reduced-motion) → đỏ; lớp truyện
  không chạy trong cột phải (opacity kẹt < 1 ở trạng
  thái cuối) → đỏ.
- **Sửa khóa: KHÔNG ca nào.** Golden dọc đã khóa
  (`completion_light.png`, `completion_dark.png`,
  `completion_masterpiece.png`,
  `completion_masterpiece_dark.png` và mọi golden khác
  ngoài hai golden ngang mới ở trên) giữ **nguyên
  byte** — không tạo lại, không tree-sync đè (§2.1
  khoản (7) của erratum).
- **tests.lock + cổng §7:** cộng file test mới + hai
  golden ngang vào `harness/tests.lock`, không xóa mục
  nào; PR feat của erratum mở rộng nhánh
  `check_e_step.sh UI-3.1` cộng đúng các assert: mỗi ID
  UI31-T1-17..20 có mặt đúng một lần trong đúng file
  §4.4 này; hai golden ngang tồn tại và có mục trong
  tests.lock — không nới hay đổi assert cũ nào.
- **Danh sách đỏ kỳ vọng ở PR test của erratum:**
  UI31-T1-17..20 đỏ (nhánh ngang chưa có); toàn bộ ca
  đã khóa xanh nguyên và golden dọc giữ byte. Đỏ ngoài
  danh sách là DỪNG và báo issue #2 (lệ §4.2).

### 4.5 Erratum-2 14/12/2026 — ca ngang sửa khóa + ca mới (tranh to hơn)

File bị đụng: `test/features/completion/completion_landscape_test.dart`
(T1-17, T1-18 sửa khóa; T1-21..23 cộng mới) + file
mới riêng `test/ui/completion_landscape_box_size_test.dart`
(T1-24) + `harness/tests.lock` cho đúng các dòng
đổi. **Diện sửa-khóa-có-kiểm-soát chốt ở đây: đúng
hai ca sửa (T1-17, T1-18) + bốn ca cộng mới
(T1-21..24) trong diện này + hai golden ngang khóa
lại.** Ngoài diện này là DỪNG và báo issue #2. Mọi
ca đặt bề mặt/DPR/textScale phải `addTearDown` trả
lại (lệ §4.1); mỗi ca ghi mutant nó phải bắt (§5
cộng hàng tương ứng).

**A. Assert đã khóa BỊ ẢNH HƯỞNG — phải sửa theo
diện trên**

- **UI31-T1-17 (hình học ngang 856×384) — SỬA các
  số sau, giữ nguyên mọi assert còn lại của ca:**
  - `box.height closeTo(152, 1)` → `closeTo(288, 1)`.
    (box.width 404 giữ nguyên — công thức bề ngang
    không đổi, regionWidth không đổi.)
  - Render kỳ vọng: `render.width closeTo(200, 1)` →
    `closeTo(379, 1)` (378,9 tính từ oracle
    `_containRect`); `render.height closeTo(152, 1)`
    → `closeTo(288, 1)`.
  - Các assert mộc (oracle §0.3 suy từ rect render)
    và assert dòng đầu truyện trong khung cột phải,
    assert cuộn độc lập sau `drag`: **không đổi một
    chữ** — chúng suy từ rect/hộp nên tự chạy theo
    số mới; feat phải xanh mà không nới. (Viewport
    tầng cuộn của cột phải cao hơn trước — 288 trừ
    cụm nút — nên assert dòng đầu càng thỏa;
    `maxScrollExtent > 0` với truyện ~1.530 ký tự
    vẫn thỏa ở bề ngang cột phải.)
  - Comment đầu ca liệt kê mutant: cập nhật số trong
    ngoặc (152 → 96 thành 288 → 152 theo luật
    erratum trên; xem bảng mutant §5) — sửa comment
    là một phần của diện sửa khóa này, ghi rõ trong
    thân PR test.
- **UI31-T1-18 (biên ngưỡng 480) — SỬA đúng một
  assert:**
  - Bảng chân trị hàm thuần (7 bề mặt) và assert
    hiện diện nhánh ở 5 bề mặt: **không đổi**
    (§2.1 erratum-2 khoản (2)).
  - Assert ở 800×480 và 1180×834 (cột đơn, hộp =
    50% vùng cuộn, vùng đo động từ chính
    `SingleChildScrollView`): **không đổi** — ở cột
    đơn dải nút vẫn trừ khỏi vùng như cũ.
  - Assert ở 800×220: `box.height closeTo(0, 0.5)` →
    **`closeTo(124, 1)`** (regionHeight mới =
    220 − 56 = 164; 164 − 40 = 124; sàn `max(0, …)`
    không còn chạm ở bề mặt này). `takeException()
    isNull` giữ nguyên; việc ghim không-tràn ở bề
    mặt này theo đúng tổ hợp của khoản (3) erratum-2
    do gạch không-tràn của UI31-T1-21 gánh (§4.5-C).
  - Hệ quả mutant: mutant "bỏ sàn `max(0, …)`"
    **không còn chết ở 800×220** (164 − 40 > 0 nên
    bỏ sàn không đổi kết quả). Mutant này chuyển
    sang UI31-T1-24 (hàm thuần, mục C) theo phán
    quyết cổng. Hướng cộng bề mặt widget cực trị
    800×90 vào ca này bị cổng loại: ở 800×90, thân
    màn chỉ cao 34 dp và cột phải cao 0 dp, cụm nút
    ~104 dp sẽ tràn với *cả* code đúng, nên
    `takeException()` không thể null và không phân
    biệt được mutant.
- **UI31-T1-19 (golden ngang) — KHÓA LẠI cả hai
  golden:** `completion_landscape.png` và
  `completion_masterpiece_landscape.png` đổi byte
  theo bố cục mới (tranh 288 cao, cụm nút trong cột
  phải). Sinh lại theo **lệ môi trường golden** đã
  ghim ở MUSE_STEPS (sinh ở môi trường mà toàn bộ
  golden đã khóa đang xanh — VM worktree của phòng,
  khớp CI; PC Paul chỉ đẩy nhị phân qua git,
  worktree `core.autocrlf=false`/`core.eol=lf`;
  sau đẩy, `verify_tests_lock` trên blob remote
  phải OK). Golden dọc và mọi golden khác: nguyên
  byte, không tạo lại, không tree-sync đè. Assert
  của ca không đổi một chữ. Khóa lại ngay trong PR
  test theo diện này, sau khi proto-feat chứng minh
  số đo của T1-17/22/23 (đúng tiền lệ phân xử
  golden của erratum trên).

**B. Assert đã khóa KHÔNG ảnh hưởng — giữ nguyên,
cấm sửa**

- **UI31-T1-20** (nghi thức ở ngang): không assert
  nào đọc số hình học hay vị trí nút; giữ nguyên
  từng chữ, feat phải xanh nguyên.
- **UI31-T1-01..16** và toàn bộ golden dọc: giữ
  nguyên (§2.1 erratum-2 khoản (7)).
- Các assert cổng trong `tool/check_e_step.sh`
  nhánh UI-3.1 đã khóa cho T1-17..20: giữ nguyên;
  PR feat của erratum-2 chỉ **cộng** assert hiện
  diện cho T1-21..23 (mỗi ID đúng một lần, trong
  đúng file §4.5 này) và cho T1-24 (đúng một lần,
  trong file riêng của nó) + một assert grep:
  `lib/features/completion/completion_screen.dart`
  chứa chuỗi `completionLandscapeBoxSize(` ít nhất
  2 lần (khai báo + lời gọi từ nhánh ngang) + các
  dòng băm mới trong tests.lock (hai file test, hai
  golden) —
  không nới hay đổi assert cũ (đúng khuôn §4.4 của
  erratum trên).

**C. Ca mới (ID chốt ở đây — PR test không tự đổi)**

- **UI31-T1-21 — Cụm nút ở đáy cột phải (856×384):**
  - Cả hai nút là hậu duệ của
    `completion-landscape-row` và **không** là hậu
    duệ của `completion-landscape-text-scroll`.
  - **Quan hệ hai cột (không số tuyệt đối).** Ở
    856×384, textScale 1,0, `image != null`: assert
    cạnh trái cột phải **lớn hơn hẳn** cạnh phải hộp
    tranh (hai cột không chồng nhau và có khoảng hở
    > 0). Assert cạnh phải cột phải ≤ bề rộng màn.
    Không assert giá trị khoảng hở hay bề rộng cột
    phải, vì theo erratum-1 khoản (3) hai đại lượng
    này không phải số contract.
  - Cạnh dưới của Back to themes trùng cạnh dưới
    của vùng nội dung sau padding dưới 16 dp
    (±1 dp) — khóa ở cả hai nhánh `image != null`
    và `image == null` (§2.1 erratum-2 khoản (6));
    Play again ở trên Back to themes, khoảng cách
    dương.
  - Kéo cột chữ 100 dp: rect hai nút và rect hộp
    tranh không đổi (±0,5 dp).
  - **Chạm nút không bỏ qua nghi thức (có đối
    chứng).** Ở 856×384, textScale 1,0,
    `image != null`, ngay sau khi màn hoàn thành
    hiện ra và nghi thức đang chạy:
    1. Ca nút: tap Play again (callback stub đếm lần
       gọi), rồi `pump(const Duration(milliseconds: 16))`.
       Assert callback được gọi đúng 1 lần **và** giá
       trị animation của nghi thức (đọc từ
       `AnimationController`/widget chuyển cảnh mà
       `_skip()` đẩy tới cuối) **< 1,0**. Chỉ assert
       "còn frame được lên lịch" thì không đạt, vì
       ink splash của nút cũng tạo frame. Tên khóa
       hoặc widget dùng để đọc giá trị không xác
       minh được từ gói; feat ghi rõ trong PR test.
    2. Lặp ca 1 với Back to themes.
    3. Ca đối chứng (rào): dựng lại màn, tap vào
       giữa hộp tranh, rồi `pump(16 ms)`. Assert
       cùng giá trị animation **= 1,0** (đã bỏ qua).
    4. Ca đối chứng (rào): dựng lại màn, tap vào
       tầng chữ (khóa
       `completion-landscape-text-scroll`), rồi
       `pump(16 ms)`. Assert **= 1,0**.
    5. Lặp ca 3 và 4 khi `image == null`: bỏ ca 3
       (không có hộp tranh), giữ ca 4.

    Ca 3 và ca 4 bắt mutant thu hẹp `Listener` khỏi
    hộp tranh hoặc tầng chữ. Ca 1 và ca 2 bắt mutant
    đặt cụm nút vào trong `Listener`. Nếu ca 3 hoặc
    4 không đạt 1,0 trên code đúng thì cách đọc giá
    trị animation sai, và test bị coi là hỏng, không
    được nới.
  - **Không tràn, nút hiện trọn.** Với từng tổ hợp
    (856×384, textScale 1,0), (856×384, textScale
    2,0), (800×220, textScale 1,0), cả
    `image != null` lẫn `image == null`: sau
    `pumpAndSettle`, assert `tester.takeException()`
    là `null`. Assert rect của Play again và Back
    to themes nằm trọn trong rect cột phải. Assert
    cạnh dưới Back to themes = cạnh dưới vùng nội
    dung sau padding dưới 16 dp (±1 dp). Assert rect
    cụm nút không giao rect của tầng chữ.
  - *Mutant:* cụm nút vẫn là dải toàn bề ngang dưới
    vùng (cây erratum trên) → đỏ; nút nằm trong
    vùng cuộn cột phải → đỏ ở assert hậu duệ +
    assert rect sau kéo; nút nằm trong lớp
    `Listener` → đỏ ở ca 1–2 của gạch chạm nút; thu
    hẹp `Listener` khỏi hộp tranh hoặc tầng chữ →
    đỏ ở ca đối chứng 3–4.
- **UI31-T1-22 — Hình học masterpiece ở ngang
  (856×384):** fixture 1600×1216, `isMasterpiece`:
  hộp = 404×288 (±1 dp); render ≈ 379×288 (±1 dp);
  rect mộc vàng (`completion-seal-masterpiece`) =
  oracle §0.3 áp trên rect render mới (36×36,
  inset 8 dp từ cạnh phải/dưới của rect render,
  ±0,5 dp); mộc thường vắng mặt. (Đây là assert số
  đầu tiên cho mộc vàng ở ngang — trước đây chỉ
  golden T1-19 phủ.)
  *Mutant:* hộp theo luật erratum trên (cao 152) →
  đỏ; masterpiece ngang vẽ mộc thường → đỏ.
- **UI31-T1-23 — Tranh vuông ở ngang (856×384):**
  fixture 1:1: hộp = 404×288 (±1 dp); render =
  288×288 (±1 dp), tâm hộp
  theo chiều ngang (lệch trái trong hộp = 58 ± 1
  dp), cạnh dưới render = cạnh dưới hộp. Ghim tuyên
  bố "gần nửa màn hình" cho tranh vuông — dạng
  tranh mà render theo luật erratum trên chỉ đạt
  152×152.
  Bảng mutant của ca (mỗi dòng phải có ít nhất một
  assert riêng làm đỏ mutant đó; dòng 1 và dòng 3
  dùng chung assert cao = 288, nhưng là hai mutant
  khác nhau nên được giữ cả hai):

  | Mutant | Assert bắt |
  |---|---|
  | Hộp theo luật cũ (cao 152) | cao hộp = 288 (±1 dp) |
  | Tranh căn trái trong hộp thay vì căn giữa | lệch trái của tranh vuông trong hộp = (404 − 288)/2 = 58 (±1 dp) |
  | Hộp không trừ padding dọc 40 (cao 328) | cao hộp = 288 (±1 dp) |
  | Render tranh vuông không giữ tỉ lệ 1:1 (kéo giãn lấp hộp 404×288) | rộng render = 288 (±1 dp) — fixture của ca là 1:1; số 378,9 của tranh 1600×1216 do T1-17/T1-22 ghim |
- **UI31-T1-24 — hàm thuần
  `completionLandscapeBoxSize`** (file test riêng
  `test/ui/completion_landscape_box_size_test.dart`;
  không import vào file chứa T1-17..20, để lỗi biên
  dịch trên main chỉ làm đỏ file này).
  Hợp đồng hàm: `Size completionLandscapeBoxSize(Size body)`.
  Đầu vào `body` là phần thân màn sau AppBar, đã trừ
  padding ngang. Hàm trả về rộng = `body.width × 0,5`
  và cao = `max(0, body.height − 40)`. Widget ngang
  **phải** gọi hàm này để lấy kích thước hộp. Test
  widget (T1-17/22/23) chỉ khóa số, không phân biệt
  được widget gọi hàm hay tự tính lại; việc gọi do
  assert grep trong `tool/check_e_step.sh` khóa
  (§4.5-B).
  Bảng chân trị (±0,01):

  | `body` | Kỳ vọng |
  |---|---|
  | 808 × 328 (màn 856×384) | 404 × 288 |
  | 752 × 164 (màn 800×220) | 376 × 124 |
  | 752 × 34 (màn 800×90) | 376 × 0 |
  | 752 × 40 | 376 × 0 |

  Mutant phải đỏ: bỏ sàn `max(0, …)` (dòng 3 ra
  −6); nhân 0,5 sai; trừ hằng khác 40. Trên main,
  file này đỏ do thiếu hàm (lỗi biên dịch); ghi
  T1-24 vào danh sách đỏ với đúng lý do đó.

**Danh sách đỏ kỳ vọng ở PR test của erratum-2:**

- T1-17 (số mới), T1-18 (assert 800×220), T1-21,
  T1-22, T1-23 — đỏ.
- **UI31-T1-19** — đỏ trên main **vì** PR test đã
  khóa lại golden ngang theo bố cục mới (cột phải
  hai tầng, nút ghim đáy cột phải), trong khi code
  main vẫn vẽ bố cục cũ (dải nút ghim đáy toàn bề
  ngang), nên ảnh lệch golden. Nếu golden chưa được
  khóa lại thì T1-19 sẽ xanh trên main. Khi đó PR
  test bị coi là thiếu và không được merge.
- T1-24 — đỏ trên main do thiếu hàm (lỗi biên dịch).

T1-20 và mọi ca đã khóa khác xanh nguyên; golden
dọc giữ byte. Đỏ ngoài danh sách là DỪNG và báo
issue #2 (lệ §4.2).

## §5 — Mutant bắt buộc (tóm tắt theo ca)

| Ca | Mutant phải bắt (đặt ở feat, ca phải đỏ) |
|---|---|
| UI31-T1-01 | Giữ hộp 240 dp; hoặc tính 50% theo toàn màn thay vì vùng cuộn |
| UI31-T1-02 | Neo mộc theo hộp thay vì rect render; giữ mộc 56 dp |
| UI31-T1-03 | Hộp lỗi quay về `SizedBox(height: 240)` |
| UI31-T1-04 | Bức thường chạy controller masterpiece 2.800 ms |
| UI31-T1-05 | Viền/pill masterpiece giữ `colorScheme.primary`; bỏ hậu tố semantics |
| UI31-T1-06 | Áp vàng cho mọi tile |
| UI31-T1-07 | Masterpiece solved vẫn mộc thường; chưa solved đã có mộc vàng; locked+solved hiện mộc vàng |
| UI31-T1-08 | Nghi thức masterpiece 3.200 ms (vượt trần); masterpiece chạy nghi thức thường không vòng sáng; chữ trên màn hoàn thành tô `masterpieceGold` |
| UI31-T1-09 | Một nấc masterpiece cho trạng thái cuối khác (thiếu mộc vàng) |
| UI31-T1-10 | Masterpiece vẫn chạy controller khi reduced-motion/TalkBack |
| UI31-T1-11 | Feat dựng trạng thái cuối masterpiece bằng mộc thường (một vòng, không vàng) → golden lệch byte |
| UI31-T1-12 | Màn hoàn thành bỏ cuộn; pill masterpiece chiều cao cố định |
| UI31-T1-13 | Rect/hình học chỉ đúng ở một theme |
| UI31-T1-14 | Một call site ở app.dart truyền hằng `false`/bỏ đọc `.masterpiece` (cổng grep §7 bắt) |
| UI31-T1-15/16 | Giá trị vàng trượt contrast (`0xFFB8860B` ở Sáng) hoặc sai hex đã duyệt |

Ngoài bảng: mutant **suy masterpiece từ vị trí 24** thay vì
đọc `PuzzleAsset.masterpiece` — PR test cộng một fixture
asset có cờ `false` ở vị trí 24 và một asset có cờ `true`
không ở vị trí 24 vào UI31-T1-05/08 (vị trí trong fixture là
do fixture dựng, không theo manifest thật): hành vi phải
theo cờ, không theo vị trí. Mutant này bắt ở cả hai ca.

**Erratum 14/12/2026 — mutant cho ca ngang (§4.4):**

| Ca | Mutant phải bắt (đặt ở feat, ca phải đỏ) |
|---|---|
| UI31-T1-17 | Giữ cột đơn ở ngang; boxWidth không trừ padding 48 (ra 428); boxHeight theo 50% vùng cuộn (ra 96); cột trái cuộn chung với cột phải |
| UI31-T1-18 | Bỏ vế `height < 480`; bỏ vế `width > height`; ngưỡng `<= 480`; bỏ sàn `max(0, …)` của boxHeight |
| UI31-T1-19 | Masterpiece ngang vẽ mộc thường; hộp ngang theo luật cũ (cả hai golden lệch byte) |
| UI31-T1-20 | Ở ngang bỏ nghi thức; lớp truyện không chạy trong cột phải |

**Erratum-2 14/12/2026 — mutant cho ca ngang sửa/mới (§4.5):**

| Ca | Mutant phải bắt (đặt ở feat, ca phải đỏ) |
|---|---|
| UI31-T1-17 (sửa) | Giữ cột đơn ở ngang; boxWidth không trừ padding 48 (ra 428); boxHeight theo luật erratum trên — vùng trừ dải nút (ra 152); cột trái cuộn chung với cột phải |
| UI31-T1-18 (sửa) | Bỏ vế `height < 480`; bỏ vế `width > height`; ngưỡng `<= 480`; bỏ sàn `max(0, …)` — bề mặt bắt chuyển sang UI31-T1-24 |
| UI31-T1-19 (khóa lại) | Masterpiece ngang vẽ mộc thường; hộp ngang theo luật erratum trên (cả hai golden lệch byte) |
| UI31-T1-21 (mới) | Cụm nút là dải toàn bề ngang dưới vùng; nút trong vùng cuộn cột phải; nút trong lớp `Listener` bỏ qua nghi thức; `Listener` thu hẹp khỏi hộp tranh hoặc tầng chữ |
| UI31-T1-22 (mới) | Hộp theo luật erratum trên (cao 152); masterpiece ngang vẽ mộc thường |
| UI31-T1-23 (mới) | Hộp theo luật cũ (cao 152); tranh căn trái trong hộp thay vì căn giữa; hộp không trừ padding dọc 40 (cao 328); render tranh vuông không giữ tỉ lệ 1:1 — kéo giãn lấp hộp (bảng đầy đủ ở §4.5-C) |
| UI31-T1-24 (mới) | Bỏ sàn `max(0, …)` (dòng 752×34 ra −6); nhân 0,5 sai; trừ hằng khác 40 |

## §6 — Cổng máy thật

### 6.1 Giả lập (sau merge, khuôn UI-4 §6.1/LAND-1 §6)

- 5 AVD như các lượt trước (paperfox_api30, paperfox_test,
  điện thoại nhỏ 360×800, Tab A11, Tab S12 Ultra); APK
  profile + `--dart-define=GAME_SEED=42` build từ main chứa
  UI-3.1 (chỉ phục vụ cổng, ghi rõ); Maestro theo nhãn
  semantics + `adb screencap`, cả hai hướng.
- **Chuẩn PASS:**
  - Hoàn thành một bức thường (seed có puzzle miễn phí):
    hộp tranh chiếm ~50% vùng cuộn (đo trên screencap bằng
    dump bounds), mộc nhỏ ở góc dưới-phải của tranh render,
    cuộn xuống đọc được tên/truyện/Time, hai nút bấm được.
  - Hoàn thành một masterpiece (đường fake-store như lệ
    §6 của WORDS-2 vì masterpiece nằm ngoài puzzle miễn
    phí): nghi thức vàng chạy, mộc vàng ở trạng thái cuối;
    về puzzle select: tile mang mộc vàng + ngày; tile
    masterpiece chưa solved có viền vàng + pill ở cả hai
    theme.
  - Các màn còn lại không hồi quy so với hồ sơ LAND-1/UI-4.

### 6.2 Máy thật A23 — PERF-05 + nghiệm thu (cổng phát hành)

- **PERF-05 (hiệu năng nghi thức masterpiece)** — file mới
  `integration_test/perf_masterpiece_test.dart` (PR test;
  giữ `reportKey: 'timeline'`, dùng driver đã khóa
  `test_driver/perf_driver.dart` như PERF-04 — reportKey
  khác sẽ không sinh `timeline_summary.json`). Nội dung:
  giải 3×3 của một masterpiece (đường vào masterpiece — cấp
  quyền qua fake-store hoặc cơ chế tiêm sẵn có — PR test ghi
  rõ và không sửa `lib/`), rồi **chỉ** bọc trong
  `traceAction` đoạn từ lúc màn hoàn thành mount tới trạng
  thái cuối (cùng cửa sổ trace với PERF-04, không gồm khung
  gameplay), profile mode. **Luật cổng = phương án A của
  PERF-04** (§0.5):
  cổng tính ở renderer mặc định (Impeller bật) bằng **trung
  vị của 5 lượt** đo xác nhận — trung vị tính riêng cho
  build p90 và rasterizer p90, mỗi trung vị ≤
  `perf_04_p90_ms` (16 ms); 5 lượt mới, cùng commit, cùng
  phiên, lấy 5 lượt hợp lệ đầu tiên; ≥ 1 lượt Impeller tắt
  đo + ghi số + phân pha, không chặn; nghỉ ≥ 3 phút giữa
  mọi lượt; ghi nhiệt độ pin từng lượt; mỗi lượt một file
  summary riêng (đổi tên sau từng lượt như PERF-04). Lệnh
  theo khuôn PERF-04: `flutter drive --profile
  --enable-impeller --driver=test_driver/perf_driver.dart
  --target=integration_test/perf_masterpiece_test.dart`
  (và bản `--no-enable-impeller`), giữ đúng bộ cờ của lệnh
  PERF-04 đã ghi hồ sơ trên A23 (kể cả có/không `--no-dds`).
  Số AVD chỉ indicative; chỉ số A23 mới có hiệu lực cổng và
  mới là căn cứ hạ nấc (§2.5). Vì masterpiece và bức thường
  dùng chung `configuredTier`: PERF-05 hoặc PERF-04 đo lại
  trượt → hạ một nấc chung, rồi đo lại **cả hai** ở nấc mới
  theo cùng luật; cổng chỉ đạt khi cả hai đạt ở cùng một nấc.
- **Thủ tục nấc:** ghi `configuredTier` đang đo ở đầu mỗi lượt.
  Khi PERF-04 hoặc PERF-05 trượt: hạ một nấc, rồi chạy lại cả
  PERF-04 và PERF-05 (mỗi cổng 5 lượt Impeller bật + ≥ 1 lượt
  Impeller tắt, nghỉ ≥ 3 phút giữa lượt, ghi nhiệt độ pin).
  Bảng kết quả có một hàng cho mỗi (nấc × cổng), cột "cổng kéo
  nấc". Nếu ở `sealOnly` vẫn trượt: dừng, không hạ thêm nấc,
  không nới ngưỡng PERF-04/PERF-05, không tắt hiệu ứng ngoài
  phạm vi nấc. Ghi hàng `sealOnly` vào bảng với kết quả trượt,
  đánh dấu cổng trượt ở cột "cổng kéo nấc" và đính kèm số liệu
  thô của từng lượt. Báo Paul kèm bảng đầy đủ và nêu giả
  thuyết nguyên nhân. Paul quyết định bước tiếp; người thực
  thi không tự mở bước sửa.
- **Đo lại PERF-04 cho bức thường (theo đề xuất §0.5):**
  vì hộp tranh §2.1 lớn hơn đổi tải raster của nghi thức
  thường, PERF-04 chạy lại trên máy chuẩn ở `configuredTier`
  hiện hành với hộp mới, theo đúng luật phương án A (trung vị
  5 lượt, mỗi trung vị build/rasterizer p90 ≤
  `perf_04_p90_ms`); trượt → hạ một nấc theo luật UI-3 §2.3,
  không nới trần. Số AVD trước đó chỉ indicative.
- **Nghiệm thu của Paul trên A23** (cổng phát hành, không
  chặn merge): hoàn thành một bức thường + một masterpiece
  ở cả hai theme — tranh đủ to để ngắm, mộc không che tranh,
  nghi thức vàng "đủ ấn tượng" theo mắt Paul; TalkBack thủ
  công: nhãn tile masterpiece + màn hoàn thành đọc đúng
  (rubric §5.3). Nhận xét của Paul là chốt cuối cho phần
  nhìn (như lệ UI-3).
- **Nghiệm thu ngang trên A23 (bổ sung theo erratum
  14/12/2026; cổng phát hành, không chặn merge như lệ
  nghiệm thu Paul ở trên):** hoàn thành một bức thường
  + một masterpiece ở **chiều ngang** trên A23 thật —
  tranh render đủ to để ngắm (không còn thumbnail
  ~126×96 của lỗi đã bắt), truyện hiện ngay trong cột
  phải và cuộn đọc được, mộc thường/vàng nằm đúng góc
  dưới-phải của rect render, cụm nút ghim đáy bấm
  được. Đây chính là cách Paul bắt được lỗi này khi
  nghiệm thu UI-3.1 (14/12/2026); nhận xét của Paul là
  chốt cuối cho phần nhìn ở ngang. **Cổng PERF không
  đổi:** PERF-04/PERF-05 giữ nguyên luật, bề mặt đo
  (dọc) và kết quả ĐẠT của phiên 14/12/2026 — nhánh
  ngang dùng cùng controller và các lớp nghi thức,
  chỉ đổi cây layout của vùng cuộn, không thêm bề mặt
  vẽ nặng hơn, nên erratum này không mở lại cổng §6.2,
  không đo lại và không kích hoạt hạ nấc.
- **Nghiệm thu ngang trên A23 — bổ sung lần hai theo
  erratum-2 14/12/2026 (cộng vào mục nghiệm thu
  ngang ở trên, không thay kết quả đã ghi của
  erratum trên):** sau khi feat erratum-2 merge,
  nghiệm thu lại trên A23 thật ở chiều ngang — một
  bức thường + một masterpiece (cả hai đường
  jigsaw/words như lệ): tranh render đạt khổ mới
  (phong cảnh ≈ 379×288 trên màn 856×384 — không
  còn khổ 200×152 của erratum trên), truyện hiện
  trong tầng cuộn cột phải và cuộn đọc được, cụm
  nút ở đáy cột phải bấm được cả hai nút, mộc
  thường/vàng đúng góc dưới-phải của rect render.
  Nhận xét của Paul là chốt cuối cho phần nhìn ở
  ngang (như lệ). Bề rộng tablet vẫn là audit code
  theo predicate §2.1 erratum-2 khoản (2) — không
  render thật thì nói rõ là audit. **Cổng PERF
  không mở lại:** PERF-04/PERF-05 giữ nguyên luật,
  bề mặt đo (dọc) và kết quả ĐẠT của phiên
  14/12/2026; erratum-2 không đổi controller hay
  các lớp nghi thức — nhưng diện tích raster ở
  ngang tăng (hộp cao 152 → 288; render ngang ≈
  109k dp², vượt vùng tranh dọc mà PERF đã đo) nên
  cổng cộng một lượt spot-check theo gạch dưới đây
  (phán quyết cổng về điểm mở (d) của bản thảo
  erratum-2).
- **Spot-check PERF ngang (cộng thêm, không mở lại
  cổng).** Trên máy A23, build profile, xoay ngang,
  vào màn hoàn thành với tranh 1600×1216 (render ≈
  379×288 dp, ≈ 109k dp², lớn hơn vùng tranh dọc mà
  PERF đã đo). Ghi số frame build và raster trong
  suốt nghi thức theo đúng cách đo và ngưỡng PERF
  hiện hành của bước dọc. Ngưỡng cụ thể không xác
  minh được từ gói; dùng nguyên ngưỡng đã ghi trong
  PERF. Dán số vào PR. Nếu đạt ngưỡng thì xong,
  không cần lượt soát lại. Nếu vượt ngưỡng thì dừng
  merge và báo Paul; không tự hạ chất lượng ảnh hay
  cắt nghi thức.

Phân loại theo §0.5(6): phiên §6.2 ngày 13/12/2026 (main
`75b8d07f`) KHÔNG HỢP LỆ DO MÔI TRƯỜNG — không có khối
đối chứng cùng phiên; mã đối chứng `742d8612` chạy cùng
ngày trên cùng máy trượt (trung vị rasterizer 63,164 ms
so với 14,954 ms ngày 11/12). Số đo giữ nguyên trong hồ
sơ; việc hạ nấc crossFade → sealOnly trong phiên không
có hiệu lực; `configuredTier` = crossFade; cổng phát
hành UI-3.1 chưa đạt.

Kết quả phiên cổng chính thức theo §0.5(6): phiên
§6.2 ngày 14/12/2026 (main `64006a26`, A23) HỢP LỆ —
khối đối chứng đầu phiên đạt (trung vị build 14,579 ms,
rasterizer 11,784 ms) và khối đối chứng cuối phiên đạt
(trung vị build 13,850 ms, rasterizer 13,082 ms), cả
hai trên mã đối chứng `742d8612` theo phương án A.
PERF-05 đạt ở `crossFade` (trung vị build 10,108 ms,
rasterizer 9,689 ms); PERF-04 đo lại đạt ở `crossFade`
(trung vị build 13,514 ms, rasterizer 12,342 ms).
Không kích hoạt hạ nấc; `configuredTier` khóa =
crossFade (đúng giá trị main đang mang, không đổi
code). Cổng phát hành §6.2 của UI-3.1 ĐẠT. Hồ sơ:
`ui31-gatesession-2026-12-14/` (báo cáo
GATE-SESSION-REPORT.md kèm 22 summary + drive log).

## §7 — Phạm vi file theo PR + nhánh cổng UI-3.1

Paul là code owner duy nhất; lời duyệt tính cho đúng head
lúc đăng (lệ đứng yên).

| PR | Đường chạm chính | Paul duyệt gì |
|---|---|---|
| Contract | `harness/contracts/UI-3.1.md` (file này) | §0.1–§0.8 theo lời duyệt thống nhất §0 |
| Test | 3 file test mới §4.1 + `integration_test/perf_masterpiece_test.dart`; cộng có kiểm soát vào 2 file token test (UI31-T1-15/16); sửa khóa §4.3 (completion_ritual_test, completion_screen/story nếu có, thresholds.yaml khóa trần); golden §4.3 qua tree-sync PC; `harness/tests.lock` | Danh sách đỏ kỳ vọng §4.2 + phạm vi sửa khóa §4.3 + giá trị vàng đã ghim |
| Feat | `lib/features/completion/completion_screen.dart` (hộp §2.1, mộc §2.2/§2.4, nghi thức §2.5, hàm thuần rect render — đặt trong cùng file hoặc file riêng cùng thư mục), `lib/features/puzzle_select/puzzle_select_screen.dart` (viền/pill §2.3, mộc tile vàng §2.4), `lib/theme/paper_fox_tokens.dart` (trường `masterpieceGold`), `lib/app.dart` (hai dòng `isMasterpiece:` ở :860/:960); `tool/check_e_step.sh` nhánh UI-3.1 (dưới đây) + `tool/evaluate.sh` một dòng, `harness/MUSE_STEPS.md`, `harness/progress.md` | Nội dung feat đúng contract; một dòng ci.yml UI-3.1 áp qua web UI (phòng gửi file hoàn chỉnh + link edit đúng nhánh, kiểm thụt lề + tiền tố `bash tool/` theo bài học WORDS-2) |

Không PR nào của bước này sửa `.github/CODEOWNERS`,
`harness/ux_rubric.md`, `content/`, `config/`, DAO/DB,
`lib/engine/**`, `.maestro/`, `integration_test/perf_test.dart`,
`integration_test/perf_ritual_test.dart`,
`test_driver/perf_driver.dart`.

**Nhánh `check_e_step.sh UI-3.1`** (feat cài đúng định nghĩa
này, không tự nới — cùng khuôn nhánh UI-3/UI-4):

- File phải tồn tại: `lib/features/completion/completion_screen.dart`,
  `lib/features/puzzle_select/puzzle_select_screen.dart`,
  `lib/theme/paper_fox_tokens.dart`, 3 file test mới §4.1,
  `integration_test/perf_masterpiece_test.dart`, và mọi
  golden nêu tên ở §4.3.
- Không test bị skip trong 3 file test mới và
  `perf_masterpiece_test.dart` (grep `skip:`/`@Skip(`/`markTestSkipped(`
  như lệ).
- Mọi ID `UI31-T1-01`..`UI31-T1-14` có mặt đúng một lần
  trong đúng file §4.1 của chúng; `UI31-T1-15`/`UI31-T1-16`
  đúng một lần trong đúng file token test của chúng;
  `PERF-05` có mặt trong `perf_masterpiece_test.dart`.
- Cả hai call site `CompletionScreen(` trong `lib/app.dart`
  truyền cờ đọc từ asset: grep
  `isMasterpiece: *[A-Za-z_][A-Za-z0-9_.?!]*\.masterpiece\b`
  đếm = 2, và grep `isMasterpiece: *(true|false)\b` trong
  `lib/` đếm = 0.
- Cấm `Color(0x`/`Colors.` trong `lib/features/` (cổng UI-1);
  cấm `BackdropFilter|ImageFilter|MaskFilter.blur|ShaderMask|FragmentShader`
  trong `lib/features/completion/` (C4 của UI-3 giữ nguyên).
- `masterpieceGold` xuất hiện trong `lib/theme/paper_fox_tokens.dart`;
  trong `lib/features/completion/` + `lib/features/puzzle_select/`
  không có dòng nào khớp `TextStyle\(.*masterpieceGold` (grep
  phụ). Luật §2.6 được gác chính bởi assert chạy thật
  UI31-T1-08(c) và pill-chữ-`ink` ở UI31-T1-05; cổng không
  nới sang cấm dùng vàng làm vòng/viền, và PR feat không đổi
  mẫu grep này.
- `harness/tests.lock` có mục cho 3 file test mới,
  `perf_masterpiece_test.dart` và mọi golden §4.3.
- `harness/thresholds.yaml` có khóa
  `ritual_masterpiece_max_ms` (grep).
- Xanh thì in đúng `check_e_step: OK for UI-3.1`.

**Erratum-2 14/12/2026 — phạm vi file cộng:**

- PR contract (erratum-2): chỉ file này (cộng
  erratum-2) + `harness/progress.md`.
- PR test: `test/features/completion/completion_landscape_test.dart`
  (diện §4.5) + file mới
  `test/ui/completion_landscape_box_size_test.dart`
  (UI31-T1-24) + hai golden ngang khóa lại +
  `harness/tests.lock` (đúng các dòng: hai file
  test, hai golden) + `harness/progress.md`. Không
  dòng ci.yml mới (nhánh cổng UI-3.1 đã có trên
  main).
- PR feat: `lib/features/completion/completion_screen.dart`
  (chỉ nhánh ngang + điều kiện dựng dải nút theo
  nhánh + hàm thuần `completionLandscapeBoxSize`)
  + `tool/check_e_step.sh` (cộng assert hiện diện
  T1-21..24 và assert grep lời gọi
  `completionLandscapeBoxSize` theo §4.5-B)
  + `harness/MUSE_STEPS.md`
  + `harness/progress.md` + bộ test/lock/golden
  mang nguyên văn từ PR test. Diff `test/` +
  tests.lock giữa PR test và PR feat phải RỖNG
  (lệ §8).

## §8 — Điều kiện merge / xong bước

Theo luồng merge của dự án tại thời điểm chạy chồng (Claude
merge, hoặc ủy quyền tạm khi còn hiệu lực — ba khóa: Opus OK
trên đúng head, Paul duyệt code owner trên đúng head, CI
5/5 trên head đó):

- CI 5/5 trên PR feat và trên main sau merge;
  `check_e_step.sh UI-3.1` OK; `verify_tests_lock` OK.
- **Diff `test/` + `tests.lock` giữa nhánh test và nhánh
  feat rỗng** (lệ chồng UI-1..UI-4/WORDS-1/LAND-1/SAVE-1) —
  trừ đúng các mục sửa khóa §4.3 đã duyệt ở PR test mà cả
  hai nhánh cùng mang.
- **Golden ngoài danh sách §4.3 đổi byte thì DỪNG và báo
  issue #2.**
- Toàn suite tại máy xanh (số ca ghi trong PR); validator
  manifest 0 error (bước này không đụng dữ liệu — chạy để
  chứng minh không hồi quy pipeline).
- Maestro các flow hiện có xanh không sửa một byte.
- Bước 9 trên main PASS; §6.1 giả lập đạt chuẩn PASS và có
  hồ sơ; §6.2 là cổng phát hành (PERF-05 trên A23 + nghiệm
  thu Paul), không chặn merge — trừ khi Paul quyết khác khi
  duyệt §0.
- Hàng đợi `harness/MUSE_STEPS.md` cập nhật: UI-3.1 xong →
  kế tiếp **RAMP-1**; mode select §0.5(b) và trần cache
  §0.5(c) của WORDS-1 giữ nguyên vị trí; SOUND-1 sau khi
  xong hết UI.

## §9 — Ghi nhận

### 9.1 Kiểm xung đột với điểm ghim của UI-4 (kiểm lại khi viết)

Đánh giá trước của phòng (queue-ui31-scope) là **không xung
đột**; kiểm lại từng điểm ghim của UI-4 tại main `dac76aa`:

1. **UI-4 §2.3 — "Masterpiece vị trí 24 là đích cuối tuyến:
   giữ nguyên pill "Masterpiece" + viền phân biệt hiện có
   (S3-04a); khi solved mang dấu mộc + ngày như mọi tile
   solved."** UI-3.1 giữ nguyên *hình thức và sự hiện diện*
   của cả ba tín hiệu (pill, viền, mộc + ngày) và chỉ đổi
   **màu** của viền/pill (primary → vàng) và **biến thể**
   của mộc khi solved (thường → vàng). §2.3 của UI-4 không
   ghim mã màu của viền/pill (màu primary đến từ code
   S3-04a, không phải chữ của UI-4), và §1.4 của UI-4 ghi
   mộc tile "dùng lại cùng ngôn ngữ UI-3 §2.4" — biến thể
   vàng của UI-3.1 là cùng ngôn ngữ đó (đĩa + vòng +
   monogram), cộng vòng kép. **Kết luận: không xung đột
   trực tiếp với chữ đã ghim của UI-4**; đây là lớp bổ sung
   của bước sau trên nền UI-4 đã merge, đúng như đánh giá ở
   queue. Hệ quả thực tế duy nhất: 2 golden tile masterpiece
   đổi byte — đã kê ở §4.3 theo cơ chế tạo lại có kiểm soát,
   không phải sửa contract UI-4.
2. **UI-4 §1.4 — nhãn semantics tile:** UI-3.1 không đổi một
   ký tự (§0.6) → không xung đột; hậu tố "`, in progress…`"
   và luật locked-thắng giữ nguyên.
3. **UI-4 §2.5 I1 (không đổi dữ liệu):** UI-3.1 không
   migration, không đổi schema/manifest → không xung đột.
4. **Phụ lục UI-4 (3 ghi nhận Paul duyệt 13/12/2026):** cả
   ba (thẻ Continue có thể cũ sau Play again; không hỏi lại
   quyền sở hữu lúc chạm Continue; tile vừa locked vừa
   solved giữ hiển thị) — UI-3.1 không đụng thẻ Continue và
   không đổi luật hiển thị locked/solved (tile locked
   masterpiece vẫn là ổ khóa thắng; mộc vàng chỉ khi solved
   và không locked theo đúng thứ tự tín hiệu hiện tại) →
   không xung đột.
5. **UI-3 §2.4 (mộc hoàn thành là điểm ghim của UI-3, được
   UI-4 §1.4 dẫn lại):** UI-3.1 sửa kích thước + neo của
   chính mộc này — đây là **mục đích gốc của bước** theo
   góp ý nghiệm thu của Paul (§0.1.2), thực hiện bằng
   contract mới của bước sau, không phải sửa lặng UI-3.

### 9.2 Nợ và việc không thuộc bước này (giữ nguyên hàng đợi)

- Nợ test nhánh từ chối của `_creationYearField` (WORDS-2):
  không thuộc UI-3.1 (§3).
- Nợ test chạm đúp thẻ Continue (UI-4) và hai khoản nợ
  SAVE-1 (khe đua chuỗi-ghi/xóa-khi-giải; test toàn trị
  `inProgressPercent`): không thuộc bước này.
- Guard §8 của SAVE-1 trong `check_e_step.sh` qua trống
  trên CI vì checkout nông (phát hiện ở WORDS-2): không
  thuộc bước này; nhánh UI-3.1 không dựa vào guard đó.
- Test nhánh từ chối của loader cho cờ `masterpiece` (có
  mặt mà không phải bool → FormatException, SA-MP-1) đã có
  từ S3-04a — UI-3.1 không mở lại.

### 9.3 Chưa có nguồn — cấm tự điền

1. **Số dp phụ của skin tile** ngoài những gì §2 ghim (bo
   góc pill vàng, độ dày vòng trong của mộc tile ngoài tỉ
   lệ đã nêu): không nguồn số — golden + test hình học khóa
   ở chồng test/feat, contract không bịa thêm.
2. **Hình học nguyệt quế** nếu Paul chọn phương án (b) ở
   §0.4: chưa có đặc tả số nào (số lá/góc/bán kính) — phải
   chốt thành số trong §0 trước PR test, không để feat tự vẽ.
3. **Sàn chiều cao hộp tranh** cho bề mặt ngang/thấp: §0.2
   đề xuất không sàn; nếu Paul muốn, số phải đến từ lời
   duyệt của Paul.
4. **Dấu masterpiece trên thẻ theme (Shelf):** §0.7 đề xuất
   không làm; một tín hiệu như vậy chưa có nguồn chốt —
   không tự cộng.
5. **Âm thanh/haptic cho nghi thức masterpiece:** thuộc
   SOUND-1, chưa có chốt cho bước này — không cài.

### 9.4 Hồ sơ lý do (5 trường, rubric §5.2(c))

- **Quyết định:** hộp tranh hoàn thành theo luật 50% vùng
  cuộn cho mọi bức; mộc thường thu còn 36 dp và neo theo
  rect tranh render thật; masterpiece thành biến thể vàng
  xuyên suốt (viền/pill tile, mộc tile, mộc + nghi thức màn
  hoàn thành) với token vàng mới và trần nghi thức riêng
  3.000 ms + cổng PERF-05.
- **Lý do:** nghiệm thu máy thật của Paul cho thấy mộc 56 dp
  trên tranh 240 dp che mất phần thưởng chính của màn (bức
  tranh), và UI-4 đã biến puzzle select thành tuyến sáng
  dần tới masterpiece ở vị trí 24 — nhưng đích của tuyến
  hiện chỉ khác tile thường bằng một pill màu xanh mực, và
  khoảnh khắc hoàn thành masterpiece không khác gì bức
  thường. Vàng + nghi thức riêng làm đích của tuyến xứng
  đáng mà không đổi mô hình album đã chốt.
- **Nguyên tắc tâm lý theo số:** **P4** (tranh + truyện là
  phần thưởng — tranh to lên, mộc lùi lại), **P6** (khớp kỳ
  vọng: "special one" phải nhìn khác hẳn từ trước khi chơi
  tới lúc hoàn thành; tín hiệu không chỉ bằng màu — vòng
  kép + pill + viền), **P1** (không điểm số/streak: nghi
  thức dài hơn là nghi lễ, không phải áp lực; trần riêng có
  cổng đo, không phá trần của bức thường), **P7** (chữ pill
  giữ cặp tương phản chuẩn; reduced-motion/TalkBack về
  trạng thái cuối như mọi nghi thức).
- **Nhịp phiên:** nhịp 4 (kết phiên trên khoảnh khắc hoàn
  thành) cho cả hai phần; phần nhận diện tile thuộc nhịp 2
  (chọn puzzle — đích tuyến phải nhìn thấy từ lúc chọn).
- **Phương án đã loại:** neo mộc theo hộp với hộp 50% (mộc
  lạc vào vùng letterbox trống — đúng lỗi Paul bắt ở UI-3
  theo dạng mới); mộc vàng chồng thêm cạnh mộc thường (hai
  tín hiệu solved trên một tile — trái luật một-tín-hiệu
  của UI-4 §2.3); chữ nhỏ trên nền vàng đặc (không đạt
  chuẩn chữ thân — §2.3); dùng `hintInner` 0xFFFFD600 làm
  vàng (hằng bàn chơi đã khóa của S2-02, sai lớp token);
  suy masterpiece từ vị trí 24 lúc chạy (vị trí là luật dữ
  liệu của validator, nguồn chạy duy nhất là cờ —
  §1.3); phá trần 2.500 ms chung cho mọi bức (Paul yêu cầu
  trần riêng cho masterpiece, bức thường giữ nguyên).

### 9.5 Sự kiện đã kiểm chứng (sự kiện → nguồn)

1. Góp ý gốc (mộc to/che tranh, tranh ~nửa màn) + quyết
   để sau UI-4 → Paul, phòng build 22:03–22:06 AEDT
   11/12/2026; hàng đợi ở `harness/MUSE_STEPS.md` (mục
   UI-4, dòng 259; mục WORDS-2, dòng 265).
2. Bộ ba Masterpiece + trần riêng + đo lại cổng riêng →
   Paul chốt 07:55 AEDT 13/12/2026 qua điều phối;
   `~/workspace/puzze-game/queue-ui31-scope.md`.
3. Hộp 240 dp + mộc 56×56 neo góc hộp + nghi thức 1.800 ms
   ba nấc → `lib/features/completion/completion_screen.dart`
   (dòng 27, 380–415, 481–526) tại main `dac76aa`; contract
   UI-3 §2.2/§2.3/§2.4.
4. Cờ masterpiece: schema `manifest.schema.json:28`;
   validator SA-MP-2/SA-CI-3 (`validate_manifest.py:60,
   386`); loader `asset_loader.dart:42–46, 167–190`; đúng
   5 bản ghi `true` tại vị trí 24 (đếm trực tiếp trên
   `content/manifest.json` tại main `dac76aa`).
5. Nhận diện tile hiện tại (pill + viền primary + hậu tố
   semantics) → S3-04a SA-MP-3; code
   `puzzle_select_screen.dart` (`_PuzzleCard`, dòng
   ~186–390) tại main `dac76aa`; mộc tile `_TileSeal`
   36×36 cùng file (dòng ~395–434); UI-4 §2.3.
6. Không có token vàng; primary Sáng/Tối không phải vàng →
   `lib/theme/paper_fox_tokens.dart` (20 trường; bộ Sáng
   `primary 0xFF2E4C54`, bộ Tối `primary 0xFFB0C29D`).
   Tỉ lệ WCAG ở §0.4 do phòng tính tại máy theo công thức
   chuẩn (ghi rõ là số tính, chốt cuối ở PR test).
7. Shelf không có tile puzzle → `lib/features/theme_select/`
   trọn thư mục tại main `dac76aa` (chỉ thẻ theme + thẻ
   Continue).
8. Test/golden đã khóa bị đụng → `harness/tests.lock` (106
   dòng; các dòng 20, 21, 22, 37, 77, 87, 99) + grep trực
   tiếp các file ở §1.5 tại main `dac76aa`.
9. Luật cổng PERF phương án A → UI-3 §0.8/§6;
   `harness/thresholds.yaml` (`perf_04_p90_ms: 16`,
   `ritual_max_ms: 2500`).
10. SOUND-1 sau khi xong hết UI → Paul chốt 13/12/2026;
    `~/workspace/puzze-game/queue-sound-1.md`.

### 9.6 Erratum 14/12/2026 — lỗi ngang của màn hoàn thành + blast radius

- **Sự kiện:** Paul nghiệm thu UI-3.1 trên A23 thật
  14/12/2026 và bắt lỗi ở chiều ngang: tranh hoàn thành
  bị ép còn ~126×96 dp (≈15% bề ngang màn), truyện
  khuất hoàn toàn dưới nếp gấp. Điều tra + số đo:
  `ui31-landscape-bug-2026-12-14/REPORT.md` (workspace
  phòng; test tái hiện bơm đúng `CompletionScreen` ở
  856×384 với ảnh tỉ lệ 1.3158 và truyện ~760 ký tự,
  đối chứng dọc 384×856).
- **Gốc rễ (theo REPORT §1):** cú siết hai tầng —
  chrome cố định (AppBar 56 + cụm nút ghim đáy 136 =
  192 dp) ăn đúng 50% chiều cao màn ngang trước khi
  vùng cuộn bắt đầu (vùng cuộn còn 192 dp); luật hộp
  §2.1 lấy tiếp 50% của 192 → hộp 96 dp; `BoxFit.contain`
  chặn theo chiều cao ép tranh 1.3158 xuống 126×96, và
  top của truyện rơi đúng tại đáy vùng cuộn (0% hiện,
  maxScrollExtent 292). Trên máy thật còn thanh trạng
  thái ~24 dp: hộp ≈ 84, render ≈ 110×84. Luật hộp
  không có sàn và không có nhánh ngang — nó suy biến
  đúng ở nơi chiều cao khan hiếm. Mộc/neo mộc, nghi
  thức và `completionRenderRect` **không** lỗi (sai
  lệch mộc so với rect render = 0,0/0,0 ở cả hai
  chiều). Test không bắt được vì toàn bộ bề mặt test
  của màn hoàn thành là dọc (390×844, 834×1112,
  320×568, 360×640, 800×1000, 800×1200) — lỗ hổng phủ
  bề mặt, không phải test sai; UI31-T1-01 vẫn đúng ở
  các bề mặt nó bơm. Ước lượng ngang ở §0.2 ("hộp ≈
  150 dp… người chơi vẫn cuộn được tới chữ") nay được
  thay bằng số đo trên; luật sửa là erratum §2.1
  khoản (1)–(7) + §4.4.
- **Blast radius (theo REPORT §2, grep toàn `lib/`):**
  công thức "phân số của chiều cao vùng chứa" chỉ tồn
  tại ở **2 nơi**: màn hoàn thành (`maxHeight * 0.5`,
  không sàn, không nhánh ngang) và word_play
  (`0.4 * body.height` — là **trần** cho khung tranh
  với vùng chữ `Expanded` bên dưới, và word_play đã có
  nhánh ngang riêng nên không rơi vào nhánh cột đơn ở
  điện thoại ngang). Lỗi **gói gọn trong
  `CompletionScreen`** — cả hai đường hoàn thành
  (jigsaw + words, thường + masterpiece) dùng chung
  màn này nên cùng hưởng erratum. Các màn còn lại an
  toàn **có chủ đích**: word play (nhánh hai cột riêng
  theo ngưỡng của nó, golden `word_play_wide`), jigsaw
  play (layout ngang của LAND-1 + golden
  `jigsaw_play_landscape`), puzzle select (lưới cuộn
  theo bề ngang), Shelf (danh sách thẻ cuộn), mode
  select / settings / store / privacy policy (cuộn
  toàn thân, không cỡ theo phân số chiều cao), word
  zoom (lấp đầy). Màn hoàn thành là màn duy nhất chưa
  từng qua cổng thiết kế ngang.

### 9.7 Erratum-2 14/12/2026 — tranh ngang to hơn (cụm nút vào đáy cột phải)

- **Sự kiện:** Paul nghiệm thu §6.2 bổ sung của
  erratum trên trên A23 thật 14/12/2026 (main
  `e5961161`; hồ sơ
  `ui31-landfix-accept-2026-12-14/RESULT.md`): nhánh
  ngang ĐẠT luật erratum trên ở cả hai mục chính
  (bức thường + masterpiece, tranh hai cột, mộc neo
  đúng rect render), nhưng tranh vẫn chưa đủ lớn
  theo mắt Paul. **Paul quyết 21:35 AEDT
  14/12/2026: ở ngang, tranh phải "to hơn nữa, gần
  bằng nửa màn hình".** Luật sửa là §2.1 erratum-2
  khoản (1)–(7) + §4.5 + hàng mutant §5 + bổ sung
  §6.2 + phạm vi §7 của erratum-2.
- **Chẩn đoán:** ở bề mặt A23 ngang 856×384, chiều
  cao bị ăn theo tầng: AppBar 56 + cụm nút ghim đáy
  toàn bề ngang 136 = 192 dp chrome → vùng nội dung
  còn 192 dp; hộp theo erratum trên = 192 − 40 =
  152 dp; tranh 1.3158 render contain = 200×152 dp
  (23% bề ngang màn, 40% chiều cao màn). Cụm nút
  ghim đáy là phần chrome duy nhất còn thu hồi
  được ở nhánh ngang — nó không cần toàn bề ngang
  vì cột phải đang trống đúng vị trí đó. Dời cụm
  nút vào đáy cột phải trả lại 136 dp cho vùng nội
  dung: regionHeight 192 → 328, hộp 404×152 →
  404×288, render 200×152 → ≈379×288 (44,3% bề
  ngang, 75% chiều cao màn).
- **Cổng thiết kế:** bản thảo erratum-2 qua cổng
  Opus (API) — verdict **CHỈNH** 9 mục C1–C9, đã
  áp toàn bộ: C1 gạch cột phải viết lại (mốc neo
  đáy nút theo vùng nội dung sau padding dưới 16
  dp; tầng chữ là con `Expanded` co tới 0; khoảng
  giữa hai cột không phải số contract); C2 tên
  biến `image == null` thống nhất + mốc neo khi
  không có ảnh; C3 assert chạm nút của T1-21 viết
  lại có đối chứng (đọc giá trị animation, không
  dựa "còn frame"); C4 cụm textScale mơ hồ thay
  bằng đúng ba tổ hợp ghim không-tràn; C5 assert
  khoảng cột của T1-21 đổi sang quan hệ không số
  tuyệt đối; C6 lý do đỏ của T1-19 sửa lại (đỏ vì
  golden đã khóa lại theo bố cục mới); C7 bảng
  mutant T1-23 viết lại (bỏ mutant trùng, cộng
  mutant căn trái + không trừ 40 + không giữ tỉ
  lệ); C8 mutant sàn chuyển sang hàm thuần
  `completionLandscapeBoxSize` + UI31-T1-24 ở file
  test riêng; C9 §6.2 cộng spot-check PERF ngang.
  Phán 4 điểm mở của bản thảo: (a) **giữ bất biến**
  nút ngoài `Listener`, cộng rào chạm hộp
  tranh/tầng chữ vẫn bỏ qua nghi thức ở T1-21;
  (b) **không luật sàn**, không biến thể nút một
  hàng (thiết kế mới, ngoài quyết định của Paul) —
  tầng chữ là `Expanded` co tới 0, ghim không-tràn
  ở đúng ba tổ hợp (856×384 textScale 1,0; 856×384
  textScale 2,0; 800×220 textScale 1,0); (c) duyệt
  mục tiêu bắt mutant sàn, **loại** hướng bề mặt
  widget 800×90 (tràn cả với code đúng nên
  `takeException()` không phân biệt được), chuyển
  sang T1-24; (d) cổng PERF **không mở lại**, cộng
  một lượt spot-check PERF ở ngang vì diện tích
  raster ngang (≈109k dp²) vượt vùng tranh dọc mà
  PERF đã đo, trên máy chuẩn cấu hình thấp. Hồ sơ
  cổng: `api-review-ui31-landfix2-gate/verdict-1.md`
  + `verdict-2-continuation.md` (workspace phòng).
- **Điểm mở (e) của bản thảo** (số render 379 so
  với "~378" trong quyết định): quyết của Paul là
  định tính ("gần bằng nửa màn hình"); số ghim ở
  khoản (3) suy từ công thức (288 × 1600/1216 =
  378,9 → assert 379 ± 1). Không cần Paul phán
  lại — ghi để truy vết.
- **Blast radius:** chốt trong `CompletionScreen`,
  chỉ nhánh ngang: predicate, mộc, nghi thức, hộp
  lỗi, Shelf, tile, mode select không đổi. UI-5
  dùng chung hàm `completionUsesTwoColumns` — chữ
  ký và ngữ nghĩa không đổi nên không phát sinh
  phụ thuộc mới. **Rủi ro chính là rò rỉ sang
  nhánh cột đơn:** cây thân hiện tại dựng dải nút
  một lần cho cả hai nhánh; feat phải điều kiện
  hoá vị trí dải nút theo nhánh mà không đổi một
  byte hình học dọc — hàng rào là UI31-T1-01..16 +
  golden dọc nguyên byte + T1-18 ở các bề mặt cột
  đơn. **Semantics:** thứ tự tài liệu phải giữ
  story → Play again → Back to themes như dump
  §6.2 phiên 14/12/2026; kiểm lại bằng uiautomator
  dump ở nghiệm thu §6.2 bổ sung lần hai (TalkBack
  thủ công vẫn là việc của Paul, treo như các bước
  trước).

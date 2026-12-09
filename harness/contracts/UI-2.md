# Contract UI-2 — Theme Tối + công tắc Sáng/Tối/Theo máy + màn Cài đặt (bản v3)

Bước thứ hai của cổng UI/UX (verdict cổng `7516341004`). Nền: main `c365387` (UI-1 đã merge). Bảng màu Tối: bảng cặp màu đã khoá nấc 1 (verdict `7527186574` + đính chính `7522492383`). Bản v3 áp đủ verdict soát v1 (`7546234189`) và verdict soát v2 (`7546710771`, gồm lỗi A và lỗi B).

## §0 — Quyết định của Paul (đã chốt đủ)

| # | Mục | Quyết định | Nguồn |
|---|---|---|---|
| 1 | Điểm vào Cài đặt | Nút bánh răng ở AppBar màn chọn theme; Cài đặt chỉ chứa mục chọn giao diện | Opus đồng ý ở `7546234189` |
| 2 | Tên ba lựa chọn | **"Light mode" / "Dark mode" / "Default"** (Default = theo máy, `ThemeMode.system`) | Paul, `7546533323` |
| 3 | Trần L nền Tối | **0,03** (nền thực tế `#241C14` = 0,0126); `dark_bg_luminance_max` ở **dòng 26** của `harness/thresholds.yaml` **đã là 0,03** — PR test của chồng này chỉ sửa chú thích "pending Paul's confirmation" ở dòng đó | Paul xác nhận, `7546593668` |
| 4 | Golden Tối | **13 PNG, cơ chế (b)** — golden mới trong file test mới (§4 T5); golden Sáng không đổi byte | **ĐÃ DUYỆT** — Paul, `7546533323` |
| 5 | Cửa sổ khởi chạy Android | Chấp nhận phần lệch còn lại (màn khởi chạy theo chế độ của máy, thoáng qua tới khung hình đầu tiên) | Paul, `7546571913` |
| 6 | Viền chọn ở Tối | **ĐÃ QUYẾT (phương án D):** bản Tối dùng `#64B5F6`; bản Sáng giữ `#1565C0` — cơ chế ở §1 hàng 9 + §2 D1 | Paul, `7546460938` |

Đã chốt từ trước, không mở lại: mặc định **Sáng** (P7 + Q2, Paul 08/12/2026); một `ThemeExtension` duy nhất; đổi theme chỉ đổi màu — không đổi bố cục/cây semantics; không thêm sự kiện analytics; không đổi Data Safety.

Còn lại phía Paul trong chồng này (quy trình, không phải quyết định thiết kế): duyệt code owner PR contract này, PR test (kèm `tests.lock` + `thresholds.yaml` dòng 26), nhánh UI-2 của `tool/check_e_step.sh`; áp dòng `ci.yml` UI-2 qua web UI. Cổng phát hành (không chặn merge): khóa hex nấc 2, cổng chói < 20 lux, `pieceOutline` ở Tối (§8).

## §1 — Điều khoản đã khóa bị chạm

| Điều khoản đã khóa | Phần bị thay | Phần giữ nguyên |
|---|---|---|
| S4-02 §3 SA-PP-2 (AppBar màn chọn theme hiện khi có một trong hai callback Store/Privacy) | Điều kiện hiện AppBar mở rộng thành **ba** callback (thêm `onSettingsSelected`); thêm nút bánh răng khi callback có mặt | Khi `onSettingsSelected` null: WID-ST-01, WID-PP-01 và golden `theme_select.png` **không đổi**; hai callback cũ nguyên vẹn |
| S3-02 §5 SA-ST-4 (shell luôn nối điểm vào Store) | Shell nối thêm điểm vào Cài đặt theo cùng mẫu | Điểm vào Store + hành vi reload sau khi đóng Store nguyên vẹn |
| UI-1 §2 D1 (extension chỉ có bộ Sáng, 17 trường) | Thêm bộ `dark`; thêm 3 trường instance: `isDark` (18), `onSnackbar` (19), `selectInnerThemed` (20) | Bộ `light` nguyên vẹn từng mã; cơ chế `of()` + fallback D1b |
| UI-1 §3 (`paper_fox_theme.dart`, ánh xạ SnackBar: `contentTextStyle` = `tokens.surface`, khóa bởi UI1-T1-22 cho Sáng) | SnackBar đọc trường mới `onSnackbar` (Sáng `#FAF5EA` = đúng giá trị hiện tại nên Sáng không đổi pixel; Tối `#F1E6CF` — sửa lỗi thật 1,18:1) | Mọi ánh xạ slot còn lại của UI-1; action SnackBar `#E7AB7C` cả hai theme; **ColorScheme Sáng giữ đúng ánh xạ UI-1 — KHÔNG ghim thêm slot nào ở Sáng** (ghim là quyết định riêng của Paul, ngoài contract này) |
| UI-1 §6 (luật dấu mộc ở theme Tối) | Luật đó nay thi hành ở UI-2: dấu mộc Tối dùng mực kem/cam sáng | Luật dấu mộc Sáng nguyên vẹn |
| S1-04 §5 (MaterialApp của shell) | Thêm `darkTheme:` + `themeMode:` + tham số `initialThemeMode` (mặc định light) + tham số `dao:` được cả hai entrypoint truyền vào | Route, guard, mọi luồng điều hướng |
| S4-01 SA-AN-4 + S3-02 SA-ST-8 (thứ tự khởi động / sự kiện đầu tiên) | Cả hai entrypoint đọc `theme_mode` từ DB **trước `runApp`** (§2 D2) | `logAppOpen` vẫn là sự kiện analytics đầu tiên (WID-AN-01) — bước đọc DB không bắn sự kiện nào; không thêm sự kiện mới |
| S1-02 SA-DB-3 (bảng Settings key-value) | Dùng thêm một khóa `theme_mode` | **Không đổi schema**, không migration; DAO dùng nguyên trạng |
| UI-1 §1 hàng 6 / S3-08 §5.5 / test khóa UI1-T1-02 (hằng số tĩnh `PaperFoxTokens.selectInner` = `#1565C0`) | Painter (`jigsaw_board_painter.dart`) đọc **trường instance mới** `selectInnerThemed` (Sáng `#1565C0`, Tối `#64B5F6` theo quyết định D của Paul) thay cho hằng tĩnh khi vẽ viền chọn | Hằng tĩnh `selectInner` giữ nguyên `#1565C0` (UI1-T1-02 vẫn xanh); 5 hằng số bàn còn lại dùng chung cả hai theme, không đổi |

**Golden Sáng: không file nào được đổi byte ở UI-2. Golden Sáng nào đổi byte thì DỪNG và báo issue #2.**

## §2 — Quyết định thiết kế

- **D1 — Một extension, hai bộ hằng, 20 trường:** 17 trường màu của UI-1 + `isDark` (bool, 18) + `onSnackbar` (19) + `selectInnerThemed` (20). `copyWith`/`lerp`: `lerp` nội suy các trường màu như UI-1; `isDark` lấy theo ngưỡng t ≥ 0,5. `PaperFoxTokens.of(context)` **không rẽ nhánh theo brightness**: nó chỉ trả extension đã gắn trong theme hiện hành; việc chọn bộ là của MaterialApp qua `theme`/`darkTheme`/`themeMode`.
- **D2 — Đọc lựa chọn TRƯỚC `runApp`:** hàm dùng chung `loadInitialThemeMode(ProgressDao dao)` ở file mới `lib/theme/theme_mode_store.dart` — đọc khóa `theme_mode`, bọc try/catch (mọi lỗi → `ThemeMode.light`), không bắn analytics. Cả `lib/main.dart` và `lib/main_fake_store.dart` đều: tạo `ProgressDao(AppDatabase.production())` → `await loadInitialThemeMode(dao)` → `runApp(MyApp(dao: dao, initialThemeMode: …))`. (Hiện tại `main.dart` không tạo DAO — DAO tạo lười trong `_MyAppState`; contract này đổi đúng điểm đó.) Đổi lựa chọn trong Cài đặt: setState + ghi DB ngay qua cùng DAO; **lỗi ghi DB không crash**. Vì có thêm bước đọc DB trước runApp: **đo và báo số khởi động nguội** trong PR feat (không đặt ngưỡng ở contract này). Cổng `check_e_step` UI-2 grep để chắc cả hai file `main*` gọi `loadInitialThemeMode` trước `runApp`.
- **D3 — Ánh xạ chế độ:** `'light'` → ThemeMode.light; `'dark'` → ThemeMode.dark; `'system'` → ThemeMode.system; key vắng mặt/giá trị lạ → light. Nhãn hiển thị tương ứng: "Light mode" / "Dark mode" / "Default" (§0.2).
- **D4 — Thanh hệ thống theo brightness hiệu lực:** `AppBarTheme.systemOverlayStyle` (vùng trên) + `AnnotatedRegion<SystemUiOverlayStyle>` bọc toàn app (vùng dưới — thanh điều hướng) — cả hai suy từ brightness của theme đang hiệu lực; có test cho cả hai thanh ở cả hai theme. Cấm `SystemChrome` trong `lib/features/` (cổng grep, §6).
- **D5 — Cài đặt là route đẩy từ shell** như Store/Privacy; tiêu đề "Settings"; nhóm radio chuẩn, mỗi hàng là một điều khiển ≥ 56 dp, có nhãn Semantics + trạng thái đã chọn; đổi lựa chọn áp dụng ngay toàn app.
- **D6 — Chất giấy ở Tối:** nền `#241C14` (giấy tối, không đen tuyền); cấm `#FFFFFF` cho chữ/mảng lớn **của theme** (miễn trừ: các hằng số bàn đã khóa — `selectOuter` chính là `#FFFFFF`, giữ nguyên); dấu mộc Tối theo §1 hàng UI-1 §6.
- **D7 — Cửa sổ khởi chạy Android (ghi đúng hiện trạng repo):** `values-night/styles.xml` **đã có sẵn**. `LaunchTheme` trỏ `@drawable/launch_background`: bản `drawable` dùng `@android:color/white`, bản `drawable-v21` dùng `?android:colorBackground`; `NormalTheme` có `windowBackground` riêng. Cách sửa: đặt màu giấy trong `values/colors.xml` (Sáng `#FAF5EA`) và `values-night/colors.xml` **(mới)** (Tối `#241C14`); sửa cả `launch_background` (cả hai bản drawable) và `NormalTheme` cho dùng các màu đó; API 31+ đặt `windowSplashScreenBackground` trong `values-v31` **(mới)** và `values-night-v31` **(mới)**. Phần lệch còn lại đã được Paul chấp nhận (§0.5).

## §3 — Bảng token Tối (17 trường màu gốc — đã khóa nấc 1; số tương phản đã sửa theo verdict)

| Trường | Mã | Cặp kiểm chứng |
|---|---|---|
| surface | `#241C14` | L = 0,01256 ≤ 0,03 ✓ |
| card | `#33291F` | L = 0,02389 |
| ink | `#F1E6CF` | 13,55 trên surface / 11,48 trên card / 12,16 trên tray |
| onSurfaceVariant | `#C9BBA3` | 8,89 / 7,53 |
| primary | `#B0C29D` | onPrimary trên primary: 8,83 |
| onPrimary | `#241C14` | — |
| tertiaryFox (chỉ đồ họa/UI) | `#D97C33` | — |
| foxTextBody | `#E7AB7C` | 8,40 / 7,12 |
| foxTextLarge | `#D97C33` | 5,50 / 4,66 |
| slotBorder | `#8A7860` | 3,95 / 3,34 |
| tray | `#2E2519` | L = 0,01974; ink trên tray 12,16 |
| disc | `#241C14` | = surface |
| progressFill | `#B0C29D` | 8,83 / 7,48 / 4,57 so track |
| progressTrack | `#57493A` | — |
| edge | `#57493A` | — |
| error | `#F2B8B5` | 9,83 / 8,32 |
| snackbarSurface | `#33291F` | chữ = `onSnackbar` (dưới) |
| **onSnackbar (mới, trường 19)** | `#F1E6CF` | 11,48 trên snackbarSurface; bản Sáng `#FAF5EA` đạt 13,66 trên `#2E2620` |
| **selectInnerThemed (mới, trường 20)** | `#64B5F6` | 6,42 trên card Tối / 7,58 trên surface Tối; bản Sáng `#1565C0` đạt 4,52 trên thẻ Sáng |

## §3b — Bảng ánh xạ ColorScheme cho theme Tối (chỉ Tối; Sáng giữ nguyên ánh xạ UI-1)

Theme Tối dựng bằng `ColorScheme.dark(...)` (brightness dark tường minh) và textTheme gốc từ `ThemeData.dark()`; `PaperFoxTokens.isDark` phải khớp brightness đó (T1 kiểm). Mọi mã dưới đây thuộc **hợp của hai bộ token** (ghi rõ mã nào mượn từ bộ Sáng).

| Slot | Tối |
|---|---|
| primary / onPrimary | `#B0C29D` / `#241C14` |
| primaryContainer / onPrimaryContainer | `#57493A` / `#F1E6CF` |
| secondary / onSecondary | `#B0C29D` / `#241C14` |
| secondaryContainer / onSecondaryContainer | `#57493A` / `#F1E6CF` |
| tertiary / onTertiary | `#D97C33` / `#241C14` |
| tertiaryContainer / onTertiaryContainer | `#57493A` / `#F1E6CF` |
| error / onError | `#F2B8B5` / `#241C14` |
| errorContainer / onErrorContainer | `#8C1D18` (mượn bộ Sáng) / `#F1E6CF` |
| surface / onSurface / onSurfaceVariant | `#241C14` / `#F1E6CF` / `#C9BBA3` |
| surfaceContainerLowest | `#241C14` (surface) |
| surfaceContainerLow | `#2E2519` (tray) |
| surfaceContainer | `#33291F` (card) |
| surfaceContainerHigh | `#33291F` (card) |
| surfaceContainerHighest | `#33291F` (card) |
| surfaceTint | `#241C14` |
| surfaceBright / surfaceDim | `#33291F` / `#241C14` |
| outline / outlineVariant | `#8A7860` / `#57493A` |
| inverseSurface / inverseOnSurface | `#F1E6CF` / `#241C14` |
| inversePrimary | `#2E4C54` (mượn bộ Sáng) |
| scrim / shadow | `#000000` / `#000000` |

## §4 — Test mới (file mới, không sửa test đã khóa; ID tiền tố UI2-)

- **T1 token Tối** (`test/theme/paper_fox_tokens_dark_test.dart`): mọi cặp chữ/nền bộ Tối đạt ngưỡng (thân 7,0 / lớn 4,5 / UI 3,0) — gồm cặp `selectInnerThemed` Tối (≥ 3,0 trên card + surface) và cặp Sáng giữ nguyên; đọc **ThemeData thật**: ba luật sau **chỉ áp cho ThemeData Tối** — mọi mặt nền (scaffold, appBar, card, snackBar, toàn bộ surfaceContainer*) có **L ≤ trần đọc từ `harness/thresholds.yaml`**, thuộc hợp tập token, và không mặt/chữ nào là `#FFFFFF` (miễn trừ các hằng số bàn đã khóa). Ở **Sáng**, T1 chỉ kiểm: các cặp chữ/nền Sáng giữ nguyên như UI-1, `onSnackbar` Sáng `#FAF5EA` trên `snackbarSurface` Sáng đạt ngưỡng, và `isDark == false`. SnackBar Tối: `onSnackbar` trên `snackbarSurface` ≥ 7,0; ánh xạ ColorScheme Tối khớp bảng §3b từng slot; `isDark` khớp brightness của từng theme.
- **T2 bất biến theme** (`test/theme/theme_invariance_test.dart`): **mọi màn** — chọn theme, mode select, chọn puzzle, bàn chơi jigsaw, word play, store (kể cả trạng thái đang hiện SnackBar), privacy, completion, settings, màn trống, màn lỗi — dựng ở Sáng và Tối: cây semantics bằng nhau (nhãn + thứ tự + trạng thái chọn) và hình học bằng nhau (kích thước/vị trí các điều khiển chính); chỉ màu khác.
- **T3 Cài đặt + điểm vào** (`test/features/settings/settings_screen_test.dart`): đủ 3 lựa chọn với đúng nhãn "Light mode" / "Dark mode" / "Default"; nhãn Semantics + trạng thái chọn đọc được; `labeledTapTargetGuideline` + `androidTapTargetGuideline` cho nút bánh răng và từng hàng radio (điều khiển ≥ 56 dp); chọn → callback đúng giá trị; màn Cài đặt **và** màn chọn theme với đủ 3 callback ở 320 dp × chữ 200% không tràn; font thật nạp bằng FontLoader như UI-1 T3.
- **T4 khởi động + analytics** (`test/app_shell/theme_mode_startup_test.dart`): kiểm `loadInitialThemeMode` (DAO giả: `'dark'` → ThemeMode.dark, `'system'` → ThemeMode.system, key vắng mặt/giá trị lạ/DAO ném lỗi → light) và `MyApp(initialThemeMode:)` dựng đúng chế độ ở khung đầu tiên; **Fake analytics**: đổi theme trong Cài đặt không bắn sự kiện nào; `logAppOpen` vẫn là sự kiện đầu tiên.
- **T5 Golden mới** (`test/theme/ui2_dark_goldens_test.dart`): 13 PNG theo §0.4 (12 bản Tối + `settings_light` là golden Sáng mới) — `theme_select_dark` (đủ 3 callback), `puzzle_select_owned_dark`, `puzzle_select_unowned_dark`, `puzzle_select_masterpiece_dark`, `store_dark`, `store_owned_dark`, `word_play_dark`, `privacy_policy_dark`, `settings_light`, `settings_dark`, `mode_select_dark`, `completion_dark`, `jigsaw_play_dark`; nạp font thật bằng `FontLoader` trong `setUpAll` (nạp hỏng = FAIL); các màn dựng bằng theme thật tương ứng.

## §5 — Thứ tự chồng (như UI-1)

PR contract (file này, Paul duyệt code owner) → Opus soát hẹp trên PR → merge → PR test (test mới **đỏ đúng lý do**: chưa có bộ Tối/màn Cài đặt/hàm khởi động) → PR feat → chạy `--update-goldens` từ head feat → commit PNG Tối mới + `tests.lock` mới quay lại nhánh test (tree-sync) → diff `test/` + `tests.lock` giữa test/feat **rỗng** → Paul duyệt PR test ở head chứa golden → Claude merge theo lệ chồng.

## §6 — Phạm vi file theo PR

| PR | File |
|---|---|
| contract | `harness/contracts/UI-2.md` (Paul) |
| test | `test/theme/paper_fox_tokens_dark_test.dart`, `test/theme/theme_invariance_test.dart`, `test/features/settings/settings_screen_test.dart`, `test/app_shell/theme_mode_startup_test.dart`, `test/theme/ui2_dark_goldens_test.dart`, `test/goldens/*_dark.png` + `settings_light.png`, `harness/tests.lock` (Paul), `harness/thresholds.yaml` dòng 26 — chỉ sửa chú thích "pending Paul's confirmation" (giá trị 0,03 đã có sẵn) (Paul — đặt ở PR test vì PR này có Paul duyệt sẵn) |
| feat | `lib/theme/*` (gồm `theme_mode_store.dart` mới), `lib/app.dart`, `lib/main.dart`, `lib/main_fake_store.dart`, `lib/features/settings/settings_screen.dart`, `lib/features/theme_select/theme_select_screen.dart`, `lib/features/jigsaw_play/jigsaw_board_painter.dart` (đọc `selectInnerThemed`), `android/app/src/main/res/*` (không thuộc CODEOWNERS), `tool/check_e_step.sh` nhánh UI-2 (Paul), `harness/MUSE_STEPS.md`, `harness/progress.md` |

Nhánh UI-2 của `check_e_step.sh` phải: liệt kê đủ ID test UI2-* và khẳng định chúng khai trong file test của chúng; cấm test skip; grep `Color(0x` và `Colors.` trên `lib/features/` (phủ cả `lib/features/settings/`); grep `SystemChrome` trong `lib/features/`; grep cả hai file `lib/main.dart` + `lib/main_fake_store.dart` gọi `loadInitialThemeMode` trước `runApp`; `verify_tests_lock` xanh. Dòng `bash tool/check_e_step.sh UI-2` trong ci.yml do Paul áp qua web UI (link + file gửi kèm như lệ).

## §7 — Điều kiện xong UI-2

CI 5/5 trên PR feat và trên main sau merge; bước 9 trên main PASS; diff test giữa test/feat rỗng; **chạy lại PERF-03 không sửa `perf_test.dart`**; số khởi động nguội (có đọc DB trước runApp) đo và báo trong PR feat; Maestro `persistence_restart.yaml` xanh không sửa (theme mặc định Sáng); golden Sáng không đổi byte (đổi là DỪNG, §1); Paul áp dòng ci.yml UI-2. Nghiệm thu máy thật cổng 5.3 của rubric (phòng tối < 20 lux cho Tối, phòng sáng + ngoài trời cho Sáng) là **cổng phát hành**, không chặn merge lát này.

## §8 — Ngoài phạm vi

Đổi bố cục bất kỳ màn nào; **ghim ColorScheme Sáng** (quyết định riêng của Paul nếu muốn, có hàng §1 riêng — không thuộc UI-2); nghi thức hoàn thành (UI-3); Kệ + Continue (UI-4); mục Cài đặt khác ngoài chọn giao diện; đổi bảng màu Sáng; `pieceOutline` ở Tối (chờ Paul ở cổng chói).

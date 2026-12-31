# Contract UI-1 — Lớp token + bảng màu Sáng bản A đã sửa + font (chỉ diện mạo)

**Cổng:** UI/UX (verdict `7516341004`), bước UI-1 sau bước 0 (PR #108, merge ở main `8645943`).
**Lịch sử bản thảo:** v1 đăng ở `7532064331` (đăng lại `7536439908`) → verdict SỬA `7536565878`; v2 đăng ở `7540245464` → verdict CHỈNH `7540509214`. Bản này (v3) áp đủ các điểm còn lại của `7540509214` và là văn bản vào repo qua PR contract.
**Nguồn dữ liệu màu:** bảng cặp màu nấc 1 ở `7522229272` + đính chính `7522492383`, xác nhận đủ ở verdict `7527186574`; surface, card, ink, edge có nguồn gốc từ bảng màu lần đầu `7516429042`.
**Tính chất:** CHỈ diện mạo. Không đổi hành vi, nhãn Semantics, route, guard, store, logic hay hình học bàn chơi.

## 0. Quyết định của Paul (bản ghi chính thức trên issue #2)

- **Chữ thân — ĐÃ CHỐT:** Paul giao tiêu chí ngày 08/12/2026 ("chọn mẫu chữ giữ được hài hoà và dễ đọc cho mọi người chơi"); James chọn **Atkinson Hyperlegible** theo tiêu chí đó; **Paul xác nhận chốt lúc 15:21 AEDT ngày 09/12/2026**, qua lựa chọn bấm trong phòng "Game Puzzle build" (Muse), sau khi xem hình mô phỏng kiểu chữ dựng bằng file font thật. Đây là việc 7 của verdict `7516341004`, nay đã quyết xong. Paul duyệt code owner PR contract này cũng là xác nhận lại.
- **Golden — ĐÃ CHỐT:** **Paul chọn cách (a) lúc 15:20 AEDT ngày 09/12/2026**, qua lựa chọn bấm trong phòng "Game Puzzle build" (Muse): tạo lại golden theo giao diện mới trong PR test, kèm `tests.lock` mới, Paul duyệt.
- **Còn chờ Paul (không chặn UI-1):** (i) khóa hex nấc 2 sau khi xem bản A đã sửa trên máy thật — chặn phát hành, không chặn merge UI-1; (ii) đổi viền chọn `0xFF1565C0` hay giữ nguyên — UI-1 giữ nguyên văn (bảng điều khoản, hàng 6).

## 1. Bảng điều khoản bị thay

| # | Điều khoản đã khóa | Phần bị thay | Phần giữ nguyên |
|---|---|---|---|
| 1 | Cả 8 golden trong `tests.lock`: `test/goldens/theme_select.png`, `store.png`, `store_owned.png`, `puzzle_select_owned.png`, `puzzle_select_unowned.png`, `puzzle_select_masterpiece.png`, `word_play.png`, `privacy_policy.png` | **Byte ảnh của cả 8 golden** — tạo lại (cách (a) Paul đã chốt, §0) và commit vào PR test kèm `tests.lock` mới. Cách render phải ghi đúng: các test golden đã khóa dựng `MaterialApp(home: …)` trần, **không có `theme:`**, font là **Roboto** nạp từ `test/flutter_test_config.dart`; golden mới vì vậy chỉ mang **màu token Sáng qua đường fallback** của D1b — tín hiệu theme thật và font thật nằm ở T3, không nằm ở golden | Toàn bộ mã test golden (file test, assert, ngưỡng so khớp) không đổi; `.gitkeep` không đổi |
| 2 | `test/flutter_test_config.dart` đã khóa (S1-03 SA-UI-5, hash `b653b1…`) | **Không thay gì** — T3 tự nạp font bằng `FontLoader` trong `setUpAll` | File giữ nguyên từng byte, hash không đổi |
| 3 | S4-05 C6 và §10: "không thêm font/nghi thức — hướng chữ ký Paul đang hoãn" | Điều khoản hoãn font **hết hiệu lực riêng cho font**: cổng UI/UX đã mở (verdict `7516341004` Q5 cho Fraunces có điều kiện; chữ thân Paul đã chốt ở §0) | Mọi điều khoản còn lại của S4-05 giữ nguyên: quy tắc tách hook, truyện đầy đủ ở màn hoàn thành, hai nút ghim đáy, Semantics truyện — UI-1 không đụng |
| 4 | S2-04a: placeholder word play dùng `Colors.grey.shade700` (ở `word_play_screen.dart:223`) | Giá trị màu placeholder đổi thành token `onSurfaceVariant` `0xFF51402F` (9,09 trên nền / 7,78 trên thẻ — đạt lớp chữ thân 7,0; `grey.shade700` trượt cả bốn nền); literal `Colors.` tại `:223` bị loại nên phạm vi cổng grep D2 bao luôn file này | Văn bản placeholder, hành vi nhập liệu, mọi assert của S2-04a giữ nguyên |
| 5 | S3-08 §2 (viền silhouette mảnh `0x66000000`) và §5.4 (bóng kéo thả `0xFF000000`) | **Vị trí khai báo**: hai giá trị chuyển vào file token thành hằng có tên `pieceOutline` và `dragShadow` để cổng grep (§4) không còn literal ngoài file token | **Giá trị giữ nguyên văn** (`0x66000000`, `0xFF000000`) và hành vi vẽ không đổi; T1 ghim từng giá trị |
| 6 | S2-02 §8 + S3-08 §5.5: viền Hint và viền chọn (hai lớp: lớp ngoài + lớp chính) | **Vị trí khai báo**: chuyển vào file token thành 4 hằng có tên | **Cả 4 giá trị giữ nguyên văn theo S3-08 §5.5**: `hintOuter 0xFF000000`, `hintInner 0xFFFFD600`, `selectOuter 0xFFFFFFFF`, `selectInner 0xFF1565C0` (painter trên main khớp ở `:187`, `:188`, `:218`, `:219`); việc đổi `0xFF1565C0` vẫn là quyết định chờ Paul (§0), không nằm trong UI-1 |

## 2. Quyết định thiết kế (đã chốt)

- **D1 — Một `ThemeExtension` duy nhất** tên `PaperFoxTokens` chứa mọi màu của app. Đổi theme chỉ đổi màu. UI-1 nạp giá trị **Sáng**; giá trị Tối đã có trong bảng duyệt, nạp ở UI-2. `PaperFoxTokens.light` phải là **`static const`** vì constructor của painter là `const`.
- **D1b — Truy cập token an toàn:** `PaperFoxTokens.of(context)` trả `Theme.of(context).extension<PaperFoxTokens>() ?? PaperFoxTokens.light` — khi không có extension (các test đã khóa dựng `MaterialApp(home: …)` trần) thì trả token **Sáng**, không crash. Cấm dùng `extension<…>()!` trong `lib/features/**`.
- **D2 — Cổng grep:** cấm `Color(0x…)` và `Colors.` trong `lib/features/**` **và** trong `lib/**/jigsaw_board_painter.dart` ngoài file token (phạm vi này bao luôn `word_play_screen.dart:223`). Sau UI-1 không còn ngoại lệ literal nào: cả 6 giá trị khóa nguyên văn (bảng §1 hàng 5–6) nằm trong file token thành hằng có tên.
- **D3 — Font (số instance đã thống nhất):** Fraunces **3 instance** (weight 400/600/900) — chỉ cho tiêu đề màn, tên tranh, tiêu đề truyện. Atkinson Hyperlegible **2 instance** (weight 400/700) — chữ thân mọi nơi còn lại; nhãn Masterpiece dùng `w600` ánh xạ sang **700**. Khai báo trong `pubspec.yaml` đúng các weight này. Cả hai nạp tĩnh từ `assets/fonts`, kèm OFL (§3); đăng ký license qua **một hàm dùng chung** `registerFontLicenses()` gọi từ cả `lib/main.dart` và `lib/main_fake_store.dart`; không tải lúc chạy. File TTF là nhị phân — vào nhánh bằng commit từ PC của Paul như tiền lệ icon/ci.yml (5 file font đã sẵn sàng; cả 5 vốn là đúng bản tĩnh Google Fonts, nhưng hai file Atkinson Hyperlegible trong repo nay là bản đã sửa theo PR #222 — glyph `zero` thay bằng oval trơn và đã bỏ lệnh hinting của riêng glyph đó — nên không còn là bản tĩnh Google Fonts nguyên bản; ba file Fraunces giữ nguyên bản tĩnh Google Fonts).
- **D4 — Số tiến độ "19 of 25" đặt NGOÀI fill**, không đè lên fill (ghi chú verdict `7527186574`). UI-1 chỉ *định nghĩa* hai token này — widget nấc tiến độ dựng ở UI-3/UI-4 (§6).

## 3. Danh sách file cụ thể + bảng CODEOWNERS theo PR

| File | Nội dung | PR |
|---|---|---|
| `harness/contracts/UI-1.md` | Chính contract này | contract |
| `lib/theme/paper_fox_tokens.dart` | `PaperFoxTokens` (ThemeExtension) + 17 token Sáng (§4) + 6 hằng bàn chơi (§4) + `PaperFoxTokens.light` (static const) + `PaperFoxTokens.of` (D1b) | feat |
| `lib/theme/paper_fox_theme.dart` | `buildPaperFoxTheme(tokens)` dựng `ThemeData` Sáng từ token (gồm ghi đè SnackBar) | feat |
| `lib/theme/font_licenses.dart` | Hàm dùng chung `registerFontLicenses()` (D3) | feat |
| `lib/features/**/jigsaw_board_painter.dart` | Thêm field `tokens` kiểu `PaperFoxTokens` vào painter — **tham số có giá trị mặc định `PaperFoxTokens.light`** nên mọi lời gọi và test đã khóa giữ nguyên (ghi rõ vì S2-02 §9 ghim constructor và constructor là `const`); `shouldRepaint` so thêm field `tokens`; 9 literal hiện tại thay bằng token/hằng tương ứng (§4) | feat |
| Các màn hiện có (theme select, puzzle select, board, mode select, completion, store, privacy, word play) | Trỏ màu/font vào token + `ThemeData` mới; thay `Colors.grey.shade700` ở `word_play_screen.dart:223`, `inverseSurface` (SnackBar ở store) | feat |
| `lib/main.dart`, `lib/main_fake_store.dart` | Gọi `registerFontLicenses()` | feat |
| `assets/fonts/Fraunces-400.ttf`, `Fraunces-600.ttf`, `Fraunces-900.ttf`, `AtkinsonHyperlegible-Regular.ttf`, `AtkinsonHyperlegible-Bold.ttf` | Font tĩnh (commit từ PC Paul) | feat |
| `assets/fonts/OFL-Fraunces.txt`, `assets/fonts/OFL-AtkinsonHyperlegible.txt` | Giấy phép OFL 1.1 của hai font | feat |
| `pubspec.yaml` | Khai báo Fraunces weight 400/600/900, Atkinson weight 400/700 | feat |
| `test/theme/paper_fox_tokens_test.dart` | **T1** (§5) — file mới | test |
| `test/theme/font_license_test.dart` | Test license (§5) — file mới | test |
| `test/theme/ui1_overflow_test.dart` | **T3** (§5) — file mới | test |
| `test/goldens/*.png` (8 file, §1 hàng 1) | Golden tạo lại + `harness/tests.lock` mới | test |
| `tool/check_e_step.sh` | Thêm cổng **T2** + nhánh `UI-1` | feat |
| `.github/workflows/ci.yml` | Thêm dòng `bash tool/check_e_step.sh UI-1` — **chỉ dòng này do Paul áp qua web UI** như tiền lệ | feat |

**CODEOWNERS:** PR contract chạm `/harness/contracts/` (của Paul). PR test chạm `/test/` và `/harness/tests.lock` (của Paul). PR feat chạm `/tool/` (chỉ cần Paul duyệt code owner) và `/.github/` (dòng `ci.yml` Paul áp qua web UI); `lib/`, `pubspec.yaml`, `assets/fonts/` **không** thuộc CODEOWNERS.

## 4. Bảng token Sáng (17 token, vai trò và lớp kiểm) + 6 hằng bàn chơi

| Token | Giá trị | Vai trò / lớp kiểm |
|---|---|---|
| surface (nền) | `#FAF5EA` | nền giấy |
| card | `#EFE3CB` | thẻ, bề mặt bàn chơi |
| ink | `#2E2620` | chữ chính — 13,66 nền / 11,68 thẻ [7,0] |
| onSurfaceVariant | `#51402F` | chữ phụ, placeholder word play (thay `grey.shade700`) — 9,09 / 7,78 [7,0] |
| primary | `#2E4C54` | nút chính, chip đã chọn, huy hiệu Masterpiece |
| onPrimary | `#FAF5EA` | chữ trên primary — 8,48 [7,0] |
| tertiaryFox | `#C05F1E` | CHỈ đồ họa + UI [3,0]; không bao giờ là chữ |
| foxTextBody | `#733912` | chữ cam khi cần, cỡ thân — 8,31 / 7,11 [7,0] |
| foxTextLarge | `#9E4E19` | chữ cam cỡ lớn — 5,43 / 4,64 [4,5] |
| slotBorder | `#7A6A55` | viền khe/lưới bàn — 4,80 / 4,11 [3,0] |
| tray | `#F7F0E1` | bề mặt khay; mực trên khay 13,09 [7,0] |
| disc | `#FAF5EA` | đĩa giấy đục lót icon/dấu mộc đè thumbnail |
| progressFill | `#5F7355` | nấc tiến độ đã lấp — 4,75 nền / 4,06 thẻ / 3,11 so nấc chưa lấp [3,0] |
| progressTrack | `#D8C7A8` | nấc chưa lấp — trang trí; nghĩa do số ngoài fill gánh |
| edge | `#D8C7A8` | viền mép giấy — trang trí |
| error | `#8C1D18` | 8,38 / 7,17 [7,0] |
| snackbarSurface | `#2E2620` | ghi đè inverseSurface; chữ `#FAF5EA` 13,66 [7,0]; action `#E7AB7C` 7,43 [7,0] |

6 hằng bàn chơi giữ nguyên văn (dạng `0xAARRGGBB`): `hintOuter 0xFF000000`, `hintInner 0xFFFFD600`, `selectOuter 0xFFFFFFFF`, `selectInner 0xFF1565C0`, `dragShadow 0xFF000000`, `pieceOutline 0x66000000`.

Luật cứng kèm theo: trạng thái khóa/mở/đã giải có tín hiệu không chỉ bằng màu; chip chưa chọn có viền `slotBorder`, chip đã chọn có dấu tick ngoài màu primary; **icon khóa và icon đã giải dùng màu `ink`**; icon/dấu mộc đè thumbnail bắt buộc có đĩa `disc` lót; ngày trên dấu mộc dùng `ink` hoặc `foxTextBody`.

**Cổng grep (T2) xử lý đủ 9 literal của painter, token đích đã chốt:** `:121 #E0E0E0` → `card`; `:123 #9E9E9E` → `slotBorder`; `:141 #F5F5F5` → `tray`; `:187–188` → `hintOuter/Inner`; `:218–219` → `selectOuter/Inner`; `:230` → `dragShadow`; `:314` → `pieceOutline`. Cộng literal `Colors.grey.shade700` ở `word_play_screen.dart:223` → `onSurfaceVariant`. Sau thay, grep ngoài file token phải rỗng.

## 5. Test mới, danh sách đỏ kỳ vọng và cơ chế tạo lại golden

- **T1 — WCAG + ghim hằng (unit, file mới):** tính tỉ lệ WCAG 2.1 từ chính giá trị token, khẳng định từng cặp đạt lớp của nó (7,0 / 4,5 / 3,0 theo `harness/thresholds.yaml`); ghim **từng giá trị** của 6 hằng bàn chơi khớp nguyên văn điều khoản cũ; khẳng định `PaperFoxTokens.of` trên cây không extension trả đúng bộ Sáng.
- **T2 — Cổng grep:** trong `tool/check_e_step.sh UI-1` — quét `Color(0x` và `Colors.` trong phạm vi D2; có literal ngoài file token là FAIL.
- **T3 — Tràn chữ với font thật (file mới):** `setUpAll` tự nạp 5 file font bằng `FontLoader` (**không sửa `flutter_test_config.dart`**); dựng các màn chính bằng `ThemeData` thật của app (`buildPaperFoxTheme`); **nạp font thất bại thì test FAIL** (không chạy tiếp bằng font thay thế); khẳng định không lỗi layout ở 320 dp × `text_scale_test` 2.0.
- **Test license (file mới):** khẳng định registry license chứa cả OFL Fraunces và OFL Atkinson Hyperlegible.
- **Danh sách test đỏ kỳ vọng của PR test** (trên main chưa có theme): T1, T3, test license (chưa có token/font để nạp) **và cả 8 test golden** (golden mới đã tạo lại theo màu token Sáng qua fallback sẽ lệch khỏi golden cũ đang khóa — đỏ là bằng chứng bộ golden mới khác bộ cũ; chúng xanh lại khi PR feat xếp chồng có mặt). Mọi test khóa khác phải xanh.
- **Tạo lại golden (cách (a)):** golden chỉ render đúng khi theme đã có, nên thứ tự cơ học trong chồng là: PR test mở với các test mới ở trạng thái đỏ đúng lý do như trên → PR feat dựng theme → chạy `--update-goldens` từ head của nhánh feat → **commit các PNG golden thực tế thay đổi + `tests.lock` mới quay lại nhánh test** (tiền lệ tree-sync của dự án) → diff `test/` + `tests.lock` giữa nhánh test và feat vẫn rỗng. Paul duyệt PR test ở head chứa golden mới. **Số liệu thực tế (đính chính theo verdict 7543278537): chỉ 1/8 golden đổi byte — `word_play.png`; 7 golden còn lại giữ nguyên vì các test đó dựng MaterialApp trần không theme và các màn tương ứng không đổi mã màu ở bước này.**
- Toàn bộ test đã khóa còn lại phải xanh nguyên vẹn; test khóa nào đỏ vì thay đổi diện mạo ngoài danh sách §1 → DỪNG, báo issue #2 (luật S3-08/S3-09/S4-05).

## 6. Phạm vi — những gì UI-1 KHÔNG làm

- Không dựng widget mới: UI-1 chỉ định nghĩa token `progressFill`/`progressTrack`; Kệ, nấc tiến độ hiển thị, dấu mộc và thẻ Continue thuộc UI-3/UI-4.
- Đĩa `disc` giữ nguyên toạ độ `Positioned(top: 8, right: 8)` và `ExcludeSemantics` hiện tại.
- Luật dấu mộc cho theme Tối chuyển sang UI-2; UI-1 không nạp giá trị Tối vào code.
- Không đổi nhãn Semantics, cây Semantics, layout, route, guard, store hay logic ở bất kỳ màn nào.

## 7. Hồ sơ lý do (5 trường, theo skill game-uiux-designer)

- **Quyết định:** đưa toàn bộ màu về một ThemeExtension + bảng A sáng đã sửa + hai họ font tĩnh (Fraunces 3 instance, Atkinson 2 instance).
- **Lý do:** main hiện rải mã cứng (bàn/khay xám mặc định Material, placeholder `grey.shade700` trượt tương phản) — không qua được cổng rubric 5.1 và không có nền cho theme Tối ở UI-2.
- **Nguyên tắc tâm lý:** P7 (công thái học — tương phản 7:1, Sáng mặc định) và P6 (khớp kỳ vọng — diện mạo folio như listing hứa).
- **Nhịp phiên:** không đổi nhịp; bước này là nền cho nhịp 4 (nghi thức) ở UI-3.
- **Phương án đã loại:** sửa màu tại chỗ từng màn (rã token, UI-2 phải làm lại); đưa cả theme Tối vào UI-1 (verdict `7516341004` chốt tách UI-2); giữ golden cũ + thêm file mới — cách (b) (Paul đã chọn (a), §0); dùng Roboto cho thân (Paul đã chốt Atkinson, §0).

## 8. Thứ tự chồng + điều kiện xong

1. Contract này vào `harness/contracts/UI-1.md` bằng **PR contract** → Opus soát hẹp diff đó → mới mở PR test.
2. **PR test** (T1, T3, test license + golden tạo lại theo cơ chế §5) → **PR feat** xếp chồng.
3. Điều kiện xong: CI **5/5 trên PR feat và trên main sau merge**; **bước 9 trên main** PASS; **chạy lại PERF-03** không sửa `perf_test.dart`; Maestro `.maestro/persistence_restart.yaml` **xanh không sửa**; evaluate tại máy PASS.
4. Việc của Paul: duyệt code owner PR contract và PR test (kèm golden + `tests.lock` mới); commit 5 file TTF từ PC vào nhánh feat hoặc uỷ quyền James qua SSH; áp dòng `ci.yml` qua web UI. Khóa hex nấc 2 và quyết định viền chọn vẫn chờ Paul (§0) — không chặn các bước trên.

# Hướng dẫn cho Muse: game-puzzle (Flutter, Android trước, iOS sau)

Tài liệu do cố vấn Opus soạn, dựa trên các quyết định đã chốt trong issue #93 của repo Restaurant-app. Muse làm theo từng bước theo thứ tự. Mỗi bước kết thúc bằng một commit. Bước nào chưa "xong" thì chưa sang bước sau.

Bối cảnh đã chốt:
- Chỉ Android và iOS, app native. Không web, không PWA. Ngôn ngữ: chỉ tiếng Anh.
- Flutter (Dart). Lưu tiến độ: SQLite qua drift. Thanh toán: RevenueCat (`purchases_flutter`).
- Kiểm thử: `flutter test`, `integration_test` trên emulator Android, golden test, Maestro cho E2E. Không dùng Playwright.
- Harness chạy trên Muse.

---

## 1. Cấu trúc thư mục

```
game-puzzle/
├─ README.md                      # giữ nguyên
├─ content_pipeline/              # chuyển nguyên nhóm, không sửa nội dung
│  ├─ validate_manifest.py  manifest.schema.json  CONTENT_PIPELINE.md
│  └─ tests/test_validate_manifest.py
├─ content/                       # chỉ chứa nội dung ĐÃ DUYỆT
│  ├─ manifest.json               # nguồn sự thật, validator chặn mặc định
│  └─ packs/<theme>/<level>/<image_id>/{play.webp, thumb.webp}
├─ config/game_config.json        # ngưỡng 0.75, dung sai hút, lưới, số hình miễn phí, cờ Random
├─ lib/
│  ├─ main.dart  app.dart
│  ├─ engine/                     # THUẦN DART: không import package:flutter
│  │  ├─ jigsaw/ (board.dart, piece.dart, snap.dart, commands.dart)
│  │  ├─ word/   (sentence.dart, validator.dart)        # nhiều thứ tự hợp lệ
│  │  ├─ progress/ (gate.dart)                           # cổng 75%, chỉ tính nội dung đã sở hữu
│  │  └─ content_mode/ (curated.dart, random_picker.dart)  # có seed, không lặp
│  ├─ data/                       # drift: db.dart, tables/, dao/, migrations/
│  ├─ features/{home, theme_select, jigsaw_play, word_play, store, settings}/
│  ├─ services/                   # interface + impl: entitlement_service.dart
│  │                              # (RevenueCat & Fake), analytics_service.dart, asset_loader.dart
│  └─ ui/                         # theme, widget dùng chung, semantics helper
├─ test/
│  ├─ engine/   data/   features/   goldens/ (+ test/goldens/failures bị ignore)
│  └─ helpers/ (fake_entitlement.dart, test_db.dart)
├─ integration_test/ (jigsaw_snap_test.dart, perf_test.dart, ...)
├─ test_driver/perf_driver.dart
├─ .maestro/ (s1_vertical_slice.yaml, persistence_restart.yaml, ...)
├─ harness/
│  ├─ spec.md  progress.md  thresholds.yaml  ux_rubric.md  cost_ledger.csv
│  ├─ contracts/S1-01.md ...      # mỗi tiêu chí gắn test ID
│  └─ tests.lock                  # sha256 của mọi file test đã khóa
├─ tool/ (check_engine_pure.sh, check_coverage.dart, verify_tests_lock.sh, evaluate.sh)
└─ .github/{workflows/ci.yml, CODEOWNERS}
```

---

## 2. Các bước theo thứ tự

### Giai đoạn 0: Repo và CI

**0.1. Chuyển pipeline nội dung vào thư mục con**
- Đầu ra: `git mv validate_manifest.py manifest.schema.json CONTENT_PIPELINE.md tests content_pipeline/`, rồi xóa `__pycache__` và `.pytest_cache`.
- Kiểm chứng: `cd content_pipeline && python3 -m pytest tests -q` báo **25 passed**.
- Rủi ro: chỉ chuyển một phần file sẽ làm import hỏng. Không sửa file test để "cho chạy".

**0.2. Khởi tạo Flutter**
- Đầu ra: `flutter create --org <hỏi Paul> --platforms android,ios --project-name game_puzzle .`. Ghi phiên bản Flutter vào `.fvmrc` hoặc vào một file phụ (không sửa README gốc).
- Kiểm chứng: `flutter analyze` báo 0 issue; `flutter test` pass; `flutter build apk --debug` thành công.
- Rủi ro: `flutter create .` có thể ghi đè README. Kiểm tra `git diff README.md` phải rỗng.

**0.3. Lint và các package**
- Đầu ra: `analysis_options.yaml` dùng `very_good_analysis` hoặc `flutter_lints`, thêm `strict-casts` và `strict-raw-types`. Thêm `drift`, `drift_flutter`, `purchases_flutter`, `integration_test`, `drift_dev`, `build_runner`. Khóa phiên bản bằng `pubspec.lock`.
- Kiểm chứng: `flutter pub get && flutter analyze` sạch.

**0.4. Script cổng kiểm tra**
- `tool/check_engine_pure.sh`: `grep -rn "package:flutter" lib/engine` phải rỗng.
- `tool/check_coverage.dart`: đọc `coverage/lcov.info`, lọc `lib/engine/`, đòi ≥ 80%.
- `tool/verify_tests_lock.sh`: so sha256 các file trong `test/ integration_test/ .maestro/ test_driver/` với `harness/tests.lock`.
- Kiểm chứng: chạy từng script. Script coverage phải fail khi chưa có test (đúng mong đợi).

**0.5. CI GitHub Actions** (`.github/workflows/ci.yml`)
- Job `content`: pytest và `python3 content_pipeline/validate_manifest.py content/manifest.json` (bỏ qua khi manifest chưa có).
- Job `static`: analyze, check_engine_pure, verify_tests_lock.
- Job `unit`: `flutter test --coverage`, check_coverage, golden (chỉ chạy trên ubuntu).
- Job `android-it`: `reactivecircus/android-emulator-runner`, API 30 x86_64, chạy `flutter test integration_test`.
- Maestro: chạy local hoặc theo lịch. Nếu CI không chạy được thì ghi rõ trong `progress.md`.
- Kiểm chứng: PR thử lên nhánh làm việc, mọi job xanh.
- Rủi ro: golden chạy trên macOS sẽ lệch font. Chỉ tạo và so golden trên Linux, dùng font đóng gói (load Roboto trong `flutter_test_config.dart`).

**0.6. Khung harness**
- Đầu ra: `harness/spec.md` (Planner viết), `thresholds.yaml` (pass_score 8, max_fail_rounds 3, same_error_stop 2, cost_cap_usd 300), `ux_rubric.md` (4 mục: độ sâu, chức năng, hình ảnh, chất lượng code; mỗi mục có mô tả điểm 4/6/8/10), `progress.md`, `cost_ledger.csv`.
- Kiểm chứng: `tool/evaluate.sh --dry-run` in đúng thứ tự các cổng. LLM chỉ được gọi khi mọi cổng tất định đã pass.

**0.7. Khóa quyền ghi** (chi tiết ở mục 3)
- Đầu ra: CODEOWNERS, branch protection, quy tắc deny cho phiên Generator.
- Kiểm chứng: Generator thử sửa `test/x_test.dart` thì bị chặn. PR có diff trong `test/` mà không có duyệt của người thì CI fail.
- Lưu ý: thiết lập quyền và CODEOWNERS là việc của người. Muse chỉ đề xuất file.

### Giai đoạn E: Engine thuần Dart, viết test trước

Với mỗi bước E, người viết test (Contract) viết test và khóa hash **trước**. Sau đó Generator mới code.

**E1. Board và piece**
- Nội dung: lưới N×N (3, 4, 6 lấy từ config), vị trí đúng, trạng thái đặt/chưa đặt.
- Test ID: `ENG-J-01..` trong `test/engine/jigsaw/board_test.dart`.

**E2. Hút mảnh**
- `snap(piecePos, target, tolerance)`. Dung sai tính theo tỉ lệ cạnh mảnh (ví dụ 0.2), lấy từ config.
- Test biên: trong ±N thì hút, ngoài N+1 thì không, các góc.

**E3. Lệnh dùng chung**
- `PlacePiece(pieceId, slot)` dùng cho cả kéo–thả và chạm-chọn-chạm-đặt. `isComplete` phát sự kiện hoàn thành đúng **một lần**.

**E4. Ghép chữ**
- Token hóa, xáo bằng seed, chấp nhận **danh sách đáp án hợp lệ** lấy từ dữ liệu. Không suy luận ngữ pháp.
- Test: nhiều thứ tự hợp lệ, dấu câu, viết hoa.

**E5. Cổng 75%**
- `unlocked(level+1) = solved_owned(level) / total_owned(level) > threshold`, threshold đọc từ config (0.75).
- Test: 19/25 thì mở, 18/25 thì không. Chưa sở hữu đủ thì chỉ tính hình đã sở hữu.
- Đã trả lời (issue #2): ngưỡng = số nguyên nhỏ nhất lớn hơn 75% số hình hiện có của cấp, tính theo số hình thực tế (25 → 19, 10 → 8). Tầng miễn phí không áp cổng. Giải bằng chế độ nào cũng tính.

**E6. Random**
- Rút từ kho đã sở hữu, có seed nên tái lập được, không lặp K hình vừa giải, bật tắt bằng cờ config.
- Test: cùng seed cho cùng chuỗi; 1000 lần rút không trùng hình vừa giải.

**Tiêu chí xong giai đoạn E:** `flutter test test/engine` pass, check_coverage ≥ 80% trên `lib/engine`, check_engine_pure sạch.

**Rủi ro:** dùng `DateTime.now()` hoặc `Random()` không seed trong engine. Phải tiêm clock và rng vào.

### S1: Lát cắt dọc

**S1-01. Nạp nội dung**
- `AssetLoader` đọc `content/manifest.json`, chỉ chấp nhận bản ghi đã qua validator. Dùng 2–3 hình đã duyệt. Nếu chưa có thì dùng ảnh giả trong `test/fixtures`. **Không bao giờ** đưa ảnh giả vào `content/`.
- Kiểm chứng: `flutter test test/data/asset_loader_test.dart`.

**S1-02. Lưu tiến độ bằng drift**
- Bảng `progress(image_id, mode, solved_at, best_time)` và `settings`. Có `schemaVersion`, dump schema bằng `drift_dev`.
- Kiểm chứng: test DAO với DB dạng file (không dùng in-memory) qua hai lần mở. `dart run drift_dev schema dump` ra file trong `drift_schemas/`.

**S1-03. Màn chọn chủ đề**
- 5 chủ đề. Hình bị khóa hiện trạng thái khóa. Mọi nút có `Semantics(label:)`.
- Kiểm chứng: widget test có `meetsGuideline(labeledTapTargetGuideline)` và `androidTapTargetGuideline`. Golden `theme_select.png`.

**S1-04. Màn chơi ghép tranh 3×3**
- Kéo–thả, xem trước, gợi ý.
- Kiểm chứng: `integration_test/jigsaw_snap_test.dart` (thả trong dung sai thì hút, ngoài dung sai thì không) và `completion_event_test`.

**S1-05. Hoàn thành và lưu**
- Màn kết thúc, ghi DB.
- Kiểm chứng: `.maestro/persistence_restart.yaml` (giải xong, `stopApp`, `launchApp`, hình hiện đã giải). Chạy bằng `maestro test .maestro/persistence_restart.yaml`.

**S1-06. Hiệu năng và cỡ chữ**
- Đo hiệu năng: `flutter drive --profile --driver=test_driver/perf_driver.dart --target=integration_test/perf_test.dart`. Trong `build/*timeline_summary.json`, cả `90th_percentile_frame_build_time_millis` và `90th_percentile_frame_rasterizer_time_millis` phải < 16.
- Cỡ chữ: test với `TextScaler.linear(2.0)` trên màn 320×568 dp. `tester.takeException()` phải là null.

**Tiêu chí xong S1:** `tool/evaluate.sh S1` pass mọi cổng tất định. Sau đó LLM chấm UX ≥ 8/10.

**Rủi ro S1:** test persistence chỉ chạy in-memory cho kết quả ảo. Đo hiệu năng ở debug mode cũng vô nghĩa.

### S2: Ghép chữ và khả năng truy cập

**S2-01. Màn ghép chữ**
- Chạm token để chuyển xuống hàng đáp án, chạm lại để trả về. Kiểm tra bằng engine E4.

**S2-02. Chạm-chọn-chạm-đặt cho ghép tranh**
- Chọn mảnh rồi chạm ô đích. Dùng chung `PlacePiece`.
- Kiểm chứng: integration test giải trọn 3×3 **không có một cử chỉ kéo nào**.

**S2-03. Lưới 4×4 và 6×6**
- Kiểm chứng: perf test chạy lại với 6×6.

**S2-04. Semantics và trình đọc màn hình**
- Mảnh có nhãn kiểu "Piece 5, row 2 column 1, not placed". Có thông báo `SemanticsService.announce` khi đặt đúng.
- Kiểm chứng: guideline test cộng `textContrastGuideline`. Thử TalkBack thủ công thì ghi vào progress (Paul làm trên máy thật).

**Tiêu chí xong S2:** toàn bộ test ở cỡ chữ 200% pass, golden không lệch.

**Rủi ro S2:** cử chỉ trong khay mảnh xung đột với cuộn. Xem mục 6.

### S3: IAP, khôi phục, quyền sử dụng, cổng 75%

**S3-01. `EntitlementService`**
- Interface với hai bản cài: `RevenueCatEntitlementService` và `FakeEntitlementService`. Mọi test dùng Fake. Khi không có quyền: 2 hình đầu mỗi chủ đề mở, còn lại khóa.

**S3-02. Màn store**
- Giá lấy từ `Offerings` của RevenueCat (`storeProduct.priceString`), không hardcode chuỗi "$3.99".
- Product ID và entitlement ID đặt trong config, do Paul cung cấp.

**S3-03. Khôi phục giao dịch**
- Có nút Restore. Test: Fake trả về quyền, UI mở khóa, sau khi khởi động lại vẫn còn.

**S3-04. Gắn cổng 75% vào UI**
- Chỉ gói cấp 1 được bật. Cấp 2–5 bị ẩn bằng config cho đến khi người duyệt.

**S3-05. Sandbox thật**
- License tester trên Play Console (Paul làm). Đây là bước **ngoài CI**, ghi kết quả vào progress.

**Tiêu chí xong S3:**
- Test trong `test/features/store/` pass với Fake.
- `grep -rn '\$[0-9]' lib/` rỗng.
- Maestro flow mua giả rồi khôi phục pass.

**Rủi ro S3:**
- Quyền sử dụng lưu ở local mà không đồng bộ lại với RevenueCat.
- Commit API key. Key public của RevenueCat được phép nằm trong app, nhưng secret key thì **tuyệt đối không**.

### S4: Analytics và build phát hành

**S4-01. `AnalyticsService`** — **[bị NO-ANALYTICS-1 thay thế 18/12/2026: gỡ toàn bộ, xem contract đó]**
- Interface. Sự kiện tối thiểu: `app_open`, `theme_selected`, `puzzle_start`, `puzzle_complete`, `paywall_view`, `purchase`, `restore`. Phục vụ đo D1, D7 và tỉ lệ mua.
- Nhà cung cấp analytics: hỏi James và Paul.
- Kiểm chứng: test bằng Fake ghi sự kiện, đúng thứ tự và đúng tham số.

**S4-02. Quyền riêng tư**
- Không thu thông tin cá nhân. Chuẩn bị dữ liệu cho mục Data safety (Play) và Privacy manifest (iOS sau này).

**S4-03. Build phát hành**
- `flutter build appbundle --release --obfuscate --split-debug-info=build/symbols`. Ký số bằng keystore của Paul, đọc qua `key.properties` (đã gitignore).
- Kiểm chứng: tạo được file `.aab`. Dùng `bundletool` đo kích thước và ghi vào progress.

**S4-04. Checklist Closed Testing**
- Tài liệu cho Paul. Muse không tự upload.

**S4-05. Truyện hoàn thành + câu hook trước khi chơi**
- Màn hoàn thành hiện tranh + truyện đầy đủ (`textEn`); màn chọn mode hiện câu hook 1 câu (hàm thuần `storyHook` ở engine, ẩn khi câu đầu trùng `textEnWord`).
- Kiểm chứng: ENG-H-01..08, WID-CP-08..11, WID-MS-01..04; flow Maestro `persistence_restart.yaml` xanh không sửa; Paul chơi thử bản Internal (build 6).

**UI-1. Token + bảng màu Sáng bản A + font (chỉ diện mạo)**
- Một `ThemeExtension` duy nhất `PaperFoxTokens` (UI-1 chỉ nạp bộ Sáng); `buildPaperFoxTheme` dựng ThemeData; font Fraunces (chỉ tiêu đề) + Atkinson Hyperlegible (thân), OFL vào LicenseRegistry qua một hàm chung `registerFontLicenses()`; cổng grep cấm màu thô trong `lib/features/**`.
- Kiểm chứng: UI1-T1-01..23, UI1-LIC-01, UI1-OVF-01..06; golden tạo lại theo cách (a) trong PR test (thực tế chỉ 1/8 đổi byte: word_play.png); PERF-03 chạy lại; Maestro `persistence_restart.yaml` xanh không sửa; Paul áp dòng ci.yml UI-1.

**UI-2. Theme Tối + công tắc Sáng/Tối/Theo máy + màn Cài đặt**
- `PaperFoxTokens` thêm bộ `dark` + 3 trường (`isDark`, `onSnackbar`, `selectInnerThemed` — viền chọn Tối `#64B5F6` theo quyết định D của Paul); `buildPaperFoxTheme` rẽ nhánh Tối theo bảng §3b của contract (ColorScheme Sáng giữ nguyên ánh xạ UI-1); lựa chọn lưu ở khóa `theme_mode` trong bảng Settings (không migration), đọc trước `runApp` bằng `loadInitialThemeMode` ở cả hai entrypoint; màn Settings (radio "Light mode"/"Dark mode"/"Default") vào bằng bánh răng ở AppBar màn chọn theme; thanh hệ thống theo brightness qua `AppBarTheme.systemOverlayStyle` + một `AnnotatedRegion` bọc toàn app; cửa sổ khởi chạy Android dùng màu giấy hai chế độ (res `values`/`values-night`/`values-v31`).
- Kiểm chứng: UI2-T1-01..27, UI2-T2-01..12, UI2-T3-01..09, UI2-T4-01..12, UI2-T5-01..13 (13 golden mới: 12 Tối + settings_light; golden Sáng không đổi byte); PERF-03 chạy lại; Maestro `persistence_restart.yaml` xanh không sửa; số khởi động nguội báo trong PR feat; Paul áp dòng ci.yml UI-2.

**UI-3. Màn hoàn thành: đảo F2 + bỏ "Best" + nghi thức 3 lớp + PERF-04**
- Thứ tự cuộn đảo thành tranh → tên puzzle → truyện → Time; "Best" không render nữa nhưng tham số `bestSeconds` giữ trong constructor (doc ghi deprecated, hai call site ở `lib/app.dart` bỏ dòng truyền) để 5 file test khóa còn truyền nó vẫn biên dịch; `CompletionScreen` thành StatefulWidget với một `AnimationController` 1.800 ms (ép phẳng 0–600 → dấu mộc 600–1.100 → lật trang 1.100–1.800, trần `ritual_max_ms` 2.500 là bất biến): chạm nội dung qua `Listener` bỏ qua tới trạng thái cuối, `disableAnimations`/TalkBack hiện trạng thái cuối từ khung đầu, lớp opacity `alwaysIncludeSemantics: true`; dấu mộc v1 vẽ bằng token (`disc` + vòng `tertiaryFox` + monogram "PF", `ValueKey('completion-seal')`, `ExcludeSemantics`, không `Image` mới), phủ ở góc dưới-phải hộp ảnh 240dp, thiếu ảnh/ảnh lỗi thì không mộc; ba nấc hạ cấp `CompletionRitualTier { pageTurn, crossFade, sealOnly }` qua điểm tiêm `@visibleForTesting debugRitualTierOverride`, trạng thái cuối giống hệt ở mọi nấc; lớp 3 chỉ affine 2D + opacity trên khối truyện có `RepaintBoundary`, cấm BackdropFilter/ImageFilter/MaskFilter.blur/ShaderMask/FragmentShader trong `lib/features/completion/`.
- Kiểm chứng: UI3-T1-01..12; ba sửa khóa có kiểm soát (WID-CP-10(ii), WID-CP-03 đổi mô tả, UI2-T5-12 thêm `pumpAndSettle`); golden `completion_dark.png` tạo lại + `completion_light.png` mới (trạng thái cuối, tree-sync PC); PERF-04 ở file riêng `integration_test/perf_ritual_test.dart` (`reportKey: 'timeline'`), PERF-03 chạy lại; Maestro `persistence_restart.yaml` xanh không sửa; Paul áp dòng ci.yml UI-3.


**WORDS-1. Màn Words artwork-first: khung tranh ghim + zoom toàn màn + hai cột ở máy rộng**
- Khung tranh ghim cao đúng 40% thân màn (trần một phía, không co theo text scale), tranh `contain` trọn vẹn không cắt ở mọi tỉ lệ, tên tranh ngay dưới khung, vùng chữ cuộn riêng; ảnh màn chính `ResizeImage(play, 1080)` dùng chung cache với jigsaw (cả ở màn Words và completion đường Words — §0.5(a)); chạm tranh mở route zoom đục không chuyển cảnh: ảnh `AssetImage` trọn, scale 1–4 với ba quy tắc riêng (chạm đúp vòng 1→2→4→1, nút +/− từng nấc, về scale 1 luôn là identity), thanh nút đục token `surface` (nút ≥ 56dp, nhãn "Close artwork"/"Zoom in"/"Zoom out"); đồng hồ chạy tiếp khi zoom; hai cột khi `wordPlayUsesTwoColumns(Size)` đúng (tỉ lệ cột feat chọn 57,5% trong [55%, 60%], Paul duyệt qua golden `word_play_wide.png`); ô notice luôn giữ chiều cao tối thiểu một dòng.
- Kiểm chứng: WAF-T1-01..11 (20 ca); 4 golden (word_play + word_play_dark tạo lại, word_zoom + word_play_wide mới, tree-sync PC cả hai nhánh); cổng `check_e_step.sh WORDS-1`; Paul áp dòng ci.yml WORDS-1. PERF/PSS §6 đo trên A23 sau merge.
- Hàng đợi sau bước này (thứ tự đã chốt: WORDS-1 → LAND-1 → UI-4): **LAND-1** — sửa lỗi jigsaw ngang tràn màn trên điện thoại/tablet (đầu vào: ma trận giả lập 11/12/2026); **mode select** — §0.5(b) đã TÁCH khỏi WORDS-1 (màn chọn mode vẫn dùng thumb riêng); **trần cache + evict** — §0.5(c) đã TÁCH (chốt trần bộ nhớ cache ảnh kèm 10 số PSS đo trên A23).


**LAND-1. Màn Jigsaw ở hướng ngang: bàn + khay cùng thấy, chơi được trọn ván**
- Một nguồn hình học duy nhất `JigsawLayout`/`jigsawLayoutFor` ở `lib/features/jigsaw_play/jigsaw_layout.dart` (bất biến I4): body là `SafeArea` trên `LayoutBuilder`, hình học đọc constraints của LayoutBuilder — painter, hit-test, overlay semantics và Preview cùng đọc một đối tượng layout, không còn bản sao công thức nào; điểm gãy `jigsawUsesSideTray(Size)` bật khi bố cục dọc không vừa thân màn (H < W + 88, vừa khít thì dọc). Dọc giữ đúng từng công thức S1-04 (I3); ngang theo phương án B Paul chốt ở PR contract: cạnh bàn `min(H, (W − 24)·g/(g + 1))` (nhánh H thắng trên cả 5 bề mặt ghim), khay thành cột dọc sát mép phải cao bằng thân màn, cuộn khay quay trục dọc bằng cùng cơ chế offset tay (điều kiện chuyển giữ nguyên, công thức offset theo dy), drop lên cột khay vẫn là gỡ mảnh về khay (S3-07 §4); xoay máy giữa ván không dựng lại ván — chỉ tính lại hình học và kẹp offset khay trong build về khoảng hợp lệ của trục mới (I5).
- Kiểm chứng: LAN-T1-01..10 (22 ca); 2 golden ngang mới (`jigsaw_play_landscape.png` ở 844×390 + `jigsaw_play_landscape_tablet.png` ở 1191×711, sinh từ feat thật bằng `--update-goldens`; golden dọc `jigsaw_play_dark.png` không đổi byte); cổng `check_e_step.sh LAND-1`; Paul áp dòng ci.yml LAND-1. Ma trận giả lập §6.1 (chuẩn PASS: jigsaw ngang 5/5) và nghiệm thu A23 §6.2 chạy sau merge.
- Hàng đợi sau bước này (thứ tự đã chốt: LAND-1 → UI-4): **UI-4** — Shelf + thẻ Continue; **mode select** — §0.5(b) đã TÁCH khỏi WORDS-1 (giữ nguyên vị trí trong hàng đợi); **trần cache + evict** — §0.5(c) đã TÁCH (giữ nguyên vị trí trong hàng đợi).


**SAVE-1. Lưu/khôi phục ván Jigsaw đang dở: ghi theo nước đi, vào lại đúng 100%**
- Bảng mới `in_progress` (khóa (image_id, grid_size)) + `schemaVersion` 2 + migration cộng thêm (OP-6(a)); bản lưu giữ trọn `Board.toMap()` + hoán vị khay đầy đủ `TrayOrder.toList()` + `elapsed_ms` cộng dồn qua phiên (OP-2(a)); ghi nguyên tử theo chuỗi tuần tự duy nhất tại hai điểm đổi bàn + khi pause/rời màn, chặn ghi sau khi hoàn thành (cờ từ `_fireCompleted`), xóa khi solved ở khối try riêng; dữ kiện hỏng (mọi exception + 5 kiểm chéo §2.5) thì xóa bản lưu và mở ván mới; popup Continue/New game ở mode select hỏi DAO theo đúng (asset.id, grid đã xác nhận) (§2.3), % = mảnh đúng ô nhà / tổng, làm tròn xuống (OP-5).
- Kiểm chứng: SAV1-T1-01..13 (13 ca ở 2 file: DAO + restore) + SAV1-G-01/02 (2 golden popup `mode_select_continue.png` + `mode_select_continue_dark.png`, dữ kiện ghim §5.1); UNIT-DB-15 sửa literal schemaVersion 1 → 2; cổng `check_e_step.sh SAVE-1`; Paul áp dòng ci.yml SAVE-1. Ma trận giả lập §6.1 (chuẩn PASS: force-stop → khôi phục đúng từng ô trên 2 thiết bị) và nghiệm thu A23 §6.2 chạy sau merge.
- Hàng đợi sau bước này (thứ tự đã chốt: SAVE-1 → UI-4): **UI-4** — Shelf skin + thẻ Continue (nay đã có dữ kiện ván dở: `latestInProgress` + % §2.6); **UI-3.1** — tranh hoàn thành ~50% chiều cao màn + dấu mộc PF nhỏ lại; **mode select** — §0.5(b) đã TÁCH khỏi WORDS-1 (giữ nguyên vị trí trong hàng đợi); **trần cache + evict** — §0.5(c) đã TÁCH (giữ nguyên vị trí trong hàng đợi).


**UI-4. Shelf skin + thẻ Continue: màn đầu thành Kệ sưu tập, một chạm về ván dở nhất**
- Thẻ theme thành chất liệu folio (bề mặt giấy token `card` + viền `edge`) và mang widget nấc tiến độ D4: fill `progressFill` trên track `progressTrack`, số "`<solvedCount>` of `<puzzleCount>`" đặt NGOÀI fill (Key ghim `theme-progress-track-<themeId>`/`theme-progress-fill-<themeId>`), tỉ lệ solvedCount/puzzleCount của theme (mọi record trong manifest, either-mode — không phải số level-1 sở hữu của cổng 75%), hiện cả ở 0, không chia cho 0; nhãn semantics thẻ theme giữ nguyên dạng SA-S5-6. Thẻ Continue ở đầu Shelf khi có đích: đích = bản lưu hợp lệ mới nhất SAU khi lọc tập truy cập được (`accessiblePuzzleIds` — cùng đầu vào entitlement/config như puzzle select) và lọc puzzle còn trong manifest, hòa thì (imageId, gridSize) tăng dần (`computeContinueCard` thuần ở theme_progress.dart; provider riêng `ContinueProgressProvider`, KHÔNG thêm method vào `ThemeProgressProvider`); mặt thẻ = thumbnail + tên + % chữ lớn, nhãn "Continue, {title}, {percent} percent"; chạm thẻ = app.dart tra asset theo imageId, ĐỌC LẠI `inProgressFor` tại lúc chạm, đẩy thẳng màn chơi với initialSave — không mode select, không popup lần hai; đọc lại null/hỏng thì ván mới cùng (asset, grid) theo lệ §2.5. Puzzle select thành tuyến sáng dần: tile solved sáng đầy đủ + dấu mộc PF (ngôn ngữ UI-3 §2.4: đĩa `disc`, vòng `tertiaryFox`, monogram PF — thay `Icons.check_circle`) + ngày hoàn thành sớm nhất hai mode từ hàm đọc DAO thuần mới `solvedAts()` (không migration), định dạng "12 Dec 2026" bằng hàm thuần `formatSolvedDate` (không thêm `intl`); tile chưa solved mờ dưới lớp phủ token + khung viền `edge`; badge % của bản lưu mới nhất của chính puzzle trên tile chưa solved/khóa (hậu tố nhãn ", in progress, <percent> percent"); masterpiece giữ pill + viền phân biệt. Không migration, không đổi schema/gate/tập truy cập (I1–I5).
- Kiểm chứng: UI4-T1-01..13 (16 ca ở 2 file: shelf_continue_test.dart + solved_at_dao_test.dart) + sửa khóa có kiểm soát §1.4 (WID-TS-01b, INT-CS-03, INT-WP-03, WID-PS-03); 10 golden §5.1 (theme_select + theme_select_dark + 6 puzzle_select tạo lại; theme_select_continue + theme_select_continue_dark mới — sinh từ feat thật bằng `--update-goldens` chạy cả file); cổng `check_e_step.sh UI-4`; Paul áp dòng ci.yml UI-4. Ma trận giả lập §6.1 (chuẩn PASS: thẻ Continue hiện đúng tên + %, một chạm khôi phục đúng trạng thái, badge khớp thẻ) và nghiệm thu A23 §6.2 chạy sau merge.
- Hàng đợi sau bước này: **UI-4 xong → cổng UI/UX ĐÓNG** (Step 0 → UI-1 → UI-2 → UI-3 → UI-4 đủ bộ). Kế tiếp **UI-3.1** — tranh hoàn thành ~50% chiều cao màn + dấu mộc PF nhỏ lại; **mode select** — §0.5(b) đã TÁCH khỏi WORDS-1 (giữ nguyên vị trí trong hàng đợi); **trần cache + evict** — §0.5(c) đã TÁCH (giữ nguyên vị trí trong hàng đợi).


**WORDS-2. Bộ câu Words Level 1 cuối + sửa a1p10 theo The Met + khóa Q3 vào pipeline**
- 45 câu `en_word` REPLACE thay nguyên văn theo file tham chiếu ghim trong repo `content_pipeline/words_final_125.json` (bản sao nguyên byte của final-125 Paul duyệt 13/12/2026, sha256 `a8891162…`); 80 câu KEEP giữ nguyên. a1p10 theo Met object 57278: `creator.name` = "School of Katsushika Hokusai", `creation_year` = chuỗi "18th–19th century" nguyên văn Met theo đường (A) (schema nới `["integer","string"]` chỉ khóa này; validator tra dict đóng `CENTURY_END_YEARS` → năm kết thúc 1900 so cùng `CUTOFF_YEAR`; loader chỉ nới riêng khóa này nhận int hoặc String khác rỗng, trường int khác giữ ép int), story sửa đúng ba câu quy thuộc §0.4 (122 từ), `death_year` 1849 giữ nguyên (§0.7). Validator cộng V1 (trần 22 token split) + V2 (đúng một dấu kết câu ở cuối) trong `validate()`, V3 (không trùng câu) cạnh `check_duplicates`, V4 (khóa khớp tuyệt đối file tham chiếu, chỉ chạy khi `validate_data()` được truyền `reference=`; `main()` tự nạp file tham chiếu theo vị trí manifest).
- Kiểm chứng: W2-T1-01..05 (Dart, đọc manifest thật) + W2-T2-01..05 (pytest); validator 0 error trên manifest thật; cổng `check_e_step.sh WORDS-2`; Paul áp dòng ci.yml WORDS-2. Ba mutant bắt buộc của verdict soát test: đổi tên tham số `reference` → 5/5 ca W2-T2-* đỏ; `raise TypeError` đầu nhánh V4 → 5/5 error; sửa 1 ký tự `en_word` trong manifest → validator báo V4. **Điểm dừng mở (chờ phân xử):** 6 test khóa của bước cũ đỏ vì dữ kiện đích thay đổi — ENG-H-08 (số hook 119 → 112 do luật hook S4-05 áp trên câu mới) và WAF-T1-01/03/04/07/08c (fixture ghim space_1_09 "31 token", câu mới còn 20 token); feat không tự sửa test khóa.
- Hàng đợi sau bước này (thứ tự đã chốt ở điều phối): **UI-3.1** — tranh hoàn thành ~50% chiều cao màn + dấu mộc PF nhỏ lại; **RAMP-1** — cỡ lưới mặc định tăng theo vị trí bức trong theme; **mode select** — §0.5(b) đã TÁCH khỏi WORDS-1 (giữ nguyên vị trí trong hàng đợi); **trần cache + evict** — §0.5(c) đã TÁCH (giữ nguyên vị trí trong hàng đợi).

**UI-3.1. Tranh hoàn thành ~50% vùng cuộn + mộc 36dp neo theo tranh render + biến thể vàng masterpiece**
- Hộp tranh = bề ngang nội dung × 50% chiều cao VÙNG CUỘN KHẢ DỤNG (LayoutBuilder ở đúng vùng Expanded, `boxHeight = constraints.maxHeight * 0.5`, không làm tròn, không sàn hộp); mộc thường 56 → 36dp, neo góc dưới-phải của RECT TRANH RENDER THẬT (contain theo tỉ lệ ảnh giữ từ ImageStream, oracle §0.3: `sealRect = Rect.fromLTWH(render.right - 8 - 36, render.bottom - 8 - 36, 36, 36)`), monogram `titleMedium` noScaling. Token `masterpieceGold` (trường 21: Sáng `0xFFA97A0F`, Tối `0xFFE3B341`) dùng thật: viền tile masterpiece 2px vàng + pill nền `disc` viền vàng 1,5px chữ `ink`; mộc vàng vòng kép trên tile solved (Key `tile-seal-masterpiece`: ngoài 2, khe 2, trong 1) và màn hoàn thành (cha `completion-seal`, con trực tiếp `completion-seal-masterpiece`: ngoài 3, khe 2, trong 1,5, monogram vàng). Lớp vòng sáng mang Key `completion-seal-glow` (erratum PR #138 ghim vào contract): đúng 1 widget ở mốc 50% khi masterpiece, 0 khi thường, hiệu số lớp Transform/Opacity trong mộc = đúng +1; bỏ ở nấc sealOnly (trang trí tĩnh scale 1,0). Nghi thức masterpiece riêng: một controller 2.800ms (ép phẳng 600 → mộc vàng 600 → truyện 700 → vòng sáng 1,0→1,10→1,0 trong 600 → lắng 300), trần riêng `ritual_masterpiece_max_ms: 3000` ở thresholds; bức thường giữ nguyên nghi thức UI-3 + trần 2.500; trạng thái cuối mọi nấc giống hệt. Cờ masterpiece chỉ từ `asset.masterpiece` ở đúng 2 call site CompletionScreen (jigsaw + words), không hằng ở đâu trong `lib/`.
- Kiểm chứng: UI31-T1-01..16 (16 ca ở 5 file: completion_layout_test + masterpiece_gold_test + completion_masterpiece_test + T1-15/16 ở 2 file token) + PERF-05 (integration_test/perf_masterpiece_test.dart, cổng §6 đo trên máy thật sau merge); 6 golden §4.3 (completion_light + completion_dark + puzzle_select_masterpiece ×2 tạo lại; completion_masterpiece + completion_masterpiece_dark MỚI — sinh từ feat thật bằng `--update-goldens` chạy cả file); cổng `check_e_step.sh UI-3.1`; Paul áp dòng ci.yml UI-3.1. §6 sau merge: đo lại PERF-04 (bức thường) + PERF-05 (masterpiece) trên A23 theo luật hạ nấc chung (một `configuredTier` cho cả hai cổng; cổng nào trượt thì đo lại cả hai; ở sealOnly vẫn trượt → dừng trình Paul).
- Hàng đợi sau bước này (thứ tự đã chốt ở điều phối): **RAMP-1** — cỡ lưới mặc định tăng theo vị trí bức trong theme (1–8: 3×3; 9–17: 4×4; 18–25: 6×6), qua cổng Opus thiết kế trước khi viết contract; **mode select** — §0.5(b) đã TÁCH khỏi WORDS-1 (giữ nguyên vị trí trong hàng đợi); **trần cache + evict** — §0.5(c) đã TÁCH (giữ nguyên vị trí trong hàng đợi); **SOUND-1** sau khi xong hết phần UI.

**RAMP-1. "Leo núi": cỡ lưới mặc định tăng theo vị trí bức trong theme**
- Mở ModeSelectScreen (đường jigsaw, bức thường, Level 1): chip chọn sẵn theo vị trí 1-based của bức trong theme (thứ tự manifest): 1–8 → 3, 9–17 → 4, ≥ 18 → 6; cỡ đích không có trong `gridSizes` của config → `gridSizes.first`; vị trí không tìm thấy / level ngoài ramp / config rỗng → fallback §2.6 của contract. SA-J3-3 giữ nguyên: không lưu lựa chọn, mỗi lần mở tính lại từ đầu. Masterpiece theo CỜ thắng trước ramp (SA-MP-4 khóa cứng cỡ lớn nhất — WID-MP-03 không sửa một dòng); đường Continue ở Shelf và mode words không đụng; không migration, không đổi analytics/schema.
- Kiến trúc (cổng Opus Q3/Q4): một định nghĩa vị trí duy nhất `positionInLevel(themeAssets, puzzleId, level)` ở `puzzle_progress.dart` — `computePuzzleCards` tách ra gọi chính hàm này cho trường `position` (output không đổi một giá trị), shell cũng gọi hàm này, cấm định nghĩa vị trí thứ hai (cổng tĩnh grep gác); `rampDefaultGridSize({required level, required position, required gridSizes}) → int?` (chữ ký đặt tên ghim cứng) + hằng `RAMP_LEVELS = {1}` (mở ramp sang level khác chỉ khi Paul quyết riêng); shell `_openPuzzle` tính và truyền `defaultGridSize` đã giải quyết khi push ModeSelectScreen — màn không nhận position, không import/gọi ba định danh ramp.
- Kiểm chứng: RAMP-T1-01..14 (14 ca ở 3 file mới: ramp_position_test + ramp_mode_select_test + ramp_shell_test) + 20 mutant §5 chạy từng mutant riêng lẻ ở PR feat; cổng `check_e_step.sh RAMP-1`; dòng ci.yml RAMP-1 dán qua Chrome của Paul theo lệ. Golden `mode_select_dark.png` KHÔNG đổi một byte (ca golden bơm trực tiếp không qua shell). Không cổng PERF riêng (không đụng đường render); §6.1 ma trận giả lập (vị trí 1, 8, 9, 17, 18, 24, 25) + §6.2 nghiệm thu A23 của Paul chạy sau merge, không chặn merge.
- Hàng đợi sau bước này (thứ tự đã chốt ở §8 contract): **mode select** — §0.5(b) đã TÁCH khỏi WORDS-1 (giữ nguyên vị trí trong hàng đợi); **trần cache + evict** — §0.5(c) đã TÁCH (giữ nguyên vị trí trong hàng đợi); **SOUND-1** sau khi xong hết phần UI.

**UI-5. "Bàn đọc & Tủ lưu trữ": màn đầu thành bàn đọc + folio accordion**
- Màn đầu thay hẳn màn chọn tranh cũ (Paul chốt Hướng 3 của Carbon + 3 tinh chỉnh, OP "thay hẳn"): masthead (wordmark + dòng lưu trữ C1 + thước tiến độ), Bàn đọc (Continue trước, Suggested sau — `computeSuggestedPrint` thuần, không lọc cổng Level 2 theo §0.5.2), folio accordion một ngăn mở duy nhất với triptych 3 tranh bìa (ô 3 phủ giấy `surface`@0,75 + đĩa khóa — đĩa `ink`, icon `surface` theo erratum §4.3-E2), ngăn chứa lưới tile trích chung `PuzzleTile` (lớp `PuzzleSelectScreen` xóa hẳn; file `puzzle_select_screen.dart` giữ làm shim export vì 4 cổng cũ đòi file tồn tại), ngang hai cột dùng chung `completionUsesTwoColumns`, Bàn đọc dạng gọn khi chiều cao < 700, neo ngăn bằng jumpTo (hairline 1 dp; folio đầu đáp chính xác khi mở bằng tap).
- Kiến trúc: `theme_progress.dart` cộng trường view model (coverPrints/masterpiece/freeCount) + `computeSuggestedPrint` + `AssetSuggestedProgressProvider` (hỏi entitlement mỗi lần nạp); `shelf_layout.dart` MỚI (`shelfDecodeWidth` trần 600 + `shelfTextScaleRatio` mốc 14 + `shelfLockVeilAlpha` = 0.75); manifest cộng khóa `focal` cho 15 tranh mặt tiền (schema + loader kẹp [-1,1]); shell giữ `openThemeId` — mọi đường quay về (hoàn thành, Play again, back từ bàn chơi/store) về kệ và mở sẵn ngăn của theme tương ứng.
- Kiểm chứng: UI5-T1-01..31 (4 file mới) + UI5-T2-01..02 (pipeline); sửa-khóa có kiểm soát §4.3-E1 (Nhóm A + B1–B3, mutant M-E1 đỏ ở 29 ca) và §4.3-E2 (đảo vai đĩa/icon, T1-14 xanh với 8 số tương phản đo tại máy, 4 mutant bắt buộc đỏ + 1 mutant tương đương); 13 golden §5.1 sinh tại VM theo lệ môi trường golden; cổng `check_e_step.sh UI-5`; dòng ci.yml UI-5 áp qua Chrome của Paul theo lệ 13/12. Điểm treo WID-PS-05 (refreshSignal không còn bề mặt tương ứng ở §2.7) chờ phán quyết trên issue #2. §6.1 ma trận giả lập + §6.2 nghiệm thu A23 (15 tranh focal + PSS) chạy sau merge, không chặn merge.
- Hàng đợi sau bước này: **erratum-2 UI-3.1** (ngang tranh to hơn — contract đã merge ở PR #149, còn PR test + feat); **mode select** — §0.5(b) đã TÁCH khỏi WORDS-1; **trần cache + evict** — §0.5(c) đã TÁCH; **SOUND-1** sau khi xong hết phần UI.

**Erratum-2 UI-3.1. Tranh ngang to hơn: cụm nút vào đáy cột phải**
- Ở nhánh ngang hai cột, cụm nút (Play again → Back to themes — nguyên hai widget, thứ tự và callback) rời dải ghim đáy toàn bề ngang vào ĐÁY CỘT PHẢI: cột phải thành hai tầng (tầng trên = tên → truyện → Time trong SingleChildScrollView riêng, là con Expanded được co tới 0; tầng dưới = cụm nút, không mang đệm 8/24 của dải, cạnh dưới Back to themes trùng cạnh dưới vùng nội dung sau padding dưới 16 dp); cụm nút ngoài vùng cuộn của cột phải và ngoài mọi lớp Listener bỏ qua nghi thức (hộp tranh + tầng chữ vẫn nằm trong Listener). Vùng nội dung ngang thành toàn bộ chiều cao thân dưới AppBar (regionHeight 192 → 328 ở 856×384) nên hộp tranh 404×152 → 404×288, render 1600×1216 ≈ 379×288 (75% chiều cao màn); kích thước hộp lấy từ hàm thuần `completionLandscapeBoxSize(body)` (rộng = body.width × 0,5; cao = max(0, body.height − 40)), nhánh ngang gọi thật (cổng grep gác). Khi `image == null` cột trái giữ bề rộng 50% không vẽ hộp, nút vẫn neo cùng mốc đáy vùng nội dung. Nhánh cột đơn giữ nguyên từng byte: dải nút toàn bề ngang + luật hộp 50% vùng cuộn + golden dọc nguyên byte; predicate `completionUsesTwoColumns` không đổi một ký tự.
- Kiểm chứng: UI31-T1-17/T1-18 sửa khóa + UI31-T1-21..24 cộng mới (T1-24 ở file riêng `test/ui/completion_landscape_box_size_test.dart`) theo §4.5; 2 golden ngang khóa lại ngay ở PR test theo lệ môi trường golden; cổng `check_e_step.sh UI-3.1` cộng assert hiện diện T1-21..24 + assert grep lời gọi hàm (§4.5-B), không nới assert cũ; toàn suite xanh hai lượt độc lập; diff `test/` + tests.lock giữa PR test và PR feat RỖNG. §6.2 bổ sung sau merge (không chặn merge): nghiệm thu A23 ngang thường + masterpiece trên bố cục mới + một lượt spot-check PERF ở ngang; cổng PERF không mở lại.
- Hàng đợi sau bước này: **mode select** — §0.5(b) đã TÁCH khỏi WORDS-1 (giữ nguyên vị trí trong hàng đợi); **trần cache + evict** — §0.5(c) đã TÁCH (giữ nguyên vị trí trong hàng đợi); **SOUND-1** sau khi xong hết phần UI.

**Rủi ro S4:** lộ keystore. Tên sự kiện analytics không thống nhất. Tên sự kiện phải chốt trong contract.

---

## 3. Quy ước và tách quyền

**Nhánh**
- Nhánh làm việc hiện tại: `claude/eloquent-keller-gow6de`.
- Mỗi contract một nhánh con, ví dụ `feat/S1-04-jigsaw-drag`.
- Nhánh của người viết test, ví dụ `test/S1-04`, được merge trước và có duyệt của người.

**Commit**
- Conventional Commits kèm ID contract: `feat(S1-04): snap pieces within tolerance [ENG-J-02, IT-J-01]`.
- Các loại: `feat | fix | test | chore | docs | perf`.

**Tên**
- File: `snake_case.dart`.
- Test ID: `<LỚP>-<FEATURE>-<số>`, với LỚP là `ENG`, `UNIT`, `WID`, `GLD`, `IT`, `E2E` hoặc `PERF`. Mỗi ID nằm trong tên test (`test('ENG-J-02 snaps within tolerance', ...)`) để Evaluator tìm được bằng grep.
- ID hình: `<theme>_<level>_<nn>`, khớp với manifest.

**Khóa file test, bốn lớp**
1. **Lớp agent:** cấu hình quyền của phiên Generator chặn ghi vào `test/**`, `integration_test/**`, `.maestro/**`, `test_driver/**`, `harness/thresholds.yaml`, `harness/ux_rubric.md`, `harness/tests.lock`, `config/**`, `content/**`.
2. **Lớp git:** `tests.lock` lưu sha256. `verify_tests_lock.sh` chạy trong CI và pre-commit. Lệch hash thì fail.
3. **Lớp GitHub:** CODEOWNERS giao các đường dẫn trên cho James và Paul. Branch protection bắt buộc review của code owner.
4. **Lớp quy trình:** Evaluator chạy ở phiên riêng, chỉ đọc mã nguồn. Evaluator chỉ ghi vào `harness/progress.md` và `harness/reports/`. Generator không tự chấm.

Quyền truy cập và CODEOWNERS do người thiết lập. Không agent nào tự mở quyền cho agent khác.

**Môi trường sinh golden (lệ từ erratum UI-3.1, 14/12/2026)**
Golden chỉ được sinh (và chỉ được dùng làm bằng chứng cổng cho ca golden/so ảnh) trong môi trường mà TOÀN BỘ golden đã khóa của repo đang xanh tại thời điểm sinh — hiện là VM worktree của phòng, khớp CI. Trước khi sinh: chạy toàn bộ ca golden hiện có trong môi trường đó, phải xanh hết; ghi vào progress `flutter --version`, máy sinh, sha256 file proto. PC Paul chỉ dùng để đẩy nhị phân qua git (worktree `core.autocrlf=false`, `core.eol=lf`); kết quả chạy golden trên PC không có giá trị bằng chứng. Sau khi đẩy: `verify_tests_lock` trên head remote phải OK (xác nhận blob remote khớp băm đã khóa).

---

## 4. Những việc Muse KHÔNG được làm

1. Không thêm, sửa hay xóa gì trong `content/` hoặc `manifest.json`. Không thêm ảnh chưa qua validator và chưa được Paul duyệt contact sheet. Không dùng ảnh NASA hay Wikimedia, kể cả làm ảnh giữ chỗ.
2. Không sửa file test, file lock, rubric, thresholds. Không thêm `skip:` hay `@Tags(['flaky'])` để vượt cổng. Không hạ ngưỡng coverage.
3. Không hardcode giá, product ID, ngưỡng 75%, dung sai hút, số hình miễn phí hay cờ Random. Tất cả lấy từ config hoặc RevenueCat.
4. Không tạo sản phẩm trên store, không upload build, không động vào keystore, không commit secret (secret key RevenueCat, `key.properties`, `google-services.json` có key nhạy cảm).
5. Không thêm nền tảng web hay desktop, không dùng Playwright, không thêm ngôn ngữ ngoài tiếng Anh.
6. Không làm quá một feature trong một sprint. Không refactor ngoài phạm vi contract.
7. Không gọi LLM chấm UX khi cổng tất định còn fail. Không vượt trần $300. Cập nhật `cost_ledger.csv` sau mỗi vòng.
8. Không bật gói cấp 2–5 trong app.
9. Không thêm SDK theo dõi hay quảng cáo.

---

## 5. Khi nào Muse phải dừng và hỏi người

**Hỏi Paul**
- Package name (applicationId) và bundle ID.
- Keystore.
- Product ID và entitlement ID của RevenueCat.
- Tài khoản tester và kết quả trên máy thật.
- Duyệt contact sheet.
- Xác nhận quy định Closed Testing tại thời điểm nộp.

**Đã trả lời bởi James (issue #2, Paul đã duyệt)**
- Cổng 75%: tính theo số hình thực tế của cấp (25 → 19, 10 → 8). Tầng miễn phí không áp cổng.
- Cổng tính cả hai chế độ chơi.
- Analytics: Firebase Analytics. **[Thay thế 18/12/2026: bỏ toàn bộ, contract NO-ANALYTICS-1.]**
- Nội dung trả phí: soft launch (50 hình) và tầng miễn phí đóng gói sẵn trong app. Cấp 2–5 tải về sau khi mua bằng Play Asset Delivery (Android) và on-demand resources (iOS), entitlement của RevenueCat quyết định pack nào được tải.

**Hỏi James (còn mở)**
- Đổi schema drift sau khi đã phát hành.
- Mọi thay đổi với file test hoặc ngưỡng.

**Theo quy định harness**
- Cùng một lỗi FAIL hai lần: dừng.
- 3 vòng FAIL trên một contract: dừng.
- Chi phí đạt 80% trần ($240): báo trước.
- Kiểm thử tất định không ổn định (flaky trên emulator): báo người, không tự nới.

**Khi có mâu thuẫn**
- Contract mâu thuẫn với bối cảnh đã chốt.
- Cần thêm quyền Android mới (INTERNET đã có; các quyền khác phải hỏi).
- Kích thước AAB vượt khoảng 150 MB.

---

## 6. Rủi ro kỹ thuật Flutter: kéo–thả và ảnh lớn trên máy Android yếu

**Ảnh và bộ nhớ**
- Ảnh gốc có cạnh ngắn ≥ 2048 px. Một ảnh 2048×3072 RGBA tốn khoảng 25 MB RAM sau khi giải mã. **Không ship ảnh gốc.**
- Pipeline xuất thêm `play.webp` (cạnh dài khoảng 1600 px, chất lượng khoảng 85) và `thumb.webp` (khoảng 320 px).
- Khi nạp, dùng `ResizeImage` hoặc `cacheWidth` theo kích thước bảng × `devicePixelRatio`, có trần (ví dụ 1440 px).
- Lưới chọn chủ đề chỉ dùng thumb.
- Đặt `PaintingBinding.instance.imageCache.maximumSizeBytes` khoảng 64–100 MB. Gọi `evict` ảnh khi rời màn chơi.
- **Không cắt ảnh thành 36 ảnh con.** Giải mã một `ui.Image` duy nhất, rồi vẽ từng mảnh bằng `canvas.drawImageRect(src, dst)` trong `CustomPainter`. Hình răng cưa (nếu có) dùng `clipPath` cache sẵn theo mảnh.
- Cách đo: `adb shell dumpsys meminfo <pkg>` khi đang chơi 6×6. Mục tiêu: Total PSS dưới khoảng 250 MB trên máy 2–3 GB RAM. Ghi số vào progress.

**Kéo–thả**
- Không dùng 36 `Draggable` lồng `DragTarget` và rebuild cả cây. Thay vào đó dùng một `Listener` hoặc `GestureDetector` trên toàn bảng. Vị trí mảnh nằm trong `ValueNotifier`. Mảnh đang kéo bọc `RepaintBoundary` và di chuyển bằng `Transform.translate`, nên khi kéo chỉ một layer repaint.
- Hit test tự làm bằng engine: tìm mảnh trên cùng theo z-order.
- Bỏ qua pointer thứ hai khi đa chạm.
- **Cử chỉ hệ thống Android:** vuốt mép để Back có thể cướp thao tác kéo gần mép màn hình. Chừa lề khoảng 24 dp, hoặc dùng `SystemGestureExclusion` qua platform channel (chỉ có từ Android 10, hệ thống giới hạn khoảng 200 dp mỗi cạnh).
- **Khay mảnh cuộn được** xung đột với kéo. Kéo mảnh bắt đầu bằng long-press, hoặc phân hướng (cuộn ngang, kéo mảnh lên trên). Chạm-chọn-chạm-đặt là đường dự phòng luôn có.
- **Impeller** là mặc định trên Android mới, nhưng một số GPU đời cũ có lỗi driver. Thử trên máy thật cả `--enable-impeller` và `--no-enable-impeller`. Nếu có lỗi, ghi model máy vào progress và hỏi James trước khi tắt Impeller trong manifest.

**Cách đo hiệu năng**
- Chỉ đo ở **profile mode**. Dùng `IntegrationTestWidgetsFlutterBinding.traceAction` bao quanh kịch bản kéo 20 mảnh trên lưới 6×6. Dùng `integrationDriver(responseDataCallback: ... writeResponseData)` để xuất timeline summary.
- Emulator chỉ dùng để xem xu hướng. **Cổng p90 < 16 ms chốt trên máy thật cấu hình thấp** (Paul chọn một máy chuẩn, ví dụ Android Go hoặc máy 2–3 GB RAM). Ghi model máy vào `thresholds.yaml`.
- Nếu CI chỉ có emulator: đặt cổng emulator tách riêng, ghi rõ là "indicative" trong contract. Không trộn với cổng trên máy thật.
- Theo dõi thêm thời gian từ lúc chạm hình đến lúc ảnh hiện lên (mục tiêu dưới 500 ms trên máy chuẩn), đo bằng `Timeline` hoặc `Stopwatch` trong perf test.

**Golden và layout**
- Golden phụ thuộc font và nền tảng. Chỉ chạy trên Linux CI, font đóng gói, tắt animation.
- Test tràn layout phải chạy ở cả 200% chữ lẫn màn hẹp 320 dp. Tràn thường chỉ hiện khi gặp cả hai.

**Kích thước app**
- 125 hình × (play khoảng 350 KB + thumb khoảng 30 KB) ≈ 48 MB. Soft launch với 50 hình thì ổn.
- Khi thêm cấp 2–5 sẽ phải chọn tải về sau khi mua hay đóng gói sẵn. Đây là quyết định của James (mục 5).

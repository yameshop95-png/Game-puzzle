# Contract SPLASH — Màn chào PaperFoxtail khi mở app (v11)

**Trạng thái: CHỜ DUYỆT.** Opus chưa soát điều khoản §2 và cổng mới.
Paul chưa duyệt §0. Chưa duyệt §0 thì PR #157 chưa đủ điều kiện merge.

Bản này do Claude viết thay phòng build ngày 16/12/2026, theo yêu cầu
của James. Điều khoản §2 lấy đúng theo đề xuất trên issue #2
(comment 7759658998, 16/12/2026 04:51 UTC, "cách 1: đưa vào contract,
không lách cổng").

## §0 — Quyết định trình Paul

### 0.1 Đã chốt (ghi lại, không mở lại)
- Hoạt ảnh v11 với âm A (`assets/audio/sfx/splash_sting_a.ogg`), chốt
  ngày 15/12/2026.
- Ba mục CHỈNH của bản soát Opus (issue #2, comment 7750872708) đã áp
  trên PR #157:
  - CHỈNH-1: màu nền giấy lấy từ token `PaperFoxTokens.light.surface`.
  - CHỈNH-2: âm thanh đi qua `lib/services/splash_sound.dart`
    (`AndroidAudioFocus.none`, `game` / `sonification`); không thêm
    method vào `SoundService`.
  - CHỈNH-3: `MyApp.showSplash` mặc định `false`; chỉ hai điểm vào app
    (bản thật và bản fake store debug) bật lên.
- Chạm để bỏ qua (James, 16/12/2026): lần mở app đầu tiên **không** cho
  bỏ qua; từ lần mở thứ hai trở đi chạm để bỏ qua. Cờ `splash_seen`
  lưu qua `ProgressDao.setSetting` (bảng settings key-value sẵn có,
  không đổi schema), chỉ ghi sau khi màn chào chạy hết lần đầu.

### 0.2 Điều khoản trình duyệt
- §2 (màu mặt nạ alpha) và cổng `SPLASH` mới trong
  `tool/check_e_step.sh` (§5).

### 0.3 Còn mở, chưa thuộc contract này
- Thời điểm `_soundService.start()` chạy so với màn chào (erratum cho
  SOUND-1 §2.4.1).
- Tần suất hiện màn chào, giảm chuyển động (reduced motion), Semantics,
  dark mode.
- Dòng nguồn gốc cho `splash_sting_a.ogg` (CC0, tự tổng hợp; Paul xác
  nhận). Không đưa vào `lufs_report`.
- Cổng PERF trên A23 và bộ test cho màn chào.

## §1 — Phạm vi file
- `lib/features/splash/paperfox_splash.dart`
- `lib/features/splash/splash_gate.dart`
- `lib/services/splash_sound.dart`
- `lib/services/splash_settings_store.dart`
- `assets/splash/` (gồm `splash_v11.json`) và
  `assets/audio/sfx/splash_sting_a.ogg`

## §2 — Màu: ngoại lệ có tên cho mặt nạ alpha
- Hai màu mặt nạ alpha trong `_card` của
  `lib/features/splash/paperfox_splash.dart` là **ngoại lệ có tên**.
  Chỉ dùng kênh alpha cho `BlendMode.dstIn`, không phải màu thiết kế.
- Viết đúng dưới dạng, mỗi dòng đúng một lần:
  - `const white = Color.fromARGB(255, 255, 255, 255); // alpha mask only`
    (mặt nạ đặc)
  - `const clear = Color.fromARGB(0, 255, 255, 255); // alpha mask only`
    (mặt nạ trong suốt)
- Cổng màu của `check_e_step.sh` (UI-1, UI-3.1, UI-5 và SPLASH) liệt kê
  rõ hai dòng này là ngoại lệ có tên, so khớp theo file và nguyên văn
  dòng. Không nới mẫu grep chung của UI-1.
- Ngoài hai dòng này, cấm mọi màu viết cứng khác trong `lib/features/`,
  kể cả viết qua `Color.fromARGB(`, `Color.fromRGBO(` hay `Color(` với
  số.
- Độ mờ biến thiên của mặt nạ lấy từ chính ngoại lệ
  (`white.withValues(alpha: ...)`), không thêm màu mới. Paint vẽ ảnh
  giữ màu mặc định của `Paint` và chỉ đặt alpha.

## §5 — Cổng
`tool/check_e_step.sh SPLASH` (chạy trong CI, bước S4/UI):
1. Các file ở §1 và contract này tồn tại.
2. `features_raw_colour_gate`: mẫu grep UI-1 giữ nguyên; thêm bắt
   `Color.fromARGB(` / `Color.fromRGBO(` / `Color(<số>` dưới
   `lib/features/`, chỉ cho qua hai dòng ở §2.
3. Mỗi dòng ngoại lệ có mặt đúng một lần trong file.
4. Không import `package:audioplayers` dưới `lib/features/`.
5. Không có giá viết cứng trong `lib/` (cổng S3 thường trực).

UI-1, UI-3.1 và UI-5 gọi cùng `features_raw_colour_gate` thay cho dòng
grep cũ.

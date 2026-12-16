# Contract SPLASH — Màn chào PaperFoxtail khi mở app (v11)

**Trạng thái: CHỜ OPUS SOÁT LẠI VÀ PAUL DUYỆT §0.** Opus đã soát hai
vòng trên issue #2: vòng 1 (comment 7760022679), các CHỈNH đã áp ở
commit `368ee3d`; vòng 2 (comment 7760577115, soát trên head
`368ee3d`), các CHỈNH đã áp ở commit `39c3555d`. Chưa duyệt §0 thì PR
#157 chưa đủ điều kiện merge.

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
- Tần suất, chạm bỏ qua và tiếng (phán Paul, sổ SPLASH 16/12/2026):
  - Lần mở app đầu tiên: chạy trọn bản dài 7,9 s có sting
    `splash_sting_a.ogg`; **không** cho chạm bỏ qua.
  - Từ lần mở thứ hai: chỉ hiện logo tĩnh ~1,2 s, **không** phát
    sting; chạm để bỏ qua luôn bật.
  - Sting chỉ phát ở lần chạy bản dài. Công tắc Âm thanh tắt thì bản
    dài chạy không tiếng.
  - Cờ `splash_seen` lưu qua `ProgressDao.setSetting` (bảng settings
    key-value sẵn có, không đổi schema), ghi khi bản dài chạy hết
    (lần đầu không có đường bỏ qua). Lỗi tải asset thì vào game ngay
    và không ghi cờ.
  - Nhạc nền chỉ bắt đầu sau khi bản dài hoặc logo tĩnh kết thúc
    (erratum SOUND-1 §2.4.1). Khi `showSplash == false` (mọi test),
    nhạc vẫn bắt đầu post-frame như SOUND-1 §2.2.4.
  - Nút xem lại màn chào trong Settings: để sau.

### 0.2 Điều khoản trình duyệt
- §2 (màu mặt nạ alpha) và cổng `SPLASH` mới trong
  `tool/check_e_step.sh` (§5).

### 0.3 Còn mở, chưa thuộc contract này
- Giảm chuyển động (reduced motion), Semantics, dark mode.
- Cổng PERF trên A23.

## §1 — Phạm vi file
- `lib/features/splash/paperfox_splash.dart`
- `lib/features/splash/splash_gate.dart`
- `lib/services/splash_sound.dart`
- `lib/services/splash_settings_store.dart`
- `assets/splash/` (gồm `splash_v11.json`) và
  `assets/audio/sfx/splash_sting_a.ogg`
- `lib/app.dart`, `lib/main.dart`, `lib/main_fake_store.dart` (gắn màn
  chào, thời điểm khởi động nhạc)
- Test ở §4

### 1.1 Giao diện mà test §4 dựa vào
- `SplashGate(child, fullIntro, sound, soundEnabled, onSplashFinished,
  onPlayedThrough, bundle)`; `fullIntro` (bắt buộc) thay cho
  `allowTapToSkip` cũ. `true`: bản dài `SplashMode.full`, sting khi
  `soundEnabled`, không chạm bỏ qua, gọi `onPlayedThrough` khi chạy
  hết. `false`: logo tĩnh `SplashMode.still` trong
  `splashStillDuration` (1200 ms), không sting, chạm bỏ qua, không gọi
  `onPlayedThrough`. `onSplashFinished` gọi đúng một lần khi màn chào
  kết thúc, bất kể đường nào.
- `MyApp`: `showSplash` (mặc định `false`), `splashSound`,
  `splashSeenBefore` (mặc định `false`), `splashBundle`.
- `bundle` (`PaperFoxSplash`, `SplashGate`) và `MyApp.splashBundle` là
  seam test: null thì đọc `rootBundle`; hai điểm vào app không truyền.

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
  kể cả viết qua `Color.from(`, `Color.fromARGB(`, `Color.fromRGBO(` hay `Color(` với số (kể cả khi đối số xuống dòng).
- Độ mờ biến thiên của mặt nạ lấy từ chính ngoại lệ
  (`white.withValues(alpha: ...)`), không thêm màu mới. Paint vẽ ảnh
  giữ màu mặc định của `Paint` và chỉ đặt alpha.

## §3 — Nguồn gốc asset tiếng (Paul xác nhận CC0 khi duyệt §0)
| Asset | Tác giả | Giấy phép | sha256 | Thời lượng | Định dạng | LUFS / true peak |
|---|---|---|---|---|---|---|
| `assets/audio/sfx/splash_sting_a.ogg` | Tự tổng hợp bằng `make_sting_v11.py` (sha256 `0fdd6eaa92313873…`; sóng sin + nhiễu lọc, không dùng mẫu thu) | CC0 1.0 (nguyên văn `SOUND-LICENSE-v11.txt`) | `7539fdeaaac0337b72ee337ff65956d59beb01b42ac88961244b3099e6b7aaef` | 7,906 s | OGG Vorbis 48 kHz stereo | −22,3 LUFS / khoảng −6,2 dBFS (SFX đã duyệt tai, không loudnorm) |

Không đưa vào `assets/audio/lufs_report.txt` (cổng SOUND-1 đòi đúng 3 dòng `sfx`).

## §4 — Test
- `test/features/splash/splash_gate_test.dart`: SPLASH-T1-02 (lần đầu:
  bản dài có sting, chạm không bỏ qua, báo chạy hết ở cuối), T1-03
  (lần sau: logo tĩnh, không sting, chạm bỏ qua được), T1-04 (logo tĩnh
  tự kết thúc sau ~1,2 s, không tính là chạy hết), T1-05 (lỗi asset:
  vào game ngay, không chạy hết, không tiếng).
- `test/app_shell/splash_shell_test.dart`: SPLASH-T1-01 (`showSplash`
  mặc định tắt: không màn chào, nhạc khởi động post-frame như cũ),
  T1-06 (lần đầu: nhạc chờ hết bản dài, chạy hết thì ghi
  `splash_seen`), T1-07 (nhạc chỉ bắt đầu khi màn chào kết thúc; lỗi
  asset kết thúc ngay và không ghi `splash_seen`).
- Hai file trên vào `harness/tests.lock`; không test SOUND-1 nào bị sửa.

## §5 — Cổng
`tool/check_e_step.sh SPLASH` (chạy trong CI, bước S4/UI):
1. Các file ở §1 và contract này tồn tại.
2. `features_raw_colour_gate`: mẫu grep UI-1 giữ nguyên; thêm bắt
   `Color.from(` / `Color.fromARGB(` / `Color.fromRGBO(` / `Color(<số>` hoặc `Color(` cuối dòng dưới
   `lib/features/`, chỉ cho qua hai dòng ở §2.
3. Mỗi dòng ngoại lệ có mặt đúng một lần trong file.
4. Không import `package:audioplayers` dưới `lib/features/`.
5. Không có giá viết cứng trong `lib/` (cổng S3 thường trực).

UI-1, UI-3.1 và UI-5 gọi cùng `features_raw_colour_gate` thay cho dòng
grep cũ.

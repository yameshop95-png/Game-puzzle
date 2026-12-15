# Contract SOUND-1 — Âm thanh: tiếng hiệu ứng, nhạc nền, hai công tắc Settings

Bước **SOUND-1** đưa âm thanh vào game theo đúng nội dung Paul
đã chốt: bộ ba tiếng hiệu ứng đã duyệt bằng tai (P1 đặt mảnh
đúng, C2 hoàn thành thường, M1 hoàn thành masterpiece; ghép
sai thì im lặng), nhạc nền luân phiên 10 bản cổ điển CC0/PD
đã khóa sổ, và hai công tắc riêng **Nhạc** / **Âm thanh**
trong Settings. Qua **cổng thiết kế Opus**: verdict cổng
`7729463294` (CHỈNH-1 về thước đo dung lượng SA-RL-6,
CHỈNH-2 về điểm móc chime — cả hai đã áp vào gói thiết kế)
và verdict soát lại cổng (đăng trên issue #2, hồ sơ phòng
`~/workspace/puzze-game/sound1-design-2026-12-15/`) với ba
điều kiện chốt cổng; contract này thi hành cả ba điều kiện
đó (xem §0.3). Mọi số/code trong contract này audit tại
main `c0f27fb8bdb860dba1d34e3299bce907eb167e5f` trong
worktree `sound1-contract`. Các sự kiện và nguồn liệt kê ở
§9.5; những gì chưa có nguồn nằm ở §9.3 và **không** được
viết thành đặc tả trong §2. Các điểm phòng phải tự quyết vì
nguồn không cho sẵn được kê khai tại §0.4 — Paul duyệt §0
là duyệt luôn các điểm đó.

Hàng đợi: SOUND-1 đứng sau toàn bộ phần UI (UI-5 + erratum-2
UI-3.1 đã merge), trước SPLASH và PLAY-1, hướng tới build
Closed Testing ~21/12/2026 (thứ tự Paul chốt tại điều phối
15/12/2026).

## §0 — Quyết định trình Paul

### 0.1 Phạm vi đã chốt từ trước (không mở lại ở PR này)

1. **Ba tiếng hiệu ứng** (cả ba CC0, file gốc đầy đủ đã có
   trong tay, Paul duyệt bằng tai 14/12/2026 21:54–21:56
   AEDT; hồ sơ `sound1-sourcing-2026-12-14/SOURCES.md`):
   - Đặt mảnh đúng: **P1** — Kenney *Interface Sounds*
     `glass_001.ogg` (OGG Vorbis, 0,278 s). Ghép sai =
     **im lặng** — không tiếng phạt, không rung.
   - Hoàn thành thường: **C2** — Fupi *Win Jingle* bản
     grand piano (cùng trang nguồn với M1).
   - Hoàn thành masterpiece: **M1** — Fupi *Win Jingle*
     bản strings — cùng giai điệu với C2.
2. **Nhạc nền:** luân phiên 10 bản cổ điển CC0/PD đã khóa
   sổ (Bach ×2, Chopin ×4, Satie Gymnopédie No.1, Schumann
   Träumerei, Beethoven Pathétique II, Liszt Consolation
   No.3), tổng 2.552,3 giây ≈ 42,5 phút, đã chuẩn hoá
   −20 LUFS (một bản lệch — xem §2.7). Không nhạc AI,
   không nguồn ngoài danh sách này. Chính sách giấy phép
   **CC0/Public Domain only** (Paul chốt 13/12/2026).
3. **Settings:** hai công tắc riêng — **Nhạc** và **Âm
   thanh** (SFX) — cộng vào màn Settings hiện có.
4. **Ngoài phạm vi (ghim cứng):** không rung (haptics);
   không tiếng cho thao tác UI khác (chạm nút, mở ngăn…);
   không tiếng theo từng token ở chế độ Words (§2.3.3);
   không màn hình ghi công; không thanh trượt âm lượng;
   không thêm/bớt sự kiện analytics (bảng đã khóa của
   S4-01 giữ nguyên); không nâng cấp AGP/Kotlin/Flutter
   trong bước này (§2.1.3).

### 0.2 Nguyên văn phán của Paul — Q2–Q8 và bitrate (cơ chế xác nhận của chính Paul)

Verdict soát lại cổng yêu cầu phán Q2–Q8 và bitrate phải
được **chính Paul xác nhận**, và chấp nhận cách đưa nguyên
văn các phán vào §0 của contract này để Paul duyệt trong
lời duyệt §0 thống nhất. Dưới đây là **nguyên văn** bản
ghi phán của Paul (phòng build ghi tại
`~/workspace/puzze-game/sound1-design-2026-12-15/PAUL-RULINGS.md`;
Paul phán qua options trong phòng build lúc 20:15 AEDT
15/12/2026, bitrate lúc 20:16 AEDT 15/12/2026 sau khi nghe
mẫu A/B). **Paul duyệt §0 của contract này trên đúng head
= Paul tự xác nhận các phán dưới đây.**

> Paul chốt **toàn bộ Q2–Q8 theo đề xuất** đã trình (đề
> xuất của Opus + phòng trong verdict 7729463294 và bản
> trình của phòng):
>
> - **Q2:** Nhạc nền chạy mọi màn, trừ khi app xuống nền.
> - **Q3:** Thứ tự luân phiên cố định; lưu chỉ số bản đang
>   phát (tất định, không random seed).
> - **Q4:** Mặc định lần đầu: bật cả Nhạc và Âm thanh.
> - **Q5:** Chime hoàn thành nổ ở **t=0** (ngay khi màn
>   hoàn thành hiện).
> - **Q6:** Xác nhận Words **không** có tiếng P1 theo từng
>   token (Words chỉ chấm khi hàng đầy); C2/M1 vẫn áp cho
>   Words qua CompletionScreen.
> - **Q7:** Mỗi lần thả của người chơi chỉ phát **một**
>   P1, kể cả khi mảnh swap bị đẩy về đúng nhà.
> - **Q8:** Màn hoàn thành: nhạc **duck xuống 0,3**, không
>   dừng hẳn.
>
> **Bitrate nhạc — PAUL PHÁN (20:16 AEDT 15/12/2026, sau
> khi nghe mẫu A/B): chốt Vorbis ~96 kbps** (mẫu: Chopin
> Op. 9 No. 2, đoạn 5–35 s, hai bản ngang LUFS; file
> trong thư mục thiết kế kèm hash).

Q1 (thư viện **audioplayers**) đã đạt tại verdict cổng
`7729463294`, không thuộc phần phán này — xem §2.1.

### 0.3 Điều kiện chốt cổng đã thi hành trong contract này

Verdict soát lại cổng đặt ba điều kiện; cả ba được thi
hành ngay trong PR contract này:

1. **Bảng nguồn gốc 13 dòng đầy đủ:** là **Phụ lục A**
   của contract này — file
   `harness/contracts/SOUND-1-provenance.md` đi cùng PR
   (mỗi dòng: asset, tác giả/người thu, URL trang nguồn,
   nguyên văn thẻ giấy phép **của bản thu**, tên file PDF
   bằng chứng, sha256 gốc, sha256 bản chuẩn hoá, thời
   lượng, LUFS đo lại). Tóm tắt 13 dòng ở §2.7.1. Trang
   OpenGameArt *Win Jingle* phủ cả C2 và M1 (12 trang
   nguồn / 13 asset) — ghi rõ trong phụ lục.
2. **Phần gói đã sửa (§2.2 và §2.4c của gói thiết kế,
   nguyên văn sau CHỈNH-1/CHỈNH-2):** đăng lại nguyên văn
   tại §0.3.1 dưới đây để Opus đối chiếu. Nội dung tương
   ứng cũng nằm trong §2 của contract này (§2.7 dung
   lượng, §2.3.2 điểm móc chime) — với hai cập nhật của
   verdict soát lại đã thi hành: bitrate 96 kbps theo
   phán của Paul (nhạc ≈ 31 MB) nên **trần asset âm
   thanh là 35 MB** (không phải 45 MB như gói đã sửa) và
   ước tải về sau SOUND-1 ≈ 71,4 + 31 ≈ **102 MB** trên
   trần SA-RL-6 150 MB; hai giá trị t=0 / duck 0,3 nay là
   **phán của Paul** (§0.2) nên contract ghi cứng chúng
   là hợp lệ.
3. **Paul tự xác nhận Q2–Q8 + 96 kbps:** qua lời duyệt
   §0 của chính Paul trên PR contract này (§0.2).

Hai mục bắt buộc khác của verdict (không chặn cổng thiết
kế, bắt buộc trong contract): **audio focus** — đặc tả
tại §2.5; **cổng trần asset trong thresholds +
check_e_step** — đặc tả tại §2.7.4 và §7.3, cài ở PR feat.

#### 0.3.1 Nguyên văn phần gói thiết kế đã sửa (để Opus đối chiếu CHỈNH-1/CHỈNH-2)

Đoạn §2.2 của gói thiết kế sau CHỈNH-1 (nguyên văn):

> **Dung lượng: +≈41 MB** (10 bản nhạc OGG Vorbis
> ~128 kbps từ bản gốc; SFX ~0,16 MB). Thước đo cổng
> phát hành SA-RL-6 là kích thước tải về `bundletool
> get-size total` MAX (trần 150 MB), không phải kích
> thước file APK/AAB: main `c0f27fb8` đo 71,4 MB → ước
> ~112 MB sau SOUND-1 (OGG đã nén, không giảm thêm khi
> đóng gói), còn ~38 MB đệm. Phòng đề xuất trần cổng
> asset âm thanh 45 MB, và ghi rõ phần đệm còn lại thấp
> hơn ước lượng tăng nội dung tranh cấp 2–5 (MUSE_STEPS:
> 125 hình ≈ 48 MB), nên SOUND-1 chiếm trước phần ngân
> sách mà quyết định "đóng gói sẵn hay tải sau khi mua"
> (mục 5, của James) cần.

Câu §2.4(c) của gói thiết kế sau CHỈNH-2 (nguyên văn):

> Chime trong `CompletionScreen.initState` — một điểm
> cho cả hai mode; thời điểm nổ (t=0 hay mốc mộc 600 ms)
> theo phán Q5, xử lý nhạc nền ở màn hoàn thành (duck
> 0,3 hay dừng) theo phán Q8 — phương án đề xuất của
> phòng: t=0, duck 0,3;

(Lưu ý đối chiếu: con số 128 kbps / 45 MB / ~112 MB trong
hai trích đoạn trên là trạng thái của gói **trước** phán
bitrate 96 kbps của Paul và lưu ý của verdict soát lại;
trạng thái cuối cùng có hiệu lực là §0.2 + §2.7 của
contract này: 96 kbps, trần 35 MB, ước tải về ~102 MB.)

### 0.4 Các điểm phòng tự quyết khi viết contract (kê khai để Paul/Opus phán)

Nguồn (gói thiết kế + verdict) không cho sẵn các điểm sau;
phòng quyết như sau và kê khai — duyệt §0 là duyệt các
điểm này:

1. **Đường dẫn + tên file asset** (§2.7.2): nhạc tại
   `assets/audio/music/<slug>.ogg` với slug theo đúng tên
   file gốc trong hồ sơ nguồn gốc; SFX tại
   `assets/audio/sfx/p1_place.ogg`, `c2_complete.ogg`,
   `m1_masterpiece.ogg`. Thứ tự luân phiên cố định (Q3) =
   thứ tự dòng 1–10 của bảng nguồn gốc.
2. **Khoá lưu chỉ số bản nhạc:** cộng khoá
   `music_track_index` vào cùng bảng settings drift
   (cạnh `music_enabled`/`sound_enabled`), giá trị là
   chuỗi số nguyên thập phân; loader đọc trước runApp
   cùng hai khoá công tắc (§2.6).
3. **Nhãn hai hàng công tắc:** `Music` và `Sound effects`
   (tiếng Anh như toàn bộ chữ trong game; đề xuất của gói
   thiết kế §2.7). ValueKey: `settings-music-toggle`,
   `settings-sound-toggle` (§2.6.3).
4. **Hằng âm lượng:** nhạc `0,7`, SFX `1,0` (âm lượng
   tương đối trên nền asset đã chuẩn hoá; đề xuất gói
   §2.6). Duck 0,3 là **hệ số nhân** trên mức nhạc hiện
   tại: mức duck = 0,7 × 0,3 = 0,21.
5. **C2/M1 chuyển mã WAV → OGG** ở bước build (Vorbis
   q5), thuần chuyển định dạng: **không** loudnorm,
   **không** cắt đuôi, không đổi gain — vì phán "SFX
   dùng file gốc đã duyệt tai, không chuẩn hoá lại" áp
   cho nội dung âm thanh; WAV thô 1.001.562 byte/bản
   không đóng gói thẳng. P1 giữ **nguyên byte** file OGG
   gốc. Cổng kiểm thời lượng sau chuyển mã tại §7.3.
6. **Seam kiểm thử hai tầng** (§2.2.3): `SoundService`
   (bề mặt app) + `SoundPlayerBackend` (bề mặt player)
   để test logic service bằng fake backend mà không chạm
   player thật — theo đúng tinh thần tiền lệ fake của dự
   án, mở rộng một tầng vì duck/focus nằm dưới service.
7. **Báo cáo LUFS/độ dài asset** là file văn bản thuần
   `assets/audio/lufs_report.txt` đi cùng asset ở PR
   feat, định dạng ghim tại §2.7.3 — cổng cơ học đọc
   file này thay vì chạy ffmpeg trên CI (máy CI tĩnh
   không có sẵn ffmpeg theo pipeline hiện tại).

## §1 — Hiện trạng đo được (main `c0f27fb8`)

### 1.1 Chưa có tầng âm thanh nào

- `pubspec.yaml`: **không** có thư viện audio nào.
  Dependencies hiện tại: drift, drift_flutter,
  purchases_flutter, firebase_core/analytics… Quy ước
  của dự án: **ghim phiên bản chính xác, không caret**
  (contract S4-01; xem các dòng pin trong pubspec).
- `environment: sdk: ^3.10.0`; dự án build bằng Flutter
  3.50.1 / Dart 3.14.0 (bản đã khóa của harness).
- Android: `minSdk = 24` (android/app/build.gradle.kts
  dòng 43 — firebase_core 5.2.0 yêu cầu), AGP **9.3.1**,
  Kotlin **2.4.20** (android/settings.gradle.kts).

### 1.2 Điểm móc đã kiểm chứng trên code

- **Đặt mảnh (jigsaw):**
  `_JigsawPlayScreenState._resolvePlacement` trong
  `lib/features/jigsaw_play/jigsaw_play_screen.dart` là
  điểm phân giải duy nhất của cả hai đường kéo-thả và
  chạm-đặt, cùng chỗ với `_announce(...)` của S2-04:
  nhánh `result.isCorrect`; nhánh swap
  `result.outcome == PlaceOutcome.swapped &&
  _board.isHome(displaced)` hiện cũng được announce là
  placed correctly; `_fireCompleted` nổ đúng một lần khi
  ván hoàn thành.
- **Words:** `_WordPlayScreenState._pick` trong
  `lib/features/word_play/word_play_screen.dart` chỉ chấm
  khi hàng đáp án đầy (`_validator.check(next.answer)`);
  **không tồn tại** sự kiện đúng/sai theo từng token.
- **Hoàn thành:** cả hai handler của shell —
  `_onPuzzleCompleted` (jigsaw) và `_onWordCompleted`
  (words) trong `lib/app.dart` — đều `pushReplacement`
  sang `CompletionScreen(... isMasterpiece:
  asset.masterpiece ...)`. `CompletionScreen`
  (`lib/features/completion/completion_screen.dart`) có
  một AnimationController duy nhất: thường
  `ritualTotalMs = 1800`, masterpiece
  `masterpieceRitualTotalMs = 2800`; chạm vào màn hình =
  bỏ qua nghi thức tới trạng thái cuối; tier hiện khóa
  `configuredTier = crossFade`. Constructor của màn đã
  có tiền lệ tham số tuỳ chọn (`onPlayAgain`,
  `bestSeconds` deprecated) — thiếu thì hành vi cũ giữ
  nguyên.
- **Shell chưa có lifecycle observer:** `_MyAppState`
  không trộn `WidgetsBindingObserver`; observer duy nhất
  hiện có nằm trong hai màn chơi (ghi save khi `paused`,
  contract SAVE-1 §2.2).

### 1.3 Cơ chế settings hiện có (dùng lại nguyên mẫu)

- Bảng settings key-value của drift qua
  `ProgressDao.getSetting(key)` / `setSetting(key,
  value)` (`lib/data/progress_dao.dart`,
  `InsertMode.insertOrReplace`) — cùng bảng giữ khoá
  `theme_mode`; thêm khoá mới = **không đổi schema,
  không migration** (contract UI-2 §1).
- Mẫu: `lib/theme/theme_mode_store.dart` — hằng khoá,
  `loadInitialThemeMode(dao)` đọc trước khung hình đầu
  (không bao giờ ném; thiếu/sai → mặc định; không bắn
  analytics), shell ghi ngược qua `_onThemeModeChanged`
  (setState ngay + ghi DAO trong try/catch; ghi hỏng
  không sập app).
- `SettingsScreen`
  (`lib/features/settings/settings_screen.dart`) hiện
  chỉ có nhóm radio Light/Dark/Default, stateless, nhận
  giá trị + callback từ shell qua `_openSettings` (bọc
  `StatefulBuilder` để route tự vẽ lại sau mỗi lần
  chọn), không tự chạm storage (contract UI-2 §0.1/§2
  D5). Hàng radio có node Semantics mang trạng thái
  checked.

### 1.4 Blast radius đã soi

- **Golden Settings tồn tại:** `test/goldens/
  settings_light.png` + `settings_dark.png` đang khóa.
  §2.6.3 ghim cách cộng hai hàng sao cho các golden này
  **giữ nguyên byte** (hàng chỉ hiện khi shell truyền
  tham số mới; các bề mặt bơm độc lập không truyền thì
  bố cục cũ nguyên vẹn).
- Test hiện có đụng các bề mặt này:
  `test/features/settings/settings_screen_test.dart`,
  `test/app_shell/theme_mode_startup_test.dart`, test
  hai màn chơi và màn hoàn thành — §4 ghim test SOUND-1
  vào **file mới**, không sửa test đã khóa (trừ diện
  sửa-khóa §4.3 nếu phát sinh, phải kê khai).
- **Cổng phát hành SA-RL-6** (contract S4-03 §7,
  `tool/check_release_aab.sh` dòng 16–17 và 217–228):
  kích thước tải về `bundletool get-size total` MAX,
  **FAIL nếu MAX > 150 MB**. Số đo trên main `c0f27fb8`
  (verdict cổng `7729463294`, phòng không có đường đọc
  log CI để tự xác minh — ghi đúng là số của verdict):
  AAB 120,8 MB, get-size MAX 74.847.968 byte (71,4 MB).
- `harness/thresholds.yaml` hiện **chưa** có khoá nào
  cho asset âm thanh; `tool/check_e_step.sh` có nhánh
  theo từng bước (UI-3.1, RAMP-1, UI-5…) và chưa có
  nhánh SOUND-1.

## §2 — Đặc tả

### 2.1 Thư viện audio — ghim phiên bản

#### 2.1.1 Bản ghim

- `pubspec.yaml` cộng đúng một dòng dependency:
  `audioplayers: 6.8.1` — **ghim chính xác, không
  caret** (quy ước S4-01 của dự án).
- **Căn cứ tra cứu (15/12/2026, pub.dev):** API chính
  thức `https://pub.dev/api/packages/audioplayers` —
  bản stable mới nhất là **6.8.1**, phát hành
  2026-06-27T13:47:09Z, archive sha256
  `2ba4bb2944baacbdd5372ff8254a8e7feb8c10d7739545e392f5605a8f618745`;
  environment: Dart `^3.6.0`, Flutter `>=3.44.0`. Bản
  7.0.0-dev.0 tồn tại nhưng là **dev pre-release** —
  không đủ điều kiện ghim. Gói nền phân giải theo 6.8.1:
  `audioplayers_android` **5.3.0** (phát hành
  2026-06-22, cùng environment), `audioplayers_platform_interface`
  **7.2.0**. Giấy phép MIT — không vướng ràng
  buộc CC0/PD (ràng buộc đó áp cho asset, không áp cho
  thư viện; verdict cổng đã xác nhận).
- Phía Android của plugin là Kotlin/Java, **không thêm
  `.so` riêng** → không phát sinh rủi ro căn trang
  16 KB (verdict cổng `7729463294`).

#### 2.1.2 Điều kiện tương thích (ghim)

| Điều kiện | Yêu cầu của audioplayers 6.8.1 | Dự án tại main `c0f27fb8` | Kết luận |
|---|---|---|---|
| Flutter | >= 3.44.0 | 3.50.1 | Đạt |
| Dart | ^3.6.0 | 3.14.0 | Đạt |
| minSdk Android | <= 24 (plugin không đòi cao hơn minSdk hiện tại của dự án; verdict cổng: "minSdk 24 không vướng") | 24 | Đạt — **không** đổi minSdk |
| AGP / Kotlin | (xem 2.1.3) | AGP 9.3.1 / Kotlin 2.4.20 | Chứng minh bằng build xanh |

#### 2.1.3 Bằng chứng build (điều kiện của verdict cổng)

Verdict cổng đặt điều kiện: chứng minh build xanh với
AGP/Kotlin hiện tại (dự án đã từng gặp lỗi Gradle/Kotlin
trên CI). Ghim:

- PR feat SOUND-1 chỉ được coi là đạt khi **CI 5/5 xanh
  trên đúng head**, trong đó có job build release AAB
  trial (SA-RL) — tức bản build thật với AGP 9.3.1 /
  Kotlin 2.4.20 + audioplayers 6.8.1 đã biên dịch và
  đóng gói xong.
- Nếu build đỏ vì Gradle/Kotlin của plugin: **DỪNG**,
  báo issue #2 — không tự nâng AGP/Kotlin/Flutter,
  không tự hạ bản audioplayers trong phạm vi bước này;
  đó là quyết định cổng mới.

#### 2.1.4 Cách dùng đã ghim trong plugin

- **SFX P1:** player riêng chạy `PlayerMode.lowLatency`
  (SoundPool trên Android — độ trễ thấp); `p1_place.ogg`
  được **nạp sẵn lúc khởi động service** (preload qua
  AudioCache) để tiếng P1 đầu tiên không chịu độ trễ
  giải mã. Theo tài liệu `PlayerMode.lowLatency` của
  audioplayers_platform_interface 7.2.0, chế độ này
  **không** phát sự kiện duration/position/completion —
  P1 không dựa vào sự kiện hết tiếng nào.
- **Chime C2/M1:** player riêng thứ hai chạy
  `PlayerMode.mediaPlayer` (có sự kiện completion —
  nguồn duy nhất của `onSfxComplete`, dùng để gỡ duck
  §2.3.2), cùng `AudioContext` không giành focus của SFX
  (§2.5); hai file chime cũng được nạp sẵn vào
  AudioCache lúc khởi động service.
- **Nhạc:** player riêng chạy chế độ mặc định
  (media player); một stream tại một thời điểm.
- Ba player tách biệt để công tắc Nhạc/Âm thanh tắt
  độc lập thật sự và duck chỉ động vào player nhạc;
  `stopAllSfx()` dừng cả player P1 lẫn player chime.

### 2.2 Kiến trúc SoundService

#### 2.2.1 Bề mặt app — `SoundService`

File `lib/services/sound_service.dart` chứa interface +
hằng số + bản NoOp, theo tiền lệ
`AnalyticsService`/`NoOpAnalyticsService`
(`lib/services/analytics_service.dart`). Bề mặt ghim
(tên và chữ ký không đổi tên ở PR test/feat):

```dart
abstract interface class SoundService {
  bool get musicEnabled;
  bool get soundEnabled;
  int get currentTrackIndex;
  Future<void> start();
  void playPlace();
  void playCompletion({required bool masterpiece});
  void setMusicEnabled(bool enabled);
  void setSoundEnabled(bool enabled);
  void handleLifecycle(AppLifecycleState state);
  Future<void> dispose();
}
```

Hằng số trong cùng file:

- `musicTrackCount = 10`
- `musicVolume = 0.7` (mức nhạc tương đối)
- `sfxVolume = 1.0`
- `completionDuckFactor = 0.3` → mức duck tuyệt đối
  0,21 (0,7 × 0,3)
- Đường dẫn asset (AssetSource dùng đường dẫn tương đối
  sau `assets/`): `soundPlaceAssetPath =
  'audio/sfx/p1_place.ogg'`, `soundCompleteAssetPath =
  'audio/sfx/c2_complete.ogg'`,
  `soundMasterpieceAssetPath =
  'audio/sfx/m1_masterpiece.ogg'`, và danh sách
  `musicTrackAssetPaths` — đúng 10 phần tử theo thứ tự
  luân phiên tại §2.7.2.

Luật lỗi chung: **mọi** lời gọi xuống backend đều được
service bọc try/catch và nuốt lỗi (chỉ `debugPrint`);
lỗi audio không bao giờ làm sập app hay chặn thao tác
chơi (tiền lệ try/catch của Firebase/RevenueCat trong
`main.dart`).

#### 2.2.2 Bản thật — `AudioplayersSoundService`

File `lib/services/audioplayers_sound_service.dart`.
Sở hữu ba `AudioPlayer` (nhạc + P1 + chime) qua backend
(§2.2.3), giữ trạng thái: hai công tắc (bản gương của
trạng thái shell — §2.6.2), chỉ số bản nhạc hiện tại,
cờ tạm dừng vì lifecycle, cờ đang duck. Đăng ký nghe:
sự kiện hết bản nhạc (→ luân phiên §2.4.2), sự kiện
hết chime (→ gỡ duck §2.3.2). Focus không đi qua
service (§2.5). Vòng đời app
đi đúng **một đường**: service **tự đăng ký**
`WidgetsBindingObserver` của chính nó trong `start()`
và tự gỡ trong `dispose()`; shell **không** chuyển
tiếp lifecycle cho service. (Điểm này chốt lại đề
xuất hai-ngả của gói thiết kế §2.5 thành một đường
xác định.) Observer nội bộ gọi đúng hàm
`handleLifecycle` trên interface — hàm đó cũng là bề
mặt để test và các bề mặt đứng một mình gọi trực
tiếp.

#### 2.2.3 Bề mặt player — `SoundPlayerBackend` (seam kiểm thử)

File `lib/services/sound_backend.dart`:

```dart
enum SoundEffect { place, complete, masterpiece }

abstract interface class SoundPlayerBackend {
  Future<void> preloadSfx();
  void playSfx(SoundEffect effect);
  void stopAllSfx();
  void playMusic(int trackIndex);
  void pauseMusic();
  void resumeMusic();
  void stopMusic();
  void setMusicVolume(double volume);
  Stream<void> get onMusicComplete;
  Stream<SoundEffect> get onSfxComplete;
}
```

- Bản thật `AudioplayersSoundBackend` (trong
  `audioplayers_sound_service.dart` hoặc file riêng
  cùng thư mục `lib/services/`) cài backend bằng ba
  `AudioPlayer` (§2.1.4) + hai `AudioContext` tại §2.5
  (player P1 và player chime dùng chung context SFX).
- `AudioplayersSoundService` nhận backend qua
  constructor (mặc định tự dựng bản thật) — test đơn vị
  của service chích `FakeSoundBackend` ghi lại mọi lệnh
  (play/volume/stop/stream) và phát sự kiện giả.
- Widget test dùng `FakeSoundService` ghi lại lệnh ở bề
  mặt app. Cả hai fake nằm ở
  `test/services/fake_sound_service.dart` (file test,
  không vào `lib/`).

#### 2.2.4 Ai sở hữu cái gì

- `main.dart`: đọc trạng thái ban đầu (§2.6.1) và
  truyền vào `MyApp` (ba trường tuỳ chọn
  `initialMusicEnabled`, `initialSoundEnabled`,
  `initialMusicTrackIndex` + một trường tuỳ chọn
  `soundService` để test chích fake; thiếu →
  `_MyAppState` tự dựng `AudioplayersSoundService`).
- `_MyAppState` sở hữu service như cách nó sở hữu
  `_analytics`, `_dao`: gọi `start()` trong một
  post-frame callback cạnh `_analytics.logAppOpen()`;
  truyền service xuống các màn qua constructor (§2.3);
  ghi ngược settings khi công tắc đổi (§2.6.2); nhận
  callback đổi chỉ số bản nhạc từ service và ghi DAO
  (service không tự chạm DAO).
- Callback chỉ số: service nhận
  `void Function(int trackIndex)? onTrackIndexChanged`
  qua constructor; shell truyền hàm ghi
  `music_track_index` trong try/catch.

### 2.3 Điểm móc SFX

#### 2.3.1 Đặt mảnh đúng (jigsaw) → P1

- Móc tại `_resolvePlacement` trong
  `jigsaw_play_screen.dart`, cạnh lệnh `_announce` của
  S2-04. Điều kiện phát, ghim đúng một lời gọi
  `soundService?.playPlace()` cho **mỗi lần phân giải
  một lần thả của người chơi**:

  `placedHome = result.isCorrect || (result.outcome ==
  PlaceOutcome.swapped && _board.isHome(displaced))`

  `placedHome == true` → gọi đúng **một** lần (kể cả khi
  cả hai vế cùng đúng — phán Q7: một lần thả chỉ một
  P1, không cộng dồn, không xếp hàng hai tiếng).
- **Không** gọi ở: đặt sai, thả trượt (không trúng ô),
  trả mảnh về khay (`UnplacePiece`), và mọi đường
  không qua `_resolvePlacement`.
- Màn nhận service qua tham số constructor tuỳ chọn
  `soundService` do shell truyền; thiếu → im lặng, hành
  vi cũ giữ nguyên (test đứng một mình không đổi).
- Bên trong service: `playPlace()` chỉ ra lệnh backend
  khi `soundEnabled == true`; đang tắt → không lệnh.

#### 2.3.2 Hoàn thành → C2 / M1 + duck

- Móc **trong `CompletionScreen.initState`**, tại cùng
  khung hình đầu mà AnimationController của nghi thức
  bắt đầu (t = 0 — phán Q5): nếu constructor nhận được
  `soundService` → gọi đúng **một** lần
  `playCompletion(masterpiece: isMasterpiece)`. Đây là
  điểm duy nhất cho cả hai mode (jigsaw + words) — hai
  handler `_onPuzzleCompleted`/`_onWordCompleted` của
  shell **không** phát chime, chỉ truyền service xuống.
- Chọn tiếng theo đúng cờ `isMasterpiece` mà màn đã
  nhận: `false` → C2, `true` → M1.
- **Duck (phán Q8):** trong `playCompletion`, nếu nhạc
  đang phát (player nhạc đang chạy và `musicEnabled`)
  → `setMusicVolume(musicVolume × completionDuckFactor)`
  **trước hoặc cùng lệnh** phát chime; khi backend báo
  chime hết (`onSfxComplete` với chính effect đó) →
  `setMusicVolume(musicVolume)` đúng một lần. Nếu
  người chơi rời màn hoàn thành trước khi chime hết:
  chime **không** bị cắt (đồng nhất với luật chạm-bỏ-qua
  ở §2.3.3), duck gỡ khi chime hết thật; nếu công tắc
  Âm thanh bị tắt giữa chừng → `stopAllSfx` và gỡ duck
  ngay. Không tồn tại trạng thái duck kẹt: mọi đường
  dừng chime đều đi qua đúng một điểm gỡ duck trong
  service.
- Nếu `musicEnabled == false`: không có lệnh âm lượng
  nào; chime vẫn phát (nếu `soundEnabled`).
- Nếu `soundEnabled == false`: `playCompletion` không
  ra lệnh nào (kể cả duck — không có chime thì không
  duck).

#### 2.3.3 Các luật im lặng đi kèm

- Chạm-bỏ-qua nghi thức (tap to skip) **không** huỷ,
  không rút ngắn chime.
- Tier nghi thức nào (pageTurn / crossFade / sealOnly,
  kể cả reduced-motion) chime vẫn phát giống nhau.
- Words: **không** móc tiếng ở `_pick` hay bất kỳ điểm
  nào trong `word_play_screen.dart` (phán Q6) — chọn
  token im lặng, hàng sai im lặng (notice chữ như hiện
  tại), đúng toàn câu → chime qua CompletionScreen như
  §2.3.2.

### 2.4 Nhạc nền

#### 2.4.1 Bắt đầu + chạy xuyên màn

- `start()` (shell gọi sau khung hình đầu): preload
  SFX; nếu `musicEnabled` → `playMusic(currentTrackIndex)`
  ở mức `musicVolume`.
- Nhạc là của **phiên shell**, không theo route:
  chuyển Shelf → màn chơi → màn hoàn thành → quay về
  **không** dừng, không đổi bản, không phát lại từ đầu
  (phán Q2: mọi màn, trừ khi app xuống nền — §2.5/§2.6
  xử lý nền và focus).

#### 2.4.2 Luân phiên cố định + lưu chỉ số (phán Q3)

- Thứ tự cố định = `musicTrackAssetPaths` (§2.7.2).
  Hết bản *i* → phát bản *(i + 1) mod 10*; hết bản 9 →
  quay về bản 0. Không shuffle, không seed.
- Mỗi lần đổi bản: service cập nhật
  `currentTrackIndex` và gọi `onTrackIndexChanged` →
  shell ghi `music_track_index` (try/catch, ghi hỏng
  không sập). Mở app lần sau: phát bắt đầu từ bản có
  chỉ số đã lưu (từ đầu bản, không resume giữa bản —
  resume giữa bản chỉ áp cho tạm dừng lifecycle/focus
  trong cùng phiên).

### 2.5 Audio focus (mục bắt buộc của verdict)

audioplayers mặc định giành audio focus khi phát — mở
game có thể làm dừng nhạc của app khác. Ghim
`AudioContext` riêng cho từng player, đặt **một lần**
khi service khởi tạo (trước mọi lệnh phát):

- **Player SFX — không giành focus:**
  `AudioContext(android: AudioContextAndroid(
  audioFocus: AndroidAudioFocus.none,
  usageType: AndroidUsageType.game,
  contentType: AndroidContentType.sonification,
  stayAwake: false))`.
- **Player nhạc — giành focus để biết khi bị mất:**
  `AudioContext(android: AudioContextAndroid(
  audioFocus: AndroidAudioFocus.gain,
  usageType: AndroidUsageType.game,
  contentType: AndroidContentType.music,
  stayAwake: false))`.

Hành vi khi focus đổi — do plugin xử lý phía native,
service KHÔNG nghe sự kiện focus (audioplayers 6.8.1
không đưa sự kiện focus nào lên Dart: `AudioEventType`
chỉ có log/duration/seekComplete/complete/prepared;
nguồn: `audioplayers_android` 5.3.0 `WrappedPlayer.kt`
FocusManager onGranted/onLoss):

- **Mất focus tạm thời** (cuộc gọi, trợ lý giọng nói):
  plugin tự pause player nhạc và tự phát tiếp đúng vị
  trí khi lấy lại focus, chỉ khi player còn ở trạng
  thái phát. Gạt Nhạc tắt trong lúc đó → `stopMusic()`
  (§2.6.2) làm player rời trạng thái phát, nên plugin
  KHÔNG tự phát lại — điều kiện "chỉ phát lại khi công
  tắc Nhạc bật" được giữ bởi chính luật công tắc.
- **Mất focus hẳn** (app nhạc khác bắt đầu phát):
  plugin pause player nhạc và không tự phát lại. Nhạc
  game chỉ phát lại khi người chơi quay về game
  (`resumed`, §2.6.4) và `musicEnabled == true` — lệnh
  resume khi đó xin lại focus.
- SFX (P1 + chime) dùng context `AndroidAudioFocus.none`
  nên không làm dừng nhạc của app khác.
- Kiểm thử: logic ở tầng service chỉ còn cấu hình
  context (SOUND-T1-29) và các luật lifecycle/công tắc
  (SOUND-T1-25..28). Hành vi focus đầu-cuối nghiệm thu
  trên máy thật tại §6.2 mục 3.

### 2.6 Công tắc, lưu trữ, vòng đời

#### 2.6.1 Loader đọc trước runApp

File `lib/services/sound_settings_store.dart`, áp nguyên
mẫu `theme_mode_store.dart`:

- Hằng khoá: `musicEnabledSettingKey = 'music_enabled'`,
  `soundEnabledSettingKey = 'sound_enabled'`,
  `musicTrackIndexSettingKey = 'music_track_index'`.
  Giá trị công tắc: `'on'` / `'off'`; chỉ số: chuỗi số
  nguyên thập phân.
- `loadInitialSoundSettings(dao)` trả một record
  `(bool musicEnabled, bool soundEnabled, int
  trackIndex)`; **không bao giờ ném**: khoá thiếu →
  mặc định (công tắc `true` — phán Q4; chỉ số `0`);
  giá trị lạ/không parse được → mặc định tương ứng;
  chỉ số ngoài `[0, 10)` → `0`. Không bắn analytics
  (như `loadInitialThemeMode`).
- `main.dart` gọi loader cạnh `loadInitialThemeMode`,
  truyền kết quả vào `MyApp` qua ba trường tại §2.2.4.
  Thêm khoá vào bảng settings hiện có — **không đổi
  schema, không migration**.

#### 2.6.2 Shell là nguồn sự thật của công tắc

- `_MyAppState` giữ `_musicEnabled` / `_soundEnabled`
  (khởi tạo từ loader), là nơi duy nhất ra lệnh cho
  service khi công tắc đổi: setState ngay + gọi
  `service.setMusicEnabled/setSoundEnabled` + ghi DAO
  trong try/catch (ghi hỏng: trạng thái trong phiên vẫn
  đúng, app không sập — mẫu `_onThemeModeChanged`).
- Ngữ nghĩa gạt (ghim):
  - Nhạc **tắt** → `stopMusic()` ngay (kể cả đang
    pause vì lifecycle hay vì plugin mất focus — xoá
    cờ tạm dừng lifecycle).
  - Nhạc **bật** → phát **từ đầu** bản hiện tại
    (`playMusic(currentTrackIndex)`), trừ khi app đang
    ở nền thì chỉ ghi trạng thái, phát khi `resumed`.
  - Âm thanh **tắt** → `stopAllSfx()` ngay (chime đang
    kêu cũng dừng; gỡ duck nếu đang duck) và mọi
    `playPlace`/`playCompletion` sau đó im lặng.
  - Âm thanh **bật** → không phát bù tiếng nào; tiếng
    áp cho các sự kiện từ thời điểm đó trở đi.

#### 2.6.3 Hai hàng công tắc trong Settings

- `SettingsScreen` cộng hai tham số tuỳ chọn
  `musicEnabled` / `soundEnabled` (bool?) và hai
  callback tuỳ chọn `onMusicEnabledChanged` /
  `onSoundEnabledChanged`. **Chỉ khi cả giá trị và
  callback của một hàng được truyền** thì hàng đó mới
  hiện; shell luôn truyền đủ. Các bề mặt bơm
  SettingsScreen độc lập (test/golden hiện có) không
  truyền → bố cục cũ **giữ nguyên từng byte**, golden
  `settings_light.png`/`settings_dark.png` không đổi
  (xem §5).
- Mỗi hàng: nhãn `Music` / `Sound effects` (§0.4.3),
  một `Switch` mang `ValueKey('settings-music-toggle')`
  / `ValueKey('settings-sound-toggle')`, và node
  Semantics mang nhãn + trạng thái checked đúng trạng
  thái công tắc (mẫu các hàng radio hiện có).
- SettingsScreen vẫn "câm": không tự chạm storage hay
  service; đổi giá trị đi qua callback của shell như
  theme mode.

#### 2.6.4 Vòng đời app + im lặng của máy

- Service tự đăng ký `WidgetsBindingObserver`
  (§2.2.2): `paused` / `inactive` / `hidden` → pause
  nhạc (giữ vị trí), đặt cờ lifecycle; `resumed` →
  resume đúng vị trí đang dở **chỉ khi** `musicEnabled`
  (lệnh resume xin lại focus — §2.5). Xuống nền không
  sinh lệnh SFX nào (sự kiện chơi không xảy ra ở nền).
- **Tôn trọng im lặng của máy:** phát qua luồng media
  mặc định của Android; app không tự nâng âm lượng hệ
  thống, không dùng cờ nào để vượt chế độ im lặng/rung
  của máy. Âm lượng trong app là tương đối, nhân lên
  âm lượng media của máy.

### 2.7 Đường asset

#### 2.7.1 Bảng nguồn gốc — Phụ lục A (tóm tắt)

Toàn văn 13 dòng (URL, nguyên văn thẻ giấy phép của bản
thu, PDF bằng chứng, sha256, thời lượng, LUFS) là file
`harness/contracts/SOUND-1-provenance.md` đi cùng PR
này. Tóm tắt (sha256 rút gọn 8 ký tự đầu; LUFS = số đo
lại 15/12/2026 trên bản chuẩn hoá nghe-thử):

| # | Asset (slug) | Người thu | Giấy phép bản thu | sha256 gốc | Dài | LUFS |
|---|---|---|---|---|---|---|
| 1 | bach-goldberg-aria | Kimiko Ishizaka | CC0 1.0 | `70e46525…` | 299,55 s | −20,26 |
| 2 | bach-prelude-bwv846 | Kimiko Ishizaka | CC0 1.0 | `abce13d4…` | 162,92 s | −20,26 |
| 3 | beethoven-pathetique-2 | Paul Pitman (Musopen) | CC0 1.0 | `96868eb2…` | 298,21 s | −19,68 |
| 4 | chopin-nocturne-em-op72 | Peter Johnston (Musopen) | CC0 1.0 | `91f2693a…` | 237,30 s | −20,26 |
| 5 | chopin-op37-no1 | Constantin Stephan | CC0 1.0 | `5d59c548…` | 320,85 s | −20,27 |
| 6 | chopin-op55-no1 | Luke Faulkner (Musopen) | CC0 1.0 | `04bbf001…` | 316,67 s | **−18,43** |
| 7 | chopin-op9-no2 | Peter Johnston (Musopen) | CC0 1.0 | `93e15e61…` | 259,24 s | −20,27 |
| 8 | liszt-consolation-3 | Pracchia-78 (render synth) | PD (tác giả tự phát hành) | `37452974…` | 271,00 s | −19,66 |
| 9 | satie-gymnopedie-1 | Robin Alciatore (Musopen) | PD (tác giả tự phát hành) | `419e3765…` | 183,59 s | −19,34 |
| 10 | schumann-traumerei | Donald Betts (Musopen) | PD (Musopen phát hành) | `bf04d690…` | 203,00 s | −20,27 |
| 11 | P1 — glass_001.ogg | Kenney (pack Interface Sounds) | CC0 (License.txt trong pack) | `183eebee…` | 0,278 s | không đo được (quá ngắn); true peak −1,02 dB |
| 12 | C2 — WinGrandPiano.wav | Fupi (pack Win Jingle) | CC0 (trang OpenGameArt) | `1683c372…` | 3,785 s | −19,89 |
| 13 | M1 — WinStrings.wav | Fupi (pack Win Jingle) | CC0 (cùng trang C2) | `50cfdd13…` | 3,785 s | −25,41 |

#### 2.7.2 Sản xuất file phát hành (ở PR feat)

Từ file gốc trong hồ sơ nguồn gốc (thư mục kho CC0 của
phòng, đối chiếu sha256 gốc theo Phụ lục A trước khi
chuyển mã — hash không khớp thì DỪNG):

- **Nhạc (10 bản)** → `assets/audio/music/<slug>.ogg`,
  OGG Vorbis **~96 kbps** (libvorbis q4), slug và thứ
  tự luân phiên đúng bảng §2.7.1:
  `musicTrackAssetPaths = [audio/music/bach-goldberg-aria.ogg,
  audio/music/bach-prelude-bwv846.ogg,
  audio/music/beethoven-pathetique-2.ogg,
  audio/music/chopin-nocturne-em-op72.ogg,
  audio/music/chopin-op37-no1.ogg,
  audio/music/chopin-op55-no1.ogg,
  audio/music/chopin-op9-no2.ogg,
  audio/music/liszt-consolation-3.ogg,
  audio/music/satie-gymnopedie-1.ogg,
  audio/music/schumann-traumerei.ogg]`.
- **Chuẩn hoá lại:** 9 bản đang trong dung sai giữ
  nguyên gain khi chuyển mã; **Chopin Op. 55 No. 1
  (−18,43 LUFS) phải chuẩn hoá lại về −20 LUFS** trong
  lần chuyển mã này. Luật kết quả cho **cả 10 bản**:
  sau chuyển mã, LUFS tích hợp đo lại của từng bản
  phải nằm trong **[−21, −19]** (mục tiêu −20, dung
  sai **±1 LU** — điều kiện của verdict); bản nào
  ngoài khoảng thì chuẩn hoá lại riêng bản đó và đo
  lại, tới khi đạt. Không bản nào được vào asset khi
  chưa đạt cổng LUFS này.
- **SFX:** P1 chép **nguyên byte** file gốc
  `glass_001.ogg` → `assets/audio/sfx/p1_place.ogg`
  (sha256 phát hành phải bằng sha256 gốc `183eebee…`
  ở Phụ lục A). C2/M1: WAV → OGG Vorbis q5, **không**
  filter âm lượng, không loudnorm, không cắt — thời
  lượng sau chuyển mã 3,785 s ± 0,05 s.
- `pubspec.yaml` khai báo đúng hai thư mục:
  `assets/audio/music/` và `assets/audio/sfx/`.
- **Hash file chuyển mã phát hành** của cả 13 asset:
  ghi vào báo cáo PR feat + `harness/progress.md` ở
  bước build (Phụ lục A cập nhật bằng một PR docs sau
  nếu cần — không thuộc bước này).

#### 2.7.3 Báo cáo đo asset — `assets/audio/lufs_report.txt`

File văn bản thuần đi cùng asset ở PR feat, sinh bằng
ffmpeg/ffprobe tại máy sản xuất asset, định dạng ghim
(mỗi dòng một asset, đúng thứ tự này):

```
# SOUND-1 asset measurement report — <ngày> — ffmpeg <version>
music bach-goldberg-aria.ogg lufs -20.26
... (đúng 10 dòng music, giá trị LUFS tích hợp, 2 chữ số thập phân)
sfx p1_place.ogg duration 0.278
sfx c2_complete.ogg duration 3.785
sfx m1_masterpiece.ogg duration 3.785
```

Dòng `music`: giá trị trong [−21, −19]. Dòng `sfx`:
thời lượng giây, 3 chữ số thập phân; P1 ∈ [0,228,
0,328]; C2/M1 ∈ [3,735, 3,835].

#### 2.7.4 Trần dung lượng (mục bắt buộc của verdict)

- `harness/thresholds.yaml` cộng khoá:
  `audio_assets_max_mb: 35` (theo bitrate 96 kbps —
  verdict soát lại: trần ~35 MB để còn bắt được lỗi
  chuyển mã nhầm bitrate). Ước tổng asset âm thanh
  phát hành ≈ 31 MB.
- Nhánh `check_e_step.sh SOUND-1` (§7.3) kiểm trần
  này theo **tổng byte thật** của `assets/audio/`.
- **Giữ nguyên SA-RL-6 150 MB** (get-size total MAX):
  ước tải về sau SOUND-1 ≈ 102 MB — cổng phát hành cũ
  không đổi một ký tự.

## §3 — Ngoài phạm vi

Ngoài các mục đã ghim ở §0.1.4, các mục sau **không**
thuộc SOUND-1: nhạc/SFX cho SPLASH hay PLAY-1 (bước
riêng, dùng lại service này khi tới lượt); tiếng khi
mở app/splash; crossfade giữa các bản nhạc (luân phiên
là cắt thẳng sang bản kế); ghi công tác giả trong app
(CC0/PD không yêu cầu; chính sách đã chốt không làm màn
credits); bản iOS của hành vi focus (bước Android-first
— AudioContext iOS giữ mặc định của plugin, nghiệm thu
iOS để sau như mọi bước trước); sửa bất kỳ test/golden
đã khóa nào ngoài diện §4.3/§5.

## §4 — Test viết trước (tiền tố SOUND-)

Theo tiền lệ test-first của dự án: PR test viết test
trước, khóa hash vào `harness/tests.lock`; test không
bao giờ chạm player thật — chỉ fake hai tầng tại
§2.2.3. PR test mang theo **stub tối thiểu**: interface
`SoundService` + hằng số + `NoOpSoundService` + loader
(đủ để test biên dịch và các ca thuộc về loader/stub
xanh), phần thân thật để PR feat.

### 4.1 File mới + phân bổ ID

| File test (mới) | ID được khai |
|---|---|
| `test/services/fake_sound_service.dart` | (helper — `FakeSoundService`, `FakeSoundBackend`; không khai ID) |
| `test/services/sound_service_test.dart` | SOUND-T1-25..32, 34..36 |
| `test/services/sound_settings_store_test.dart` | SOUND-T1-22, 33 |
| `test/features/jigsaw_play/sound_hook_test.dart` | SOUND-T1-01..07 |
| `test/features/word_play/sound_hook_test.dart` | SOUND-T1-08, 09 |
| `test/features/completion/sound_chime_test.dart` | SOUND-T1-10..16 |
| `test/features/settings/sound_toggles_test.dart` | SOUND-T1-17 |
| `test/app_shell/sound_startup_test.dart` | SOUND-T1-18..21, 23, 24 (shell bơm `AudioplayersSoundService` thật với `FakeSoundBackend` + DAO giả, để một ca đọc được cả lệnh backend lẫn lệnh ghi DAO) |

Mỗi ID SOUND-T1-xx được khai **đúng một lần, đúng
trong file phân bổ của nó** (cổng §7.3 grep gác, theo
mẫu UI-3.1 §4.3). Tên ca dùng đúng chuỗi
`SOUND-T1-<NN>` ở đầu tên test.

### 4.2 Danh sách ca

**Nhóm 1 — Điểm móc SFX ở jigsaw** (fake service ghi
lệnh ở bề mặt app; "lệnh P1" = một lần ghi
`playPlace`):

- **SOUND-T1-01** Kéo-thả đặt đúng một mảnh → đúng 1
  lệnh P1.
- **SOUND-T1-02** Chạm-đặt (đường chạm) đặt đúng →
  đúng 1 lệnh P1.
- **SOUND-T1-03** Đặt sai ô → 0 lệnh.
- **SOUND-T1-04** Thả trượt (không trúng ô) và trả
  mảnh về khay (`UnplacePiece`) → 0 lệnh cho cả hai
  thao tác.
- **SOUND-T1-05** Swap: mảnh thả vào không đúng nhà
  của nó, nhưng mảnh bị đẩy về **đúng nhà của mảnh bị
  đẩy** → tổng đúng 1 lệnh P1 cho lần thả đó.
- **SOUND-T1-06** Swap: mảnh thả vào đúng nhà **và**
  mảnh bị đẩy cũng về đúng nhà → vẫn đúng **1** lệnh
  P1 (phán Q7 — không hai tiếng).
- **SOUND-T1-07** Lần đặt cuối hoàn thành ván: luật
  P1 của lần đặt đó vẫn đúng như T1-01..06 và luồng
  hoàn thành nổ đúng một lần (không chime ở tầng màn
  chơi — chime thuộc Nhóm 2).

**Nhóm 2 — Words + chime hoàn thành:**

- **SOUND-T1-08** Words: chọn một token → 0 lệnh SFX.
- **SOUND-T1-09** Words: lấp đầy hàng nhưng sai →
  0 lệnh SFX (và notice chữ hiện như cũ).
- **SOUND-T1-10** Words đúng toàn câu → tới
  CompletionScreen và đúng 1 lệnh chime C2
  (`playCompletion(masterpiece: false)`).
- **SOUND-T1-11** Jigsaw hoàn thành thường → đúng 1
  lệnh C2.
- **SOUND-T1-12** Hoàn thành masterpiece — hai ca con
  (jigsaw và words) → đúng 1 lệnh M1
  (`playCompletion(masterpiece: true)`), 0 lệnh C2.
- **SOUND-T1-13** CompletionScreen bơm **không có**
  soundService → không chime, không ném, nghi thức
  chạy như cũ.

**Nhóm 3 — Đồng bộ chime / nghi thức:**

- **SOUND-T1-14** Lệnh chime được ghi tại khung hình
  đầu của CompletionScreen (ngay sau pump đầu tiên,
  trước khi bơm thêm bất kỳ khoảng thời gian nghi
  thức nào) — t = 0 theo phán Q5.
- **SOUND-T1-15** Chạm-bỏ-qua nghi thức sau khi chime
  đã lệnh → không sinh lệnh dừng chime; tổng lệnh
  chime vẫn đúng 1.
- **SOUND-T1-16** Chime giống nhau ở mọi tier: ca
  tham số hoá qua pageTurn / crossFade / sealOnly
  (dùng `debugRitualTierOverride` như tiền lệ UI-3) —
  mỗi tier đúng 1 lệnh chime, không lệnh phụ.

**Nhóm 4 — Công tắc + lưu trữ** (UI ở
`sound_toggles_test.dart`, logic ở
`sound_service_test.dart` / `sound_startup_test.dart`):

- **SOUND-T1-17** Settings (shell bơm, có truyền tham
  số): hai hàng Music / Sound effects hiện đúng trạng
  thái ban đầu; node Semantics của mỗi hàng mang nhãn
  + trạng thái checked khớp công tắc.
- **SOUND-T1-18** Gạt Nhạc tắt → lệnh `stopMusic`
  ngay + DAO ghi `music_enabled = 'off'`.
- **SOUND-T1-19** Gạt Nhạc bật → lệnh phát nhạc từ
  đầu bản hiện tại + DAO ghi `music_enabled = 'on'`.
- **SOUND-T1-20** Gạt Âm thanh tắt trong lúc chime
  đang kêu → lệnh dừng SFX ngay + gỡ duck (lệnh trả
  âm lượng nhạc về mức thường) + DAO ghi
  `sound_enabled = 'off'`; lần đặt đúng tiếp theo →
  0 lệnh P1.
- **SOUND-T1-21** Gạt Âm thanh bật lại → không phát
  bù; lần đặt đúng tiếp theo → 1 lệnh P1.
- **SOUND-T1-22** Loader: đã lưu `'off'`/`'off'` →
  trả (false, false); thiếu cả hai khoá → (true,
  true) theo Q4; giá trị lạ (`'banana'`) → mặc định,
  không ném.
- **SOUND-T1-23** Ghi DAO hỏng (DAO giả ném khi
  setSetting) → gạt công tắc vẫn đổi trạng thái trong
  phiên, không ném ra UI.
- **SOUND-T1-24** Khởi động lạnh với Nhạc đã lưu
  `'off'` → shell không ra lệnh phát nhạc nào ở
  `start()`; với Âm thanh `'off'` → đặt đúng ở mức
  service bị chặn (0 lệnh xuống backend).

**Nhóm 5 — Vòng đời + audio focus** (service +
FakeSoundBackend):

- **SOUND-T1-25** `paused` → lệnh pause nhạc (vị trí
  giữ nguyên ở backend giả); `resumed` → lệnh resume
  (Nhạc đang bật).
- **SOUND-T1-26** `resumed` khi Nhạc đang tắt tay →
  0 lệnh resume.
- **SOUND-T1-27** Nhạc đang pause vì `paused`, gạt
  Nhạc tắt → lệnh `stopMusic`; `resumed` sau đó →
  0 lệnh resume/phát.
- **SOUND-T1-28** Gạt Nhạc bật khi app đang ở nền →
  0 lệnh phát ngay; `resumed` → đúng 1 lệnh phát từ
  đầu bản hiện tại (§2.6.2).
- **SOUND-T1-29** Cấu hình context đã ghim được ghi
  lại ở backend giả khi service khởi tạo: context SFX
  có `audioFocus == none`; context nhạc có
  `audioFocus == gain`. (Ca này kiểm ở tầng cấu hình
  service truyền xuống backend — backend thật ánh xạ
  1-1 sang `AudioContext` §2.5.) Xuống nền →
  0 lệnh SFX.

**Nhóm 6 — Luân phiên nhạc** (service +
FakeSoundBackend):

- **SOUND-T1-30** Sự kiện hết bản *i* (0 ≤ i < 9) →
  lệnh phát bản *i + 1* theo đúng thứ tự
  `musicTrackAssetPaths` + callback ghi chỉ số *i + 1*.
- **SOUND-T1-31** Hết bản 9 → lệnh phát bản 0 +
  callback ghi chỉ số 0.
- **SOUND-T1-32** Khởi động lạnh với chỉ số đã lưu
  *k* (0 ≤ k < 10) → bản đầu tiên được lệnh phát là
  `musicTrackAssetPaths[k]`.
- **SOUND-T1-33** Chỉ số đã lưu ngoài khoảng / không
  parse được → loader trả 0, bản đầu là bản 0, không
  ném.

**Nhóm 7 — Duck** (service + FakeSoundBackend):

- **SOUND-T1-34** Chime bắt đầu khi nhạc đang phát →
  lệnh đặt âm lượng nhạc = 0,21 (0,7 × 0,3) đi cùng
  lệnh phát chime; sự kiện chime hết → lệnh đặt lại
  0,7 đúng một lần.
- **SOUND-T1-35** Chime khi Nhạc đang tắt → 0 lệnh âm
  lượng; chime vẫn được lệnh phát (Âm thanh bật).
- **SOUND-T1-36** Rời màn hoàn thành trước khi chime
  hết (không có lệnh dừng chime) → khi sự kiện chime
  hết tới, âm lượng vẫn được trả về 0,7 đúng một lần
  (không kẹt duck); một chime mới sau đó duck lại từ
  đầu đúng luật T1-34.

### 4.3 Sửa-khóa có kiểm soát

Nguyên tắc: **không sửa test đã khóa**. Hai ngoại lệ
duy nhất được phép ở bước này, phải kê khai trong báo
cáo PR khi dùng:

1. Nếu một test đã khóa bơm `CompletionScreen` /
   `JigsawPlayScreen` / `WordPlayScreen` /
   `SettingsScreen` độc lập và vỡ **chỉ vì** thêm tham
   số tuỳ chọn mới — không sửa test: tham số tuỳ chọn
   đã ghim "thiếu → hành vi cũ" (§2.3.1, §2.3.2,
   §2.6.3) chính là để diện này không xảy ra. Vỡ thật
   = lỗi feat, không phải lý do sửa khóa.
2. `harness/tests.lock`: PR test **cộng** dòng cho các
   file test mới tại §4.1 (và stub tại §4) — không
   xoá, không đổi dòng cũ. Đếm số mục trước/sau phải
   khớp số file cộng thêm (bài học: `verify_tests_lock`
   không phát hiện việc xoá mục — phải đếm dòng độc
   lập).

## §5 — Golden và tests.lock

- **Không golden mới.** Golden Settings hiện có
  (`settings_light.png`, `settings_dark.png`) giữ
  **nguyên byte**: §2.6.3 ghim hàng công tắc chỉ hiện
  khi shell truyền tham số, và không golden hiện có
  nào bơm Settings kèm tham số âm thanh.
- Nếu PR feat phát hiện một golden hiện có thực tế có
  chứa hai hàng mới (trái với audit §1.4): DỪNG, báo
  issue #2 — việc sinh lại golden khi đó phải theo lệ
  môi trường golden (sinh trong môi trường mà toàn bộ
  golden đã khóa đang xanh; chạy `--update-goldens`
  trên cả file test; ghi flutter --version + sha256)
  và kê khai là sửa-khóa có kiểm soát. Không tự ý sinh
  lại.
- `tests.lock` ở PR feat phải **khớp từng byte** với
  PR test (diff `test/` + `tests.lock` giữa test/feat
  rỗng — luật §9 của dự án).

## §6 — Nghiệm thu

### 6.1 Giả lập (sau merge, khuôn các bước trước)

Bản fake-store debug theo lệ S3-02 trên AVD chuẩn
`paperfox_api30`: mở app nghe nhạc bắt đầu; vào ván
jigsaw đặt đúng/sai nghe P1/im lặng; hoàn thành nghe
chime; mở Settings gạt hai công tắc (nhạc dừng/phát,
SFX tắt/bật); tắt app mở lại — trạng thái công tắc và
chỉ số bản nhạc được giữ. Kết quả ghi vào progress.

### 6.2 Máy thật A23 — tai Paul là chuẩn cuối (cổng phát hành, không chặn merge)

Trên A23 của Paul (bản sideload từ main sau merge):

1. **Nghe thật cả ba tiếng + nhạc:** P1 khi đặt đúng
   (độ trễ cảm nhận được, độ lớn so với nhạc), C2/M1 ở
   hai loại hoàn thành, nhạc nền ở Shelf/màn chơi/màn
   hoàn thành. **Tai Paul là chuẩn cuối** — số đo
   LUFS/bitrate chỉ là cổng cơ học, không thay phán
   nghe.
2. **Công tắc + khởi động lại:** gạt từng công tắc,
   giết app mở lại, xác nhận trạng thái giữ nguyên và
   hành vi đúng §2.6.2.
3. **Audio focus với app nhạc khác:** mở một app nhạc
   (ví dụ Spotify/podcast) đang phát → mở PaperFox:
   nhạc app khác **không** bị game làm dừng bởi SFX;
   khi nhạc nền của game đang phát và app khác giành
   focus → nhạc game tạm dừng; quay lại game và focus
   trở lại → nhạc game phát tiếp (khi công tắc Nhạc
   còn bật).
4. **Im lặng của máy:** âm lượng media = 0 → game im
   lặng theo; app không tự nâng âm lượng.
5. **Widths:** SOUND-1 không có UI mới ngoài hai hàng
   công tắc Settings nên iPhone/iPad/PC widths **không
   áp dụng** cho bề mặt mới nào khác — vẫn theo lệ dự
   án, kiểm bố cục Settings (kèm hai hàng mới) ở 390 dp
   (render thật trên A23), 834/1112 dp (tablet — audit
   code/breakpoint + AVD `paperfox_tab_a11` nếu khả
   thi; ghi rõ width nào render thật, width nào chỉ
   audit).

## §7 — Phạm vi file theo PR + cổng

### 7.1 PR contract (PR này)

- `harness/contracts/SOUND-1.md` (file này)
- `harness/contracts/SOUND-1-provenance.md` (Phụ lục A)
- `harness/progress.md` (mục SOUND-1)

### 7.2 PR test (nhánh `test/sound-1`, base `main` sau khi contract merge)

- Các file test mới tại §4.1 + `harness/tests.lock`
  (cộng dòng).
- Stub tối thiểu: `lib/services/sound_service.dart`
  (interface + hằng + NoOp), `lib/services/
  sound_settings_store.dart` (loader thật — phần này
  không phụ thuộc player), đủ để test biên dịch; ca
  thuộc service thật đỏ đúng thiết kế.
- Không đụng `lib/` ngoài hai file stub trên.

### 7.3 PR feat (nhánh `feat/sound-1`, base `main`)

- `pubspec.yaml`: dòng `audioplayers: 6.8.1` + khai
  báo hai thư mục asset.
- Asset: 13 file tại §2.7.2 + `assets/audio/
  lufs_report.txt` (§2.7.3).
- `lib/services/audioplayers_sound_service.dart`
  (+ backend thật), hoàn thiện `sound_service.dart`
  nếu stub còn thiếu.
- Điểm móc: `jigsaw_play_screen.dart` (một lời gọi
  `playPlace()`), `completion_screen.dart` (một lời
  gọi `playCompletion(`), `app.dart` (sở hữu service,
  truyền xuống, ghi ngược settings + chỉ số),
  `main.dart` (loader), `settings_screen.dart` (hai
  hàng công tắc).
- `harness/thresholds.yaml`: cộng
  `audio_assets_max_mb: 35`.
- `tool/check_e_step.sh`: cộng nhánh `SOUND-1` với
  các assert cơ học sau (mọi assert đều phải có mặt;
  thiếu một assert là PR feat chưa đạt):
  1. 13 file asset tồn tại đúng đường dẫn §2.7.2.
  2. `pubspec.yaml` chứa đúng dòng `audioplayers:
     6.8.1` và cả hai khai báo `assets/audio/music/`,
     `assets/audio/sfx/`.
  3. `harness/thresholds.yaml` chứa
     `audio_assets_max_mb: 35`.
  4. Tổng byte của `assets/audio/` (trừ
     `lufs_report.txt`) ≤ 35 MB.
  5. `lufs_report.txt`: đúng 10 dòng `music` với giá
     trị ∈ [−21, −19]; đúng 3 dòng `sfx` với thời
     lượng trong khoảng §2.7.3.
  6. Grep: đúng 1 lời gọi `playPlace()` trong
     `lib/features/jigsaw_play/jigsaw_play_screen.dart`;
     đúng 1 lời gọi `playCompletion(` trong
     `lib/features/completion/completion_screen.dart`;
     **không** có `import 'package:audioplayers` ở
     bất kỳ file nào ngoài `lib/services/`.
  7. Mỗi ID SOUND-T1-01..36 khai đúng một lần, đúng
     file phân bổ §4.1.
- Dòng ci.yml cho cổng SOUND-1 thuộc PR feat, cài
  bằng Chrome đã đăng nhập của Paul theo luật
  13/12/2026 (phòng tự dán + commit, đọc lại hash
  khớp byte) — như mọi bước trước.

## §8 — Điều kiện merge / xong bước

- **PR contract:** Opus OK trên đúng head + Paul duyệt
  code-owner trên đúng head — lời duyệt đó đồng thời
  là **xác nhận của chính Paul cho §0** (phán Q2–Q8 +
  96 kbps, điều kiện 3 của verdict soát lại cổng) +
  CI xanh trên head (cổng tĩnh của nhánh contract).
- **PR test:** Opus OK + Paul duyệt đúng head; đóng
  không merge theo tiền lệ chồng (feat base `main`
  mang đúng bộ test + tests.lock của nhánh test, diff
  rỗng).
- **PR feat:** Opus OK + Paul duyệt đúng head + CI
  5/5 (gồm bằng chứng build §2.1.3) + cổng
  `check_e_step.sh SOUND-1` OK + suite xanh tại máy
  hai lượt độc lập.
- **Bước 9** trên main sau merge: toàn suite +
  verify_tests_lock (đếm dòng độc lập) + các cổng cũ
  (UI-5, UI-3.1, RAMP-1, S3-09) + cổng SOUND-1 đều OK.
- §6 chạy sau merge, không chặn merge; kết quả §6.2
  do Paul phán bằng tai.

## §9 — Ghi nhận

### 9.1 Kiểm xung đột với điểm ghim của các bước trước

- Bảng sự kiện analytics S4-01: SOUND-1 **không** thêm
  sự kiện — loader và service không bắn analytics (như
  `loadInitialThemeMode`).
- Nghi thức hoàn thành UI-3/UI-3.1: không đổi một
  dòng hình học/thời lượng; chime chỉ móc lệnh ở
  `initState`, tier nào cũng phát (§2.3.3).
- Settings UI-2: màn vẫn stateless/câm; cơ chế khoá
  settings dùng lại, không migration.
- SA-RL-6 (S4-03): giữ nguyên 150 MB (§2.7.4).
- Golden đã khóa: không đổi byte (§5).

### 9.2 Nợ và việc không thuộc bước này

- Cập nhật Phụ lục A bằng hash file chuyển mã phát
  hành: ghi ở PR feat/progress (§2.7.2); PR docs bổ
  sung phụ lục nếu cần là việc sau, không chặn bước.
- Hành vi audio focus trên iOS: để sau Android launch
  (như mọi bước trước).
- SPLASH/PLAY-1 dùng lại SoundService: thuộc contract
  của từng bước đó.

### 9.3 Chưa có nguồn — cấm tự điền

- Số get-size CI 71,4 MB của main `c0f27fb8`: số của
  verdict cổng, phòng không tự đọc được log CI
  (§1.4) — chỉ dùng làm căn cứ ước lượng, không phải
  số cổng.

### 9.4 Hồ sơ lý do (rút gọn)

SOUND-1 tồn tại vì game đang hoàn toàn im lặng: người
chơi không có phản hồi thính giác cho khoảnh khắc đặt
đúng (khoảnh khắc thưởng cốt lõi của jigsaw) và màn
hoàn thành thiếu tiếng "kết" đi cùng nghi thức hình
ảnh đã đầu tư ở UI-3. Thiết kế giữ game **yên tĩnh có
chủ đích**: ghép sai im lặng (không phạt), nhạc cổ điển
thật ở mức nền, hai công tắc tắt được từng lớp — hợp
khán giả chơi thong thả của PaperFox và hồn "tập tranh
bảo tàng". Mọi lựa chọn kỹ thuật (thư viện mỏng, một
điểm móc mỗi tiếng, trần dung lượng riêng) đều nhằm
giữ blast radius nhỏ nhất trước mốc phát hành.

### 9.5 Sự kiện đã kiểm chứng (sự kiện → nguồn)

| Sự kiện | Nguồn |
|---|---|
| Bộ ba P1/C2/M1 + ghép sai im lặng; kho 10 bản khóa sổ; 2 công tắc | Paul chốt — `queue-sound-1.md`, `sound1-sourcing-2026-12-14/SOURCES.md` (duyệt tai 14/12/2026) |
| Phán Q2–Q8 + 96 kbps | §0.2 nguyên văn — `PAUL-RULINGS.md` (20:15 + 20:16 AEDT 15/12/2026) |
| CHỈNH-1/CHỈNH-2 + điều kiện build/audio focus | Verdict cổng Opus `7729463294` trên issue #2 |
| Trần asset ~35 MB; ước tải về ~102 MB; 3 điều kiện chốt cổng | Verdict soát lại cổng trên issue #2 (hồ sơ phòng `sound1-design-2026-12-15/`) |
| audioplayers stable mới nhất = 6.8.1 (2026-06-27), env Dart ^3.6.0 / Flutter >=3.44.0; audioplayers_android 5.3.0 | pub.dev API chính thức, tra 15/12/2026 (§2.1.1) |
| `AudioContextAndroid` có các trường audioFocus/contentType/usageType/stayAwake; `PlayerMode.lowLatency`; `AudioPlayer.setAudioContext` | Tài liệu API pub.dev của audioplayers_platform_interface / audioplayers, tra 15/12/2026 |
| Điểm móc `_resolvePlacement`, `_pick`, `CompletionScreen`, loader theme | Đọc code main `c0f27fb8` — gói thiết kế PROPOSAL.md phụ lục + audit lại khi viết contract (§1.2, §1.3) |
| SA-RL-6: get-size total MAX, trần 150 MB | `tool/check_release_aab.sh` dòng 16–17, 217–228 + S4-03 §7 trên main `c0f27fb8` |
| AGP 9.3.1 / Kotlin 2.4.20 / minSdk 24 | `android/settings.gradle.kts`, `android/app/build.gradle.kts` trên main `c0f27fb8` |
| Nguồn gốc 13 asset (hash/LUFS/thời lượng) | Phụ lục A — `SOUND-1-provenance.md` (đo tại máy 15/12/2026) |
| audioplayers 6.8.1 không đưa sự kiện focus lên Dart; plugin tự pause/phát lại khi mất focus tạm thời, pause không phát lại khi mất hẳn; `PlayerMode.lowLatency` không phát sự kiện completion | Mã nguồn archive pub.dev audioplayers 6.8.1 / audioplayers_platform_interface 7.2.0 (`audio_event.dart`, `player_mode.dart`) / audioplayers_android 5.3.0 (`WrappedPlayer.kt`, `FocusManager.kt`), soát Opus 15/12/2026 |

### 9.6 Kiểm §12 trước khi nộp (kê khai của phòng)

- **§12.1 (áp nguyên văn phải kiểm chứng từng khối):**
  hai trích đoạn nguyên văn tại §0.3.1 được đối chiếu
  với gói thiết kế đã sửa trong hồ sơ phòng; nguyên
  văn phán của Paul tại §0.2 chép đúng
  `PAUL-RULINGS.md`.
- **§12.2 (tự làm mutant):** áp cho PR test/feat —
  contract này ghim sẵn các ca phân biệt hành vi (một
  P1 kể cả swap hai vế đúng T1-06; duck gỡ đúng một
  lần T1-34/36; context focus T1-29) để mutant đổi
  điều kiện phát/duck/focus đều bị bắt.
- **§12.3 (stub tối thiểu cho PR test):** đã ghim tại
  §7.2.
- **§12.4 (kiểm lại cả text Opus cho):** số liệu của
  verdict (SA-RL-6, trần, điều kiện) đã đối chiếu với
  code/script thật tại §1.4/§2.1; điểm chưa kiểm chứng
  được (số CI 71,4 MB) ghi rõ tại §9.3 thay vì áp mù.
- **§12.5 (định nghĩa viết chặt ngay từ bản đầu):**
  tên hàm/khoá/hằng/đường dẫn/định dạng báo cáo đều
  ghim cứng trong §2; điểm duy nhất chưa có nguồn
  (focus) nay đã có nguồn tại §9.5, không còn điểm treo; §9.3 chỉ còn số CI 71,4 MB với
  luật dừng, không viết thành đặc tả đoán.
- **§12.6 (quyết định của Paul chỉ tính khi là của
  chính Paul):** §0.2 + §8 — lời duyệt §0 trên đúng
  head của PR này là xác nhận của chính Paul cho toàn
  bộ phán Q2–Q8 + bitrate.

# Contract MENU-1 — Hamburger + trang Menu + màn Sound (gộp erratum SOUND-1: Piece Snap Feedback) + Store trong Menu

**Trạng thái: CHỜ OPUS SOÁT VÀ PAUL DUYỆT §0.** Contract này cụ thể
hoá cổng thiết kế MENU (PR draft #159, tài liệu
`harness/drafts/MENU-gate.md` trên nhánh `proposal/menu-gate`) sau khi
Paul đã phán toàn bộ điểm mở của cổng: các quyết định gốc (§0 của tài
liệu cổng), áp soát Carbon (phán 19:11 AEDT 16/12/2026) và **gói 6 câu
cuối Q1/Q2/Q3/Q4/Q7/Q9 (duyệt cả gói 19:29 AEDT 16/12/2026)**. Chưa
duyệt §0 thì không viết PR test.

Nguồn quyết định: tài liệu cổng MENU §0/§0A/§0B (bản trên nhánh
`proposal/menu-gate` head `9db7aaa`), hồ sơ draft
`menu-draft-2026-12-16/` (mock v4), erratum SOUND-1 tại
`queue-sound1-erratum-placement-feedback.md`, quét review đối thủ tại
`competitor-settings-review-scan-2026-12-16.md`.

> **ERRATUM §3 (VINTAGE) 25/12/2026 — MENU TRONG VÁN CỦA MÀN CHƠI VINTAGE KHÔNG CÒN "NGOÀI PHẠM VI" — chờ soát của điều phối + comment §0 của chính Paul trên head cuối.** §3 của contract này ghi "Menu Pause đầy đủ trong ván (Resume/Restart/Quit): không có ở bước này" — câu đó nay chỉ áp cho **màn chơi cũ** và phạm vi gốc của MENU-1. Màn chơi vintage (PR #205) có menu trong ván riêng, định nghĩa duy nhất ở **erratum PLAY-1 §2.20 (VINTAGE) cùng ngày** trong `harness/contracts/PLAY-1.md`: thanh trên một nút menu 3 gạch; menu 4 dòng "Back to Home · Keep Playing · Restart · Settings"; Restart hỏi lại trước khi xoá ván; Settings trong ván = Sound + Theme + Keep screen on; màn hoàn thành không có menu và không có lối mở Settings. Nguồn quyết: ghi nhận điều phối `8051988238`, `8052005632`; riêng điểm màn hoàn thành không có lối mở Settings: `8050884949` mục 3 và `8050842069` mục 4 (chat của người dùng, chưa phải §0). MENU-1 không định nghĩa lại menu đó; nhãn "Settings" có chữ s áp cả trong menu vintage. §3 sửa đúng dòng đầu như dưới đây; mọi phần khác của MENU-1 giữ nguyên.

## §0 — Quyết định trình Paul

### 0.1 Phạm vi đã chốt từ trước (không mở lại ở PR này)

1. **Danh sách menu (Paul duyệt 18:14 AEDT 16/12/2026, "Anh ok nhé"):**
   trên màn hình chính có đường vào **Setting · Sound · Privacy**:
   - **Sound** (mở nhanh): Music bật/tắt; Sound Effects bật/tắt; phản
     hồi đặt mảnh 3 trạng thái (mục §0.1.4 dưới đây).
   - **Setting**: Appearance; Keep-screen-on khi đang chơi (hàng phụ,
     trình bày nhỏ gọn); Restore Purchases; Support (email
     `paperfoxtail.support@gmail.com`); About (phiên bản,
     PaperFoxtail); Rate the App; Show Intro Again.
   - **Privacy**: mở Privacy Policy — link ngoài tới URL policy chính
     thức `https://paperfox-jigsaw-puzzles-67b64.web.app/privacy-policy`
     (điều kiện ship ở §2.8.3; xung đột với S4-02 đã kê khai ở §0.4(a)).
2. **Hình thức vào menu (đổi hướng 18:50, duyệt vị trí 18:58, khung
   đĩa theo §0A.8 của cổng):** KHÔNG dùng dải thẻ dưới masthead. Trên
   home chỉ có **một nút hamburger ở vị trí A — cuối hàng masthead,
   bên phải chữ "PaperFox"**, có **khung đĩa** như nút back (đĩa 40 dp
   nền token `tray`, viền `edge`, vùng chạm 48×48 dp), **không kèm chữ
   "Menu"** trên màn hình; nhãn semantics của nút là **"Menu"**. Vị
   trí B (trái masthead) đã loại. Bấm hamburger mở **một trang Menu
   riêng** (không drawer, không bottom-sheet).
3. **Store vào trang Menu (lệnh 18:59):** home **bỏ hẳn** chữ Store ở
   hàng tiện ích trên cùng. Trang Menu có hàng **Store › ở đầu danh
   sách**; màn Store hiện 5 gói level: Level 1 (`level1_pack`) mua
   thật, giá hiển thị lấy từ `priceString` của RevenueCat (không ghi
   cứng); **Level 2–5 hiện thẻ tĩnh "Coming Soon", tuyệt đối không
   hiện nút giá**. Đường mua hiện tại qua tile khoá trong folio →
   Store (màn Store cũ) **không đổi**. Trạng thái Owned đồng bộ giữa
   mọi bề mặt mua (§2.6.4).
4. **Erratum SOUND-1 gộp vào contract này (Paul quyết 17:53 AEDT
   16/12/2026; nhãn theo soát Carbon):** mục chọn phản hồi đặt-đúng
   **"Piece Snap Feedback"** với 3 lựa chọn **Chime | Haptic | Off**,
   **mặc định Haptic**, thiết kế chung một chỗ với mục Sound (một cài
   đặt, một UI, một nơi lưu):
   - Chime = tiếng P1 hiện tại, giữ nguyên asset và hành vi (SOUND-1
     §2.3.1); Haptic = rung nhẹ một nhịp kiểu light impact, đúng một
     lần mỗi lần đặt đúng (một phản hồi duy nhất mỗi lần thả, như Q7
     của SOUND-1); Off = không phản hồi.
   - Chỉ áp cho đặt-đúng ở mode Jigsaw. Đặt sai: im lặng, không rung.
     Words: không đổi (không phản hồi từng token). Chime hoàn thành
     C2 / masterpiece M1: giữ nguyên là âm thanh.
   - Chọn Chime mà công tắc Sound Effects đang Tắt thì không phát
     tiếng (Sound Effects là cổng chung của SFX — SOUND-1 §2.6.2), và
     UI phải nói rõ trạng thái đó (§2.4.4). Rung tôn trọng cài đặt
     haptic của hệ điều hành.
   - **Máy không có motor rung:** luật dự phòng ở §2.4.5.
   - Nghiệm thu §6.2 của SOUND-1 vẫn đứng (Paul xác nhận 17:51 AEDT
     16/12/2026, "a check mục sound là ok r nhé"); erratum này xuất
     phát từ cảm giác chơi thật (nhạc + ting chồng nhau gây mất tập
     trung), **không phải lỗi của feat SOUND-1 đã merge**.
5. **Nút back (qua phản hồi 18:58):** các màn con dùng **nút back đĩa
   tròn** (đĩa 40 dp nền `tray`, viền `edge`, chevron `ink`, vùng
   chạm 48×48 dp, đúng token hai mode), nhãn semantics **"Back"**.
   **Home là màn gốc — tuyệt đối không có nút back.**
6. **Mọi công tắc/lựa chọn PHẢI lưu bền qua restart và PHẢI có test
   persist** (Music, Sound Effects, Snap Feedback, Appearance,
   Keep-screen-on). Căn cứ: quét review đối thủ — công tắc tự bật lại
   sau khi tắt khiến người chơi gỡ app. Bộ kịch bản persist bắt buộc
   ở §4.2 (nhóm P) — nguyên văn cổng §5.1.
7. **Không hiệu ứng chớp sáng khi đặt mảnh** — nguyên tắc đứng (một
   case review nghiêm trọng liên quan rối loạn co giật ở game khác).
   Phản hồi đặt mảnh chỉ là tiếng Chime, hoặc rung nhẹ, hoặc không gì.
8. **Áp dụng + kiểm thử ở cả light mode và dark mode, test đo KẾT
   QUẢ nhìn thấy bằng ngưỡng pixel cụ thể** (§4.2 nhóm V — luật Paul
   15/12/2026); kiểm các bề rộng **phone (~390 dp) / tablet (768 dp
   dọc, 1024–1180 dp ngang) / desktop** — nói rõ width nào render
   thật, width nào audit code (§6).
9. **Lối tắt âm thanh TRONG VÁN (cổng §0.9/§0A.2):** người chơi đang
   ghép phải chỉnh được Music / Sound Effects / Snap Feedback ngay
   trong ván, không bị đá ra khỏi bàn ghép. Hình thức đã đóng khung ở
   cổng: mở **chính màn Sound dưới dạng overlay** từ bề mặt tạm dừng
   trong ván, dùng chung một settings store. Điểm kê khai về bề mặt
   "Pause" hiện có: §0.4(c).

### 0.2 Gói 6 câu cuối — nguyên văn phán của Paul (duyệt cả gói, chat 19:29 AEDT 16/12/2026)

> - Q1: bỏ hẳn icon ⚙ và chữ "Privacy Policy" ở hàng trên cùng khi
>   hamburger vào — một đường vào duy nhất, tránh hai lối trùng nhau.
> - Q2: Music/Sound Effects chỉ ở màn Sound (+ overlay Pause trong
>   ván), bỏ bản trùng trong Settings — một cài đặt một nơi, đỡ bề
>   mặt test đồng bộ.
> - Q3: giữ lựa chọn "Default" (theo máy) cho Appearance như app hiện
>   tại và cổng UI/UX đã chốt, không rút còn Light/Dark.
> - Q4: màn Sound ở ngang/tablet dùng cột nội dung giới hạn ≤560 dp
>   như trang Menu, không kéo toàn bề rộng.
> - Q7: đặt thêm Restore Purchases ngay gần bề mặt gói khoá/paywall
>   (nơi người chơi hoảng khi mất gói đã mua — theme nặng nhất trong
>   quét review), vẫn giữ trong Setting.
> - Q9: Sound từ trang Menu là trang đầy đủ như draft;
>   bottom-sheet / overlay chỉ dùng cho đường trong ván từ Pause.

### 0.3 Điều kiện chốt cổng đã thi hành trong contract này

- Toàn bộ §5 của tài liệu cổng (persist 4 kịch bản + capability rung;
  đồng bộ tóm tắt sống đọc chuỗi thật; ngưỡng pixel; vùng chạm +
  semantics + ngưỡng layout 1024 dp) được đưa nguyên trạng vào §4
  của contract này thành test bắt buộc — không rút gọn.
- Chuỗi hiển thị mới (tóm tắt sống, chú thích trạng thái) được khoá
  nguyên văn ở §2.3.2/§2.4.4/§2.4.5/§2.6.2/§2.11 — test §4 assert đúng các chuỗi
  này, không assert qua biến trong store (luật cổng §5.2).
- Mock chuẩn hình ảnh: bộ v4 trong `harness/drafts/menu-gate/` (PR
  #159 — 24 PNG: home 10, Menu 8, Sound 4, Store 2; bộ này
  **không có** mock Settings). Riêng mock Settings là bản ở
  hồ sơ draft workspace
  `menu-draft-2026-12-16/settings-*.png` (dựng ở vòng draft
  đầu, dùng lại không đổi), trừ điểm Q2: mock Settings đó
  còn hai hàng Music/Sound Effects — bản code theo contract
  này **bỏ hai hàng đó khỏi Settings** (§2.7.1).

### 0.4 Các điểm phòng tự quyết / kê khai khi viết contract (để Paul/Opus phán)

**(a) Privacy: link ngoài (phán của Paul) ↔ màn policy trong app của
S4-02 — XUNG ĐỘT, kê khai đầy đủ.** Hiện trạng trên main: policy được
đọc **trong app** từ bản text đóng gói (`PrivacyPolicyScreen`, contract
S4-02 SA-PP-1: "always readable in the app, offline, with no hosted
URL involved"), có cổng tĩnh giữ bản đóng gói khớp byte với
`docs/privacy/privacy_policy.md`, và test đã khoá WID-PP-01/02 ghim
nút chữ "Privacy Policy" trên home. Phán của Paul ở cổng (danh sách
duyệt 18:14 + mock có icon mở-ngoài + dòng "opens in your browser")
là **link ngoài**. Contract này đi theo phán của Paul (§2.8): hàng
Privacy mở URL chính thức bằng `url_launcher` ghim chính xác
**6.3.3** (tra pub.dev ngày 16/12/2026: bản stable mới nhất, archive
sha256 `e8cc955c…`, đòi Dart ^3.11 / Flutter ≥3.41 — máy dự án
Flutter 3.50.1 / Dart 3.14 thỏa; giấy phép BSD-3-Clause). Hệ quả kê
khai: (i) phụ thuộc mới vào pubspec; (ii) `PrivacyPolicyScreen` và
cổng đồng bộ text của S4-02 thành mồ côi — contract này **không**
xoá chúng (ngoài phạm vi), chỉ ngắt đường vào từ home; Opus phân xử (verdict 7764812716): màn trong app không còn lối vào, giữ nguyên ở bước này (§9.2); (iii) test WID-PP-01/02
vào diện sửa-khoá có kiểm soát (§4.3); (iv) người chơi mất khả năng
đọc policy khi offline — đánh đổi đã nằm trong phán link ngoài.
Nếu Opus/Paul đổi ý giữ màn trong app, các điểm đổi là: §2.8, ca
MENU-T1-12, assert cổng §7.3 mục 6 — đã đánh dấu (a) ở từng chỗ.

**(b) Key cờ splash: dùng key đang chạy `splash_seen`, không tạo key
mới.** Cổng §0A.10 dặn "chốt trước tên key giao tiếp cờ splash
(`has_seen_intro`)". Nhưng SPLASH đã merge (PR #157, main
`800c07dca1`) với key thật là **`splash_seen`** (hằng
`splashSeenSettingKey` trong `lib/services/splash_settings_store.dart`,
giá trị `'yes'`, contract SPLASH §0.1). Contract này lấy `splash_seen`
làm key duy nhất: hàng Show Intro Again hiện khi cờ đã ghi (§2.7.5).
Không tồn tại key `has_seen_intro` ở đâu trong code — ghi nhận để
Opus đối chiếu, tránh hai key song song. Cờ cấu hình tĩnh của cổng §0A.10 (ẩn hàng cho tới khi SPLASH merge) không còn cần: SPLASH đã merge ở main 800c07dc, hàng hiện theo cờ splash_seen (§2.7.5).

**(c) Bề mặt "Pause" trong ván: hiện CHƯA có menu Pause.** Đo trên
main: `JigsawPlayScreen` có AppBar với hai action Preview/Hint,
không có nút/menu Pause; `WordPlayScreen` có AppBar trống. Phán của
cổng nói "overlay từ Pause" — contract này cụ thể hoá thành: **một
action âm thanh trên AppBar của cả hai màn chơi** (icon loa trong
đĩa như ngôn ngữ nút back/hamburger, nhãn semantics "Sound"), bấm
mở overlay màn Sound (§2.5). Không xây menu Pause đầy đủ ở bước này
(ngoài phạm vi; ván vẫn thoát bằng Back như hiện tại). Nếu Opus yêu
cầu đúng chữ "menu Pause", điểm đổi là §2.5 + ca MENU-T1-36/37.

**(d) Keep-screen-on: cơ chế seam kênh nền, không thêm gói.**
Contract này đặc tả một `WakelockService` (seam kiểm thử được) bọc
MethodChannel của chính app tới Android `FLAG_KEEP_SCREEN_ON` (và
no-op an toàn trên nền khác), thay vì thêm gói `wakelock_plus`.
Lý do: Android-first, phạm vi chỉ là một cờ cửa sổ khi đang ở màn
chơi; thêm gói là bề mặt phụ thuộc không cần thiết. Nếu Opus chọn
gói, điểm đổi là §2.9.2 + assert cổng §7.3 mục 1. iOS để sau cùng
lộ trình iOS của dự án.

**(e) Restore Purchases ở "bề mặt paywall" (Q7): đọc theo đúng bề
mặt đang chạy.** Đo trên main: tile khoá trong folio mở **StoreScreen
cũ**, và màn đó **đã có** nút "Restore" (S3-03 SA-SR-1/2/3, khoá ở
`store_screen.dart`). Vậy phần Q7 còn thiếu thật là: (i) màn Store
**mới trong Menu** cũng phải có Restore (§2.6.3); (ii) hàng Restore
trong Settings (§2.7.3). StoreScreen cũ giữ nguyên Restore như hiện
tại — không sửa. Nếu Paul muốn Restore ở thêm bề mặt khác (vd hộp
thoại khoá), đó là việc ngoài contract này.

**(f) Chuỗi mới do phòng đặt (trình duyệt cùng §0):** các chuỗi
tiếng Anh ở §2.3.2 (tóm tắt sống), §2.4.4 (dòng muted), §2.4.5 (chú
thích máy không rung), §2.6.2 (nhãn gói), §2.11 (chú thích Keep screen on) do phòng soạn theo giọng
văn hiện hành của app; Paul duyệt §0 là duyệt luôn các chuỗi này.

**(g) Nhãn "Settings" (ERRATUM 24/12/2026 — Paul xác nhận trong chat điều phối, ghi nhận ở issue #2 `8007657811`; §0 của chính Paul trên head cuối của PR erratum):** hàng trên trang Menu ghi
**"Settings"** (có chữ s). Mọi nhãn nhìn thấy trong game cho điểm vào
cài đặt đều là **"Settings"** — trang Menu, hộp Restart của màn chơi,
và tiêu đề màn đích (vốn đã là "Settings"). Không bề mặt nào ghi
"Setting" trơ. Không đổi tên biến/hàm/khoá trong code
(`onSettingSelected`, `splashSeenSettingKey`, …) — đó không phải nhãn
người chơi nhìn thấy.

**(h) Màn Store trong Menu là màn MỚI, StoreScreen cũ giữ nguyên.**
Màn mới (`MenuStoreScreen`) dùng chung `StoreService`/entitlement
của shell như StoreScreen cũ; StoreScreen cũ vẫn là đích của tile
khoá trong folio (luật §0.1.3: đường mua đó không đổi). Hai màn
cùng đọc một nguồn entitlement nên trạng thái Owned đồng bộ theo
cấu trúc (§2.6.4), và §4 có ca kiểm riêng.

### 0.5 Điểm Paul quyết khi duyệt §0 (mặc định của contract ghi kèm)
1. Đồng hồ ván (Stopwatch) khi mở overlay Sound trong ván: mặc
   định vẫn chạy (§2.5 không dừng).
2. Mô tả gói "125 prints · all 5 themes" (§2.6.2, theo mock v4):
   Level 2–5 là hứa nội dung chưa có; số 125 ghi cứng, khác tinh
   thần UI-5 X3. Mặc định: giữ chuỗi mock v4.
3. Show Intro Again: mặc định bản dài không chạm bỏ qua, tạm dừng
   nhạc (§2.7.5); muốn chạm bỏ qua thì cần erratum SPLASH §1.1 +
   test riêng.
4. Snap Feedback mặc định Haptic áp cả người chơi cũ khi cập nhật
   (MENU-T1-34); người tắt rung chạm của hệ điều hành sẽ không cảm
   thấy gì dù giao diện ghi Haptic.

## §1 — Hiện trạng đo được (main `800c07dca1`)

### 1.1 Hàng trên cùng của home — ba nút sắp bỏ

`lib/features/theme_select/theme_select_screen.dart`:
- `_appBarActions()` (dòng ~472–511) dựng đúng 3 action khi shell
  truyền callback: `TextButton.icon` icon `Icons.storefront` + chữ
  **'Store'** (dòng 486), `TextButton` chữ **'Privacy Policy'**
  (dòng ~491), `IconButton` `Icons.settings` với semanticLabel
  'Settings' + tooltip 'Settings' (dòng 503).
- Ở **ngang hai cột**, AppBar riêng không dựng; **masthead rút gọn
  mang cùng ba nút đó** (chú thích mã tại `_appBarFor`: "the reduced
  masthead carries the same three action buttons (§2.5.2)") — blast
  radius của MENU-1 gồm cả hai dạng.
- Shell truyền cả ba callback vô điều kiện (`lib/app.dart` dòng
  520–530): `onStoreSelected` (mở Store rồi `_reloadThemes()`),
  `onPrivacySelected` (`_openPrivacyPolicy`), `onSettingsSelected`
  (`_openSettings`). `_anyAppBarCallback` quyết định có AppBar hay
  không.
- Luật cũ bị thay: UI-2 §4 T3-09 — ba nút phải vừa 320 dp ở 200%
  text (lý do padding ngang 2 dp). Bỏ ba nút thì ràng buộc đó hết
  đối tượng; hamburger mới có luật riêng ở §2.2.3.

### 1.2 Settings hiện tại

`lib/features/settings/settings_screen.dart` — `SettingsScreen`:
radio 3 lựa chọn **"Light mode" / "Dark mode" / "Default"** (UI-2
§0.1, nhãn Paul chốt 7546533323) + hai hàng công tắc **Music**
(key `settings-music-toggle`) / **Sound effects** (key
`settings-sound-toggle`) của SOUND-1 §2.6.3 — hai hàng chỉ hiện khi
shell truyền đủ value + callback; bề mặt độc lập (test/golden đã
khoá) truyền neither nên giữ nguyên byte. Q2 (§0.2) bỏ hai hàng này
khỏi Settings ở bản shell thật.

### 1.3 Cơ chế settings hiện có (dùng lại nguyên mẫu)

- Bảng settings key-value của drift (S1-02), không đổi schema.
  Key đang chạy: `theme_mode` (UI-2), `music_enabled`,
  `sound_enabled`, `music_track_index` (SOUND-1 §2.6.1, hằng trong
  `lib/services/sound_settings_store.dart`, giá trị `'on'`/`'off'`),
  `splash_seen` = `'yes'` (SPLASH §0.1).
- Mẫu loader đọc trước runApp: `loadInitialSoundSettings(dao)` /
  `loadSplashSeen(dao)` — hàm tổng, không bao giờ ném, thiếu key →
  mặc định của Paul, đọc hỏng → rơi về mặc định cả cục.
- Shell (`lib/app.dart`) là nguồn sự thật của mọi công tắc; màn
  hình chỉ nhận value + callback (mẫu SettingsScreen ở §1.2).

### 1.4 Âm thanh và điểm móc phản hồi đặt mảnh

- `SoundService` (SOUND-1 §2.2): shell sở hữu trạng thái qua hai
  entry point dựng service thật (`main.dart`, `main_fake_store.dart`)
  truyền vào `MyApp.soundService`; shell rơi về `NoOpSoundService`
  khi không được truyền (lệ §2.2.4 đã được Opus chấp nhận).
- P1 phát tại đúng một điểm: `playPlace()` gọi một lần trong
  `jigsaw_play_screen.dart` (cổng SOUND-1 assert đúng 1 lần) tại
  `_resolvePlacement` nhánh đúng (Q7 SOUND-1: một tiếng mỗi lần thả,
  kể cả swap về nhà). Words không có điểm móc theo token.
- Capability rung / wakelock: **chưa có** seam nào trong `lib/`;
  pubspec **chưa có** `url_launcher` hay gói wakelock (đo tại main
  `800c07dca1`).

### 1.5 Store và entitlement hiện tại

- `StoreScreen` (S3-03): một gói `level1_pack`, nút `Buy for
  {priceString}`, nút **Restore** (SA-SR-1/2/3), cờ khoá Buy/Restore/
  Retry khi đang xử lý. Là đích của tile khoá trong folio
  (UI5-T1-24) và của nút Store trên home hiện tại.
- Chưa tồn tại gói Level 2–5 nào trong RevenueCat/app — các gói đó
  trong màn Store mới chỉ là thẻ tĩnh "Coming Soon" (§2.6.2).
- `EntitlementService` là nguồn sự thật Owned; kệ đọc lại sau khi
  Store đóng (`_reloadThemes`).

### 1.6 Blast radius đã soi

- **Test đã khoá chạm hàng trên của home:** `analytics_flow_test.dart`
  (dòng 244: `tester.tap(find.text('Store'))`),
  `unlock_flow_test.dart` (dòng 167/179: tap 'Store'),
  `privacy_policy_test.dart` (WID-PP-01/02: tap chữ 'Privacy Policy'
  trên home), `settings_screen_test.dart` (dòng 210–230: tap
  semantics 'Settings' — ca này bơm SettingsScreen độc lập hay qua
  home sẽ phân loại ở PR test), `theme_invariance_test.dart` và
  `ui2_dark_goldens_test.dart` (truyền các callback của kệ),
  `sound_toggles_test.dart` (hai hàng Music/SFX trong Settings —
  đối tượng của Q2). Tất cả vào diện kê khai §4.3.
- **Golden đã khoá sẽ đổi hình:** bộ `theme_select*.png` (7 file:
  theme_select, _dark, _continue, _continue_dark, _drawer,
  _drawer_dark, _landscape — AppBar/masthead nằm trong khung),
  `settings_light.png` / `settings_dark.png` (nếu bề mặt golden
  truyền công tắc — phân loại ở PR test), `jigsaw_play*.png` (3
  file — AppBar thêm action âm thanh). Lệ sinh golden ở §5.
- **Cổng cũ ghim các bề mặt này:** UI-2 (T3-09 vừa 320 dp), UI-5
  (§2.1.1 AppBar của kệ; §2.5.2 masthead ngang), S3-02 (SA-ST-4:
  shell luôn nối điểm vào Store), S4-02 (SA-PP-4: shell luôn nối
  điểm vào policy; cổng đồng bộ text policy đóng gói), SOUND-1
  (§2.6.3 hai hàng Settings; §7.3 assert 6: `playPlace()` đúng 1
  lần — assert đó giữ nguyên vì điểm gọi không đổi, chỉ hành vi
  trong service phân nhánh theo cài đặt).
- **Analytics:** 7 event hiện hành (SOUND-1/privacy đã đối chiếu)
  — MENU-1 **không thêm event nào**; đường Menu → Store bắn
  paywall_view qua _openStore như mọi điểm vào store;
  Menu/Sound/Settings không log (khai báo để cổng privacy
  không phải đối chiếu lại).
- tests.lock hiện tại: **136 mục** (đếm dòng tại main `800c07dca1`).

## §2 — Đặc tả

### 2.1 Kiến trúc: một settings store, shell là nguồn sự thật

2.1.1 **Key mới** (bảng settings hiện có, không đổi schema, mẫu
SOUND-1 §2.6.1), hằng đặt trong file mới
`lib/services/menu_settings_store.dart`:
- `snap_feedback` — giá trị `'chime'` / `'haptic'` / `'off'`.
  Thiếu key → mặc định theo §2.4.3 (Haptic, hoặc Chime khi máy
  không rung). Giá trị lạ → rơi về cùng mặc định đó.
- `keep_screen_on` — giá trị `'on'` / `'off'`; thiếu key → `'off'`.

2.1.2 **Loader đọc trước runApp** (mẫu §1.3):
`loadInitialMenuSettings(dao, {required bool hasVibrator})` trả
`(snapFeedback, keepScreenOn)`; tổng, không bao giờ ném, không bắn
analytics. `hasVibrator` lấy từ seam §2.9.1 ở entry point. Cả hai
entry point (`main.dart`, `main_fake_store.dart`) gọi loader này
cùng các loader hiện có và truyền kết quả vào shell.

2.1.3 **Shell sở hữu trạng thái:** `MyApp` giữ hai giá trị trên như
giữ Music/Sound Effects hiện tại; mọi màn (Menu, Sound, Settings,
overlay trong ván) chỉ nhận value + callback. Một thay đổi ở bất
kỳ bề mặt nào ghi DAO ngay tại callback (mẫu SOUND-1 §2.6.2) và
mọi bề mặt đang mở đọc lại cùng nguồn khi hiện lại — đây là cơ chế
bắt buộc cho test đồng bộ tóm tắt §4.2 ca MENU-T1-50 (và
MENU-T1-37).

2.1.4 **Seam mới dựng ở entry point** (mẫu §2.2.4 của SOUND-1):
`HapticsService` và `WakelockService` thật dựng ở hai entry point,
truyền vào shell qua tham số; shell rơi về bản no-op khi không
được truyền (môi trường test không plugin). Tên/chữ ký tham số
ghim ở PR test theo §7.2.

### 2.2 Home: hamburger đĩa thay ba nút

2.2.1 `ThemeSelectScreen` **bỏ hẳn** cả ba action của §1.1 ở cả
hai dạng (AppBar dọc + masthead rút gọn ngang): không còn nút chữ
'Store', không còn nút chữ 'Privacy Policy', không còn `Icons.settings`.
Tham số `onStoreSelected` / `onPrivacySelected` / `onSettingsSelected`
**bị xoá** khỏi bề mặt màn hình; thay bằng một tham số duy nhất
`onMenuSelected` (shell luôn truyền ở bản thật).
`onMenuSelected == null` → không vẽ hamburger (bề mặt đứng
một mình giữ nguyên).

2.2.2 **Nút hamburger:** icon `Icons.menu` đặt trong **đĩa 40 dp**
nền token `tray`, viền `edge` (mẫu ngôn ngữ đĩa của nút back §0.1.5
và cổng §0A.8), ở **cuối hàng masthead, bên phải chữ "PaperFox"**
(vị trí A) ở cả dạng dọc và dạng ngang hai cột. Vùng chạm 48×48 dp.
Không in chữ "Menu"; **nhãn semantics đúng "Menu"**. Home không có
nút back ở bất kỳ dạng nào.

2.2.3 Luật vừa: masthead sau thay đổi phải vừa 320 dp ở 200% text
(kế thừa tinh thần UI-2 T3-09 cho bề mặt mới) — ca MENU-T1-06.

2.2.4 Bấm hamburger → shell mở trang Menu (§2.3) bằng route đẩy
như các màn con hiện tại; quay lại bằng nút back đĩa của trang
Menu hoặc cử chỉ Back hệ thống đều về đúng home, kệ giữ nguyên
trạng thái ngăn đang mở (không reset session kệ). Khi route
Menu pop về home, shell gọi _reloadThemes() (S3-04 SA-PS-5),
giữ ngăn đang mở.

### 2.3 Trang Menu

2.3.1 `MenuScreen` mới (`lib/features/menu/menu_screen.dart`):
header gồm nút back đĩa tròn (§0.1.5) + tiêu đề **"Menu"**; thân
là **một thẻ gộp 4 hàng**, mỗi hàng cao 76 dp: icon trong đĩa
`tray` + nhãn + **dòng tóm tắt trạng thái sống** + chevron (hàng
Privacy dùng icon mở-ngoài thay chevron). Dưới thẻ: dòng giải
thích tính lưu bền; chân trang: tên app + PaperFoxtail + phiên bản
(đọc từ package info, không ghi cứng — ghi chú draft §9).

2.3.2 **Bốn hàng và chuỗi tóm tắt khoá nguyên văn** (test assert
đúng chuỗi này trên UI thật):
0. **Store** › — tóm tắt: `Level packs · Level 1 owned` khi đã sở
   hữu; `Level packs · Level 1 not purchased` khi chưa. → §2.6.
1. **Sound** › — tóm tắt theo mẫu
   `Music {on|off} · Effects {on|off} · Feedback: {Chime|Haptic|Off}`,
   vd `Music on · Effects on · Feedback: Haptic`. → §2.4.
2. **Settings** › — tóm tắt theo mẫu
   `Theme: {Light|Dark|Default} · Keep screen on: {On|Off}`, vd
   `Theme: Light · Keep screen on: Off`. → §2.7.
3. **Privacy** ↗ — nhãn hàng **"Privacy"**, tóm tắt đúng nguyên
   văn `Privacy Policy — opens in your browser`. → §2.8.

2.3.3 **Tóm tắt là trạng thái sống:** hàng đọc giá trị từ cùng
nguồn shell tại thời điểm trang Menu hiện (mỗi lần route Menu
được hiện lại sau khi quay về, chuỗi phải phản ánh thay đổi vừa
làm ở màn con — kể cả thay đổi làm trong overlay giữa ván rồi
thoát ra). Cấm cache chuỗi ở lần dựng đầu. Cơ chế: §2.1.3.

2.3.4 Bề rộng: trang Menu ở ngang/tablet/desktop dùng **cột nội
dung giới hạn ≤560 dp** như mock; phone dọc toàn bề rộng trừ
padding chuẩn của app.

### 2.4 Màn Sound và Piece Snap Feedback

2.4.1 `SoundScreen` mới (`lib/features/menu/sound_screen.dart`)
là **một bề mặt duy nhất dùng cho cả ba đường vào**: trang đầy đủ
từ trang Menu (Q9), overlay trong ván jigsaw và overlay
trong ván words (§2.5). Bề mặt nhận đủ
value + callback từ shell: Music, Sound Effects, Snap Feedback.

2.4.2 Nội dung, theo thứ tự: hàng **Music** (công tắc); hàng
**Sound effects** (công tắc); cụm **"Piece Snap Feedback"** với
dòng phụ đúng nguyên văn `Jigsaw mode only`, dưới là segmented 3
nấc **Chime | Haptic | Off** mang thuộc tính nhóm chọn-một (role
radio) + cờ `selected` khớp kho cài đặt (§4.2 ca MENU-T1-47).
Hai công tắc giữ key SOUND-1 settings-music-toggle /
settings-sound-toggle.

2.4.3 **Mặc định và ghi:** lựa chọn ghi DAO ngay khi chạm
(key §2.1.1). Mặc định khi thiếu key: **Haptic**; ngoại lệ máy
không rung ở §2.4.5.

2.4.4 **Trạng thái Sound Effects TẮT (khoá nguyên văn):** ô
**Chime** trên segmented bị **mờ + disabled** (không chọn được;
nếu đang chọn Chime thì lựa chọn vẫn giữ nguyên trong kho, chỉ
hiệu lực phát tiếng bị cổng Sound Effects chặn như SOUND-1) và
hiện dòng chú thích đúng nguyên văn
`Sound effects are currently muted` ngay dưới segmented. Bật lại
Sound Effects → ô Chime sáng lại, dòng chú thích biến mất.

2.4.5 **Máy không có motor rung (khoá):** ở **lần chạy đầu**
(kho settings chưa có key `snap_feedback`) mà seam §2.9.1 báo
`hasVibrator == false`: giá trị ban đầu là **Chime** (không phải
Haptic) và lựa chọn **Haptic bị khoá (disabled)** trên segmented
kèm dòng chú thích đúng nguyên văn
`This device has no vibration motor`. Máy có rung: không hiện
dòng này, Haptic chọn bình thường. Người dùng đã lưu Haptic từ
máy khác/trước đó: giá trị lưu giữ nguyên (luật này chỉ áp cho
mặc định lần đầu) — hành vi phát rung trên máy không motor là
no-op theo §2.9.1.

2.4.6 Bề rộng (Q4): ở ngang/tablet, thân màn Sound dùng **cột
nội dung giới hạn ≤560 dp** như trang Menu; phone dọc toàn bề
rộng trừ padding chuẩn.

### 2.5 Lối tắt âm thanh trong ván (overlay từ bề mặt tạm dừng)

2.5.1 Cả hai màn chơi (`JigsawPlayScreen`, `WordPlayScreen`)
có thêm **một action trên AppBar**: icon loa trong đĩa (ngôn ngữ
đĩa §0.1.5), nhãn semantics **"Sound"**. Đây là bề mặt "Pause"
của bước này theo §0.4(c): bấm action **không rời ván** — mở
**overlay** chứa đúng bề mặt `SoundScreen` (§2.4.1) dạng
dialog/sheet phủ trên bàn ghép.

2.5.2 Thay đổi trong overlay áp **ngay lập tức** qua cùng
callback của shell (nhạc đang phát dừng/phát theo công tắc mới
theo luật SOUND-1 §2.6.2; lựa chọn Snap Feedback có hiệu lực từ
lần đặt mảnh tiếp theo trong chính ván đó). Đóng overlay (nút
đóng/back hệ thống/chạm ngoài) quay lại **đúng ván đang dở**,
không qua Home/Menu, không reset trạng thái ván (SAVE-1 giữ
nguyên).

2.5.3 Cụm Snap Feedback trong overlay ở ván Words vẫn hiện đủ
như ở màn Sound (một bề mặt duy nhất — không biến thể theo
mode); dòng phụ `Jigsaw mode only` là lời giải thích phạm vi.

### 2.6 Store trong Menu

2.6.1 `MenuStoreScreen` mới (`lib/features/menu/menu_store_screen.dart`),
mở từ hàng Store của trang Menu qua _openStore của shell
(S4-01 SA-AN-5: paywall_view bắn đúng 1 lần mỗi lần mở;
_openStore nhận tham số chọn màn đích cũ/mới); header có nút
back đĩa tròn.

2.6.2 **Năm hàng gói**, mỗi hàng: tên gói + dòng mô tả
`125 prints · all 5 themes`:
- **Level 1**: nút mua chữ đúng Buy for {priceString} (như
  StoreScreen cũ), priceString của gói
  `level1_pack` (không ghi cứng số tiền trong code/UI test); khi
  đã sở hữu: thay nút bằng nhãn tĩnh **Owned**.
- **Level 2 / 3 / 4 / 5**: nhãn tĩnh đúng nguyên văn
  **Coming Soon**, **không nút giá, không bấm được**, không hiện
  giá ở bất kỳ dạng nào.

2.6.3 **Restore Purchases có mặt ở màn này** (Q7, §0.4(e)): nút
**Restore** cùng hành vi và cùng bộ thông điệp kết quả như
StoreScreen cũ (SA-SR-1/2/3 dùng lại, không soạn thông điệp mới);
cờ khoá Buy/Restore khi đang xử lý như mẫu cũ.

2.6.4 **Đồng bộ Owned:** màn này và StoreScreen cũ và các điểm
khoá trong folio cùng đọc `EntitlementService` của shell; mua/
restore thành công ở bất kỳ bề mặt nào thì khi quay lại các bề
mặt còn lại phải hiện trạng thái mới (kệ đã có `_reloadThemes`
sau Store cũ; trang Menu/store mới đọc lại khi hiện — cùng luật
§2.3.3). Không tạo nguồn entitlement thứ hai.

2.6.5 Chân trang màn Store: dòng nhắc giá do cửa hàng hiển thị
(mẫu mock v4), không khuyến mãi, không hype, không đếm ngược.

### 2.7 Settings sau MENU-1

2.7.1 **Bỏ hai hàng Music / Sound effects** khỏi `SettingsScreen`
(Q2): **bỏ hẳn** hai tham số công tắc tiếng và hai hàng khỏi
màn (phân xử Opus; SOUND-T1-17 viết lại theo §4.3).

2.7.2 **Appearance giữ đủ 3 lựa chọn** (Q3): "Light mode" /
"Dark mode" / "Default" — nguyên trạng UI-2, không đổi nhãn,
không đổi cơ chế.

2.7.3 **Restore Purchases:** hàng trong Settings (mới) — cùng
hành vi + thông điệp SA-SR như §2.6.3. Đây là điểm Restore thứ
hai ngoài StoreScreen cũ; cả ba điểm dùng chung một đường
restore của shell/StoreService.

2.7.4 **Keep-screen-on:** hàng phụ nhỏ gọn (một dòng chú thích)
trong Settings, công tắc mặc định **Off**; khi **On**: màn hình
không tắt **chỉ trong lúc đang ở màn chơi** (jigsaw + words) —
cơ chế §2.9.2; ra khỏi màn chơi là thả cờ ngay. Giá trị lưu bền
(key §2.1.1) và có test persist (§4.2 nhóm P áp cho cả key này).

2.7.5 **Show Intro Again:** hàng hiện **chỉ khi** cờ
`splash_seen` đã ghi (key thật trên main — §0.4(b)); chưa ghi thì
**không có hàng** (không hàng xám). Bấm hàng: shell đẩy route
chạy SplashGate(fullIntro: true, sound: SplashSound(),
soundEnabled: <Sound effects hiện hành>), không truyền
onPlayedThrough — bản dài, không chạm bỏ qua (SPLASH §1.1,
không erratum). Trong lúc chạy, shell tạm dừng nhạc bằng
setMusicEnabled(false) trên service (không ghi DAO, không
đổi giá trị shell), trả lại setMusicEnabled(<Music hiện
hành>) khi kết thúc, rồi pop về Settings. Không xoá/ghi lại
cờ splash_seen.

2.7.6 **Support / About / Rate the App:** Support hiện thẳng
email `paperfoxtail.support@gmail.com`, chạm mở `mailto:` qua
cùng seam mở link §2.8.2. About hiện tên nhà phát triển
**PaperFoxtail** + phiên bản đọc từ package info. Rate the App
mở trang store của app qua seam §2.8.2 (URL store là hằng số
cấu hình, không ghi trong test).

### 2.8 Privacy

2.8.1 Hàng Privacy trên trang Menu (§2.3.2) **mở URL chính
thức** `https://paperfox-jigsaw-puzzles-67b64.web.app/privacy-policy`
**bằng trình duyệt ngoài** — đánh dấu (a): theo phán của Paul,
xung đột S4-02 đã kê khai §0.4(a).

2.8.2 **Seam mở link:** một `ExternalLinkService` (seam kiểm
thử) bọc `url_launcher` ghim **6.3.3** (§0.4(a)); dùng chung
cho Privacy, Support (mailto), Rate the App. Mở hỏng (không có
trình duyệt/không xử lý được scheme) → không crash, hiện thông
điệp ngắn trong app (chuỗi do PR feat soạn theo giọng app,
kê khai khi nộp). Chỉ `lib/services/` được import
`url_launcher` (mẫu cổng SPLASH §2 cho audioplayers).

2.8.3 **Điều kiện ship (không chặn merge):** bản release chứa
menu này **không ship** trước khi policy **v3** publish xong và
URL chính thức trả HTTP 200 đọc được trên trình duyệt ngoài
(cổng §0A.6). Việc publish là của điều phối; contract này chỉ
ghi điều kiện. §6.2 có mục kiểm lại URL trên máy thật.

### 2.9 Seam phần cứng: rung + giữ màn hình

2.9.1 `HapticsService` (`lib/services/haptics_service.dart`):
- `Future<bool> hasVibrator()` — khả năng rung của máy; bản
  thật hỏi kênh nền Android (`Vibrator.hasVibrator()` qua
  MethodChannel của app); nền khác/không hỏi được → `false`
  (fail-closed theo §2.4.5).
- `void lightImpact()` — một nhịp rung nhẹ tương đương
  `HapticFeedback.lightImpact()`; tôn trọng cài đặt haptic hệ
  thống (đi qua API rung chuẩn của Flutter/Android, không rung
  thô qua kênh riêng); máy không motor → no-op.
- Điểm gọi duy nhất: đường phản hồi đặt mảnh §2.10. Không màn
  nào gọi trực tiếp ngoài service âm thanh của shell.

2.9.2 `WakelockService` (`lib/services/wakelock_service.dart`,
cơ chế §0.4(d)): `setKeepScreenOn(bool)` — bản thật đặt/gỡ
`FLAG_KEEP_SCREEN_ON` trên cửa sổ Android qua MethodChannel
của app; nền khác → no-op. Shell/màn chơi gọi: vào màn chơi +
cài đặt On → bật; rời màn chơi hoặc cài đặt đổi sang Off khi
đang chơi → gỡ ngay.

2.9.3 Phiên bản app (About §2.7.6, chân trang Menu §2.3.1):
AppInfoService (lib/services/app_info_service.dart) —
Future<String> version(); bản thật hỏi versionName qua cùng
MethodChannel của app (§2.9.1, không thêm gói như §0.4(d)); nền
khác/không hỏi được → chuỗi rỗng, chân trang bỏ vế phiên bản.
Test dùng fake (MENU-T1-09/30).

### 2.10 Đường phản hồi đặt mảnh sau erratum (thay hành vi SOUND-1 §2.3.1)

Điểm gọi giữ nguyên đúng một chỗ (`_resolvePlacement` nhánh
đúng của jigsaw — cổng SOUND-1 assert `playPlace()` 1 lần
không đổi). Hành vi bên trong đường gọi phân nhánh theo giá
trị Snap Feedback shell đang giữ:
- **Chime:** phát P1 như SOUND-1, **và vẫn bị cổng Sound
  Effects chặn** (tắt Effects → im lặng) như luật hiện hành.
- **Haptic:** gọi `HapticsService.lightImpact()` đúng một lần;
  **không** bị cổng Sound Effects chặn (rung không phải tiếng);
  vẫn đúng một lần mỗi lần thả kể cả swap về nhà (Q7 SOUND-1
  áp cho cả hai dạng phản hồi).
- **Off:** không gì.
Đặt sai: không phản hồi ở cả ba chế độ. Words: không điểm gọi
theo token (giữ nguyên). C2/M1 không đổi.

Cơ chế (ghim): interface SoundService/SoundPlayerBackend
không đổi; FakeSoundService/FakeSoundBackend giữ nguyên.
Nhánh nằm trong AudioplayersSoundService.playPlace(); service
nhận qua constructor một nguồn chế độ (vd
ValueListenable<SnapFeedback> entry point dựng từ loader
§2.1.2, shell ghi cùng lúc ghi DAO) và HapticsService; mặc
định hai tham số mới giữ đúng hành vi SOUND-1 (Chime, rung
no-op) để test SOUND-1 đã khoá không đổi. Haptic gọi
lightImpact() trước cổng Sound Effects; Chime đi đường P1 sau
cổng; Off không gì.

### 2.11 Chuỗi theo mock v4 (khoá nguyên văn)

- Menu: tiêu đề "Menu"; dòng lưu bền "Settings are
  set-and-forget: change them once and the app remembers the
  next time you open a puzzle."; chân trang "PaperFox Jigsaw
  Puzzles · PaperFoxtail · {version}".
- Sound: tiêu đề "Sound"; dưới segmented khi Effects bật
  "Haptic is one gentle tap. Chime plays only while Sound
  effects is on."; khi Effects tắt: dòng muted §2.4.4 rồi
  "Haptic is one gentle tap when a piece snaps in."
- Store mới: tiêu đề "Store"; dòng đầu "One purchase per
  pack — yours to keep. No ads."; tên gói "Level 1"…"Level 5";
  chân trang "Prices are shown by the store on your device."
- Settings: nhãn hàng "Keep screen on"; dòng chú thích "Only while you're playing a puzzle." (chuỗi mới, Opus đề xuất — Paul duyệt cùng §0).

## §3 — Ngoài phạm vi

- Menu Pause đầy đủ trong ván (Resume/Restart/Quit): không có ở
  bước này; §2.5 chỉ là lối tắt âm thanh (§0.4(c)). **Ngoại lệ
  vintage (erratum 25/12/2026 ở đầu file này):** màn chơi vintage
  có menu trong ván theo erratum PLAY-1 §2.20 (VINTAGE); dòng này
  chỉ còn áp cho màn chơi cũ.
- Gói Level 2–5 thật (nội dung, RevenueCat, mua bán): không —
  chỉ thẻ "Coming Soon".
- Xoá `PrivacyPolicyScreen` / cổng đồng bộ text của S4-02:
  không ở bước này (§0.4(a)); chỉ ngắt đường vào từ home.
- Reduced motion / Semantics mở rộng của SPLASH §0.3: không
  thuộc contract này (semantics của chính bề mặt mới có ở §4).
- iOS (url_launcher iOS, wakelock iOS): theo lộ trình iOS sau
  Android launch.
- SHELF-VIS-1 (veil khoá ở dark mode): không đụng.
- Đổi nhãn/tên màn Settings, đổi bộ 7 analytics event: không.

## §4 — Test viết trước (tiền tố MENU-)

### 4.1 File mới + phân bổ ID (một ID, một file)

| File | ID |
|---|---|
| `test/features/menu/menu_home_test.dart` | MENU-T1-01…06 |
| `test/features/menu/menu_screen_test.dart` | MENU-T1-07…12, 46…48, 51 |
| `test/features/menu/sound_screen_test.dart` | MENU-T1-13…20 |
| `test/features/menu/menu_store_test.dart` | MENU-T1-21…25 |
| `test/features/menu/settings_menu_test.dart` | MENU-T1-26…31 |
| `test/app_shell/menu_shell_test.dart` | MENU-T1-32…40, 49, 50, 52 |
| `test/features/jigsaw_play/snap_feedback_test.dart` | MENU-T1-41…45 |

Stub tối thiểu ở PR test theo lệ (bề mặt §7.2): các màn hình mới
ở dạng khung tối thiểu + seam no-op, đủ để test biên dịch và đỏ
đúng thiết kế ở các ca hành vi chưa có.

### 4.2 Danh sách ca

**Home + hamburger (menu_home_test):**
- MENU-T1-01: home dọc có đúng một nút hamburger trong đĩa ở vị
  trí A (cuối masthead, phải "PaperFox"); semantics label "Menu".
- MENU-T1-02: home **không còn** chữ 'Store', không còn chữ
  'Privacy Policy', không còn icon `Icons.settings` — ở cả dạng
  dọc và dạng ngang hai cột (masthead rút gọn).
- MENU-T1-03: home không có nút back ở mọi dạng, kể cả khi
  đang mở ngăn (bỏ BackButton(onPressed: _closeDrawer) trên
  AppBar dọc hiện có ở main; đóng ngăn bằng chạm đầu folio
  hoặc Back hệ thống — UI5-T1-17 giữ nguyên).
- MENU-T1-04: bấm hamburger mở trang Menu đúng một lần; back đĩa
  của Menu về home, ngăn folio đang mở giữ nguyên.
- MENU-T1-05: ngang hai cột: hamburger ở cuối cột masthead trái,
  bấm mở Menu như dọc.
- MENU-T1-06: masthead vừa 320 dp ở text scale 2.0, không
  overflow (kế thừa UI-2 T3-09 cho bề mặt mới).

**Trang Menu (menu_screen_test):**
- MENU-T1-07: đủ 4 hàng theo thứ tự Store/Sound/Settings/Privacy,
  mỗi hàng 76 dp, icon đĩa + nhãn + chevron (Privacy: icon
  mở-ngoài, không chevron).
- MENU-T1-08: chuỗi tóm tắt đúng nguyên văn §2.3.2 cho cả hai
  trạng thái Owned/chưa Owned của Level 1 và tổ hợp mặc định
  (Music on · Effects on · Feedback: Haptic; Theme: Light ·
  Keep screen on: Off).
- MENU-T1-09: chân trang hiện phiên bản từ package info (fake
  seam) + tên PaperFoxtail; dòng lưu bền có mặt.
- MENU-T1-10: bấm từng hàng đi đúng đích (Store → MenuStoreScreen;
  Sound → SoundScreen; Setting → SettingsScreen).
- MENU-T1-11: cột nội dung ≤560 dp ở bề rộng 834 dp và 1280 dp;
  toàn bề rộng (trừ padding) ở 384 dp.
- MENU-T1-12: bấm Privacy gọi seam mở link đúng **một lần** với
  đúng URL §2.8.1, không đẩy route trong app — đánh dấu (a)
  (§0.4(a): ca này là điểm đổi nếu giữ màn trong app).

**Màn Sound (sound_screen_test):**
- MENU-T1-13: hai công tắc Music / Sound effects hiện giá trị
  kho, gạt là ghi DAO ngay (đọc lại kho trong cùng ca).
- MENU-T1-14: segmented đủ 3 nấc Chime | Haptic | Off, tiêu đề
  "Piece Snap Feedback" + dòng phụ "Jigsaw mode only"; chọn nấc
  nào ghi đúng giá trị key `snap_feedback` nấc đó.
- MENU-T1-15: kho trống → chọn sẵn **Haptic** (máy có rung —
  seam inject `hasVibrator = true`).
- MENU-T1-16: Effects TẮT → ô Chime mờ + disabled (chạm không
  đổi lựa chọn) + hiện đúng dòng `Sound effects are currently
  muted`; bật lại Effects → Chime chọn lại được, dòng biến mất.
  Nếu lựa chọn đang là Chime khi tắt Effects: lựa chọn trong kho
  giữ nguyên Chime.
- MENU-T1-17: kho trống + inject `hasVibrator = false` → chọn
  sẵn **Chime**, nấc Haptic disabled + hiện đúng dòng
  `This device has no vibration motor`.
  loadInitialMenuSettings(dao trống, hasVibrator: false) trả
  chime, không ghi ngầm vào DAO; tóm tắt Sound trên trang
  Menu đọc Feedback: Chime.
- MENU-T1-18: đã lưu Haptic + `hasVibrator = false` → giá trị
  lưu giữ nguyên (Haptic vẫn là lựa chọn đã chọn; luật §2.4.5
  chỉ áp mặc định lần đầu).
- MENU-T1-19: thân màn ở 856 dp ngang và 834 dp dọc dùng cột
  ≤560 dp; ở 384 dp toàn bề rộng trừ padding.
- MENU-T1-20: hai công tắc của màn Sound là **cùng** cài đặt với
  overlay trong ván (đổi ở màn Sound → mở overlay trong ván
  thấy giá trị mới, và ngược lại) — ca ở tầng bề mặt, ca shell
  là MENU-T1-37.

**Store trong Menu (menu_store_test):**
- MENU-T1-21: đủ 5 hàng gói; Level 1 có nút mua mang
  `priceString` từ fake StoreService; Level 2–5 chỉ có nhãn
  "Coming Soon", **không có nút, không có chuỗi giá** nào.
- MENU-T1-22: đã Owned → Level 1 hiện nhãn "Owned", không nút
  mua; 4 gói còn lại không đổi.
- MENU-T1-23: mua Level 1 thành công ở màn này → quay lại
  trang Menu, tóm tắt Store đổi sang `Level 1 owned`; mở
  StoreScreen cũ thấy cùng trạng thái Owned (đồng bộ §2.6.4).
- MENU-T1-24: Restore ở màn này: đủ 3 kết quả (restored /
  nothingToRestore / failed) hiện đúng bộ thông điệp SA-SR của
  StoreScreen cũ; khi đang xử lý, Buy + Restore cùng khoá.
- MENU-T1-25: giá Level 1 lấy từ `priceString` (đổi giá fake →
  nút mua đổi theo; assert không có chuỗi giá ghi cứng nào
  trong cây widget ngoài giá trị fake đưa vào).

**Settings (settings_menu_test):**
- MENU-T1-26: màn Settings ở bản shell **không còn** hàng
  Music / Sound effects (Q2) — assert vắng cả hai nhãn và cả
  hai key `settings-music-toggle` / `settings-sound-toggle`.
- MENU-T1-27: Appearance đủ 3 lựa chọn "Light mode" / "Dark
  mode" / "Default", chọn "Default" → ThemeMode.system (kế
  thừa UI-2, ca giữ nguyên hành vi).
- MENU-T1-28: hàng Keep-screen-on có mặt, mặc định Off; bật →
  ghi key `keep_screen_on` = 'on'; là hàng phụ (chú thích một
  dòng, không công tắc phụ thêm).
- MENU-T1-29: hàng Restore Purchases trong Settings chạy cùng
  đường restore §2.7.3 (fake: restored → thông điệp SA-SR).
- MENU-T1-30: Support hiện thẳng email; About hiện
  "PaperFoxtail" + phiên bản từ package info; Rate the App gọi
  seam mở link đúng một lần.
- MENU-T1-31: Show Intro Again: cờ `splash_seen` chưa ghi →
  **không có hàng**; đã ghi → có hàng; bấm → SplashGate bản
  dài chạy một lần rồi về Settings; cờ `splash_seen` sau khi
  xem lại **vẫn nguyên** (không bị xoá/ghi đè); không chạm bỏ
  qua được trong lúc chạy lại; nhạc dừng rồi chạy lại.

**Shell + persist + trong ván (menu_shell_test) — nhóm P là
nguyên văn cổng §5.1:**
- MENU-T1-32 (P1 cold-kill): gạt tắt Music → huỷ instance kho
  và khởi tạo lại từ file đĩa thô ngay (mô phỏng vuốt đóng app
  <50 ms, không thoát êm) → đọc lại = Off. Áp cùng mẫu cho
  `snap_feedback` và `keep_screen_on`.
- MENU-T1-33 (P2 tái tạo UI): mở Sound → đổi Feedback →
  đổi theme hệ thống Light↔Dark VÀ xoay qua ngưỡng 1024 dp
  (cây dựng lại hoàn toàn) → giá trị không bị sự kiện mặc định
  lúc mount ghi đè ngược xuống kho.
- MENU-T1-34 (P3 migration): nạp file cài đặt của bản hiện tại
  (chỉ có key Music/Effects/Theme cũ, **chưa có** key
  `snap_feedback` / `keep_screen_on`) → chạy loader mới →
  giá trị cũ giữ nguyên; `snap_feedback` nhận mặc định Haptic
  (máy có rung), `keep_screen_on` nhận Off.
- MENU-T1-35 (P4 clear cache): gạt tắt Effects → xoá
  `cacheDir` → mở lại → Effects vẫn Off. Áp cùng mẫu cho
  `snap_feedback`.
- MENU-T1-36: trong ván jigsaw: bấm action "Sound" → overlay
  Sound phủ trên bàn; đổi Music sang Off → nhạc dừng ngay
  trong ván; đóng overlay → **đúng ván đó** tiếp tục (số mảnh
  đã đặt không đổi).
- MENU-T1-37: trong ván words: mở overlay, đổi Feedback →
  đóng → quay lại Menu: tóm tắt Sound phản ánh giá trị mới
  (đồng bộ hai chiều qua shell).
- MENU-T1-38: đổi Snap Feedback trong overlay giữa ván → lần
  đặt đúng tiếp theo trong cùng ván dùng chế độ mới (nối với
  §2.10; chi tiết phát/ rung ở nhóm snap_feedback_test).
- MENU-T1-39: Keep-screen-on On → vào màn chơi: seam wakelock
  nhận `setKeepScreenOn(true)`; thoát màn chơi → nhận
  `setKeepScreenOn(false)`. Off → không gọi bật ở đâu cả.
- MENU-T1-40: shell không được truyền seam thật (môi trường
  trần) → mọi bề mặt MENU vẫn dựng được với seam no-op, không
  lỗi (mẫu §2.2.4 SOUND-1).
- MENU-T1-49: mở Setting ở 768 dp → resize lên 1024 dp và
  1180 dp → màn Setting vẫn mở đúng chỗ, Back về đúng Menu/
  Home, không kẹt stack, không chồng luồng nhạc (cổng §5.4).
- MENU-T1-52: Home → Menu → Store: paywall_view đúng 1 lần;
  mua Level 1 → về Home: kệ đọc lại, tile hết khoá, ngăn giữ
  nguyên.

**Phản hồi đặt mảnh (snap_feedback_test) — erratum SOUND-1:**
- MENU-T1-41: chế độ Chime + Effects On → đặt đúng: P1 phát
  đúng 1 lần (fake backend đếm sự kiện), kể cả mảnh swap bị
  đẩy về đúng nhà (Q7 SOUND-1 giữ nguyên).
- MENU-T1-42: chế độ Chime + Effects Off → đặt đúng: **không**
  P1, **không** rung.
- MENU-T1-43: chế độ Haptic → đặt đúng: `lightImpact()` đúng
  1 lần, **không** P1; Effects On/Off không làm thay đổi
  (rung không qua cổng tiếng).
- MENU-T1-44: chế độ Off → đặt đúng: không P1, không rung.
  Đặt **sai** ở cả 3 chế độ: không P1, không rung.
- MENU-T1-45: words: hoàn thành một hàng đúng ở cả 3 chế độ →
  không phản hồi theo token (giữ nguyên SOUND-1); chime hoàn
  thành bức (C2) vẫn phát qua đường completion như cũ.

**Đo pixel + vùng chạm + semantics (menu_screen_test tiếp) —
nhóm V là nguyên văn cổng §5.3/§5.4, đo từ ảnh render thật,
CẤM tính từ mã hex:**
- MENU-T1-46: tương phản hiệu dụng đo từ pixel render: chữ
  chính ≥ **4.5:1**; icon ≥ **3.0:1** (mẫu pixel tâm nét gạch
  hamburger so với nền giấy sát cạnh, bán kính 4 dp); nền đĩa
  so với nền trang ≥ **1.3:1** hoặc glyph trong đĩa so với nền
  đĩa ≥ **4.5:1** — ở **cả hai mode** (luật 15/12: assert kết
  quả nhìn thấy, không assert token/alpha).
- MENU-T1-47: segmented ở dark mode: chênh độ chói nền nấc
  Active so với rãnh Inactive ≥ **1.6:1** (hoặc chữ nấc Active
  ≥4.5:1 trên nền Active và phân biệt rõ với Inactive); dòng
  tóm tắt (chữ phụ, sau blend) vẫn ≥ **4.5:1** ở cả hai mode;
  3 nấc mang role radio + cờ `selected` khớp kho.
- MENU-T1-48: vùng chạm hamburger và đĩa back ≥ **48×48 dp**
  ở mọi breakpoint đã dựng (đo bounds semantics/hit-test
  thật); mép ngoài vùng chạm tôn trọng `systemGestureInsets`;
  nhãn semantics: hamburger = "Menu", back = "Back", action
  trong ván = "Sound".

**Đồng bộ tóm tắt sống (nguyên văn cổng §5.2):**
- MENU-T1-50: mở Menu → đọc **chuỗi thật đang vẽ** → vào Sound →
  tắt Music, đổi Feedback sang Off → quay lại bằng **nút back
  đĩa** → ngay frame ổn định đầu tiên, chuỗi Sound là
  `Music off · Effects on · Feedback: Off`. Một ca song sinh
  quay lại bằng **cử chỉ Back hệ thống**. Cấm assert qua biến
  store. Ca này bơm `MyApp`, ở file menu_shell_test (bảng
  §4.1).
- MENU-T1-51: tràn chữ: dòng tóm tắt tổ hợp dài nhất ở bề
  rộng 384 dp × font scale 1.3 — bounding box không cắt mất
  vế cuối (Feedback: …).

### 4.3 Sửa-khoá có kiểm soát (kê khai trước, theo lệ các bước trước)

Các test/golden đã khoá sau đây **sẽ** phải sửa ở PR test hoặc
PR feat của bước này — chỉ trong các giới hạn liệt kê, mọi sửa
đều ghi rõ trong PR + progress như lệ:

1. `analytics_flow_test.dart` (tap 'Store' trên home) và
   `unlock_flow_test.dart` (2 điểm tap 'Store'): đổi đường đi
   thành Home → Menu → Store. Không đổi assert nghiệp vụ phía
   sau điểm tap.
2. `privacy_policy_test.dart` WID-PP-01/02 (điểm vào 'Privacy
   Policy' trên home): đổi theo §2.8 — đánh dấu (a): nếu Opus
   giữ màn trong app thì hai ca này đổi khác; thân ca về màn
   policy (loader/ba trạng thái) **không đổi**.
3. `settings_screen_test.dart` + `sound_toggles_test.dart`:
   phần hai hàng Music/SFX — theo đường §2.7.1 được Opus chọn;
   các ca Appearance giữ nguyên.
4. Golden: `theme_select*.png` (7 file): chỉ golden nào bơm
   kèm callback mới đổi — phân loại ở PR test; `settings_light/dark.png`
   sinh lại **chỉ nếu** bề mặt golden của chúng đổi; golden
   mới cho Menu/Sound/Store-mới (6 file: menu, menu_dark,
   sound, sound_dark, menu_store, menu_store_dark) cộng vào
   tests.lock. `jigsaw_play*.png`: AppBar thêm action — sinh
   lại nếu khung đổi, phân loại ở PR test.
5. `theme_invariance_test.dart`, `ui2_dark_goldens_test.dart`:
   đổi cách truyền callback của kệ theo §2.2.1 (ba callback →
   một), không đổi assert bất biến theme.
6. test/features/store/store_screen_test.dart WID-ST-01/02/03
   (nút Store trên home): giữ ID, viết lại thân — home không
   có nút Store, Store tới qua Menu → Store.
7. test/features/settings/settings_screen_test.dart
   UI2-T3-07/08/09 (bánh răng trên home; vừa 320 dp với ba
   callback): giữ ID, viết lại thân theo hamburger.
8. test/app_shell/sound_startup_test.dart (helper
   _openSettings dòng 106–109, dùng cho SOUND-T1-18…21, 23) và
   test/app_shell/theme_mode_startup_test.dart UI2-T4-09/10:
   chỉ đổi đường vào (Home → Menu → Sound / → Setting; assert kiểu màn trong helper đổi theo đích: SettingsScreen → SoundScreen cho các ca SOUND), assert khác
   giữ nguyên. sound_toggles_test.dart SOUND-T1-17: giữ ID,
   thân mới kiểm hai công tắc ở màn Sound.
9. unlock_flow_test.dart (buyViaThemeStore/restoreViaThemeStore):
   đổi find.byType(StoreScreen) → MenuStoreScreen, thêm một
   pageBack() về Home. .maestro/store_fake_purchase.yaml
   (S3-02 SA-ST-10): mở Menu trước mỗi tapOn "Store", đổi
   khẳng định "Level 1 Pack" theo chữ màn mới.
10. Golden word_play.png, word_play_dark.png, word_play_wide.png
    (và kiểm word_zoom.png): AppBar màn Words thêm action —
    phân loại như jigsaw_play*.png.

Luật chung: ID đã khoá không xoá (cổng UI-2, S3-02, S4-02,
SOUND-1 grep ID trong đúng các file này); chỉ viết lại thân
trong giới hạn trên.

Ngoài danh sách này, **cấm sửa test đã khoá**; phát hiện thêm
ở PR test phải dừng và xin phân xử như lệ.

### 4.4 Erratum 17/12/2026 — sửa-khoá phát hiện ở PR feat (phân xử Opus)
Nguồn: PR feat #162 head `5c273d5c`, suite +776 −12, báo cáo phòng comment `7791693411`. Opus chạy lại tại head đó: 12 ca đỏ đều do tiền đề trong test đã khoá trái với đặc tả đã khoá khác, **0 ca do `lib/`**. Áp đúng các khoản dưới đây thì suite +788 −0, 28/28 bước check_e_step trong ci.yml OK, analyze sạch. Ngoài các khoản này, §4.3 giữ nguyên, kể cả câu "Ngoài danh sách này, cấm sửa test đã khoá".

11. (Paul duyệt trước khi áp) `test/features/app_shell/nav_guard_test.dart` INT-NG-03 (2 điểm), INT-NG-05, INT-NG-06 và `test/features/app_shell/unlock_flow_test.dart` INT-UL-01, INT-UL-02, INT-UL-06, INT-UL-08 (chỉ điểm thứ hai, trên Home): tại đúng 8 điểm đóng ngăn trên Home, đổi `await tester.pageBack();` thành `await tester.binding.handlePopRoute();`. Đây là hệ quả cơ học của §0.1.5 / MENU-T1-03: Home không còn nút back để `pageBack()` chạm; Back hệ thống đi qua PopScope tới cùng `_closeDrawer` (UI-5 §2.4 mục 1, UI5-T1-17). Không đổi dòng nào khác, không đổi assert hay ID. Mọi `pageBack()` trên màn có nút back giữ nguyên.
12. (Opus phân xử; là lỗi harness của chính bộ test MENU-1; văn bản §4.2 không đổi; không nới assert nào)
   a. MENU-T1-31: thêm helper `_letSplashLoad`, chép nguyên văn từ helper đã khoá của SPLASH, và gọi một lần ngay sau assert nhạc `[false]`. Thêm hai assert khi splash vừa hiện: `mode == SplashMode.full` và `allowTapToSkip == false`.
   b. MENU-T1-38: trong `_placeNextHome`, slot khay lấy bằng `painter.trayOrder.order.indexOf(piece)`, vì slot ổn định theo S3-08 §5.3.
   c. MENU-T1-39 pha 2: vào ván từ ngăn Animals đang mở sẵn (UI-5 E5, §2.2.4), không chạm lại đầu folio (UI-5 §2.4 mục 1).
   d. MENU-T1-44: mảnh thả sai nằm lại trên bàn (S3-07, SOUND-T1-03), nên đưa về nhà bằng `_dragOnBoard` thay cho `_placeHome`.
   e. MENU-T1-52: dùng manifest 3 tranh riêng cho ca này (`_manifestOf`, `_fakeLoaderThree`); 11 ca khác giữ nguyên dữ liệu. Tranh khoá là a1p3 (`freePuzzlesPerTheme = 2`, SA-ENT-2, UNIT-CFG-04). Đọc nhãn bằng `find.bySemanticsLabel`.

Khoá lại hash tại chỗ cho 5 dòng tương ứng trong tests.lock. Khoản 11 do chính Paul duyệt trước khi áp (§12.6). Khoản 12 được Paul duyệt cùng lúc duyệt code-owner trên head cuối (§8).

## §5 — Golden và tests.lock

- tests.lock: 136 mục hiện tại → cộng mục cho 7 file test mới
  + golden mới; trừ đi không mục nào (các file sửa ở §4.3 và
  §4.4 giữ nguyên tên, khoá lại hash theo lệ sửa-khoá có kiểm
  soát).
- Golden sinh **chỉ** trong môi trường mà toàn bộ golden đã
  khoá đang xanh tại thời điểm sinh (lệ môi trường golden);
  ghi `flutter --version` + sha256 file vào progress ở PR liên
  quan. Golden mới phải có cả bản light và dark cho từng bề
  mặt (luật 15/12).

## §6 — Nghiệm thu

### 6.1 Giả lập (sau merge, khuôn các bước trước)

Maestro/AVD chuẩn của dự án: mở app → hamburger → Menu (đọc
tóm tắt) → Sound (gạt Music, chọn Off cho Feedback) → back →
tóm tắt đổi → Store (thấy Coming Soon) → ván jigsaw: mở
overlay Sound trong ván, đóng, chơi tiếp. Chạy ở phone +
tablet AVD; dark mode chạy lại luồng chính.

### 6.2 Máy thật A23 — cổng phát hành, không chặn merge

- Cài bản main sau merge (lệ sideload giữ dữ liệu): kiểm bằng
  mắt + tay: hamburger vị trí A ở dọc + ngang; trang Menu hai
  mode (đo lại nền/chữ bằng ảnh chụp — kết quả nhìn thấy);
  Sound: đủ ba chế độ phản hồi nghe/sờ thật trên máy (Chime
  kêu, Haptic rung một nhịp, Off im lặng); overlay trong ván
  không làm mất ván dở; Store: Level 1 Owned đúng entitlement
  của máy, 4 gói Coming Soon.
- Keep-screen-on: bật On → vào ván, để yên quá thời gian tắt
  màn hình của máy → màn hình không tắt; thoát ván → tắt như
  thường.
- URL policy (§2.8.3): mở hàng Privacy trên máy → trình duyệt
  ngoài mở đúng URL, đọc được; ghi trạng thái v2/v3 đang live
  tại thời điểm kiểm (điều kiện ship vẫn tính riêng).
- Bề rộng: A23 là render thật; tablet/desktop là audit
  code/breakpoint + mock (§2 của tài liệu cổng) — nói rõ như
  vậy trong báo cáo §6.2, không nhận là đã render.

## §7 — Phạm vi file theo PR + cổng

### 7.1 PR contract (PR này)

- `harness/contracts/MENU-1.md` (file này).
- `harness/progress.md` (mục ghi bước).
Chỉ hai file. Không code, không test, không ci.yml.

### 7.2 PR test (nhánh `test/menu-1`, base `main` sau khi contract merge)

- 7 file test mới ở §4.1 + tests.lock cập nhật.
- Stub tối thiểu: `MenuScreen` / `SoundScreen` /
  `MenuStoreScreen` ở dạng khung (hàng + nhãn đúng chuỗi §2,
  chưa hành vi), tham số shell mới ở dạng inert (mẫu PR test
  SOUND-1), seam `HapticsService` / `WakelockService` /
  `ExternalLinkService` ở dạng interface + no-op.
- Sửa-khoá theo §4.3 mục 1/2/5 (phần thuộc PR test) + golden
  theo §5 nếu stub đổi khung bề mặt đã khoá.

### 7.3 PR feat (nhánh `feat/menu-1`, base `main`)

File dự kiến (đối chiếu cây thật ở PR feat, kê khai lệch nếu có):
- Mới: `lib/features/menu/menu_screen.dart`,
  `lib/features/menu/sound_screen.dart`,
  `lib/features/menu/menu_store_screen.dart`,
  `lib/services/menu_settings_store.dart`,
  `lib/services/haptics_service.dart`,
  `lib/services/wakelock_service.dart`,
  `lib/services/external_link_service.dart`,
  `lib/services/app_info_service.dart`.
- Sửa: `lib/features/theme_select/theme_select_screen.dart`
  (§2.2), `lib/app.dart` (nối route + loader + seam),
  `lib/main.dart`, `lib/main_fake_store.dart` (loader/seam ở
  entry point), `lib/features/settings/settings_screen.dart`
  (§2.7), `lib/features/jigsaw_play/jigsaw_play_screen.dart`
  + `lib/features/word_play/word_play_screen.dart` (§2.5),
  `lib/services/audioplayers_sound_service.dart` (§2.10 —
  interface không đổi, chỉ hành vi trong đường `playPlace`,
  không đổi điểm gọi),
  `pubspec.yaml` (cộng `url_launcher: 6.3.3` ghim chính xác —
  đánh dấu (a)), `tool/check_e_step.sh` (nhánh MENU-1; sửa
  nhánh S4-02 theo erratum SA-PP-2/SA-PP-4 ở §0.4(a): thay hai
  assert `onPrivacySelected` bằng assert URL §2.8.1 có đúng 1
  lần trong `lib/`; các assert khác của S4-02 giữ nguyên) +
  `.github/workflows/ci.yml` (dòng `bash tool/check_e_step.sh
  MENU-1` sau dòng SPLASH, cài qua Chrome của Paul theo lệ
  13/12),
  `android/app/src/main/kotlin/com/paperfox/game_puzzle/MainActivity.kt`
  (MethodChannel §2.9: hasVibrator, setKeepScreenOn, appVersion; tên kênh ghim ở PR test). Không thêm quyền; AndroidManifest.xml
  không đổi — mở link chỉ dùng launchUrl, không canLaunchUrl,
  nên không cần <queries>.

**Cổng `check_e_step.sh MENU-1`** (chạy trong CI) assert:
1. Các file mới ở trên tồn tại; contract này tồn tại.
2. `pubspec.yaml` có đúng dòng `url_launcher: 6.3.3` — đánh
   dấu (a).
3. `theme_select_screen.dart`: **không còn** `onStoreSelected`,
   `onPrivacySelected`, `onSettingsSelected`, `Icons.settings`;
   có `onMenuSelected` và nhãn semantics `"Menu"`.
4. `settings_screen.dart`: không còn key
   `settings-music-toggle` / `settings-sound-toggle` (Q2);
   `sound_screen.dart`: mỗi key có đúng 1 lần.
5. `sound_screen.dart`: chuỗi `Piece Snap Feedback` đúng 1
   lần, `Sound effects are currently muted` đúng 1 lần,
   `This device has no vibration motor` đúng 1 lần.
6. Chỉ `lib/services/` import `url_launcher` (grep
   package:url_launcher trên toàn lib/ trừ lib/services/ = 0,
   như SOUND-1 §7.3 mục 6) — đánh dấu (a).
7. `menu_settings_store.dart` khai `snap_feedback` và
   `keep_screen_on` mỗi key đúng 1 lần; `splash_seen` **không**
   bị khai lại ở file mới nào (một key duy nhất, §0.4(b)).
8. Mỗi ID MENU-T1-01…52 khai đúng 1 lần, đúng file §4.1 (grep
   theo mẫu cổng SOUND-1 §7.3 mục 7).
9. `playPlace()` trong `jigsaw_play_screen.dart` vẫn đúng 1
   lần (kế thừa assert SOUND-1 — điểm gọi không đổi).

## §8 — Điều kiện merge / xong bước

- PR contract: Opus OK + Paul duyệt §0 trên đúng head + CI
  xanh → Claude merge (lệ chung; uỷ quyền code-owner đứng chỉ
  dùng khi đủ ba khoá).
- PR test: suite đỏ đúng thiết kế (các ca §4.2 đỏ vì chưa có
  hành vi; ca giữ nguyên hành vi xanh), tests.lock khoá đủ,
  Opus OK + Paul duyệt → đóng không merge như lệ, trừ khi
  Claude chốt khác.
- PR feat: suite xanh toàn bộ (gồm §4.3 đã áp), diff `test/` +
  tests.lock giữa test/feat rỗng (trừ sửa-khoá đã kê khai),
  cổng MENU-1 + mọi bước check_e_step đang chạy trong ci.yml
  (S4-02 theo bản sửa ở §7.3) đều OK, Opus OK + duyệt
  code-owner + CI 5/5 → merge.
- Xong bước: bước 9 trên main mới + §6.1 + §6.2 (cổng phát
  hành, không chặn merge). Điều kiện ship riêng: §2.8.3.

## §9 — Ghi nhận

### 9.1 Kiểm xung đột với điểm ghim của các bước trước

- **UI-2:** nhãn Appearance giữ nguyên (§2.7.2) — không xung
  đột. T3-09 (vừa 320 dp) hết đối tượng ở dạng cũ, thay bằng
  MENU-T1-06 cho masthead mới.
- **UI-5:** §2.1.1/§2.5.2 ghim ba nút trên kệ — MENU-1 thay
  đúng các điểm đó; phần còn lại của UI-5 (Desk, folio, ngăn)
  không đụng. Chuỗi `'N of M solved'` và hành vi ngăn giữ
  nguyên. Cộng điểm MENU-T1-03: bỏ
  `BackButton(onPressed: _closeDrawer)` trên AppBar dọc khi
  mở ngăn (đóng ngăn bằng chạm đầu folio hoặc Back hệ
  thống; UI5-T1-17 giữ nguyên).
- **S3-02/S3-03:** SA-ST-4 (shell luôn nối Store) nay thỏa
  qua `onMenuSelected` → Menu → Store mới, cộng đường folio →
  StoreScreen cũ không đổi. SA-SR (Restore) mở rộng bề mặt
  theo §0.4(e), không đổi thông điệp.
- **S4-02:** xung đột kê khai §0.4(a); Opus phân xử theo phán Paul (verdict 7764812716): link ngoài, sửa nhánh S4-02 của cổng theo §7.3, màn policy trong app giữ nguyên không lối vào (§9.2).
- **SOUND-1:** §2.6.3 (hai hàng Settings) bị Q2 thay — kê
  khai §2.7.1/§4.3. §2.3.1 (điểm gọi P1) giữ nguyên điểm gọi,
  chỉ phân nhánh hành vi (§2.10); assert cổng SOUND-1 mục 6
  giữ nguyên. §2.2.4 (seam ở entry point) được dùng lại cho
  ba seam mới (§2.1.4).
- **SPLASH:** key `splash_seen` dùng lại (§0.4(b)); luật chạy
  lại bản dài theo §0.1 của SPLASH; cờ không bị MENU-1 ghi
  đè (assert cổng §7.3 mục 7).

### 9.2 Nợ và việc không thuộc bước này

- Hàng nợ màu `HSLColor.fromAHSL` ở `jigsaw_board_painter.dart`
  (từ soát PR #157): không thuộc bước này.
- Mock overlay trong ván chưa dựng ở v4 — contract khoá hành
  vi ở §2.5; nếu Paul muốn xem mock trước PR feat, dựng bổ
  sung ở PR test.
- `sound_settings_store.dart` còn `_trackCount = 10` khai
  riêng (nợ cũ từ SOUND-1): không đụng ở bước này.
- iOS: hasVibrator() fail-closed sẽ khoá Haptic và hiện "no
  vibration motor" trên iPhone — phải xem lại trước lộ
  trình iOS.
- Privacy trong app (§0.4(a)): PrivacyPolicyScreen, asset assets/privacy/privacy_policy.md và cổng đồng bộ text của S4-02 giữ nguyên nhưng không còn lối vào từ UI. Bước sau Paul quyết: xoá hẳn, hay giữ làm bản đọc offline / dự phòng khi mở link hỏng.

### 9.3 Chưa có nguồn — cấm tự điền

- Số phiên bản app cho About/chân trang Menu: đọc từ package
  info lúc chạy, **không** ghi số nào vào contract/test.
- URL trang store cho Rate the App: hằng số cấu hình ở PR
  feat, không khẳng định URL trong contract này.
- Giá các gói: chỉ qua `priceString`; contract không ghi số
  tiền nào ngoài việc nhắc `level1_pack` là gói đang bán.

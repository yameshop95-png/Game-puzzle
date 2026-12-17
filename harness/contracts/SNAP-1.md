# Contract SNAP-1 — Erratum Piece Snap Feedback: rung thật (Haptic) + P1 phát lặp (Chime), trước production

**Trạng thái: CHỜ OPUS SOÁT VÀ PAUL DUYỆT §0.** Chưa duyệt §0 thì không viết PR test.

Nguồn: nghiệm thu A23 của Paul 17/12/2026 — 20:52 "Ui ok rồi nhưng haptic k thấy gì hết"; 21:23 "Và cả tiếng chime cũng k hoạt động luôn", "Có thử các cách rồi", và quyết định trực tiếp 21:23 AEDT: **"Làm erratum rung thật trước production"**. Chẩn đoán: issue #2 comment 7802164848 (Haptic) + hồ sơ phòng HAPTIC-DIAGNOSIS.md / CHIME-DIAGNOSIS.md (menu1-acceptance-2026-12-17). Main nền: `54f90df4d5388ac6abd44418423b03dbc879317d` (MENU-1 đã merge). Mục 7 Support điền sẵn email là vòng riêng, KHÔNG gộp vào bước này.

## §0 — Quyết định trình Paul

1. Phạm vi: chỉ hai đường phản hồi đặt-mảnh (Haptic rung thật; Chime P1 kêu mọi lần đặt đúng). UI/nhãn/mặc định/lưu trữ của MENU-1 không đổi. Không flash sáng, không phản hồi mới nào khác.
2. Haptic được thêm quyền `android.permission.VIBRATE` (normal, install-time, không hộp thoại, không dữ liệu). Đây là điểm Paul duyệt cùng §0.
3. Độ dài nhịp rung KHÔNG khóa trong contract này: cổng probe §5 cho Paul cảm nhận 30/45/60 ms trên A23 rồi chọn; số đã chọn mới vào PR test. Mặc định đề xuất nếu Paul không phân biệt được: 45 ms.
4. Chime giữ nguyên asset P1, volume, lowLatency; chỉ sửa vòng đời player để phát lặp được.

## §1 — Hiện trạng đo được (main 54f90df4, A23 SM-A235F Android 14)

### 1.1 Haptic là no-op trên Samsung A23
App phát lệnh đúng 16 lần (PhoneWindowManagerExt, id=1 VIRTUAL_KEY, he=true, uid app) nhưng `dumpsys vibrator_manager` không có bản ghi rung nào của app; lệnh chết trong PhoneWindowManager Samsung. Setting rung bật, không DND, motor MOTOR_COIN_DC không điều khiển biên độ. Code đúng MENU-1 §2.9.1 (Flutter `HapticFeedback.lightImpact()`, "không rung thô qua kênh riêng") và §7.3 ("Không thêm quyền; AndroidManifest.xml không đổi") — hai điều khoản này là đối tượng erratum §2.1.

### 1.2 Chime P1 kêu đúng một lần mỗi vòng đời player
Log A23: nhạc nền và C2 phát thật (C2 21:21:30 + 21:22:22, vol 1.0 — Effects đang bật, vì playCompletion bị cổng Effects chặn); SoundPool P1 chỉ đúng một startOutput (21:21:08.765) trong cả cửa sổ thử. Asset 278 ms, max −1 dB. Nguyên nhân trong audioplayers_android 5.3.0: `WrappedPlayer.play()` chỉ start khi `!playing`; SoundPool không có completion callback nên `playing` kẹt true; cùng UrlSource thì source setter không reset; `SoundPoolPlayer.start()` resume stream cũ. Lỗi tiềm ẩn từ SOUND-1 §2.1.4 (lowLatency), MENU-1 không đổi đường P1. Test fake đếm lệnh Dart nên xanh: điểm mù cơ chế-vs-kết quả.

## §2 — Hành vi sau erratum

### 2.1 Haptic: nhịp native qua kênh app (thay MENU-1 §2.9.1 vế lightImpact + §7.3 vế không-thêm-quyền)
- `HapticsService.lightImpact()` giữ nguyên tên/interface/điểm gọi duy nhất (§2.10 MENU-1). Bản thật Android gọi method mới trên MethodChannel sẵn có `com.paperfox.game_puzzle/app` (tên method ghim ở PR test, vd `snapHaptic`), truyền thời lượng ms đã khóa ở §5.
- Native: Vibrator service (VibratorManager API 31+, Vibrator dưới đó — dùng lại đường lấy vibrator của hasVibrator). API 26+: `VibrationEffect.createOneShot(ms, DEFAULT_AMPLITUDE)` kèm `VibrationAttributes` usage **USAGE_TOUCH** (API 33+; 26–32 dùng AudioAttributes USAGE_ASSISTANCE_SONIFICATION/content sonification tương đương, Opus soát chốt ánh xạ) để hệ thống vẫn gác theo cài đặt rung chạm của người chơi. minSdk 24/25: `vibrate(ms)` cũ.
- Manifest cộng đúng một dòng `android.permission.VIBRATE`. Không quyền nào khác, không `<queries>` mới.
- Fail-soft mọi đường: không motor/kênh không trả lời/exception → no-op, không crash, không chặn đặt mảnh. hasVibrator fail-closed giữ nguyên.
- Đúng một nhịp mỗi lần Jigsaw đặt đúng (kể cả swap về nhà); đặt sai/Words/Off/Chime không rung; không bị cổng Sound Effects chặn; không flash. Nền không phải Android: no-op ở bước này (iOS quyết ở lộ trình iOS).

### 2.2 Chime: P1 phát lặp (erratum vòng đời player SOUND-1 §2.1.4)
- Mỗi lần `playSfx(SoundEffect.place)` phải tạo một lần phát thật mới, bất kể lần trước đã kết thúc hay đang kêu dở (đặt nhanh liên tiếp không được nuốt tiếng; chồng tiếng hay cắt tiếng cũ đều chấp nhận nếu mỗi lần đặt đều nghe một ting — PR test ghim hành vi đã chọn).
- Cơ chế đề xuất (Opus soát): player P1 `ReleaseMode.stop`, phát tuần tự stop-trước-play có await trong backend, giữ lowLatency/asset/volume/context. Cơ chế khác chỉ được nhận nếu chứng minh được trên máy thật theo §6.2; không nâng cấp plugin trong bước này trừ khi Opus phán bắt buộc.
- Cổng Effects, duck C2/M1, nhạc, stopAllSfx giữ nguyên hành vi; sau tắt/bật Effects, P1 vẫn phát lặp.

### 2.3 Không đổi
Interface SoundService/HapticsService, key lưu trữ, UI Sound, mặc định Haptic, máy không motor → Chime + khóa Haptic, C2/M1, splash sting.

## §3 — Ngoài phạm vi
Mục 7 Support; Settings back disc; TalkBack summary; đổi asset/âm lượng P1; rung cho sự kiện khác; iOS; nâng audioplayers.

## §4 — Test (viết trước, khóa hash)
1. Kênh Haptic: fake channel assert đúng method + ms đã khóa, đúng 1 lần/đặt đúng; sai/Words/Off/Chime 0 lần; Effects tắt vẫn gọi; kênh ném lỗi → không crash.
2. Chime lặp ở tầng backend seam: 5 lệnh place liên tiếp → 5 chu trình stop+play tuần tự (hoặc cơ chế đã ghim), không lệnh nào bị bỏ vì trạng thái; sau stopAllSfx vẫn phát.
3. Giữ nguyên: toàn bộ ca MENU-1/SOUND-1 đã khóa xanh; sửa-khóa chỉ nếu Opus phân xử kê khai.
4. Ghi rõ trong PR test: fake KHÔNG chứng minh motor rung hay loa kêu; kết quả chỉ §6.2 máy thật quyết (bài học SHELF-VIS-1/Haptic/Chime).

## §5 — Cổng probe chọn độ dài (trước PR test)
- Chỉ khi Paul sẵn sàng và đồng ý tại thời điểm đó mới cho máy rung; không rung bất ngờ. Probe an toàn: bản tạm/đường tạm không vào main, không đụng dữ liệu/ván, phát lần lượt 30/45/60 ms theo lệnh của Paul, mỗi mức vài nhịp; Paul chọn cảm giác (rung chạm hệ thống của A23 là 55 ms để tham chiếu).
- Số Paul chọn ghi vào contract/PR test kèm ngày giờ; chưa chọn thì PR test chưa khóa ms.

## §6 — Nghiệm thu
- 6.1 Giả lập: không chứng minh rung/loa; chỉ kiểm không crash + UI không đổi (light/dark nếu có bề mặt chạm).
- 6.2 A23 bắt buộc, cả hai đường: (a) Haptic — đặt đúng ≥5 mảnh, `dumpsys vibrator_manager` thấy ≥5 bản ghi của uid app đúng ms, tay Paul cảm nhận; đặt sai không rung. (b) Chime — Effects bật, đặt đúng ≥5 mảnh liên tiếp, logcat ≥5 startOutput SoundPool (hoặc bằng chứng phát tương đương), tai Paul nghe đủ; tắt/bật Effects rồi thử lại. (c) Nhạc/C2 không hồi quy. Dữ liệu/tiến độ giữ nguyên trước-sau.

## §7 — Phạm vi file + cổng
- Dự kiến: `lib/services/haptics_service.dart`, `lib/services/audioplayers_sound_service.dart` (chỉ backend P1), `MainActivity.kt` (+1 method), `AndroidManifest.xml` (+VIBRATE), test mới + tests.lock, `tool/check_e_step.sh` nhánh SNAP-1, ci.yml +1 dòng qua Chrome của Paul theo lệ, progress.md.
- Cổng SNAP-1 assert tối thiểu: VIBRATE đúng 1 lần; method kênh có ở cả Dart/Kotlin; không còn `HapticFeedback.lightImpact` trong lib/; ID test SNAP khai đúng 1 lần; playPlace điểm gọi vẫn 1.
- Blast radius privacy: VIBRATE không thu dữ liệu → Data Safety/privacy policy không đổi nội dung dữ liệu; PR feat phải đối chiếu `docs/privacy/data_safety.md` + manifest merged (AD_ID vẫn bị gỡ) và kê khai. Policy v3 vẫn là điều kiện ship riêng.

## §8 — Điều kiện merge
Lệ chung: contract Opus OK + Paul duyệt §0; test khóa + Opus OK; feat suite xanh, diff test/lock rỗng trừ kê khai, CI 5/5, Opus OK + duyệt code-owner đủ 3 khóa → Claude merge. Xong bước: Step 9 + §6.2 A23 đạt cả Haptic lẫn Chime bằng log + tay/tai Paul.

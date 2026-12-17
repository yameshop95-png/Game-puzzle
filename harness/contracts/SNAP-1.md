# Contract SNAP-1 — Erratum Piece Snap Feedback: rung thật (Haptic) + P1 phát lặp (Chime), trước production

**Trạng thái: CHỜ OPUS SOÁT VÀ PAUL DUYỆT §0.** Chưa duyệt §0 thì không viết PR test.

Nguồn: nghiệm thu A23 của Paul 17/12/2026 — 20:52 "Ui ok rồi nhưng haptic k thấy gì hết"; 21:23 "Và cả tiếng chime cũng k hoạt động luôn", "Có thử các cách rồi", và quyết định trực tiếp 21:23 AEDT: **"Làm erratum rung thật trước production"**. Chẩn đoán: issue #2 comment 7802164848 (Haptic) + hồ sơ phòng HAPTIC-DIAGNOSIS.md / CHIME-DIAGNOSIS.md (menu1-acceptance-2026-12-17). Main nền: `54f90df4d5388ac6abd44418423b03dbc879317d` (MENU-1 đã merge). Mục 7 Support điền sẵn email là vòng riêng, KHÔNG gộp vào bước này.

## §0 — Quyết định trình Paul

1. Phạm vi: chỉ hai đường phản hồi đặt-mảnh (Haptic rung thật; Chime P1 kêu mọi lần đặt đúng). UI/nhãn/mặc định/lưu trữ của MENU-1 không đổi. Không flash sáng, không phản hồi mới nào khác.
2. Haptic được thêm quyền `android.permission.VIBRATE` (normal, install-time, không hộp thoại, không dữ liệu). Kéo theo erratum bảng quyền đã khóa của S4-01/S4-02/S4-03: từ đúng 6 lên đúng 7 quyền (cổng release `tool/check_release_aab.sh`, bảng quyền merged trong `docs/privacy/data_safety.md`, `docs/release/build_release.md`); 3 quyền đã gỡ (`com.google.android.gms.permission.AD_ID`, `android.permission.ACCESS_ADSERVICES_AD_ID`, `android.permission.ACCESS_ADSERVICES_ATTRIBUTION`) vẫn bị gỡ. Đây là điểm Paul duyệt cùng §0.
3. Độ dài nhịp rung KHÔNG khóa trong contract này: cổng probe §5 cho Paul cảm nhận 30/45/60 ms trên A23 rồi chọn; số đã chọn mới vào PR test. Mặc định đề xuất nếu Paul không phân biệt được: 45 ms.
4. Chime giữ nguyên asset P1, volume, lowLatency; chỉ sửa vòng đời player để phát lặp được.

## §1 — Hiện trạng đo được (main 54f90df4, A23 SM-A235F Android 14)

### 1.1 Haptic là no-op trên Samsung A23
App phát lệnh đúng 16 lần (PhoneWindowManagerExt, id=1 VIRTUAL_KEY, he=true, uid app) nhưng `dumpsys vibrator_manager` không có bản ghi rung nào của app; lệnh chết trong PhoneWindowManager Samsung. Setting rung bật, không DND, motor MOTOR_COIN_DC không điều khiển biên độ. Code đúng MENU-1 §2.9.1 (Flutter `HapticFeedback.lightImpact()`, "không rung thô qua kênh riêng") và §7.3 ("Không thêm quyền; AndroidManifest.xml không đổi") — hai điều khoản này là đối tượng erratum §2.1.

### 1.2 Chime P1 kêu đúng một lần mỗi vòng đời player
Log A23: nhạc nền và C2 phát thật (C2 21:21:30 + 21:22:22, vol 1.0 — Effects đang bật: playCompletion nằm sau cổng Effects, Effects tắt thì C2 không phát; nước đặt hoàn thành gọi playPlace qua cùng cổng ngay trước playCompletion, nên tại hai thời điểm này có lệnh P1 khi Effects bật mà không có startOutput); SoundPool P1 chỉ đúng một startOutput (21:21:08.765) trong cả cửa sổ thử. Asset 278 ms, max −1 dB. Nguyên nhân trong audioplayers_android 5.3.0: `WrappedPlayer.play()` chỉ start khi `!playing`; SoundPool không có completion callback nên `playing` kẹt true; cùng UrlSource thì source setter không reset; nên mọi lệnh play sau lần đầu dừng ngay trong `WrappedPlayer.play()`, cho tới khi player bị stop/release (tắt Effects → stopAllSfx giải phóng player P1, nên sau mỗi lần tắt/bật Effects P1 kêu lại đúng một lần); đường vòng pause/seek(0) cũng câm vì `SoundPoolPlayer.start()`/`seekTo(0)` resume stream id cũ đã dừng. Lỗi tiềm ẩn từ SOUND-1 §2.1.4 (lowLatency), MENU-1 không đổi đường P1. Test fake đếm lệnh Dart nên xanh: điểm mù cơ chế-vs-kết quả.

## §2 — Hành vi sau erratum

### 2.1 Haptic: nhịp native qua kênh app (thay MENU-1 §2.9.1 vế lightImpact + §7.3 vế không-thêm-quyền)
- `HapticsService.lightImpact()` giữ nguyên tên/interface/điểm gọi duy nhất (§2.10 MENU-1). Bản thật Android gọi method **`snapHaptic`** trên MethodChannel sẵn có `com.paperfox.game_puzzle/app`, đối số là một số nguyên = thời lượng ms đã khóa ở §5 (truyền thẳng như `setKeepScreenOn`); native trả `null`; Dart nuốt mọi lỗi kênh (PlatformException/MissingPluginException) → no-op. Kênh chỉ mang số ms vào native, không trả về và không gửi đi định danh hay thông tin thiết bị nào.
- Native: Vibrator lấy như hasVibrator (VibratorManager API 31+, Vibrator dưới đó). Ánh xạ đã chốt: API 33+ `vibrate(VibrationEffect.createOneShot(ms, VibrationEffect.DEFAULT_AMPLITUDE), VibrationAttributes.createForUsage(VibrationAttributes.USAGE_TOUCH))` — hệ thống tự áp cài đặt rung chạm, app không đọc cài đặt; API 26–32: `Settings.System.HAPTIC_FEEDBACK_ENABLED` = 0 → no-op, ngược lại `vibrate(VibrationEffect.createOneShot(ms, VibrationEffect.DEFAULT_AMPLITUDE), AudioAttributes)` với `AudioAttributes.USAGE_ASSISTANCE_SONIFICATION` + `AudioAttributes.CONTENT_TYPE_SONIFICATION` (AOSP ánh xạ cặp này ↔ USAGE_TOUCH); API 24–25: cùng kiểm cài đặt, `vibrate(ms, AudioAttributes)` cùng cặp (overload API 21). Không dùng usage khác (MEDIA/ALARM…) để lách cài đặt. Nhánh API 24–32 chưa đo trên máy thật.
- Manifest cộng đúng một dòng `android.permission.VIBRATE`. Không quyền nào khác, không `<queries>` mới.
- Fail-soft mọi đường: không motor/kênh không trả lời/exception → no-op, không crash, không chặn đặt mảnh. hasVibrator fail-closed giữ nguyên.
- Đúng một nhịp mỗi lần Jigsaw đặt đúng (kể cả swap về nhà); đặt sai/Words/Off/Chime không rung; không bị cổng Sound Effects chặn; không flash. Nền không phải Android: no-op ở bước này (iOS quyết ở lộ trình iOS).

### 2.2 Chime: P1 phát lặp (erratum vòng đời player SOUND-1 §2.1.4)
- Mỗi lần `playSfx(SoundEffect.place)` phải tạo một lần phát thật mới, bất kể lần trước đã kết thúc hay đang kêu dở (đặt nhanh liên tiếp không được nuốt tiếng; chồng tiếng hay cắt tiếng cũ đều chấp nhận nếu mỗi lần đặt đều nghe một ting — PR test ghim hành vi đã chọn).
- Cơ chế đã chốt (Opus soát mã audioplayers_android 5.3.0): player P1 đặt `ReleaseMode.stop` một lần trong `preloadSfx` (sau `setPlayerMode(PlayerMode.lowLatency)`); mỗi lệnh place là một chu trình `await stop()` rồi `await play(AssetSource(soundPlaceAssetPath))`, các chu trình nối tiếp trong một chuỗi Future của backend (không chạy chồng). Hành vi đã chọn: **cắt tiếng cũ** — đặt khi P1 trước còn kêu thì tiếng cũ dừng, tiếng mới phát. Cấm thay `stop()` bằng `seek(0)` hay `pause()`+`resume()` (với SoundPool, `seekTo(0)`/`start()` resume stream id cũ đã dừng nên câm); cấm giữ ReleaseMode.release + stop (mỗi lần đặt phải nạp lại mẫu); cấm tạo player mới mỗi lần đặt. Giữ lowLatency/asset/volume/context; không nâng cấp plugin trong bước này.
- Cổng Effects, duck C2/M1, nhạc, stopAllSfx giữ nguyên hành vi; sau tắt/bật Effects, P1 vẫn phát lặp.

### 2.3 Không đổi
Interface SoundService/HapticsService, key lưu trữ, UI Sound, mặc định Haptic, máy không motor → Chime + khóa Haptic, C2/M1, splash sting.

## §3 — Ngoài phạm vi
Mục 7 Support; Settings back disc; TalkBack summary; đổi asset/âm lượng P1; rung cho sự kiện khác; iOS; nâng audioplayers.

## §4 — Test (viết trước, khóa hash)
1. Kênh Haptic: fake channel assert đúng method + ms đã khóa, đúng 1 lần/đặt đúng; sai/Words/Off/Chime 0 lần; Effects tắt vẫn gọi; kênh ném lỗi → không crash.
2. Chime lặp ở tầng backend seam: 5 lệnh place liên tiếp → 5 chu trình stop+play tuần tự (hoặc cơ chế đã ghim), không lệnh nào bị bỏ vì trạng thái; sau stopAllSfx vẫn phát.
3. Giữ nguyên: toàn bộ ca MENU-1/SOUND-1 đã khóa xanh. Opus đã soát: không ca khóa nào chạm `AudioplayersSoundBackend` hay đường `HapticFeedback` nền tảng (các ca dùng fake), nên bước này không cần sửa-khóa; phát sinh thì dừng xin phân xử như lệ. Đỏ theo thiết kế ở PR test: ca 1 (lời gọi `snapHaptic` + ms) và ca 2 (`ReleaseMode.stop` lúc preload + chu trình stop→play); mọi ca khác xanh. Ca 2 ghi lệnh ở tầng nền tảng của plugin (đề xuất: fake `AudioplayersPlatformInterface`), không thêm seam mới trong lib/.
4. Ghi rõ trong PR test: fake KHÔNG chứng minh motor rung hay loa kêu; kết quả chỉ §6.2 máy thật quyết (bài học SHELF-VIS-1/Haptic/Chime).

## §5 — Cổng probe chọn độ dài (trước PR test)
- Chỉ khi Paul sẵn sàng và đồng ý tại thời điểm đó mới cho máy rung; không rung bất ngờ. Probe an toàn: bản tạm/đường tạm không vào main, không đụng dữ liệu/ván, phát lần lượt 30/45/60 ms theo lệnh của Paul, mỗi mức vài nhịp; Paul chọn cảm giác (rung chạm hệ thống của A23 là 55 ms để tham chiếu). Probe dùng đúng đường native §2.1 (`snapHaptic`, ánh xạ thuộc tính đã chốt) và trước khi chọn số phải chứng minh cơ chế: `dumpsys vibrator_manager` có bản ghi của uid app, usage TOUCH, đã phát (không bị bỏ qua vì cài đặt), đúng ms. Nếu A23 bỏ qua rung usage TOUCH của app thì dừng, xin Opus/Paul phân xử, không tự đổi sang usage khác. Nếu Paul đồng ý, cùng buổi thử luôn cơ chế P1 §2.2 trên bản tạm: đặt nhanh ≥5 mảnh → ≥5 startOutput SoundPool.
- Số Paul chọn ghi vào contract/PR test kèm ngày giờ; chưa chọn thì PR test chưa khóa ms.

## §6 — Nghiệm thu
- 6.1 Giả lập: không chứng minh rung/loa; chỉ kiểm không crash + UI không đổi (light/dark nếu có bề mặt chạm).
- 6.2 A23 bắt buộc, cả hai đường: (a) Haptic — đặt đúng ≥5 mảnh, `dumpsys vibrator_manager` thấy ≥5 bản ghi của uid app, usage TOUCH, đã phát, đúng ms; tay Paul cảm nhận; đặt sai không rung. (b) Chime — Effects bật, đặt đúng ≥5 mảnh liên tiếp, logcat ≥5 startOutput SoundPool (hoặc bằng chứng phát tương đương), tai Paul nghe đủ; tắt rồi bật Effects, đặt tiếp ≥5 mảnh và lại đủ ≥5 startOutput (bản lỗi cũ cũng kêu được đúng một lần sau mỗi lần tắt/bật Effects, nên một tiếng sau tắt/bật không phải bằng chứng đạt). (c) Nhạc/C2 không hồi quy. Dữ liệu/tiến độ giữ nguyên trước-sau. (d) Repo công khai: bằng chứng đăng lên PR/issue chỉ gồm dòng log đã lọc (giờ, uid/package app, usage, ms, trạng thái, startOutput); không dán nguyên logcat/dumpsys, không serial, IMEI, Android ID, tài khoản hay địa chỉ MAC.

## §7 — Phạm vi file + cổng
- Dự kiến: `lib/services/haptics_service.dart`, `lib/services/audioplayers_sound_service.dart` (chỉ backend P1), `MainActivity.kt` (+1 method), `AndroidManifest.xml` (+VIBRATE), `tool/check_release_aab.sh` (`expected_perms` thêm `android.permission.VIBRATE`; mọi thông báo "exactly 6" → "exactly 7"), `docs/privacy/data_safety.md` (bảng quyền merged "(6)" → "(7)", thêm dòng `android.permission.VIBRATE`: SNAP-1 snap haptic, normal, không dữ liệu), `docs/release/build_release.md` ("đúng 6 quyền" → "đúng 7 quyền"), test mới + tests.lock, `tool/check_e_step.sh` nhánh SNAP-1 + nhánh S4-02 thêm `android.permission.VIBRATE` vào danh sách quyền phải có trong `data_safety.md`, ci.yml +1 dòng qua Chrome của Paul theo lệ, progress.md.
- Cổng SNAP-1 assert tối thiểu: VIBRATE đúng 1 lần trong `android/app/src/main/AndroidManifest.xml`; `tool/check_release_aab.sh` có `android.permission.VIBRATE` trong `expected_perms`; `snapHaptic` có ở cả `lib/services/haptics_service.dart` và `MainActivity.kt`; `MainActivity.kt` có `VibrationAttributes.USAGE_TOUCH` và `USAGE_ASSISTANCE_SONIFICATION`; không còn `HapticFeedback.lightImpact` trong lib/; `setReleaseMode(ReleaseMode.stop)` có trong `lib/services/audioplayers_sound_service.dart`; ID test SNAP khai đúng 1 lần; playPlace điểm gọi vẫn 1.
- Blast radius privacy: VIBRATE không thu dữ liệu → Data Safety/privacy policy không đổi nội dung dữ liệu; chỉ bảng quyền merged trong `docs/privacy/data_safety.md` đổi 6 → 7. PR feat đối chiếu manifest merged của bản release `.aab` (job Release AAB): đúng 7 quyền, AD_ID/ACCESS_ADSERVICES_AD_ID/ACCESS_ADSERVICES_ATTRIBUTION vẫn bị gỡ, và kê khai. Policy v3 vẫn là điều kiện ship riêng.

## §8 — Điều kiện merge
Lệ chung: contract Opus OK + Paul duyệt §0; test khóa + Opus OK; feat suite xanh, diff test/lock rỗng trừ kê khai, CI 5/5, Opus OK + duyệt code-owner đủ 3 khóa → Claude merge. Xong bước: Step 9 + §6.2 A23 đạt cả Haptic lẫn Chime bằng log + tay/tai Paul. **Điều kiện ship production** (phán Paul ghi ở mục Nguồn: "Làm erratum rung thật trước production"): không phát hành bản production nào khi SNAP-1 chưa merge và §6.2 chưa đạt cả (a) lẫn (b); bản thử nội bộ phục vụ §5/§6.2 không bị chặn.

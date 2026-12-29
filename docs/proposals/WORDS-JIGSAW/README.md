# WORDS-JIGSAW: màn Words chơi như Jigsaw (bản nháp web để thử, chưa phải mã game)

**Trạng thái:** đây là bản nháp chạy trong trình duyệt, viết bằng HTML, CSS và canvas. Nó không phải Flutter và không nằm trong
app. Thư mục này chỉ thêm tài liệu, ảnh và bản nháp; màn Words trong game vẫn y như trước.

**Chưa có §0.** Bản nháp lệch luật ở 20 chỗ, kê ở mục 3. Tất cả chờ Paul quyết. Các câu trong ngoặc kép có giờ ở mục 1 là lời
trong chat ngày 29/12/2026, không phải §0 và không phải lời duyệt đưa vào game.

- `prototype/`: bản nháp, mở `index.html` qua một máy chủ tĩnh là chơi được (mục 4).
- `anh/`: năm ảnh chụp từ bản nháp.

## 1. Vì sao có bản này

Lời trong chat ngày 29/12/2026:

- 17:54: thiết kế lại giao diện phần Words cho "hợp vs game play Jigsaw", làm bản nháp gồm "phần game play, giao diện hiệu ứng
  và nghi thức hoàn thành".
- 19:00: "cái thanh cuộn ngang thì làm y như bên ghép ảnh vậy", "khuôn chữ hình vuông vẽ bo tròn lại cho nền mại".
- 19:05: "Cũng có chế độ rung và âm tích nếu ráp đúng y như bên jigsaw".
- 22:51: "Đưa mục này lên git để phòng build chạy test trên a23".

**Ý chính.** Tranh được cắt thành lưới mảnh đều nhau, vừa đủ chỗ cho mọi chữ trong câu, mỗi chữ nằm ở mặt sau một mảnh. Đặt đúng
chữ thì mảnh đó hiện hình. Xếp xong câu là ghép xong tranh, nên Words và Jigsaw là cùng một trò. Ba trong mười bức có lưới thừa một
hoặc hai ô sau chữ cuối; ô thừa là mảnh tranh nằm ngửa sẵn.

**Hướng khác đã cân nhắc:** để tranh hiện sẵn phía trên, xếp chữ phía dưới, gần màn Words hiện nay hơn. Không chọn, vì bàn chơi
nhỏ và tranh đứng yên tới cuối ván.

## 2. Bản nháp có gì

![Màn dọc, sáng và tối](anh/1-truoc-va-moi.jpg)

*Trái là vòng nháp đầu, giữa và phải là bản hiện tại.*

**Cách chơi**

- Kéo chữ như kéo mảnh Jigsaw. Các số nhấc, hút vào ô, trượt về và khay dồn chỗ chép từ `lib/features/vintage_play/`
  (`vintage_motion.dart`, `vintage_geometry.dart`), nằm ở `prototype/js/feel.js`.
- Chạm cũng chơi được: chạm một chữ thì nó vào ô có vạch đồng; chạm một ô trống để chọn ô khác; chạm một chữ sai trên bàn để trả
  về khay.
- Màn dọc: khay một hàng, kéo ngang để cuộn, dưới có hai nút mũi tên và thanh cuộn. Màn ngang: hai cột cuộn dọc.
- Đặt đúng thì chữ khoá lại. Đặt sai thì im lặng, mảnh vẫn là bìa trơn. Hai chữ giống nhau trong câu thay chỗ cho nhau được.
- Đủ chữ mà còn sai thì khay hiện "Almost. The plain pieces belong somewhere else."
- Preview: giữ để xem cả bức. Hint: ba lần mỗi ván. Menu ba gạch: Back to Home, Keep Playing, Restart (hỏi lại), Settings.
- Có nút thật cho từng ô và từng chữ, để dùng bàn phím và trình đọc màn hình.

**Rung và tiếng tích.** Settings › Sound có công tắc Sound effects và Piece Snap Feedback với ba lựa chọn Chime, Haptic, Off,
câu chữ và cách khoá lấy từ màn Sound của game. Khác ba chỗ: không có dòng "Jigsaw mode only" (mục 3 số 4), không có hàng Music, và
trên điện thoại mà trang web không rung được thì hiện "This browser can’t vibrate". Ráp đúng thì rung một nhịp 60 ms, hoặc một
tiếng tích, hoặc không gì cả. Trên Android, bản nháp mặc định Haptic; nơi trang web không rung được thì mặc định Chime. Tắt Sound
effects không tắt rung.

![Màn Sound: Android bên trái, iPhone bên phải](anh/5-rung-va-tieng-tich.jpg)

**Nghi thức hoàn thành**, 2,45 giây như Jigsaw vintage: các chữ rời tranh theo thứ tự đọc, bay sang khung truyện thành câu mở đầu;
trong lúc đó cả bức tranh mở ra. Skip hiện cùng khung truyện, chưa tới một giây sau chữ cuối. Thời gian chơi chỉ hiện ở cuối truyện.

![Nghi thức hoàn thành](anh/3-nghi-thuc-hoan-thanh.jpg)

Hai ảnh còn lại: [màn ngang lúc chơi](anh/2-choi-ngang.jpg) và [màn ngang lúc hoàn thành](anh/4-hoan-thanh-ngang.jpg).

**Khác Jigsaw ở vài chỗ, vì chữ cần đọc được**

- Mảnh trong khay màn dọc rộng theo chữ; nhấc lên mới thành cỡ mảnh thật.
- Mảnh rời bo góc, khi nằm vào ô thì góc khép lại để các mảnh khớp nhau.
- Chạm một lần là chữ vào ô.
- Màn ngang: tranh nào có chữ dài thì khay rộng thêm, từ 211 tới 340 (tablet tới 400). Chữ quá dài thì nhỏ lại, không cắt.
- Preview hiện rõ cả bức, không mờ 0,7.
- Ở màn hoàn thành, câu vừa xếp đứng đầu truyện bằng chữ lớn. Dòng đầu khung ghi số chữ, ví dụ "12 WORDS · FINISHED".

## 3. Chỗ lệch luật, tất cả chờ Paul quyết

Đối chiếu với `harness/contracts/` ở `main` `aa1ef43`.

### 3.1 Mười chỗ đã biết từ lúc làm bản nháp

| # | Bản nháp | Luật hiện tại |
|---|---|---|
| 1 | Báo đúng ngay từng chữ | S2-01 §5: chưa đủ chữ thì không kiểm, không nhuộm đúng/sai từng chữ. SOUND-1 §0.2 Q6: Words chỉ chấm khi hàng đầy |
| 2 | Đặt đúng một chữ thì rung một nhịp 60 ms | SNAP-1 §2.1 và §4 ca 1: Words không rung. MENU-1 §0.1 mục 4: Words không có phản hồi theo từng chữ |
| 3 | Đặt đúng một chữ thì có tiếng tích | SOUND-1 §0.1 mục 4, §0.2 Q6 và §2.3.3: Words không có tiếng theo từng chữ |
| 4 | Bỏ dòng "Jigsaw mode only", vì ý định là Piece Snap Feedback dùng chung cho cả Jigsaw và Words (bản nháp chỉ có Words) | MENU-1 §2.4.2: có dòng đó, đúng nguyên văn |
| 5 | Đặt đúng thì tranh thấm lên mảnh trong 0,42 giây | SNAP-1 §0 mục 1: không flash sáng, không phản hồi mới nào khác. MENU-1 §0.1 mục 7: phản hồi đặt mảnh chỉ là Chime, rung nhẹ, hoặc không gì. Đây không phải chớp sáng, nhưng là phản hồi mới |
| 6 | Tranh chỉ hiện dần theo chữ đúng; muốn xem cả bức thì giữ Preview; không có phóng to | WORDS-1 §2.1, §2.2 và §2.3: tranh luôn nhìn thấy, chạm để mở toàn màn hình và phóng to |
| 7 | Bàn vuông hoặc chữ nhật như Jigsaw. Bức `focal_crop` lúc chơi bị cắt; Preview và lúc hoàn thành hiện cả bức | WORDS-1 §2.1: không cắt hình trong mọi trường hợp |
| 8 | Có Preview, Hint ba lần (được lưu), huy hiệu đếm chữ, khay mảnh và menu ba gạch | Chưa luật nào của Words có Preview, Hint, huy hiệu hay khay mảnh; S2-01 §7 tả bố cục khác: vùng câu, dòng trạng thái, word bank. MENU-1 §3: menu đầy đủ trong ván ngoài phạm vi, ngoại lệ chỉ cho màn Jigsaw vintage |
| 9 | Lưu câu đang xếp dở | S2-01 §5: không lưu tiến độ dở dang. SAVE-1 §0.1 mục 2: Words ngoài phạm vi lưu |
| 10 | Tên tranh luôn hiện đủ | WORDS-1 §2.1 R1: tối đa hai dòng, dài hơn thì cắt bằng dấu ba chấm |

### 3.2 Mười chỗ thấy thêm khi đối chiếu lại để viết tài liệu này

| # | Bản nháp | Luật hiện tại |
|---|---|---|
| 11 | Màn hoàn thành theo Jigsaw vintage: 2,45 giây, ba nút hiện khi đọc tới cuối hoặc bấm Skip, dòng "Time played" | S2-01 §8: dùng lại `CompletionScreen` nguyên trạng. UI-3 §2.2 và §2.3: dòng "Time", hai nút ghim đáy từ khung đầu, nghi thức 1,8 giây, chạm bất kỳ đâu là bỏ qua |
| 12 | Đủ chữ mà sai: "Almost. The plain pieces belong somewhere else." | S2-01 §5 và S2-04 §6: "Not quite — try rearranging" |
| 13 | Nhãn cho trình đọc màn hình viết theo mảnh và ô ("“Look” in the tray", nhóm "The sentence" và "Words to place"), và đọc lên sau mỗi lần đặt | S2-04 §6: "in word bank", "in your sentence, position k of n", nhóm "Your sentence" và "Word bank"; chỉ đọc lên khi câu xong. WORDS-1 §2.5: `Artwork: <title>` |
| 14 | Âm thanh nằm trong Settings của menu ba gạch | MENU-1 §2.5.1: một nút "Sound" trên AppBar của màn Words |
| 15 | Menu có Restart, hỏi lại trước khi xoá | S2-01 §5: không có nút Clear/Reset |
| 16 | Ô trên bàn có thể thấp hơn 48: ở cửa sổ A23 trong Chrome, thấp nhất 40 khi dọc và 34 khi ngang. Cỡ chữ máy 200% làm bàn vuông khi dọc nhỏ đi một ít (356 còn khoảng 330) | S2-01 §7: chữ ở cả hai vùng có vùng chạm từ 48. WORDS-1 §2.1: không thu tranh theo cỡ chữ |
| 17 | Giờ chơi dừng khi mở menu và khi rời trang | S2-01 §8: đồng hồ chạy từ lúc mở màn tới lúc xếp đúng. MENU-1 §0.5 mục 1: mở Sound trong ván thì đồng hồ vẫn chạy |
| 18 | Đặt chữ vào ô bất kỳ, chừa ô trống ở giữa, đổi chỗ hai chữ được; chữ đúng thì khoá | E4 §7 và S2-01 §7: chạm chữ thì chữ nối vào cuối hàng, chạm chữ trong hàng thì trả về. Bàn chữ của engine không giữ được ô trống, nên muốn làm phải sửa engine |
| 19 | Bàn cao quá 40% màn (bàn vuông khoảng 51% ở 384 × 725) và cao thấp theo từng tranh; tên nằm trên bàn; khay dọc một hàng; màn ngang ba cột, đổi bố cục khi rộng hơn cao | WORDS-1 §0.4: khung tranh từ 40% trở xuống, cố định; §1: tên ngay dưới khung; §2.1 R3: thấy ít nhất hai hàng word bank ở 390 × 844; §2.3: hai cột, theo điểm gãy đã ghim |
| 20 | Nút menu, Preview, Hint và các dòng menu cao 48; ba ô chọn trong Settings cách nhau 6 | `harness/thresholds.yaml`: nút từ 56 (sàn 48 cho nút phụ còn chờ Paul), cách nhau từ 12 |

Xáo chữ cũng khác một chút, không trái luật: E4 §5 chỉ cấm trùng đáp án, bản nháp còn bỏ các lần xáo bắt đầu bằng chữ đầu câu hoặc
giữ nhiều cặp chữ liền nhau.

Vì báo đúng ngay (dòng 1), người chơi thử lần lượt từng chữ sẽ ra đáp án, giống như Jigsaw. Muốn khó hơn thì chỉ báo khi đã xếp
đủ câu.

## 4. Chạy thử trên A23

Bản nháp chạy trong Chrome của điện thoại, không cài gì vào app và không đụng dữ liệu của app.

### 4.1 Cách mở

1. Lấy nhánh của PR này rồi vào thư mục bản nháp:

   ```
   git fetch origin docs/words-jigsaw-draft
   git switch --detach FETCH_HEAD
   cd docs/proposals/WORDS-JIGSAW/prototype
   ```

2. Chạy máy chủ tĩnh trên máy tính, để cửa sổ đó mở (trên Windows thay `python3` bằng `py`):

   ```
   python3 -m http.server 8080 --bind 127.0.0.1
   ```

3. Mở `http://localhost:8080/` bằng trình duyệt trên máy tính để chắc là trang lên.
4. Cắm A23, bật gỡ lỗi USB, rồi ở cửa sổ lệnh thứ hai:

   ```
   adb devices
   adb reverse tcp:8080 tcp:8080
   ```

5. Trên A23, mở Chrome và gõ `http://localhost:8080/`.
6. Thử xong thì gỡ: `adb reverse --remove tcp:8080`, rồi dừng máy chủ bằng Ctrl+C.

Cần biết trước khi thử:

- Dùng đúng `localhost`, không dùng địa chỉ mạng của máy tính. Trình duyệt chỉ cho "Keep screen on" ở trang an toàn, và
  `localhost` được tính là an toàn.
- Trang chỉ rung được sau khi người chơi đã chạm vào trang ít nhất một lần.
- `http://localhost:8080/#home` mở danh sách mười bức; `#a1p13`, `#landscapes_1_19`… mở thẳng một bức. Đang ở trang mà đổi phần
  sau dấu `#` thì phải tải lại trang.
- Danh sách sau Back to Home chỉ để chọn bức mà thử, không phải màn chính của game.
- Muốn thử như người chơi mới, hoặc nhánh có bản mới mà trang vẫn hiện bản cũ: xoá dữ liệu trang `localhost` trong Chrome rồi mở lại.

Bước 1 tới 3 đã chạy thử trên máy dựng nháp. Bước 4 tới 6 chưa chạy, vì ở đó không có điện thoại.

### 4.2 Thử gì, ghi gì

| # | Thử | Theo bản nháp thì phải thấy | Ghi lại |
|---|---|---|---|
| 1 | Khay trượt, màn dọc: kéo chậm, vuốt mạnh, chạm khi khay đang trôi, bấm hai mũi tên | Khay đi theo ngón; vuốt thì trôi thêm; chạm lúc đang trôi chỉ dừng khay; mũi tên đi 70% bề rộng khay | Có giật, có nhấc nhầm chữ khi chỉ muốn cuộn không |
| 2 | Kéo một chữ lên bàn | Kéo lên thì nhấc chữ, chữ nằm phía trên ngón; có viền đứt quãng ở ô sẽ vào; thả thì hút vào ô, các chữ sau dồn sát | Cảm giác hút vào ô so với Jigsaw trong app |
| 3 | Chạm một chữ; chạm một ô trống; chạm một chữ sai trên bàn | Chữ vào ô có vạch đồng; vạch chuyển sang ô vừa chạm; chữ sai về khay | Có chạm hụt không, nhất là ở ô thấp |
| 4 | Chữ đúng với Haptic (mặc định) | Rung đúng một nhịp, không có tiếng (chữ cuối cùng thì có thêm tiếng hoàn thành, ở cả ba lựa chọn); tranh hiện ra trên mảnh | Tay có thấy rung không, mạnh hay nhẹ so với Jigsaw trong app |
| 5 | Settings › Sound › Chime, rồi chữ đúng | Một tiếng tích, không rung | Tiếng có trễ không |
| 6 | Settings › Sound › Off, rồi chữ đúng | Không rung, không tiếng | |
| 7 | Chữ sai, ở cả ba lựa chọn | Không rung, không tiếng, mảnh vẫn là bìa trơn. Xếp đủ mà còn sai thì khay hiện dòng "Almost…" | Có hiểu ngay là sai không |
| 8 | Hint | Viền vàng trong 1,6 giây quanh ô đúng và quanh chữ của ô đó trong khay; khay tự cuộn tới chữ đó; số Hint giảm một. Chữ đó đang nằm sai trên bàn thì chỉ ô đúng có viền | |
| 9 | Giữ Preview rồi thả | Hiện cả bức, thả tay thì tắt | |
| 10 | Hoàn thành hai lần: một lần để chạy hết rồi cuộn tới cuối truyện, một lần bấm Skip giữa chừng | Chữ bay sang thành câu, tranh mở ra, có tiếng hoàn thành. Cuộn tới cuối hoặc bấm Skip thì hiện "Time played" và ba nút | Có giật, có chớp sáng không |
| 11 | Màn dọc, màn ngang, xoay máy giữa ván | Chữ đã xếp giữ nguyên | |
| 12 | Nền sáng và nền tối (Settings › Theme, hoặc theo máy) | Đổi ngay, chữ vẫn đọc rõ | |
| 13 | Tăng cỡ chữ trong Cài đặt của máy, rồi tải lại trang | Tên tranh, menu và khay to lên; chữ trên bàn to thêm ít hoặc không to thêm, vì mảnh không to thêm. Cần Chrome 146 trở lên | Phiên bản Chrome; có chữ nào bị cắt hay đè lên nhau không |
| 14 | Nút Back của điện thoại lúc đang chơi | Bản nháp không bắt nút Back, nên Chrome rời trang. Mở lại trang thì ván còn nguyên | Đúng như vậy không |
| 15 | Back to Home rồi vào lại; về màn hình chính của máy rồi quay lại; tắt màn hình; đóng hẳn tab rồi mở lại | Chữ đã xếp, số Hint và giờ chơi còn nguyên | |
| 16 | Độ mượt lúc kéo, cuộn khay và lúc hoàn thành | | Chỗ nào giật, ở bức nào |
| 17 | Cỡ chữ nhỏ nhất: xem các bức ở mục 4.3, máy cầm như lúc chơi thật | | Chữ nào khó đọc, ở bức nào, dọc hay ngang |

Đang chọn Haptic mà nghe tiếng tích là Chrome đã từ chối rung và bản nháp tự đổi sang Chime: ghi lại điều đó. Không rung mà cũng
không có tiếng: ghi máy đang ở chế độ chuông, rung hay im lặng, và `adb shell dumpsys vibrator_manager` có bản ghi nào
của `com.android.chrome` không. Repo công khai nên chỉ dán dòng đã lọc, không dán cả bản dump (như SNAP-1 §6.2).

### 4.3 Cỡ chữ đo trên trình duyệt máy tính

A23 là 384 × 856. Trừ thanh trạng thái, thanh địa chỉ của Chrome và thanh ba nút, ước còn khoảng 384 × 725 khi dọc và 808 × 301
khi ngang. Đo bằng Chromium 140 ở đúng hai cỡ đó, cỡ chữ máy bình thường, đơn vị px của trang:

| Bức | Mở thẳng | Dọc: chữ nhỏ nhất trên bàn / trong khay | Ngang: trên bàn / trong khay |
|---|---|---|---|
| The Animal Creation (18 chữ, có "printmakers") | `#a1p13` | **15,4** / 22 | 15,9 / **14,2** |
| Indian Summer (17 chữ, tranh dọc) | `#landscapes_1_19` | 18,9 / **17,5** | **13,8** / 16,6 |
| Westminster Palace (22 chữ, nhiều nhất) | `#landmarks_1_10` | 19 / 18,5 | 14,8 / 17,1 |
| Jalais Hill, Pontoise (21 chữ) | `#landscapes_1_02` | 19 / 18,5 | 15 / 16,7 |

Sáu bức còn lại không có chữ nào dưới 18,5 khi dọc và dưới 16,6 khi ngang. Trong app không có thanh địa chỉ nên màn ngang cao hơn
khoảng 56: ở 808 × 357, chữ nhỏ nhất trên bàn là 15,9, trong khay vẫn là 14,2.

## 5. Đã thử và chưa thử

**Đã thử, trên máy tính**

- Ở cỡ cửa sổ A23 nói trên (384 × 725 và 808 × 301, sáng và tối), giả lập cảm ứng và Chrome Android, chạy từ máy chủ tĩnh như mục
  4.1: cuộn khay, kéo, chạm, chữ sai, Preview, Hint, Chime, Haptic, Off, tải lại giữa ván, chơi tới hết, Skip, Next painting. Lệnh
  rung được gọi đúng một lần 60 ms cho mỗi chữ đúng.
- Mười bức ở mười hai cỡ cửa sổ từ 320 × 568 tới 1440 × 900, có cỡ dọc, có cỡ ngang, có cỡ nền sáng, có cỡ nền tối, bằng
  Chromium 140; một phần bằng WebKitGTK.
- Chuột, bàn phím, hai ngón, xoay giữa chừng, cỡ chữ gốc tới 200%, chế độ giảm chuyển động.

**Chưa thử**

- Chưa chạy trên điện thoại thật nào. Cảm giác tay, rung có tới tay không, tiếng có trễ không và độ mượt đều chưa biết.
- Chưa nghe bằng trình đọc màn hình thật, mới kiểm nhãn của các nút.
- Thẻ `text-scale` (để Chrome đưa cỡ chữ của máy vào trang) mới thêm vào `prototype/index.html` cho lần thử này. Nó cần Chrome
  146, còn trình duyệt dùng để kiểm là bản 140, nên mới thử bằng cách đổi cỡ chữ gốc của trang.
- Bản nháp không có nhạc nền, nên màn Sound không có hàng Music.

## 6. Nguồn của phông, tranh và âm thanh

- Phông Fraunces và Atkinson Hyperlegible, giấy phép OFL đi kèm trong `prototype/fonts/`.
- Mười tranh, tên, tác giả, câu và truyện lấy từ `content/` của game, chữ giữ nguyên văn. Cả mười có `rights.status` là `cc0` trong
  `content/manifest.json`. Ảnh nén lại từ `play.webp`, cùng số điểm ảnh.
- Hai tiếng là P1 và C2 của game (`assets/audio/sfx/`, nguồn ở `harness/contracts/SOUND-1-provenance.md`, hàng số 11 và 12), đổi sang
  MP3 và nhúng trong `prototype/js/sound-data.js`.

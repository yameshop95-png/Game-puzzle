# WORDS-JIGSAW-APP: màn Words chơi như Jigsaw, mã trong app (bản nháp, sau công tắc)

**Trạng thái:** bản nháp để chủ dự án soát. Mã này dựng lại bằng Flutter bản nháp web ở PR #217
(`docs/proposals/WORDS-JIGSAW/`), theo lời trong chat ngày 29/12/2026: "Làm tiếp vào app". Lời chat không phải §0 và không phải lời
duyệt đưa vào game. Không contract nào bị sửa. Trong các test đã khoá trên `main` chỉ có hai ca đổi, mỗi ca đúng con số phiên bản
của cơ sở dữ liệu (dòng 40).

"Dòng N" trong tệp này là hàng số N của bảng ở mục 3, không phải số dòng của tệp.

Mã nằm sau một công tắc riêng, **mặc định tắt**. Không bật thì "Words" mở đúng màn và màn hoàn thành của game hôm nay, trang Sound vẫn
có dòng "Jigsaw mode only". Chỉ một thứ đổi cả khi công tắc tắt: cơ sở dữ liệu trên máy có thêm một bảng trống (dòng 40).

```
flutter run --dart-define=PAPERFOX_VINTAGE_WORDS=true
```

Công tắc này tách khỏi `PAPERFOX_VINTAGE_PLAY` của màn Jigsaw: bật cái nào chỉ đổi màn đó, bật cả hai cũng được. Bản AAB đang bật
`PAPERFOX_VINTAGE_PLAY` cho tester **không** kéo màn Words này theo.

"Cỡ A23" trong tệp này là cửa sổ mà app có trên máy đó, dựng lại trong test: dọc 384 × 808,2, ngang 784,7 × 384, thanh trạng thái 24,2 nằm
trong cửa sổ, thanh ba nút nằm ngoài. Cửa sổ dọc đã đối chiếu với máy thật: dựng lại đúng bản mà phòng build đo ở comment `8170184570`
(`b2ced32`, bức "The Repast of the Lion") thì bàn nằm từ 359 tới 1360 điểm ảnh, đúng số đo trên ảnh chụp A23. Cửa sổ ngang lấy bề rộng ở
PLAY-1, chưa đối chiếu bằng ảnh. Cỡ 384 × 856 có thanh trên 27 và thanh dưới 48 của `VINTAGE-PLAY.md` chỉ lệch vài điểm, số bức ở dòng 10
và 16 (dọc) giống hệt. Ngoài cửa sổ dọc đó, chưa số nào đo trên máy thật.

## 1. Có gì

- Tranh cắt thành lưới mảnh vừa đủ chỗ cho mọi chữ trong câu, mỗi chữ ở mặt sau một mảnh. Đặt đúng chữ thì mảnh đó hiện hình, chữ
  khoá lại. Đặt sai thì im lặng, mảnh vẫn là bìa trơn. Lưới thừa ô (78 trong 125 bức) thì ô thừa là mảnh tranh nằm ngửa sẵn.
- Kéo chữ vào ô; hoặc chạm chữ để chọn rồi chạm ô trống, như màn Jigsaw vintage. Chữ sai trên bàn cũng kéo hoặc chọn được; kéo ra khay
  thì nó về chỗ cũ. Bàn đã đầy mà còn sai thì chọn một chữ sai rồi chạm chữ sai khác để hai chữ đổi chỗ (dòng 18).
- Màn dọc: khay một hàng cuộn ngang. Màn ngang: hai cột cuộn dọc. Mọi mảnh trong khay của một ván cùng một cỡ; vừa nhấc lên là mảnh to
  đúng cỡ ô (dòng 19).
- Hint ba lần mỗi ván: sáng ô đầu tiên chưa đúng và chữ của ô đó 1,6 giây, khay tự cuộn tới chữ. Chữ đang sáng được chọn và đặt như
  mọi chữ khác. Preview: giữ để xem cả bức.
- Đặt đúng thì gọi `SoundService.playPlace()` như Jigsaw: Haptic (một nhịp 60 ms), Chime, hoặc Off, theo trang Sound.
- Hoàn thành: 2,45 giây như màn Jigsaw vintage. Các chữ rời tranh theo thứ tự đọc, thành câu mở đầu truyện. Skip hiện sẵn, thời gian chơi
  chỉ ở cuối truyện. Truyện mở đầu bằng chính câu đó (13 bức) thì không lặp lại; câu nằm giữa truyện (76 bức) thì được gạch chân; 36 bức
  không có câu đó trong truyện.
- Câu dở được giữ trong bảng riêng `words_in_progress`, mỗi bức một hàng: thứ tự khay, chữ nào nằm ở ô nào, số Hint đã dùng, giờ chơi.
  Xếp xong, Restart, hoặc trả hết chữ về khay khi chưa dùng Hint thì hàng đó bị xoá. Mở lại bức
  đang dở mà trên bàn đã có chữ thì game hỏi "Continue / New game" như ván Jigsaw (dòng 31). Câu đã đổi, hoặc hàng hỏng, thì hàng đó bị xoá và chia ván mới. Trong
  bảng `settings`, màn này chỉ ghi một hàng chung nhớ rằng ghi chú của ván đầu đã đọc (`vintage_words_told`).

## 2. Dùng chung mã với màn Jigsaw

Phần nhấc, kéo, hút vào ô, trượt về, khay dồn chỗ, cuộn và vuốt khay là **cùng một mã**, không phải bản chép. Để dùng chung, các phần
đó chuyển từ `vintage_play_screen.dart` sang tệp riêng: `vintage_hand.dart`, `vintage_menu.dart`, `vintage_name.dart`,
`vintage_chrome.dart`, và một phần của `vintage_board_painter.dart`, `vintage_layout.dart`, `vintage_badge.dart`. Ba tệp
`vintage_story_panel.dart`, `vintage_geometry.dart` và `vintage_piece_path.dart` có thêm phần nhỏ cho Words.

Màn Jigsaw không đổi. Đã kiểm bằng ba cách:

- Mọi test của màn vintage chạy lại và đạt, không sửa test nào.
- 555 cặp ảnh của màn Jigsaw trước và sau (mười hai cỡ màn, sáng và tối; lúc chơi, Hint, menu, Settings, đang cầm mảnh, từng khung của
  màn hoàn thành), so trung bình từng ô 4 × 4 điểm ảnh: lệch nhiều nhất 1 trên 255 ở vài ảnh, còn lại giống hệt. Ảnh không nằm trong
  repo, nên số này không đếm lại được từ đây.
- Một lượt soát độc lập so mã cũ và mới từng hàm.

## 3. Chỗ lệch luật, tất cả chờ chủ dự án quyết

Có 40 dòng. Dòng 1 tới 20 theo số thứ tự ở mục 3 của `docs/proposals/WORDS-JIGSAW/README.md` (PR #217). Dòng 21 tới 27 thêm vào sau bài
soát comment `8202581671`, dòng 28 sau comment `8205356478`. Dòng 29 tới 39, và phần thêm ở nhiều dòng cũ, là kết quả của lượt mở lại cả
54 tệp trong `harness/contracts/` cùng các tệp luật khác trong `harness/`, đọc từ đầu tới cuối và đối chiếu với mã. Dòng 40 đến từ lần đổi
cách lưu ngày 30/12/2026 (dòng 9). Cột giữa là trạng thái trong app. "Như dòng A1" tới "I2" là các dòng ở mục 3 của `VINTAGE-PLAY.md`: màn Jigsaw vintage cũng lệch như vậy.

**Đọc trước các dòng này:** 1 tới 3 (báo đúng ngay, rung, tiếng tích), 7 (tranh bị cắt), 9 (giữ câu dở), 21 (masterpiece), 28 (kiểu
chữ) và 40 (cơ sở dữ liệu lên schema 3; phải ký trước khi gộp, mục 3.1). Dòng nào đã có câu trả lời trong chat thì ghi luôn câu đó; lời chat
không phải §0.

**So với màn Jigsaw vintage.** Lời trong chat ngày 30/12/2026: "Cứ bên jigsaw sao bên này làm y vậy". Theo lời đó, các dòng chưa có câu trả
lời riêng được so với màn Jigsaw vintage ngay trong mã, và ghi thêm một trong ba nhãn:

- **Theo Jigsaw:** hai màn giống nhau ở chỗ đó, nên lời trên áp cho nó. Chủ dự án vẫn phải ký, vì cả hai màn cùng lệch luật.
- **Khác Jigsaw:** ghi màn Jigsaw làm gì. Bốn chỗ được giữ theo lời trong chat ngày 30/12/2026, "Giữ cả năm": Preview (dòng 6), tên tranh khi
  cầm dọc (dòng 10), trình đọc màn hình (dòng 13) và Hint (dòng 18). Chỗ thứ năm trong câu đó, cách chạm, làm theo lời nói sau: "Chạm giống
  Jigsaw" (dòng 18).
- **Riêng của Words:** màn Jigsaw không có thứ tương ứng để theo. Lời trong chat ngày 30/12/2026: "Nhận cả bảy", cho dòng 4, 18, 24, 25,
  26, 27 và 37.

Năm chỗ nhỏ chưa có câu trả lời riêng, ghi rõ ngay ở dòng của nó: dòng 13 (đọc lên khi hai chữ đổi chỗ trên bàn đầy), dòng 18 (hai chỗ) và dòng
19 (khay ngang nới ra, và cỡ mảnh khi nhấc trên máy nhỏ).

| # | Trong app | Luật hiện tại |
|---|---|---|
| 1 | Báo đúng ngay từng chữ, và chữ đúng thì khoá lại. Lời trong chat ngày 30/12/2026: "Nhận" | S2-01 §5: chưa đủ chữ thì không kiểm, không nhuộm đúng/sai từng chữ. SOUND-1 §0.2 Q6: Words chỉ chấm khi đủ chữ, nên không có tiếng cho từng chữ |
| 2 | Đúng một chữ thì rung một nhịp 60 ms, khi trang Sound chọn Haptic (mặc định). Lời trong chat ngày 30/12/2026: "Nhận" | SNAP-1 §2.1, §4 ca 1: Words không rung. MENU-1 §0.1 mục 4 |
| 3 | Đúng một chữ thì có tiếng tích, khi trang Sound chọn Chime và Sound effects đang bật. Rung và tiếng không bao giờ cùng lúc. Lời trong chat ngày 30/12/2026: "Nhận" | SOUND-1 §0.1 mục 4, §0.2 Q6, §2.3.3: chọn chữ trong Words thì im lặng |
| 4 | Bỏ dòng "Jigsaw mode only" ở trang Sound và bảng Sound trong ván, **chỉ khi bật công tắc**. **Riêng của Words:** đi cùng dòng 2 và 3, vì khi đó dòng này không còn đúng. Lời trong chat ngày 30/12/2026: "Nhận cả bảy" | MENU-1 §2.4.2: có dòng đó, đúng nguyên văn; §2.5.3: trong ván Words vẫn hiện đủ, dòng đó là lời giải thích phạm vi |
| 5 | Tranh thấm lên mảnh trong 0,42 giây khi đặt đúng. Lời trong chat ngày 30/12/2026: "Nhận" | SNAP-1 §0 mục 1: không phản hồi mới nào khác. MENU-1 §0.1 mục 7 |
| 6 | Tranh chỉ hiện dần; xem cả bức bằng Preview; không có phóng to. **Theo Jigsaw:** tranh hiện dần và không phóng to. **Khác Jigsaw:** giữ Preview thì thấy cả bức, rõ 100%, và trong lúc giữ thì bàn và khay không nhận chạm, kéo hay cuộn; màn Jigsaw phủ tranh mờ 70% lên bàn, cắt như bàn, và vẫn nhấc được mảnh. Lời trong chat ngày 30/12/2026: "Giữ cả năm" | WORDS-1 §2.1: lúc chơi luôn thấy trọn bức; §2.2: chạm tranh thì mở toàn màn hình và phóng to được; §2.3: màn ngang để tranh ở cột trái, cũng trọn bức |
| 7 | 78 trong 125 bức bị cắt lúc chơi: 71 bức `focal_crop` (bàn vuông, mất từ 3 tới 48% diện tích, một nửa số bức mất từ 19%) và 7 bức dài hơn 1,50 (bàn dừng ở 1,50). Bảy bức đó mất: `landmarks_1_08` 38%, `landmarks_1_24` 30%, `a1p2` 28%, `landscapes_1_08` 18%, `space_1_02` 10%, `a1p23` 5%, `landmarks_1_23` 4%. Preview và lúc hoàn thành hiện cả bức, Preview hiện rõ hẳn. Như dòng C1. PR #213 (đang mở) có kế hoạch thay năm bức bằng tranh khác và xử lý lại hai bức (`a1p23`, `space_1_02`) để cả bảy không quá 1,50 (riêng `space_1_02` giữ 1,5002 theo ngoại lệ). Lời trong chat ngày 30/12/2026: "Nhận" | WORDS-1 §2.1: không cắt hình trong mọi trường hợp. CROP-1 §2.7 và PLAY-1 §2.8: Words hiện `contain` toàn tranh. CROP-1 §2.2 mục 4: Preview mờ 0,7 và khớp bàn |
| 8 | Có Preview, Hint, huy hiệu đếm chữ, khay mảnh, menu ba gạch; không có AppBar và không có nút Back trên màn. Lối ra trên màn là "Back to Home" trong menu, về thẳng kệ, không qua màn chọn chế độ (nút Back của máy thì vẫn về đó). Lời trong chat ngày 30/12/2026: "Nhận", cho việc không có nút Back trên màn và lối ra nằm trong menu. **Theo Jigsaw:** các phần còn lại của dòng này | S2-01 §7 tả bố cục khác; §2: Back về màn chọn chế độ. WORDS-1 §3: điều hướng thoát Words không đổi. MENU-1 §3: menu đầy đủ trong ván ngoài phạm vi, ngoại lệ chỉ cho màn Jigsaw vintage |
| 9 | Giữ câu dở, mỗi bức một ván, trong bảng riêng `words_in_progress`, như chủ dự án đã chọn cho ván Jigsaw (SAVE-1 §0.2 OP-6 (a)). Lời trong chat ngày 30/12/2026: "Sửa ngay", cho việc dùng bảng riêng. **Còn lệch:** việc giữ câu dở; và `tray_order`, `placed` là số thứ tự của chữ trong câu, không phải ba khoá của E4 | S2-01 §5: không lưu tiến độ dở dang. SAVE-1 §0.1 mục 2: Words ngoài phạm vi lưu. E4 §7: bản lưu của Words có đúng ba khoá `v`, `order`, `answer` |
| 10 | Tên tranh hiện đủ ở mọi cỡ màn đã thử, dài thì xuống thêm dòng; cửa sổ quá nhỏ mới bị cắt (dọc: dấu "…"; ngang: mờ dần). **Theo Jigsaw:** tên dài luôn hiện đủ. **Khác Jigsaw:** màn dọc thì tên nằm hẳn dưới nút menu và nhỏ lại để vừa một dòng khi được; ở cỡ A23, màn Jigsaw để 83 trong 125 bức dưới nút và 42 bức cạnh nút (mục 20 của `VINTAGE-PLAY.md`), màn này để cả 125 bức dưới nút. Lời trong chat ngày 30/12/2026: "Giữ cả năm" | WORDS-1 §2.1 R1: tối đa hai dòng, dài hơn thì cắt |
| 11 | Hoàn thành ngay trên màn chơi, như màn Jigsaw vintage: không mở `CompletionScreen`, không có dấu mộc, 2,45 giây. Truyện hiện trước; ba nút (Next painting, Back to themes, Play again) và dòng "Time played" hiện khi đọc hết truyện hoặc bấm Skip. Bấm Skip hoặc cuộn truyện thì các chữ đang bay vào chỗ ngay; tranh và huy hiệu vẫn chạy nốt tới 2,45 giây. Tranh đứng yên, không cuộn theo truyện; màn ngang nào cũng chia hai cột. Play again chơi lại ngay trên màn. Lời trong chat ngày 30/12/2026: "Nhận cả 3", cho một câu hỏi gồm ba ý: (1) không có dấu mộc, chữ bay xuống thành câu đầu truyện, tranh mở ra, trong 2,45 giây; (2) truyện hiện trước, ba nút và giờ chơi chỉ hiện khi đọc hết hoặc bấm Skip; (3) năm bức masterpiece không có mộc vàng; riêng ý này sau đó có câu trả lời khác, xem dòng 21. **Theo Jigsaw:** các phần còn lại của dòng này, trừ phần chữ bay (dòng 34) | S2-01 §8, S1-05 §4: dùng lại route `CompletionScreen`. UI-3 §2.2, §2.3, §2.4, S4-05 §3 C1, INSET-1 §0 mục 2, UI-3.1 §0.1 mục 4: dấu mộc, dòng "Time", hai nút ghim đáy bấm được từ khung đầu, 1,8 giây, chạm bất kỳ đâu là tới trạng thái cuối. UI-3.1 §2.1: hộp tranh nửa chiều cao, cuộn cùng truyện; hai cột chỉ khi ngang và thấp hơn 480 |
| 12 | Đủ chữ mà sai: "Almost. The plain pieces belong somewhere else." Dòng này ẩn trong lúc đang cầm một chữ. Trình đọc màn hình tự đọc khi dòng hiện ra, đúng cách S2-04 §6 đòi. Lời trong chat ngày 30/12/2026: "Nhận cả ba" | S2-01 §5, S2-04 §6: "Not quite — try rearranging", chỉ tắt khi bàn không còn đầy. WORDS-1 §1: giữ nguyên văn bản đó |
| 13 | **Đã theo luật ở phần nhãn:** "…, in word bank", "…, in your sentence, position k of n", hai nhóm "Word bank" và "Your sentence", "Puzzle completed" khi xong; chữ cuối vào ô mà bàn còn sai thì không đọc thêm, vì dòng báo tự đọc. Mọi chữ trong khay đều có nút cho trình đọc màn hình, theo thứ tự của khay; đọc tới chữ nào thì khay cuộn cho chữ đó hiện trọn. Đó là cách hiểu WORDS-1 §2.1 R4, không phải câu chữ của luật; chữ khuất hẳn chỉ có một dải 16 ở mép khay, chữ lộ một phần thì nút bằng phần nhìn thấy (khay Jigsaw thì khác: theo PLAY-1 §2.12, mảnh khuất không có nút, phải bấm hai mũi tên). **Còn lệch:** k và n đếm theo ô của câu, không theo số chữ đã xếp; ô trống có nhãn riêng; chữ đang chọn có thêm ", selected" ở cuối nhãn, như mảnh của màn Jigsaw; trạng thái đúng/chưa đúng đọc kèm; khi có chữ đang chọn thì ô trống có lời nhắc "put … here"; đọc lên cả khi đặt chữ, trả chữ và Hint; trên bàn đã đầy mà còn sai thì chữ sai có lời nhắc "change places with …", và đổi chỗ hai chữ bằng cách chạm thì có đọc lên, dù bàn vẫn còn sai (chưa có câu trả lời riêng; luật nói đầy mà sai thì không đọc thêm, nhưng dòng báo đang đứng yên nên người nghe sẽ không biết hai chữ đã đổi); chữ là hình vẽ có nút của trình đọc màn hình nằm trên, không phải `ElevatedButton`. `Artwork: <title>` chỉ có ở ảnh Preview, là ảnh chứ không phải nút, và lúc đó tên tranh có hai lần. Preview chỉ nhận giữ ngón tay, nên chạm đúp bằng TalkBack không mở được; nút của Jigsaw cũng vậy. **Khác Jigsaw:** màn Jigsaw chỉ đọc lên khi mảnh vào đúng ô và khi xong, và mảnh khuất trong khay không có nút. Lời trong chat ngày 30/12/2026: "Giữ cả năm" | S2-04 §6; WORDS-1 §2.5: khung tranh là nút "Artwork: <title>", tên chỉ có một lần; §0.6: không nhận tính năng chỉ người chạm được mới dùng được. S2-01 §10 và WORDS-1 §1: chip là `ElevatedButton` thật |
| 14 | Sound nằm trong Settings của menu ba gạch. Lời trong chat ngày 30/12/2026: "Nhận" | MENU-1 §2.5.1: một nút "Sound" trên AppBar của màn Words |
| 15 | Menu có Restart, hỏi lại trước khi xoá. Lời trong chat ngày 30/12/2026: "Nhận" | S2-01 §5: không có nút Clear/Reset |
| 16 | Chữ trong khay luôn chạm được từ 48, kể cả khi mảnh vẽ thấp hơn (thấp nhất 32). Ô trên bàn có thể thấp hơn: ở cỡ A23, thấp nhất 36 khi dọc (29 trong 125 bức có ô dưới 48) và 34 khi ngang (20 bức); máy nhỏ hơn thì thấp hơn nữa: 29 ở 360 × 640 không có thanh ba nút (có thanh thì 27), 26 ở 640 × 360, 25 ở 320 × 568, 18 ở 568 × 320. Cỡ chữ máy lớn làm bàn nhỏ đi một ít. **Theo Jigsaw:** ở lưới 36 mảnh, ô của màn Jigsaw cũng dưới 48: thấp nhất 39,5 khi dọc (37 bức) và 37,5 khi ngang (24 bức) | S2-01 §7: vùng chạm từ 48 ở cả hai vùng. WORDS-1 §2.1: không thu tranh theo cỡ chữ |
| 17 | Giờ chơi bắt đầu khi tranh đã hiện (hoặc đã báo lỗi); dừng khi mở menu, khi mở Sound và khi app xuống nền; ván dở thì cộng dồn. Như màn Jigsaw vintage, cùng một đồng hồ, nên giờ được ghi là giờ xếp thuần. Giờ Words cũ và mới nằm chung cột `best_time`, giữ số nhỏ hơn (như dòng E5). **Theo Jigsaw** | S2-01 §8: chạy ngay khi mở màn, không chờ tranh, tới lúc xếp đúng. MENU-1 §0.5 mục 1: mở Sound thì đồng hồ vẫn chạy. SAVE-1 §0.1 mục 6: không đổi ngữ nghĩa `best_time` |
| 18 | Kéo hoặc chạm để đặt chữ vào ô bất kỳ, đổi chỗ hai chữ, chữ đúng thì khoá. Hai chữ đọc giống nhau (có ở 76 trong 125 câu) thay nhau được; ở 33 câu hai chữ đó viết khác nhau, như "The" và "the", thì chữ đặt xuống lấy cách viết của ô (chưa có câu trả lời riêng). Engine E4 **không bị sửa**: ván vẫn dùng `Sentence` để tách chữ, `AnswerValidator` để lấy đáp án và xáo chữ; việc chấm từng ô nằm ở `words_game.dart`, không gọi `AnswerValidator.check` và không dùng `WordBoard`. Vì nằm ngoài `lib/engine` nên phần chấm này chưa được cổng tự động nào của luật chơi soi tới (cổng thuần Dart, cổng độ phủ 80%); nó chỉ có test riêng của màn Words. Chữ đúng thì khoá, còn mảnh đúng của màn Jigsaw vẫn nhấc lại được: đã nhận cùng dòng 1. **Theo Jigsaw:** cách chạm, đổi theo lời trong chat ngày 30/12/2026 ("Chạm giống Jigsaw"): chạm chữ để chọn, chạm lại để bỏ chọn, chạm chữ khác để đổi chọn; ô trống nhận chữ đang chọn; viền chọn trắng và xanh; bắt đầu kéo thì hết chọn; Hint đang sáng thì chạm vẫn vậy. **Khác Jigsaw:** (a) bàn đã đầy mà còn sai thì chạm chữ sai thứ hai là hai chữ đổi chỗ. Màn Jigsaw lúc đó chỉ đổi chọn, nên người không kéo được thì không xong được ván; màn này thêm bước đó để vẫn xong được bằng cách chạm và bằng trình đọc màn hình. Lúc đó, chạm đúp vào ô vừa nhận chữ thì lần chạm thứ hai bị bỏ qua, để không vô ý chọn chữ rồi đổi chỗ tiếp. Chỗ này chưa có câu trả lời riêng. (b) Hint sáng ô đầu tiên chưa đúng theo thứ tự câu và chữ của ô đó, cả khi khay đã hết mà còn chữ sai; màn Jigsaw sáng mảnh đầu tiên trong khay và hết khay thì thôi. Lời trong chat ngày 30/12/2026: "Giữ cả năm". **Riêng của Words:** chỗ đặt mã chấm; "Nhận cả bảy" | E4 §7, S2-01 §2, §7: màn dựng trên `WordBoard`, chạm chữ thì nối vào cuối hàng. S2-01 §5: chấm bằng `AnswerValidator.check`; §6: chữ hiện nguyên văn, chữ trùng phân biệt theo `index`. `harness/MUSE_STEPS.md` mục 1: luật chơi nằm trong `lib/engine` |
| 19 | Bàn cao 29 tới 54% cửa sổ ở cỡ A23 dọc, 29 tới 57% ở 390 × 844, 40 tới 69% ở tablet dọc, tuỳ tranh; tên ở trên bàn; khay dọc một hàng; màn nào rộng hơn cao thì ba cột; khay tự vẽ và tự cuộn. **Theo Jigsaw:** cách xếp bàn, khay và ba cột; mảnh trong khay cùng một cỡ và to đúng cỡ ô ngay khi nhấc, theo lời trong chat ngày 30/12/2026: "1 cùng cỡ" và "Anh chọn bản nhấc khỏi khay là to ngay nhé". Mảnh rộng 96 khi dọc (118 trong 125 bức ở cỡ A23) và 79 khi ngang (88 bức), cao nhiều nhất 48. Nó nhỏ hơn khi ô trên bàn nhỏ (84% ô), và rộng hơn, tới 110 (trần là 112), khi câu có chữ dài mà ở cỡ thường chữ đó sẽ dưới 13. Tablet và cỡ chữ máy lớn thì các số này lớn theo, nhưng cỡ chữ máy không làm mảnh rộng hơn ô. Chữ trong khay lớn nhất là 17. So với màn Jigsaw ở cỡ A23: dọc thì khay thấp hơn (18% cửa sổ so với 23%), bàn bằng hoặc to hơn (cạnh từ 100 tới 107%); ngang thì bàn bằng hoặc to hơn ở 111 bức, 14 bức còn lại từ 93%. **Khác Jigsaw:** chỗ đặt tên khi cầm dọc (dòng 10); khay ngang nới ra khi câu có chữ dài (cỡ A23: tới 273 thay cho 211, ở 36 bức), lấy nhiều nhất một phần mười bề rộng bàn; trên điện thoại nhỏ, khi mảnh trong khay rộng hoặc cao hơn ô thì hai màn làm khác nhau: màn này vẫn đưa mảnh về đúng cỡ ô, nên mảnh nhỏ lại khi nhấc (không bức nào ở cỡ A23; dọc: 6 bức ở 360 × 640, 19 khi có thanh ba nút, 67 ở 320 × 568; ngang: 25 ở 640 × 360, 109 ở 568 × 320), còn màn Jigsaw cầm ngang thì giữ cỡ trong khay, tới 1,5 ô. Hai chỗ sau chưa có câu trả lời riêng | WORDS-1 §0.4: khung tranh cao nhất 40% thân màn, cố định, kể cả tablet; §1: tên nằm dưới tranh; §2.1 R2, R3, R4: vùng chữ cuộn chiếm từ một phần ba, thấy ít nhất hai hàng chữ của Word bank ở 390 × 844, là một `SingleChildScrollView`; §2.3: hai cột theo đúng hàm `wordPlayUsesTwoColumns` (800 × 600 là một cột), cột tranh rộng 50% hoặc 55 tới 60% |
| 20 | Mọi nút chạm từ 48 như màn Jigsaw vintage: Preview, Hint, nút menu, mũi tên của khay, Skip, ba nút cuối truyện, ba phím Theme và các dòng menu. Các dòng menu nằm liền nhau, ba phím Theme cách nhau 6, vùng chạm của "Next painting" cách hai nút dưới nó 2 (nhìn thì cách 12). Như dòng H1. **Theo Jigsaw** | `harness/thresholds.yaml`, UI-4 §0.1 mục 3: nút từ 56, cách nhau từ 12 |
| 21 | Năm bức masterpiece (`a1p24`, `landmarks_1_24`, `landscapes_1_06`, `maps_1_24`, `space_1_24`) hoàn thành như mọi bức khác: không mộc vàng, không nghi thức riêng 2,8 giây. Chuông masterpiece vẫn kêu. Màn Jigsaw vintage cũng vậy (`VINTAGE-PLAY.md` mục 3, dòng D5). **Chỉ tạm thời: mộc vàng làm lại ở PR sau (mục 8).** Lời trong chat ngày 30/12/2026: "Làm lại mộc vàng" | UI-3.1 §0.5: nghi thức masterpiece áp cho cả hai đường hoàn thành, jigsaw và words; §2.4: mộc vàng trên màn hoàn thành; §2.5 |
| 22 | Chuông hoàn thành do màn chơi gọi, lúc chữ cuối vào ô; vẫn đúng một lần mỗi ván. Như dòng D6 của `VINTAGE-PLAY.md`. **Theo Jigsaw** | SOUND-1 §2.3.2: gọi khi màn hoàn thành mở ra, một chỗ duy nhất cho cả hai chế độ |
| 23 | Theme và Keep screen on có ở cả menu của app lẫn Settings trong ván, cùng một giá trị. Trong ván, ba phím ghi ngắn "Light", "Dark", "Default", và Keep screen on không có dòng chú thích. Màn Jigsaw vintage cũng vậy; dòng F1 mới ghi chỗ đặt. Lời trong chat ngày 30/12/2026: "Nhận", cho chỗ đặt trong Settings. **Theo Jigsaw:** nhãn ngắn và không có dòng chú thích | MENU-1 §0.2 Q2 (nói về Music và Sound Effects): một cài đặt một nơi; §2.7.2, UI-2 §0 mục 2: "Light mode", "Dark mode", "Default", không đổi nhãn; §2.11: có dòng chú thích |
| 24 | Màu riêng ở `lib/theme/vintage_words_palette.dart`, cộng bảng màu của màn Jigsaw vintage (dòng A5). Vạch của ô trống đạt 3,2 và 3,5 so với nền bàn (sáng, tối), tính từ mã màu; đo trên điểm ảnh vẽ ra là 3,1 và 3,4; đường kẻ ô nét đứt là của màn Jigsaw, chỉ 1,9 và 2,2. **Theo Jigsaw:** bảng màu ở tệp riêng, đường kẻ ô. **Riêng của Words:** mỗi ô trống có thêm một vạch để đặt chữ, mọi ô như nhau; màn Jigsaw chỉ có đường kẻ ô. Lời trong chat ngày 30/12/2026: "Nhận cả bảy". Không ô nào được đánh dấu là ô kế tiếp, vì chạm không đưa chữ vào một ô định sẵn; câu hỏi mà lời "Nhận cả bảy" trả lời không nhắc chỗ này | WORDS-1 §2.1: không token màu mới. UI-1 D1: một `ThemeExtension` cho mọi màu. `harness/thresholds.yaml`: viền khe bàn từ 3,0 |
| 25 | Xáo lại, nhiều nhất 60 lần, khi khay mở đầu bằng chữ đầu câu hoặc còn nhiều cặp chữ liền nhau như trong câu. **Riêng của Words.** Lời trong chat ngày 30/12/2026: "Nhận cả bảy" | S2-01 §11: xáo đúng một lần khi mở màn (`AnswerValidator.scramble`) |
| 26 | Cỡ chữ máy lớn: nhãn nút, tên tranh và dòng báo ngừng to ở 1,35 lần; số và chữ trong huy hiệu, số trên nút Hint thì không to theo máy. Chữ trên bàn và trong khay chỉ to lên khi ô và khay còn chỗ; ở vài cỡ màn, chữ nhỏ nhất còn nhỏ đi một chút (mục 5). Câu và truyện lúc hoàn thành to đủ theo máy. Như dòng H2. **Theo Jigsaw:** nhãn nút, tên tranh, huy hiệu và truyện. **Riêng của Words:** chữ trên bàn và trong khay. Lời trong chat ngày 30/12/2026: "Nhận cả bảy" | WORDS-1 §2.1: chữ to ra thì vùng chữ cuộn nhiều hơn. `harness/thresholds.yaml`: chữ 200% ở 320 |
| 27 | Test mới do chính phiên viết mã viết và khoá; có lần sửa rồi khoá lại trong cùng commit với mã. Bước này chưa có contract riêng, nên tên commit không có ID; hai commit `refactor` chuyển mã của màn Jigsaw sang tệp mới; không có ảnh mẫu để so (golden). Như dòng I2. **Riêng của Words:** đây là cách làm việc, không phải thứ thấy trên màn. Lời trong chat ngày 30/12/2026: "Nhận cả bảy" | `harness/MUSE_STEPS.md`: PR test đi trước, người viết mã không tự viết, sửa hay khoá test; commit kèm ID contract; không refactor ngoài phạm vi contract. S2-01 §9: có golden của màn Words |
| 28 | **Phông Fraunces cho chữ người chơi xếp**, câu ở đầu truyện, dòng "Almost…" và ghi chú của ván đầu. Theo mã dùng chung với Jigsaw thì số và chữ trong huy hiệu, "Time played", nút "Next painting" và tiêu đề Settings cũng là Fraunces (riêng số trong huy hiệu thì PLAY-1 §2.20 đã cho ở màn Jigsaw); "words" trong huy hiệu và "Time played" nghiêng giả lập (như dòng A4). Bản nháp web cũng vậy. **Đề xuất: giữ**, theo lời trong chat ngày 30/12/2026: "Giữ kiểu chữ" (lời chat không phải §0) | UI-1 D3: Fraunces chỉ cho tiêu đề màn, tên tranh, tiêu đề truyện; còn lại Atkinson Hyperlegible. `harness/spec.md`: Atkinson hoặc OpenDyslexic. `harness/ux_rubric.md`: chữ thân là Atkinson. PLAY-1 §2.20 (G): không nghiêng giả (luật cho huy hiệu Jigsaw) |
| 29 | **Mã màn này không dùng bộ lọc làm mờ (`MaskFilter.blur`).** Bóng dưới dải giấy của mỗi chữ là nhiều lớp màu phẳng lồng nhau. Lời trong chat ngày 30/12/2026: "Đổi luôn", cho cách vẽ đó. **Còn phải đo trên A23:** bóng đó vẫn vẽ lại từng khung khi kéo chữ, cuộn khay, khay dồn chỗ, chữ trượt về và chữ bay vào truyện; bóng dưới mỗi mảnh rời (`drawShadow`, màn Jigsaw cũng vẽ như vậy); và lúc tranh thấm lên mảnh, màn này dùng một lớp vẽ tạm (`saveLayer`) với mặt nạ chuyển màu (lúc hoàn thành, cả hai màn cùng có một lớp vẽ tạm khác). Khung truyện, hộp menu và ghi chú của ván đầu có bóng nhoè kiểu khác (`BoxShadow`) | S3-08 §5.1: cấm `saveLayer` trong painter của màn Jigsaw. WORDS-1 §7, UI-3 §2.3, UI-3.1 §0.1 mục 4 và SAVE-1 §8 cấm làm mờ trong các thư mục khác; test `UNIT-WJA-34` giữ điều đó cho thư mục của màn này |
| 30 | Không còn dòng "Tap the words below to build your sentence" và hai tiêu đề nhìn thấy "Your sentence", "Word bank" (chỉ còn trong trình đọc màn hình). Thay vào đó là một ghi chú trên bàn, chỉ hiện tới khi người chơi đặt chữ đầu tiên trong đời. Lời trong chat ngày 30/12/2026: "Nhận cả ba", cho lời nhắc ở ván đầu. **Theo Jigsaw:** không có tiêu đề trên bàn và khay | S2-01 §7: có dòng đó và hai tiêu đề. WORDS-1 §2.1: dòng đó là hành vi đã chốt. PLAY-1: hướng dẫn lần đầu là mục riêng, chưa có thiết kế duyệt |
| 31 | Mở bức đang dở thì hỏi "Continue / New game" ở màn chọn chế độ, cùng một hộp với ván Jigsaw, theo lời trong chat ngày 30/12/2026: "Hỏi như Jigsaw". Continue vào lại ván cũ; New game xoá đúng ván đó và chia ván mới, đủ ba Hint; đóng hộp thì không xoá, không mở gì. Số phần trăm trong hộp là số chữ đã vào đúng ô trên tổng số chữ của câu, làm tròn xuống. Hàng hỏng, hoặc câu đã đổi, thì bị xoá ngay lúc mở và chia ván mới. Các phần này theo SAVE-1 OP-3, §2.5 và §2.6. SAVE-1 §2.5 nói về lỗi khi giải mã hoặc dựng lại ván; ở đây lần đọc cơ sở dữ liệu báo lỗi, kể cả lỗi thoáng qua, cũng tính là hỏng (mục 8). **Theo Jigsaw:** cả hai đường mở ván Jigsaw trong `app.dart` cũng xoá ván khi lần đọc báo lỗi. **Còn lệch:** ván chưa có chữ nào trên bàn mà đã dùng Hint thì vẫn giữ một hàng (số Hint, thứ tự khay, giờ), mở lại không hỏi. **Theo Jigsaw:** màn Jigsaw cũng giữ số Hint đã dùng của ván chưa có mảnh nào, nhưng không giữ thứ tự khay và giờ | SAVE-1 §0.2 OP-7: không lưu ván rỗng. PLAY-1 §2.12: số Hint đã dùng thì phải nhớ |
| 32 | Kệ không biết có câu đang dở: thẻ Continue không trỏ tới, ô tranh không có huy hiệu % và không đọc "in progress". **Để PR sau (mục 8).** Lời trong chat ngày 30/12/2026: "Nhận, kệ để PR sau" | UI-4 §0.2 OP-1 và SHELF-VIS-1 §3 (T2, T6): theo bản lưu của SAVE-1. Các luật này viết cho ván Jigsaw. `harness/ux_rubric.md`: về lại bức gần nhất trong một chạm |
| 33 | Truyện có thêm câu vừa xếp ở đầu, chữ to hơn: 13 bức thì câu đó được tách khỏi truyện, 76 bức thì truyện còn được gạch chân chỗ có câu đó, 36 bức thì câu đó không có trong truyện. Trên truyện có thêm dòng "N WORDS · FINISHED" và dòng tên hoạ sĩ, năm. Lời trong chat ngày 30/12/2026: "Nhận cả ba", cho câu vừa xếp nằm đầu truyện và gạch chân trong truyện. **Theo Jigsaw:** dòng "N WORDS · FINISHED" (màn Jigsaw ghi "N PIECES · FINISHED") và dòng tên hoạ sĩ, năm | WORDS-1 §1: truyện và bố cục của `CompletionScreen` giữ nguyên. UI-3 §2.2: tranh, tên, truyện, giờ. S4-05 §3 C2: truyện là một khối đọc riêng |
| 34 | Nghi thức hoàn thành là chữ bay vào truyện, tranh mở ra và huy hiệu ánh lên, thay ba lớp ép phẳng, dấu mộc, lật trang. Mũi tên nhắc cuộn nhấp nhô mãi tới khi đọc hết truyện hoặc bấm Skip. Bật giảm chuyển động thì giờ và ba nút vẫn chờ đọc hết hoặc Skip. **Không có thang ba nấc để bớt hiệu ứng khi đo thấy chậm, và chưa có bài đo độ mượt** cho màn này. Lời trong chat ngày 30/12/2026: "Nhận cả 3", cùng câu trả lời ở dòng 11, ý (1): chữ bay vào truyện và tranh mở ra. **Theo Jigsaw:** các phần còn lại của dòng này | UI-3 §2.3: ba lớp; không animation lặp; bật giảm chuyển động hoặc trình đọc màn hình thì hiện trạng thái cuối ngay từ khung đầu; thang ba nấc, hạ bằng một hằng trong mã khi bài đo trượt; §6: bài đo PERF-04. UI-3.1 §0.5: bài đo PERF-05 |
| 35 | Lúc hoàn thành, trình đọc màn hình đọc cả tên tranh và giờ. Khi không bật trình đọc màn hình, "Completed" và truyện chưa có trong cây semantics (phần dành cho trình đọc màn hình) 0,3 giây đầu. Khi bật, ba nút có ngay nhưng nhận bấm sau 0,8 giây. Từ một giờ trở lên, giờ ghi "1:02:05". **Theo Jigsaw** | UI-3 §2.2: tên và giờ nằm trong `ExcludeSemantics`, mọi nội dung có trong cây từ khung đầu, nút bấm được từ khung đầu. S1-05 §4: số phút là tổng số phút |
| 36 | Bức đã xong được ghi nhận mà không chờ: màn hoàn thành chạy ngay. (Ghi hỏng thì chỉ có dòng log, đúng như luật.) Như dòng D1. **Theo Jigsaw** | S2-01 §8, S1-05 §4, UI-3 §3: ghi xong, hoặc báo lỗi, rồi mới sang màn hoàn thành |
| 37 | Giao diện tối vẫn có mặt sáng: mặt sau mảnh, dải giấy của chữ, ghi chú của ván đầu, huy hiệu đếm và hai phím ngà lúc hoàn thành; lòng khay và nền giấy của tranh hơi quá trần (0,040 và 0,031). **Theo Jigsaw:** huy hiệu, phím ngà, lòng khay và nền giấy của tranh. **Riêng của Words:** mặt sau mảnh, dải giấy của chữ, ghi chú của ván đầu. Lời trong chat ngày 30/12/2026: "Nhận cả bảy" | `harness/thresholds.yaml`, UI-2 §0 mục 3: nền tối có độ sáng từ 0,03 trở xuống. Chưa rõ luật này có tính mảnh, giấy và phím là nền không |
| 38 | Ba chỗ tương phản thấp ở nút dùng chung với Jigsaw: số trên nút Hint 3,6; phím Theme đang chọn 6,3; viền nút Skip 1,7 (sáng) và 1,9 (tối). **Theo Jigsaw:** khi sửa thì sửa cả hai màn | `harness/thresholds.yaml`: chữ nhỏ từ 7,0, viền nút từ 3,0 |
| 39 | Tranh lỗi, không tải được thì mỗi mảnh đúng hiện một màu, vẫn chơi hết được; màu đó tính ngay trong `words_art.dart`. **Theo Jigsaw** | WORDS-1 §2.1: khung giấy rỗng. UI-1 D1, D2: mọi màu nằm trong `lib/theme/` |
| 40 | **Cơ sở dữ liệu lên schema 3**, chỉ thêm bảng `words_in_progress`; bảng cũ và dữ liệu cũ không đụng tới. Máy nào cài bản này cũng có bảng đó, kể cả khi công tắc tắt (bảng để trống), nên dòng này phải ký trước khi gộp, không chờ tới lúc bật công tắc. Từng chỗ phải sửa trong luật, test và cổng nằm ở mục 3.1. Lời trong chat ngày 30/12/2026: "Nhận", cho việc Words lấy số 3, còn PR #196 lấy số 4 nếu vào sau | SAVE-1 ghim schema 2; PLAY-1 §2.12 (bản sửa luật) để schema 3 cho PR #196. Kê từng chỗ ở mục 3.1 |

Vì báo đúng ngay (dòng 1), người chơi thử lần lượt từng chữ sẽ ra đáp án, giống Jigsaw.

Nếu chủ dự án nhận hướng này thì các luật trên cần bản sửa luật (erratum) trước khi bật công tắc cho người chơi. Riêng dòng 40 cần trước khi gộp:
gộp mã khi công tắc còn tắt thì người chơi không thấy gì khác, nhưng trên máy họ cơ sở dữ liệu lên schema 3 với một bảng trống.

### 3.1 Cần chữ ký của chủ dự án trước khi gộp: schema 3

Đã chọn trong chat ngày 30/12/2026, chưa phải §0: **Words lấy schema 3, PR #196 vào sau và lấy schema 4.** PR này không sửa tệp luật nào; các câu dưới đây
còn nguyên trong luật cho tới khi có bản sửa luật được ký. Nếu #196 vào `main` trước thì hai số đổi chỗ, và phải hỏi lại chủ dự án.

| # | Chỗ ghim | Câu hiện tại | PR này |
|---|---|---|---|
| a | SAVE-1 §0.2 OP-6, nhắc lại ở §1.4 và §7 | "bảng mới `in_progress` + schemaVersion 2 + migration cộng thêm" | Giữ nguyên bảng và cách thêm; số lên 3 vì có thêm một bảng, cũng chỉ cộng thêm |
| b | SAVE-1 §2.8 | `schemaVersion => 2`; `onUpgrade` chỉ có bước `from < 2` | 3; thêm bước `from < 3` tạo `words_in_progress` |
| c | SAVE-1 §1.5 và §2.8, ca đã khoá `UNIT-DB-15` (`test/data/app_database_test.dart`) | `schemaVersion` bằng 2 | Bằng 3. Chỉ đổi con số, tên ca và chú thích |
| d | SAVE-1 §4, ca đã khoá `SAV1-T1-07` (`test/data/in_progress_dao_test.dart`) | `user_version` bằng 2, đọc hai lần | Bằng 3, cả hai lần. Chỉ đổi con số, tên ca và chú thích |
| e | SAVE-1 §8, cổng `tool/check_e_step.sh SAVE-1` | `schemaVersion` trong `app_database.dart` bằng 2 | Cổng tìm số 3. Các bước kiểm khác giữ nguyên |
| f | PLAY-1 §2.12, bản sửa luật ngày 26/12/2026. Nơi lưu số gợi ý ở đó đã được ký (§0 `8110500152`, mục 7) | "PR #196 (schema 3, cột `hints_used`)", "migration lên schema 3", "một thay đổi schema duy nhất cho cả hai đường" | #196 lên schema 4, và có hai lần đổi schema: lần này cho Words, lần của #196 cho cả hai đường chơi Jigsaw. Phần còn lại của đoạn đó giữ nguyên |
| g | `harness/MUSE_STEPS.md` mục 2, bước SAVE-1 | "`schemaVersion` 2 + migration cộng thêm"; "UNIT-DB-15 sửa literal schemaVersion 1 → 2" | Số 3, như dòng a và c |
| h | `harness/MUSE_STEPS.md` mục 5, danh sách "còn mở" | Hai việc phải hỏi: "Đổi schema drift sau khi đã phát hành" và "Mọi thay đổi với file test hoặc ngưỡng" | Có cả hai việc: đổi schema, và đổi hai tệp test đã khoá (dòng c, d). Cần câu trả lời của người mà danh sách đó ghi tên, là một người khác với người ký §0 |

Chữ ký phải nêu đủ các chỗ trên và head được ký. S1-02 §7 còn ghi `schemaVersion == 1`, đã được SAVE-1 §1.5 thay từ trước; UI-4 chỉ nhắc số 2 khi tả mã.
`VINTAGE-PLAY.md` (dòng G3 và mục 17.18) không phải luật, nhưng cũng ghi schema 3 là của #196; sửa cùng lúc với bản sửa luật. Chú thích của
`vintage_hint_count.dart` về #196 đã viết theo lựa chọn này.

## 4. Khác bản nháp web ở đâu

Chỗ nào bản nháp và màn Jigsaw trong app không giống nhau, cảm giác chơi theo **mã Jigsaw**, bố cục và nghi thức hoàn thành theo **bản
nháp**.

- Cỡ nút, huy hiệu, tên tranh, truyện và dòng tên hoạ sĩ ("Vincent van Gogh · 1889") là của màn Jigsaw trong app, nên to hơn trong
  bản nháp một chút.
- Nút mũi tên của khay, cuộn, vuốt và lúc khay dừng: theo mã Jigsaw.
- Chạm: bản nháp chạm một lần là chữ vào ô có vạch đồng; ở đây chạm chữ để chọn rồi chạm ô, và không có vạch đồng (dòng 18, 24).
- Mảnh trong khay cùng một cỡ; bản nháp để rộng theo chữ (dòng 19).
- Câu mở đầu bằng "The" mà trong câu có "the": Hint chỉ đúng "The".
- "Next painting" có thể mở màn chọn chế độ của bức masterpiece chưa giải, hiện rõ tranh và tên; với người chưa mua, bức thứ ba thì mở Store.
  Như màn Jigsaw vintage.
- Bấm "Words" rồi bấm Back của máy ngay trong lúc app đọc câu dở (vài phần nghìn giây) thì ván vẫn có thể mở ra. Màn Jigsaw cũng vậy.
- Ghi chú của ván đầu ẩn đi khi đang cầm, hoặc đã chọn, một chữ.
- Màn dọc rất thấp (nửa màn, vài bức ở 360 × 640) mà chữ trên bàn sẽ nhỏ hơn 10: tên tranh lên cạnh nút menu để bàn to ra. Ở cỡ A23 và
  điện thoại thường, tên luôn nằm hẳn dưới nút menu.
- Rời ván rồi vào lại, nếu trên bàn đã có chữ, thì hỏi "Continue / New game" ở màn chọn chế độ, bằng hộp của ván Jigsaw (dòng 31).

## 5. Chữ nhỏ nhất, trên cả 125 bức

Tính bằng hàm bố cục, với hình dạng thật của từng tranh và đúng kiểu chữ của màn trong app (`WID-WJA-60` giữ hai bên bằng nhau). Số trong ngoặc là ở cỡ chữ máy 130 hoặc 200%, chỗ nào nhỏ hơn.
Mỗi số trong bảng là mức mà test `words_layout_test.dart` khoá: số thật, làm tròn xuống 0,1.

| Màn | Trên bàn | Trong khay |
|---|---|---|
| Cỡ A23, dọc | 15,3 | 13,0 |
| Cỡ A23, ngang | 13,6 | 13,0 |
| 390 × 844 | 15,6 | 13,0 |
| 360 × 640 có thanh ba nút | 10,1 (10,0) | 13,0 |
| 640 × 360 | 9,5 | 10,7 (10,6) |
| Tablet 800 × 1280 và 1280 × 800 | 27 | 20,8 và 16,2 |
| Máy gập mở ra, ngang 841 × 673 | 17,4 | 11,9 |

Điện thoại rất nhỏ cầm ngang (568 × 320) còn 6,0 trên bàn và 9,8 (9,2) trong khay: chơi được nhưng khó đọc. Đó là chữ dài nhất của bức khó
nhất, đa số chữ to hơn.

## 6. Đã thử và chưa thử

**Đã thử, trên máy tính.** Test mới ở `test/features/vintage_words/`:

- luật ván, lưu và khôi phục cho cả 125 câu;
- bảng `words_in_progress` trên tệp cơ sở dữ liệu thật: đọc lại đủ từng trường; nâng cấp từ tệp schema 1 và schema 2 không mất hàng nào;
  tệp bị đóng lại số 2, như bản cũ làm khi mở nó, rồi mở bằng bản mới thì ván vẫn còn (test chỉ đổi con số trong tệp, chưa chạy bản cũ
  thật). Các ca này ở `test/data/words_in_progress_dao_test.dart`;
- các con số của tệp này lấy từ dữ liệu game, ảnh thật, bố cục hai màn và mã màu: `words_numbers_test.dart` tính lại các số ở mục 1 và ở dòng 7, 10,
  16, 18, 19, 21, 24, 37, 38. Số 13, 76, 36 (dòng 33) ở `UNIT-WJA-25`, bảng ở mục 5 ở `UNIT-WJA-15`. Dữ liệu hay bố cục đổi thì các ca này đỏ, và phải
  viết lại các dòng đó. Các giới hạn ghi sẵn trong mã ở dòng 16 và 19 (cao từ 32 tới 48, trần 112, 84% ô, cỡ chữ 13, một phần mười bề rộng bàn) do `UNIT-WJA-37`, `38` và `39`
  giữ; "1,5 ô" là hằng `kVintageMaxDragScale` của màn Jigsaw. Tương phản đo trên điểm ảnh, độ lệch của bóng mới so với bóng làm mờ và 555 cặp ảnh là số
  đo một lần khi làm, test chỉ giữ mức tối thiểu hoặc không giữ;
- bố cục của cả 125 bức ở 25 cỡ cửa sổ, gồm bốn bề rộng 320, 390, 834, 1112 của harness; cỡ chữ máy 100, 130 và 200%;
- tên tranh vẽ ra của cả 125 bức: không chữ nào bị ngắt đôi, dòng chủ đề và dòng đếm chữ đủ;
- chơi: kéo, chạm (chọn, bỏ chọn, đổi chọn, chạm đúp), đổi chỗ, trả về, Hint, Preview, menu, Restart, âm thanh, nút Back của máy, xoay giữa chừng, Reduce Motion;
  đồng hồ dừng khi mở tấm Sound và khi app xuống nền; khay xáo lại khi còn nhiều cặp chữ liền nhau;
- viền chọn và viền Hint không che nét nào của chữ dài, trong khay và trên bàn, so trên điểm ảnh vẽ ra;
- trình đọc màn hình: chơi hết một câu ở tablet và ở cỡ A23 dọc, ngang; đi hết 22 chữ của câu dài nhất, tới chữ nào thì chữ đó hiện trọn;
- chữ máy 200% ở 320 × 568, 568 × 320 và cỡ A23 (dọc, ngang), qua mười trạng thái từ ghi chú đầu tới hết truyện: không có lỗi tràn bố cục;
- mọi nút có hành động chạm trong trình đọc màn hình đều có nhãn (Preview chỉ nhận giữ ngón tay nên bài này không kiểm); sáng và tối
  đọc giống nhau, cùng chỗ; cũng qua mười trạng thái đó, ở cỡ A23 (dọc, ngang) và tablet dọc;
- tương phản của dòng "Almost…" trên gỗ và của vạch ô trống, sáng và tối, đo trên điểm ảnh vẽ ra: 7,6 và 3,1 (sáng), 11,5 và 3,4 (tối);
- bóng dưới chữ: không tệp nào của màn này dùng bộ lọc làm mờ (`MaskFilter`, `ImageFilter`…); bóng mới so với bóng làm mờ cũ lệch nhiều nhất 8 trên 255 ở mẫu thử;
- hoàn thành: thứ tự chữ bay, chỗ chữ đáp, Skip, cuộn, xoay giữa chừng, Play again; chuông nào kêu cho bức masterpiece và bức thường; tên tranh và
  giờ mà trình đọc màn hình đọc được, và lúc ba nút bắt đầu nhận bấm;
- cả app với cơ sở dữ liệu thật: công tắc tắt và bật, ghi nhận bức đã xong, rời ván rồi quay lại, Next painting;
- hộp "Continue / New game": Continue, New game, đóng bằng nút Back và bằng cách chạm ra ngoài; hàng hỏng và câu đã đổi thì bị xoá; ván chỉ
  mới dùng Hint thì không hỏi mà Hint vẫn còn trừ.

**Chưa thử**

- Chưa chạy trên điện thoại thật nào; CI chỉ dựng APK và AAB với công tắc này tắt. Rung, độ trễ của tiếng và độ mượt đều chưa biết.
- Chưa nghe bằng TalkBack thật, mới kiểm nhãn và thứ tự.
- Chưa có bài đo hiệu năng cho màn chơi và lúc hoàn thành (dòng 34), chưa có ảnh golden (dòng 27).
- Chưa thử lúc nâng cấp mà máy hết chỗ. Theo mã thì không mất dữ liệu, nhưng lần mở đó mọi lần đọc đều hỏng và kệ báo lỗi, tới khi mở lại
  app lúc máy đã có chỗ. Lần nâng cấp từ schema 1 lên 2 cũng vậy.
- Phòng Game design đã soát PR này ở bốn head: `c28efc5` (comment `8202581671`), `938b59e` (`8205356478`), `72b48fb` (`8207804303`) và `798185a`
  (`8214922666`, CHỈNH: một điểm chặn về tên người, không lỗi chặn trong mã). Các lượt đọc trên máy của phiên Words không thay cho các bài soát đó. Phần
  sửa sau `798185a` có một lượt đọc độc lập trên máy; các chỗ sửa theo lượt đó chưa ai đọc lại, và phòng Game design chưa soát phần nào.

## 7. Chồng với PR đang mở

Xây trên `main` ở `82c5530`, đã có PR #216. Gộp thử ngày 30/12/2026 với đúng các head ghi kèm; PR nào còn đổi thì gộp thử lại:

- **#212 (`cd933f0`):** đụng ở `harness/tests.lock` và một chỗ ở `vintage_play_screen.dart`: dòng "Back to Home" của menu, trong PR này nằm ở
  `vintage_menu.dart`. Sửa bằng `menuBackToHome() => _backToHome();`. #212 có hai lối ra (về Home, về Gallery) thì màn Words cũng nên dùng.
  `words_shell_test.dart` phải đổi đường vào tranh: mở "Collection Archive" rồi chạm `wall-tile-<id>`, thay cho `puzzle-card-<id>`. Làm vậy
  thì `dart analyze` sạch, test của màn Words, của `test/data/` và `vintage_shell_test.dart` đạt; chưa chạy cả bộ test trên bản gộp thử đó.
- **#196 (`8a1ea17`):** ngoài ba tệp mà #196 đã đụng với `main` (`harness/tests.lock`, `lib/app.dart`, `unlock_flow_test.dart`), đụng thêm
  bốn tệp vì mã của cả hai cùng ghi schema 3: `app_database.dart`, `app_database_test.dart`, `in_progress_dao_test.dart` và
  `check_e_step.sh`. #196 lên schema 4 (mục 3.1) thì mã của nó phải sửa: bước thêm cột `hints_used` ở đó chỉ chạy cho máy đang ở schema 2,
  trong khi máy ở schema 3 cũng cần. Máy ở schema 1 thì bảng `in_progress` được tạo mới đã có cột đó, không thêm lần nữa. Cần test nâng cấp từ
  cả 1, 2 và 3.
- **Khi thử trên máy thật:** đừng mở lần lượt bản thử của #196 và bản này trên cùng một máy khi mã của cả hai còn ghi số 3, vì bản sau sẽ không thấy bảng
  hay cột của mình. Cài bản kia xong thì xoá dữ liệu của app trong Cài đặt của máy rồi mới mở (mất hết tiến độ trên máy đó). Chỉ gỡ rồi cài lại
  có thể chưa đủ: app để sao lưu của Android ở mức mặc định, tệp cũ có thể được trả về.
- **#192 (`92dfa31`):** ngoài `harness/tests.lock`, đụng thêm `app_database_test.dart` và `in_progress_dao_test.dart`, cùng lý do.
- **#211, #213, #217:** không đụng. Ba PR này chỉ sửa tài liệu và luật, không tệp nào trùng với tệp của PR này, nên không cần ghi head. Khi năm bức thay ở
  #213 vào `content/manifest.json` thì câu, truyện và hình dạng tranh đổi: chạy lại test của màn này, `words_numbers_test.dart` sẽ chỉ ra số nào trong tệp
  này phải viết lại.

## 8. Để PR sau

- **Kệ báo bức có câu đang dở** (dòng 32): thẻ Continue, huy hiệu trên ô tranh và lời đọc "in progress" cho Words. Làm trước khi bật công tắc
  cho người chơi. Bảng `words_in_progress` đã có ngày ghi (`updated_at`) để kệ chọn ván mới nhất.
- **Mộc vàng cho năm bức masterpiece** (dòng 21): làm lại cho cả màn Jigsaw và màn Words, trong một PR riêng sau PR này. Làm bản nháp trên
  web để xem trước.
- **Hộp "Continue / New game":** là hộp có sẵn của game (`continue_game_dialog.dart`), dùng chung với ván Jigsaw. Khi điện thoại cầm ngang ở cỡ A23, số phần
  trăm chạm vào hàng nút; nút vẫn bấm được. PR này không sửa hộp đó. Bản vẽ lại sẽ nằm ở một PR riêng cho cả hai màn, chưa mở; nếu bản đó bỏ số phần trăm
  thì dòng 31 và `words_shell_test.dart` phải sửa theo.
- **Lỗi đọc thoáng qua đang xoá ván dở** (dòng 31): chỉ nên xoá khi dữ liệu hỏng thật, còn lần đọc báo lỗi thì giữ hàng lại để lần sau đọc.
  PR này giữ như màn Jigsaw, theo lời trong chat "Cứ bên jigsaw sao bên này làm y vậy". Nếu sửa thì sửa một lần cho cả hai màn.

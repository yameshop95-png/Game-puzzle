# WORDS-JIGSAW-APP: màn Words chơi như Jigsaw, mã trong app (bản nháp, sau công tắc)

**Trạng thái:** bản nháp để Paul soát. Mã này dựng lại bằng Flutter bản nháp web ở PR #217
(`docs/proposals/WORDS-JIGSAW/`), theo lời trong chat ngày 29/12/2026: "Làm tiếp vào app". Lời chat không phải §0 và không phải lời
duyệt đưa vào game. Không contract nào bị sửa, không test đã khoá nào bị sửa.

Mã nằm sau một công tắc riêng, **mặc định tắt**. Không bật thì "Words" mở đúng màn và màn hoàn thành của game hôm nay, trang Sound vẫn
có dòng "Jigsaw mode only".

```
flutter run --dart-define=PAPERFOX_VINTAGE_WORDS=true
```

Công tắc này tách khỏi `PAPERFOX_VINTAGE_PLAY` của màn Jigsaw: bật cái nào chỉ đổi màn đó, bật cả hai cũng được. Bản AAB đang bật
`PAPERFOX_VINTAGE_PLAY` cho tester **không** kéo màn Words này theo.

"Cỡ A23" trong tệp này là cửa sổ 384 × 729 (dọc) và 784,7 × 359,8 (ngang) dựng trong test. Chưa số nào đo trên máy thật.

## 1. Có gì

- Tranh cắt thành lưới mảnh vừa đủ chỗ cho mọi chữ trong câu, mỗi chữ ở mặt sau một mảnh. Đặt đúng chữ thì mảnh đó hiện hình, chữ
  khoá lại. Đặt sai thì im lặng, mảnh vẫn là bìa trơn. Lưới thừa ô (78 trong 125 bức) thì ô thừa là mảnh tranh nằm ngửa sẵn.
- Kéo chữ, hoặc chạm một lần: chữ vào ô có vạch đồng. Chạm ô trống để chọn ô khác, chạm chữ sai trên bàn để trả về khay.
- Màn dọc: khay một hàng cuộn ngang. Màn ngang: hai cột cuộn dọc, rộng thêm khi câu có chữ dài.
- Hint ba lần mỗi ván: sáng ô đúng và chữ của ô đó 1,6 giây, khay tự cuộn tới chữ; chạm chữ đang sáng thì nó vào đúng ô đang sáng, kể cả
  khi ô đó đang có chữ sai. Preview: giữ để xem cả bức.
- Đặt đúng thì gọi `SoundService.playPlace()` như Jigsaw: Haptic (một nhịp 60 ms), Chime, hoặc Off, theo trang Sound.
- Hoàn thành: 2,45 giây như màn Jigsaw vintage. Các chữ rời tranh theo thứ tự đọc, thành câu mở đầu truyện. Skip hiện sẵn, thời gian chơi
  chỉ ở cuối truyện. Truyện mở đầu bằng chính câu đó (13 bức) thì không lặp lại; câu nằm giữa truyện (76 bức) thì được gạch chân; 36 bức
  không có câu đó trong truyện.
- Câu dở được giữ: một hàng trong bảng `settings` cho mỗi bức (`vintage_words_game/<id>`), cộng một hàng chung nhớ rằng ghi chú của ván
  đầu đã đọc (`vintage_words_told`). **Không đổi schema.** Câu đã đổi, hoặc hàng hỏng, thì chia ván mới.

## 2. Dùng chung mã với màn Jigsaw

Phần nhấc, kéo, hút vào ô, trượt về, khay dồn chỗ, cuộn và vuốt khay là **cùng một mã**, không phải bản chép. Để dùng chung, các phần
đó chuyển từ `vintage_play_screen.dart` sang tệp riêng: `vintage_hand.dart`, `vintage_menu.dart`, `vintage_name.dart`,
`vintage_chrome.dart`, và một phần của `vintage_board_painter.dart`, `vintage_layout.dart`, `vintage_badge.dart`.

Màn Jigsaw không đổi. Đã kiểm bằng ba cách:

- Mọi test của màn vintage chạy lại và đạt, không sửa test nào.
- 555 cặp ảnh của màn Jigsaw trước và sau (mười hai cỡ màn, sáng và tối; lúc chơi, Hint, menu, Settings, đang cầm mảnh, từng khung của
  màn hoàn thành), so trung bình từng ô 4 × 4 điểm ảnh: lệch nhiều nhất 1 trên 255 ở vài ảnh, còn lại giống hệt.
- Một lượt soát độc lập so mã cũ và mới từng hàm.

## 3. Chỗ lệch luật, tất cả chờ Paul quyết

Có 27 dòng. Dòng 1 tới 20 theo số thứ tự ở mục 3 của `docs/proposals/WORDS-JIGSAW/README.md` (PR #217). Dòng 21 tới 27 thêm vào sau bài
soát PR #218 (comment `8202581671`) và một lượt đối chiếu lại từng contract. Cột giữa là trạng thái trong app. Các luật ở
`harness/contracts/`.

**Đọc trước dòng 21:** bật công tắc thì năm bức masterpiece không có mộc vàng và nghi thức riêng khi chơi Words.

| # | Trong app | Luật hiện tại |
|---|---|---|
| 1 | Báo đúng ngay từng chữ | S2-01 §5: chưa đủ chữ thì không kiểm, không nhuộm đúng/sai từng chữ. SOUND-1 §0.2 Q6 |
| 2 | Đúng một chữ thì rung một nhịp 60 ms | SNAP-1 §2.1, §4 ca 1: Words không rung. MENU-1 §0.1 mục 4 |
| 3 | Đúng một chữ thì có tiếng tích | SOUND-1 §0.1 mục 4, §0.2 Q6, §2.3.3 |
| 4 | Bỏ dòng "Jigsaw mode only" ở trang Sound và bảng Sound trong ván, **chỉ khi bật công tắc** | MENU-1 §2.4.2: có dòng đó, đúng nguyên văn |
| 5 | Tranh thấm lên mảnh trong 0,42 giây khi đặt đúng | SNAP-1 §0 mục 1: không phản hồi mới nào khác. MENU-1 §0.1 mục 7 |
| 6 | Tranh chỉ hiện dần; xem cả bức bằng Preview; không có phóng to | WORDS-1 §2.1, §2.2, §2.3 |
| 7 | Bức `focal_crop` bị cắt lúc chơi; Preview và lúc hoàn thành hiện cả bức | WORDS-1 §2.1: không cắt hình trong mọi trường hợp. CROP-1 §2.7 và PLAY-1 §2.8: Words hiện `contain` toàn tranh |
| 8 | Có Preview, Hint, huy hiệu đếm chữ, khay mảnh, menu ba gạch; không có AppBar | S2-01 §7 tả bố cục khác. MENU-1 §3: menu đầy đủ trong ván ngoài phạm vi, ngoại lệ chỉ cho màn Jigsaw vintage |
| 9 | Giữ câu dở, trong bảng `settings` | S2-01 §5: không lưu tiến độ dở dang. SAVE-1 §0.1 mục 2 |
| 10 | Tên tranh luôn hiện đủ | WORDS-1 §2.1 R1: tối đa hai dòng, dài hơn thì cắt |
| 11 | Hoàn thành ngay trên màn chơi, như màn Jigsaw vintage: không mở `CompletionScreen`, không có dấu mộc, 2,45 giây. Truyện hiện trước; ba nút (Next painting, Back to themes, Play again) và dòng "Time played" hiện khi đọc hết truyện hoặc bấm Skip. Chỉ nút Skip bỏ qua. Play again chơi lại ngay trên màn | S2-01 §8, S1-05 §4: dùng lại route `CompletionScreen`. UI-3 §2.2, §2.3, S4-05 §3 C1, UI-3.1 §0.1 mục 4: dấu mộc, dòng "Time", hai nút ghim đáy bấm được từ khung đầu, 1,8 giây, chạm bất kỳ đâu là bỏ qua |
| 12 | Đủ chữ mà sai: "Almost. The plain pieces belong somewhere else." Trình đọc màn hình đọc lên khi dòng hiện ra, đúng cách S2-04 §6 đòi | S2-01 §5, S2-04 §6: "Not quite — try rearranging" |
| 13 | **Đã theo luật ở phần nhãn:** "…, in word bank", "…, in your sentence, position k of n", hai nhóm "Word bank" và "Your sentence", "Puzzle completed" khi xong. Mọi chữ trong khay đều có nút cho trình đọc màn hình, theo thứ tự của khay; đọc tới chữ nào thì khay cuộn cho chữ đó hiện trọn (khay Jigsaw thì khác: theo PLAY-1 §2.12, mảnh khuất không có nút, phải bấm hai mũi tên). Còn lệch: k và n đếm theo ô của câu, không theo số chữ đã xếp; ô trống có nhãn riêng; trạng thái đúng/chưa đúng đọc kèm; đọc lên sau mỗi lần đặt chữ; `Artwork: <title>` chỉ ở ảnh Preview; chữ là hình vẽ có nút của trình đọc màn hình nằm trên, không phải `ElevatedButton` | S2-04 §6; WORDS-1 §2.5; S2-01 §10 và WORDS-1 §1: chip là `ElevatedButton` thật |
| 14 | Sound nằm trong Settings của menu ba gạch | MENU-1 §2.5.1: một nút "Sound" trên AppBar của màn Words |
| 15 | Menu có Restart, hỏi lại trước khi xoá | S2-01 §5: không có nút Clear/Reset |
| 16 | Chữ trong khay luôn chạm được từ 48. Ô trên bàn có thể thấp hơn: ở cỡ A23, thấp nhất 36 khi dọc (29 trong 125 bức có ô dưới 48) và 33 khi ngang (45 bức). Cỡ chữ máy lớn làm bàn nhỏ đi một ít | S2-01 §7: vùng chạm từ 48 ở cả hai vùng. WORDS-1 §2.1: không thu tranh theo cỡ chữ |
| 17 | Giờ chơi bắt đầu khi tranh đã hiện (hoặc đã báo lỗi); dừng khi mở menu, khi mở Sound và khi app xuống nền; ván dở thì cộng dồn. Như màn Jigsaw vintage, cùng một đồng hồ, nên giờ được ghi là giờ xếp thuần | S2-01 §8: chạy từ `initState`, không chờ tranh, tới lúc xếp đúng. MENU-1 §0.5 mục 1: mở Sound thì đồng hồ vẫn chạy |
| 18 | Đặt chữ vào ô bất kỳ, đổi chỗ hai chữ, chữ đúng thì khoá. Engine E4 **không bị sửa**: ván vẫn dùng `Sentence` để tách chữ, `AnswerValidator` để lấy đáp án và xáo chữ; việc chấm từng ô nằm ở `words_game.dart`, không gọi `AnswerValidator.check` | E4 §7, S2-01 §7: chạm chữ thì nối vào cuối hàng. S2-01 §5: chấm bằng `AnswerValidator.check` |
| 19 | Bàn cao 33 tới 50% màn ở cỡ A23 dọc, tuỳ tranh; tên ở trên bàn; khay dọc một hàng; màn ngang ba cột; khay tự vẽ và tự cuộn | WORDS-1 §0.4: khung tranh từ 40% trở xuống, cố định; §1; §2.1 R2, R3 và R4 (vùng chữ là một `SingleChildScrollView`); §2.3 |
| 20 | Preview, Hint cao 48, nút menu và các dòng menu như màn Jigsaw vintage | `harness/thresholds.yaml`: nút từ 56, cách nhau từ 12 |
| 21 | Năm bức masterpiece (`a1p24`, `landmarks_1_24`, `landscapes_1_06`, `maps_1_24`, `space_1_24`) hoàn thành như mọi bức khác: không mộc vàng, không nghi thức riêng 2,8 giây. Chuông masterpiece vẫn kêu. Màn Jigsaw vintage cũng vậy (`VINTAGE-PLAY.md` mục 3, dòng D5). **Đề xuất: giữ giống Jigsaw** | UI-3.1 §0.5: nghi thức masterpiece áp cho cả hai đường hoàn thành, jigsaw và words; §2.4: mộc vàng trên màn hoàn thành; §2.5 |
| 22 | Chuông hoàn thành do màn chơi gọi, lúc chữ cuối vào ô; vẫn đúng một lần mỗi ván. Như dòng D6 của `VINTAGE-PLAY.md` | SOUND-1 §2.3.2: gọi trong `CompletionScreen.initState`, một chỗ duy nhất cho cả hai chế độ |
| 23 | Theme và Keep screen on có ở cả menu của app lẫn Settings trong ván, cùng một giá trị. Như dòng F1 | MENU-1 §0.2 Q2: một cài đặt một nơi |
| 24 | Màu riêng ở `lib/theme/vintage_words_palette.dart`, cộng bảng màu của màn Jigsaw vintage (dòng A5). Vạch của ô trống đạt 3,2 và 3,5 so với nền bàn (sáng, tối); đường kẻ ô nét đứt là của màn Jigsaw, chỉ 1,9 và 2,2 | WORDS-1 §2.1: không token màu mới. UI-1 D1: một `ThemeExtension` cho mọi màu. `harness/thresholds.yaml`: viền khe bàn từ 3,0 |
| 25 | Xáo lại, nhiều nhất 60 lần, khi khay mở đầu bằng chữ đầu câu hoặc còn nhiều cặp chữ liền nhau như trong câu | S2-01 §11: gọi `AnswerValidator.scramble` đúng một lần trong `initState` |
| 26 | Cỡ chữ máy lớn: nhãn nút, tên tranh và dòng báo ngừng to ở 1,35 lần. Chữ trên bàn và trong khay chỉ to lên khi ô và khay còn chỗ, nên chữ dài nhất có khi không to lên. Câu và truyện lúc hoàn thành to đủ theo máy. Như dòng H2 | WORDS-1 §2.1: chữ to ra thì vùng chữ cuộn nhiều hơn |
| 27 | Test mới do chính phiên viết mã viết và khoá. Như dòng I2 | `harness/MUSE_STEPS.md`: PR test đi trước, người viết mã không tự viết và tự khoá test |

Vì báo đúng ngay (dòng 1), người chơi thử lần lượt từng chữ sẽ ra đáp án, giống Jigsaw.

Nếu Paul nhận hướng này thì các luật trên cần erratum trước khi bật công tắc cho người chơi. Gộp mã khi công tắc còn tắt không đổi gì cho
người chơi.

## 4. Khác bản nháp web ở đâu

Chỗ nào bản nháp và màn Jigsaw trong app không giống nhau, cảm giác chơi theo **mã Jigsaw**, bố cục và nghi thức hoàn thành theo **bản
nháp**.

- Cỡ nút, huy hiệu, tên tranh, truyện và dòng tên hoạ sĩ ("Vincent van Gogh · 1889") là của màn Jigsaw trong app, nên to hơn trong
  bản nháp một chút.
- Nút mũi tên của khay, cuộn, vuốt và lúc khay dừng: theo mã Jigsaw.
- Chạm chữ đang sáng của Hint thì nó vào ô đang sáng, kể cả khi ô đó có chữ sai (bản nháp chỉ sáng ô).
- Câu mở đầu bằng "The" mà trong câu có "the": Hint chỉ đúng "The".
- Chạm đúp vào một chữ chỉ đặt một chữ, không đặt luôn chữ vừa trượt vào dưới ngón.
- Ghi chú của ván đầu ẩn đi khi đang cầm một chữ.
- Màn dọc rất thấp (nửa màn, vài bức ở 360 × 640) mà chữ trên bàn sẽ nhỏ hơn 10: tên tranh lên cạnh nút menu để bàn to ra. Ở cỡ A23 và
  điện thoại thường, tên luôn nằm hẳn dưới nút menu.
- Rời ván rồi vào lại thì ván cũ hiện ra ngay, không hỏi "Continue"; muốn chơi lại thì dùng Restart.

## 5. Chữ nhỏ nhất, trên cả 125 bức

Tính bằng hàm bố cục, với hình dạng thật của từng tranh và phông của game. Số trong ngoặc là ở cỡ chữ máy 130 hoặc 200%, chỗ nào nhỏ hơn.
Test `words_layout_test.dart` khoá từng số trong bảng, làm tròn xuống 0,1.

| Màn | Trên bàn | Trong khay |
|---|---|---|
| Cỡ A23, dọc | 14,9 (14,0) | 17,5 |
| Cỡ A23, ngang | 13,4 | 13,5 (12,3) |
| 390 × 844 | 15,7 | 17,5 |
| 360 × 640 có thanh ba nút | 10,2 (10,0) | 18,5 |
| 640 × 360 | 9,5 (8,8) | 8,9 (8,0) |
| Tablet 800 × 1280 và 1280 × 800 | 27 | 24,8 và 14,7 |

Điện thoại rất nhỏ cầm ngang (568 × 320) còn 6 trên bàn: chơi được nhưng khó đọc. Đó là chữ dài nhất của bức khó nhất, đa số chữ to hơn.

## 6. Đã thử và chưa thử

**Đã thử, trên máy tính.** Test mới ở `test/features/vintage_words/`:

- luật ván, lưu và khôi phục cho cả 125 câu;
- bố cục của cả 125 bức ở 21 cỡ cửa sổ, cỡ chữ máy 100, 130 và 200%;
- tên tranh vẽ ra của cả 125 bức: không chữ nào bị ngắt đôi, dòng chủ đề và dòng đếm chữ đủ;
- chơi: kéo, chạm, đổi chỗ, trả về, Hint, Preview, menu, Restart, âm thanh, nút Back của máy, xoay giữa chừng, Reduce Motion;
- trình đọc màn hình: chơi hết một câu ở tablet và ở cỡ A23 dọc, ngang; đi hết 22 chữ của câu dài nhất, tới chữ nào thì chữ đó hiện trọn;
- tương phản của dòng "Almost…" trên gỗ và của vạch ô trống, sáng và tối;
- hoàn thành: thứ tự chữ bay, chỗ chữ đáp, Skip, cuộn, xoay giữa chừng, Play again;
- cả app với cơ sở dữ liệu thật: công tắc tắt và bật, ghi nhận bức đã xong, rời ván rồi quay lại, Next painting.

**Chưa thử**

- Chưa chạy trên điện thoại thật nào, chưa dựng APK. Rung, độ trễ của tiếng và độ mượt đều chưa biết.
- Chưa nghe bằng TalkBack thật, mới kiểm nhãn và thứ tự.
- Mã đã được soát độc lập ba lượt: một lượt trước khi mở PR, bài soát PR #218 ở head `c28efc5`, và một lượt đọc phần sửa sau bài soát đó.
  Các chỗ lượt thứ ba tìm ra đã sửa, có test; phần sửa đó chưa ai soát lại.

## 7. Chồng với PR đang mở

Xây trên `main` ở `82c5530`, đã có PR #216. Các lần gộp thử dưới đây làm ngày 30/12/2026, trước khi #216 vào `main`, ở đúng các head ghi
kèm; gộp thử lại trước lần đẩy sau, vì #212 và #213 còn đổi:

- **#212 (`f867c87`):** đụng ở `harness/tests.lock` và hai chỗ ở `vintage_play_screen.dart`, vì hai đoạn đó đã chuyển sang tệp riêng.
  Dòng #212 đổi trong menu (`_backToThemes()` thành `_backToHome()`) chuyển thành `menuBackToHome() => _backToHome();`. Dòng tên hoạ sĩ
  nay ở `vintageCredit` trong `vintage_chrome.dart`; dòng này #216 và #212 đã sửa khác nhau từ trước ("Anonymous", và bỏ phần trong
  ngoặc). Khi có hai lối ra của #212 (về Home, về Gallery) thì màn Words cũng nên dùng. `words_shell_test.dart` phải đổi đường vào tranh:
  mở "Collection Archive" rồi chạm `wall-tile-<id>`, thay cho `puzzle-card-<id>`.
- **#196:** đụng ở `harness/tests.lock`, `lib/app.dart` và một test, giống hệt khi gộp #216 với #196. Không đụng phần Words.
- **#192:** chỉ `harness/tests.lock`.
- **#211 (`cad8c5e`), #213 (`50e02dc`), #217 (`e2f1ec0`):** không đụng.

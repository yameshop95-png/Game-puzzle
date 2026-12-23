# ALBUM-UI — giao diện "Mảnh cuối" cho PaperFox (bản nháp để soát, chưa phải contract)

**Trạng thái:** bản nháp để bên soát và Paul xem. Không merge. PR này chỉ thêm tài liệu, một bản
dựng thử bằng HTML và ảnh kiểm vào `docs/proposals/`. Không có dòng code game, test, contract,
`config/`, `content/` hay CI nào bị đổi.

James yêu cầu ngày 23/12/2026: một giao diện hoàn toàn mới, mang bản sắc riêng của PaperFox, không
chung chung, không giống bộ giao diện có sẵn, không có vẻ "AI vẽ"; luật chơi hiện tại giữ nguyên;
màn hình chính phải gây ấn tượng ngay khi mở (có hiệu ứng). James đã xem bốn vòng nháp trong ngày
23/12 và chốt bản vòng 4 để đem đi soát. Chốt ở đây là **chốt bản nháp**, chưa phải đồng ý đưa vào
game: mọi chỗ lệch contract ở mục 5 vẫn chờ Paul. Sau khi PR này mở, James yêu cầu thêm một chỗ ở
màn hoàn thành (mục 3, điểm 9); thay đổi đó đã có trong bản dựng thử ở đây.

Người soát không cần đọc gì ngoài PR này. Trang James đã xem là một trang riêng tư; nội dung của nó
chính là thư mục `ALBUM-UI/prototype/` ở đây.

## 1. Thử

Bản dựng thử là một trang web tĩnh, không cần Flutter:

```
cd docs/proposals/ALBUM-UI/prototype
python3 -m http.server 8765
```

Mở `http://localhost:8765/` trong trình duyệt, thu cửa sổ về cỡ điện thoại dọc (khung của bản nháp
rộng tối đa 384; em đã chụp kiểm ở cửa sổ rộng 360 đến 440). Thanh tối trên cùng ("Bản nháp 4", ô chọn màn,
"Mở bức kế", "Tuỳ chọn") là công cụ của bản nháp, **không thuộc giao diện game**.

Tham số trên địa chỉ để nhảy thẳng tới một trạng thái (dùng khi chụp kiểm):

| Tham số | Tác dụng |
|---|---|
| `s=wall` / `view` / `play` / `done` | mở thẳng phòng tranh, màn xem tranh, màn chơi, màn hoàn thành |
| `pick=1..10` hoặc `pick=<mã tranh>` | chọn bức ở màn chính (mặc định: bức kế tiếp lượt trước) |
| `still=1` | bỏ đoạn mở đầu, đứng yên |
| `skin=dark` | nền tối |
| `pack=1` | coi như đã mua gói Level 1 (cả tường sáng đèn) |
| `tray=paper` | khay giấy thay cho thanh treo |
| `room=0..4` | phòng tranh thứ mấy |
| `place=N`, `reveal=1` | màn chơi đặt thêm N mảnh (ván mẫu bắt đầu ở 5 trên 16); màn hoàn thành đã hiện nút |

Ví dụ: `http://localhost:8765/?s=play&pick=9&place=5&skin=dark`.

Giới hạn của bản dựng thử: đặt mảnh bằng **một chạm** (không phải kéo thả thật); chỉ chơi thử được
bức đang hiện ở màn chính; chạm tranh khoá hoặc Masterpiece chỉ hiện dòng báo "giữ như game"; Menu
chỉ là danh sách mục; màn ngang và chế độ Words chưa dựng.

## 2. Có gì

**Dấu ấn: con cáo ngủ giữ mảnh ghép cuối cùng.** Ý này lấy từ logo và màn chào của game, nơi mảnh
ghép rơi vào tay con cáo đang ngủ. Hình cáo là 14 mảnh ảnh chính thức của game
(`assets/splash/piece_00` đến `piece_13`, đặt theo toạ độ trong `splash_v11.json`), mảnh gỗ là
`leaf_whole.png`. Không có hình minh hoạ mới nào được vẽ thêm: trang chỉ có tranh thật của game,
chữ, đường kẻ, chất giấy và chất gỗ.

| Mười bức ở màn chính, lượt 1 đến 5 | Lượt 6 đến 10 |
|---|---|
| ![](ALBUM-UI/anh/01-man-chinh-muoi-buc-luot-1-5.jpg) | ![](ALBUM-UI/anh/02-man-chinh-muoi-buc-luot-6-10.jpg) |

**Màn chính.** Chính bức tranh, cắt thành bộ ghép 5 cột, nằm trong khung gỗ óc chó có đường chỉ
vàng đồng và phủ gần kín màn hình. Bộ ghép thiếu đúng một mảnh; con cáo nằm ngủ bên dưới, ôm mảnh
đó. Tên game và nút menu nằm trên hai bảng gỗ cạnh thẳng ở hàng trên cùng, nên không có chữ nào đè
lên tranh. Dưới tranh là nhãn kiểu nhãn tường bảo tàng (phòng, tên tranh, tác giả, năm), thước khắc
vạch "5 of 16 pieces", nút Continue và dòng "Collection Archive · n of m Prints Restored".

**Đoạn mở đầu (khoảng 4 giây).** Màn hình tối, chỉ bảng PaperFox còn sáng. Hai luồng đèn sân khấu
quét từ hai bên vào và giao nhau trên tranh. Cả bộ ghép đang nằm úp mặt gỗ nâu; từng mảnh nhấc lên,
lật mặt rồi đáp xuống, lan theo vòng từ chỗ hai luồng đèn giao nhau ra ngoài. Khi đứng yên, hai
luồng đèn đung đưa rất chậm và cứ khoảng 8 đến 10 giây có một mảnh tự lật rồi lật lại. Nút Continue
bấm được ngay từ đầu; chạm nhầm vào tranh không cắt ngang hiệu ứng. Máy bật "Giảm chuyển động" thì
đoạn mở đầu không tự chạy.

**Mảnh cuối.** Bấm Continue (hoặc chạm tranh, chạm con cáo): mảnh rời tay cáo, lật mặt giữa đường,
rơi vào chỗ trống, rồi vào màn chơi.

| Mở đầu, nền tối, bảng Tuỳ chọn | Mảnh cuối, màn chơi, hoàn thành, xem tranh, phòng tranh |
|---|---|
| ![](ALBUM-UI/anh/03-mo-dau-nen-toi-tuy-chon.jpg) | ![](ALBUM-UI/anh/04-manh-cuoi-choi-xong-xem-phong.jpg) |

**Phòng tranh (thay cho kệ).** Năm chủ đề là năm phòng, đánh số La Mã I đến V trên thanh ở chân
màn hình. Mỗi phòng là một bức tường tối treo đủ 25 bức theo đúng tỉ lệ gốc, vừa một màn hình.
Tranh đã mở có vệt đèn ấm; tranh khoá giữ lớp phủ `#140F0A` 40% của game nên trông như chưa bật
đèn. Dấu cáo tròn ở góc là tranh đã giải; mảnh gỗ nhỏ là tranh đang ghép dở. Masterpiece chưa giải
giữ nền đen, dấu "?" và viền vàng như game. Từ màn chính lùi ra, bức tranh thu nhỏ và bay về đúng
chỗ của nó trên tường.

**Màn xem tranh.** Chạm một tranh đã mở: tranh phóng to, bên dưới là nhãn tường màu kem (tên, tác
giả, năm, bảo tàng, "The Story", Grid size, Jigsaw, Words).

**Màn chơi.** Bố cục tính bằng công thức của PR #205 (`vintage_layout.dart`): thanh tên 52, bo giấy
6 quanh bàn ghép, hàng Preview / huy hiệu đồng 64 / Hint, khay 3 ô nhìn thấy có hai phím và thanh
cuộn. Khác ở lớp áo: khay là một thanh đồng, mỗi mảnh treo trên một sợi dây có kẹp như thanh treo
tranh của phòng trưng bày (có phương án "Khay giấy" trong Tuỳ chọn).

**Hoàn thành.** Ngay khi mảnh cuối vào chỗ, các đường nét của mảnh ghép tan đi trong khoảng nửa
giây, cùng lúc tranh trượt lên, và bức tranh hiện liền một bức, không còn nét cắt nào (ảnh 09).
Bên dưới chỉ hiện câu chuyện (mục "The Story", gạch đồng). Đọc tới cuối hoặc bấm "Skip ›" mới hiện
dòng "Time played" và ba nút "Next painting", "Back to themes", "Play again".

| Màn hoàn thành trước và sau khi bỏ đường nét mảnh (lưới 6×6, cỡ 440×821, kèm phóng to 2 lần) |
|---|
| ![](ALBUM-UI/anh/09-hoan-thanh-truoc-va-sau.jpg) |

| Các cỡ màn khác (375×667, 360×740, 430×932) | Vòng 3: menu, lùi ra phòng tranh | Vòng 3: phòng tranh và thanh chủ đề | Vòng 3: mảnh tự lật |
|---|---|---|---|
| ![](ALBUM-UI/anh/05-co-man-khac.jpg) | ![](ALBUM-UI/anh/06-vong3-menu-va-chuyen-sang-phong-tranh.jpg) | ![](ALBUM-UI/anh/07-vong3-phong-tranh-thanh-chu-de.jpg) | ![](ALBUM-UI/anh/08-vong3-manh-tu-lat-khi-dung-yen.jpg) |

Ba ảnh "vòng 3" chụp khi bức mẫu còn là "Jalais Hill, Pontoise"; các phần trong ảnh không đổi ở
vòng 4.

## 3. James đã chốt gì (23/12/2026)

1. Giao diện mới hoàn toàn, luật chơi giữ nguyên; xem bản nháp trước khi làm gì trong game.
2. Một bố cục cho mọi bức tranh ("Bỏ panorama"). Xem mục 5, điểm 1.
3. Dấu "đã giải" dùng ảnh cáo chính thức của game, thu nhỏ trong khung tròn, không vẽ lại và không
   để trống.
4. Vòng 1 (mỗi màn là một trang album, dải ruy băng đuôi cáo) bị loại: màn chính chưa ấn tượng,
   muốn làm khác hẳn kể cả kệ và khay. Vòng 2 là hướng "Mảnh cuối" ở mục 2 và được giữ.
5. Vòng 3, chỉnh riêng màn chính và được chốt: khung tranh, hiệu ứng lật, đèn sân khấu, chữ
   PaperFox và ô menu nằm trên bảng cạnh thẳng cho dễ đọc, thanh chủ đề ở chân phòng tranh to hơn.
   Mức sáng tối của đèn sân khấu được chỉnh rõ thêm một lần rồi chốt.
6. Vòng 4: mười bức tranh màu đẹp, mỗi chủ đề hai bức, thay nhau ở màn chính, mỗi lần mở mới một
   bức. James giữ cả mười bức ở mục 6.
7. Luật mới của James: **tranh ở màn chính không bao giờ là tranh Masterpiece.**
8. Các lựa chọn từ 22/12 đã có ở PR #205 vẫn giữ: không có đồng hồ lúc chơi; thời gian chỉ là một
   dòng nhỏ ở cuối câu chuyện; lúc 100% hiện câu chuyện trước, nút sau, có "Skip ›"; đếm mảnh bằng
   huy hiệu đồng.
9. Ở màn hoàn thành, bỏ các đường nét của mảnh ghép để tranh thành một bức liền. James yêu cầu sau
   khi xem bản vòng 4 trên điện thoại; thay đổi có từ commit thứ ba của PR này.

Bản nháp cũng làm theo bản yêu cầu nhận diện ngày 23/12/2026 mà James chuyển cho bên dựng nháp (ghi
là yêu cầu của Paul): giữ luật và hình học của PLAY-1, chỉ đổi lớp áo; năm yếu tố nhận diện (nhãn
tường bảo tàng, khung và passe-partout, chất giấy album, một dấu cáo chính thức dùng nguyên bản,
trang câu chuyện có "The Story" và gạch đồng); không dùng màu ngoài kem, nâu, đồng, không pill hay
chip mặc định, không thanh tiến độ Material mỏng, không icon có sẵn, không chữ hay watermark đè lên
tranh, không HUD kiểu tycoon. Ba tài liệu kèm bản yêu cầu đó (`RA-KHAC-BIET-2026-12-23.md` và hai
bản concept) em không tìm thấy trên nhánh `main` hay trong các comment gần nhất của issue #2, nên
bản nháp chỉ dựa vào chữ của bản yêu cầu.

## 4. Luật giữ nguyên

- Màn chơi dọc theo công thức bố cục của PR #205 (đọc ở head `afe63aa`): thanh tên 52, bo 6, hàng
  Preview / huy hiệu 64 / Hint, khay 3 ô có phím và thanh cuộn, mảnh trong khay viền kem.
- Huy hiệu đồng đếm "đúng/tổng" và chữ "pieces". Không có đồng hồ lúc chơi.
- Preview: giữ để xem tranh mờ 70%. Hint 3 lần, viền đen và vàng `#FFD600`.
- 100%: thứ tự như PR #205. Câu chuyện trước; đọc tới cuối hoặc "Skip ›" mới có "Time played" và
  ba nút.
- Tranh khoá: lớp phủ `#140F0A` 40%. Masterpiece chưa giải: nền đen, dấu "?", giấu tên.
- Các câu "Collection Archive · n of m Prints Restored", "{n} of {m} solved", "Includes 1
  Masterpiece", "The Level 1 Pack unlocks all remaining prints": giữ nguyên văn.
- Màu trong dải kem, nâu, đồng. Chữ Fraunces và Atkinson Hyperlegible của game.
- Bàn ghép vẫn cắt vuông đúng như game cắt, chia đúng số mảnh người chơi chọn.

## 5. Chỗ lệch game hiện tại và contract — cần Paul phán

Đề xuất này đổi màn chính, kệ, lớp áo màn chơi và màn hoàn thành. PLAY-1 §3 để "chrome/AppBar
mới", "sửa shelf/completion" và "token/font/asset mới" ngoài phạm vi, nên nếu Paul nhận thì cần
contract riêng cho từng phần; PR này không sửa contract nào.

### A. Lệch contract

1. **Panorama.** PLAY-1 §2.11 (sửa đổi 19/12/2026, Paul chốt "Tự xoay ngang luôn") khoá ngang màn
   chơi cho tranh panorama và dùng khay lật trang; bản yêu cầu 23/12 ghi giữ §2.11. James đã chọn
   bỏ, một bố cục cho mọi tranh. Bản nháp theo James. Cần Paul xác nhận. Bốn bức ngang (`landmarks_1_08`, `landmarks_1_24`, `a1p2`, `landscapes_1_08`) vẫn treo
   trên tường trong bản nháp như game hiện tại; tìm tranh thay là việc của bên dựng, bản nháp không
   đụng tới.
2. **Dấu cáo thay dấu "PF".** UI-3 §2.4 (nhắc lại ở UI-3.1 và UI-4) định nghĩa dấu hoàn thành là
   đĩa `disc` + vòng `tertiaryFox` + monogram "PF", "không `Image` mới, không asset nhị phân", và
   test đã khoá có `find.text('PF')`. James đã chọn ảnh cáo chính thức. Đổi trong game cần Paul
   sửa contract và mở khoá các ca test đó.
3. **Tường phòng tranh lệch SHELF-VIS-1.** Tranh treo đúng tỉ lệ gốc; không có dòng tên dưới từng
   tranh (tên vẫn có cho trình đọc màn hình); không có đĩa khoá 36 trên từng tranh khoá, chỉ một
   đĩa khoá cạnh dòng "The Level 1 Pack…".
4. **Chữ mới trên màn hình.** "Room II · Landscapes", "5 of 16 pieces", số La Mã I đến V, mục
   "The Story" ở màn xem tranh, tên bảo tàng cạnh tác giả. Các chuỗi của kệ đang được duyệt nguyên
   văn trong UI-5.
5. **Asset và màu mới.** Mặt sau mảnh ghép màu nâu vải bìa, hạt giấy, hình cáo ghép từ 14 mảnh
   splash, khung gỗ (hai sắc nâu) và đường chỉ (bốn sắc vàng đồng), hai luồng đèn. PLAY-1 §3 để
   "token/font/asset mới" ngoài phạm vi; các màu này chưa phải token của game.
6. **Khung nhưng chưa có passe-partout ở màn chính.** Bản yêu cầu ghi "khung + passe-partout".
   Màn chính hiện chỉ có khung gỗ sát tranh; thêm lớp giấy bo thì tranh nhỏ đi. Có khung, mỗi ô
   ghép ở bề rộng 384 đã nhỏ từ 76,8 còn 72,8.
7. **Chấm số lần gợi ý.** Nền mực chữ kem (em tính 13,6:1) thay cho nền đồng chữ kem của PR #205
   (em tính khoảng 3,6:1).

### B. Lệch game hiện tại, là phần nhìn

8. Màn chính không còn danh sách chủ đề. Vào phòng tranh bằng dòng "Collection Archive…" hoặc
   vuốt lên.
9. Tranh ở màn chính bị cắt theo khung dọc 5 cột và bỏ lề giấy trắng của bản in, bản đồ. Đây chỉ
   là ảnh bìa; bàn ghép không đổi.
10. Tường phòng tranh màu nâu đậm ngay cả khi giao diện để Sáng. Màn chính và màn chơi vẫn theo
    Sáng hoặc Tối.
11. Trên nền Sáng, lúc mở đầu màn hình tối đi khoảng nửa giây rồi mới sáng đèn.
12. Khay là thanh treo thay cho khay gỗ. Mảnh nghiêng rất nhẹ và đung đưa khi cuộn; chỉ là hình,
    không thêm luật xoay mảnh. Nếu dễ gây hiểu lầm thì dùng "Khay giấy".
13. Mảnh tự lật khi màn chính đứng yên là em thêm, để lúc nào cũng thấy hiệu ứng lật. Bỏ được.
14. Lúc 100%, đường nét mảnh ghép tan đi và tranh hiện liền một bức (James chọn, mục 3 điểm 9).
    PLAY-1 §2.8 ghi màn Completion của game hiện toàn tranh theo CROP-1 §1; em chưa đối chiếu được
    bản dựng ở PR #205 giữ hay bỏ đường nét trên bàn ghép lúc 100%.

### C. Luật cho mười bức ở màn chính (cần viết thành luật nếu nhận)

15. **Đang có ván ghép dở.** Bản nháp gộp hai việc: bức tới lượt cũng là bức "đang ghép dở" (5
    trên 16 mảnh). Game thật cần luật: lúc đang ghép dở thì màn chính hiện bức đó hay bức tới
    lượt, và nhãn cùng nút Continue đi theo bức nào.
16. **Tranh còn khoá.** 9 trên 10 bức nằm ngoài hai vị trí đầu của chủ đề (chỉ `landmarks_1_02` mở
    sẵn), tức là chưa mua gói Level 1 thì còn khoá. Cần luật: chỉ xoay trong các bức đã mở, hay
    cho hiện bức khoá như tranh trưng bày và đổi nút Continue.
17. **Không Masterpiece** (luật của James, mục 3 điểm 7). Năm bức Masterpiece trong
    `content/manifest.json`: `landscapes_1_06`, `space_1_24`, `maps_1_24`, `a1p24`,
    `landmarks_1_24`. Mười bức và mười một bức dự bị đều không thuộc nhóm này;
    `tools/prep4.py` dừng và báo lỗi nếu danh sách có Masterpiece.
18. **Tên ngắn.** Bốn tên dài được cắt cho vừa nhãn hẹp ở màn chính (bảng ở mục 6); tên tác giả bỏ
    phần trong ngoặc. Màn xem tranh dùng tên đầy đủ; bảng câu chuyện cũng dùng tên đầy đủ nhưng cắt
    ở hai dòng bằng dấu "…" (xem tờ hoàng đạo trong ảnh 04). Game thật cần quy tắc tên ngắn do
    người giữ nội dung duyệt.
19. **Phòng Space** chỉ có một tờ có màu (`space_1_11`); bức thứ hai là bản khắc một màu.
20. **Ba bức cùng của Hokusai** (sóng lớn, Phú Sĩ đỏ, gà trống). Muốn đa dạng hơn thì có dự bị.
21. **Năm của bức sóng lớn.** Manifest ghi 1820. Em ngờ con số này (theo em nhớ bảo tàng ghi
    khoảng 1830 đến 1832) nhưng **chưa tra lại nguồn**; người giữ nội dung nên soát.

### D. Chưa dựng

22. Màn ngang; Menu, Store, Setting, Sound (mới có danh sách mục); chế độ Words; kéo thả thật;
    hành vi khi chạm tranh khoá và Masterpiece.

## 6. Mười bức tranh ở màn chính

Tên, tác giả, năm chép từ `content/manifest.json` (`main` `01ab0ad`). "Vị trí" là thứ tự của bức
trong chủ đề.

| Lượt | Chủ đề | Tên trong manifest | Tên ngắn trên nhãn | Tác giả, năm | Vị trí | Mã |
|---|---|---|---|---|---|---|
| 1 | Landscapes | Under the Wave off Kanagawa (Kanagawa oki nami ura), or The Great Wave, from the series Thirty-six Views of Mount Fuji (Fugaku sanjūrokkei) | Under the Wave off Kanagawa | Katsushika Hokusai, 1820 | 13 | `landscapes_1_13` |
| 2 | Animals | The Repast of the Lion | | Henri Rousseau, 1902 | 5 | `a1p5` |
| 3 | Landmarks | South Wind, Clear Sky (Red Fuji), from Thirty-six Views of Mount Fuji | South Wind, Clear Sky (Red Fuji) | Katsushika Hokusai, 1831 | 11 | `landmarks_1_11` |
| 4 | Maps | Alexandria | | Georg Braun, 1575 | 21 | `maps_1_21` |
| 5 | Space | Chart of the Signs of the Zodiac with Venus, Cupid, and a Bishop Saint | Chart of the Signs of the Zodiac | Hans Baldung, 1525 | 11 | `space_1_11` |
| 6 | Landscapes | Wheat Field with Cypresses | | Vincent van Gogh, 1889 | 21 | `landscapes_1_21` |
| 7 | Animals | Rooster, Hen and Chicken with Spiderwort | Rooster, Hen and Chicken | Katsushika Hokusai, 1822 | 18 | `a1p18` |
| 8 | Landmarks | The Square of Saint Mark's, Venice | | Canaletto, 1742 | 2 | `landmarks_1_02` |
| 9 | Maps | Africa | | Carel Allard, 1690 | 16 | `maps_1_16` |
| 10 | Space | Typus Selenographicus Lunae | | Andreas Cellarius, 1660 | 25 | `space_1_25` |

Cách đổi lượt trong bản nháp: mỗi lần mở trang mới, màn chính hiện bức kế tiếp bức lần trước, hết
mười bức thì quay lại. Hai lượt liền nhau luôn khác chủ đề. Bức vừa hiện được nhớ trong trình
duyệt (`localStorage`); lần đầu mở, hoặc khi máy không cho nhớ, bắt đầu ở một bức bất kỳ. Nhãn, nút
Continue, màn chơi, câu chuyện và dấu "đang ghép dở" trong phòng tranh đều đi theo bức đang hiện.

Dự bị: `a1p21`, `a1p13`; `landscapes_1_19`, `landscapes_1_02`, `landscapes_1_25`; `space_1_13`,
`space_1_21`; `maps_1_25`, `maps_1_08`; `landmarks_1_04`, `landmarks_1_15`.

## 7. Đã kiểm gì

Tất cả kiểm trên máy tính, bằng WebKitGTK chạy ẩn, với bản dựng phục vụ từ máy (`tools/shot.py`).
Không có lần kiểm nào trên điện thoại thật.

- Cả mười bức ở màn chính, cỡ 440×821: tranh phủ kín khung, chủ thể không bị chỗ trống của mảnh
  cuối che, nhãn không tràn (ảnh 01, 02).
- Đoạn mở đầu ở bốn thời điểm, nền tối, bảng Tuỳ chọn, mảnh cuối giữa đường bay, màn chơi, màn
  hoàn thành, màn xem tranh, phòng tranh (ảnh 03, 04).
- Cỡ 375×667, 360×740 và 430×932 với các tên dài nhất (ảnh 05).
- Bấm lần lượt qua mọi màn bằng kịch bản `tools/flow4.js` (màn chính → phòng tranh → đổi phòng →
  tranh khoá → tranh đã mở → xem tranh → Jigsaw → đặt 11 mảnh → câu chuyện → Skip → về phòng
  tranh → về màn chính → đổi bức hai lần → chọn bức trong Tuỳ chọn → Continue → màn chơi): mọi
  bước tới đúng màn, không có lỗi script. Chạy lại lần nữa trên đúng bản sao trong PR này (thư mục
  `prototype/`), kết quả như cũ và không có tệp nào bị thiếu.
- Mở lại trang 13 lần liên tiếp trong cùng một trình duyệt (`tools/rot.py`): đủ mười bức theo
  đúng thứ tự rồi quay vòng.
- Đối chiếu `content/manifest.json`: không bức nào trong mười bức và mười một bức dự bị là
  Masterpiece.
- Màn hoàn thành sau khi bỏ đường nét (`tools/seam5.js`): so từng điểm ảnh của bàn ghép với ảnh
  gốc vẽ liền, lệch 0 ở lưới 4×4 (vào thẳng màn hoàn thành, và ghép nốt 11 mảnh), ở lưới 6×6 (ghép
  đủ 36 mảnh), ở nền tối, và sau khi đổi nền lúc đã xong. Đo ở 200 ms sau mảnh cuối thì đường nét
  còn đang tan. Bấm "Play again" thì ván mới có lại đường nét như thường (ảnh 09).
- `app.js` qua được kiểm cú pháp của `node`.

## 8. Chưa kiểm được

- **Chưa thử trên iPhone thật hay máy Android A23.** Độ mượt của 31 mảnh lật cùng hai luồng đèn
  chưa đo được từ ảnh chụp.
- Kéo thả thật: bản dựng thử đặt mảnh bằng một chạm, nên không nói được gì về cảm giác kéo.
- Đoạn đường nét tan lúc hoàn thành chưa xem trên điện thoại thật. Máy bật "Giảm chuyển động" thì
  theo code đường nét mất ngay, không tan dần; trường hợp này em chưa chụp kiểm được.
- Màn ngang chưa dựng.
- Chữ phóng to 200% và TalkBack chưa xét.
- Tương phản chỉ tính theo cặp màu ở vòng 1 (chữ chính 13,7:1, chữ phụ 9,1:1, chữ kem trên gỗ
  8,1:1; nền tối 13,6 / 8,9 / 11,3). Chưa tính lại cho khung, bảng gỗ và vùng tối của đèn sân
  khấu ở vòng 3 và 4, chưa đo trên ảnh thật của máy.
- Mỗi lần mở tải thêm ảnh của một bức (khoảng 0,2 đến 1 MB); chưa đo trên mạng di động. Trong
  game thật ảnh nằm sẵn trong máy nên điểm này chỉ là của bản dựng thử.
- Bản nháp chưa chạy qua Flutter: đây là HTML, CSS và canvas. Chưa có ước lượng công dựng lại
  bằng Flutter, và chưa biết hiệu ứng lật cùng đèn sân khấu tốn bao nhiêu trên máy yếu.
- CI của PR này chỉ cho biết PR không làm hỏng gì trong game; CI không kiểm bản dựng thử.

## 9. Trong PR có gì, để ngoài những gì

Trong PR (tất cả dưới `docs/proposals/`):

- `ALBUM-UI.md`: tài liệu này.
- `ALBUM-UI/prototype/`: bản dựng thử vòng 4, đúng các tệp của trang James đã xem, bỏ một ảnh
  không còn dùng. Gồm `index.html`, `css/`, `js/`, `fonts/` (năm tệp phông giống hệt
  `assets/fonts/` của game, kèm hai tệp giấy phép OFL) và `img/` (125 ảnh treo tường, 19 ảnh lớn
  cho màn xem tranh, 10 ảnh bàn ghép và 10 ảnh bìa màn chính, hình cáo, hạt giấy). Mọi ảnh tranh
  đều cắt và thu nhỏ từ `content/packs/` của game. Khoảng 11 MB.
- `ALBUM-UI/anh/`: 9 tấm ảnh kiểm (ảnh 04 đã chụp lại ô hoàn thành sau khi bỏ đường nét).
- `ALBUM-UI/tools/`: `prep2.py` và `prep4.py` (cắt ảnh và sinh dữ liệu từ repo, cần Pillow),
  `shot.py` và `rot.py` (chụp và mở lại trang bằng WebKitGTK), `flow4.js` (kịch bản bấm thử),
  `seam5.js` (đo đường nét ở màn hoàn thành).

Để ngoài PR, hiện nằm ở thư mục làm việc của bên dựng nháp
(`game-puzzle/giao-dien-album-2026-12-23/`, ngoài repo; cần thì James đưa lên sau):

- Nguồn của ba vòng trước (`nguon/`, `nguon-vong-2/`, `nguon-vong-3/`): đã bị vòng 4 thay.
- Ảnh kiểm còn lại của bốn vòng và các tấm so sánh dùng khi chọn mười bức.
- Ghi chú riêng của từng vòng (`GHI-CHU.md`, `GHI-CHU-VONG-2.md` đến `-4.md`): nội dung còn hiệu
  lực đã gộp vào tài liệu này.
- Kịch bản cắt ảnh của vòng 1 (ảnh của nó không còn dùng).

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

**Vòng sửa sau bản soát (23/12/2026).** Phòng Game design đã soát PR này ở head `5d14e94` và đăng
kết quả trên issue #2: cần chỉnh cả mã lẫn tài liệu, 16 mục, kèm 13 câu hỏi cho Paul. Commit thứ
tư của PR sửa các mục không cần ai quyết (lỗi trong bản dựng thử, script, và các chỗ tài liệu ghi
sai hoặc ghi thiếu). Các mục tuỳ vào câu trả lời của Paul thì **không đổi thiết kế**: bản nháp giữ
như đã chốt, và mục 5 kê từng điểm kèm điều khoản contract. Mục 10 đối chiếu từng mục và từng câu
hỏi của bản soát với tài liệu này.

**Vòng theo câu trả lời trong chat (23/12/2026, commit thứ năm).** Sau bản soát, chủ dự án trả lời
13 câu hỏi theo số trong chat, rồi nói rõ thêm câu 6 và câu 1 vào buổi chiều. Bên dựng nháp không tự
xác minh được tin nào là của James, tin nào là của Paul, nên **các câu trả lời này chưa phải quyết
định của Paul**: điểm nào đổi contract đã khoá vẫn chờ Paul ghi trên PR. Commit thứ năm dựng các
câu trả lời rõ vào bản dựng thử: thanh trên màn chơi chỉ còn nút lùi và Restart; nút Skip hiện sẵn
và bấm là hiện ngay ba nút; "Next painting" có luật; tranh chưa mua ở màn chính hiện mờ, có ổ khoá.
Mục 11 ghi đủ 13 câu.

**Câu 4, trả lời thêm lúc 17:52 và 17:55 (commit thứ sáu).** Màn hoàn thành hiện cả bức tranh. Bàn
chơi của nhóm tranh tỉ lệ gốc (không có `jigsaw_framing`) là hình chữ nhật đúng hình bản in, cạnh
dài tối đa 1,5 lần cạnh ngắn, game không cắt vuông thêm; nhóm `focal_crop` giữ bàn vuông. Commit thứ
sáu dựng cả hai, cũng là lời trong chat, chưa phải quyết định của Paul.

**Bộ tài liệu nhận diện trong PR (commit `6fac6f8`) và commit thứ bảy.** Tài khoản chủ repo đã đưa
vào PR thư mục `docs/proposals/NHAN-DIEN-PAPERFOX/`: bản báo cáo gửi bên dựng, bản rà khác biệt
`RA-KHAC-BIET-2026-12-23.md` và hai concept, ghi là của Paul; commit `ca93fc4` sửa mục 1 của bản báo
cáo để bỏ panorama. Bên dựng nháp để nguyên thư mục đó.
Mục 12 đối chiếu bản dựng thử với năm yếu tố và danh sách cấm của bộ tài liệu. Ba chỗ lệch được sửa ở
commit thứ bảy theo câu trả lời trong chat lúc 19:07 ngày 23/12 ("Sửa cả ba"), cũng chưa phải quyết
định của Paul: tên tranh không còn bị cắt bằng dấu ba chấm; nhãn có số catalogue; bàn chơi có khung
trong phần lề sẵn có.

**Hộp Restart (commit thứ tám).** Trong chat 23/12, sau khi xem hộp Restart của bản nháp cạnh bảng
nhỏ của PR #205, chủ dự án trả lời lúc 22:44 "Giữ như cũ", lúc 22:45 "Chỉ thêm nút setting", lúc 22:46
"Đổi thứ tự keep playing , restart và setting". Commit thứ tám giữ hộp hỏi lại, thêm dòng Settings và
xếp các dòng dưới câu "Start this puzzle again?" theo thứ tự Keep playing, Restart, Settings. Thanh
trên vẫn chỉ có nút lùi và Restart. Đây cũng là lời trong chat, chưa phải quyết định của Paul. Còn mở:
câu 2 (bức kế là Masterpiece hoặc đã giải), và bốn tranh thay ở câu 5 (chờ Paul duyệt).

**Hộp Restart nền tối và bản soát `54646e9` (commit thứ chín).** Lúc 23:11 ngày 23/12, sau khi xem
ảnh hộp Restart, chủ dự án nhắc hộp mới cần có "cả 2 bản dọc ngang sáng tối". Ở commit thứ tám hộp
và phần Settings vẫn nền trắng khi chơi nền tối; commit thứ chín đổi cả hai sang nền nâu sẫm của game
khi chơi nền tối. Bản dựng thử chỉ có màn dọc (mục 5, điểm 32), nên hộp ở màn ngang thuộc PR #205.
Lúc 23:16, chủ dự án trả lời "Sửa cả hai PR": sửa các mục của bản soát `54646e9` của phòng Game
design (issue #2, comment 7991472667) không cần Paul quyết. Mục 13 kê từng mục: phần đã sửa, phần
nằm trong tệp của Paul để nguyên, và năm câu hỏi chờ Paul. Cả hai câu là lời trong chat, chưa phải
quyết định của Paul.

**Năm câu hỏi của bản soát `54646e9` (commit thứ mười).** Lúc 23:32 ngày 23/12, năm câu được đưa ra
trong chat, mỗi câu kèm một gợi ý, và câu trả lời là "Theo hết gợi ý". Tài khoản dùng chung nên bên
dựng nháp không biết ai bấm; đây là lời trong chat, chưa phải §0 của Paul. Commit thứ mười dựng ba câu:
tên tranh luôn hiện đủ ở mọi màn, tên dài xuống dòng và nhỏ lại, không rút gọn (câu 1); số "No. N"
giữ cố định theo chỗ treo (câu 2); tai mảnh trên ô chữ nhật theo công thức của PLAY-1 §2.5 (câu 5).
Câu 3 (khung bàn trên nền tối) và câu 4 (trần 1,50 với tranh dọc) giữ như cũ. Mục 13 ghi từng câu.

**Hộp Restart ba dòng, "Settings" và bản soát `d61460b` (commit thứ mười một).** Ghi chép của phòng
Game design lúc gần nửa đêm 23/12 (issue #2, 7993440410 và 7993753787) ghi hộp Restart hai dòng,
không hỏi lại; bản soát `d61460b` (7993689995, R1) theo ghi chép đó. Lúc 7:34 sáng 24/12, khi được hỏi
giữ kiểu nào, câu trả lời trong chat là "Ba dòng, có hỏi lại": hộp giữ như đã dựng (câu "Start this
puzzle again?", rồi Keep playing, Restart, Settings), và hai ghi chép kia cũ hơn câu trả lời này. Cùng
buổi sáng, "Settings" có chữ s được xác nhận cho mọi chỗ trong game (phòng Game design ghi ở
8007657811); menu chính của bản nháp đổi "Setting" thành "Settings". Commit thứ mười một cũng sửa các
mục khác của bản soát không cần Paul quyết (mục 14). Tất cả là lời trong chat, chưa phải §0 của Paul.

**Settings trong ván, nhãn Restart và tiếng Anh cho cả bản nháp (commit thứ mười hai).** Bản soát
`b167721` (issue #2, 8008869417) ra ba mục nhỏ trong tài liệu và hỏi lại hai câu. Lúc 8:11 sáng 24/12,
câu trả lời trong chat là "Dựng cả ba mục": Settings trong ván có Sound, Theme và Keep screen on, như bản
nháp đã dựng. Nhãn trong hộp là "Restart"; "Play again" giữ ở màn hoàn thành khi đã ghép xong, "Restart"
chỉ dùng khi đang chơi (câu trả lời 3, sáng 24/12, ghi ở 8008869064). Lúc 8:10, trong phòng Game design
có câu "toàn bộ phải bằng tiếng anh hết" (ghi ở 8008966320): từ commit thứ mười hai, thanh công cụ, bảng
tuỳ chọn, tiêu đề, mô tả và `lang` của trang bản nháp cũng bằng tiếng Anh. Tài liệu nội bộ, kể cả tệp
này, vẫn viết tiếng Việt. Mục 15 kê từng mục. Tất cả là lời trong chat, chưa phải §0 của Paul.

**Tên tranh không nhỏ hơn 17 (commit thứ mười ba).** Lúc 8:25 sáng 24/12, trong chat phòng build, Paul
chốt cỡ nhỏ nhất của tên tranh là 17, tính bằng sp trong app thật, và áp cho cả bản dựng thử này (issue #2,
8009455554, mục 3); luật tên dài ở 8008869064 mục 2: tên luôn đủ, xuống dòng, không "…", thu chữ trước,
nhỏ nhất 17, rồi bàn nhường chỗ, bàn nhỏ quá 10% thì dừng và trình lại. Đo ở bản dựng thử, hai tên
Hokusai dài nhất làm bàn phải nhỏ đi 14 đến 21% ở máy A23 và máy nhỏ hơn. Trình lại trong chat, câu trả
lời lúc 9:50 sáng 24/12 là "Ok cho nhỏ hơn 10% đi": cho bàn nhỏ đi quá 10% khi cần. Commit thứ mười ba dựng
theo đó; mục 16 ghi số đo. Tất cả là lời trong chat, chưa phải §0 của Paul. Số catalogue "No. N" và khung
bàn nền tối giữ nguyên, chờ xác nhận lại (văn bản thống nhất, issue #2 comment 8011856107, L7 và D1).

Người soát không cần đọc gì ngoài PR này. Trang James đã xem là một trang riêng tư; nội dung của nó
chính là thư mục `ALBUM-UI/prototype/` ở đây.

## 1. Thử

Bản dựng thử là một trang web tĩnh, không cần Flutter:

```
cd docs/proposals/ALBUM-UI/prototype
python3 -m http.server 8765
```

Mở `http://localhost:8765/` trong trình duyệt, thu cửa sổ về cỡ điện thoại dọc (khung của bản nháp
rộng tối đa 384; em đã chụp kiểm ở cửa sổ rộng 360 đến 440). Thanh tối trên cùng ("Draft 4", ô chọn màn,
"Swap painting", "Options") là công cụ của bản nháp, **không thuộc giao diện game**. Đến commit thứ mười
một, thanh này và bảng Options ghi tiếng Việt ("Bản nháp 4", "Mở bức kế", "Tuỳ chọn", "Đã mua", "Khay
giấy"); từ commit thứ mười hai mọi chữ trên trang là tiếng Anh. Các ghi chép kiểm cũ ở mục 7 giữ tên cũ.

Tham số trên địa chỉ để nhảy thẳng tới một trạng thái (dùng khi chụp kiểm):

| Tham số | Tác dụng |
|---|---|
| `s=wall` / `view` / `play` / `done` | mở thẳng phòng tranh, màn xem tranh, màn chơi, màn hoàn thành |
| `pick=1..10` hoặc `pick=<mã tranh>` | chọn bức ở màn chính (mặc định: bức kế tiếp lượt trước) |
| `still=1` | bỏ đoạn mở đầu, đứng yên |
| `skin=dark` | nền tối |
| `pack=1` | coi như đã mua gói Level 1 (cả tường sáng đèn, tranh ở màn chính hết khoá) |
| `tray=paper` | khay giấy thay cho thanh treo |
| `room=0..4` | phòng tranh thứ mấy |
| `place=N`, `reveal=1` | màn chơi đặt thêm N mảnh (ván mẫu bắt đầu ở 5 trên 16); màn hoàn thành đã hiện nút |

Ví dụ: `http://localhost:8765/?s=play&pick=9&place=5&skin=dark`.

Giới hạn của bản dựng thử (không phải đề xuất cho game):

- Đặt mảnh bằng **một chạm**, không phải kéo thả thật.
- Chỉ chơi thử được bức đang hiện ở màn chính. Chạm tranh khoá hoặc Masterpiece chỉ hiện dòng báo
  bằng tiếng Anh ("Draft note: locked; the game opens the Store, as it does now", hoặc "Draft note:
  Masterpiece; it opens when its condition is met, as in the game"). Bức ở màn chính chưa mua (mục 5,
  điểm 6) thì Continue chỉ hiện dòng báo mở Store;
  bật "Bought" trong Options, hoặc `pack=1`, để chơi thử. Bức 8 (`landmarks_1_02`) mở sẵn nên chơi
  được khi chưa mua.
- Store chưa dựng: chỗ nào game mở Store, bản dựng thử hiện dòng báo "Draft note: not bought yet; the
  game opens the Store for the Level 1 Pack" (đến commit thứ mười một dòng này bằng tiếng Việt).
- Menu chỉ là danh sách mục. Màn ngang và chế độ Words chưa dựng.
- "Next painting" mới có luật cho bức kế đã mở hoặc chưa mua. Khi bức kế là Masterpiece, hoặc vừa
  xong bức cuối của chủ đề, bản dựng thử quay về phòng tranh và hiện một dòng báo (mục 5, điểm 10).
- Mục "The Story" ở màn xem tranh chỉ có ở 11 trên 125 tranh (mười bức của màn chính và
  `landscapes_1_02`). Trong mười tranh luôn mở (hai vị trí đầu mỗi chủ đề), 8 bức không có mục này.
  Đây là do bản dựng thử chỉ chép 11 câu chuyện, không phải đề xuất bỏ câu chuyện.
- Ảnh lớn cho màn xem tranh chỉ có ở 19 tranh. Khi bật "Bought" (`pack=1`), 101 trên 120 tranh mở
  thêm dùng lại ảnh treo tường cao 264 px, nên màn xem tranh của các bức đó sẽ mờ trên điện thoại.
  Game thật có sẵn ảnh đủ cỡ trong máy.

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
vạch "5 of 16 pieces", nút Continue và dòng "Collection Archive · n of m Prints Restored". Hình
"thiếu một mảnh" và nhãn "5 of 16" không khớp nhau; xem mục 5, điểm 25.

**Tranh chưa mua ở màn chính (commit thứ năm).** Với người chưa mua gói Level 1, bức chưa mua hiện
mờ (lớp phủ `#140F0A` 40%, như tranh khoá của game) và có đĩa ổ khoá 48 ở giữa. Nhãn thay thước
tiến độ bằng dòng "Level 1 Pack" có ổ khoá nhỏ, nút Continue đổi thành "Store". Lớp mờ và ổ khoá
hiện ra sau đoạn lật mở đầu (ảnh 11). Chạm tranh, con cáo hay nút Store thì game mở Store; bản dựng
thử chỉ hiện dòng báo. Trong mười bức, chỉ bức 8 (`landmarks_1_02`) nằm ở hai vị trí đầu của chủ
đề, nên **người chưa mua thấy màn chính có ổ khoá ở 9 trên 10 lần mở** (mục 5, điểm 6).

**Đoạn mở đầu (khoảng 4 giây).** Màn hình tối, chỉ bảng PaperFox còn sáng. Hai luồng đèn sân khấu
quét từ hai bên vào và giao nhau trên tranh. Cả bộ ghép đang nằm úp mặt gỗ nâu; từng mảnh nhấc lên,
lật mặt rồi đáp xuống, lan theo vòng từ chỗ hai luồng đèn giao nhau ra ngoài. Khi đứng yên, hai
luồng đèn đung đưa rất chậm và cứ khoảng 8 đến 10 giây có một mảnh tự lật rồi lật lại. Nút Continue
bấm được ngay từ đầu; chạm nhầm vào tranh không cắt ngang hiệu ứng. Máy bật "Giảm chuyển động" thì
đoạn mở đầu không tự chạy; nút "Mở bức kế" của thanh công cụ vẫn cho xem một lần, xong thì trang
theo lại cài đặt của máy.

**Mảnh cuối.** Với bức đã mở, bấm Continue (hoặc chạm tranh, chạm con cáo): mảnh rời tay cáo, lật mặt giữa đường,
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

**Màn chơi.** Bố cục tính bằng công thức của PR #205 (`vintage_layout.dart`), **không phải hình học
của PLAY-1** (mục 5, điểm 3): thanh tên 52, bo giấy 6 quanh bàn ghép, hàng Preview / huy hiệu đồng
64 / Hint, khay 3 ô nhìn thấy có hai phím và thanh cuộn. Khác ở lớp áo: khay là một thanh đồng,
mỗi mảnh treo trên một sợi dây có kẹp như thanh treo tranh của phòng trưng bày (có phương án khay
giấy, nút "Paper" trong Options). Từ commit thứ năm, thanh trên cùng chỉ có nút lùi (về phòng tranh của bức
đang chơi) bên trái, tên tranh ở giữa và nút Restart bên phải; không còn nút ba gạch và nút Sound
(Sound nằm trong cài đặt). Bấm Restart thì hiện hộp hỏi "Start this puzzle again?" với ba dòng theo
thứ tự "Keep playing", "Restart", "Settings" (từ commit thứ tám; ảnh 17). "Settings" mở phần cài đặt
của ván ngay trong hộp đó: Sound (Music, Effects, Feedback), Theme, Keep screen on, và nút "Done";
"Done" đóng hộp, ván giữ nguyên. Các dòng cài đặt trong bản nháp chỉ để xem, chưa bật tắt được.

**Hoàn thành.** Ngay khi mảnh cuối vào chỗ, các đường nét của mảnh ghép tan đi trong khoảng nửa
giây, cùng lúc tranh trượt lên, và ô tranh hiện liền một bức, không còn nét cắt nào (ảnh 09). Từ
commit thứ sáu, ngay sau đó ô vuông mở ra thành **cả bản in**: khung giấy giãn hoặc hẹp lại về đúng
hình bức tranh trong khi tranh lùi xa dần, hết 0,7 giây, bắt đầu từ đúng chỗ ô vuông đang nằm (ảnh
13 và 14). Bức thuộc nhóm tỉ lệ gốc vốn đã chơi trên cả bản in nên không cần mở.
Bên dưới hiện câu chuyện (mục "The Story", gạch đồng) cùng nút "Skip ›" có khung, hiện sẵn ngay khi
câu chuyện hiện cho ai không muốn đọc. Đọc tới cuối thì dòng "Time played" và ba nút "Next
painting", "Back to themes", "Play again" hiện ra; bấm "Skip ›" thì chúng hiện ngay (mục 5, điểm 1;
ảnh 12). "Next painting" mở bức kế tiếp cùng chủ đề (mục 5, điểm 10).

| Màn hoàn thành trước và sau khi bỏ đường nét mảnh (lưới 6×6, cỡ 440×821, kèm phóng to 2 lần) | Thanh trên màn chơi chỉ còn nút lùi và Restart; câu hỏi trước khi Restart (440×821) |
|---|---|
| ![](ALBUM-UI/anh/09-hoan-thanh-truoc-va-sau.jpg) | ![](ALBUM-UI/anh/10-thanh-tren-va-restart.jpg) |

| Màn chính với bức chưa mua: nền sáng, nền tối, khi đã mua (440×821) | Skip hiện sẵn, bấm Skip, "Next painting" tới bức kế và khi hết chủ đề (440×821) |
|---|---|
| ![](ALBUM-UI/anh/11-man-chinh-tranh-chua-mua.jpg) | ![](ALBUM-UI/anh/12-skip-va-next-painting.jpg) |

| Mười bức lúc ghép xong: cả bản in (440×821) | Bàn chữ nhật của tranh dọc và tranh ngang; ô vuông mở ra cả bản in: khung đầu, giữa chừng (440×821) |
|---|---|
| ![](ALBUM-UI/anh/13-muoi-buc-ghep-xong-ca-ban-in.jpg) | ![](ALBUM-UI/anh/14-ban-chu-nhat-va-mo-ra-ca-ban-in.jpg) |

| Tên tranh không bị cắt, có số catalogue: màn chính, màn chơi, hai tên dài ở màn hoàn thành (440×821) | Khung bàn chơi: nền sáng, nền tối, bàn chữ nhật, cả bức tranh lúc 100% sáng và tối (440×821) |
|---|---|
| ![](ALBUM-UI/anh/15-ten-tranh-khong-cat-va-so-catalogue.jpg) | ![](ALBUM-UI/anh/16-khung-ban-choi-sang-toi.jpg) |

| Hộp Restart (Keep playing, Restart, Settings) và phần Settings trong hộp: nền sáng, nền tối; từ commit thứ chín hộp đổi màu theo nền tối (440×821) |
|---|
| ![](ALBUM-UI/anh/17-hop-restart-va-settings.jpg) |

| Tên đầy đủ dài nhất cả bộ (145 ký tự, đặt thử lên tờ sóng của Hokusai): màn chính sáng và tối, thanh trên màn chơi sáng và tối (440×821) | Tai mảnh theo PLAY-1 §2.5 trên bàn ngang và bàn dọc (440×821) |
|---|---|
| ![](ALBUM-UI/anh/18-ten-day-du-dai-nhat.jpg) | ![](ALBUM-UI/anh/19-tai-manh-o-chu-nhat.jpg) |

| Các cỡ màn khác (375×667, 360×740, 430×932) | Vòng 3: menu, lùi ra phòng tranh | Vòng 3: phòng tranh và thanh chủ đề | Vòng 3: mảnh tự lật |
|---|---|---|---|
| ![](ALBUM-UI/anh/05-co-man-khac.jpg) | ![](ALBUM-UI/anh/06-vong3-menu-va-chuyen-sang-phong-tranh.jpg) | ![](ALBUM-UI/anh/07-vong3-phong-tranh-thanh-chu-de.jpg) | ![](ALBUM-UI/anh/08-vong3-manh-tu-lat-khi-dung-yen.jpg) |

Ba ảnh "vòng 3" chụp khi bức mẫu còn là "Jalais Hill, Pontoise"; các phần trong ảnh không đổi ở
vòng 4.

## 3. James đã chốt gì (23/12/2026)

Các lựa chọn dưới đây tới bên dựng nháp qua kênh làm việc của chủ dự án và được ghi dưới tên James
như bên điều phối ghi lúc đó. Bên dựng nháp không tự xác minh được từng tin là của James hay của
Paul. Vì vậy **không câu nào trong mục này được tính là quyết định của Paul**; chỗ nào là ý của
chính Paul thì nhờ Paul xác nhận trên PR.

1. Giao diện mới hoàn toàn, luật chơi giữ nguyên; xem bản nháp trước khi làm gì trong game.
2. Một bố cục cho mọi bức tranh ("Bỏ panorama"). Xem mục 5, điểm 9.
3. Dấu "đã giải" dùng ảnh cáo chính thức của game, thu nhỏ trong khung tròn, không vẽ lại và không
   để trống.
4. Vòng 1 (mỗi màn là một trang album, dải ruy băng đuôi cáo) bị loại: màn chính chưa ấn tượng,
   muốn làm khác hẳn kể cả kệ và khay. Vòng 2 là hướng "Mảnh cuối" ở mục 2 và được giữ.
5. Vòng 3, chỉnh riêng màn chính và được chốt: khung tranh, hiệu ứng lật, đèn sân khấu, chữ
   PaperFox và ô menu nằm trên bảng cạnh thẳng cho dễ đọc, thanh chủ đề ở chân phòng tranh to hơn.
   Mức sáng tối của đèn sân khấu được chỉnh rõ thêm một lần rồi chốt.
6. Vòng 4: mười bức tranh màu đẹp, mỗi chủ đề hai bức, thay nhau ở màn chính, mỗi lần mở mới một
   bức. James giữ cả mười bức ở mục 6.
7. Luật mới của James: **tranh ở màn chính không bao giờ là tranh Masterpiece.** Xem mục 5, điểm 7.
8. Các lựa chọn từ 22/12 đã có ở PR #205 vẫn giữ: không có đồng hồ lúc chơi; thời gian chỉ là một
   dòng nhỏ ở cuối câu chuyện; lúc 100% hiện câu chuyện trước, nút sau, có "Skip ›"; đếm mảnh bằng
   huy hiệu đồng. Các lựa chọn này lệch contract ở vài chỗ; xem mục 5, điểm 1 và 3.
9. Ở màn hoàn thành, bỏ các đường nét của mảnh ghép để tranh thành một bức liền. James yêu cầu sau
   khi xem bản vòng 4 trên điện thoại; thay đổi có từ commit thứ ba của PR này.

Câu trả lời cho 13 câu hỏi của bản soát ghi riêng ở mục 11, theo cùng cách: lời trong chat, chưa
phải quyết định của Paul.

Bản nháp cũng làm theo bản yêu cầu nhận diện ngày 23/12/2026 mà James chuyển cho bên dựng nháp (bản
đó ghi là yêu cầu của Paul; xem mục 5, điểm 31): chỉ đổi lớp áo; năm yếu tố nhận diện (nhãn tường
bảo tàng, khung và passe-partout, chất giấy album, một dấu cáo chính thức dùng nguyên bản, trang
câu chuyện có "The Story" và gạch đồng); không dùng màu ngoài kem, nâu, đồng, không pill hay chip
mặc định, không thanh tiến độ Material mỏng, không icon có sẵn, không chữ hay watermark đè lên
tranh, không HUD kiểu tycoon. Bản yêu cầu cũng ghi "giữ luật và hình học của PLAY-1"; về hình học,
bản nháp **chưa** làm được điều đó (mục 5, điểm 2 và 3). Ba tài liệu kèm bản yêu cầu
(`RA-KHAC-BIET-2026-12-23.md` và hai bản concept) lúc đầu không có trên nhánh `main` hay trong issue
#2, nên các vòng đầu chỉ dựa vào chữ của bản yêu cầu. Từ commit `6fac6f8` cả ba đã nằm trong PR này
ở `docs/proposals/NHAN-DIEN-PAPERFOX/`, và mục 12 đối chiếu bản dựng thử với chúng.

## 4. Giữ gì của game, lấy gì từ PR #205

**Giữ đúng như game trên `main`:**

- Người chơi chọn lưới 3×3, 4×4 hoặc 6×6; bàn chia đúng số mảnh đó.
- Hint 3 lần mỗi ván, viền đen và vàng `#FFD600`. Không có đồng hồ lúc chơi (PLAY-1 §2.20(E)).
- Tranh khoá: lớp phủ `#140F0A` 40%. Masterpiece chưa giải: nền đen, dấu "?", giấu tên.
- Các câu "Collection Archive · n of m Prints Restored", "{n} of {m} solved", "Includes 1
  Masterpiece", "The Level 1 Pack unlocks all remaining prints": giữ nguyên văn.
- Màu trong dải kem, nâu, đồng. Chữ Fraunces và Atkinson Hyperlegible của game.

**Lấy từ PR #205 (đọc công thức ở head `afe63aa`), chưa phải luật của game trên `main`.** Các phần
này lệch contract đúng như PR #205 đã kê cho Paul; bản nháp không làm chúng thành luật:

- Bố cục màn chơi dọc: thanh tên 52, bo 6, hàng Preview / huy hiệu 64 / Hint, khay 3 ô có phím và
  thanh cuộn, mảnh trong khay viền kem (mục 5, điểm 3).
- Huy hiệu đồng đếm "đúng/tổng" và chữ "pieces" (mục 5, điểm 3).
- Preview: giữ nút để xem tranh mờ 70%.
- Lúc 100%: câu chuyện trước; đọc tới cuối hoặc "Skip ›" mới có "Time played" và ba nút (mục 5,
  điểm 1).
- "Restart" hỏi lại trước khi xoá ván, cùng lời với menu màn chơi của PR #205 (mục 5, điểm 4).
  Thanh trên của bản nháp thì khác PR #205: chỉ có nút lùi và Restart.

**Bàn ghép theo nhóm tranh (từ commit thứ sáu):** 71 tranh nhóm `focal_crop` giữ bàn vuông cắt
theo tiêu điểm, đúng cách game cắt. Nhóm tỉ lệ gốc chơi trên bàn chữ nhật đúng hình bản in, như
CROP-1 §2.4 (mục 5, điểm 2). Trước commit này, bản nháp cắt vuông mọi bức.

## 5. Chỗ lệch game hiện tại và contract — chờ Paul

Đề xuất này đổi màn chính, kệ, lớp áo màn chơi và màn hoàn thành. PLAY-1 §3 để "chrome/AppBar
mới", "sửa shelf/completion" và "token/font/asset mới" ngoài phạm vi, nên nếu Paul nhận thì cần
contract riêng cho từng phần; PR này không sửa contract nào.

Bản nháp **không tự quyết** điểm nào dưới đây. Thiết kế giữ như bản nháp đã chốt; mỗi điểm ghi
contract nói gì, bản nháp làm gì, và câu hỏi tương ứng của bản soát. Nhiều điểm trùng với bảng chỗ
lệch của PR #205 (`docs/proposals/VINTAGE-PLAY.md` trên nhánh `feat/vintage-play-ban-chot`, đọc ở
head `c181057`, mục 3 và mục 4); em ghi mã mục của bảng đó (A1, C1, D2…) để đối chiếu.

### A. Trái contract đã khoá hoặc đã chốt (bản soát xếp mức cao)

1. **Màn hoàn thành: câu chuyện trước, nút sau.**
   - Contract: S4-05 C1 "Hai nút ghim đáy" và UI-3 §2.2 yêu cầu hai nút `Play again`, `Back to
     themes` luôn thấy và bấm được từ khung hình đầu. PR #205 mục D2 dẫn thêm UI-3.1 và
     `harness/ux_rubric.md:110–111`; mục D3: chỉ hai nút, "Next puzzle" ngoài phạm vi (UI-3,
     INSET-1); mục D4: nhãn là "Time: m:ss".
   - Bản nháp: lúc 100% chỉ hiện câu chuyện. Dòng "Time played" và ba nút ẩn tới khi cuộn hết câu
     chuyện hoặc bấm "Skip ›". Đây là lựa chọn ghi ở mục 3, điểm 8.
   - Nếu đưa vào game: theo bản soát, các ca test UI3-T1-03 và WID-CP-10 sẽ đỏ.
   - Trả lời trong chat 23/12 (mục 11): câu chuyện trước, nút sau khi đọc xong; nút Skip hiện sẵn
     ngay từ đầu cho ai không muốn đọc, và bấm Skip thì dòng "Time played" cùng ba nút hiện ngay.
     Từ commit thứ năm, Skip là nút có khung vẽ 65×34, hiện cùng lúc với câu chuyện; bấm vào thì
     ba nút nằm trong khung nhìn ngay khung hình kế và rõ hẳn sau 0,2 giây. Trước đó Skip là chữ
     gạch chân, hiện sau câu chuyện khoảng nửa giây, và bấm vào thì câu chuyện cuộn xuống rồi mới
     hiện nút.
   - Vẫn chờ Paul: lựa chọn này trái S4-05 C1 và UI-3 §2.2 đã khoá; nếu Paul nhận thì cần sửa
     contract và các ca test kể trên. Vùng chạm xem điểm 18.
2. **Bàn ghép của nhóm tỉ lệ gốc, và màn hoàn thành (đã dựng theo câu trả lời ngày 23/12).**
   - Contract: CROP-1 §2.4 (đã chốt): 54 tranh nhóm tỉ lệ gốc chơi đúng tỉ lệ thật, "không crop,
     không giãn". PLAY-1 §2.8 và CROP-1 §1: màn Completion hiện toàn tranh (`contain`). PR #205 kê
     cùng chỗ lệch ở mục C1 (CROP-1 §0, §2; PLAY-1 §2.1, §2.11) và C2 (CROP-1 §3).
   - Bản nháp tới commit thứ năm: `tools/prep4.py` (hàm `board`) cắt một ô vuông từ mọi bức theo
     tiêu điểm trong manifest, và màn hoàn thành vẽ lại đúng ô vuông đó. Trong manifest có 71 tranh
     `focal_crop` và 54 tranh không có `jigsaw_framing` (nhóm tỉ lệ gốc). Bốn trong mười bức của
     màn chính thuộc nhóm tỉ lệ gốc.
   - Phần tranh mất khi cắt vuông (em tính từ kích thước ảnh `play.webp`). Từ commit thứ sáu, chỉ
     sáu bức `focal_crop` còn mất phần này, và chỉ trên bàn chơi; bốn bức tỉ lệ gốc không mất gì:

     | Mã | Nhóm trong manifest | Ảnh gốc | Mất khi cắt vuông |
     |---|---|---|---|
     | `landscapes_1_13` | `focal_crop` | 1600×1094 | 32% |
     | `a1p5` | `focal_crop` | 1600×1126 | 30% |
     | `landmarks_1_11` | `focal_crop` | 1600×1096 | 32% |
     | `maps_1_21` | tỉ lệ gốc | 1600×1226 | 23% |
     | `space_1_11` | tỉ lệ gốc | 1237×1600 | 23% |
     | `landscapes_1_21` | `focal_crop` | 1600×1259 | 21% |
     | `a1p18` | tỉ lệ gốc | 1600×1242 | 22% |
     | `landmarks_1_02` | `focal_crop` | 1600×1184 | 26% |
     | `maps_1_16` | tỉ lệ gốc | 1600×1375 | 14% |
     | `space_1_25` | `focal_crop` | 1600×1356 | 15% |

     Bản soát nêu riêng tờ hoàng đạo `space_1_11`: ô vuông cắt mất đầu giám mục và đầu Venus.
   - Trả lời trong chat 23/12: lúc 14:35 "theo khuôn ô sẵn"; lúc 17:52 màn hoàn thành hiện **cả
     bức tranh**; lúc 17:55 xác nhận bàn của nhóm tỉ lệ gốc là hình chữ nhật theo tỉ lệ tranh, cạnh
     dài tối đa 1,5 lần cạnh ngắn, game không cắt vuông thêm, nhóm `focal_crop` không đổi. Theo ghi
     nhận của phòng build trên issue #2, tranh dài quá 1,5 sẽ được cắt nhẹ ở khâu sản xuất nội dung.
     Trong mười bức, không bức nào dài quá 1,5. Riêng tranh dọc, trần 1,50 đo theo chiều nào thì để
     sau (câu 4, mục 13; lúc 23:32 ngày 23/12).
   - Bản dựng thử từ commit thứ sáu: bốn bức tỉ lệ gốc (`a1p18`, `space_1_11`, `maps_1_21`,
     `maps_1_16`) chơi trên bàn chữ nhật cả bản in, lưới g×g ô chữ nhật; mảnh trong khay giữ hình ô
     (CROP-1 §2.4 mục 1, 2, 5). Tai mảnh: tới commit thứ chín co theo từng trục; từ commit thứ mười
     theo PLAY-1 §2.5 (§0.2(e)): `u = căn(rộng ô × cao ô)`, tai sâu `0,20u` ở cả bốn cạnh, tâm tai ở
     giữa cạnh thật, như PR #205 đang đổi theo (câu 5, mục 13). Ô vuông thì hình mảnh không đổi. `prep4.py` cắt bàn theo trần
     1,5 nếu cần và ghi vào `js/picks.js` hình bản in (`ar`), hình bàn (`bar`) và chỗ bàn nằm trong
     bản in (`crop`). Màn hoàn thành của cả mười bức hiện cả bản in (`tools/t7_full.js` đo hình dạng
     và vị trí, mục 7). Tờ hoàng đạo `space_1_11` nay chơi và hoàn thành với đủ đầu giám mục và đầu
     Venus.
   - Phép đo `tools/seam5.js` (mục 7) so bàn ghép với ảnh bàn ghép vẽ liền (ô vuông với nhóm
     `focal_crop`, cả bản in với nhóm tỉ lệ gốc). Phần "đủ tranh" ở màn hoàn thành đo bằng
     `tools/t7_full.js`.
   - Vẫn chờ Paul: CROP-1 §2.4 chưa ghi trần 1,5 (phòng build ghi sẽ có erratum), và cỡ "vùng bàn
     được cấp lại" của §2.4 mục 1; bản nháp dùng ô bàn vuông 356 của PR #205. Màn hoàn thành hiện
     cả bản in nay khớp PLAY-1 §2.8 và CROP-1 §1.
3. **Hình học màn chơi không phải của PLAY-1.**
   - Contract: PLAY-1 §2.20(C) ghi trên máy A23 dọc 384×729 bàn 368×368 và thân mảnh 120×120;
     sửa đổi §2.17 ngày 20/12/2026 ghi Paul chốt "Mảnh thanh 120dp"; §2.20(D)(2) huy hiệu 42 dp
     đã chốt.
   - Bản nháp, đo trên trang ở khung rộng 384 (cửa sổ 440×821): khung giấy quanh bàn 368, **tranh
     trong khung 356×356** (bàn chữ nhật của nhóm tỉ lệ gốc có cạnh dài 356, ví dụ 275×356 với tờ
     hoàng đạo và 356×273 với Alexandria); ô khay 107×107, **thân mảnh trong khay 69** (công thức của PR #205: ô
     chia 1,54, kẹp trong khoảng 48 đến 120); **huy hiệu 64**; nút Preview, Hint và menu 48×48;
     phím khay vẽ 52×38.
   - PR #205 kê cùng chỗ lệch ở mục A3 (huy hiệu 64, nút 48), A6 (hình học riêng) và B3 (cỡ mảnh
     và phím khay).
   - Bản trước của tài liệu xếp các số này vào "luật giữ nguyên" và nói giữ hình học PLAY-1: sai,
     đã sửa ở mục 4.
   - Trả lời trong chat 23/12: theo PR #205 (mảnh 69, bàn 356, huy hiệu 64), đúng như bản dựng thử.
   - Vẫn chờ Paul: các số này trái PLAY-1 §2.17 và §2.20(C)(D) đã chốt.

### B. Lệch contract khác (bản soát xếp mức trung bình)

4. **Màn chơi: thanh trên và menu.**
   - Contract: bản soát dẫn MENU-1 §2.5.1 và PLAY-1 §2.20(A). PR #205 kê ở mục A1 (giữ AppBar,
     không thêm chrome mới), F1 (Sound là một action riêng trên AppBar; MENU-1, PLAY-1 §2.20(A))
     và F2 (không có menu Pause/Restart/Quit trong ván; MENU-1).
   - Trả lời trong chat 23/12: thanh trên chỉ có nút lùi và Restart; Sound để trong phần cài đặt.
   - Bản nháp từ commit thứ năm: nút lùi bên trái (về phòng tranh của bức đang chơi), tên tranh ở
     giữa, nút Restart bên phải, cả hai nút 48×48; không còn nút ba gạch và nút Sound trên màn
     chơi. Restart hỏi "Start this puzzle again?" (có từ commit thứ tư). Trả lời trong chat 23/12 lúc
     22:44 đến 22:46: giữ hộp hỏi lại, thêm nút Settings, thứ tự Keep playing, Restart, Settings.
     Commit thứ tám dựng đúng như vậy (ảnh 17); Settings mở phần cài đặt của ván trong cùng hộp,
     có Sound, Theme, Keep screen on và "Done". Menu chính ở màn chính (Store, Sound, Settings,
     Privacy) giữ như cũ; từ commit thứ mười một ghi "Settings" có chữ s. Lúc 7:34 sáng 24/12, câu
     trả lời trong chat giữ hộp ba dòng có hỏi lại, thay cho ghi chép hai dòng không hỏi lại của phòng
     Game design lúc gần nửa đêm (mục 14, R1). PR #205 ở head `435577e` cũng dựng hộp ba dòng có hỏi
     lại.
   - Trả lời trong chat lúc 8:11 sáng 24/12 ("Dựng cả ba mục"): Settings trong ván có Sound, Theme và
     Keep screen on, như bản nháp đã dựng. Nhãn trong hộp là "Restart"; "Play again" giữ ở màn hoàn
     thành khi đã ghép xong, "Restart" chỉ dùng khi đang chơi vì nó xoá ván dở và có hỏi lại (câu trả
     lời 3 sáng 24/12, ghi ở 8008869064). Bản dựng thử đã đúng cả hai; mục 15, D1 và D2.
   - Vẫn chờ Paul: MENU-1 §2.5.1 và PLAY-1 §2.20(A) (Sound là một action riêng trên AppBar);
     "Restart" trong ván trái MENU-1 (PR #205 mục F2); Settings trong hộp Restart cũng là một
     mục menu trong ván.
5. **Màn chính thay Bàn đọc và năm folio.**
   - Contract: UI-5 §0.1 mục 2 ghi hướng thiết kế kệ là Hướng 3 "Bàn đọc & Tủ lưu trữ" do Paul
     chốt (bản soát ghi ngày 14/12); UI-5 §2.1 đến §2.3 tả Bàn đọc và các folio.
   - Bản nháp: màn chính là một bức tranh phủ gần kín màn hình; không còn Bàn đọc, không còn danh
     sách năm chủ đề. Vào phòng tranh bằng dòng "Collection Archive…" (hoặc vuốt lên, điểm 11).
   - Bản trước xếp việc này vào "phần nhìn": sai chỗ, đã chuyển lên đây.
   - Trả lời trong chat 23/12 (buổi chiều): bỏ màn cũ đó, tức bỏ Bàn đọc và năm folio; màn chính
     một bức tranh thay hẳn.
   - Vẫn chờ Paul: Hướng 3 là lựa chọn Paul chốt ở UI-5 §0.1; bỏ nó cần Paul sửa UI-5.
6. **Luật chọn tranh cho màn chính, và tranh còn khoá.**
   - Contract: UI-5 §2.2: khi có ván dở, đích của Bàn đọc do `computeContinueCard` quyết định (bản
     lưu hợp lệ mới nhất, thuộc tập mở được). SHELF-VIS-1 §2.3: Continue và Suggested "chỉ từ tập
     mở được: không dim, không khoá".
   - Trả lời trong chat 23/12: tranh chưa mua hiện mờ và có hình ổ khoá.
   - Bản nháp từ commit thứ năm: mười bức vẫn xoay vòng, không xét bản lưu. Bức chưa mua hiện mờ
     với ổ khoá, nhãn có dòng "Level 1 Pack", nút là "Store"; chạm vào thì game mở Store (bản dựng
     thử chỉ hiện dòng báo, không có mảnh bay). 9 trên 10 bức nằm ngoài hai vị trí đầu của chủ đề
     (chỉ `landmarks_1_02` mở sẵn), nên người chưa mua thấy màn chính có ổ khoá ở 9 trên 10 lần mở.
     Trong phòng tranh, bức đó tối đèn như tranh khoá khác và không có mảnh gỗ "đang ghép dở".
   - Vẫn chờ Paul: SHELF-VIS-1 §2.3 chỉ cho tranh mở được lên Continue và Suggested; màn chính có
     tranh khoá cần Paul sửa. Chữ mới ở điểm 14; luật khi có ván dở ở điểm 26.
7. **Masterpiece ở màn chính.**
   - Contract: SHELF-VIS-1 §2.3: Suggested không bao giờ là Masterpiece, nhưng "Continue giữ
     nguyên hoàn toàn, kể cả masterpiece đang dở" (UI5-T1-10).
   - Bản nháp theo luật ở mục 3, điểm 7: tranh ở màn chính không bao giờ là Masterpiece. Luật này
     khớp với vế Suggested và **trái** vế Continue: một ván Masterpiece đang dở sẽ không hiện ở
     màn chính. Theo bản soát, nếu nhận thì UI5-T1-10 và SHV-T1-10 đỏ.
   - Năm bức Masterpiece trong `content/manifest.json`: `landscapes_1_06`, `space_1_24`,
     `maps_1_24`, `a1p24`, `landmarks_1_24`. Mười bức và mười một bức dự bị đều không thuộc nhóm
     này; `tools/prep4.py` dừng và báo lỗi nếu danh sách có Masterpiece.
   - Trả lời trong chat 23/12: Masterpiece đang ghép dở vẫn có thể hiện ở màn chính để hỏi chơi
     tiếp. Mười bức xoay vòng vẫn không có Masterpiece. Câu trả lời này khớp vế Continue của
     SHELF-VIS-1 §2.3 và thu hẹp luật ở mục 3, điểm 7.
   - Bản dựng thử chưa dựng phần này, vì nó không có bản lưu thật (điểm 26).
8. **Khay.**
   - Contract: PLAY-1 §2.19 (sửa đổi 21/12/2026): khay nâu đậm lõm, lòng `#5A3F2A` / `#4A3222`,
     Paul chọn 21/12 (bản soát ghi phần này chưa có trong code trên `main`). PR #205 kê ở mục B2.
   - Bản nháp: khay là một thanh đồng, mỗi mảnh treo trên dây có kẹp; mảnh nghiêng rất nhẹ và đung
     đưa khi cuộn (chỉ là hình, không thêm luật xoay mảnh). Có phương án khay giấy ("Paper"). Bản trước xếp
     việc này vào "phần nhìn" và tả là thay "khay gỗ": sai, đã chuyển lên đây.
   - Trả lời trong chat 23/12: đổi sang thanh treo, như bản dựng thử.
   - Vẫn chờ Paul: PLAY-1 §2.19 (sửa đổi 21/12/2026) đang ghi khay nâu đậm lõm.
9. **Panorama.**
   - Contract: PLAY-1 §2.11 (sửa đổi 19/12/2026, ghi Paul chốt "Tự xoay ngang luôn") khoá ngang
     màn chơi cho tranh panorama và dùng khay lật trang. Bản yêu cầu 23/12 lúc đầu ghi giữ §2.11;
     commit `ca93fc4` của tài khoản chủ repo đã bỏ ý đó ở mục 1 của bản báo cáo, còn bản rà khác
     biệt vẫn ghi (mục 13, F10, chờ Paul). CROP-1 §2.4 ghi "không thay tranh".
   - Bản nháp theo lựa chọn "Bỏ panorama" (mục 3, điểm 2) theo nghĩa **một bố cục cho mọi tranh**.
     Bốn bức ngang (`landmarks_1_08`, `landmarks_1_24`, `a1p2`, `landscapes_1_08`) vẫn treo trên
     tường như game hiện tại; bản nháp không bỏ và không thay bức nào.
   - Trả lời trong chat 23/12: bỏ việc bắt buộc xoay ngang và bỏ hẳn bốn bức; thay bằng bốn bức
     khác, bức Masterpiece (`landmarks_1_24`) thay bằng một Masterpiece khác. Theo lời chủ dự án từ
     sáng 23/12, bên dựng game tìm tranh thay; bên dựng nháp không chọn tranh nào cho game. Bản
     dựng thử vẫn treo bốn bức cũ tới khi có danh sách thay được Paul duyệt.
   - Vẫn chờ Paul: CROP-1 §2.4 ghi "không thay tranh" và PLAY-1 §2.11 (19/12/2026) ghi tự xoay
     ngang; cả hai cần Paul sửa, và Paul duyệt từng bức thay.
10. **"Next painting" chưa có luật.**
    - Contract: UI-3 và INSET-1 chỉ có hai nút; "Next puzzle" ngoài phạm vi (PR #205 mục D3).
    - Trả lời trong chat 23/12: có nút; bức kế chưa mua thì bấm vào mở Store để mua gói Level. Còn
      hỏi lại: bức kế là Masterpiece hoặc đã giải thì đi đâu.
    - Bản nháp từ commit thứ năm, theo đề xuất ở PR #205 (`VINTAGE-PLAY.md` mục 4, điểm 1): nút mở
      bức kế tiếp cùng chủ đề theo thứ tự manifest, qua đúng cửa của một chạm trên tường. Bức kế đã
      mở thì sang màn xem tranh của bức đó (chọn lưới, Jigsaw). Bức kế chưa mua thì game mở Store;
      bản dựng thử hiện dòng báo và giữ màn hoàn thành. Bức kế là Masterpiece, hoặc vừa xong bức
      cuối của chủ đề, thì bản dựng thử quay về phòng tranh với dòng báo, vì chưa có luật. Bản dựng
      thử không xét bức kế đã giải hay chưa.
    - Vẫn chờ Paul: UI-3 và INSET-1 chỉ có hai nút (PR #205 mục D3).
11. **Vuốt lên từ màn chính để vào phòng tranh.**
    - Đã sửa ở vòng này: với chuột, sau cú vuốt trang còn nhận thêm một cú bấm lên tranh, nên phòng
      tranh hiện ra rồi khoảng 1,2 giây sau trang tự nhảy sang màn chơi. Nay cú bấm đi kèm cú vuốt
      bị bỏ qua (mục 7).
    - Chưa kiểm được trên điện thoại: chỉ `.w-hang` khai `touch-action`, nên trình duyệt trên máy
      có thể tự cuộn và huỷ cú vuốt. Lối vào chắc chắn là dòng "Collection Archive…".
    - Chờ Paul: có nhận vuốt lên là một lối vào phòng tranh không?

### C. Lệch contract khác, đã kê từ các vòng trước

12. **Dấu cáo thay dấu "PF".** UI-3 §2.4 (nhắc lại ở UI-3.1 và UI-4) định nghĩa dấu hoàn thành là
    đĩa `disc` + vòng `tertiaryFox` + monogram "PF", "không `Image` mới, không asset nhị phân", và
    test đã khoá có `find.text('PF')`. Bản nháp dùng ảnh cáo chính thức (mục 3, điểm 3). Trả lời
    trong chat 23/12: đổi sang ảnh cáo. Vẫn chờ Paul: bản soát ghi UI-3 §2.4 để ngỏ nâng cấp này,
    nhưng phải tạo lại golden và mở khoá các ca test.
13. **Tường phòng tranh lệch SHELF-VIS-1.** So với ma trận trạng thái ở SHELF-VIS-1 §3:
    - tranh treo đúng tỉ lệ gốc, không có dòng tên dưới từng tranh (tên vẫn có cho trình đọc màn
      hình);
    - tranh khoá (T4, T5) không có đĩa khoá ở tâm từng tranh, chỉ một đĩa khoá cạnh dòng "The
      Level 1 Pack…";
    - Masterpiece chưa giải (T6, T7) có nền đen, "?" và viền vàng nhưng **không có pill
      "Masterpiece"**;
    - tranh đang dở (T2) hiện một mảnh gỗ nhỏ, **không có huy hiệu %**;
    - tranh đã giải (T3, T8) hiện dấu cáo, **không có ngày hoàn thành**.
14. **Chữ mới trên màn hình.** "Room II · Landscapes" (màn xem tranh), "5 of 16 pieces", số La Mã
    I đến V (phòng tranh), mục "The Story" ở màn xem tranh, tên bảo tàng cạnh tác giả; từ commit thứ
    năm thêm "Level 1 Pack" và "Store" ở màn chính khi tranh chưa mua. Từ commit thứ bảy có số
    catalogue "No. N" ở bốn màn: màn chính ("Landscapes · No. 38"; số đứng chỗ "Room II" vì nhãn
    hẹp, nên màn chính không còn "Room II"), thanh trên màn chơi ("NO. 38 · LANDSCAPES · 16 PIECES"),
    màn hoàn thành ("No. 38 · 16 pieces · finished") và màn xem tranh ("No. 38 · 13 of 25"). Từ
    commit thứ tám có "Settings", "Done" và ba dòng cài đặt trong hộp Restart. Các chuỗi của kệ đang
    được duyệt nguyên văn trong UI-5.
15. **Asset và màu mới.** Mặt sau mảnh ghép màu nâu vải bìa, hạt giấy, hình cáo ghép từ 14 mảnh
    splash, khung gỗ (hai sắc nâu) và đường chỉ (bốn sắc vàng đồng), hai luồng đèn. PLAY-1 §3 để
    "token/font/asset mới" ngoài phạm vi; các màu này chưa phải token của game.
16. **Khung nhưng chưa có passe-partout ở màn chính.** Bản yêu cầu ghi "khung + passe-partout".
    Màn chính hiện chỉ có khung gỗ sát tranh; thêm lớp giấy bo thì tranh nhỏ đi. Có khung, mỗi ô
    ghép ở bề rộng 384 đã nhỏ từ 76,8 còn 72,8.
17. **Chấm số lần gợi ý.** Nền mực chữ kem (em tính 13,6:1) thay cho nền đồng chữ kem của PR #205
    (em tính khoảng 3,6:1).
18. **Vùng chạm dưới 56.** `harness/thresholds.yaml:15` ghi `touch_target_dp: 56` cho điều khiển;
    sàn 48 cho nút phụ mới là đề xuất chờ Paul (PR #205 mục H1). Đo trên bản dựng thử, khung 384:
    Preview, Hint, nút lùi và Restart 48×48; ba nút cuối màn hoàn thành vẽ cao 40 và 30, vùng chạm
    cao 48; "Skip ›" từ commit thứ năm vẽ 65×34, vùng chạm 81×52; ô chọn lưới, Jigsaw và Words cao
    54. Đĩa ổ khoá ở màn chính chỉ là hình, không phải nút. Ở vòng này em
    nới vùng chạm (không đổi hình vẽ) của hai chỗ còn dưới 48: phím khay vẽ 52×38, vùng chạm nay
    52×48; nút Continue vẽ cao 46, vùng chạm nay cao 48. Không nút nào đạt 56.

### D. Lệch game hiện tại ở phần nhìn

19. Tranh ở màn chính bị cắt theo khung dọc 5 cột và bỏ lề giấy trắng của bản in, bản đồ. Đây là
    ảnh bìa của màn chính; việc cắt bàn ghép là điểm 2.
20. Tường phòng tranh màu nâu đậm ngay cả khi giao diện để Sáng. Màn chính và màn chơi vẫn theo
    Sáng hoặc Tối. Trả lời trong chat 23/12: nhận. Paul xác nhận trên PR.
21. Trên nền Sáng, lúc mở đầu màn hình tối đi khoảng nửa giây rồi mới sáng đèn.
22. Mảnh tự lật khi màn chính đứng yên là em thêm, để lúc nào cũng thấy hiệu ứng lật. Bỏ được.
23. Lúc 100%, đường nét mảnh ghép tan đi và ô tranh hiện liền (mục 3, điểm 9). Em chưa đối chiếu
    được bản dựng ở PR #205 giữ hay bỏ đường nét trên bàn ghép lúc 100%.
24. Thanh công cụ của bản nháp có nút "Swap painting" (trước là "Mở bức kế") cho xem lại đoạn mở đầu kể cả khi máy bật "Giảm
    chuyển động". Đây là công cụ của bản nháp, không đề xuất cho game.
25. **Nhãn "5 of 16" và hình "thiếu đúng một mảnh" không khớp nhau.** Màn chính vẽ bộ ghép gần xong
    (thiếu một mảnh) trong khi nhãn ghi 5 trên 16, và sau Continue còn 11 mảnh chưa đặt; người
    chơi dễ hiểu là chỉ còn một mảnh. Trả lời trong chat 23/12: giữ ý "mảnh cuối"; bản dựng thử
    giữ nguyên. Paul xác nhận trên PR.

### E. Luật cho mười bức ở màn chính (cần viết thành luật nếu nhận)

26. **Đang có ván ghép dở.** Bản nháp gộp hai việc: bức tới lượt cũng là bức "đang ghép dở" (5
    trên 16 mảnh). Game thật cần luật: lúc đang ghép dở thì màn chính hiện bức đó hay bức tới
    lượt, và nhãn cùng nút Continue đi theo bức nào (liên quan điểm 6). Câu trả lời 7 (mục 11) thêm
    một trường hợp: Masterpiece đang ghép dở hiện ở màn chính để hỏi chơi tiếp.
27. **Tên tranh.** Từ commit thứ mười, mọi màn hiện **tên đầy đủ** trong manifest, không rút gọn,
    không dấu "…" (câu 1, mục 13). Từ commit thứ mười ba, tên **không bao giờ nhỏ hơn 17 px** (17 sp
    trong app thật; mục 16). Thanh trên màn chơi: một dòng nhỏ dần từ 21 tới 17 px, vẫn dài thì xuống
    dòng ở 17 px; khối tên lớn dần xuống dưới, và bàn chơi nhường chỗ: khung bàn dịch xuống trong phần
    trống của bàn vuông, không đủ thì bàn nhỏ lại (có thể quá 10%, theo câu trả lời lúc 9:50 ngày 24/12).
    Nhãn màn chính: nhỏ dần tới 17 px, rồi dùng nét 700 và khoảng cách khít hơn; vẫn không vừa giữa khung
    tranh và dải Collection Archive thì bức tranh màn chính bớt một hàng mảnh. Khung truyện ở màn hoàn
    thành: tên nhỏ nhất 17 px, phần truyện cuộn nhường chỗ. Tên dài nhất trong cả 125 bức (145 ký tự,
    `landscapes_1_10`) đã thử trên cả mười bức (mục 7, mục 16). Trước commit thứ mười ba, nhãn màn chính
    xuống tới 12 px và thanh trên tới 11 px. Ảnh 04 và ảnh 15 chụp
    trước commit thứ mười. Tên tác giả vẫn bỏ phần trong ngoặc. Cột "Tên ngắn trên nhãn" ở mục 6 nay
    chỉ còn dùng cho ô chọn tranh của thanh công cụ bản nháp, không hiện trong giao diện.
28. **Phòng Space** chỉ có một tờ có màu (`space_1_11`); bức thứ hai là bản khắc một màu.
29. **Ba bức cùng của Hokusai** (sóng lớn, Phú Sĩ đỏ, gà trống). Muốn đa dạng hơn thì có dự bị.
30. **Năm trong manifest không khớp câu chuyện, ở hai bức.** Số liệu có sẵn trên `main`, PR này
    không đổi; sửa (nếu cần) ở `content/manifest.json`, do người giữ nội dung:
    - `landscapes_1_13` (sóng lớn): `creation_year` 1820, câu chuyện viết "about 1830";
    - `a1p18` (gà trống): `creation_year` 1822, câu chuyện viết "about 1832".

### F. Nguồn của yêu cầu

31. **Bản yêu cầu nhận diện 23/12.** Bản đó tới bên dựng nháp kèm lời ghi là yêu cầu của Paul; bên
    dựng nháp không tự xác minh được. Từ commit `6fac6f8`, tài khoản chủ repo đã đưa nguyên văn bản
    đó cùng bản rà khác biệt và hai concept vào `docs/proposals/NHAN-DIEN-PAPERFOX/`, ghi là bộ tài
    liệu của Paul. Tài liệu này dẫn tới thư mục đó, không chép lại. Bản rà tự ghi các đề xuất của
    nó chờ Paul phán (mục 12).

### G. Chưa dựng

32. Màn ngang (câu trả lời 5 bỏ việc bắt buộc xoay ngang); Menu, Store, Settings, Sound (mới có
    danh sách mục); chế độ Words; kéo thả thật; hành vi khi chạm tranh khoá và Masterpiece; luật cho
    "Next painting" khi bức kế là Masterpiece hoặc hết chủ đề (điểm 10); Masterpiece đang dở ở màn
    chính (điểm 7).

## 6. Mười bức tranh ở màn chính

Tên, tác giả, năm chép từ `content/manifest.json` (`main` `01ab0ad`). "Vị trí" là thứ tự của bức
trong chủ đề.

Từ commit thứ mười nhãn hiện tên trong manifest; cột "Tên ngắn" chỉ còn ở ô chọn tranh của thanh
công cụ bản nháp (mục 5, điểm 27).

| Lượt | Chủ đề | Tên trong manifest | Tên ngắn (thanh công cụ bản nháp) | Tác giả, năm | Vị trí | Mã |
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

**Chạy lại ở commit thứ mười ba (tên không nhỏ hơn 17 px), trên đúng bản sao trong PR (`prototype/`).**
Cả loạt `tools/run7.sh` chạy lại và đều qua. Thêm `tools/t14_floor.js`: đặt tên dài nhất cả bộ (145 ký
tự) lên từng bức trong mười bức, đo nhãn màn chính rồi bấm Continue đo thanh trên màn chơi. `run7.sh`
chạy nó ở 440×821, cỡ A23 (440×767), 375×667 và 360×740 (cửa sổ thử đóng sau 30 giây, nên mỗi lượt ba
bức). Kết quả ở mọi cỡ và cả mười bức: tên đủ, 17 px, không cắt, thanh trên kết thúc trên khung bàn,
nhãn màn chính nằm trong dải giữa khung tranh và dải Collection Archive. Bàn nhỏ đi bao nhiêu và tranh
màn chính bớt mấy hàng ở mục 16. Tên dài nhất nền tối cũng chạy ở A23, 375×667 và 360×740
(`longd…`). Cửa sổ ngang 821×440 vẫn hiện ghi chú "Draft note" xoay dọc, vì bản dựng thử chỉ có màn dọc;
màn ngang thuộc PR #205.

**Chạy lại ở commit thứ mười hai (thanh công cụ và bảng Options bằng tiếng Anh, lượt đo 375×667), trên
đúng bản sao trong PR (`prototype/`).** Cả loạt `tools/run7.sh` chạy lại và đều qua như commit thứ mười
một. `run7.sh` thêm lượt `long375` ở cửa sổ 375×667 (khung game 375×629), nên số đo ở cỡ này nay do bộ
kiểm đo, không còn là đo tay (D3). Thanh công cụ ở cửa sổ rộng 360, 375 và 440: không chữ nào bị cắt,
thanh không tràn; bảng Options mở ra ở 360 và 440 không có nút hay chữ bị cắt. Nút khay đổi thành
"Rail" và "Paper" vì "Hanging rail" bị cắt ở cửa sổ rộng 360. Trang mang `lang="en"`, tiêu đề
"PaperFox Album UI Draft".

**Chạy lại ở commit thứ mười một ("Settings", chữ tiếng Anh trong khung game, tên dài ở cỡ A23), trên
đúng bản sao trong PR (`prototype/`).** Cả loạt `tools/run7.sh` chạy lại ở 440×821 và đều qua như commit
thứ mười. `run7.sh` nay nhận cỡ cửa sổ cho từng lượt chạy, và thêm hai lượt của `t8_long.js`:

- Cỡ A23: cửa sổ 440×767 cho khung game 384×729 như bản soát (N4). Trước khi sửa, tên dài nhất (145 ký
  tự) ở 12 px kết thúc ở 115, khung bàn bắt đầu ở 112, tức chạm vào khung 3 điểm. Nay thanh trên nhỏ
  tiếp tới 11 px với dòng khít hơn: tên kết thúc ở 100, cách khung bàn 12. Nhãn màn chính ở cỡ này 13 px.
- Máy nhỏ 360×740 (khung game 360×702): tên kết thúc ở 107, khung bàn ở 112. Ở 375×667 (khung
  375×629): 100 và 112 (ở commit này đo tay; từ commit thứ mười hai là lượt `long375` của `run7.sh`). Cách cuối cùng (bỏ dòng "NO. 38 · LANDSCAPES · 16 PIECES" dưới tên nếu 11 px
  vẫn không vừa) chưa phải dùng ở cỡ nào đã thử.
- Menu chính ghi "Settings"; không còn chữ "Setting" thiếu s trong bản dựng thử.
- Trong khung game không còn chữ tiếng Việt: các ghi chú của bản nháp (Store, tranh khoá,
  Masterpiece, Next painting, Words, màn ngang) nay bằng tiếng Anh và mở đầu bằng "Draft note"; khung
  game mang `lang="en"`. Ở commit này thanh công cụ của bản nháp và bảng Tuỳ chọn vẫn bằng tiếng Việt
  vì là công cụ xem nháp, không thuộc game; lý do đó không còn áp dụng từ commit thứ mười hai.

**Chạy lại ở commit thứ mười (tên đầy đủ, số theo chỗ treo, tai mảnh theo PLAY-1 §2.5), trên đúng
bản sao trong PR (`prototype/`), cỡ 440×821.** Cả loạt `tools/run7.sh` chạy lại và đều qua: đường nét
lúc hoàn thành lệch 0 ở mọi lưới, kể cả hai bàn chữ nhật; cỡ khung và bàn không đổi. Thêm hai kịch bản:

- `tools/t8_long.js`: đặt tên dài nhất trong cả bộ (145 ký tự) lên bức đang hiện rồi đổi tranh bằng ô
  chọn của bản nháp. Nhãn màn chính: đủ tên, 12 px nét 700, mọi dòng trong nhãn, nhãn nằm dưới khung
  và trên dải Collection Archive, không đè con cáo, không dấu "…" (nền sáng, nền tối, tranh đã mua và
  chưa mua). Bấm Continue: thanh trên màn chơi đủ tên, 15 px trên bốn dòng, không chạm nút lùi hay
  Restart, khối tên kết thúc ở 127 còn khung bàn bắt đầu ở 136. Tranh chưa mua thì Continue là Store,
  không vào màn chơi.
- `tools/t10_knob.js`: vẽ một mảnh bốn tai ra ngoài bằng chính hàm vẽ mảnh của bản nháp và đo tai. Bàn
  ngang 356×273 (ô 89,0×68,3, `u` 77,9): tai vươn 15,8 đến 16,0 ở cả bốn cạnh, đúng `0,20u` = 15,6 cộng
  khử răng cưa; trước đây co theo trục là 13,7 trên dưới và 17,8 hai bên. Bàn dọc 275×356: 15,3 đến
  16,0 (trước là 17,8 và 13,8). Bàn vuông 356×356: 18,0 cả bốn cạnh, như cũ.
- `t8_label.js` và `t8_home.js` nay đòi tên đầy đủ ở cả mười bức. Tên sóng của Hokusai (139 ký tự):
  nhãn màn chính 12 px, thanh trên 15 px bốn dòng; tờ Phú Sĩ đỏ (69 ký tự): nhãn 16 px, thanh trên
  15 px hai dòng. Thanh trên của cả mười bức nằm trên khung bàn.

**Chạy lại ở commit thứ chín (hộp Restart nền tối và bản soát `54646e9`), trên đúng bản sao trong PR
(`prototype/`), cỡ 440×821.** Cả loạt `tools/run7.sh` chạy lại và đều qua như commit thứ tám: đường nét
lúc hoàn thành lệch 0 ở mọi lưới, cỡ khung và bàn không đổi. `t9_settings.js` nay in thêm màu nền của
hộp và độ tương phản thấp nhất của chữ trong hộp:

- Nền sáng: hộp nền `#FFFDF8`, chữ mờ nhất tương phản 9,7:1, như trước.
- Nền tối: hộp và phần Settings nền `#33291F` (màu `--paper-hi` của nền tối), chữ `#F1E6CF` và
  `#C9BBA3`, chữ mờ nhất tương phản 7,5:1; đường kẻ giữa các dòng `#6A5A48`, đường trên Settings
  `#8A7860`. Hộp vẫn hỏi lại trước khi chơi lại; đóng Settings vẫn về đúng ván 8 trên 16.
- `t8_label.js` (F2) nay đo vị trí thật của từng dòng chữ so với ô của nó, và kiểm tên cùng dòng phụ
  ở thanh trên không chạm nút lùi và Restart; `t8_home.js` (mới) kiểm nhãn màn chính. Cả hai chạy với
  cả mười bức (F3). Mọi tên đều nằm trong ô ("inside"), không chỗ nào cắt bằng dấu ba chấm, mọi nhãn
  có số "No. N". Để chắc phép đo bắt được lỗi, em ép một tên to quá ô thì cả hai script đều báo
  "SPILLS". Phép đo cho phép phần chữ nhô quá dòng do khoảng cách dòng hẹp (nửa phần chênh giữa
  chiều cao chữ và chiều cao dòng), vì đó không phải tràn.
- Bản dựng thử chỉ có màn dọc, nên hộp nền tối ở màn ngang không có ở đây; màn ngang thuộc PR #205.

**Chạy lại ở commit thứ tám (hộp Restart), trên đúng bản sao trong PR (`prototype/`), cỡ 440×821.**
Cả loạt `tools/run7.sh` chạy lại và đều qua như commit thứ bảy. Thêm `tools/t9_settings.js`, nền sáng
và nền tối:

- Thanh trên: nút lùi và Restart. Bấm Restart thì hộp hỏi lại hiện ra, các dòng theo thứ tự "Start
  this puzzle again?", "Keep playing", "Restart", "Settings"; mỗi nút cao ít nhất 48 điểm; câu hỏi
  không có dòng Sound.
- Bấm Settings: câu hỏi ẩn đi, hộp rộng 260 hiện Settings, Sound (Music on · Effects on · Feedback:
  Haptic), Theme (Light hoặc Dark theo nền đang dùng), Keep screen on, Done; hộp nằm trong màn hình;
  ván vẫn 8 trên 16.
- Bấm Done: hộp đóng, vẫn ở màn chơi, vẫn 8 trên 16. Bấm Restart lần nữa thì lại thấy câu hỏi, không
  thấy phần cài đặt. "Keep playing" đóng hộp, ván giữ nguyên.

**Chạy lại ở commit thứ bảy (ba chỗ lệch với bộ tài liệu nhận diện), trên đúng bản sao trong PR
(`prototype/`), cỡ 440×821.** Cả loạt `tools/run7.sh` chạy lại và đều như commit thứ sáu: khung mới
không đổi cỡ nào (khung giấy 368, bàn 356; bàn chữ nhật 275×356 và 356×273), đường nét lúc hoàn thành
lệch 0 ở mọi lưới. Thêm `tools/t8_label.js`; ở commit thứ bảy em chạy tay đủ mười bức, còn `run7.sh`
khi đó chỉ chạy năm bức (bản soát `54646e9`, F3; từ commit thứ chín `run7.sh` chạy đủ mười):

- Không chỗ nào trên màn cắt chữ bằng dấu ba chấm. Câu "không tên nào tràn khỏi ô" ở commit thứ bảy
  chưa được script kiểm hết (F2); commit thứ chín thêm phép đo chữ so với ô (khối commit thứ chín ở
  trên). Tên ở màn hoàn
  thành là tên đầy đủ trong manifest, nhỏ dần theo độ dài (21, 18 hoặc 16 px; từ commit thứ mười ba nhỏ
  nhất 17 px); tên dài nhất, tờ sóng của Hokusai, chiếm năm dòng.
- Ở commit thứ bảy (đã thay từ commit thứ mười: tên đầy đủ ở mọi màn, mục 5 điểm 27; từ commit thứ
  mười ba không nhỏ hơn 17 px, mục 16): màn chơi và màn chính dùng tên đầy đủ khi tên dài tới 44 ký tự,
  quá thế thì dùng tên tới chỗ ngắt tự nhiên trong `picks.js` (ví dụ "Under the Wave off Kanagawa"),
  không dấu ba chấm. Tên ở thanh trên nhỏ dần tới 15 px rồi mới xuống hai dòng.
- Số catalogue có ở nhãn màn chính, dòng dưới tên ở màn chơi, dòng trên tên ở màn hoàn thành và màn
  xem tranh.
- Bàn chơi và cả bức tranh lúc 100% đều có khung, nền sáng và nền tối.

**Chạy lại ở commit thứ sáu (câu 4: cả bức tranh và bàn chữ nhật), trên đúng bản sao trong PR
(`prototype/`), cỡ 440×821.** Cả loạt `tools/run7.sh` dưới đây chạy lại sau commit này, thêm:

- Cả bức tranh lúc 100% (`tools/t7_full.js`), cả mười bức: khung cuối đúng hình bản in (chênh dưới
  0,1%), cả bản in nằm trong khung, ở trên bảng câu chuyện và trong màn hình, bàn ghép đã ẩn. Với
  sáu bức `focal_crop`, khung đầu của lúc mở ra trùng đúng ô bàn ghép (lệch dưới 1 điểm), và phần
  bản in hiện trong khung đầu đúng là phần bàn đã cắt; so ảnh chụp khung đầu với ảnh chụp bàn
  ghép thì giống bằng mắt (chênh trung bình 5 trên 255, do hai ảnh nguồn khác cỡ). Bốn bức tỉ lệ
  gốc không có lúc mở ra.
- Bàn chữ nhật: tờ hoàng đạo (dọc) 275×356, khung giấy 287×368, mảnh trong khay 83×107; Alexandria
  (ngang) 356×273, khung 368×285, mảnh trong khay 109×85. Đường nét lúc hoàn thành lệch 0 ở 3×3 và
  6×6 tranh dọc, 6×6 tranh ngang nền tối, 4×4 tranh ngang vào thẳng màn hoàn thành. Hint trên tranh
  dọc: viền hơn 1.900 điểm ảnh, còn 0 sau 0,6 giây.
- "Play again" sau khi hiện cả bức tranh (`tools/t7_again.js`): hết lớp cả bức tranh, bàn hiện
  lại, 0 trên 16, đủ 16 mảnh trong khay.

**Chạy lại ở commit thứ năm (theo câu trả lời trong chat), trên đúng bản sao trong PR
(`prototype/`), cỡ 440×821.** `tools/run7.sh` chạy cả loạt dưới đây. Trước lần chạy cuối em xoá bộ
nhớ đệm của trình duyệt chụp, vì có một lần nó dùng lại tệp CSS cũ.

- Bấm lần lượt qua mọi màn bằng `tools/flow7.js` (thay `flow4.js`, vốn đi theo bức số 1, nay là
  tranh chưa mua), mở trang với `?still=1&pick=8`, như người chưa mua: màn chính → phòng tranh →
  đổi phòng → tranh khoá → tranh đã mở khác → về phòng tranh → xem tranh → Jigsaw → đặt 11 mảnh →
  câu chuyện → Skip → "Next painting" (bức kế chưa mua: dòng báo Store, màn giữ nguyên) → nút lùi
  về phòng tranh → về màn chính → đổi bức (bức chưa mua: ổ khoá, nút Store) → chọn bức trong Tuỳ
  chọn → Store → bật "Đã mua" → Continue → màn chơi. Mọi bước tới đúng màn, không có lỗi script.
  Tệp thiếu duy nhất là ảnh lớn của `landmarks_1_03`; màn xem tranh thay bằng ảnh treo tường (mục 1).
- Màn chính với bức chưa mua (`tools/t7_lock.js`, `?still=1&pick=1`): lớp mờ 364×510 màu
  `#140F0A` 40%, đĩa ổ khoá 48×48, dòng "Level 1 Pack", thước tiến độ ẩn, nút "Store". Bấm nút và
  chạm tranh: dòng báo Store, vẫn ở màn chính, không có mảnh bay. Trên tường, bức đó tối đèn và
  không có mảnh gỗ. Bật "Đã mua": hết lớp mờ và ổ khoá, Continue vào màn chơi.
- Đoạn mở đầu với bức chưa mua (chụp ở 1,3 giây, 2,3 giây và 3,4 giây): bộ ghép lật như thường,
  lớp mờ và ổ khoá hiện sau khi lật, dòng "Level 1 Pack" hiện cùng các dòng nhãn khác. Màn chính
  có ổ khoá cũng chụp ở 375×667, 360×740, 430×932 và nền tối.
- "Next painting" (`tools/t7_next.js`): bức 8 khi chưa mua: dòng báo Store, màn hoàn thành giữ
  nguyên; bức 8 khi đã mua: sang màn xem tranh của `landmarks_1_03`; bức 10 (vị trí 25) khi đã mua:
  về phòng tranh Space với dòng báo hết chủ đề.
- Skip (`tools/t7_skip.js`): nút Skip rõ hẳn trong lúc câu chuyện còn đang hiện dần; bấm Skip thì
  dòng "Time played", "Next painting" và hai nút kia nằm trong khung nhìn ngay khung hình kế, rõ hẳn
  sau 0,25 giây; nút Skip mờ đi.
- Thanh trên và Restart (`tools/t6_restart.js`, đã sửa cho thanh mới; ảnh 10): có nút lùi và nút
  Restart, không có nút ba gạch, không có dòng Sound ở câu hỏi. Restart hỏi lại, ván vẫn 8 trên 16; "Keep
  playing" giữ ván; Restart trong câu hỏi xoá ván (0 trên 16, đủ 16 mảnh); nút lùi về phòng tranh.
- Đường nét lúc hoàn thành (`seam5.js` cùng `t6_seam.js`): lệch 0 ở 4×4 nền sáng và nền tối (vào
  thẳng màn hoàn thành), ở 6×6 nền sáng và nền tối và ở 3×3, đo 1,6 giây sau mảnh cuối; đo ở 200
  ms thì đường nét còn đang tan.
- Vuốt lên (`t6_swipe.js`, `pick=8`): phòng tranh sau 1 giây và 3 giây; về màn chính rồi chạm
  tranh thì vào màn chơi. Hint rồi mảnh cuối (`t6_hint.js`): viền gợi ý 2.653 điểm ảnh, còn 0 sau
  0,6 giây, bàn ghép lệch 0. "Giảm chuyển động" (`t6_reduce.js`, chạy với `pack=1` vì nút "Mở bức
  kế" đưa sang một bức chưa mua): kết quả như ở commit thứ tư.
- Kích thước (`t6_measure.js`): nút lùi và Restart 48×48 (hình 24), Hint 48×48, khung giấy 368,
  tranh 356, ô khay 107.

**Đã chạy ở commit thứ tư (sau bản soát), trên đúng bản sao trong PR (`prototype/`), cỡ 440×821.**
Phần nào commit thứ năm đổi (menu màn chơi, kịch bản `flow4.js`) đã chạy lại ở trên.

- Bấm lần lượt qua mọi màn bằng `tools/flow4.js` (bỏ ở commit thứ năm, còn trong lịch sử commit), mở trang với `?still=1&pick=1` vì kịch bản đi
  theo bức số 1 (màn chính → phòng tranh → đổi phòng → tranh khoá → tranh đã mở → xem tranh →
  Jigsaw → đặt 11 mảnh → câu chuyện → Skip → về phòng tranh → về màn chính → đổi bức hai lần →
  chọn bức trong Tuỳ chọn → Continue → màn chơi): mọi bước tới đúng màn, không có lỗi script,
  không thiếu tệp. Bản trước của tài liệu không ghi lần chạy lại sau commit thứ ba; lần đó có
  chạy, và lần này chạy lại sau mọi thay đổi của commit thứ tư.
- Màn hoàn thành không còn đường nét (`tools/seam5.js` cùng `tools/t6_seam.js`): so từng điểm ảnh
  của bàn ghép với ảnh bàn ghép vẽ liền (ảnh **đã cắt vuông**, xem mục 5 điểm 2), lệch 0 ở lưới
  4×4 nền sáng và nền tối (vào thẳng màn hoàn thành), ở lưới 6×6 nền sáng và nền tối (ghép đủ 36
  mảnh) và ở lưới 3×3. Đo ở 200 ms sau mảnh cuối thì đường nét còn đang tan.
- Vuốt lên rồi không tự nhảy sang màn chơi (`tools/t6_swipe.js`, chuỗi sự kiện như chuột: ấn, kéo
  lên 160, nhả, rồi cú bấm đi kèm): phòng tranh hiện ra và vẫn là phòng tranh sau 1 giây và 3
  giây. Về màn chính rồi chạm tranh bình thường thì vẫn vào màn chơi.
- Hint rồi đặt ngay mảnh cuối (`tools/t6_hint.js`): viền gợi ý đang sáng (hơn 2.000 điểm ảnh trên lớp
  gợi ý) mất hẳn trong 0,6 giây đầu của màn hoàn thành; bàn ghép lệch 0 so với ảnh liền.
- Restart hỏi lại (bản cũ của `tools/t6_restart.js`, khi Restart còn nằm trong menu): bấm "Restart" hiện câu hỏi, ván vẫn 8 trên 16;
  "Keep playing" đóng menu, ván giữ nguyên; mở lại menu thì về danh sách thường; chọn "Restart"
  trong câu hỏi mới xoá ván (0 trên 16, đủ 16 mảnh trong khay, lời đọc cho trình đọc màn hình cũng
  về 0).
- "Giảm chuyển động" (`tools/t6_reduce.js`, giả lập bằng cách cho `matchMedia` trả lời là máy đang
  bật): "Mở bức kế" vẫn chạy đoạn mở đầu một lần; hết đoạn đó trang theo lại cài đặt của máy
  (trước đây trang bỏ qua cài đặt này tới khi tải lại); Continue vào thẳng màn chơi, không có mảnh
  bay; ghép xong thì đường nét mất ngay, đo ở 450 ms đã lệch 0.
- Vùng chạm nới thêm của phím khay và nút Continue nhận chạm ở ngay ngoài mép hình vẽ.
- Kích thước ở mục 5, điểm 3 và 18 đo bằng `tools/t6_measure.js`.
- Dựng lại từ thư mục trống: chạy `prep1.py`, `prep2.py`, `prep4.py` vào một thư mục trống rồi so
  từng tệp với `prototype/`: 171 trên 173 tệp sinh ra (ảnh, `js/data.js`, `js/picks.js`) trùng
  từng byte. Hai tệp khác là hai ảnh hạt giấy (mục 9). `prep2.py` chạy một mình vào thư mục trống
  cũng xong, không còn dừng vì thiếu thư mục `js/`.
- `app.js` và các kịch bản kiểm qua được kiểm cú pháp của `node`.

**Kiểm ở các vòng trước, chưa chạy lại ở commit thứ tư** (các phần này không đổi ở commit thứ ba
và thứ tư):

- Cả mười bức ở màn chính, cỡ 440×821: tranh phủ kín khung, chủ thể không bị chỗ trống của mảnh
  cuối che, nhãn không tràn (ảnh 01, 02).
- Đoạn mở đầu ở bốn thời điểm, nền tối, bảng Tuỳ chọn, mảnh cuối giữa đường bay, màn chơi, màn
  hoàn thành, màn xem tranh, phòng tranh (ảnh 03, 04).
- Cỡ 375×667, 360×740 và 430×932 với các tên dài nhất (ảnh 05).
- Mở lại trang 13 lần liên tiếp trong cùng một trình duyệt (`tools/rot.py`): đủ mười bức theo
  đúng thứ tự rồi quay vòng.
- Đối chiếu `content/manifest.json`: không bức nào trong mười bức và mười một bức dự bị là
  Masterpiece.
- Sau khi đổi nền lúc đã ghép xong, tranh vẫn liền; "Play again" thì ván mới có lại đường nét
  (ảnh 09).

## 8. Chưa kiểm được

- **Chưa thử trên iPhone thật hay máy Android A23.** Độ mượt của 31 mảnh lật cùng hai luồng đèn
  chưa đo được từ ảnh chụp.
- **Vuốt lên trên màn cảm ứng chưa thử.** Lần kiểm ở mục 7 dùng chuỗi sự kiện như chuột trên máy
  tính. Trên Chrome Android hay Safari, trình duyệt có thể huỷ cú vuốt (mục 5, điểm 11).
- Kéo thả thật: bản dựng thử đặt mảnh bằng một chạm, nên không nói được gì về cảm giác kéo.
- Store chưa dựng, nên luồng mua gói Level 1 từ màn chính và từ "Next painting" mới là dòng báo.
- Bàn chữ nhật mới dựng cho bốn bức của bản dựng thử; 50 tranh tỉ lệ gốc còn lại chưa xem. Tranh
  dài quá 1,5 chưa có bức nào để thử phần cắt theo trần.
- Các dòng trong phần Settings của hộp Restart chỉ để xem: chưa bật tắt được Sound, Theme hay Keep
  screen on từ đó.
- Khung bàn chơi và số catalogue mới xem ở mười bức; khung chưa thử ở bàn 3×3 và 6×6 nền tối trên
  máy thật, và chưa đo độ tương phản của chỉ đồng trên nền tối.
- Hộp Restart nền tối mới có ở màn dọc; bản dựng thử không có màn ngang.
- Tên rất dài ở 17 px, bàn nhỏ đi tới 21% và tranh màn chính bớt một hàng mới xem trên máy tính; chưa
  xem trên điện thoại thật và với chữ phóng to. Cỡ 17 sp của app thật không đổi được sang px của trình
  duyệt một cách chắc chắn khi người dùng phóng to chữ. Tai mảnh mới đo ở bàn 4×4; các lưới khác dùng cùng công thức nhưng chưa đo riêng.
- Ổ khoá và dòng "Level 1 Pack" ở màn chính chưa xét với chữ phóng to và TalkBack.
- Đoạn đường nét tan lúc hoàn thành chưa xem trên điện thoại thật.
- "Giảm chuyển động" mới kiểm phần do script điều khiển, bằng giả lập. Phần quy định trong CSS
  (`@media (prefers-reduced-motion: reduce)`) chưa kiểm được trên máy bật cài đặt này thật.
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
- `ALBUM-UI/prototype/`: bản dựng thử vòng 4 cùng các sửa đổi của commit thứ ba đến thứ mười ba. Gồm
  `index.html`, `css/`, `js/`, `fonts/` (năm tệp phông giống hệt `assets/fonts/` của game, kèm hai
  tệp giấy phép OFL) và `img/` (125 ảnh treo tường, 19 ảnh lớn cho màn xem tranh và cho cả bức tranh lúc 100%, 10 ảnh bàn ghép
  và 10 ảnh bìa màn chính, hình cáo, hạt giấy). Mọi ảnh tranh đều cắt và thu nhỏ từ
  `content/packs/` của game. Khoảng 11 MB.
- `ALBUM-UI/anh/`: 19 tấm ảnh kiểm.
- `ALBUM-UI/tools/`:
  - `prep1.py`, `prep2.py`, `prep4.py`: cắt ảnh và sinh dữ liệu từ repo (cần Pillow). Chạy theo
    thứ tự đó vào một thư mục trống thì ra đủ mọi tệp sinh ra của `prototype/`; mỗi script cũng
    chạy riêng được.
  - `shot.py`, `rot.py`: chụp và mở lại trang bằng WebKitGTK.
  - `flow7.js` (thay `flow4.js`), `t7_lock.js`, `t7_next.js`, `t7_skip.js`, `t7_full.js`,
    `t7_again.js`, `t8_label.js`, `t8_home.js`, `t8_long.js`, `t9_settings.js`, `t10_knob.js`, `seam5.js`,
    `t6_seam.js`, `t6_swipe.js`, `t6_hint.js`, `t6_restart.js`, `t6_reduce.js`, `t6_measure.js`:
    các kịch bản kiểm ở mục 7. Chạy bằng `shot.py`, đưa nội dung tệp vào tham số script (các tệp
    `t6_seam`, `t6_hint`, `t6_reduce` cần `seam5.js` đứng trước). `run7.sh` chạy cả loạt với đúng
    địa chỉ của từng kịch bản.

Nguồn của các ảnh không phải tranh:

- `img/fox.webp`: ảnh cáo chính thức `assets/splash/card_fox.png`, chỉ thu nhỏ (`prep1.py`).
- `img/fox-body.webp`, `img/leaf.webp`, `img/leaf-sh4.webp`: ghép và chép từ `assets/splash/`
  (`prep2.py`). `prep2.py` còn sinh ba ảnh bóng `leaf-sh8`, `leaf-sh16`, `leaf-sh32` mà bản dựng
  thử không dùng, nên không đưa vào PR.
- `img/back.webp` (mặt sau mảnh ghép): `prep2.py` vẽ, màu lấy từ mảnh gỗ chính thức.
- `img/paper.png`, `img/paper-light.png` (hạt giấy): do script của vòng 1 vẽ từ nhiễu ngẫu nhiên
  và vài sợi giấy, **không lấy từ nguồn ngoài nào**. Hai tệp trong PR ra từ một lần chạy sau của
  cùng công thức với hạt nhạt hơn mà em không giữ lại con số chính xác. `prep1.py` đặt lại độ đậm
  và màu theo số đo của hai tệp đó, nên dựng lại sẽ ra hạt giấy cùng kiểu, cùng độ đậm, **không
  trùng từng byte**. Bản dựng thử dùng hai tệp đang có trong PR.

Bản trước của tài liệu ghi kịch bản cắt ảnh của vòng 1 để ngoài vì "ảnh của nó không còn dùng":
sai. Ba ảnh `fox.webp`, `paper.png`, `paper-light.png` vẫn dùng; phần sinh ra ba ảnh đó nay là
`prep1.py`. Phần còn lại của kịch bản vòng 1 (ảnh bìa, bàn ghép và ảnh nhỏ của vòng 1) đúng là
không còn dùng.

Để ngoài PR, hiện nằm ở thư mục làm việc của bên dựng nháp
(`game-puzzle/giao-dien-album-2026-12-23/`, ngoài repo; cần thì James đưa lên sau):

- Nguồn của ba vòng trước (`nguon/`, `nguon-vong-2/`, `nguon-vong-3/`): đã bị vòng 4 thay.
- Ảnh kiểm còn lại của bốn vòng và các tấm so sánh dùng khi chọn mười bức.
- Ghi chú riêng của từng vòng (`GHI-CHU.md`, `GHI-CHU-VONG-2.md` đến `-4.md`): nội dung còn hiệu
  lực đã gộp vào tài liệu này.

## 10. Đối chiếu với bản soát của phòng Game design (issue #2, soát ở head `5d14e94`)

"Đã sửa" là sửa trong commit thứ tư. "Chờ Paul" là thiết kế giữ nguyên, điểm đã kê ở mục 5. Câu
trả lời trong chat cho 13 câu hỏi và phần commit thứ năm dựng theo đó ở mục 11.

| Mục của bản soát | Xử lý | Ở đâu |
|---|---|---|
| Ca biên: viền Hint còn trên tranh khi vừa xong | Đã sửa | mục 7 |
| 1. Hai nút bị giấu ở màn hoàn thành | Chờ Paul; tài liệu đã sửa chỗ ghi sai | mục 5 điểm 1, mục 4 |
| 2. Tranh bị cắt vuông; màn hoàn thành in ô vuông | Chờ Paul; tài liệu đã sửa chỗ ghi sai, thêm bảng số | mục 5 điểm 2, mục 4 |
| 3. Hình học màn chơi lệch PLAY-1 | Chờ Paul; tài liệu đã sửa chỗ ghi sai, thêm số đo | mục 5 điểm 3, mục 4 |
| 4. Bỏ nút lùi và Sound, "Restart" không hỏi lại | Đã sửa phần hỏi lại; phần còn lại chờ Paul | mục 5 điểm 4, mục 7 |
| 5. Luật chọn tranh và Masterpiece | Chờ Paul | mục 5 điểm 5, 6, 7 |
| 6. Khay thanh treo | Chờ Paul | mục 5 điểm 8 |
| 7. Panorama | Chờ Paul | mục 5 điểm 9 |
| 8. "Next painting" không có luật | Chờ Paul; đã ghi vào giới hạn và phần chưa dựng | mục 1, mục 5 điểm 10 và 32 |
| 9. Vuốt lên rồi tự nhảy sang màn chơi | Đã sửa lỗi; chưa thử trên màn cảm ứng | mục 5 điểm 11, mục 7, mục 8 |
| 10. Thiếu chỗ lệch SHELF-VIS-1 §3 | Đã kê thêm | mục 5 điểm 13 |
| 11. Bằng chứng bấm thử cũ | Đã chạy lại và ghi rõ theo commit | mục 7 |
| 12. Năm sai trong manifest | Đã ghi cho người giữ nội dung; PR không đổi `content/` | mục 5 điểm 30 |
| 13. Nhãn "5 of 16" và "thiếu đúng một mảnh" | Chờ Paul | mục 5 điểm 25 |
| 14. "Giảm chuyển động" bị tắt sau một cú bấm | Đã sửa | mục 7 |
| 15. "The Story" và ảnh lớn chưa đủ | Đã ghi là giới hạn của bản dựng thử | mục 1 |
| 16. Script không dựng lại được từ thư mục trống | Đã sửa; hai ảnh hạt giấy không trùng từng byte | mục 7, mục 9 |

| Câu hỏi của bản soát cho Paul | Điểm ở mục 5 |
|---|---|
| 1. Hai nút luôn thấy, hay câu chuyện trước | 1, 18 |
| 2. "Next painting" | 10 |
| 3. Hình học màn chơi | 3 |
| 4. 54 tranh tỉ lệ gốc; màn hoàn thành toàn tranh hay ô vuông | 2 |
| 5. "Bỏ panorama" nghĩa nào | 9 |
| 6. Bỏ Bàn đọc và năm folio; tranh khoá lên màn chính | 5, 6 |
| 7. Masterpiece đang dở ở màn chính | 7 |
| 8. Khay | 8 |
| 9. Nút lùi, nút Sound, "Restart" | 4 |
| 10. Dấu "PF" hay ảnh cáo | 12 |
| 11. Tường nâu đậm khi giao diện Sáng | 20 |
| 12. "Mảnh cuối" hay vẽ đúng tiến độ | 25 |
| 13. Bản yêu cầu 23/12 | 31 |

## 11. Câu trả lời trong chat cho 13 câu hỏi (23/12/2026)

Chủ dự án trả lời theo số câu của bản soát lúc 14:35 ngày 23/12 (giờ Melbourne), nói rõ thêm câu 6
lúc 14:49, câu 1 lúc 17:36 và 17:39, câu 4 lúc 17:52 và 17:55, câu 9 lúc 22:44 đến 22:46 và 23:11. Bên dựng nháp không tự xác minh được tin là của James hay của
Paul, nên mỗi dòng dưới đây là **lời trong chat, chưa phải quyết định của Paul**. Câu trả lời được
tóm lại, không chép nguyên văn. Cột cuối là điều khoản đã khoá mà câu trả lời đổi; các điểm đó vẫn
cần Paul ghi trên PR.

| Câu | Trả lời trong chat | Bản dựng thử (commit thứ năm đến thứ mười ba) | Còn mở | Contract cần Paul sửa (điểm ở mục 5) |
|---|---|---|---|---|
| 1. Màn hoàn thành | Câu chuyện trước, nút sau khi đọc xong; nút Skip hiện sẵn từ đầu cho ai không muốn đọc; bấm Skip thì ba nút và "Time played" hiện ngay | Đã dựng: Skip có khung, hiện cùng câu chuyện; bấm là hiện ngay | | S4-05 C1, UI-3 §2.2 (1) |
| 2. Next painting | Có nút; bức kế chưa mua thì bấm vào mở Store mua gói Level | Đã dựng; Masterpiece hoặc hết chủ đề thì về phòng tranh | Bức kế là Masterpiece hoặc đã giải | UI-3, INSET-1 (10) |
| 3. Hình học màn chơi | Theo PR #205 | Giữ như đang dựng (69, 356, 64) | | PLAY-1 §2.17, §2.20(C)(D) (3) |
| 4. 54 tranh tỉ lệ gốc | Theo khuôn ô đang có; sau đó: màn hoàn thành hiện cả bức tranh, và bàn nhóm tỉ lệ gốc là chữ nhật theo tỉ lệ tranh, cạnh dài tối đa 1,5 lần cạnh ngắn; riêng tranh dọc, trần đo theo chiều nào thì để sau (mục 13, câu 4) | Đã dựng: bàn chữ nhật cho bốn bức tỉ lệ gốc; nhóm `focal_crop` giữ bàn vuông; cả mười bức hiện cả bản in lúc 100% | | CROP-1 §2.4 chưa ghi trần 1,5; nay khớp PLAY-1 §2.8 (2) |
| 5. Panorama | Bỏ bắt buộc xoay ngang, bỏ hẳn bốn bức, thay bằng bốn bức khác; Masterpiece thay bằng Masterpiece | Chưa đổi tranh nào, chờ danh sách thay được duyệt | Bốn bức thay, Paul duyệt | PLAY-1 §2.11, CROP-1 §2.4 (9) |
| 6. Màn chính | Bỏ màn Bàn đọc và năm folio; tranh chưa mua hiện mờ, có ổ khoá | Đã dựng màn chính có ổ khoá | | UI-5 §0.1, §2.1–2.3; SHELF-VIS-1 §2.3 (5, 6) |
| 7. Masterpiece đang dở | Vẫn có thể hiện ở màn chính để hỏi chơi tiếp | Chưa dựng (không có bản lưu thật) | | Khớp SHELF-VIS-1 §2.3; thu hẹp luật ở mục 3 điểm 7 (7) |
| 8. Khay | Đổi sang thanh treo | Giữ thanh treo | | PLAY-1 §2.19 (8) |
| 9. Thanh trên màn chơi | Chỉ nút lùi và Restart; Sound để trong cài đặt. Sau đó (22:44 đến 22:46): giữ hộp hỏi lại, chỉ thêm nút Settings, thứ tự Keep playing, Restart, Settings. Lúc 23:11: hộp cần có bản dọc, ngang, sáng và tối. Lúc 7:34 sáng 24/12: giữ ba dòng, có hỏi lại. Lúc 8:11: Settings trong ván có Sound, Theme và Keep screen on | Đã dựng; Settings mở phần cài đặt (Sound, Theme, Keep screen on) trong hộp Restart; từ commit thứ chín hộp đổi màu theo nền tối | Bản ngang ở PR #205 (bản dựng thử không có màn ngang) | MENU-1 §2.5.1, PLAY-1 §2.20(A) (4) |
| 10. Dấu đã giải | Đổi sang ảnh cáo | Giữ ảnh cáo | | UI-3 §2.4 (12) |
| 11. Tường nâu đậm khi Sáng | Nhận | Giữ | | (20) |
| 12. Tiến độ ở màn chính | Giữ ý "mảnh cuối" | Giữ | | (25) |
| 13. Bản yêu cầu 23/12 | Hỏi lại là yêu cầu nào; sau đó bộ tài liệu được tài khoản chủ repo đưa vào PR (`6fac6f8`) | Để nguyên thư mục `NHAN-DIEN-PAPERFOX/`; ba chỗ lệch đã sửa theo câu "Sửa cả ba" (mục 12) | | (31) |

## 12. Đối chiếu với bộ tài liệu nhận diện của Paul (`NHAN-DIEN-PAPERFOX/`, commit `6fac6f8` và `ca93fc4`)

Bộ tài liệu do tài khoản chủ repo đưa vào PR, ghi là của Paul; bản rà `RA-KHAC-BIET-2026-12-23.md`
tự ghi các đề xuất ở mục C của nó chờ Paul phán. Bảng dưới đối chiếu bản dựng thử ở commit thứ bảy
với năm yếu tố (mục 4 của bản báo cáo) và danh sách cấm (mục 5). Ba chỗ "Đã sửa" làm theo câu trả lời
trong chat lúc 19:07 ngày 23/12 ("Sửa cả ba"), chưa phải quyết định của Paul.

| Yếu tố hoặc điều cấm | Bản dựng thử | Ghi chú cho Paul |
|---|---|---|
| 1. Nhãn tường: tên Fraunces, tác giả · năm, gạch đồng, số catalogue; không cắt cụt | Đã sửa: hết dấu ba chấm; thêm số "No. N" ở màn chính, màn chơi, màn hoàn thành, màn xem tranh | Số là cách đánh của bản nháp (thứ tự phòng × 25 + vị trí trong phòng), không lấy từ manifest; số thuộc về chỗ treo, tranh thay vào chỗ nào mang số của chỗ đó (câu 2, mục 13). Ở màn chính số đứng chỗ số La Mã của phòng vì nhãn hẹp. Từ commit thứ mười mọi màn hiện tên đầy đủ, tên dài xuống dòng và nhỏ lại (câu 1, mục 13). |
| 2. Khung tranh và lề giấy quanh bàn, trong phần lề sẵn có | Đã sửa: viền gỗ óc chó 2 px (`#5A3F2A` sáng, `#4A3222` tối, như khay §2.19) và chỉ đồng 1 px nằm trong lề giấy 6 px; bàn giữ đúng cỡ PR #205; cả bức tranh lúc 100% có cùng khung | Khung là "nét kép mảnh", mức nhẹ nhất bản rà cho phép khi lề hẹp. |
| 3. Chất giấy album in | Có từ vòng 1: hạt giấy trên nền, mỗi màn là một trang album | |
| 4. Dấu cáo, một asset chính thức, bỏ "PF" | Có: dấu dùng ảnh cáo chính thức của game (James chọn 23/12), không còn "PF" | Bản rà tả dấu cáo khắc nét đơn sắc; bản nháp dùng ảnh cáo có màu. |
| 5. Câu chuyện dạng trang plate: "THE STORY", gạch đồng | Có: khối "The Story", gạch đồng dưới tên, chữ đầu lớn; nghi thức #205 giữ nguyên | Chưa có số plate riêng; số catalogue đứng ở dòng trên tên. |
| Cấm màu ngoại lai (teal, tím) | Không có | |
| Cấm nút, chip viên thuốc và icon stock | Nút của bản nháp là bảng chữ nhật có viền, không có viên thuốc; ổ khoá là hình SVG vẽ riêng trên đĩa giấy | Hình ổ khoá vẫn là kiểu quen thuộc; Paul xem có cần đổi sang dấu cáo hay không. |
| Cấm thanh tiến trình Material mỏng | Màn chính dùng thước khắc vạch; thanh cuộn dưới khay vẫn theo PR #205 (vạch mảnh có phần đồng) | Paul xem thanh cuộn khay có tính là thanh tiến trình Material không. |
| Cấm watermark, chữ đè lên tranh | Không có | |
| Cấm HUD kiểu tycoon | Không có; số lượt Hint là một chấm tròn nhỏ màu mực | |
| Panorama §2.11 | Không dựng | Commit `ca93fc4` của tài khoản chủ repo sửa mục 1 của bản báo cáo: bỏ panorama, không giữ §2.11. Nay khớp với bản nháp (James bỏ panorama lúc 7:31 ngày 23/12, mục 3). |

## 13. Bản soát `54646e9` của phòng Game design (issue #2, comment 7991472667)

Bản soát kết luận CHỈNH với 12 mục. Lúc 23:16 ngày 23/12 chủ dự án trả lời trong chat "Sửa cả hai
PR": sửa các mục không cần Paul quyết. Đây là lời trong chat, chưa phải quyết định của Paul. Các tệp
trong `NHAN-DIEN-PAPERFOX/` là của Paul, nên các mục chỉ ra lỗi trong đó được để nguyên cho Paul.

| Mục | Bản soát nói | Xử lý |
|---|---|---|
| F1 | Mục 5 điểm 27 vẫn ghi tên bị cắt bằng "…" | Đã sửa ở commit thứ chín: điểm 27 ghi lại theo commit thứ bảy |
| F2 | `t8_label.js` không bắt tên tràn khỏi ô | Đã sửa: đo từng dòng chữ so với ô; thêm `t8_home.js` cho nhãn màn chính; ép một tên tràn thì script báo "SPILLS" |
| F3 | `run7.sh` chỉ chạy năm bức | Đã sửa: `run7.sh` chạy hai kịch bản nhãn với cả mười bức |
| F4 | Mục 8 có gạch đầu dòng sai chỗ, câu về trần 1,5 nằm sai mục | Đã sửa: câu đó về đúng dòng bàn chữ nhật |
| F5 | Mục 3 vẫn ghi không tìm thấy ba tài liệu kèm | Đã sửa: ghi là đã có trong PR từ `6fac6f8` |
| F6 | Mục 5 điểm 9 vẫn ghi bản yêu cầu giữ §2.11 | Đã sửa phần trong tài liệu này; phần trong bản báo cáo xem F12 |
| F7 | Tên quá 44 ký tự vẫn rút gọn ở màn chính và thanh trên | Dựng ở commit thứ mười theo câu trả lời câu 1: tên đầy đủ ở mọi màn |
| F8 | Hộp Restart chưa có Settings chứa Sound | Đã làm ở commit thứ tám (`ffbbf0d`); commit thứ chín đổi hộp theo nền tối |
| F9 | Mục 5 điểm 14 chưa kê "No. N" ở bốn màn; màn chính không còn "Room II" | Đã sửa điểm 14 |
| F10 | `RA-KHAC-BIET-2026-12-23.md` vẫn giữ panorama §2.11 | Tệp của Paul, để nguyên; chờ Paul |
| F11 | `RA-KHAC-BIET` và bản báo cáo ghi "đã duyệt" cho PR #205, chưa phải §0 | Tệp của Paul, để nguyên; chờ Paul |
| F12 | Bản báo cáo dẫn một thư mục không có trong repo, và dẫn kế hoạch v2 như đã chốt (nay đã có v3, v4) | Tệp của Paul, để nguyên; chờ Paul |

Năm câu hỏi của bản soát. Lúc 23:32 ngày 23/12 cả năm câu được đưa ra trong chat, mỗi câu kèm một gợi
ý, và câu trả lời là "Theo hết gợi ý". Tài khoản dùng chung nên bên dựng nháp không biết ai bấm; đây là
lời trong chat, chưa phải §0 của Paul, và các điểm đổi contract vẫn cần Paul ghi trên PR.

| Câu của bản soát | Gợi ý đã được chọn | Bản dựng thử ở commit thứ mười |
|---|---|---|
| 1. Tên dài quá 44 ký tự: luôn hiện đủ, hay rút gọn không dấu ba chấm? (F7) | Luôn hiện đủ tên, cả ở màn chính và thanh trên; tên dài xuống dòng, không rút gọn; không đè bàn, nút hay con cáo | Đã dựng (mục 5 điểm 27, mục 7) |
| 2. Số "No. N" (phòng × 25 + vị trí): có nhận không, có giữ cố định khi thay tranh không? | Nhận, số cố định; tranh thay mang số của chỗ nó thay | Số tính theo chỗ treo nên đã cố định; ghi thành luật trong mã và ở mục 12 |
| 3. Khung bàn (gỗ 2 px, chỉ đồng 1 px) có đủ rõ trên nền tối không? | Giữ như cũ | Không đổi |
| 4. Trần 1,50 với tranh dọc đo theo chiều nào? | Để sau, không đổi | Không đổi; vẫn chờ Paul cùng CROP-1 §2.4 |
| 5. Tai mảnh trên ô chữ nhật: co theo từng trục, hay theo PLAY-1 §2.5? | Theo công thức của PLAY-1 §2.5, như PR #205 đang đổi theo | Đã dựng: `u = căn(rộng × cao)`, tai sâu `0,20u` ở cả bốn cạnh (mục 5, mục 7) |

## 14. Bản soát `d61460b` của phòng Game design (issue #2, comment 7993689995)

Bản soát kết luận CHỈNH với 10 mục. Nó theo ghi chép hai dòng, không hỏi lại cho hộp Restart (7993440410),
nhưng câu trả lời trong chat lúc 7:34 sáng 24/12 sau đó giữ ba dòng có hỏi lại. Các mục còn lại được
sửa ở commit thứ mười một vì không cần Paul quyết, theo lời trong chat buổi sáng 24/12; đây không phải
§0 của Paul.

| Mục | Bản soát nói | Xử lý ở commit thứ mười một |
|---|---|---|
| R1 | Hộp Restart vẫn có câu hỏi và ba dòng, trái ghi chép hai dòng | Giữ như đã dựng: câu trả lời 7:34 sáng 24/12 là "Ba dòng, có hỏi lại"; ghi chép kia cũ hơn. `t6_restart.js` và `t9_settings.js` giữ nguyên |
| R2 | Tài liệu không nói kiểu nào được xác nhận | Đã ghi ở phần mở đầu, mục 5 điểm 4 và mục 11 câu 9 |
| R3 | Hàng câu 9 ở mục 11 có sáu ô trong bảng năm cột | Đã sửa |
| R7 | Trần 1,50 với tranh dọc "để sau" chưa ghi ở mục 5 điểm 2 và mục 11 câu 4 | Đã ghi ở cả hai chỗ |
| N3 | Cột ở mục 11 ghi "commit thứ năm" | Đã đổi thành "commit thứ năm đến thứ mười một" |
| N4 | Ở cỡ A23 (384×729) tên dài có thể đè khung bàn | Đo thật: có chạm 3 điểm. Đã sửa: thanh trên nhỏ tiếp tới 11 px; nay cách khung bàn 12 (mục 7). Từ commit thứ mười ba tên không nhỏ hơn 17 px và bàn nhường chỗ (mục 16) |
| N5 | Ghi chú trong khung game còn tiếng Việt; thanh công cụ và `lang="vi"` | Đã sửa trong khung game (tiếng Anh, "Draft note", `lang="en"`); thanh công cụ bản nháp giữ tiếng Việt vì không thuộc game; từ commit thứ mười hai cũng sang tiếng Anh (mục 15) |
| R4, R5, R6 | Tên đủ, tai mảnh, mục 13 | Bản soát xác nhận đã đạt |
| F10, F11, F12 | Lỗi trong `NHAN-DIEN-PAPERFOX/` | Tệp của Paul, để nguyên; chờ Paul |

Hai câu hỏi của bản soát: câu 1 (chạm Restart xoá ván ngay hay hỏi lại) đã có câu trả lời lúc 7:34
(hỏi lại). Câu 2: "Settings" có chữ s đã được xác nhận; nhãn trong hộp là "Restart" (mục 15, D1).

## 15. Bản soát `b167721` của phòng Game design (issue #2, comment 8008869417)

Bản soát kết luận CHỈNH với ba mục nhỏ, đều trong tài liệu, và hỏi lại hai câu. Commit thứ mười hai sửa
cả ba và dựng theo hai câu trả lời. Các câu trả lời là lời trong chat sáng 24/12, chưa phải §0 của Paul.

| Mục | Bản soát nói | Xử lý ở commit thứ mười hai |
|---|---|---|
| D1 | Tài liệu còn ghi nhãn "Chơi lại" chưa ai chốt | Đã sửa: nhãn trong hộp là "Restart"; "Play again" giữ ở màn hoàn thành khi đã ghép xong, "Restart" chỉ dùng khi đang chơi (câu trả lời 3, ghi ở 8008869064). Mục 5 điểm 4 và mục 14 |
| D2 | Mục Settings trong ván chưa có quyết mà tài liệu không ghi là câu hỏi mở | Đã có câu trả lời lúc 8:11 ("Dựng cả ba mục"): Sound, Theme và Keep screen on, như bản nháp. Ghi ở phần mở đầu, mục 5 điểm 4 và mục 11 câu 9. Phần dựng vào game thuộc PR #205 |
| D3 | Số đo ở 375×667 không có lượt nào trong `run7.sh` | Đã thêm lượt `long375` (cửa sổ 375×667); mục 7 |
| N5 | Thanh công cụ, bảng Tuỳ chọn, tiêu đề, mô tả và `lang="vi"` của trang vẫn tiếng Việt | Đã sang tiếng Anh theo câu "toàn bộ phải bằng tiếng anh hết" lúc 8:10 trong phòng Game design (ghi ở 8008966320). Tài liệu nội bộ giữ tiếng Việt |
| F10, F11, F12 | Lỗi trong `NHAN-DIEN-PAPERFOX/` | Tệp của Paul, để nguyên; chờ Paul |

Ngoài PR này: "Settings" ở menu chính của game thật (`menu_screen.dart:165`) thuộc một PR nhỏ riêng của
phòng build (8008869064, câu 5); bản dựng thử không đụng vào mã game.

## 16. Tên tranh nhỏ nhất 17 và bàn nhường chỗ (commit thứ mười ba)

Nguồn: Paul trong chat phòng build lúc 8:25 sáng 24/12 (issue #2, 8009455554, mục 3): cỡ 17 tính bằng sp
trong app thật, áp cho cả bản dựng thử này. Luật tên dài: 8008869064 mục 2. Câu trả lời trong chat lúc 9:50
sáng 24/12: "Ok cho nhỏ hơn 10% đi", tức cho bàn nhỏ đi quá 10% khi cần. Lời trong chat, chưa phải §0.

Đo với tên dài nhất cả bộ (145 ký tự) trên cả mười bức (`tools/t14_floor.js`). Bàn vuông là trường hợp
nhường nhiều nhất; tranh ngang thường không phải nhỏ lại vì khung bàn còn chỗ dịch xuống.

| Cửa sổ (khung game) | Thanh trên | Bàn vuông nhỏ đi | Tranh màn chính |
|---|---|---|---|
| 440×821 (384×783) | 17 px, 5 dòng | 7,3% (356 thành 330) | bớt 1 trong 7 hàng |
| 440×767, cỡ A23 (384×729) | 17 px, 5 dòng | 14,3% (350 thành 300) | bớt 1 trong 6 hàng |
| 375×667 (375×629) | 17 px, 5 dòng | 19,8% (253 thành 203) | bớt 1 trong 5 hàng |
| 360×740 (360×702) | 17 px, 6 dòng | 20,8% (331 thành 262) | bớt 1 trong 6 hàng |
| 430×932 (384×894) | 17 px, 5 dòng | 0% | bớt 1 trong 8 hàng |

Với cả 125 tên (đo riêng ở bàn vuông, không đổi tranh), bàn phải nhỏ quá 10% chỉ với hai tên Hokusai
(`landscapes_1_10`, 145 ký tự; `landscapes_1_13`, 139 ký tự) ở A23, 375×667 và 360×740, và thêm
`landscapes_1_01` (83 ký tự, 12,3%) ở 375×667. Nhãn màn chính thiếu chỗ ở 17 px với 2 đến 4 tên ở mỗi cỡ
(hai tên Hokusai, `landscapes_1_01`, `space_1_01`); với các tên đó, bức tranh màn chính bớt một hàng mảnh.

Máy để chữ to: lúc 10:23 sáng 24/12, khi xem ảnh tên dài của PR #205 ở máy để chữ to (bàn nhỏ đi hơn
nửa khi cầm ngang), câu trả lời trong chat là "Nếu v thì cho cỡ chữ nhỏ đi nhé". Bên dựng nháp hiểu là:
khi máy để chữ to, tên vẫn thu xuống cỡ 17 như lúc chữ thường rồi bàn mới nhường chỗ, cả cầm dọc và cầm
ngang; tên vẫn hiện đủ. Bản dựng thử dùng px của trình duyệt, không phóng theo cỡ chữ của máy, nên không
có gì phải đổi trong bản dựng thử; phần dựng vào game thuộc PR #205. Lời trong chat, chưa phải §0.

Chưa làm: cỡ 17 sp trên máy thật khi người dùng phóng to chữ; tranh màn chính bớt hàng mới xem trên máy
tính. Phần dựng vào game của luật này thuộc PR #205.

## 17. Bản soát `2a5c484` của phòng Game design (issue #2, comment 8012732222)

Bản soát kết luận CHỈNH với 7 mục, ở head trước commit thứ mười ba. Không phải §0.

| Mục | Xử lý |
|---|---|
| PR208-01, sàn chữ 17 | Dựng ở commit thứ mười ba (mục 16); bàn nhỏ quá 10% theo câu trả lời 9:50 |
| PR208-06, tài liệu tả sai mã | Đã sửa: điểm 27 ở mục 5 và mục 16 tả cỡ chữ mới; các dòng báo trích ở mục 1 nay là chữ tiếng Anh thật; khối commit thứ bảy ở mục 7 ghi rõ là cách cũ |
| PR208-04, báo cáo nhận diện dẫn thư mục `nhan-dien-paperfox-2026-12-23/` và kế hoạch thay tranh v2 | Đúng: dòng 2 của `NHAN-DIEN-PAPERFOX/BAO-CAO-GIAO-DIEN-MOI-CHO-DUET.md` dẫn tên thư mục khác thư mục trong PR, dòng 6 dẫn kế hoạch v2. Tệp của Paul nên để nguyên văn; sửa thẳng hay thêm đính chính chờ câu trả lời D7 (như F10 đến F12, mục 12) |
| PR208-02, 03, 05, 07 | Chờ người dùng trả lời D1, D6, D7; để nguyên |

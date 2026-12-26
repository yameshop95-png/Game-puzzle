# VINTAGE-PLAY — màn chơi vintage "Bản chốt · v 22/12 e" (bản nháp, chưa phải contract)

**Trạng thái:** bản nháp để Paul soát. James đã duyệt bản vẽ chốt trong chat ngày 22/12/2026 (lời chat, không phải §0) và yêu cầu dựng
đúng bản vẽ đó bằng Flutter cho Android, kể cả ở những chỗ bản vẽ lệch contract PLAY-1, rồi kê mọi
chỗ lệch để Paul quyết. File này là danh sách đó. Các commit của phòng Duet không sửa contract nào. Hai erratum ở đầu
PLAY-1 và MENU-1 do phòng build thêm ở commit `fbabf61` (D-07) và sửa ở các commit sau của phòng build (`fc489c34`, `5a2d1fdc`, `ed0bf246`, `83ae8f45`, `0757e7e4`, `c57fae41`, `e0a18d4d`, `4c833264`, `d86548f8`, `141a5a59`), còn chờ soát và chờ §0 của Paul.

Code nằm sau một công tắc, **mặc định tắt**. Không bật thì app, các test đã khoá và bản build CI
chạy y như trước.

**Số trong tệp này lấy từ đâu** (*đợt 24*): chưa số nào về cỡ bàn, cỡ tên, khay hay chuyển động của màn vintage được đo
trên máy thật. "Đo" và "số đo" là số lấy trong test (`flutter test` trên máy tính, với phông của game): đo điểm ảnh hay vị trí
trên màn dựng trong test, đo chữ bằng phông của game, hoặc số do hàm bố cục tính ra; ở các chỗ bản soát nêu, chữ đã đổi hẳn
thành "tính". "Cỡ A23" và "cỡ A23 thật" là cửa sổ cùng cỡ màn A23 dựng trong test; chỉ "trên A23 thật" và "máy A23 thật" là
nói chiếc máy. Số đầu vào có gốc ngoài test: (1) cỡ màn A23: 784,7 × 359,8 và 384 × 729 lấy theo PLAY-1 (dòng 27, 29 và 181,
ghi là cỡ thật của A23); 384 × 856 theo ảnh chụp màn A23 mà người dùng gửi trong chat (mục 10.2); số thanh hệ thống của A23 là
ước lượng (mục 3, dòng A7). (2) mục 9.1: các mốc thời gian của game "puffies." đọc từ ảnh cắt của đoạn quay người dùng gửi.
Paul có cầm bản bật công tắc trên A23 và nhận xét bằng lời (mục 8, mục 9), không kèm số.

**Đợt 2 (23/12/2026):** bên soát ("Game design skills cho Android/iOS") đưa ba phần ở issue #2 —
10 lỗi, 31 test P0, 6 luật PLAY-1 — và James bảo làm cả ba. Việc đã làm, việc chưa làm và các chỗ
cần James/Paul chọn nằm ở **mục 7**. Các mục 2–6 dưới đây đã sửa theo trạng thái mới.

**Đợt 3 (23/12/2026, sau khi James chọn):** James chọn cách làm cho lỗi 7, lỗi 9 và kiểu gợi ý
("Ok e" cho câu hỏi làm cả ba theo phương án em nghiêng), và quyết bỏ bố cục panorama ("Bỏ
panorama"). Cả ba chỗ đã làm và có test; mục 7 ghi lại. **Việc bỏ panorama đổi quyết định 19/12 của
Paul trong PLAY-1 §2.11 nên cần Paul xác nhận** (mục 7.3). *Cập nhật 23/12:* comment `7974853417`
trên PR này, đăng từ tài khoản chủ kho và ký tên Paul, xác nhận bỏ khung panorama; trong chat người
dùng cũng cho biết Paul là người đang nhắn. Bên soát (issue #2, `7976382448`) chưa coi comment đó
là câu §0 của Paul vì tài khoản dùng chung. PLAY-1 §2.11 chưa đổi; đổi contract vẫn là việc của
Paul trên GitHub.

**Đợt 4 (23/12/2026):** James bảo "Chỉnh game play kéo mảnh cho mượt đi" và chọn bản dựng game (PR
này), sau khi phòng build ghi ở issue #2 rằng Paul cầm thử trên A23 thấy lực hút khi đặt mảnh "yếu,
không tự nhiên, có vẻ lag". Đợt này chỉ chỉnh cảm giác và cách vẽ, **không đổi luật nào**. Việc đã
làm, các con số để Paul chỉnh trên máy và các chỗ cần Paul quyết nằm ở **mục 8**.

**Đợt 5 (23/12/2026):** người dùng gửi đoạn quay màn hình game "puffies." ("Đây là ghép mảnh game
play puffie này"), bảo "Chỉnh pr 205 như vậy", rồi chọn viền ô đích "Viền đen đứt quãng", "đen mờ
nhé". Cùng đợt: sửa lỗi khay nhảy một ô (DND-03) mà bản soát lại `7976382448` nêu. Việc đã làm,
chỗ **không** làm (quầng sáng khi đặt đúng, vì luật đứng "không chớp sáng khi đặt mảnh") và các chỗ
lệch contract cần Paul nằm ở **mục 9**. Số ở mục 8.4 đã sửa theo đợt 5.

**Đợt 6 (23/12/2026):** theo lời trong chat: Skip vẫn hiện sẵn (đã đúng từ trước), bấm Skip thì dòng
"Time played" và ba nút hiện ngay; tên tranh màn dọc hạ xuống một chút và xuống hàng khi dài; màn hoàn
thành hiện cả bức tranh đúng tỉ lệ. Hai mảnh "lạ" trong ảnh chụp A23 không phải lỗi. Bàn chơi chữ nhật
cho nhóm tranh full (trần 1,50) làm ở lần đẩy riêng sau. Chi tiết và chỗ lệch cần Paul ở **mục 10**.

**Đợt 7 (23/12/2026):** bàn chơi của 54 tranh full nay là hình chữ nhật đúng tỉ lệ tranh (dài nhất 1,5),
tranh `focal_crop` vẫn bàn vuông. Chi tiết, chỗ lệch cần Paul và test ở **mục 11**.

**Đợt 8 (23/12/2026):** chạm vào khay đang trôi sau cú vuốt chỉ làm khay dừng (phương án 4a); số gợi ý đã
dùng chưa lưu được ở PR này vì cần một lần đổi schema chung với PR #196, hai cách để Paul chọn ở **mục 12**.
*Cập nhật:* trong chat người dùng chọn cách 2, "Chờ PR 192 và 196" (mục 12.2).

**Đợt 9 (23/12/2026):** thanh trên mới thay nút menu: nút lùi và nút Restart; Restart mở một bảng nhỏ chỉ có
"Play again" và "Settings". Đây là lời chat, chưa phải §0; lệch PLAY-1 §2.20 và bản vẽ chốt của James nên cần
Paul xác nhận và một erratum trước khi gộp. Chi tiết, ảnh và các chỗ lệch ở **mục 13**; mục 13 thay các dòng A1
(phần menu), E3, F1 và F2 ở bảng mục 3. *Đợt 13 thay thanh trên này bằng một nút menu 3 gạch (xem dưới); các dòng A1, E3, F1
và F2 ở bảng mục 3 nay tả menu đó, không còn tả thanh của đợt 9.*

**Đợt 10 (23/12/2026):** bảng hai dòng của đợt 9 nay là một hộp, giống hộp đã chọn cho PR #208: câu "Start this
puzzle again?", rồi "Keep playing", "Restart", "Settings", ở cả dọc, ngang, sáng, tối. Cùng đợt: sửa các điểm của bản
soát `7985895324` không cần Paul quyết, và dựng bốn gợi ý mà người dùng nhận trong chat, ghi nhận `7992793330` (tai mảnh theo
PLAY-1 §2.5, khay đang trôi sau mũi tên, chờ ảnh theo PLAY-1 §2.2, nút sau Skip nhận chạm ngay). Lời chat, chưa phải
§0; hộp ba dòng có hỏi lại được ghi ở issue #2, comment `8008387645`, và người dùng giữ đúng kiểu này khi được hỏi
lại (mục 14.1). Chi tiết ở **mục 14**. *Đợt 13 thay hộp này bằng menu 3 gạch bốn dòng; Restart trong menu hỏi lại bằng
hai dòng "Keep Playing" và "Restart". Người dùng giữ hai dòng đó (chat chính 25/12 10:00 tối, câu 1 của bản soát
`8063777428`, ghi nhận `8064528592`), thay ghi nhận `8008387645`.*

**Đợt 11 (24/12/2026):** "Settings" trong hộp Restart nay mở phần Settings ngay trong hộp: Sound, Theme, Keep screen
on và "Done", dùng chung giá trị với Settings ở menu chính ("Dựng cả ba mục"). Cùng đợt, theo ba câu trả lời cho bản
soát `8008560532` (ghi ở comment `8008869064`): Skip có ngay khi khung truyện hiện, không chờ 0,9 giây; tên tranh luôn
hiện đủ ở khung truyện và ở màn ngang hẹp, chữ nhỏ lại tới 17 trước rồi bàn mới nhường, tối đa 10%; "Play again" giữ
nguyên ở màn hoàn thành. Sửa thêm các điểm của bản soát không cần Paul quyết (R10-CLOCK-06, R10-TRAY-07, R10-TEST-08,
R10-DOC-09). Lời chat, chưa phải §0. Chi tiết ở **mục 15**.

**Đợt 12 (24/12/2026):** bốn lời chat. "Ok cho nhỏ hơn 10% đi": bàn nhường cho tên quá 10% khi cần, tới sàn 40%.
"Nếu v thì cho cỡ chữ nhỏ đi nhé": khi máy để chữ to, tên ở màn chơi thu tới cỡ hiện ra như 17 ở chữ thường rồi bàn mới
nhường. Lời 10:43 sáng: màn hoàn thành bỏ khối tên ở trên, tên chỉ hiện trong khung truyện, tên dài trong đó nhỏ đi
(cỡ 15), tranh và khung truyện to hơn. Bản nháp nút menu ở nhánh riêng, chưa vào PR. Sửa 7 trong 10 mục của bản soát
`8012635615`. Chi tiết ở **mục 16**.

**Đợt 13 (24/12/2026):** "Cỡ 17 3 gạch": màn chơi chỉ còn một nút menu 3 gạch ở góc trên trái thay nút lùi và Restart; menu có
"Back to Home", "Keep Playing", "Restart" (hỏi lại trước) và "Settings" (bên trong như cũ). Màn hoàn thành không còn nút nào ở
trên: tranh lên sát thanh trạng thái, theo hình cả bức tranh, rộng hết màn dọc khi chiều cao cho phép; màn ngang tranh dùng
cả cột trái. Tên trong khung truyện từ 21 nhỏ dần tới 18, không bao giờ nhỏ hơn chữ truyện; cỡ 15 của đợt 12 bỏ. Huy hiệu ở góc
khung truyện hở mép trên bằng mép phải. Phần đầu khung truyện (dòng số mảnh, tên, tác giả, huy hiệu) luôn cuộn đi cùng
truyện, màn dọc và màn ngang, mọi tên ("Cho cuộn theo truyện"; "cuộn lên hết luôn cả ngang dọc"; "Cả tên ngắn tên dài luôn
cho gọn"). Lời chat, chưa phải §0; lệch PLAY-1 §2.20. Erratum của phòng build cho menu này (thêm ở `fbabf61`, sửa tới `141a5a59`; thay erratum nháp cũ
`8009080238`) còn chờ soát và chờ Paul ghi nhận. Chi tiết ở **mục 17**.

**Đợt 14 (25/12/2026):** sửa theo bản soát `8049280784` (head `5bc1fc4d`): màn ngang chữ máy to, màn dọc tranh ngang,
tài liệu và chú thích. Chi tiết ở **mục 17.10**.

**Đợt 15 (25/12/2026):** sửa theo bản soát `8051838967` (head `5262fa39`): cửa sổ rất nhỏ bỏ dòng chủ đề để tên đủ,
tên trong khung truyện to theo chữ máy, dòng được xuống ở dấu gạch dài, hai lỗi khay. Chi tiết ở **mục 17.11**.

**Đợt 16 (25/12/2026):** sửa theo bản soát `8054849581` (head `4032c411`): cửa sổ chia đôi, hàng nhãn dưới Preview và
Hint nhường chỗ cho tên; mốc "bàn không chơi được" 72 dp. Chi tiết ở **mục 17.12**.

**Đợt 17 (25/12/2026):** sửa theo bản soát `8058284695` (head `586b21e7`) và bốn câu trả lời trong chat chính (25/12 5:40
chiều, ghi nhận `8058922266`): bước cuối chạy cả khi bàn đã về 0, tên lấy chỗ trống bên phải và chỗ của tấm nền rỗng, chữ đậm, chữ máy dưới
1 vẫn hiện từ 17, huy hiệu không sát khay. Lời chat, chưa phải §0. Chi tiết ở **mục 17.13**.

**Đợt 18 (25/12/2026):** sửa theo bản soát `8063777428` (head `996fe3b9`) và ba câu trả lời trong chat chính (25/12 10:00
tối, ghi nhận `8064528592`): màn ngang, tên dài lấy chỗ của khe quanh bàn trước khi nhỏ đi, và mức cuối của tên là 14 nhìn
thấy ở mọi cỡ chữ; cửa sổ chiếm một phần ba màn hình trở xuống được miễn; bàn bằng 0 thì không vẽ tấm nền rỗng; tên không
chạm hàng nút; tài liệu và chú thích. Lời chat, chưa phải §0. Chi tiết ở **mục 17.14**.

**Đợt 19 (26/12/2026):** sửa theo các bản soát `8068785690` (head `83ae8f45`), `8070171643` và `8071284481`, và các câu
trả lời ghi nhận ở `8075652330`: mức 35% tính không gồm thanh của máy; ở màn ngang, phần màn lớn hơn một phần ba mà bàn
không tên từ 72 dp được hai tên Hokusai ở 14 tới 16 nhìn thấy khi bàn đã ở sàn 40% và khe đã khép, tên vẫn đủ; VLN-17
thêm 11 cửa sổ; chú thích, nguồn dẫn và tài liệu. Không đổi cách code xếp màn. Lời chat, chưa phải §0. Chi tiết ở
**mục 17.15**.

**Đợt 20 (26/12/2026):** sửa theo bản soát `8078602274` (head `4c83326`), điểm M-08 tới M-15, và theo các quyết chat
ghi ở `8079404084`, `8080221222`, `8080860426`, `8081170422` và `8081429069` (chưa phải §0): test khoá theo hai khoá
`landscapes_1_10` và `landscapes_1_13`, tên khác không dưới 17 và không cắt; màn ngang khi bàn bằng 0 không còn khung giấy;
năm chỗ đổi cỡ (cột tên 100, mảnh khay nhỏ lại khi chiều cao ghìm bàn, tranh ghép xong không nhỏ hơn khung giấy lúc chơi ở
máy gập và tablet); bàn ngang lấy hết chỗ trống và không nhỏ lại khi cửa sổ rộng ra (H-01); tên không vẽ to hơn 17 khi bàn
ở sàn cho nó (H-02). Trong 303.360 cỡ cửa sổ tính bằng hàm xếp màn ở head (chưa chạy trên máy), không bàn nào nhỏ hơn trước. Chi tiết, các chữ đã chốt và
các chỗ lệch cho Paul ở **mục 17.16**.

**Đợt 21 (26/12/2026):** sửa theo hai bản soát của phòng Game design trên head `64563a8` (F-1, F-2; rồi verdict `8084920012`,
9 điểm) và theo quyết chat ghi ở `8084403456` và `8085413655` (chưa phải §0): tranh ghép xong cầm dọc ở máy gập và tablet không
nhỏ hơn ở `4c83326`; khay cầm dọc xếp sát ở mọi máy gập mở và tablet, nên thấy hơn ba mảnh (A23 và điện thoại khác giữ ba);
khung truyện ngang từ cạnh ngắn 600 rộng ít nhất 360; trần bàn ngang giữ như ở `64563a8`; sửa số cũ, lời chat và câu nêu xác
nhận trong tài liệu; thêm hai chỗ lệch PLAY-1 vào mục 3 (A7 cỡ bàn ngang, B7 ô khay). Chi tiết và chỗ lệch cho Paul ở
**mục 17.17**.

**Đợt 22 (26/12/2026):** số gợi ý đã dùng đi theo ván dở, theo quyết mới trong chat (ghi nhận `8086893429` và `8086914986`, chưa phải §0):
ghi ngay lúc đếm, rời ván rồi vào lại hay app bị tắt không hồi lượt; không đổi schema. Ghi thêm các câu trả lời của Paul
trong chat sau bản đối chiếu của bên soát, các chỗ nhỏ N1 tới N4 và dòng A8 (trần bàn 640 cầm dọc). Chi tiết ở **mục 17.18**.

**Đợt 23 (26/12/2026):** sửa theo bản soát `8089070763` trên `aa7205a` và quyết (a) ghi ở `8089185606` (lời chat, chưa phải §0):
số gợi ý đã dùng giữ cả khi ván chưa đặt mảnh nào (rời ván, app xuống nền rồi bị tắt, đặt rồi kéo hết mảnh về khay); ván kết
thúc thì số về 0 cùng bản lưu (Restart, Play again, ghép xong, "New game", bản lưu không đọc được). Chữ "đo" ở các số tính bằng
hàm bố cục đổi thành "tính bằng hàm bố cục, chưa chạy trên máy". Chi tiết ở **mục 17.19**.

**Đợt 24 (26/12/2026):** sửa theo bản soát `8090996908` trên `88e9a7f` (CHỈNH, chỉ chữ và test; mã và luật gợi ý đã đạt):
rà cả tệp chữ "đo", đổi thêm các chỗ còn dùng cho số tính, thêm đoạn "Số trong tệp này lấy từ đâu" ở đầu tệp; sửa tên hai ca
test cho khớp thân ca; ba ca kết thúc ván kiểm thêm bản lưu đã mất thật; chú thích nơi số gợi ý kết thúc kê đủ. Không đổi hành
vi mã. Chi tiết ở **mục 17.20**.

**Đợt 25 (26/12/2026):** hai điểm chữ của bản soát `8092873231` trên `0a0a3cc`, theo ghi nhận `8093073662`. Không đổi mã, test hay
`tests.lock`. Chi tiết ở **mục 17.21**.

## 1. Thử

```
flutter run --dart-define=PAPERFOX_VINTAGE_PLAY=true
flutter build apk --debug --dart-define=PAPERFOX_VINTAGE_PLAY=true
```

Trong test: `MyApp(vintagePlay: true)`.

## 2. Có gì

*Ảnh trong mục này là bản đợt 1 (22/12/2026), đã khác nhiều: thanh trên, menu, màn hoàn thành và tên tranh. Ảnh bản
hiện tại ở mục 17.2.*

| Ngang, đang chơi | Ngang, 100% (truyện trước) | Ngang, đọc xong (3 nút) |
|---|---|---|
| ![](VINTAGE-PLAY/ngang-dang-choi.jpg) | ![](VINTAGE-PLAY/ngang-100-truyen.jpg) | ![](VINTAGE-PLAY/ngang-100-nut.jpg) |

| Dọc, đang chơi | Dọc, 100% | Dọc, đọc xong | Dọc, tối |
|---|---|---|---|
| ![](VINTAGE-PLAY/doc-dang-choi.jpg) | ![](VINTAGE-PLAY/doc-100-truyen.jpg) | ![](VINTAGE-PLAY/doc-100-nut.jpg) | ![](VINTAGE-PLAY/doc-dang-choi-toi.jpg) |

| Ngang, tối | Menu | Gợi ý | Tablet 1280×800 |
|---|---|---|---|
| ![](VINTAGE-PLAY/ngang-dang-choi-toi.jpg) | ![](VINTAGE-PLAY/ngang-menu.jpg) | ![](VINTAGE-PLAY/ngang-goi-y.jpg) | ![](VINTAGE-PLAY/ngang-tablet-dang-choi.jpg) |

| Máy nhỏ 360×800 | Máy 16:9 cũ 640×360 | Chữ 200%, đọc xong | Dọc tối, đọc xong |
|---|---|---|---|
| ![](VINTAGE-PLAY/doc-360x800-dang-choi.jpg) | ![](VINTAGE-PLAY/ngang-640x360-dang-choi.jpg) | ![](VINTAGE-PLAY/doc-100-chu-to-200.jpg) | ![](VINTAGE-PLAY/doc-100-nut-toi.jpg) |

Ảnh trên do `flutter test` dựng bằng đúng code và phông của game, ở cỡ màn ghi trong tên. **Không
phải ảnh chụp từ máy thật.** Ảnh dựng ở đợt 1 (head `5a43466`); đợt 2 không đổi bố cục, nhưng thứ
tự mảnh trong khay của ván mới giờ theo màu nên khác ảnh, và ảnh chưa có viền ô đích lúc kéo.

- **Ngang:** một nút menu 3 gạch ở góc trái trên (đợt 13; đợt 9 tới 12 là nút lùi và nút Restart); cột trái là tên tranh, vạch đồng, tên chủ đề, số mảnh; bên
  phải là Preview / huy hiệu đếm bằng đồng / Hint (nến) nằm trên khay gỗ 2 cột cuộn lên xuống.
- **Dọc:** nút menu 3 gạch góc trái trên (đợt 13), tên tranh ở giữa trên cùng, khay một hàng 3 mảnh có phím ◀ ▶ và
  thanh cuộn màu đồng. *Đợt 21: khi mảnh khay nhỏ hơn một phần ba khay (máy gập mở, tablet, kể cả khi mảnh dừng ở 120, và
  điện thoại dáng ngắn), ô khép lại theo mảnh nên khay thấy hơn 3 mảnh, mảnh cuối thấy một phần (`8084403456`, mở rộng ở
  `8085413655` mục 5; lệch bản vẽ gốc và PLAY-1 §2.12, dòng B7 mục 3; chờ §0 của Paul, mục 17.17).*
- **100%:** khay và nút menu đi mất; tranh mở ra thành cả bức, dời sang cột trái (ngang) hoặc lên sát mép trên (dọc); khung truyện
  hiện ra (đợt 13, mục 17). Lúc đầu chỉ có truyện. Đọc tới cuối hoặc bấm "Skip ›" thì hiện dòng nhỏ "Time played
  m:ss", rồi 3 nút: "Next painting" (tấm gỗ nâu), "Back to themes", "Play again" (hai nút ngà).
- **Kéo thả (đợt 2, theo PLAY-1 §2.6 và §2.12):** kéo thẳng mảnh từ khay, không nhấn giữ. Mảnh
  đang kéo nổi lên trên ngón tối đa 48dp (giảm dần khi ngón xuống sát mép dưới), ô sẽ nhận mảnh có
  viền nét đứt đen mờ (đợt 5; lúc đầu là viền sáng), và mảnh rơi vào ô chứa tâm mảnh lúc nhả tay. Trong khay: vuốt dọc theo khay là cuộn,
  kéo ngang khay là nhấc mảnh, quyết một lần ở 12dp; mảnh trên bàn nhấc ở 18dp.
- **Mũi tên khay và khay đang trôi (đợt 3):** mũi tên chỉ nhận cú chạm; kéo bắt đầu trên dải mũi
  tên thì khay bên dưới nhận (cuộn, hoặc nhấc mảnh nằm dưới dải). Chạm vào khay lúc nó còn đang
  trôi thì chỉ làm khay dừng, không chọn và không nhấc mảnh.
- **Gợi ý (đợt 3, theo PLAY-1 §2.12 phần nhìn thấy):** mảnh đầu khay và ô nhà của nó cùng sáng 1,6
  giây; khay cuộn về để mảnh đó lộ ra.
- **Thứ tự khay (đợt 2, theo PLAY-1 §2.13(A)):** ván mới chia mảnh theo màu của tranh (sáng trước,
  trong mỗi dải thì ấm trước). Ván lưu dở giữ thứ tự đã lưu. Ảnh không đọc được thì xáo như cũ.
- **Giờ:** không hiện khi chơi. Chỉ tính lúc lắp ghép: chạy từ khi bàn hiện, dừng ở mảnh cuối; đứng
  khi mở menu, khi app ra nền, khi khoá máy; ván lưu dở thì cộng dồn. Giữ Preview và xem Hint vẫn
  tính. Đọc truyện không tính.

File: `lib/features/vintage_play/` (14 file, tính tới đợt 12) và `lib/theme/vintage_palette.dart`. `lib/app.dart` chỉ
thêm nhánh rẽ sau công tắc (+232 dòng tính tới đợt 12, không xoá dòng nào). Màn chơi và màn hoàn thành hiện tại,
engine, save (schema 2), `config/` và `content/` không đổi; contract và `ci.yml` cũng không đổi trong các commit của phòng Duet
(phòng build đổi ở `fbabf61` và `996fe3b`, xem mục 17.13). Đợt 2 thêm 12 file
test mới trong `test/features/vintage_play/` và 12 dòng mới trong `harness/tests.lock`; không file
test cũ nào và không dòng khoá cũ nào bị sửa (xem mục 7.1 về việc ai viết và ai khoá).

## 3. Các chỗ bản chốt lệch contract — cần Paul phán

Mỗi dòng: bản chốt (code PR này) làm gì → contract nói gì (nguồn).

### A. Khung màn chơi

| # | Bản chốt | Contract | Nguồn |
|---|---|---|---|
| A1 | Không có AppBar. Menu là một nút tròn riêng (ngang 48dp, dọc vẽ 40dp chạm 48dp); tên tranh là khối chữ riêng. | Giữ AppBar; không thêm chrome mới ngoài hàng nút §2.20. | PLAY-1 §0.2(b), §2.11, §2.15(E), §3 |
| A2 | Ngang: Preview / huy hiệu / Hint nằm ở cột phải, ngay trên khay. | Mọi bề mặt ngang: cụm này nằm trong AppBar. | PLAY-1 §2.20(A), (F) |
| A3 | Huy hiệu 64dp, màu đồng riêng. Preview và Hint là nút tròn 48dp với hình vẽ riêng (con mắt, cây nến); Hint ghi "Hint" kèm chấm số lượt. | Huy hiệu 42dp, chỉ dùng màu token; icon `Icons.visibility_outlined` và `lightbulb_outline`; nhãn "Hint · x". | PLAY-1 §2.20(D) |
| A4 | Chữ "pieces" trong huy hiệu và "Time played" là chữ nghiêng giả lập (phông Fraunces đóng gói không có bản nghiêng). | Cấm nghiêng giả cho chữ huy hiệu. | PLAY-1 §2.20(G) |
| A5 | Bảng màu riêng `VintagePalette` trong `lib/theme/` (kem, gỗ, đồng, ngà). | Một `ThemeExtension` `PaperFoxTokens` chứa mọi màu của app. | UI-1 D1 (UI-1.md:27) |
| A6 | Hình học riêng trong `vintage_layout.dart`. | Một nguồn hình học cho màn chơi. | LAND-1 I4 |
| A7 | *Đợt 21 thêm.* Ngang, bàn vuông (tranh `focal_crop`): cỡ bàn theo luật riêng của màn vintage (không AppBar, cột tên, trần 280/240 cho cột tên hẹp, khay hai cột). A23 cả màn nằm ngang: bàn 335; 640 × 360: bàn 267; 1280 × 800: bàn 770. **Điều kiện tính hai số 335 và 267** (tính bằng hàm bố cục ở head, chưa chạy trên máy): A23 856 × 384 dp, thanh trên 27, thanh phải 48 (thanh dưới 0 hay 10 cho cùng số; số thanh của A23 là ước lượng theo test, chưa đo trên máy): khung giấy 347, bàn 335. 640 × 360 dp, không thanh: khung giấy 279, bàn 267 (bàn bằng khung giấy trừ 12). Cả hai ở chữ máy 1, lưới 3 hay 6 cho cùng số, với tên vừa cột ở cỡ 17 trở lên (tên ngắn và vừa; bên điều phối tính với tên cỡ 24, `8086097460`): tên như vậy không đổi bàn. Chỉ tên thiếu chỗ ở 17 mới làm bàn nhường, tới sàn 40%. *Đợt 22 thêm:* 54 tranh giữ tỉ lệ gốc cũng có cỡ bàn ngang khác §2.3; ví dụ tranh tỉ lệ 1,40 trên A23 cả màn nằm ngang (thanh như trên): vintage 445 × 317, luật khoảng 403 × 288. | Ngang, vuông/crop: `S = min(H − 16, 0,575 · W)`, H là body dưới AppBar; A23 288 (§0.2(b), body 784,7 × 303,8). Cùng công thức với AppBar 56: 640 × 360 ra 288, 1280 × 800 ra 728; bên điều phối tính 285 cho A23 với thanh trên 27 (`8086097460`). | PLAY-1 §2.3, §0.2(b) (Paul duyệt §0.2 ở comment `7839783342`, PR #177, 18/12/2026, theo ghi ở dòng 33 của PLAY-1). Chờ §0 của Paul (trong chat, điểm 11 của `8086189333` nhận chung cỡ bàn cầm ngang; chưa phải §0). |
| A8 | *Đợt 22 thêm (bên soát chỉ ra, T1).* Cầm dọc trên tablet, bàn không có trần 640: bàn vuông, không thanh: 711 × 1191 là 683, 834 × 1112 là 716, 820 × 1180 là 784, 800 × 1280 là 772, 1024 × 1366 là 970, 1200 × 1920 là 1172 (ba cỡ bị chiều cao chặn nhỏ đi khi có thanh: chỉ thanh trên 24 là 702, 770, 956; thanh trên 24 và thanh dưới 20 là 692, 760, 946). Có từ trước, không do đợt này. | Bàn cầm dọc dừng ở 640 (§0.2(c); dòng 33 của PLAY-1 ghi §0.2 được duyệt ở `7839783342`; ý (a) của `7863373232` nhắc lại; `8086914986` mục 4 không dùng comment đó làm căn cứ cho #205). | PLAY-1 §0.2(c), §2.3, §2.12. Câu trả lời của Paul trong chat: nhận, cho màn vintage (câu 6 của `8087066075`, chưa phải §0); chờ §0. |

### B. Khay

| # | Bản chốt | Contract | Nguồn |
|---|---|---|---|
| B1 | Ngang, mọi tranh: khay 2 cột rộng khoảng 1/4 màn (211–340dp), cuộn dọc bằng vuốt và bằng hai dải mũi tên ▲ ▼. Đợt 2: luật cử chỉ 12dp/18dp của thanh dọc (§2.12) được dùng cho cả khay ngang này, đổi trục. | Ngang không phải panorama: khay lưới hiện đủ mảnh, không cuộn. Panorama: khay B 2 cột lật trang bằng ▲/▼ 64×48, không cuộn bằng cử chỉ, không thanh cuộn. | PLAY-1 §2.1, §2.11, §2.12, §2.13(B) |
| B2 | Khay gỗ nâu có viền trong màu kem và bóng đổ. | Lòng khay phẳng `#5A3F2A` / `#4A3222`, không viền kem. | PLAY-1 §2.19 |
| B3 | Dọc: một hàng 3 mảnh, thân mảnh theo bề rộng màn (48–120dp; *đợt 20: khi chiều cao ghìm bàn, mảnh nhỏ lại vừa đủ, không dưới min(80, max(48, làm tròn lên 0,75 × cỡ thường)), `8081429069`; chờ §0 của Paul, mục 17.16*; *đợt 21: khi mảnh nhỏ hơn một phần ba khay (máy gập mở, tablet, kể cả mảnh dừng ở 120), ô không rộng hơn làm tròn lên của 1,54 × cỡ mảnh, khay thấy hơn 3 mảnh, `8084403456` và `8085413655` mục 5; lệch bản vẽ gốc, chờ §0 của Paul; ô khay xem B7, mục 17.17*); phím ◀ ▶ vẽ 52×38 (chạm ≥48); thanh cuộn màu đồng. | Cỡ mảnh theo luật nền/nới §2.17; nút ◀ ▶ ≥64×48; rãnh và cục trượt giữ `progressTrack` / `progressFill`. | PLAY-1 §2.12, §2.17, §2.19 |
| B4 | Đợt 2: ván mới gom màu theo đúng công thức §2.13(A); tranh `a1p1` 3×3 ra đúng dãy ghim trong contract. | **Khớp** (đợt 1 còn xáo ngẫu nhiên). | PLAY-1 §2.13(A) |
| B5 | Đợt 2: dính theo ô chứa tâm mảnh, bỏ dung sai; lift động L48; cỡ mảnh khi kéo 1,0–1,5× ô; kéo thẳng từ khay. | **Khớp** (đợt 1 còn dùng `Board.snapTarget` và nhấn giữ). | PLAY-1 §2.6 |
| B6 | Khay cuộn có quán tính theo ma sát sẵn của Flutter; mũi tên cuộn 0,7 khung nhìn mỗi lần bấm. Đợt 4: mảnh dồn chỗ trượt 260 ms, giảm tốc dần (phần này **khớp**; đợt 1–3 dồn chỗ ngay). | Quán tính hệ số 0,92 mỗi tick; dồn chỗ trượt 260 ms; nút cuộn đúng một khung nhìn, mờ ở hai đầu. | PLAY-1 §2.12 |
| B7 | *Đợt 21 thêm.* Dọc: ô mỗi mảnh trong khay là một phần ba khay (tới đợt 20; A23 ô 107 cho mảnh 69). Từ đợt 21, khi mảnh nhỏ hơn một phần ba khay (máy gập mở, tablet), ô bằng làm tròn lên của 1,54 × cỡ mảnh (600 × 960: ô 124 cho mảnh 80; 800 × 1280: ô 185 cho mảnh 120), theo `8084403456` và `8085413655` mục 5. | Ô thanh `pitchW = max(48, pw + 12)`: mảnh cộng 12, sàn 48 (lấy cỡ mảnh 69 của A23 làm `pw` thì ô 81); §2.17(B) giữ đúng công thức này. | PLAY-1 §2.12, §2.17(B). Chờ §0 của Paul (trong chat, điểm 6 của `8086189333` nhận khay xếp sát; chưa phải §0). |

B6 là phần của §2.12 mà bên soát không đưa vào 6 luật cần gắn; em ghi ra để Paul biết còn lệch.

### C. Tranh trên bàn

| # | Bản chốt | Contract | Nguồn |
|---|---|---|---|
| C1 | Bản vẽ chốt: bàn luôn vuông, mọi tranh cắt vuông quanh tiêu điểm (Niagara vẽ như vậy); PR này làm vậy tới đợt 6. **Từ đợt 7:** 54 tranh full chơi trên bàn chữ nhật đúng tỉ lệ tranh, không cắt, không giãn, dài nhất 1,50; 71 tranh `focal_crop` giữ bàn vuông; tranh full dài hơn 1,50 (7 tranh, mục 14.2) bị game cắt tại tiêu điểm cho tới khi bên nội dung cắt. Panorama bỏ (mục 7.3). | 54 tranh `original_ratio` (Niagara là một) chơi đúng tỉ lệ thật: bàn chữ nhật, không cắt, không giãn; panorama khoá ngang. Trên main hiện 54 tranh này là `full` (ép cả tranh vào ô vuông) trong lúc chờ PLAY-1. | CROP-1 §0 câu 5 và 12, §2 (CROP-1.md:15, 23, 68); PLAY-1 §2.1, §2.11 |
| C2 | Bản vẽ chốt: màn hoàn thành là bản cắt vuông đó. **Từ đợt 6:** màn hoàn thành hiện cả bức tranh đúng tỉ lệ (mục 10.4) — **khớp**, cả với 7 tranh dài hơn 1,50: trên bàn chúng bị cắt về 1,50, còn màn hoàn thành hiện trọn bức, nhỏ hơn, trong khung của bàn (*đợt 11 sửa dòng này: trước đây ghi sai là còn bị cắt*). | Màn hoàn thành hiện trọn tranh. | CROP-1 §3 (CROP-1.md:99) |

Với 54 tranh original, bảng đo của CROP-1 ghi rõ chủ thể không lọt khung vuông. Cắt vuông như bản
chốt nghĩa là 54 tranh đó mất hai bên (hoặc trên dưới). Tới đợt 6 đây là chỗ lệch lớn nhất về nội dung; từ đợt 7
chỉ còn 7 tranh dài hơn 1,50 bị cắt (mục 11, mục 14.2).

### D. Hoàn thành

| # | Bản chốt | Contract | Nguồn |
|---|---|---|---|
| D1 | Không mở route `CompletionScreen`. Truyện hiện ngay trên màn chơi. | Route riêng `CompletionScreen`, `markSolved` rồi `pushReplacement`. | S1-05 §5 (S1-05.md:124); UI-3 (UI-3.md:205) |
| D2 | Lúc đầu chỉ có truyện. Đọc tới cuối hoặc bấm "Skip ›" mới hiện dòng thời gian và nút. | Hiện ngay; hai nút ghim đáy, bấm được từ khung hình đầu; không đưa nút vào sau vùng cuộn. | UI-3 (UI-3.md:108–115); UI-3.1 (UI-3.1.md:76); S4-05 C1 (S4-05.md:132–138); ux_rubric.md:110–111; INSET-1 §0 mục 4 (INSET-1.md:12) |
| D3 | Ba nút: "Next painting", "Back to themes", "Play again". | Hai nút, thứ tự `Play again` rồi `Back to themes`. "Next puzzle" là mục ngoài phạm vi. | UI-3 (UI-3.md:108); INSET-1 (INSET-1.md:55) |
| D4 | Nhãn "Time played m:ss", nhỏ, ở cuối truyện. | "Time: m:ss". | UI-3 (UI-3.md:105); S1-05 (S1-05.md:130) |
| D5 | Không có con dấu 36dp và nghi thức masterpiece. Thay bằng hiệu ứng huy hiệu 1,8 giây (vệt sáng, quầng, hai cành nguyệt quế). | Con dấu 36×36dp, nghi thức masterpiece thay thế. | UI-3.1 (UI-3.1.md:854, 927, 955) |
| D6 | Chuông hoàn thành được gọi từ màn vintage lúc đặt mảnh cuối (tranh masterpiece vẫn phát chuông masterpiece). | Móc trong `CompletionScreen.initState`; đúng một lời gọi `playCompletion(`. | SOUND-1 (SOUND-1.md:526–531, 1131) |
| D7 | "Play again" chơi lại ngay trên màn: khay chia lại theo thứ tự màu như ván mới (từ đợt 2; dòng này trước đây ghi sai là "xáo mới"), 3 gợi ý, giờ từ 0. | Play again đi qua shell. Kết quả như nhau; ghi để biết. | S1-05 |

Cổng grep của SOUND-1 vẫn đạt vì `completion_screen.dart` và `jigsaw_play_screen.dart` không đổi.

### E. Đồng hồ

| # | Bản chốt | Contract | Nguồn |
|---|---|---|---|
| E1 | Không hiện đồng hồ khi chơi. | **Khớp.** | PLAY-1 §2.20(E) |
| E2 | Chạy từ khi bàn hiện, dừng ở mảnh cuối, ván lưu dở cộng dồn. | **Khớp.** | S1-05 (S1-05.md:168–170); SAVE-1 (SAVE-1.md:112) |
| E3 | Đứng khi mở menu, và khi tờ Sound mở từ menu. | Mở overlay Sound trong ván: đồng hồ mặc định vẫn chạy. | MENU-1 §0.5 mục 1 |
| E4 | Đứng khi app ra nền hoặc khoá máy. | Chưa contract nào nói. | — |
| E5 | Vì E3 và E4, `best_time` ghi qua `markSolved` là giờ lắp ghép thuần. | Nghĩa cũ của `best_time` gồm cả thời gian đó. Hai màn ghi chung một cột. | SAVE-1 (SAVE-1.md:253–257) |

### F. Menu

| # | Bản chốt | Contract | Nguồn |
|---|---|---|---|
| F1 | Từ đợt 13: một nút menu 3 gạch ở góc trên trái thay nút lùi và Restart. Hộp mở ra có bốn dòng "Back to Home", "Keep Playing", "Restart", "Settings"; Sound nằm trong Settings của hộp, cùng Theme và Keep screen on. Màn hoàn thành không có nút trên. (*Đợt 16 sửa dòng này: trước đây còn tả "Sound" là một dòng của menu cũ.*) | Sound là một action riêng trên AppBar. | MENU-1 §2.5; PLAY-1 §2.20(A) |
| F2 | "Restart" trong hộp hỏi lại "Start this puzzle again?" với "Keep Playing" và "Restart"; "Back to Home" rời ván, ván vẫn lưu. (*Đợt 16 sửa: trước đây ghi "Back to themes".*) Lời chat 24/12 và 25/12 12:19 trưa (ghi nhận ở issue #2 `8051988238`). | Không có menu Pause/Restart/Quit trong ván. | MENU-1 §3 |

### G. Gợi ý

| # | Bản chốt | Contract | Nguồn |
|---|---|---|---|
| G1 | 3 lượt mỗi ván; chọn mảnh đầu khay. Đợt 2: bấm khi đang kéo mảnh, đang giữ Preview hoặc gợi ý trước còn sáng thì không làm gì và không trừ lượt. | **Khớp.** | PLAY-1 §2.12 |
| G2 | Đợt 3: sáng cả mảnh trong khay lẫn ô nhà 1,6 giây; khay cuộn về để mảnh đó lộ ra. | **Khớp** (đợt 1 và 2 chỉ sáng ô, 1,2 giây). | PLAY-1 §2.12, §8 mục (3) |
| G3 | *Đợt 22 sửa:* số lượt đã dùng đi theo ván dở: ghi ngay lúc đếm, vào lại hay app bị tắt không hồi lượt; ván mới, Restart và Play again về 3; ván lưu trước đợt này tính là chưa dùng; số lưu ngoài 0 tới 3 thì kẹp, không vứt ván (mục 17.18). Số nằm ở một dòng của bảng `settings` sẵn có, khoá `vintage_hints_used/<image_id>/<grid_size>`, ghi cùng bản lưu trong một transaction; không đổi schema. (Tới đợt 21: không lưu, vào lại có lại 3 lượt.) | `hints_used` lưu cùng ván, là cột của bảng ván dở (PR #196, schema 3). Chỗ lệch còn lại là nơi lưu, tới khi PR #196 vào main. | PLAY-1 §2.12, §2.13 |

### H. Chạm và chữ

| # | Bản chốt | Contract | Nguồn |
|---|---|---|---|
| H1 | Sàn chạm 48dp cho mọi nút. | 56dp cho điều khiển; sàn 48 cho nút phụ mới là đề xuất chờ Paul. | thresholds.yaml:15 |
| H2 | Chữ phần khung (nhãn nút, tên tranh ở màn chơi, dòng số mảnh trong khung truyện, Skip, 3 nút, dòng thời gian) ngừng lớn ở 1,35×; ở mọi cỡ chữ máy, kể cả dưới 1, tên ở màn chơi hiện ra từ 17, trừ các cửa sổ có bàn không chơi được ở mục 17.12 và 17.13 và, từ đợt 18, các cửa sổ chiếm một phần ba màn hình trở xuống (mục 17.14; từ đợt 19 tính không gồm thanh của máy) và, từ đợt 19, ở màn ngang, phần màn lớn hơn mà bàn đã ở sàn và khe đã khép (mục 17.15); ở màn ngang tên không bao giờ dưới 14 nhìn thấy (*đợt 17 sửa: trước ghi "không bao giờ dưới 17", sai ở các cửa sổ đó và ở chữ máy dưới 1; chữ máy dưới 1 vẫn hiện từ 17 theo câu trả lời trong chat chính 25/12 5:40 chiều, ghi nhận `8058922266` câu 4*). Truyện, và từ đợt 15 cả tên trong khung truyện, theo đủ cỡ chữ của máy; tên trong khung truyện chỉ nhỏ dưới 18 khi một chữ sẽ bị gãy, không nhỏ hơn chữ truyện (mục 17.11, 17.12). (*Đợt 16 sửa: trước đây ghi cả đầu khung truyện ngừng ở 1,35.*) | Không kẹp cỡ chữ. | PLAY-1 §2.15(E), §2.20(E); thresholds.yaml:18 |

Ở cỡ chữ 2,0× trên màn 320dp không có chỗ tràn (đã thử cả dọc và ngang).

### I. Quy trình

| # | Việc | Ghi chú |
|---|---|---|
| I1 | Công tắc mặc định tắt. | 25 file test đã khoá gọi `JigsawPlayScreen`, và `.maestro/persistence_restart.yaml` khẳng định "Completed" / "Play again". Bật mặc định cần PR test đi trước theo quy trình. |
| I2 | Đợt 2: PR này **có** thêm 12 file test mới trong `test/features/vintage_play/` và khoá chúng trong `harness/tests.lock`. | Quy trình của kho: PR test riêng đi trước, người viết code không tự viết và tự khoá test (`harness/MUSE_STEPS.md`). Ở đây James bảo phiên dựng viết cả test, nên test **không độc lập** với code. Thay đổi trong `test/` và `tests.lock` cần code owner duyệt. Xem mục 7.1. |
| I3 | Không thêm phông hay ảnh. | Tấm gỗ "Next painting" vẽ bằng code, không dùng ảnh Canva của bản vẽ (PLAY-1 §3 cấm asset mới). |

### Trạng thái chờ §0 — cập nhật 26/12/2026 (phòng build ghi)

Theo câu trả lời của Paul trong chat, người dùng chuyển lại (chưa phải §0), các chỗ lệch dưới đây Paul đã nhận; tất cả vẫn **chờ §0 của Paul trên head cuối**, ký một lần theo trình tự `8085530100`:

- **Điểm 6 — khay cầm dọc:** xếp sát như quyết 5 của `8085413655` (dòng B3 và B7, mục 17.17; *phòng Duet sửa dẫn ở đợt 22*) và **bước mũi tên 70% bề rộng khay mỗi lần bấm** (dòng B6: bản chốt cuộn 0,7 khung nhìn mỗi lần bấm; contract §2.12 ghi nút cuộn đúng một khung nhìn) — Paul nhận, **thay** "một khung nhìn" đã ký ở `7863373232`.
- **Điểm 11 — nhận chung các chỗ lệch còn lại của mục 3 này:** không thanh tiêu đề (A1, A2), khay gỗ (B2), cầm ngang khay hai cột cuộn được (B1), màn hoàn thành ngay trên màn chơi với ba nút (D1, D3), bỏ con dấu và nghi thức Masterpiece (D5), đồng hồ đứng khi mở menu hoặc rời app (E3, E4), nút nhỏ nhất 48 (H1), và cỡ bàn cầm ngang (A7; kích thước, thanh và tên dùng cho hai số 335 và 267 đã ghi ở dòng A7, bên điều phối kiểm hai số ở `8086097460`; *phòng Duet sửa dẫn ở đợt 22*).
- **Bốn mục kê tên riêng** (theo ý kiến của phòng build: gộp vào điểm 11 được, nhưng văn bản §0 phải kê tên riêng từng mục): chữ nghiêng giả lập (A4), bảng màu riêng `VintagePalette` (A5), chuông hoàn thành đổi chỗ kêu (D6), và **Theme + Keep screen on có ở cả hai menu** (F1 và mục 15.5 điểm 1).
- *Phòng Duet thêm ở đợt 22, theo bản đối chiếu của bên soát (chưa phải §0):* các dòng khác của mục 3 cũng thuộc điểm 11 (nhận chung) và cần có tên trong văn bản §0: nút chỉ hiện sau khi đọc hết hoặc Skip (D2), nhãn "Time played" (D4), `best_time` là giờ lắp ghép thuần (E5). Paul trả lời riêng trong chat, sau bản đối chiếu (ghi nhận `8087066075`, chưa phải §0): hình con mắt và cây nến, huy hiệu 64 (A3): nhận; chữ phần khung ngừng lớn ở 1,35× (H2): nhận; khay trôi theo đà của Flutter (phần quán tính của B6): nhận tạm, xem lại trên A23; tranh ghép xong to hơn lúc chơi ở vài cửa sổ hiếm, vì khi tranh còn chỗ to thêm thì khung truyện không giữ quá 52% (tablet lớn 40%) (mục 17.17): nhận; bàn cầm dọc trên tablet không dừng ở 640 (dòng A8): nhận, cho màn vintage; viền ô sắp thả trên nền tối giữ cách vẽ hiện nay, chỉ cho màn vintage. **Điểm 10 — bảy tranh dài hơn 1,50 bị cắt trên bàn (CROP-1 §2.4):** câu trả lời của Paul trong chat là nhận tạm (điểm 10 của `8086189333`); chưa ghi ở PLAY-1, CROP-1 hay danh sách này trước đây.

## 4. Những chỗ bản chốt không vẽ, em tự chọn

Paul hoặc James đổi được từng mục.

1. **Next painting:** mở tranh kế tiếp cùng chủ đề theo thứ tự manifest, qua đúng cửa cũ (kiểm
   quyền mở khoá, rồi màn chọn chế độ). Hết chủ đề thì về kệ.
2. **Preview:** giữ nút thì tranh mẫu hiện mờ 70% trên bàn; thả ra thì tắt.
3. **Máy ngang rất hẹp (16:9 trở xuống):** cột trái thu còn 96dp; hẹp hơn nữa thì ẩn tên tranh để
   bàn không quá nhỏ. *Đợt 11:* tên không còn bị ẩn; tên dài thì chữ nhỏ lại tới 17, rồi bàn nhường (đợt 11 tối đa
   10%, mục 15.3; từ đợt 12 tối đa 60%, bàn giữ ít nhất 40%, mục 16 và 17). *Đợt 20: cột tên màn ngang rộng ít nhất
   100 (trước 128); bậc 96, rồi 62, giữ cho cửa sổ hẹp và nay áp cả cho bàn không vuông (`8080860426` điểm 1 và 7; mục 17.16).*
4. **Khung truyện hẹp:** hai nút ngà luôn cùng một hàng; thiếu chỗ thì chữ nhỏ lại, vùng chạm vẫn 48dp.
5. **TalkBack bật:** dòng thời gian và 3 nút hiện ngay, không bắt cuộn. **Giảm chuyển động:** bỏ
   trượt và mờ dần, hiện ngay trạng thái cuối.
6. **Ảnh tranh không tải được:** mảnh tô màu phẳng, vẫn chơi được.
7. **Nút lùi của máy:** đang mở menu thì đóng menu; không thì rời ván (ván được lưu).
8. **Wakelock, tờ Sound, rung khi đặt mảnh:** dùng lại đúng dây nối của màn chơi hiện tại. Đợt 2:
   màn hình chỉ được giữ sáng trong lúc lắp ghép; giải xong thì thả, "Play again" thì giữ lại.
9. **(Đợt 2) Thả mảnh về đúng ô nó đang nằm:** không tiếng, không lời đọc, không ghi lưu. Trước đó
   (và trên màn chơi hiện tại) ca này vẫn kêu và ghi lưu lại.
10. **(Đợt 2) Chờ chia bài:** ván mới chờ thứ tự màu tính xong rồi mới hiện mảnh trong khay; trong
    lúc chờ khay trống, không thao tác được, giờ chưa chạy. Chưa đo trên máy thật là chờ bao lâu.
11. **(Đợt 2) Sau khi truyện lộ dòng thời gian và 3 nút:** 3 nút chỉ nhận chạm sau 0,8 giây, để cú
    bấm thứ hai vào "Skip ›" không trúng "Play again" (lỗi 5 của bên soát).
12. **(Đợt 3, đã bỏ ở đợt 8 và đợt 10) Ngoại lệ của "chạm lúc khay đang trôi chỉ dừng khay":** lúc đầu bấm
    mũi tên lúc khay còn đang trôi thì vẫn cuộn tiếp một bước. Nay cú bấm đó chỉ làm khay dừng, kể cả trong 260 ms
    khay chạy sau một lần bấm mũi tên (mục 14; bản soát `47fc92f` câu 3, ghi nhận `7992793330`). Chạm vào bàn lúc khay đang
    trôi thì khay dừng và cú chạm vẫn có tác dụng trên bàn.
13. **(Đợt 3) Chạm vào dải mũi tên luôn là bấm mũi tên,** kể cả khi có mảnh nằm dưới dải: muốn lấy
    mảnh đó thì kéo nó ra, hoặc cuộn cho nó ra khỏi dải rồi chạm.

Một điều thấy được khi cắt vuông: vài ảnh tranh có sẵn viền tối trong file (ví dụ `a1p1`), nên mép
bàn lộ một vạch tối ở trên và dưới. Đó là dữ liệu ảnh, PR này không đụng `content/`.

## 5. Đã kiểm gì

Trên head của đợt 4, chạy tại chỗ:

- `flutter analyze`: sạch.
- `flutter test`: **1224/1224 đạt** = 875 test đã khoá từ trước (công tắc tắt, không file nào đổi)
  + 349 phép thử của màn vintage (313 của đợt 1–3, mục 7.1, và 36 của đợt 4, mục 8.6). 349 phép
  thử này còn được chạy thêm ở hai thứ tự ngẫu nhiên, đều đạt.
- Toàn bộ cổng tĩnh của `ci.yml`: engine purity, tests lock, 32 bước `check_e_step.sh`, 6 bước E
  và độ phủ engine đều đạt.
- Riêng 25 phép thử của lỗi 7 và lỗi 9 đã được chạy với code trước khi sửa: 13 phép thử đỏ (4 của
  lỗi 7, 9 của lỗi 9), 12 phép thử còn lại mô tả phần không đổi nên xanh; sau khi sửa cả 25 xanh.
- Bộ kiểm 208 phép thử của đợt 1 nằm ngoài kho và viết cho cách kéo cũ (nhấn giữ, dung sai); nó
  không còn chạy được với code mới và đã được thay bằng các phép thử trong kho.

## 6. Chưa kiểm được

- **Chưa chạy trên máy Android thật hay máy ảo.** Môi trường dựng không có Android SDK nên cũng
  chưa build được APK có bật công tắc. CI build APK debug với công tắc tắt.
- Vì vậy chưa đo: độ mượt khi kéo mảnh và cuộn khay trên máy yếu, phông chữ và bóng đổ thật trên
  màn hình máy, tai thỏ / lỗ camera / thanh điều hướng cử chỉ, rung, âm thanh, TalkBack thật.
- Chưa so từng điểm ảnh với bản vẽ; em so bằng mắt từng ảnh với ảnh bản chốt.
- **Cảm giác kéo thả** (mượt, "độ hít", khớp êm như Puffies) là tiêu chí nghiệm thu hạng đầu của
  bên soát và chỉ tay Paul trên A23 phán được. Test ở đây chứng minh mảnh rơi đúng ô theo luật và,
  từ đợt 4, rằng chuyển động có thật, đúng hướng, đúng thời lượng; không chứng minh được là nó "đã
  tay" (mục 8.7).
- **Luật 6 (đo máy thật và hiệu năng theo PLAY-1 §2.14 trên A23, bản bật công tắc):** chưa có số
  nào. Gồm cả thời gian chờ chia bài theo màu ở ván mới (giải mã ảnh ở cỡ gốc).

## 7. Đợt 2 (23/12/2026): ba phần bên soát đưa ở issue #2

Nguồn: ba comment của phiên điều phối trên issue #2 (`7964270312` 10 lỗi, `7964381066` 31 test P0,
`7964385732` 6 luật PLAY-1). Bên soát ghi rõ các lỗi là do đọc code ở head `5a43466`, chưa chạy
trên máy. James bảo làm cả ba; thứ tự làm: test, rồi lỗi, rồi luật.

### 7.1 Test P0 — đủ 31 ca

14 file trong `test/features/vintage_play/` (13 file test + 1 file dùng chung), 313 phép thử, đều
đạt (đợt 2: 12 file, 276 phép thử; đợt 3 thêm 2 file, 37 phép thử). Mỗi tên phép thử bắt đầu bằng
mã ca.

| Nhóm | Ca | File |
|---|---|---|
| Đồng hồ và lưu | CLS-01, 02 | `vintage_clock_test.dart` |
| | CLS-03 … 07 | `vintage_clock_save_test.dart` |
| | CLS-09 (ở mức shell) | `vintage_shell_test.dart` |
| Luật ghép | VGR-01 … 07 | `vintage_rules_test.dart` |
| | VGR-09 | `vintage_tray_test.dart` |
| | VGR-11 (ở mức shell) | `vintage_shell_test.dart` |
| Màn 100% | FS100-01 … 06, VLS-08 | `vintage_finish_test.dart` |
| Bố cục | VLS-01, 02 | `vintage_layout_test.dart` |
| | VLS-04, 05 | `vintage_touch_test.dart` |
| Công tắc và dây nối | WF-01, 02, 03 | `vintage_shell_test.dart` |

Ngoài 31 ca P0 còn có test cho phần mới của đợt 2: `VBUG-01 … 10` (8 lỗi đã sửa, mục 7.2,
`vintage_bugfix_test.dart`), `VP1-01 … 04` (lift, ô đích, cỡ mảnh kéo, khung cắt,
`vintage_geometry_test.dart`), `VCO-01 … 05` (gom màu, `vintage_colour_order_test.dart`),
`VTG-01 … 03` và `VDL-01 … 04` (cử chỉ khay và chia bài, `vintage_tray_test.dart`). Đợt 3 thêm
`VBUG-07`, `VBUG-09` (`vintage_arrows_glide_test.dart`) và `VHT-01 … 03` (gợi ý,
`vintage_hint_test.dart`).

**Phải nói thẳng:**

- Test do chính phiên viết code viết và khoá, theo lời James. Chúng không độc lập như quy trình
  của kho đòi (PR test riêng, người khác viết). Code owner cần duyệt `test/` và `tests.lock`.
- "Test trước" ở đây là thứ tự làm việc và thứ tự commit, không phải bằng chứng đỏ-rồi-xanh: test
  gọi các móc chỉ có ở code mới (`trayOrderSource`, `onPlayingChanged`, `vintage_geometry.dart`…),
  nên với code cũ ở head `5a43466` chỉ file đồng hồ thuần (13 phép thử) chạy được và đạt; 10 file
  còn lại không biên dịch được với code cũ. Vì vậy em không có bảng "ca nào đỏ trước khi sửa" cho
  đợt 2. Đợt 3 thì có cho lỗi 7 và lỗi 9 (mục 5); test gợi ý gọi tham số mới của khay nên với code
  cũ không biên dịch được.
- Không file test nào có từ trước PR này bị sửa; không test nào bị bỏ qua hay tắt. Đợt 3 có sửa ba
  file test của chính PR này (`vintage_bugfix_test.dart`: thời gian gợi ý 1,2 → 1,6 giây;
  `vintage_tray_test.dart`: bấm mũi tên bằng cú chạm vào vùng mũi tên; file dùng chung: thêm hàm
  phụ) và khoá lại.

**Ca mà kỳ vọng của bên soát không khớp luật hoặc code — em viết theo luật PLAY-1 mới:**

| Ca | Danh sách P0 ghi | Test của em kiểm |
|---|---|---|
| VGR-01 | Nhấc mảnh khay bằng nhấn giữ 500 ms; thả "trong dung sai" của ô nhà. | Kéo thẳng, không nhấn giữ; rơi vào ô chứa tâm mảnh (luật 1 và 2 của chính bên soát, PLAY-1 §2.6). |
| VGR-02 | Thả "ngoài dung sai" thì về khay. | Không còn dung sai: tâm mảnh ngoài bàn quá 12dp thì mảnh khay về khay, mảnh bàn ở nguyên ô (hoặc về khay nếu tâm nằm trong khay). |
| VGR-09 | Khay theo "thứ tự xáo cố định". | Ván mới theo thứ tự màu (luật 3); xáo chỉ còn là đường dự phòng. Các vế còn lại (dồn sát, ô thứ i là mảnh thứ i, mảnh về đúng hạng) giữ nguyên. |
| FS100-03, 05 | Ba nút bấm được ngay khi lộ. | Ba nút nhận chạm sau 0,8 giây (cách sửa lỗi 5). |
| VLS-02 | Vùng chạm mũi tên ≥ 48. | Đúng, nhưng vì vậy vùng chạm mũi tên trên lấn 2dp vào hàng mảnh đầu, và trên A23 ngang vùng mũi tên dưới che 24dp của hàng thứ hai (xem lỗi 9). Test "tới được" bằng chạm tính theo điểm chạm lùi vào 4dp; từ đợt 3 kéo thì tới được mọi mảnh đang lộ (VBUG-09). |

### 7.2 10 lỗi — sửa cả 10 (8 ở đợt 2; lỗi 7 và 9 ở đợt 3, theo lựa chọn của James)

| # | Lỗi bên soát nêu | Đã làm | Test |
|---|---|---|---|
| 1 | Gợi ý trừ lượt khi không làm gì | Bấm khi đang kéo, đang giữ Preview, hoặc gợi ý trước còn sáng: không trừ lượt. | VBUG-01 |
| 2 | Giữ màn hình sáng sau khi giải xong | Thả ở mảnh cuối; "Play again"/Restart sau khi giải thì giữ lại. | VBUG-02 (màn và shell) |
| 3 | Menu mở mà trình đọc màn hình vẫn đặt được mảnh, dùng được Hint | Khi menu mở: chạm, Hint, mũi tên, Preview đều bị bỏ qua; lớp menu chặn semantics bên dưới. | VBUG-03 |
| 4 | Hệ điều hành huỷ cử chỉ giữa lúc kéo thì mảnh vẫn bị đặt | Huỷ chỉ trả mảnh về chỗ cũ: không đặt, không tiếng, không ghi lưu. | VBUG-04 |
| 5 | Skip rồi bấm lại có thể trúng "Play again" | Ba nút chỉ nhận chạm sau 0,8 giây kể từ lúc lộ; bấm đúp Skip vô hại. Không thêm hộp hỏi lại. | VBUG-05 |
| 6 | Kéo ngắn 13–18dp trong khay vừa cuộn vừa chọn nhầm | Một ngưỡng 12dp quyết cuộn hay nhấc; đã cuộn thì không còn là chạm. | VBUG-06, VTG-01 |
| 7 | Chạm để dừng khay đang trôi bị coi là chạm mảnh | Đợt 3, James chọn: cú chạm bắt được khay đang trôi chỉ làm khay dừng; không chọn, không nhấc mảnh. Ngón đó vẫn cuộn tiếp được. Mũi tên là ngoại lệ (mục 4, điểm 12). | VBUG-07 |
| 8 | Xoay máy khi đang đọc truyện thì không lộ thời gian và ba nút | Đã xác nhận là lỗi thật (mốc cuộn bị kẹp lại mà không báo). Giờ khung truyện kiểm lại mốc cuộn khi kích thước đổi. | VBUG-08 |
| 9 | Màn ngang: vùng mũi tên nuốt chạm của mảnh bên dưới | Đợt 3, James chọn: mũi tên chỉ nhận cú chạm; cú kéo bắt đầu trên dải mũi tên thì khay nhận (cuộn, hoặc nhấc mảnh nằm dưới). Hình vẽ giữ đúng bản chốt. Số tính từ bố cục trước khi sửa (chưa chạy trên máy): hai vùng mũi tên cộng 96dp, bằng 35% chiều cao khay ở 844×390, 40% trên A23 ngang, 14% trên tablet. | VBUG-09 |
| 10 | Hai ngón: giữ Preview, ngón kia đặt mảnh cuối thì lỗi `setState` sau dispose | Nút kiểm `mounted`; huỷ nút thì báo "thả" đúng một lần. | VBUG-10 |

**Lỗi 7 và 9 là lựa chọn về cảm giác, không phải lỗi rõ ràng.** Bên soát ghi "cần chốt". James chọn
ngày 23/12/2026 trong hai phương án em nêu (giữ như cũ, hoặc đổi như trên). Paul muốn khác thì đổi
lại được trong vài dòng; test VBUG-07 và VBUG-09 khi đó phải sửa theo.

### 7.3 6 luật PLAY-1 — gắn 3 và phần nhìn thấy của luật 4; luật 5 bỏ theo James (comment `7974853417` ký tên Paul, đăng từ tài khoản chủ repo, không tính là §0; PLAY-1 §2.11 đã đổi ở `112768a`, chờ §0); luật 6 cần máy thật

| # | Luật | Trạng thái |
|---|---|---|
| 1 | Dính theo ô chứa tâm mảnh, bỏ dung sai (§2.6) | **Đã gắn.** `snapToleranceRatio` và `Board.snapTarget` không còn trên đường thả của màn vintage. Bàn nới 12dp; điểm thả là vị trí nhả tay. Test VP1-02, VGR-01, VGR-02. |
| 2 | Kéo thẳng từ khay; lift động L48; chốt 12dp, vớ 18dp; cỡ mảnh kéo 1,0–1,5× ô (§2.6, §2.12) | **Đã gắn.** Không còn nhấn giữ. Viền ô đích vẽ trên mảnh đang kéo. Test VP1-01, VP1-03, VTG-01 … 03, VGR-01 … 04. |
| 3 | Gom màu ấm/lạnh một luật (§2.13(A)) | **Đã gắn** cho ván mới: đo màu trung bình thân mảnh trên ảnh giải mã ở cỡ gốc, tính ngoài luồng vẽ; ván lưu dở giữ thứ tự cũ; ảnh hỏng thì xáo. `a1p1` 3×3 ra đúng dãy ghim `[1,2,0,4,8,7,5,6,3]`. Test VCO-01 … 05, VDL-01 … 04. |
| 4 | Gợi ý: lưu `hints_used`; sáng mảnh cùng ô nhà 1,6 giây (§2.12) | **Phần nhìn thấy đã gắn ở đợt 3** (James chọn): mảnh đầu khay và ô nhà cùng sáng 1,6 giây, khay cuộn về mảnh đó; test VHT-01 … 03. **Phần lưu số lượt chưa làm — cần Paul:** thoát ván rồi vào lại vẫn có lại 3 lượt (mục G3). *Đợt 22: đã làm; số gợi ý đi theo ván dở, lưu ở bảng `settings`, không đổi schema (mục 17.18, dòng G3).* |
| 5 | Panorama: khoá ngang, tấm Start, khay lật trang (§2.11) | **Không dựng.** James quyết ngày 23/12/2026: bỏ bố cục panorama, một bố cục cho mọi tranh (nguyên văn: "Bỏ panorama"). Quyết định này đổi quyết định của Paul ghi trong PLAY-1 §2.11 ("Tự xoay ngang luôn", 19/12/2026). Comment `7974853417` trên PR này (tài khoản chủ kho, ký tên Paul, 23/12/2026) xác nhận bỏ khung panorama. **Còn lại cho Paul:** sửa §2.11 trên GitHub; bên soát chưa nhận comment đó là câu §0. |
| 6 | Đo máy thật và hiệu năng trên A23 (§2.14) | **Không làm được ở đây:** môi trường dựng không có máy Android. |

**Hai điều Paul cần biết ở luật 4 và 5:**

- **Luật 4, phần lưu số lượt.** Cần thêm một cột vào bảng lưu ván dở. Cổng SAVE-1 của kho đang
  ghim schema 2 và PR #196 (nháp, chưa gộp) đã thêm `hints_used` với schema 3, nên PR này không đổi
  schema lần hai; cột đó nên đến từ #196. *Đợt 22: đã làm, số gợi ý đi theo ván dở (mục 17.18).*
- **Luật 5, bỏ panorama.** PR này không gỡ, không thay tranh nào và không đụng danh mục tranh. James
  nói phòng build sẽ tìm tranh khác thay cho các tranh panorama. Chuyện 54 tranh `original_ratio`
  bị cắt vuông trên màn vintage (mục C1) vẫn còn nguyên và vẫn chờ Paul.

### 7.4 Chưa làm và vì sao

- Lưu số lượt gợi ý đã dùng (luật 4): chờ cột `hints_used` của PR #196. *Đợt 22: đã làm, số gợi ý đi theo ván dở (mục 17.18).*
- Panorama (luật 5): không dựng, theo quyết định của James; comment `7974853417` trên PR ký tên Paul, đăng từ
  tài khoản chủ repo, không tính là §0 của Paul. *Đợt 22 sửa:* PLAY-1 §2.11 đã đổi ở `112768a` (bỏ panorama; câu trả lời
  của Paul trong chat, điểm 9 của `8086189333`, chưa phải §0); chờ §0 của Paul.
- Luật 6 và mọi phép đo trên máy thật: không có máy.
- Phần còn lại của §2.12 (quán tính 0,92, nút cuộn một khung nhìn): mục B6. Dồn chỗ trượt 260 ms
  đã làm ở đợt 4.
- Chuyển động "hít" khi mảnh rơi vào ô: đợt 1–3 chưa có (mảnh vào ô ngay lúc nhả tay). Paul cầm
  thử thấy thiếu, James bảo chỉnh: đợt 4 đã thêm (mục 8), đợt 5 chỉnh lại theo đoạn quay (mục 9).
- Ảnh chụp ở mục 2 chưa dựng lại cho đợt 2, 3, 4 và 5.
- Không đăng gì lên issue #2; James chưa bảo đăng. Các chỗ lệch kỳ vọng nằm ở đây và ở mô tả PR.

## 8. Đợt 4 (23/12/2026): kéo và thả mảnh cho mượt

Nguồn: James, 23/12: "Chỉnh game play kéo mảnh cho mượt đi", chọn "Bản dựng game". Bối cảnh:
comment `7969724781` của phòng build trên issue #2 (ghi chú thử máy, chưa phải bản soát chính thức)
chép lời Paul sau khi cầm bản bật công tắc trên A23: lực hút snap "đã hút được nhưng YẾU, không tự
nhiên, có vẻ lag", yêu cầu "hút mạnh hơn và mượt tự nhiên — chỉnh đường cong/thời gian chuyển động
của snap, không giật khung". Bản nháp FEEL-1 (PR #198) được đọc làm tham khảo; không lấy code từ đó.

### 8.1 Trước đợt này, vì sao thấy yếu và trễ

Đọc code mà ra, không đo được trên máy:

- Nhả tay là mảnh **nhảy thẳng** vào ô, không có chuyển động nào. Nhả hụt thì mảnh biến về chỗ cũ.
  Nhấc lên thì mảnh nhảy một phát lên trên ngón.
- Mỗi lần ngón nhích, **cả màn dựng lại** và cả khay (mọi mảnh, mỗi mảnh một bóng đổ) vẽ lại.
- Sau mỗi lần đặt đúng, số đếm chạy 320 ms và trong lúc đó cả màn dựng lại từng khung hình.

### 8.2 Đã đổi gì (chỉ phần nhìn)

| Lúc | Trước | Đợt 4 |
|---|---|---|
| Nhấc mảnh | Nhảy lên trên ngón. | Trượt từ chỗ đang nằm lên chỗ trên ngón trong 120 ms, giảm tốc dần. Vị trí theo luật (tâm mảnh 48dp trên ngón) có hiệu lực ngay từ đầu: viền ô đích và chỗ rơi tính theo đó, không chờ hình vẽ. |
| Đang kéo | Mỗi lần ngón nhích dựng lại cả màn, vẽ lại bàn và khay. | Mảnh bám ngón 1:1, không làm trễ. Chỉ một lớp vẽ riêng (mảnh đang cầm và viền ô đích) vẽ lại; bàn và khay không dựng lại, không vẽ lại. |
| Nhả trên một ô | Mảnh hiện ngay trong ô. | Mảnh được **hút** vào ô trong 140–240 ms tuỳ quãng: lao nhanh lúc đầu rồi hãm êm (hơn nửa quãng trong 1/5 thời gian đầu, không vọt quá ô), tới nơi thì nhún nhẹ một lần (nhỏ đi 3,5% rồi trả về, 160 ms). Ô đúng hay ô sai chuyển động y hệt nhau: không lộ đáp án. **Đợt 5 đổi:** hút còn 33–120 ms, bỏ nhún (mục 9.3). |
| Nhả hụt; hệ thống huỷ cử chỉ; mở menu lúc đang cầm | Mảnh biến về chỗ cũ. | Mảnh trượt về chỗ cũ trong 200–340 ms, tăng rồi giảm tốc. Không tiếng, không lưu, như trước. |
| Mảnh bị đẩy khỏi ô (đổi chỗ) | Hiện ngay ở chỗ mới. | Trượt sang chỗ mới, nằm dưới mảnh vừa đặt. |
| Chạm mảnh rồi chạm ô | Hiện ngay trong ô. | Trượt từ chỗ nó nằm vào ô, cùng kiểu hút. |
| Kéo mảnh từ bàn về khay | Hiện ngay trong khay. | Trượt về khe của nó; các mảnh khác trượt mở chỗ. |
| Khay dồn chỗ | Dồn ngay. | Trượt 260 ms, giảm tốc dần (số của PLAY-1 §2.12). Chạm thì tính theo vị trí cuối, đúng contract. **Đợt 5 sửa:** khay không còn nhảy khi đang cuộn sát cuối (mục 9.5). |
| Số đếm trên huy hiệu | Cả màn dựng lại mỗi khung trong 320 ms. | Chỉ huy hiệu dựng lại. |
| Khung hình tới trễ | (không có chuyển động) | Mỗi khung chuyển động chỉ tiến tối đa 32 ms, nên máy khựng thì mảnh chậm lại một nhịp chứ không nhảy cóc. Khung đầu tiên luôn vẽ mảnh ở điểm xuất phát. |
| Mảnh cuối | Hiện ngay, màn hoàn thành chạy. | Màn hoàn thành bắt đầu ngay lúc nhả tay như trước; mảnh được hút theo tấm bàn đang dời. |
| Máy bật "Xoá hiệu ứng động" | — | Không gì trượt: mọi thứ tới nơi ngay. |
| Xoay máy giữa chừng | — | Mảnh đang trượt tới nơi ngay. |

### 8.3 Không đổi

- Bàn cờ đổi, tiếng đặt mảnh, lời đọc cho TalkBack và điểm lưu vẫn xảy ra **ngay lúc nhả tay**
  (SOUND-1: mỗi lần phân giải đặt mảnh một lời gọi). Chuyển động chỉ là hình.
- Chỗ rơi vẫn là ô chứa tâm mảnh tại vị trí nhả; lift L48; cỡ mảnh khi kéo; viền ô đích nằm trên
  mảnh và cùng kiểu cho ô đúng lẫn ô sai; không cộng lệch chỗ bấm. Khi đã cầm yên, mảnh được vẽ y
  như trước (cùng chỗ, cùng cỡ, cùng bóng).
- Không file nào ngoài `lib/features/vintage_play/` và test của chính màn này bị đổi. Công tắc vẫn
  mặc định tắt; tắt thì app y như trước.

### 8.4 Các con số — gom một chỗ để Paul chỉnh trên A23

`lib/features/vintage_play/vintage_motion.dart`, lớp `VintageFeel`:

| Tên | Giá trị | Là gì |
|---|---|---|
| `rise`, `riseCurve` | 120 ms, ease-out cubic | Mảnh trượt lên chỗ trên ngón khi nhấc. Đặt 0 nếu muốn mảnh có mặt trên ngón ngay khung đầu. |
| `pullBaseMs`, `pullPerDpMs`, `pullMaxMs` | **33 ms + 0,3 ms mỗi dp, tối đa 120 ms** (đợt 4: 140 + 0,25, tối đa 240) | Thời gian hút vào ô. |
| `pullHeadStart` | **16 ms** (mới ở đợt 5) | Ở khung hình đầu tiên sau khi nhả tay, mảnh đã đi được chừng này thời gian của cú hút, nên không có khung nào mảnh còn đứng yên ở chỗ nhả. |
| `pullCurve` | `Cubic(0.16, 1, 0.3, 1)` | Đường cong hút: gắt lúc đầu, êm lúc cuối, không vọt quá. |
| ~~`press`, `pressDepth`~~ | **đã bỏ ở đợt 5** (đợt 4: 160 ms, 3,5%) | Cái nhún khi mảnh ngồi vào ô. Đoạn quay không có nhún: mảnh vào chỗ là nằm yên. |
| `backBaseMs`, `backPerDpMs`, `backMaxMs`, `backCurve` | 200 ms + 0,3 ms mỗi dp, tối đa 340 ms, ease-in-out cubic | Trượt về chỗ cũ. |
| `close`, `closeCurve` | 260 ms, ease-out cubic | Khay dồn chỗ (số của PLAY-1 §2.12). |
| `heldLift`, `trayLift` | 6, 3 | Độ cao bóng của mảnh đang cầm và mảnh trong khay (như trước). |
| `longestStep` | 32 ms | Mức tiến tối đa của chuyển động trong một khung hình. |

Các số này em chọn khi chưa ai cầm máy. Đợt 4 chúng gần với bản nháp FEEL-1 (hút 140–240 ms thay
vì 160–260 ms, đường cong gắt hơn, vì Paul báo "yếu"). Đợt 5 rút cú hút xuống 33–120 ms theo đoạn
quay (mục 9); Paul chưa cầm bản nào có các số của đợt 4 hay đợt 5 khi đưa nhận xét "yếu, lag" (nhận
xét đó là về bản đợt 2). Test VMO-01 từ đợt 5 chỉ ghim **giới hạn** (cú hút thường gặp không quá 66
ms, không cú nào quá 120 ms, trượt về không quá 400 ms và chậm hơn mọi cú hút), không ghim từng số,
để Paul chỉnh trên A23 mà không phải sửa test đã khoá (mục 9.6, DND-06).

### 8.5 Cần Paul quyết

1. **Tiếng (và rung, nếu sau này nối vào màn này) phát lúc nhả tay hay lúc mảnh chạm ô.** Hiện tiếng
   phát lúc nhả; mảnh ngồi vào ô sau 0,14–0,24 giây, phần lớn quãng đi xong trong khoảng 50 ms đầu.
   Dời tiếng tới lúc chạm ô là đổi cách hiểu SOUND-1/SNAP-1 nên em không tự làm. *Đợt 5:* mảnh
   ngồi vào ô sau 33–120 ms (2 đến 5 khung hình), nên tiếng và hình gần như trùng nhau; tiếng vẫn
   phát lúc nhả.
2. **Viền ô đích nét đứt màu đen** mà Paul nêu trong cùng ghi chú thử máy: đợt 4 chưa làm; **đợt 5
   đã làm** theo lựa chọn "Viền đen đứt quãng", "đen mờ nhé" (mục 9.4). Nó khác luật màu viền hiện
   hành, kê ở mục 9.7.
3. **120 ms mảnh trượt lên:** trong 120 ms đầu, hình vẽ đang trên đường tới vị trí theo luật. Luật
   áp dụng ngay, chỉ hình là tới sau. Nhả tay khi mảnh còn đang lên thì mảnh được hút vào ô từ chỗ
   mắt đang thấy nó.
4. **Có cần lực hút ngay trong lúc còn đang kéo không** (mảnh tự nhích về tâm ô khi tới gần): không
   làm, vì PLAY-1 §2.6 bắt mảnh bám ngón và chỗ rơi tính tại vị trí nhả.
5. Các con số ở mục 8.4.
6. Phần còn lệch của §2.12 (B6): quán tính 0,92 và mũi tên một khung nhìn. Cuộn khay vẫn dựng lại
   màn mỗi khung; chưa tối ưu vì yêu cầu đợt này là kéo mảnh.

### 8.6 Test

- Thêm `test/features/vintage_play/vintage_motion_test.dart`, 36 phép thử ở đợt 4 (đợt 5: 39, xem
  mục 9.8):

  | Ca | Số phép thử | Kiểm gì |
  |---|---|---|
  | VMO-01 | 2 | Các con số: thời gian hút và trượt về theo quãng; đường cong hút đi hơn nửa quãng trong 1/5 thời gian đầu, không lùi, không vọt quá. |
  | VMO-02 | 5 | Mô hình chuyển động: khung đầu vẽ ở điểm xuất phát dù khung tới trễ; mỗi khung tiến tối đa 32 ms; hút xong nhún một lần rồi hết; trượt về không nhún; nhấc lên 120 ms trong khi vị trí theo luật có ngay; ngón không nhích thì không vẽ lại. |
  | VMO-10 | 2 | Kéo mảnh qua 12 bước: không dựng lại, bàn và khay không bị đánh dấu vẽ lại, chỉ lớp mảnh đang cầm vẽ lại; mảnh nằm đúng trên ngón từng bước. |
  | VMO-11 | 4 | Nhả trên ô: bàn cờ và tiếng đổi ngay trước khi vẽ khung nào; mảnh đi hơn nửa quãng trong 3 khung, không lùi, có nhún, tới nơi đúng hạn; ô sai cũng chuyển động như vậy và không có tiếng. |
  | VMO-12 | 5 | Nhả hụt, bị hệ thống huỷ, mảnh trên bàn nhả ra ngoài: trượt về, khe chờ nó, không tiếng, không lưu. |
  | VMO-13 | 4 | Nhấc: vẽ từ khe lên trong 120 ms; luật không chờ hình (nhả khi còn đang lên vẫn rơi đúng ô). |
  | VMO-14 | 2 | Máy xoá hiệu ứng động: nhấc, đặt, hụt, dồn khay đều tới nơi ngay. |
  | VMO-15 | 4 | Khay dồn chỗ 260 ms; chạm trúng mảnh ở vị trí cuối ngay từ khung đầu; mảnh về khay thì các mảnh khác mở chỗ. |
  | VMO-16 | 2 | Đổi chỗ: mảnh bị đẩy cũng trượt (sang ô khác, hoặc về khay), nằm dưới mảnh vừa đặt. |
  | VMO-17 | 2 | Chạm-chạm: mảnh trượt từ khe vào ô. |
  | VMO-18 | 1 | Số đếm chạy mà bàn và khay không dựng lại. |
  | VMO-19 | 1 | Mảnh cuối: hoàn thành tính ngay lúc nhả; mảnh ngồi đúng ô trên tấm bàn đang dời. |
  | VMO-20 | 2 | Xoay máy thì mảnh đang trượt tới nơi; bắt lại mảnh đang trượt về thì nhấc từ chỗ nó đang ở. |

- Sửa test cũ của chính PR này, không nới phép so nào: 14 dòng đọc vị trí và ô đích của mảnh đang
  cầm chuyển từ lớp vẽ khay sang lớp vẽ mới (cùng giá trị, cùng phép so); 4 ca soi điểm ảnh VLS-05
  thêm bước chờ mảnh tới nơi rồi mới soi; harness thêm `motionPainter`, `motionOf`, `traySliding`,
  `settleMotion`. Không test nào bị bỏ qua hay tắt; không test nào có từ trước PR này bị sửa.
- Như các đợt trước: test do **chính phiên viết code** viết và khoá, không độc lập, cần code owner
  duyệt.
- Đỏ trước xanh sau: file test mới không biên dịch được với code cũ (chưa có `vintage_motion.dart`)
  nên không có lần chạy đỏ theo nghĩa đó. Thay vào đó có hai bằng chứng. Một, 4 ca soi điểm ảnh cũ
  đỏ với code mới cho tới khi chúng chờ mảnh tới nơi, tức chuyển động có thật trên điểm ảnh. Hai,
  bốn lần cố ý làm hỏng code rồi chạy file test mới: cho màn dựng lại mỗi lần ngón nhích → 2 phép
  thử VMO-10 đỏ; bỏ trượt, cho mảnh tới nơi ngay → ít nhất 12 phép thử đỏ; đổi đường cong hút thành
  đường thẳng → 3 đỏ; bắt luật chờ hình vẽ lúc nhấc → 3 đỏ. Sau mỗi lần, code được trả lại nguyên.

### 8.7 Chưa kiểm được

- **Cảm giác trên tay và số khung hình trên A23:** không có máy. Test chứng minh chuyển động có
  thật, đúng hướng, đúng thời lượng trên đồng hồ giả lập 60 khung/giây, và số lần dựng lại, vẽ lại
  giảm. Chúng không chứng minh "mượt như Puffies"; cái đó tay Paul trên A23 phán.
- Chi phí vẽ của khay (mỗi mảnh một bóng đổ) vẫn như cũ mỗi khi khay phải vẽ lại (cuộn, dồn chỗ).
- Mảnh đang trượt về một khe bị mép khay che một phần thì được vẽ đè lên mép cho tới khi tới nơi;
  khe khuất hẳn thì mảnh trượt tới mép khay gần nhất rồi vào khay.
- Chưa build được APK bật công tắc ở đây (không có Android SDK), như các đợt trước.


## 9. Đợt 5 (23/12/2026): đặt mảnh theo cảm giác của đoạn quay "puffies.", viền ô đích nét đứt đen mờ, khay không nhảy

Nguồn, nguyên văn người dùng ngày 23/12: "Đây là ghép mảnh game play puffie này" (kèm một đoạn quay
màn hình game "puffies."), "Chỉnh pr 205 như vậy và sửa luôn 208" (phần 208 là PR khác, không nằm
ở đây), rồi "Viền đen đứt quãng" và "đen mờ nhé" khi được hỏi về viền ô đích. Cùng đợt, bản soát lại
head `c181057` của bên soát (issue #2, comment `7976382448`, kết luận CHỈNH, 17 mục) được đọc và
từng điểm được đối chiếu với code trước khi làm (mục 9.6).

Đoạn quay chỉ dùng để hiểu **cảm giác**. Không hình, màu, hiệu ứng hay tài nguyên nào của game đó
được chép; màn chơi vẫn là bản chốt của James.

### 9.1 Đoạn quay cho thấy gì

Em chỉ xem được **ảnh tĩnh cắt từ đoạn quay** (khoảng 60 khung/giây, 38 giây) và **không nghe được
tiếng**. Những gì thấy trên ảnh:

- Mảnh đang cầm nổi lên, có bóng đổ, bám theo ngón.
- Nhả gần đúng chỗ: mảnh nằm vào chỗ trong 1 đến 2 khung hình (không quá khoảng 35 ms), bóng mất,
  mảnh nằm phẳng. Không có nhún.
- Khoảng 0,10–0,15 giây sau, một quầng sáng xanh nhạt phủ cả mảnh: lên trong khoảng 80 ms, tắt
  trong khoảng 150–200 ms, kèm vài đốm lấp lánh nhỏ.
- Không có viền ô đích. Mảnh nhả chỗ khác thì nằm lại chỗ nhả. Mảnh sai nằm trên chỗ của mảnh đúng
  thì bị đẩy về khay kèm một ánh đỏ ngắn.

### 9.2 Lấy gì, không lấy gì

| Trong đoạn quay | Ở PR này | Vì sao |
|---|---|---|
| Mảnh vào chỗ gần như tức thì, bóng mất, không nhún | **Lấy** (mục 9.3) | Chỉ là hình; không luật nào bị đổi. |
| Quầng sáng và lấp lánh khi mảnh vào đúng chỗ | **Không làm — cần Paul** | MENU-1 §0.1 mục 7: "Không hiệu ứng chớp sáng khi đặt mảnh — nguyên tắc đứng (một case review nghiêm trọng liên quan rối loạn co giật ở game khác). Phản hồi đặt mảnh chỉ là tiếng Chime, hoặc rung nhẹ, hoặc không gì." SNAP-1 §0.1: "Không flash sáng, không phản hồi mới nào khác." Đây là luật đứng vì lý do an toàn, nên em không tự làm, kể cả ở dạng mờ và chậm. Muốn có thì Paul phải đổi hai chỗ đó trước. |
| Không có viền ô đích | Không lấy | PLAY-1 §2.6 bắt có viền ô đích; người dùng chọn giữ viền, đổi sang nét đứt đen mờ (mục 9.4). |
| Mảnh nằm lại chỗ nhả; mảnh sai bị đẩy về khay kèm ánh đỏ | Không lấy | Trái PLAY-1 (thả theo ô; ô sai vẫn nằm trên bàn hoặc đổi chỗ) và làm lộ đáp án. |
| Hình dán viền trắng, nền, màu, chữ | Không lấy | Là nét riêng của game đó. |

### 9.3 Lúc đặt mảnh: đã đổi gì

| Lúc | Đợt 4 (`c181057`) | Đợt 5 |
|---|---|---|
| Nhả trên một ô | Hút 140–240 ms, rồi nhún 160 ms. | Hút **33 ms + 0,3 ms mỗi dp, tối đa 120 ms**. Ở khung hình đầu tiên sau khi nhả, mảnh đã đi hơn nửa quãng (cú hút được tính như đã chạy 16 ms). Một cú thả thường gặp (lệch tâm ô vài chục dp) ngồi vào ô trong 2 đến 4 khung hình. **Bỏ nhún**: vào chỗ là nằm yên. Bóng hạ xuống cùng lúc. |
| Tiếng đặt mảnh | Lúc nhả tay; mảnh ngồi sau 0,14–0,24 giây. | Vẫn lúc nhả tay; mảnh ngồi sau 2 đến 5 khung hình, nên tiếng và hình gần như trùng nhau. Không đổi SOUND-1/SNAP-1. |
| Ô đúng và ô sai | Chuyển động y hệt nhau. | Vẫn y hệt nhau. |

Không đổi: nhấc mảnh (trượt lên 120 ms), bám ngón 1:1, trượt về chỗ cũ khi nhả hụt, khay dồn 260 ms,
mọi luật thả. Bàn cờ, tiếng, lời đọc và điểm lưu vẫn đổi ngay lúc nhả tay.

### 9.4 Viền ô đích: nét đứt, đen mờ

Trước (`c181057`): viền liền hai lớp, ngoài trắng 6, trong xanh 3 (`selectOuter`,
`selectInnerThemed`). Paul cầm bản đó trên A23 và ghi "viền xanh vẫn còn" (issue #2, `7976383082`).

Nay, ở `VintageMotionPainter` (lớp vẽ mảnh đang cầm):

- Nét đứt màu **đen mờ** (đen 55%, `VintagePalette.targetOutline`), rộng 2, lùi 2,5 vào trong mép ô.
  Nét dài khoảng 7, hở khoảng 5, chia đều sao cho mỗi cạnh bắt đầu và kết thúc ở góc; bốn góc là nét
  gập vuông, như góc cài ảnh trong album.
- Vẫn vẽ **trên** mảnh đang cầm, vẫn cùng một kiểu cho ô đúng lẫn ô sai, ô trống lẫn ô có mảnh:
  viền chỉ nói mảnh sẽ vào ô nào, không nói đáp án.
- **Một chỗ em thêm ngoài chữ "đen mờ", cần Paul nhìn:** mỗi nét có một mép màu kem rất mảnh ở hai
  bên (kem 45%, rộng 1 mỗi bên, `VintagePalette.targetOutlineEdge`). Lý do ở mục 9.5. Bỏ mép này là
  đổi một hằng số.
- Cùng một kiểu ở chế độ sáng và tối.

### 9.5 Viền đen mờ đọc ra sao trên tranh tối và ở chế độ tối

Viền nằm trên mảnh đang cầm, nên phần lớn thời gian nền của nó là **chính bức tranh**, phần còn lại
là mặt bàn. Em dựng thử trên tranh một màu từ đen tới trắng, ở cả hai chế độ, cỡ màn A23 dọc và
ngang, rồi nhìn ảnh và đo:

- **Chỉ đen mờ, không mép kem:** trên tranh sáng và trên mặt bàn màu kem (chế độ sáng) đọc rõ (độ
  tương phản tính được khoảng 4 đến 4,6). Trên tranh tối thì **gần như mất**: khoảng 1,7 trên tranh
  tối vừa, khoảng 1,2 trên tranh gần đen như tranh vũ trụ. Ở chế độ tối, mặt bàn gần đen nên phần
  viền nằm ngoài mảnh cũng mất. PLAY-1 §4 mục 9 đòi "viền đích thấy được cả hai mode".
- **Có mép kem (bản đang đẩy):** trên nền sáng mép kem lẫn vào nền, viền đọc là nét đứt đen mờ đúng
  như đã chọn. Trên nền tối, mép kem hiện ra thành hai sợi sáng mảnh ôm lấy nét đen, nên viền vẫn
  thấy. Trên nền trung bình thấy cả hai, nét đen nổi hơn một chút.
- Test VTO-02 ghim điều này: với 9 mức xám từ đen tới trắng, ở cả hai chế độ, luôn có một bậc sáng
  tối ít nhất 3:1 ngang qua nét (cùng thước đo PLAY-1 dùng cho khay).
- Tiện thể đo được: viền trắng–xanh cũ ở `c181057` **trượt** chính phép đo này ở chế độ tối (trên
  tranh sáng, trắng và xanh nhạt lẫn vào tranh).

Giới hạn, nói thẳng: đây là tranh một màu và ảnh dựng trong test, không phải tranh thật trên máy
thật. Tranh nhiều chi tiết có thể nuốt một nét mảnh và mờ nhiều hơn tranh phẳng. Mắt Paul trên A23
mới phán được.

Nếu Paul muốn khác: chỉ đen, không mép kem → đặt `targetOutlineEdge` trong suốt (viền sẽ mất trên
tranh tối và ở chế độ tối; VTO-02 sẽ đỏ và phải sửa theo quyết định đó). Đậm hơn hay nhạt hơn → đổi
độ đục của `targetOutline`.

### 9.6 Bản soát lại `7976382448`: từng điểm, đã đối chiếu với code

| Mục | Đối chiếu | Đợt 5 |
|---|---|---|
| DND-03 khay giật khi đặt mảnh lúc cuộn sát cuối | **Đúng.** Khi khay ngắn lại, độ cuộn chỉ được kéo về trong giới hạn ở bước dựng hình sau đó, còn cú trượt dồn chỗ thì tính theo khe cũ: cả khay nhảy rồi các mảnh sau chỗ trống trượt ngược về. Test mới đỏ ở `c181057`: mảnh nhảy 92 dp (A23 ngang) và 113 dp (A23 dọc), đúng một ô. | **Đã sửa.** Độ cuộn được kéo về ngay lúc mảnh rời khay, và mỗi mảnh trượt tới khe mới **từ đúng chỗ mắt đang thấy nó**. Không gì nhảy. Test VTS-01. |
| DND-05 hai thao tác cách nhau dưới 260 ms thì mảnh nhảy nhỏ | **Đúng.** Cú trượt thứ hai bắt đầu lại từ khe cũ. Đo ở `c181057`: nhảy 22–31 dp. | **Đã sửa** bằng cùng cách: cú trượt mới tiếp từ chỗ mảnh đang ở. Test VTS-02 (mảnh thứ hai rời khay; mảnh từ bàn về khay khi khay còn đang dồn). |
| DND-04 120 ms đầu khi nhấc, hình đang đi lên còn viền tính theo tâm luật | **Đúng, và là cố ý** (mục 8.5 điểm 3): luật có hiệu lực ngay, viền nói đúng ô sẽ rơi nếu nhả ngay lúc đó. | Không đổi. Muốn mảnh có mặt trên ngón ngay khung đầu thì đặt `rise` về 0. Để Paul phán khi cầm máy. |
| DND-06 / T-04 thời lượng bị ghim cứng trong test đã khoá | **Đúng** ở VMO-01. | VMO-01 nay ghim **giới hạn**, không ghim từng số (mục 8.4). 260 ms của khay vẫn ghim vì đó là số của PLAY-1 §2.12. |
| T-02 / DND-07 không ca nào đo điểm ảnh viền; chỉ chạy chế độ sáng | **Đúng.** | Thêm `vintage_target_outline_test.dart` (VTO-01, VTO-02), đo điểm ảnh ở cả sáng và tối. Các file test vintage khác vẫn chỉ chạy chế độ sáng. |
| T-03 VMO-10 không bắt được việc bỏ RepaintBoundary | **Đúng.** | VMO-10 thêm phép kiểm: bàn, khay và lớp mảnh đang cầm mỗi cái nằm ngay dưới một RepaintBoundary riêng. |
| T-08 chưa có test mở menu khi đang cầm mảnh | **Đúng.** | Thêm VMO-21: mảnh về chỗ cũ, không đặt, không tiếng, không lưu; ngón cũ nhấc lên sau đó không làm gì. |
| DND-02 viền nét đứt đen chưa làm | Đúng lúc soát. | Đã làm (mục 9.4). |

**Không làm ở đợt này, chờ Paul hoặc James (giữ nguyên như bản soát nêu):**

- Luật panorama và 54 tranh `original_ratio` bị cắt vuông (L5, mục C1).
- Lưu số lượt gợi ý đã dùng (L4 / DND-01): cần cột `hints_used` của PR #196. *Đợt 22: đã làm, số gợi ý đi theo ván dở (mục 17.18).*
- Số đo trên A23 theo §2.14 (L6).
- Ai soát các test do chính phiên này viết và khoá (T-01).
- Lỗi 9 (chạm vào dải mũi tên) và một ca góc của lỗi 7 (B9 / B7).
- Luật khay: khay hai cột cuộn, bước mũi tên 0,7, quán tính 0,92.
- T-05, T-06, T-07 (bước đo hiệu năng của CI để `continue-on-error`; CI không build APK bật công tắc;
  cỡ A23 dọc trong harness thiếu 56 dp): nằm ở file CI và ở quyết định về harness, ngoài phạm vi
  phiên này được sửa.

### 9.7 Chỗ lệch contract của đợt 5 — cần Paul

1. **Màu và kiểu viền ô đích.** Luật hiện hành: viền hai lớp, ngoài trắng `selectOuter`, trong xanh
   `selectInnerThemed` (`#1565C0` sáng, `#64B5F6` tối; UI-1 §1 hàng 6, UI-2, "quyết định D của Paul"),
   PLAY-1 §2.6 dùng viền đó cho ô đích. Bản này vẽ nét đứt đen mờ có mép kem. Lựa chọn "Viền đen đứt
   quãng", "đen mờ nhé" là lời trong chat, chưa phải câu §0; sửa contract là việc của Paul trên
   GitHub. Viền **chọn** mảnh (chạm để chọn) và viền gợi ý không đổi.
2. **Mép kem của viền** là thứ em thêm để viền còn thấy được trên nền tối (mục 9.5). Paul nhận hay
   bỏ.
3. **Thời lượng hút 33–120 ms và bỏ nhún.** PLAY-1 §2.6 để việc ghim số tới khi nhìn trên máy; bản
   nháp FEEL-1 (PR #198) đang ghi 160–260 ms. Các số của đợt 5 theo đoạn quay, chưa ai cầm.
4. **Quầng sáng khi đặt đúng:** không làm (mục 9.2). Cần Paul quyết có đổi MENU-1 §0.1 mục 7 và
   SNAP-1 §0.1 hay không.
5. **Tiếng lúc nhả hay lúc chạm ô** (mục 8.5 điểm 1): vẫn lúc nhả; nay chênh nhau 2 đến 5 khung hình khi thả mảnh.
   *Đợt 14 (bản soát `8009676665`, DLT-06): đặt mảnh bằng hai lần chạm thì theo bản soát mất khoảng 5–8 khung ở 60 Hz,
   7–11 khung ở 90 Hz; em chưa đo lại.*

### 9.8 Test

- Tại chỗ: `flutter analyze` sạch; 372 phép thử của màn vintage đạt ở ba thứ tự chạy; cả bộ 1247
  phép thử đạt; `tool/verify_tests_lock.sh` và các cổng tĩnh của kho đạt.
- **Mới, 22 phép thử** (đều do chính phiên viết code viết và khoá, không độc lập, cần code owner
  duyệt):

  | File | Ca | Số phép thử | Kiểm gì |
  |---|---|---|---|
  | `vintage_tray_slide_test.dart` | VTS-01 | 6 | Khay cuộn tới cuối (và cách cuối một phần ô), một mảnh rời khay: khung hình ngay sau đó mọi mảnh còn lại được vẽ đúng chỗ cũ (lệch không quá 0,5), độ cuộn đã trong giới hạn, rồi mỗi khung mảnh chỉ tiến gần khe của nó, không lùi, và kết thúc trong khe. Chạm trong lúc trượt trúng mảnh ở vị trí cuối. A23 ngang và dọc. |
  | | VTS-02 | 4 | Thay đổi thứ hai khi khay còn đang trượt (mảnh thứ hai rời khay sau 96 ms; mảnh từ bàn về khay): không mảnh nào nhảy. |
  | | VTS-03 | 2 | Máy xoá hiệu ứng động: không trượt, mảnh vào khe ngay, độ cuộn hợp lệ. |
  | `vintage_target_outline_test.dart` | VTO-01 | 4 | Chụp điểm ảnh ở sáng và tối: trên mặt bàn trống viền là các nét rời (ít nhất 3 nét dài 5–9, hở 3–7), đọc được (bậc sáng tối ít nhất 3:1); ô bên dưới không có viền; nhả tay thì mảnh vào đúng ô có viền; nhả rồi thì viền mất. |
  | | VTO-02 | 4 | Viền nằm trên mảnh đang cầm, tranh 9 mức xám từ đen tới trắng, sáng và tối, A23 dọc và ngang: 8 đoạn gần bốn góc đều có bậc sáng tối ít nhất 3:1. |
  | `vintage_motion_test.dart` | VMO-21 | 2 | Mở menu bằng ngón thứ hai khi đang cầm mảnh. |

- **Sửa trong `vintage_motion_test.dart`** (file của chính PR này, 39 phép thử): VMO-01 ghim giới hạn
  thay cho từng số; các ca về cú hút theo số mới (đi hơn nửa quãng ngay khung đầu, ngồi vào ô trong
  tối đa 5 khung hình, không nhún); VMO-10 thêm phép kiểm RepaintBoundary. Không test nào có từ trước
  PR này bị sửa; không test nào bị bỏ qua hay tắt.
- **Đỏ trước, xanh sau.** Hai file mới biên dịch được với code cũ nên chạy được trên `c181057`:
  `vintage_tray_slide_test.dart` đỏ 8 trên 12 (4 ca còn lại, chạm trong lúc trượt và xoá hiệu ứng
  động, vốn đúng từ trước); `vintage_target_outline_test.dart` đỏ 4 trên 8 (viền cũ không phải nét
  đứt; viền cũ trượt phép đo 3:1 ở chế độ tối). Với code mới cả 20 xanh.
- **Cố ý làm hỏng code rồi chạy test mới**, mỗi lần trả code lại nguyên: bỏ mép kem → 6 đỏ; bỏ nét
  đen → 6 đỏ; bỏ hẳn viền → 8 đỏ; vẽ viền lệch xuống một ô → 8 đỏ; viền liền → 2 đỏ; kéo độ cuộn về
  muộn như cũ → 4 đỏ; cú trượt bắt đầu lại từ khe → 4 đỏ; bỏ trượt khay → 14 đỏ; cú hút chậm như đợt
  4 → 3 đỏ; không cho cú hút chạy trước 16 ms → 7 đỏ.

### 9.9 Chưa kiểm được

- **Máy Android thật.** Không có máy: chưa ai cầm bản này. Cảm giác đặt mảnh, viền trên tranh thật
  và số khung hình trên A23 đều chờ Paul.
- **Tiếng.** Em không nghe được tiếng trong đoạn quay và không nghe được tiếng của bản dựng.
- Đoạn quay chỉ được xem qua ảnh tĩnh cắt ra; các con số thời gian ở mục 9.1 là đếm khung hình trên
  ảnh, sai số khoảng một khung.
- Viền mới chỉ được đo trên tranh một màu và trên ảnh dựng trong test.
- Chưa build được APK bật công tắc ở đây (không có Android SDK), như các đợt trước.

## 10. Đợt 6 (23/12/2026): Skip, tên tranh màn dọc, cả bức tranh ở màn hoàn thành

Lời trong chat (lời chat, chưa phải câu §0; Paul ghi lên GitHub nếu nhận):

- "ô skip là hiện sẵn cho ai k muốn đọc truyện" (Skip hiện sẵn, không chờ kéo hết truyện).
- "Có, hiện ngay" (bấm Skip thì dòng "Time played" và ba nút hiện ngay).
- "Tên chủ đề màn dọc nè cho thấp xuống xíu, nếu dài thì xuống hàng" (kèm ảnh chụp màn dọc trên A23 thật).
- "Cả bức tranh" (màn hoàn thành hiện cả bức tranh, không phải ô vuông đã cắt).
- "Đúng cả hai" (bàn chơi chữ nhật theo tỉ lệ tranh, trần 1,50, cho nhóm tranh full): **chưa có trong lần
  đẩy này**, làm ở lần đẩy riêng sau để không giữ lại các phần trên.

### 10.1 Skip

- **Đã đúng từ trước, không sửa:** Skip hiện và bấm được 0,9 giây sau khi bảng truyện mở (P0 FS100-01),
  không phụ thuộc việc cuộn truyện. Đã kiểm lại ở cỡ A23 trong test, dọc và ngang: lúc Skip hiện, truyện vẫn ở đầu.
- **Đổi:** bấm Skip thì ngay khung hình kế tiếp đã có dòng "Time played" và ba nút, nguyên vẹn, truyện
  nhảy tới cuối (trước: trượt lên trong 380 ms).
- **Giữ một chỗ an toàn:** sau khi lộ ra, nút "Play again" nằm đúng chỗ Skip vừa bấm (FS100-02 kiểm ở màn ngang có thanh; các cỡ khác chưa có test, chưa chạy trên máy), nên chạm hai lần nhanh sẽ chơi lại mất tranh vừa xong. Ba nút hiện ngay nhưng chỉ nhận
  chạm 1,2 giây sau lúc bấm Skip, đúng bằng lúc chúng bắt đầu nhận chạm ở bản trước (380 ms trượt +
  800 ms). Máy xoá hiệu ứng động: 0,8 giây như trước. Số nằm ở `VintageStoryPanel.skipFootDelay`.
- *Đợt 10:* bỏ 1,2 giây; ba nút nhận chạm ngay, trừ chỗ Skip vừa nằm (mục 14.3). *Đợt 11:* bỏ luôn 0,9 giây: Skip
  có ngay khi khung truyện hiện (mục 15.2). Hai gạch đầu dòng trên chỉ còn là lịch sử.

### 10.2 Tên tranh màn dọc

- Hạ 8 dp, lấy từ khoảng trống quanh bàn; máy chật không còn khoảng trống thì không hạ.
- Tên dài **xuống hàng** thay vì cắt bằng "…": cỡ 21, không vừa thì 19, rồi 17. Khối tên nở xuống dưới,
  chỉ lấy phần trống phía trên bàn; **bàn vuông không bao giờ nhỏ đi** và luôn cách khối tên ít nhất 12 dp.
  *Sửa ở đợt 10 (bản soát `7985895324`, R6-NAME-08):* câu cũ "bàn không bao giờ nhỏ đi" chỉ đúng với bàn vuông.
  Bàn cao của tranh dọc (từ đợt 7) thì thấp đi khi tên dài, và tranh ở màn hoàn thành nhỏ đi khi tên dài; bản soát
  tính khoảng 20% với tên dài nhất ở cỡ A23 (tính bằng hàm bố cục, chưa chạy trên máy; em chưa tự tính). Nhận như vậy hay giới hạn số dòng tên là việc Paul quyết.
  Dòng đầu nằm ngang tâm nút menu.
- Cỡ A23 thật theo ảnh (384 × 856 dp; thanh trên 27 và thanh dưới 48 là ước lượng, mục 3 dòng A7): mọi tên trong `content/manifest.json`
  hiện đủ, không cắt. Ví dụ tên Pantheon 2 dòng cỡ 21; tên dài nhất (145 ký tự) 5 dòng cỡ 17.
- Máy chật (cỡ A23 dọc của harness 384 × 729, và 360 × 640): không có khoảng trống, tên một dòng với cỡ
  nhỏ hơn; tên rất dài vẫn cắt "…" để không đè lên bàn.
- Đo bằng phông Fraunces thật nạp trong test; trên máy thật phông có thể xuống dòng khác đi một chút.

### 10.3 Hai mảnh ở hàng dưới cùng trong ảnh

Không phải lỗi. Bộ đếm chỉ đếm mảnh nằm đúng ô của nó. Mảnh bên trái có tai lồi ở cạnh trái nên không phải
mảnh mép trái: nó nằm sai ô và tai lồi ra ngoài mép bàn. Mảnh bên phải mang phần trời và mái nhà (phần
trên của tranh) nên cũng sai ô. PLAY-1 để mảnh đặt sai nằm lại trên bàn. Nếu muốn mảnh sai không lấn ra
mép bàn thì cần một luật mới.

### 10.4 Cả bức tranh ở màn hoàn thành

- Trước: màn hoàn thành giữ ô vuông đã cắt, như mock của James.
- Nay: khi bàn vừa dừng (550 ms sau mảnh cuối) tới 1150 ms, đường ghép mờ đi, ô vuông mở ra thành cả bức
  tranh đúng tỉ lệ (vừa trong khung, không cắt), khung giấy đổi theo hình tranh. Máy xoá hiệu ứng động:
  hiện ngay. Bấm "Play again": bàn về ô vuông.
- Khớp CROP-1 §1 (màn hoàn thành hiện toàn tranh); khác mock của James (mock vẽ ô vuông).
- Lúc chơi không đổi: bàn vẫn là ô vuông cho tới lần đẩy bàn chữ nhật.

### 10.5 Thanh trên màn dọc

Bản này giữ đúng mock chốt của James: tên tranh ở giữa, nút menu ở góc phải (Restart nằm trong menu),
không có nút lùi riêng. Lời "Nút lùi và restart thôi" trong chat là cho thanh trên của PR #208, nên hai
bản đang khác nhau. Em không đổi thiết kế đã chốt; Paul và James quyết có thống nhất hay không.

*Đợt 9 và 10 (ghi ở đợt 11, R9-DOC-03):* đoạn trên chỉ còn là lịch sử. Thanh trên nay là nút lùi và nút Restart, và
Restart mở hộp có câu hỏi (mục 13, mục 14.1), giống PR #208.

### 10.6 Chỗ lệch contract của đợt 6 — cần Paul

1. **P0 FS100-02** ghi "trượt 380 ms" khi bấm Skip; nay hiện ngay theo lời chat. Ba nút nhận chạm sau
   1,2 giây (em chọn để tránh chạm hai lần thành chơi lại). *Đợt 10:* không còn chờ 1,2 giây (mục 14.3).
2. **Tên màn dọc** xuống hàng và hạ 8 dp; bản chốt vẽ một dòng. Số 8 dp và thứ tự cỡ 21 → 19 → 17 là em
   chọn.
3. **Màn hoàn thành hiện cả bức tranh:** khớp CROP-1 §1, khác mock; thời điểm 550–1150 ms là em chọn.
4. **Màu mới `VintagePalette.layerFade`** (đen đặc, chỉ dùng độ trong của lớp để làm mờ đường ghép), đặt
   trong `lib/theme/` theo luật không dùng màu thô dưới `lib/features/`.
5. **Thanh trên** khác PR #208 (mục 10.5).

### 10.7 Test

- Tại chỗ: `flutter analyze` sạch; 385 phép thử của màn vintage đạt ở ba thứ tự chạy; cả bộ 1260 phép
  thử đạt; `tool/verify_tests_lock.sh` và các cổng tĩnh của kho đạt.
- **Mới, 13 phép thử** (đều do chính phiên viết code viết và khoá, không độc lập, cần code owner duyệt):

  | File | Ca | Số phép thử | Kiểm gì |
  |---|---|---|---|
  | `vintage_portrait_name_test.dart` | VPN-01 | 1 | Cỡ A23 thật: tên Pantheon 2 dòng cỡ 21, không cắt, nở xuống dưới, dòng đầu ngang tâm nút menu, bàn bằng cỡ khi tên ngắn, không đè menu hay bàn. |
  | | VPN-02 | 1 | Mọi tên trong manifest trên cỡ A23 thật: không tên nào bị cắt, không đè, bàn không đổi cỡ. |
  | | VPN-03 | 1 | Chữ phóng to 1,35 và 2 lần: tên không cắt, bàn không đổi cỡ. |
  | | VPN-04 | 1 | Máy chật 384 × 729: khung tên và bàn như khi tên ngắn, cỡ chữ nhỏ lại (17 tới dưới 21), không đè; tên dài nhất bị cắt. *Đợt 11:* đổi: ở cỡ 17 vẫn thiếu chỗ thì bàn nhường, tối đa 10%; chỉ tên cần hơn thế mới bị cắt (mục 15.3). |
  | `vintage_whole_painting_test.dart` | VWP-01 | 4 | Đo điểm ảnh, A23 dọc và ngang: tranh ngang 4:3 hiện đủ bốn góc, không có đường ghép tối, khung giấy theo hình tranh; tranh dọc 1:2 hiện đủ bốn dải từ trên xuống dưới. |
  | | VWP-02 | 3 | Chưa mở trước khi bàn dừng, mở xong trong hơn một giây; máy xoá hiệu ứng động hiện ngay; "Play again" đưa bàn về ô vuông. |
  | `vintage_finish_test.dart` | FS100-02 | +2 | Khung hình ngay sau khi bấm Skip đã có dòng thời gian và ba nút nguyên vẹn (hai cỡ máy); ba nút chỉ nhận chạm sau 1,2 giây. *Đợt 10:* bỏ chờ 1,2 giây. |

- **Sửa** (file của chính PR này): `vintage_finish_test.dart` (FS100-02 theo lời chat; ca chạm hai lần);
  `vintage_bugfix_test.dart` (VBUG-05 chờ `skipFootDelay`); `vintage_layout_test.dart` (số ghim VLS-01
  390 × 844 theo tên hạ 8 dp). Không test nào có từ trước PR này bị sửa; không test nào bị bỏ qua hay tắt.
- **Đỏ trước, xanh sau.** `vintage_portrait_name_test.dart` chạy được trên `db26202`: đỏ cả 4 (tên một dòng
  bị cắt, chưa hạ). `vintage_whole_painting_test.dart` và các ca mới của FS100-02 không biên dịch được với
  code cũ (dùng tên mới), nên được kiểm bằng cách làm hỏng code dưới đây.
- **Cố ý làm hỏng code rồi chạy test**, mỗi lần trả code lại nguyên: bàn không mở ra → 7 đỏ; chỉ vẽ phần
  cắt, không vẽ cả tranh → 2 đỏ; khung giấy giữ vuông → 2 đỏ; tên một dòng cắt "…" như cũ → 3 đỏ; không
  hạ tên → 2 đỏ; tên dài lấn chỗ của bàn → 2 đỏ; tên không nhỏ lại → 2 đỏ; Skip trượt lại như cũ → 2 đỏ;
  `skipFootDelay` 800 ms → 2 đỏ; ba nút nhận chạm ngay → 5 đỏ. Một lần hỏng không làm test đỏ: bỏ bước
  ngừng vẽ đường ghép khi chúng đã mờ hẳn. Khi đó đường ghép vẫn được vẽ nhưng trong suốt hoàn toàn, nên
  điểm ảnh giống hệt; chỉ tốn thêm việc vẽ.

### 10.8 Chưa kiểm được

- **Máy Android thật.** Chưa ai cầm bản này; ảnh A23 anh gửi là bản trước.
- Tên tranh trên máy thật có thể xuống dòng khác chút ít so với khi đo trong test.
- Lúc mở ra cả bức tranh chỉ xem qua ảnh dựng trong test, chưa xem trên máy.
- Chưa build được APK bật công tắc ở đây (không có Android SDK), như các đợt trước.

## 11. Đợt 7 (23/12/2026): bàn chơi theo tỉ lệ tranh cho nhóm tranh full

Lời trong chat: "Đúng cả hai" (thay cho "bàn chơi giữ nguyên" trước đó). Đây là lời chat, chưa phải câu §0;
Paul ghi lên GitHub nếu nhận. Bên build ghi cùng quyết này ở issue #2 (comment `7982885018`, lời của bên
build, em đã đọc để đối chiếu): trần tỉ lệ 1,50 cho nhóm tranh full, cắt nhẹ các tranh dài hơn ở khâu sản
xuất nội dung, trong game bàn theo tỉ lệ tranh và không cắt thêm.

### 11.1 Đã đổi gì

- **Tranh `focal_crop` (71 tranh):** không đổi gì, vẫn bàn vuông như mock. Có test ghim rằng bố cục bàn
  vuông giống hệt trước trên mọi cỡ máy và mọi cỡ lưới.
- **Tranh full (không có `jigsaw_framing`, 54 tranh, trừ 4 tranh panorama đang được thay):** bàn là hình
  chữ nhật đúng tỉ lệ tranh, dài nhất 1,5 lần theo cả hai chiều. Tranh trong giới hạn đó hiện đủ cả bức,
  không cắt, không kéo giãn.
- **Tranh dài hơn 1,5** (chỉ còn vài tranh, bên nội dung sẽ cắt ở khâu sản xuất): cho tới khi được cắt,
  bàn dừng ở 1,5 và tranh được cắt cho vừa tại điểm focal (hoặc giữa tranh), không bao giờ kéo giãn.
  **Em không sửa ảnh hay manifest.**
- **Chỗ đặt bàn:**
  - Màn dọc: tranh ngang rộng bằng bàn vuông và thấp hơn; tranh dọc cao hơn bàn vuông, chỉ lấy phần trống
    tên tranh để lại, luôn cách tên ít nhất 12 dp và không chạm hàng nút hay khay.
  - Màn ngang: tranh ngang được rộng hơn bàn vuông, lấy bớt cột tên nhưng cột không hẹp hơn mức tối thiểu
    đang có; tranh dọc cao bằng bàn vuông, cột tên rộng ra. Khay và ba nút không dời chỗ. *Đợt 20: mức tối thiểu của cột tên
    nay là 100 (trước 128); bàn không vuông dùng cùng bậc 96 và 62 với bàn vuông, và tranh dọc lấy hết chiều cao trống, không còn
    cao bằng bàn vuông (`8080860426` điểm 1 và 7; H-01; mục 17.16).*
- **Mảnh hình chữ nhật** (*đợt 10 đổi: tai nay theo căn(rộng × cao) của ô, đúng PLAY-1 §2.5, mục 14.3; câu dưới đây
  là cách của đợt 7*): tai và lõm giữ kích thước theo cạnh ngắn của ô (nên vẫn tròn, không bị kéo dài),
  nằm giữa mỗi cạnh. Ô vuông thì hình mảnh giống hệt màn chơi hiện tại. Khay thu mảnh theo cạnh dài để mảnh
  vừa khe; viền ô đích nét đứt chạy theo ô chữ nhật; chạm, kéo thả, chọn rồi chạm, và lớp đọc màn hình đều
  dùng ô chữ nhật.
- **Màn hoàn thành:** bức tranh giữ hình chữ nhật của bàn, to nhất có thể cạnh khung truyện. Với tranh full
  trong giới hạn 1,5, bàn đã là cả bức nên lúc mở ra chỉ có đường ghép mờ đi.
- **Thứ tự màu trong khay** đo đúng phần tranh bàn hiện (cả bức với tranh full).
- **Lúc mở tranh:** với tranh full, bàn chỉ hiện khi đã biết hình của tranh (ảnh đã nạp xong), để bàn không
  nhảy từ vuông sang chữ nhật. Ảnh không nạp được thì chơi trên bàn vuông như trước.

### 11.2 Chỗ lệch contract của đợt 7 — cần Paul

1. **Bàn chữ nhật cho nhóm full:** mock của James vẽ bàn vuông cho mọi tranh, và các bản trước của PR này
   cắt vuông theo focal cho cả 54 tranh. CROP-1 §2.2 cho tranh full lấy cả ảnh làm nguồn (màn chơi hiện tại
   kéo ảnh đó vào bàn vuông). Lời chat "Đúng cả hai" và comment `7982885018` của bên build thay chỗ này;
   bên build ghi là erratum CROP-1 §2.4 sẽ theo quyết này. Contract chưa đổi.
2. **Tranh dài hơn 1,5 khi chưa được cắt:** game cắt tạm tại điểm focal cho vừa 1,5. Đây là em chọn để không
   kéo giãn; khi bên nội dung cắt xong thì không còn tranh nào vào trường hợp này.
3. **Hình tai mảnh trên ô chữ nhật:** S3-08 §4 ghim kích thước tai theo cạnh ô và chỉ nói tới ô vuông. Em
   lấy cạnh ngắn cho cả bốn cạnh. Paul nhận hay chọn cách khác. *Đợt 10:* bản soát `7985895324` (R7-TAI-01)
   chỉ ra PLAY-1 §2.5 đã ghim `u = sqrt(rộng × cao ô)`; theo câu trả lời ghi nhận `7992793330`, tai nay theo đúng công thức đó (mục 14.3).
4. **Bàn ẩn tới khi ảnh nạp xong** (chỉ với tranh full). Thường chỉ vài khung hình; chưa đo trên máy thật.
   *Đợt 10:* lúc chờ, khay, mũi tên, Hint, Preview cũng không nhận chạm và không ghi lưu, theo PLAY-1 §2.2 (mục 14.3).
5. **`testAsset` trong bộ kiểm** được ghi là `focal_crop` để các test cũ tiếp tục kiểm bàn vuông; bàn chữ
   nhật có test riêng trên `fullAsset`.
6. *Thêm ở đợt 10 (bản soát `7985895324`, R7-DOC-07):* đợt 7 còn chạm ba điều contract mà danh sách trên chưa kể:
   **PLAY-1 §2.2** (tỉ lệ ảnh và trạng thái chờ trước khi giải mã ảnh; từ đợt 10 làm theo, mục 14.3), **PLAY-1 §2.5**
   (tai mảnh trên ô chữ nhật; từ đợt 10 làm theo, mục 14.3) và **PLAY-1 §2.9** cùng **CROP-1 §2.6** (giá trị
   `original_ratio` trong manifest đi cùng PR có runtime vẽ được nó). PR này không đổi manifest: 54 tranh vẫn là `full`
   (không có `jigsaw_framing`), và màn vintage coi `full` là "chơi theo tỉ lệ thật". Khi đổi manifest sang
   `original_ratio` theo §2.9 thì màn vintage cần nhận cả giá trị đó; việc này để Paul xếp thứ tự.

### 11.3 Test

- Tại chỗ: `flutter analyze` sạch; các phép thử của màn vintage đạt ở ba thứ tự chạy; cả bộ đạt (số ở mô tả
  PR); `tool/verify_tests_lock.sh` và các cổng tĩnh của kho đạt.
- **Mới: `vintage_rect_board_test.dart`, 30 phép thử** (do chính phiên viết code viết và khoá, không độc lập,
  cần code owner duyệt):

  | Ca | Kiểm gì |
  |---|---|
  | VRB-01 | Hình của bàn cho từng loại tranh; phần tranh được hiện; bố cục bàn vuông giống hệt trước trên 7 cỡ máy và lưới 3, 4, 6; bàn chữ nhật 6 tỉ lệ × 7 cỡ máy × 2 lưới không chạm tên, menu, ba nút, khay, không nhỏ hơn bàn vuông theo cạnh dài, khay và nút không dời; tranh dọc nhường chỗ cho tên dài; màn hoàn thành giữ tỉ lệ; hình mảnh chữ nhật (tai theo cạnh ngắn, nằm giữa cạnh, ô vuông giống hệt hình cũ). *Đợt 10:* tai theo `u` = căn(rộng × cao). |
  | VRB-02 | Đo điểm ảnh trên A23 dọc, ngang và cỡ A23 thật: tranh ngang và dọc hiện đủ hai mép mà cắt vuông sẽ bỏ; tranh 3:1 cắt về 1,5 tại giữa, không kéo giãn; tranh `focal_crop` vẫn vuông; hình trong mảnh không bị kéo dọc. |
  | VRB-03 | Thả mảnh gần mép dài của ô chữ nhật vẫn vào đúng ô; chọn rồi chạm đặt đúng ô; chạm gần mép dài chọn đúng mảnh (ô rộng và ô cao); ô của lớp đọc màn hình là ô chữ nhật; viền ô đích chạy theo ô chữ nhật (đo điểm ảnh ở góc). |
  | VRB-04 | Màn hoàn thành của tranh full: cả bức, giữ tỉ lệ, đủ hai mép (đo điểm ảnh), dọc và ngang. |
  | VRB-05 | Bàn tranh full ẩn tới khi ảnh nạp xong rồi hiện đúng tỉ lệ; ảnh lỗi thì bàn vuông và hiện; tranh `focal_crop` hiện ngay. |
  | VRB-06 | Thứ tự màu của tranh full đo cả bức, của `focal_crop` đo phần vuông. |

- **Sửa `vintage_test_harness.dart`** (file của chính PR này): `testAsset` ghi `focal_crop`, thêm `fullAsset`,
  hai hàm `cellCentre` và `cellRect` dùng chiều rộng và chiều cao ô (ô vuông thì như cũ). Không test nào có
  từ trước PR này bị sửa; không test nào bị bỏ qua hay tắt. 385 phép thử cũ của màn vintage vẫn đạt.
- **Cố ý làm hỏng code rồi chạy test**, mỗi lần trả code lại nguyên: bàn luôn vuông ở màn dọc → 10 đỏ, ở màn
  ngang → 4 đỏ; tranh dọc lấn chỗ tên → 2 đỏ; màn hoàn thành vuông → 2 đỏ; cắt tranh về vuông → 7 đỏ; hình
  trong mảnh kéo dọc → 4 đỏ; viền ô đích vuông → 1 đỏ; tính hàng hay cột của ô theo cạnh kia (ở chỗ nhấc mảnh,
  chỗ chọn rồi chạm) → 1 đến 2 đỏ mỗi chỗ; ô của lớp đọc màn hình vuông → 1 đỏ; bàn hiện trước khi biết
  hình → 1 đỏ; ảnh lỗi làm bàn ẩn mãi → 1 đỏ; thứ tự màu bỏ qua loại tranh → 1 đỏ; tai theo cạnh dài → 1 đỏ;
  tai lệch khỏi giữa cạnh → 1 đỏ; ô chữ nhật vẽ bằng hình ô vuông kéo giãn → 4 đỏ. Hai lần hỏng không làm test
  đỏ vì điểm ảnh giống hệt: đổi cạnh trên của vùng hình cho mảnh hàng đầu (luôn bằng 0), và lấy sâu tai theo
  cạnh dài trong phần nguồn (chỉ vẽ thêm phần bị cắt bỏ bởi hình mảnh).
- Các test mới gọi tên hàm mới nên không chạy được trên `bf77d15`; được kiểm bằng cách làm hỏng code ở trên.

### 11.4 Chưa kiểm được

- **Máy Android thật.** Chưa ai cầm bàn chữ nhật; bàn ẩn lúc mở tranh chưa đo thời gian trên máy.
- Mới xem bằng ảnh dựng trong test với tranh màu khối; chưa xem với 54 tranh thật trong game.
- Chưa build được APK bật công tắc ở đây, như các đợt trước.

## 12. Đợt 8 (23/12/2026): chạm vào khay đang trôi; số gợi ý đã dùng

Lời trong chat: "Sửa cả hai", trả lời câu hỏi có sửa cả hai lỗi bản soát `db26202` nêu không (issue #2,
comment `7983370755`, điểm 1 và 2). Lời chat, chưa phải câu §0.

### 12.1 Khay đang trôi: đã sửa

Quyết của Paul, bên soát ghi ở issue #2, comment `7977156314` (phương án 4a, truyền qua chat, chưa phải §0):
khay đang trôi theo quán tính thì chạm vào dải mũi tên, hay vào mảnh nằm dưới dải, chỉ làm khay dừng; khay
đứng yên thì dải mũi tên thắng.

- **Trước:** khay đang trôi sau một cú vuốt, chạm vào dải mũi tên vẫn bấm mũi tên; kéo từ dải vẫn nhấc mảnh
  nằm dưới.
- **Nay:** khi khay đang trôi sau cú vuốt, mọi cú chạm vào khay, dải mũi tên hai đầu khay ngang và hai nút
  mũi tên cạnh khay dọc đều chỉ làm khay dừng: không bấm mũi tên, không chọn, không nhấc mảnh. Ngón đó vẫn
  cuộn tiếp được. Khay đứng yên: như trước (dải mũi tên thắng, kéo từ dải thì nhấc mảnh dưới).
- **Lúc đầu giữ như trước, đã đổi ở đợt 10:** sau một lần bấm mũi tên khay chạy 260 ms. Đợt 8 để cú bấm tiếp trong
  lúc đó bước tiếp; từ đợt 10 (bản soát `47fc92f` câu 3, ghi nhận `7992793330`) 260 ms đó cũng tính là đang trôi,
  nên cú bấm chỉ làm khay dừng (VBUG-07).
- **Sửa thêm, cùng chỗ:** cú vuốt trước đây chỉ dừng hẳn sau nhiều giây (khoảng 7 giây với cú vuốt trong test),
  khi đã chậm tới mức mắt không thấy. Suốt lúc đó khay trông như đứng yên mà vẫn "đang trôi", nên cú chạm vào mảnh chỉ làm khay dừng (lỗi
  có ở bản trước, test VTF-03 đỏ trên `47fc92f`). Nay cú vuốt dừng khi chậm hơn 10 dp mỗi giây (khoảng một
  phần sáu điểm ảnh mỗi khung hình), thường trong khoảng 3 giây. Số nằm ở `VintageFeel.flingRestSpeed`.

### 12.2 Số gợi ý đã dùng: chưa làm, cần một lựa chọn

Quyết của Paul, bên soát ghi ở issue #2, comment `7976731465` (chưa phải §0): mỗi ván đúng 3 gợi ý, Continue
không cấp thêm, `hints_used` lưu cùng ván, và chỉ **một** lần đổi schema, phối hợp với PR #196.

Em đã đọc PR #192 và PR #196 (chỉ đọc, không đẩy gì lên đó):

- PR #192 (nháp, nhánh `test/play1-geometry`, gộp vào `main`) thêm trường `hintsUsed` vào `InProgressSave`,
  hằng `kHintsPerGame = 3`, sửa các test khoá của bảng ván dở và schema (`test/data/app_database_test.dart`,
  `test/data/in_progress_dao_test.dart`), thêm `test/data/play1_hints_used_test.dart`.
- PR #196 (nháp, nhánh `feat/play-1`, gộp vào nhánh của #192) thêm cột `hints_used` (mặc định 0), nâng schema
  lên 3 với một bước nâng cấp chỉ thêm cột, và cho DAO đọc, ghi cột đó (giá trị ngoài 0..3 được kẹp lại).

Trên `main` hiện có test khoá `UNIT-DB-15 schemaVersion is 2`. Muốn lưu `hints_used` trong PR #205 thì phải đổi
schema và sửa test khoá đó, là test có từ trước PR này; em không sửa test có từ trước. Làm khác cách #196 (ví dụ
lưu vào chỗ khác) thì thành hai cách lưu, trái quyết "một thay đổi schema duy nhất".

Hai cách, cần Paul chọn:

1. **Một PR nền nhỏ từ `main`** chỉ gồm phần lưu số gợi ý của #192 và #196 (trường, cột, nâng schema lên 3, DAO,
   các test đi kèm). Nếu Paul duyệt thì PR đó gộp trước; #196 và #205 cùng dựa vào đó. Sau đó em nối màn vintage: đọc số đã
   dùng khi Continue, ghi ở mỗi lần lưu.
2. **Chờ #192 và #196 vào `main`**, rồi em nối màn vintage. Không thêm PR, nhưng #205 chờ cả các phần còn dở của
   #196.

Ván lưu trước khi đổi: theo thiết kế của #196, cột mới mặc định 0, nên một ván đang dở từ trước đọc ra là chưa dùng
gợi ý nào và có lại 3 gợi ý một lần; từ đó số đã dùng được giữ.

Đi cùng việc này: hai ca VGR-07 và FS100-06 ghim rằng bấm Gợi ý không tạo bản lưu nào, ngược PLAY-1 §2.12. Bản soát
hỏi Paul có sửa hai ca đó cùng lúc không (câu hỏi 3). *Sửa đợt 14 (bản soát `8009676665`, R9-DOC-02): bản trước ghi
chỗ vướng là "Play again" có lại 3 gợi ý; chỗ vướng thật là hai ca đòi không có bản lưu nào sau khi bấm Gợi ý.*

**Đã chọn (23/12, lời chat, chưa phải §0):** người dùng trả lời "Chờ PR 192 và 196", tức cách 2. Tài khoản dùng
chung nên tin nhắn không cho biết ai gõ. Vì vậy PR #205 không đổi schema, không sửa test khoá có từ trước và không
mở PR thêm. Việc nối lưu số gợi ý vào màn vintage làm sau khi #192 và #196 đã vào `main`. *Đợt 22: quyết mới trong chat
(26/12, ghi nhận `8086893429`, chưa phải §0) thay lựa chọn này: lưu ngay trong #205, vẫn không đổi schema (mục 17.18).*

### 12.3 Test

- **Mới: `vintage_tray_fling_test.dart`, 20 phép thử** (do chính phiên viết code viết và khoá, không độc lập,
  cần code owner duyệt): VTF-01 (khay ngang, ba cỡ máy: chạm mảnh dưới dải dưới, chạm dải trên, kéo từ mảnh dưới
  dải khi khay đang trôi đều chỉ dừng khay; khay đứng yên thì dải thắng), VTF-02 (khay dọc, hai cỡ máy: hai nút
  mũi tên khi khay đang trôi chỉ dừng khay; khi cú vuốt đã dừng thì nút bước như cũ), VTF-03 (cú vuốt dừng hẳn
  trong 4 giây, rồi chạm mảnh thì chọn được).
- **Đỏ trước, xanh sau:** chạy trên `47fc92f` đỏ 16 trên 20 (4 ca xanh sẵn là ca khay ngang đứng yên và một ca
  VTF-03, vì khay ngang chạm cuối thì dừng ngay). Với code mới cả 20 xanh. Không test nào có từ trước PR này bị
  sửa; không test nào bị bỏ qua hay tắt.
- **Cố ý làm hỏng code rồi chạy test** (VTF cùng VBUG-07/09), mỗi lần trả code lại nguyên: không phân biệt cú
  vuốt với lần bấm mũi tên → 13 đỏ; bỏ hai nút mũi tên cạnh khay dọc ra khỏi luật → 4 đỏ; vẫn bấm mũi tên sau cú
  chạm chỉ dừng khay → 13 đỏ; cú vuốt dừng chậm như trước → 3 đỏ; bỏ chốt chặn ở nút mũi tên cạnh khay → 4 đỏ;
  coi lần bấm mũi tên là cú vuốt → 2 đỏ.
- Tại chỗ: `flutter analyze` sạch; 435 phép thử của màn vintage đạt ở ba thứ tự chạy; cả bộ 1310 phép thử đạt;
  `tool/verify_tests_lock.sh` và các cổng tĩnh của kho đạt.

### 12.4 Chưa kiểm được

- Máy thật: cảm giác dừng của cú vuốt (10 dp mỗi giây) chưa ai cầm trên A23.
- Số gợi ý đã dùng: chưa làm; đã chọn chờ #192 và #196 (mục 12.2). *Đợt 22: đã làm, số gợi ý đi theo ván dở (mục 17.18).*

## 13. Đợt 9 (23/12/2026): thanh trên mới, nút lùi và Restart

*Đợt 10 thay bảng hai dòng của mục này bằng một hộp (mục 14.1). Mục 13 giữ lại để thấy đường đi; phần về nút
lùi, hai nút ở thanh trên và trình đọc màn hình vẫn đúng.*

**Nguồn, lời chat, chưa phải §0:** trong chat của phòng Game design người dùng chọn "cách 1" cho thanh trên
(issue #2, comment `7985388092`): thanh trên chỉ có nút lùi và icon Restart; chạm Restart mở một bảng nhỏ có
"Chơi lại" và "Cài đặt"; Sound nằm trong "Cài đặt". Trong chat điều phối người dùng bảo "Dựng luôn", rồi trả lời
"Bỏ đi" cho câu hỏi có bỏ dòng "Về chủ đề" khỏi bảng không (issue #2, `7985480153`). Tài khoản dùng chung nên tin
nhắn không cho biết ai gõ. Chữ trên màn giữ tiếng Anh như phần còn lại của game: "Play again", "Settings".

### 13.1 Đã làm

| Dọc, đang chơi | Dọc, bảng Restart mở |
|---|---|
| ![](VINTAGE-PLAY/thanh-tren-doc.jpg) | ![](VINTAGE-PLAY/thanh-tren-doc-bang.jpg) |

| Ngang, đang chơi | Ngang, bảng Restart mở |
|---|---|
| ![](VINTAGE-PLAY/thanh-tren-ngang.jpg) | ![](VINTAGE-PLAY/thanh-tren-ngang-bang.jpg) |

Ảnh chụp từ test ở cỡ A23 (384×729 và 784,7×359,8), nền sáng, tranh Niagara lưới 4×4; không phải ảnh máy thật.

- **Hai nút thay nút menu.** Dọc: nút lùi ở góc trái trên, Restart ở góc phải trên (chỗ nút menu cũ), cùng cỡ
  nút menu cũ (vẽ 40, vùng chạm 48); tên tranh vẫn ở giữa, cách mỗi bên 44 như trước, nên bố cục dọc không đổi
  thêm gì. Ngang: nút lùi ở góc trái trên (48, chỗ nút menu cũ), Restart ngay dưới, cách 8. Khối tên tranh bắt
  đầu dưới Restart 12, tức thấp hơn trước 56. Lý do xếp chồng: trên máy ngang nhỏ cột tên chỉ còn 96 hoặc 62, và ở
  100% bức tranh chỉ chừa 60 bên trái; hai nút cạnh nhau không vừa. Bàn, khay, Preview, huy hiệu, Hint không dời.
- **Hình vẽ:** nút lùi là mũi tên trỏ trái, Restart là vòng tròn quay theo chiều kim đồng hồ, đầu mũi tên ở trên,
  hở ở góc phải trên. Nét 2 như các hình khác, mỗi hình có một chấm đồng ở đuôi như hai chấm đồng của nút menu cũ.
  Không thêm file ảnh nào vào game; hình vẽ bằng code như các icon khác.
- **Nút lùi** làm đúng việc của dòng "Back to themes" cũ: về màn đầu (nếu shell có cách riêng thì dùng cách đó),
  và ván được lưu khi rời màn như trước. Nút lùi của máy vẫn như cũ: bảng đang mở thì đóng bảng, không thì rời ván
  (ván được lưu).
- **Restart chỉ mở bảng**, nên chạm nhầm không mất gì. Bảng nằm ngay dưới Restart (dọc canh phải theo nút, ngang
  canh trái), có hai dòng: "Play again" và "Settings". Không có "Back to themes" và không có dòng "Sound" riêng.
  - "Play again" trong ván chưa xong hỏi lại "Start this puzzle again?" với "Restart" và "Keep playing", đúng lời
    của menu cũ; chỉ "Restart" mới xoá ván. Ván đã xong (100%) thì chơi lại ngay, như nút "Play again" ở khung
    truyện, vì không còn gì để mất.
  - "Settings" đóng bảng và mở đúng tờ Sound hiện có của game (nhạc, hiệu ứng, rung). Shell không nối tờ Sound
    thì bảng chỉ có "Play again".
  - Bảng mở thì đồng hồ dừng như khi mở menu cũ. Chạm ra ngoài bảng, chạm lại Restart hay bấm nút lùi của máy đều
    đóng bảng; chạm vào chỗ nút lùi trên màn khi bảng đang mở cũng chỉ đóng bảng.
- **Trình đọc màn hình:** hai nút tên "Back" và "Restart", mỗi nút đúng một nút bấm, "Back" đọc trước. Khi bảng
  mở, mọi thứ bên dưới, kể cả nút lùi trên màn, bị che như dưới hộp thoại; nút đóng bảng tên "Close".

### 13.2 Chỗ lệch cho Paul

1. **PLAY-1 §2.20(A)** để Sound là action trên AppBar ở mọi bề mặt; ở đây Sound nằm trong Restart → Settings.
   Cần Paul đăng §0 trên GitHub và một erratum PLAY-1 §2.20 cho thanh trên trước khi gộp (bên soát ghi ở
   `7985388092`).
2. **MENU-1** ghi không có menu Pause/Restart/Quit trong ván (dòng F2 ở bảng mục 3). Bảng Restart là một menu
   nhỏ trong ván; menu cũ của PR này cũng vậy.
3. **Bản vẽ chốt của James** có một nút menu (ngang góc trái, dọc góc phải). Nay là hai nút; vị trí và cỡ do em
   chọn theo bố cục sẵn có, chưa ai vẽ lại.
4. **"Settings" mới chỉ mở tờ Sound.** Trang Settings ở màn chính còn "Keep screen on", "Restore Purchases",
   "Support", "About"; em không đưa những mục đó vào trong ván. Paul quyết có cần thêm gì vào "Settings" trong ván.
5. **Hỏi lại trước khi xoá ván.** Lời chọn "cách 1" không nhắc câu hỏi lại; em giữ câu hỏi của menu cũ cho ván
   chưa xong để không mất ván vì chạm nhầm. Paul bỏ nó thì "Play again" sẽ xoá ván ngay.
6. **Khối tên màn ngang thấp xuống 56** để chừa chỗ cho Restart dưới nút lùi.

### 13.3 Test

- **Mới: `vintage_top_bar_test.dart`, 27 phép thử** (do chính phiên viết code viết và khoá, không độc lập, cần
  code owner duyệt): VTB-01 (10 cỡ máy, cả dọc lẫn ngang, cả máy ngang nhỏ 640×360 và 568×320: hai nút đúng chỗ,
  đúng cỡ, vùng chạm ít nhất 48, nằm trong vùng an toàn, không chạm tên, bàn, khay, Preview, huy hiệu, Hint; ở
  100% vẫn đứng yên chỗ cũ, không chạm tranh và khung truyện; không còn nút menu), VTB-02 (nút lùi rời ván một
  lần, ván được lưu như lúc rời, không xoá gì; không nối gì thì về màn đầu, qua các màn ở giữa), VTB-03 (bảng có
  đúng "Play again" rồi "Settings", ngay dưới Restart, trong màn hình, mỗi dòng chạm ít nhất 48; không có "Back to
  themes", "Sound"; "Settings" mở tờ Sound một lần, ván giữ nguyên; không có tờ Sound thì chỉ còn "Play again";
  ván chưa xong thì hỏi lại, chưa trả lời thì không xoá gì, "Restart" mới xoá; ván đã xong thì chơi lại ngay;
  "Keep playing" giữ ván, đồng hồ dừng trong lúc hỏi), VTB-04 (chạm nhầm Restart không đổi mảnh nào, không lưu,
  không xoá; chạm chỗ nút lùi hay nút lùi của máy khi bảng mở chỉ đóng bảng), VTB-05 (trình đọc màn hình: "Back",
  "Restart", mỗi nút một, là nút bấm, "Back" đọc trước, không còn "Menu"), VTB-06 (đo điểm ảnh, sáng và tối, dọc
  và ngang: mũi tên đi qua giữa nút lùi; giữa vòng Restart trống, đáy và cạnh trái của vòng có nét).
- **Sửa 12 file test của chính PR này** còn bấm nút menu cũ (`vintage_arrows_glide`, `vintage_bugfix`,
  `vintage_clock_save`, `vintage_finish`, `vintage_hint`, `vintage_layout`, `vintage_motion`,
  `vintage_portrait_name`, `vintage_rect_board`, `vintage_rules`, `vintage_shell`, `vintage_tray`): đổi sang nút
  Restart và bảng mới, ghim vị trí hai nút thay cho nút menu, và ghim khối tên ngang mới (dòng `VLS-01`). Không
  test nào có từ trước PR này bị sửa; không test nào bị bỏ qua hay tắt. Các dòng tương ứng trong
  `harness/tests.lock` đã khoá lại.
- **Đỏ trước:** trên `f905270` file test mới không biên dịch được vì bản cũ không có nút lùi và Restart.
- **Cố ý làm hỏng code rồi chạy test mới**, mỗi lần một chỗ, trả code lại nguyên sau mỗi lần: 19 cách, 18 cách
  làm test đỏ (nút lùi mở bảng; nút lùi xoá ván; còn dòng "Back to themes"; Restart chơi lại ngay; "Play again"
  xoá ván không hỏi; hỏi cả khi đã xong; "Play again" chỉ đóng bảng; "Restart" trong câu hỏi chỉ đóng bảng;
  "Keep playing" xoá ván; mất dòng "Settings"; bảng lệch chỗ; Restart cạnh nút lùi ở màn ngang; khối tên không
  dời; nút lùi dọc nằm bên phải; nút lùi vẽ hình vòng; vòng thiếu nửa; nhãn đọc là "Menu"). Cách còn lại (không
  xoá câu hỏi khi đóng bảng) không đổi hành vi vì mở bảng cũng xoá câu hỏi.
- Tại chỗ: `flutter analyze` sạch; 462 phép thử của màn vintage đạt ở ba thứ tự chạy; cả bộ 1337 phép thử đạt
  (875 test đã khoá từ trước, không đổi, cộng 462); `tool/verify_tests_lock.sh` và 41 cổng tĩnh của kho đạt.

### 13.4 Chưa kiểm được

- Máy thật: hai nút và bảng chưa ai cầm trên A23; TalkBack chưa thử trên máy.
- Chữ lớn: bảng rộng cố định 210; ở cỡ chữ máy lớn (chữ khung dừng ở 1,35 lần) câu "Start this puzzle again?"
  xuống hàng; chưa có test riêng cho bảng ở chữ lớn.
- Bản vẽ: hình mũi tên và vòng Restart do em vẽ theo nét của bộ icon, chưa có bản vẽ của James hay Paul.

## 14. Đợt 10 (23/12/2026): hộp Restart mới; sửa theo bản soát `7985895324`; bốn gợi ý được nhận

**Nguồn, đều là lời chat, chưa phải §0 của Paul.** Tài khoản dùng chung nên tin nhắn không cho biết ai gõ.

- **Hộp Restart:** về hộp Restart của PR #208 người dùng nhắn "Giữ như cũ", "Chỉ thêm nút setting", "Đổi thứ tự
  keep playing , restart và setting", rồi "Ủa làm lại hộp mới r mà, nhớ là cả 2 bản dọc ngang sáng tối nhé". PR này
  dùng cùng hộp đó, theo kiểu vẽ của PR này, ở cả dọc, ngang, sáng, tối.
- **Bản soát `7985895324`** (issue #2, head `47fc92f`, CHỈNH, 29 điểm): "Sửa cả hai PR", tức sửa các điểm không cần
  Paul quyết.
- **Bảy câu hỏi của bản soát:** điều phối đưa mỗi câu một gợi ý, người dùng nhận cả bảy trong chat (ghi nhận `7992793330`). Bốn gợi ý có
  việc để làm (câu 1, 3, 6, 7); ba gợi ý là giữ nguyên (câu 2, 4, 5). Phòng build ghi ở issue #2 (`7992648986`) rằng
  Paul trả lời cùng bảy ý đó trong chat của phòng build; vẫn là chat, chưa phải §0.

### 14.1 Hộp Restart

| Dọc, sáng | Dọc, tối |
|---|---|
| ![](VINTAGE-PLAY/hop-restart-doc-sang.jpg) | ![](VINTAGE-PLAY/hop-restart-doc-toi.jpg) |

| Ngang, sáng | Ngang, tối |
|---|---|
| ![](VINTAGE-PLAY/hop-restart-ngang-sang.jpg) | ![](VINTAGE-PLAY/hop-restart-ngang-toi.jpg) |

Ảnh chụp từ test ở cỡ A23 (384×729 và 784,7×359,8), tranh Niagara lưới 4×4; không phải ảnh máy thật. Bản cỡ đầy đủ
nằm ở thư mục chung `game-puzzle/vintage-play-flutter/thanh-tren-moi/hop-restart-*.png`.

- **Bấm Restart mở một hộp:** dòng "Start this puzzle again?", rồi "Keep playing", "Restart", "Settings", đúng thứ
  tự đó. Hộp chính là câu hỏi: "Restart" chơi lại ngay, không hỏi thêm lần nữa; "Keep playing" chỉ đóng hộp;
  "Settings" đóng hộp và mở tờ Sound như đợt 9. Shell không nối tờ Sound thì hộp không có "Settings".
- **Chạm nhầm Restart không mất gì:** chỉ mở hộp. Hộp mở thì đồng hồ dừng. Chạm ra ngoài, chạm lại Restart hay bấm
  nút lùi của máy đều đóng hộp.
- **Ván đã xong (100%):** em chọn dùng cùng hộp đó; "Restart" bắt đầu ván mới như nút "Play again" trong khung
  truyện. Một hộp cho mọi lúc dễ nhớ hơn, và ván đã xong đã được ghi là đã giải nên không mất gì.
- **Màu:** hộp lấy màu thẻ của giao diện, nên sáng khi chơi sáng và tối khi chơi tối; chữ và đường kẻ theo bàn
  chơi. Kiểu vẽ là của PR này, không chép giao diện album của PR #208.
- **Chỗ đặt:** màn dọc, hộp treo dưới Restart, canh phải theo nút. Màn ngang, hộp đứng bên phải hai nút, từ mép trên:
  đặt dưới Restart thì máy ngang thấp (568×320) bị tràn. Hộp rộng 210, luôn nằm trong vùng an toàn (test trên 10 cỡ
  máy, sáng và tối).
- **Trình đọc màn hình:** hộp được đọc bằng câu hỏi, rồi ba nút; dòng câu hỏi không bị đọc hai lần.

Mục 13.2 mục 5 (hỏi lại trước khi xoá ván) nay là: hộp chính là câu hỏi, nên "Restart" trong hộp xoá ván ngay. Mục
13.2 mục 1 (cần §0 và erratum PLAY-1 §2.20 cho thanh trên) vẫn nguyên.

*Ghi sau (24/12/2026, lời chat, chưa phải §0):* issue #2 có hai ghi chú cũ hơn (`7993440410`, `7993753787`) nói hộp
hai dòng, không hỏi lại. Khi được hỏi giữ kiểu nào, người dùng trả lời "Ba dòng, có hỏi lại". Hộp giữ như mục này
tả: câu hỏi, rồi Keep playing, Restart, Settings.

### 14.2 Sửa theo bản soát `7985895324`

| Điểm | Đã làm |
|---|---|
| R7-TEST-03 | Ca VRB-01 "bàn vuông giống hệt trước" so một lời gọi với chính nó. Nay so với số in ra từ code bố cục trước đợt 7 (`bf77d15`) trên 7 cỡ máy × lưới 3, 4, 6: bàn, khung, màn hoàn thành, khung truyện, khay, tên, Preview, huy hiệu, Hint. Riêng khối tên màn ngang chỉ so mép trái, bề rộng và đáy, vì đợt 9 dời đỉnh của nó có chủ ý. |
| R7-TEST-04 | VPN-01 đến 04 lặng lẽ chạy trên bàn 4:3. Hàm tạo tranh thử nay giữ `jigsaw_framing` và tiêu điểm của tranh gốc, và mỗi ca kiểm là bàn vuông. Thêm VPN-05: tên dài trên bàn rộng của tranh full. |
| R7-TEST-05 | Thêm nhóm VRB-07 trên bàn chữ nhật, sáng và tối: Preview phủ cả bàn với cả bức tranh; Hint sáng ô nhà theo ô chữ nhật; kéo mảnh từ bàn sang ô trống, thả lên mảnh khác thì đổi chỗ; hình tranh liền qua tai sang ô bên, chỗ lõm cho thấy ô trống. Thêm một test hình học trên ô 1,5:1 cả hai chiều: tai nằm gọn trong cạnh, hai mảnh kề khớp đúng từng điểm, hai lõm đối nhau không chạm nhau. 31 ca P0 vẫn chạy trên bàn vuông như cũ. |
| R7-CONTENT-06 | Không có cổng nào giữ thứ tự gộp. Em không thêm cổng: cổng nằm trong `tool/`, ngoài phạm vi PR này. Em ghi rõ 7 tranh full dài hơn 1,50 ở head này, đo trên `play.webp`: `a1p2` (2,07), `a1p23` (1,58), `landmarks_1_08` (2,42), `landmarks_1_23` (1,57), `landmarks_1_24` (2,15), `landscapes_1_08` (1,82), `space_1_02` (1,66, tranh dọc). Công tắc vẫn tắt. Trần 1,50 với tranh dài để sau (gợi ý 5). Thứ tự gộp với các PR cắt tranh là việc của Paul. |
| R7-DOC-07 | Dòng C1, C2 ở mục 3 đã sửa theo đợt 6 và 7. Mục 11.2 thêm PLAY-1 §2.2, §2.5 và §2.9 (CROP-1 §2.6). |
| R6-NAME-08 | Mục 10.2 viết lại: bàn vuông không nhỏ đi; bàn cao của tranh dọc thì thấp đi khi tên dài, và tranh ở màn hoàn thành nhỏ đi khi tên dài (bản soát tính khoảng 20% với tên dài nhất ở cỡ A23, bằng hàm bố cục, chưa chạy trên máy; em chưa tự tính). Hành vi chưa đổi. Nhận như vậy hay giới hạn số dòng tên là câu cho Paul, không nằm trong bảy gợi ý. |
| R6-PERF-09 | Tên tranh không còn được đo lại mỗi khung hình. Kết quả đo được giữ theo chữ, cỡ chữ, bề rộng và cỡ chữ máy (file mới `vintage_text_measure.dart`, giữ tối đa 96 kết quả, xoá hết khi phông chữ đổi). VPN-06: vuốt khay không đo lại lần nào; cả màn hoàn thành đo lại nhiều nhất vài lần khi chỗ cho tên đổi, không phải mỗi khung hình. |

**Đã sửa từ trước (trong danh sách "Chưa sửa" của bản soát):** thanh trên theo quyết trong chat (đợt 9, `13787f6`);
dải mũi tên khi khay đang trôi sau cú vuốt (đợt 8, `f905270`).

**Hai điểm mức vừa cần Paul quyết, nay làm theo gợi ý:** R7-TAI-01 (tai mảnh) và R7-CHO-02 (chờ ảnh), mục 14.3.

### 14.3 Bảy gợi ý (ghi nhận `7992793330`)

1. **Tai mảnh:** theo PLAY-1 §2.5, `u = sqrt(rộng × cao ô)`; ô vuông thì như cũ. Ở ô dài nhất (1,5:1) tai sâu 0,245
   cạnh ngắn và đầu tai rộng 0,39 cạnh ngắn: tai cách góc hơn 20% cạnh, hai mảnh kề khớp đúng, hai lõm đối nhau còn
   cách nhau khoảng nửa ô. Trong khay mảnh vẫn vừa ô khay (tai sâu 0,16 thân, lề 0,25 thân). Hình tranh trong tai
   và hình mảnh lấy cùng một hàm. Mục 11.2 mục 3 (tai theo cạnh ngắn) không còn.
2. **Số gợi ý đã dùng:** không đổi; chờ PR #192 và #196 lên main. Hai test khoá không đụng.
3. **Khay còn trôi 260 ms sau một lần bấm mũi tên:** chạm chỉ làm khay dừng, như sau cú vuốt, kể cả chạm lên mũi tên.
   Vì vậy bấm mũi tên hai lần thật nhanh thì lần thứ hai chỉ dừng khay giữa chừng; bấm khi khay đã đứng yên thì đi
   tiếp một bước. Điều này thay ngoại lệ "bấm mũi tên liên tục vẫn đi tiếp" của đợt 3 (lỗi 7, James trả lời "Ok e").
4. **Viền ô đích:** giữ đen mờ với mép kem mảnh. Không đổi.
5. **Trần 1,50 với tranh dọc:** để sau. Không đổi; code vẫn kẹp cả hai chiều, nên `space_1_02` bị cắt khoảng 10%.
6. **Lúc chờ ảnh tranh (PLAY-1 §2.2):** ngoài bàn bị ẩn, khay, mũi tên, Hint và Preview cũng không nhận chạm, kể cả qua
   trình đọc màn hình. Không ghi lưu, kể cả khi app xuống nền hay khi rời màn, nên ván khôi phục giữ nguyên bản lưu.
   Đồng hồ chưa chạy. Nút lùi và hộp Restart vẫn chạy, nên ảnh chậm không giữ chân người chơi. Ảnh lỗi thì hết chờ:
   bàn vuông, mảnh màu phẳng, chơi và tính giờ từ lúc lỗi. Ảnh không bao giờ tới mà cũng không báo lỗi thì bàn trống
   cho tới khi người chơi bấm lùi; em không tự đặt giới hạn thời gian vì contract không có số đó.
7. **Skip:** ba nút nhận chạm ngay từ khung hình sau khi bấm Skip (trước đây chờ 1,2 giây). Chính cú chạm Skip không bấm
   được nút hiện ra dưới ngón tay, vì Flutter chọn nút lúc ngón chạm xuống. Riêng chỗ Skip vừa nằm ("Play again" nằm
   đúng chỗ đó): chạm vào chỗ đó chưa có tác dụng cho tới khi một khoảng chạm đôi (300 ms) trôi qua mà không có chạm
   nào ở đó; nhờ vậy chạm đôi lên Skip hay chạm liên tục không xoá màn hoàn thành. Mọi chỗ khác nhận chạm ngay. Phần
   này em thêm để giữ an toàn. Đọc truyện tới cuối thì ba nút vẫn trồi lên trong 0,8 giây rồi mới nhận chạm như cũ,
   vì câu hỏi chỉ nói về Skip.

### 14.4 Chỗ lệch cho Paul

1. **Hộp Restart** (lời chat) thay bảng hai dòng của đợt 9. Vẫn cần §0 và erratum PLAY-1 §2.20 cho thanh trên.
2. **Cùng hộp ở 100%** (em chọn).
3. **Bấm mũi tên liên tục** (gợi ý 3) đảo lại lựa chọn đợt 3 của James.
4. **Chỗ Skip vừa nằm chặn chạm 300 ms** (em thêm cho gợi ý 7).
5. **Ảnh không tới mà cũng không lỗi:** không có giới hạn thời gian.
6. **Tên dài làm tranh ở màn hoàn thành và bàn của tranh dọc nhỏ đi** (R6-NAME-08), chưa đổi.
7. **Thứ tự gộp với 7 tranh dài hơn 1,50** (R7-CONTENT-06).
8. Bốn gợi ý dựng ở đợt này là lời chat; contract chưa đổi. Tai mảnh và chờ ảnh nay khớp PLAY-1 §2.5 và §2.2; khay
   đang trôi và Skip vẫn cần Paul ghi nhận.

### 14.5 Test

- **`vintage_top_bar_test.dart` viết lại cho hộp, 45 phép thử** (27 ở đợt 9): VTB-03 nay kiểm trên 10 cỡ máy, sáng và
  tối: bốn dòng đúng thứ tự, không còn "Play again", "Sound", "Back to themes"; hộp đúng chỗ ở dọc và ở ngang, nằm trong
  vùng an toàn, mỗi nút chạm ít nhất 48; đo điểm ảnh: hộp đúng màu thẻ, tối khi chơi tối, sáng khi chơi sáng.
  "Restart" trong hộp chơi lại ngay (ván chưa xong và ván đã xong); "Keep playing" giữ ván, đồng hồ dừng khi hộp mở;
  "Settings" mở tờ Sound đúng một lần.
- **Thêm ca mới:** VRB-01 (số bố cục trước đợt 7; tai theo `u`; tai vừa và khớp trên ô 1,5:1), VRB-05 (lúc chờ ảnh
  không gì nhận chạm, kể cả trình đọc màn hình, không ghi lưu, nút lùi vẫn chạy; ảnh tới thì chơi như thường; ảnh lỗi
  thì hết chờ, đồng hồ không tính lúc chờ), VRB-07 (10 ca, mục 14.2), VPN-05, VPN-06, FS100-02 (nút nhận chạm ngay
  sau Skip trừ chỗ Skip vừa nằm; chạm đôi và chạm liên tục ở đó không xoá màn hoàn thành).
- **Sửa ca của chính PR này** theo các quyết trên: VBUG-07 (bấm mũi tên lúc khay còn trôi chỉ dừng khay), VBUG-05 (nút
  trồi lên khi đọc tới cuối vẫn chờ 0,8 giây), VBUG-03 (trình đọc màn hình đọc hộp bằng câu hỏi), và các ca còn bấm
  bảng cũ (`vintage_bugfix`, `vintage_clock_save`, `vintage_hint`, `vintage_motion`, `vintage_rules`, `vintage_tray`).
  Không test nào có từ trước PR này bị sửa; không test nào bị bỏ qua hay tắt. 12 dòng tương ứng trong
  `harness/tests.lock` đã khoá lại. Các test này do chính phiên viết code viết và khoá: không độc lập, cần code owner
  duyệt.
- **Cố ý làm hỏng code rồi chạy test**, mỗi lần một chỗ, trả code lại nguyên sau mỗi lần: 20 cách, cả 20 làm test đỏ
  (hộp: "Keep playing" chơi lại, "Restart" chỉ đóng, mất "Settings", mất câu hỏi, hộp luôn sáng, hộp ngang đặt dưới
  Restart, trình đọc đọc "Restart"; tai theo cạnh ngắn; mũi tên lúc khay trôi vẫn đi tiếp; lúc chờ ảnh: chạm, chạm qua
  trình đọc, Hint, mũi tên, Preview, ghi lưu; Skip: nút chờ 0,8 giây, không chặn chỗ Skip, chặn mãi không mở; đo tên mỗi
  lần). Lần đầu 4 cách lọt (chạm và mũi tên qua trình đọc lúc chờ ảnh, mũi tên lúc khay trôi viết sai chỗ, hình tranh
  trong tai theo cạnh ngắn); em thêm ca cho hai cách đầu, và cho hình mảnh và hình tranh trong tai dùng chung một hàm.
- Tại chỗ: `flutter analyze` sạch; 500 phép thử của màn vintage đạt ở ba thứ tự chạy; cả bộ 1375 phép thử đạt (875
  test đã khoá từ trước, không đổi, cộng 500); `tool/verify_tests_lock.sh` và 41 cổng tĩnh của kho đạt.

### 14.6 Chưa kiểm được

- Máy thật: hộp, Skip và khay chưa ai cầm trên A23; TalkBack chưa thử trên máy.
- Chờ ảnh: chưa đo trên máy thật ảnh nạp lâu bao nhiêu.
- Chữ lớn: hộp rộng cố định 210; ở cỡ chữ máy lớn câu hỏi xuống hàng; chưa có test riêng cho hộp ở chữ lớn.
  *Đợt 11:* phần Settings có test ở chữ 1,35 và 2 (VST-07): hộp nằm trong màn hình, cuộn khi cần, tới được "Done".
- Tai mảnh mới: mới kiểm bằng hình học và điểm ảnh trong test, chưa nhìn trên máy với tranh thật.

## 15. Đợt 11 (24/12/2026): Settings trong hộp Restart; Skip không chờ; tên luôn hiện đủ; sửa theo bản soát `8008560532`

Nguồn: lời chat "Dựng cả ba mục" (24/12/2026), sau khi chọn Sound, Theme và Keep screen on
cho Settings trong ván; issue #2 comment `8009163431` ghi cách làm: dùng chung hai cài đặt `theme_mode` và
`keep_screen_on` với menu chính, và có test cho thấy đổi chúng không đổi ván, mảnh hay đồng hồ. Ba câu trả lời 1, 2, 3
cho bản soát `8008560532` được ghi ở comment `8008869064`; comment `8009455554` ghi cỡ 17 là sp (trong app, cỡ chữ
nhân theo cỡ chữ của máy, đúng như sp). Tất cả là lời chat, chưa phải §0.

### 15.1 Settings trong hộp Restart

- Bấm "Settings" trong hộp thì chính hộp đó chuyển sang phần Settings, rộng 260 như bản nháp của PR #208: tên
  "Settings", rồi **Sound ›** (mở tờ Sound của app như trước), **Theme** với ba lựa chọn như menu chính (trên màn ghi
  gọn "Light", "Dark", "Default"; trình đọc màn hình đọc đủ "Light mode", "Dark mode", "Default"), **Keep screen on**
  (công tắc), rồi **Done**. Restore Purchases, Support và About vẫn chỉ ở menu chính.
- Giá trị là của app: đổi Theme thì cả app đổi màu ngay, kể cả màn đang chơi sau hộp; đổi Keep screen on thì màn hình
  được giữ sáng hoặc thả ra ngay, không đợi ván sau. Cả hai được lưu như khi đổi ở menu chính, và menu chính thấy đúng
  giá trị mới. Ở 100% (đang đọc truyện), bật Keep screen on không giữ màn hình cho truyện.
- Ván không đổi: không mảnh nào dời, khay giữ thứ tự, không ghi lưu hay xoá gì, đồng hồ dừng suốt lúc hộp mở và chạy
  tiếp từ chỗ cũ, không chạy lại từ 0.
- Đóng: "Done", chạm ra ngoài, bấm lại nút Restart, nút back của máy. Lần mở sau hộp lại hiện câu hỏi trước.
- Code: hộp ở `vintage_play_screen.dart` (`_menuLayer`, `_questionRows`, `_settingsRows`, `_ThemeChoice`,
  `_SwitchRow`); app nối giá trị và cách đổi qua `_VintageShell` ở `lib/app.dart`, chỉ trong nhánh vintage, nên khi
  tắt công tắc vintage app không đổi gì.
- Ảnh cỡ A23 (Niagara chơi đúng hình của tranh, bàn chữ nhật, như trong game):
  `VINTAGE-PLAY/hop-settings-doc-sang.jpg`, `hop-settings-doc-toi.jpg`, `hop-settings-ngang-sang.jpg`,
  `hop-settings-ngang-toi.jpg`.

### 15.2 Skip có ngay

Skip có ngay khi khung truyện hiện, không chờ 0,9 giây (câu trả lời 1). Chặn chạm 300 ms ở chỗ Skip vừa nằm vẫn giữ.
Nhịp 0,9 giây chỉ còn cho mũi tên "còn nữa" và việc kéo truyện tới cuối mở ba nút; câu trả lời chỉ nói về Skip nên em
giữ phần đó. FS100-01 đổi theo.

### 15.3 Tên luôn hiện đủ

*Đợt 12 đổi mục này: bàn không còn dừng ở 10% (mục 16). Bảng và các ca dưới đây là của đợt 11.*

Câu trả lời 2: "Tên luôn hiện đủ và xuống hàng, không cắt '…', không ẩn. Thiếu chỗ thì thu chữ trước, nhỏ nhất cỡ 17.
Vẫn thiếu thì khung truyện nhường bớt phần cuộn, còn màn ngang hẹp thu bàn vừa đủ. Nếu bàn phải nhỏ đi quá 10% thì
dừng và trình lại."

- **Khung truyện:** tên ở cỡ 21 nếu vừa hai dòng (một dòng ở khung rất thấp); không vừa thì nhỏ dần tới 17 để giữ hai
  dòng; vẫn không vừa thì ở 17, xuống bao nhiêu dòng cũng được. Phần đầu khung lấy chỗ từ phần truyện cuộn, phần
  truyện còn ít nhất 64.
- **Màn ngang:** tên trước hết rộng 140 như mock; không vừa ở 17 thì dùng cả cột trái; vẫn không vừa thì bàn hẹp lại
  vừa đủ, tối đa 10%. Màn ngang hẹp không còn ẩn tên. *Đợt 20: cột trái rộng ít nhất 100; cột hẹp hơn 140 thì tên dùng cả
  cột ngay từ đầu (mục 17.16).*
- **Màn dọc chật** (VPN-04): như vậy, bàn nhỏ lại tối đa 10% khi ở cỡ 17 tên vẫn không vừa phía trên bàn.
- Tên được đo đúng kiểu chữ lúc vẽ. Trước đợt này tên ở màn ngang được đo thiếu khoảng cách chữ của theme, nên có lúc
  một dòng bị che mất; nay đã khớp.

Tính bằng hàm bố cục trên cả 125 tên (chữ đo bằng phông của game trong test, chưa chạy trên máy), ở cỡ chữ thường
và cỡ chữ máy 1,35:

| Màn | Chữ thường: số tên bàn phải nhường / số tên cần hơn 10% | Chữ 1,35: bàn nhường / cần hơn 10% |
|---|---|---|
| Cỡ A23 dọc (384 × 856, có thanh hệ thống) | 0 / 0 | 13 / 3 |
| A23 ngang (784,7 × 359,8) | 1 (dưới 1%) / 0 | 28 / 3 |
| Máy của mock (390 × 844 và 844 × 390) | 0 / 0 | 3 / 2 |
| 412 × 915 ngang, có thanh hệ thống | 0 / 0 | 2 / 2 |
| 384 × 729 dọc | 61 / 3 | 81 / 39 |
| 720 × 360 ngang | 18 / 3 | 56 / 36 |
| 360 × 640 dọc | 66 / 24 | 87 / 46 |
| 640 × 360 ngang | 44 / 23 | 95 / 61 |
| 568 × 320 ngang | 101 / 69 | 120 / 105 |

**Các ca cần hơn 10% (dừng và trình lại):** bàn giữ ở 90%. Ở màn ngang tên nhỏ dần dưới 17, tới 12; vẫn thiếu thì
cắt ở cuối (2 tên ở 568 × 320 chữ thường; vài tên ở chữ 1,35 trên máy ngang 16:9 nhỏ). Ở màn dọc tên giữ 17 và bị cắt
ở cuối, như trước đợt này. Trên A23 chỉ có ở cỡ chữ 1,35: "View from Mount
Holyoke, Northampton, Massachusetts, after a Thunderstorm—The Oxbow" và hai tranh của Hokusai, "Under the Wave off
Kanagawa (…)" và "View from the Other Side of Fuji (…)". Trên máy 16:9 nhỏ có thêm các tên Latin dài của bản đồ và bản
đồ sao. Ba hướng để Paul và James chọn: cho bàn nhường hơn 10% trên máy nhỏ; cho tên nhỏ hơn 17 ở các ca này (màn
ngang đang làm vậy); hoặc bên nội dung thêm một tên ngắn để hiện cho các tranh có tên rất dài.

### 15.4 Bản soát `8008560532`

| Mục | Đợt 11 |
|---|---|
| R10-NAME-05 tên dài bị cắt | Đã làm (mục 15.3); VPN-04 đổi theo. |
| R10-SKIP-04 Skip chờ 0,9 giây | Đã làm (mục 15.2); FS100-01 đổi theo. |
| R10-CLOCK-06 Restart lúc chờ ảnh làm đồng hồ chạy | Đã sửa: ván mới chờ bàn hiện mới tính giờ, như lúc chia mảnh đầu (`AssemblyClock.restart(boardShown:)`). |
| R10-TRAY-07 khay vẽ mảnh vuông lúc chờ ảnh | Đã sửa: lúc chờ ảnh khay để trống, mảnh hiện cùng ảnh, đúng hình (`VintageTrayPainter.piecesShown`). |
| R10-TEST-08 chưa có ca chạm mảnh trong 260 ms | Đã thêm ca (VBUG-07). |
| R10-DOC-09 tài liệu chưa theo đợt 10 | Đã sửa: dòng C2, mục 10.1, 10.5, 10.6, 10.7, 11.1, 11.3, 14.6, và nguồn `8008387645` ở phần đầu. |
| ERRATUM-05 erratum PLAY-1 §2.6, §2.12, §2.20 và MENU-1 | Phòng build viết (câu trả lời 4); không ở PR này. |
| R10-SETTING-10 "Setting" ở menu chính | Phòng build mở PR riêng (câu trả lời 5); PR này không chạm menu. |
| (C) "Play again" ở khung truyện | Giữ (câu trả lời 3). |
| R9-DOC-03 mục 10.5 tả menu cũ | Đã ghi chú (mục 10.5). |
| R9-ANH-04 ảnh vẽ Niagara trên bàn vuông | Ảnh đợt 11 vẽ Niagara đúng hình trong game; ảnh đợt 9 và 10 giữ nguyên, chỉ để xem hộp. |
| R9-TEN-05 tên ngang bị cắt ở chữ lớn | Đã làm theo mục 15.3; chỉ còn các ca cần hơn 10%. |
| B-HINT-01, B-SCHEMA-03 (lưu số gợi ý) | Chờ #192 và #196 (đã chọn trong chat). *Đợt 22: đã làm, số gợi ý đi theo ván dở (mục 17.18).* |
| R7-TRAN-150 trần 1,50 với tranh dọc | Để sau (đã chọn trong chat). |
| BT-02, BT-04, BT-05, BT-06, BT-09, BT-11, BT-12, R9-DOC-02, DLT-03, DLT-06, MOTION-PIN-07, DND-05-08; một phần: C-TEST-06, BT-07, BT-08 | Chưa sửa. MOTION-PIN-07 và các số chuyển động chờ Paul thử trên A23. *Đính chính đợt 14: bản trước ghi "không tìm thấy chữ đầy đủ trên GitHub"; chữ đầy đủ có ở comment `8009676665`. Từng mục ở mục 17.10.* |

### 15.5 Chỗ lệch cho Paul

1. **Theme và Keep screen on có ở hai nơi** (menu chính và hộp trong ván). MENU-1 §0.2 Q2 của Paul chọn "một cài đặt
   một nơi" cho Music và Sound Effects; đợt này theo lời chat cho hai cài đặt kia có thêm chỗ trong ván. Sound vẫn chỉ
   mở tờ Sound như MENU-1 §2.4 và §2.5.
2. **Chữ trên ba lựa chọn Theme** rút gọn "Light", "Dark", "Default" vì hộp hẹp (em chọn); trình đọc màn hình đọc đủ
   như menu chính.
3. **Bàn nhỏ lại tối đa 10% cho tên** (lời chat), và các ca cần hơn 10% ở mục 15.3.
4. **Skip không chờ** (lời chat); nhịp 0,9 giây chỉ còn cho mũi tên "còn nữa" và việc kéo tới cuối (em chọn).
5. Vẫn nguyên từ mục 14.4: §0 và erratum PLAY-1 §2.20 cho thanh trên; bấm mũi tên lần hai lúc khay còn chạy chỉ dừng
   khay (đã chọn trong chat 23/12, ghi ở comment `7992793330` mục 3); chặn 300 ms chỗ Skip; ảnh không tới thì không có giới hạn thời gian; thứ tự gộp
   với 7 tranh dài hơn 1,50.

### 15.6 Test

- **Mới:** `vintage_box_settings_test.dart` (VST, 34 phép thử): phần Settings trên 10 cỡ máy, sáng và tối, đo điểm
  ảnh (màu thẻ, lựa chọn đang dùng tô đồng); đổi Theme làm cả màn đổi màu sau hộp đang mở, ván, khay và đồng hồ không
  đổi, không ghi lưu hay xoá; "Default" theo máy; Keep screen on giữ và thả màn hình ngay, ở 100% không giữ; mọi cách
  đóng; chỉ hiện dòng có nối; trình đọc màn hình; chữ 1,35 và 2. `vintage_long_name_test.dart` (VLN, 14 phép thử):
  khung truyện ở 5 cỡ máy với tên ngắn và dài, cỡ chữ đúng quy tắc khi đo như lúc vẽ; màn ngang hẹp hiện đủ tên; mọi tên
  ở 4 cấu hình: bàn không bao giờ nhường hơn 10%, tên đủ ở 17 trở lên hoặc bàn đúng 90%.
- **Thêm ca:** WF-04 (hai ca chạy cả app: đổi Theme và Keep screen on trong hộp làm đổi cả app và cài đặt đã lưu, ván
  giữ nguyên, đồng hồ chạy tiếp từ 5 giây, menu chính thấy đúng; mở ván từ màn chọn chế độ cũng vậy); VRB-05 (Restart
  lúc chờ ảnh; khay trống lúc chờ ảnh, đo điểm ảnh); VBUG-07 (chạm mảnh trong 260 ms); FS100-01 (Skip có ngay).
- **Sửa ca của chính PR này:** VTB-03 và CLS-05 ("Settings" rồi "Sound"), WF-01 (như vậy), FS100-01 (Skip trước
  nhịp), VPN-04 (bàn nhường cho tên). Harness thêm cách giữ Theme và Keep screen on như app. Không test nào có từ trước
  PR này bị sửa; không test nào bị bỏ qua hay tắt. Các test này do chính phiên viết code viết và khoá: không độc lập,
  cần code owner duyệt.
- **Cố ý làm hỏng code rồi chạy test**, mỗi lần một chỗ, trả code lại nguyên sau mỗi lần: 24 cách, cả 24 làm test đỏ.
  Lần đầu 4 cách lọt (app đọc Keep screen on lúc mở ván, tên ở khung truyện chấp nhận ba dòng, tên ngang đo thiếu kiểu
  chữ, khay vẫn vẽ mảnh lúc chờ ảnh); em thêm ca cho cả bốn.
- Tại chỗ, sau khi gộp main `4e3f9fc`: `flutter analyze` sạch; 556 phép thử của màn vintage đạt ở ba thứ tự chạy; cả
  bộ 1446 phép thử đạt (890 test khác, kể cả test mới của main, không đổi); `tool/verify_tests_lock.sh`,
  `tool/test_verify_tests_lock.sh` và 41 cổng tĩnh của kho đạt. Đầu `harness/tests.lock` tính lại trên 188 dòng.

### 15.7 Chưa kiểm được

- Máy thật: phần Settings, Skip và tên dài chưa ai cầm trên A23; TalkBack chưa thử trên máy.
- Đổi Theme giữa ván mới chạy trong test; chưa nhìn trên máy lúc cả app đổi màu sau hộp.
- Các con số ở mục 15.3 là số tính bằng hàm bố cục, với chữ đo bằng phông của game trong test; chưa chạy trên máy thật.

## 16. Đợt 12 (24/12/2026): tên dài, chữ máy to, màn hoàn thành; sửa theo bản soát `8012635615`

Nguồn, đều là lời chat, chưa phải §0:

- 24/12/2026, 9:50 sáng, trả lời câu hỏi tên dài của mục 15.3 (cùng câu Hokusai của PR #208): "Ok cho nhỏ hơn 10% đi".
- 10:23 sáng: "Nếu v thì cho cỡ chữ nhỏ đi nhé" (khi máy để chữ to).
- 10:43 sáng, kèm ảnh bản nháp của PR #208: "Màn hoàn thành tranh tên chủ đề dài thì ở chỗ storie cho tên chủ đề nhỏ đi
  nữa / Còn tên chủ đề ở trên bỏ đi luôn , làm tranh to ra mà mở rộng phần đọc truyện to ra / Áp dụng cho tất cả các
  tranh, chỉ hiện tên chủ đề dưới phần stories ( tên ngắn đề cỡ chữ bình thường) tên dài thì thu nhỏ lại 10%-15%".
  "Tên chủ đề" ở đây là tên tranh.
- Bản soát `8012635615` (head `66dd10fc`, CHỈNH, 10 mục).

### 16.1 Đã đổi

- **Bàn nhường quá 10%, tới sàn 40%.** Tên nhỏ dần tới cỡ nhỏ nhất của nó trước; vẫn thiếu chỗ thì bàn nhỏ lại vừa đủ.
  Bàn còn ít nhất 40% cỡ của nó (`nameBoardGive` = 0,60). Sàn là số em chọn, không phải lời chat. *Đợt 15: người dùng đã
  xác nhận sàn 40% (tính theo cạnh) trong chat điều phối, ghi ở `8050884949` mục 2; lời chat, chưa phải §0. (Đợt 19 sửa:
  trước còn dẫn `8051139448`, ghi nhận đó nói về tên trong khung truyện, không nói về sàn.)*
- **Chữ máy to, màn chơi:** cỡ nhỏ nhất của tên là 17 chia cho cỡ chữ máy, để hiện ra 17; ở 1,35 là 12,6. Tên chỉ nhỏ tới đó khi thiếu chỗ; tên ngắn còn chỗ vẫn lớn theo chữ máy. Sau đó bàn mới nhường.
  *Đợt 15: người dùng đã xác nhận cỡ 17 nhìn thấy trong chat điều phối (`8050884949`, `8051139448`); chưa phải §0.*
- **Bàn theo hình tranh, màn dọc (PR205-03):** bàn cao của tranh `full` dùng chỗ của nó trước; tên chỉ lấy trước phần
  cần cho cỡ nhỏ nhất. Trước đây tên ở cỡ 21 lấy chỗ đó trước, ba tranh dọc mất 10,9% chiều cao bàn ở chữ thường.
  *Đợt 14 (PR205B-10): phần này chỉ sửa bàn cao; bàn ngang (47 trên 54 tranh `full`) vẫn tính chỗ cho tên theo bàn vuông
  tới đợt 14 (mục 17.10).*
- **Màn hoàn thành, mọi tranh:** tên tranh, tên chủ đề và số mảnh ở trên không còn hiện khi tranh xong, ở màn dọc (màn
  ngang vốn đã không có). Tên chỉ hiện trong khung truyện. Màn dọc: tranh lên sát dưới hàng nút (cách 6 dp), to tới cỡ
  bàn lúc chơi, khung truyện nhận phần còn lại; không nút nào đè lên tranh.
- **Tên trong khung truyện:** tên vừa hai dòng thì như cũ (21, nhỏ dần tới 17 để giữ hai dòng). Tên cần hơn hai dòng ở
  17 là tên dài: cỡ 15 (nhỏ hơn 17 là 12%), bao nhiêu dòng cũng được, luôn đủ chữ, không dấu "…". Đây là chỗ duy nhất tên
  dưới 17 (`longTitleSize`). *Đợt 13: bỏ cỡ 15, nhỏ nhất 18 (mục 17). Đính chính đợt 14 (bản soát `8049280784`, PR205B-11):
  câu "chỗ duy nhất" sai; ở màn chơi khi chữ máy to, cỡ chữ của tên xuống tới 17 chia cho cỡ chữ máy (12,6 sp ở 1,35),
  như dòng "Chữ máy to, màn chơi" ở trên.*
- **Khung truyện (PR205-01):** phần chân (thời gian và ba nút) được xếp trước, rồi phần đầu, rồi truyện; ba nút luôn đủ
  trong khung, kể cả chữ máy to. Phần đầu cuộn được khi cao hơn chỗ của nó. *Đợt 13: phần đầu nay là đoạn đầu của chữ
  cuộn, không còn chỗ riêng (mục 17).*
- **Skip sớm (PR205-04):** bấm Skip trong 0,9 giây đầu sau mảnh cuối không còn để mũi tên nhún chạy tiếp.
- **Bộ nhớ đo chữ (PR205-09):** 96 lên 512 kết quả. Trước đây tên dài màn ngang đo lại 9.000 tới 15.000 lần lúc hoàn
  thành; nay vài lần.
- **Tài liệu (PR205-10):** sửa các dòng nói ngược code ở mục 2 (thanh trên, viền ô đích, số file) và mục 4.12, 12 (cú bấm
  mũi tên trong 260 ms).
- **Nhánh (PR205-08):** đã gộp main `cc8e1853` và head `0ece2c0a` của phòng build; không cần force push.
- Code: `vintage_layout.dart`, `vintage_play_screen.dart`, `vintage_story_panel.dart`, `vintage_text_measure.dart`.

### 16.2 Số tính bằng hàm bố cục

*Đây là số của đợt 12. Đợt 13 bỏ chỗ chừa cho nút Restart ở màn ngang (mục 17.8), đợt 15 thêm cách cuối cùng cho màn rất
nhỏ; số hiện nay ở mục 17.11 (bảng màn chơi, có dòng 720 × 360).*

Màn chơi, tính bằng hàm bố cục trên cả 125 tên (bàn vuông; chữ đo bằng phông của game trong test, chưa chạy trên máy): số tên bàn phải nhường / hơn 10% / nhường nhiều nhất / số tên vẫn dưới 17
(17 như hiện ra; ở chữ máy 1,35 cỡ chữ tương ứng là 12,6 sp, số tên dưới 17 sp ở mục 17.10):

| Màn | Chữ thường | Chữ máy 1,35 |
|---|---|---|
| Cỡ A23 dọc (384 × 856, có thanh hệ thống) | 0 / 0 / 0% / 0 | 2 / 0 / 2,8% / 0 |
| A23 ngang (784,7 × 359,8) | 1 / 0 / 0,9% / 0 | 2 / 0 / 5,8% / 0 |
| 384 × 729 dọc | 61 / 3 / 18,9% / 0 | 61 / 3 / 20,3% / 0 |
| Máy của mock (390 × 844; 844 × 390) | chưa tính | 0 / 0 / 0% / 0 cả hai chiều |
| 412 × 915 có thanh (dọc; ngang) | chưa tính | 0 / 0 / 0% / 0 cả hai chiều |
| 720 × 360 ngang | 18 / 3 / 16,8% / 0 | 18 / 3 / 21,9% / 0 |
| 640 × 360 ngang | 44 / 22 / 31,8% / 0 | 46 / 22 / 37,8% / 0 |
| 360 × 640 dọc | 66 / 24 / 31,6% / 0 | 66 / 24 / 33,8% / 0 |
| 568 × 320 ngang | 93 / 58 / 58,7% / 2 | 96 / 63 / 58,7% / 3 (2 còn bị cắt) |

- Bàn theo hình tranh: cả 54 tranh `full` với tên thật, A23 dọc và ngang, chữ thường và 1,35: bàn nhường nhiều nhất 6%.
- Tên dài nhất ("View from the Other Side of Fuji…") trên A23: dọc 5 dòng, ngang 8 dòng ở chữ thường (bàn không nhỏ đi);
  ở chữ máy 1,35 cỡ hiện ra 17, dọc 5 dòng, bàn 346 thay 356 (2,8%); ngang 7 dòng, bàn 310 thay 329 (5,8%).
- Màn hoàn thành trên A23 dọc: tên ngắn (Niagara) tranh như cũ, khung truyện 448 lên 468; tên dài nhất tranh 233 lên 311,
  tên trong khung 17 ở 6 dòng xuống 15 ở 5 dòng (chữ máy 1,35: 7 dòng xuống 6). A23 ngang: tranh và khung như cũ, tên dài
  nhất 6 dòng xuống 5 (chữ máy 1,35: 8 xuống 7).
- Ảnh `VINTAGE-PLAY/ten-dai-dot-12.jpg` (màn chơi, dọc và ngang, sáng và tối, chữ thường và chữ máy 1,35) và
  `VINTAGE-PLAY/man-hoan-thanh-dot-12.jpg` (màn hoàn thành dọc với tên dài nhất, trước và sau). Chữ "LANDMARKS" trên
  ảnh là tên chủ đề do test đặt sẵn.

### 16.3 Chỗ lệch cho Paul

1. **Sàn 40%** là em chọn. *Đợt 15: người dùng xác nhận trong chat điều phối (`8050884949` mục 2).*
2. **Tên ở màn chơi không lớn theo chữ máy khi tên dài** (lời "Nếu v thì cho cỡ chữ nhỏ đi nhé"): lệch luật chữ phóng
   theo cỡ chữ máy. Tên ngắn còn chỗ vẫn lớn theo chữ máy; khung truyện vẫn phóng như cũ.
3. **Tên dưới 17 trong khung truyện** (cỡ 15 cho tên dài) và **không còn khối tên ở trên màn hoàn thành**: theo lời chat
  24/12/2026 10:43 sáng; Paul chưa ghi nhận. Mốc 8009455554 mục 3 (tối thiểu 17) vẫn giữ ở màn chơi. *Đợt 13: bỏ cỡ 15,
  tên trong khung truyện nhỏ nhất 18 (mục 17), nên chỗ lệch "dưới 17" không còn.*
4. **Ca còn lại:** 568 × 320 (2 tên dưới 17 ở chữ thường; 3 ở chữ máy 1,35, 2 còn bị cắt).
5. **Ô nhỏ trên máy nhỏ:** 640 × 360 với chữ máy 1,35 bàn nhường tới 37,8%, ô 16 mảnh khoảng 41 dp, dưới 48 dp.
6. **Restart ở màn hoàn thành (PR205-02):** chưa sửa, chờ người dùng chọn bản nháp nút menu (màn hoàn thành chỉ còn
   Back to Home và Settings). *Đợt 13: màn hoàn thành không còn nút nào ở trên (mục 17), mục này đóng.*

### 16.4 Bản soát `8012635615`

- **Đã sửa:** 01 (ba nút), 03 (bàn theo hình tranh; *bàn ngang chỉ sửa ở đợt 14*), 04 (Skip sớm), 05 (người dùng trả lời: không dừng ở 10%), 08
  (gộp main), 09 (bộ nhớ đo chữ), 10 (dòng tài liệu).
- **Chưa:** 02 (chờ chọn bản nháp menu), 06 (mục cũ của `8009676665`, BT-12 và DND-05-08 còn trong code), 07 (erratum
  PLAY-1 và MENU-1 là việc của phòng build).

### 16.5 Test

- **Sửa ca của chính PR này:** VPN-01..04 (tranh hoàn thành nằm dưới hàng nút, không dưới tên), VLS-01 và VRB-01 (số của
  tranh hoàn thành màn dọc), VLN-01, VLN-04, VLN-05 (tên dài trong khung truyện ở 15), VLN-02, VLN-03 (sàn 40%, chữ máy
  1,35 hiện ra 17).
- **Thêm:** VLN-04 (phần đầu khung truyện), VLN-05 (ba nút đủ trong khung, 8 màn), VLN-06 (54 tranh `full` theo hình
  của chúng), VLN-07 (tên dài đo một lần), VLN-08 (màn hoàn thành không còn tên ngoài khung, tranh không bị nút đè),
  FS100-01 thêm ca Skip sớm.
- Do chính phiên viết code viết và khoá: không độc lập, cần code owner duyệt.
- **Cố ý làm hỏng code**, mỗi lần một chỗ: 12 cách (10% cũ; bỏ sàn; bàn ngang hay dọc không nhường; phần đầu không cuộn;
  thứ tự khung truyện cũ; nhún vẫn chạy; tên lấy chỗ bàn cao trước; bộ nhớ 96; tên dài vẫn 17; tranh hoàn thành ở chỗ
  cũ; khối tên vẫn hiện), cả 12 làm test đỏ.
- Kết quả chạy tại chỗ ở mục 16.7.

### 16.6 Chưa kiểm được

- Máy thật: chưa ai thử trên A23 bàn nhỏ ở chữ máy to, và màn hoàn thành mới.
- Màn dọc: tranh ngang của nhóm cắt vuông (như Fuji) vẫn nằm trong ô vuông ở màn hoàn thành, nên còn khoảng trống dưới
  tranh. Cho ô theo đúng hình tranh thì khung truyện cao thêm được, nhưng phải đổi cách mở tranh; chưa làm.

### 16.7 Kết quả chạy tại chỗ

Sau khi gộp main `cc8e1853` và head `0ece2c0a`: `flutter analyze` sạch; cả bộ 1478 phép thử đạt (890 test khác, không
đổi, cộng 588 của màn vintage); 588 phép thử này đạt thêm ở một thứ tự ngẫu nhiên (seed 24122026);
`tool/verify_tests_lock.sh`, `tool/test_verify_tests_lock.sh` và 41 cổng tĩnh đạt. Đầu `harness/tests.lock` vẫn 188
dòng. CI đỏ 2 trên 5 ở `0ece2c0a` (bản dựng AAB và test tích hợp Android) là do kho Maven trả lỗi 429 (quá nhiều yêu cầu)
khi Gradle tải plugin Kotlin, không phải lỗi code; CI chạy lại khi đẩy đợt này.

## 17. Đợt 13 (24/12/2026): một nút menu; màn hoàn thành không còn nút trên; tên trong khung truyện từ 18

Nguồn, đều là lời chat, chưa phải §0:

- 24/12/2026, 10:28 sáng: bản nháp nút menu ("Chỉ bỏ mũi tên quay lại và nút restart thay bằng nút 3 gạch hoặc 3 chấm /
  Gồm : / Back to Home / Keep Playing / Restart / Settings / - settings bên trong vẫn như cũ").
- 11:27 sáng: "Cỡ 17 3 gạch, mấy bức tranh vuông k làm to thêm được hả, vì khi bỏ tên chủ đề và 2 icon đi thì khoảng trống
  rất nhiều". Đọc là: tên ở màn chơi giữ tối thiểu 17; chọn 3 gạch; màn hoàn thành bỏ cả hai nút trên, tranh to ra.
- 11:30 sáng: "Em chỉnh sửa đầy đủ bản hoàn thành chona xem để chốt đăng 1 lần sửa một lần".
- 12:01 trưa, khi xem cỡ 15: "Tên chủ đề mà nhỏ hơn chữ đọc truyện nhìn có mất cân đôi k". Đề xuất gửi lại người dùng: từ 21
  nhỏ dần tới 18, không bao giờ nhỏ hơn chữ truyện.
- 12:26 trưa: "Ok nhé, logo icon 100% chỉnh vị trí lại cho đẹp , bên cạnh hở nhiều trong khi cạnh top chạm nhau". "Ok nhé"
  nhận cỡ 18; nửa sau nói về huy hiệu 16/16 ở góc khung truyện (trên hở 4,5, phải hở 10,5).
- 12:50 trưa, khi xem phần đọc 64 ở màn ngang và ảnh cách cho tên cuộn: "Cho cuộn theo truyện".
- 1:32 chiều, khi xem bản màn ngang: "Nếu cuộn tên chủ đề thì là cuộn lên hết luôn cả ngang dọc" và "Cả tên ngắn tên dài
  luôn cho gọn".
- 7:12 tối: "Em test thử giao diện màn hình tablet xem". 7:28 tối, trả lời câu hỏi về hai đề xuất cho máy tính bảng lớn cầm
  dọc (chữ truyện 17 lên 21; khung truyện 52% xuống 40% chiều cao): "Làm cả hai".
- 10:40 tối, trả lời câu hỏi cỡ chữ truyện ở màn hoàn thành khi máy tính bảng cầm ngang: "21 cho tablet lớn".

### 17.1 Đã đổi

- **Màn chơi, một nút menu:** nút tròn 3 gạch ở góc trên trái, chỗ nút lùi cũ, biểu tượng to hơn một chút (ngang 26, dọc
  24). Bấm mở hộp dưới nút (màn ngang: cạnh nút): "Back to Home" (rời màn, ván được lưu), "Keep Playing" (chỉ đóng hộp),
  "Restart" (hỏi "Start this puzzle again?" với "Keep Playing" rồi "Restart"; không lỡ tay mất ván), "Settings" (Sound,
  Theme, Keep screen on và "Done", như đợt 11). Nút Restart riêng và nút lùi không còn. Hộp mở thì đồng hồ ngầm dừng.
  Phím Back của Android: hộp đang mở thì đóng hộp; không thì rời màn, ván được lưu, như trước. Chặn chạm lạc quanh hộp
  và thứ tự trong câu hỏi: mục 17.8.
- **Tên ở màn chơi** giữ luật đợt 12 (tối thiểu 17 như hiện ra; ở chữ máy 1,35 cỡ chữ xuống tới 12,6 sp, mục 16.1 và
  17.10). Màn dọc tên vẫn ở chỗ cũ, ô Restart cũ để trống. Màn ngang cột tên
  không còn chừa chỗ cho nút Restart đã bỏ (mục 17.8).
- **Màn hoàn thành, không còn nút trên:** nút menu mờ đi cùng khay; không còn gì để bấm ở trên. Ba nút của khung truyện là
  đường đi tiếp; phím Back của Android vẫn rời màn, không mất gì (lần giải đã được báo). Mục PR205-02 đóng.
- **Màn hoàn thành, tranh:** khung tranh theo hình cả bức tranh (vuông, dọc, ngang), không còn ô vuông của bàn chơi. Màn dọc:
  tranh lên sát dưới thanh trạng thái (mép trên vùng an toàn), rộng hết màn khi chiều cao cho phép; khung truyện cao ít nhất
  52% chiều cao (trên A23 là 406, bằng đợt 12), phần còn lại cho tranh. Màn ngang: khung truyện giữ chỗ, tranh dùng cả cột
  trái (trước đây cột nút), to nhất vừa cột, ở giữa cột. *Đợt 20, ở máy gập và tablet (cạnh ngắn từ 600): cầm dọc tranh
  bằng khung giấy lúc chơi, khung truyện là phần còn lại, sàn 300, thay 52% và 40%; cầm ngang khung truyện rộng ít nhất 360,
  tranh lấy phần còn lại, tới cỡ khung giấy lúc chơi (`8080860426` điểm 3, 4 và 8; `8081170422` B và D; mục 17.16). Điện
  thoại giữ như trên.*
- **Cảnh mở tranh:** từ ô vuông lúc chơi, tranh dời tới chỗ mới trước, vẫn vuông (0 đến 500 ms), rồi mới mở ra thành cả
  bức (khoảng 550 đến 1150 ms), không giật (`_matOnTheWay`; `matOnScreen` của painter cho biết khung đang ở đâu). Vì vậy
  tranh co lại rồi mới nở ra: Fuji trên A23 dọc 368 × 368 → 253 × 253 → 368 × 253, ngang 341 → 276 → 401 × 276 (dải
  khung hình `mo-tranh-khung-hinh.jpg` ở thư mục chung). Dòng này trước đây ghi sai là "cùng lúc". Paul cần xem chuyển
  động này (mục 17.3).
- **Tên trong khung truyện:** 21, nhỏ dần tới 18 để giữ hai dòng; tên cần hơn hai dòng ở 18 thì giữ 18, xuống hàng, đủ chữ
  (`leastTitleSize`). Không bao giờ vẽ nhỏ hơn chữ truyện (17 màn dọc, 16 màn ngang): khi chữ máy lớn hơn trần 1,35 của phần
  đầu, tên lớn theo chữ truyện. Cỡ 15 của đợt 12 bỏ.
- **Huy hiệu ở góc khung truyện:** khi tranh xong, vòng huy hiệu nằm cách mép khung 12 ở cả mép trên và mép phải
  (`doneBadgeGap`), tức hở 10,5 với đường viền dày 1,5; trước đây trên 4,5, phải 10,5. Cỡ giữ 64. Phần đầu khung truyện cao
  ít nhất tới dưới huy hiệu 4 (`headLeast`), nên tên, dòng số mảnh và truyện không bao giờ nằm dưới huy hiệu, kể cả khi
  tranh không có dòng tác giả.
- **Phần đầu cuộn theo truyện, dọc và ngang, mọi tên:** dòng số mảnh, tên và tác giả là đoạn đầu của chữ cuộn, không còn
  đứng yên ở trên; khung truyện chỉ còn phần chữ cuộn và chân nút. Lúc mở, phần đầu hiện đủ ở trên, truyện bắt đầu ngay
  dưới; huy hiệu ở đúng chỗ của nó (hở 10,5 trên và phải) khi chạy xong. Kéo xuống, tên, dòng số mảnh và huy hiệu lên cùng
  chữ; huy hiệu bị cắt ở viền khung như chữ, không vẽ lên tranh. Kéo lên lại, tất cả về chỗ cũ. Truyện ngắn vừa khung: vẫn
  chỉ cần kéo 60 như trước rồi mới hiện nút, mũi tên và Skip như cũ; sau Skip không còn gì để cuộn và tên vẫn ở trên.
  Skip với truyện dài tới cuối, ba nút đủ, thấy "Time played"; tên có thể đã cuộn lên khỏi khung, kéo lên là thấy lại tên. Khung truyện màn dọc và cỡ tranh
  không đổi, chỉ phần đọc rộng ra. Máy đọc màn hình đọc dòng số mảnh, tên, tác giả, truyện, Time played rồi ba nút. Xoay
  máy khi đang cuộn thì không mất chữ, không cắt tên.
- **Máy tính bảng lớn cầm dọc:** chữ truyện to theo bề rộng khung, 17 lên tới 21, cho mỗi dòng gần 75 chữ cái (tính được
  77–78 trên 800 × 1280 bằng hàm bố cục `storySizeFor`, chữ đo bằng phông của game trong test, chưa chạy trên máy). Tên trong khung giữ tỉ lệ của điện thoại (21 và 18 trên chữ truyện 17): 26 cho
  tên ngắn, 22 cho tên dài, trên chữ truyện 21. Ở màn hoàn thành, khung truyện giữ 40% chiều cao thay 52%, tranh lấy phần
  còn lại. 600 × 960 và điện thoại giữ đúng số cũ; màn ngang xem mục dưới; máy nào là máy tính bảng lớn: mục 17.8.
  *Đợt 20: khung truyện 40% này không còn: ở máy gập và tablet cầm dọc khung truyện là phần tranh để lại, sàn 300
  (`8081170422` B; mục 17.16).*
- **Máy tính bảng lớn cầm ngang:** chữ truyện 21 thay 16, tên 26 (ngắn) và 22 (dài), như khi cầm dọc. Luật "máy tính bảng
  lớn" (`VintageLayout.largeTablet`) đổi ở mục 17.8 cho khỏi bắt nhầm điện thoại gập mở ra; 600 × 960 vẫn không phải
  (cạnh ngắn dưới 700). Ở chữ 21, khung truyện giữa màn cũ không đủ chỗ cho truyện và ba nút, nên trên máy tính bảng lớn cầm ngang
  khung truyện chạy hết chiều cao an toàn (từ mép trên tới mép dưới vùng an toàn, không còn chừa trên dưới); bề rộng
  khung, chỗ và cỡ tranh giữ như cũ. Máy tính bảng nhỏ và điện thoại cầm ngang giữ chữ 16, tên 21 và 18, khung giữa màn.
  *Đợt 20: tranh nay to bằng khung giấy lúc chơi, khung truyện rộng ít nhất 360 và truyện dài thì cuộn (`8080860426` điểm 8;
  mục 17.16).*
- Code: `vintage_layout.dart`, `vintage_play_screen.dart`, `vintage_board_painter.dart`, `vintage_story_panel.dart`,
  `vintage_icons.dart`.

### 17.2 Số tính bằng hàm bố cục

Cỡ A23 (384 × 856 có thanh hệ thống; ngang 784,7 × 359,8), chữ thường, sau Skip; tính bằng hàm bố cục, chưa chạy trên máy. Tranh / khung truyện / phần đọc, theo
dp, trước (head `5bc1fc4`) → sau:

| Tranh | Màn dọc | Màn ngang |
|---|---|---|
| Vuông, Japan and the Land of Yezo | 311×311 → 368×352 / 406 → 417 / 193 → 309 | 341×341 → 357×342 / như cũ / 128 → 233 |
| Dọc, The Flowering Orchard | 311×311 → 272×363 / 406 → 406 / 217 → 298 | 341×341 → 256×342 / như cũ / 152 → 233 |
| Ngang, Niagara | 368×249 → 368×177 / 468 → 592 / 279 → 484 | 341×231 → 401×193 / như cũ / 152 → 233 |
| Tên dài nhất (Fuji) | 311×311 → 368×253 / 406 → 516 / 156 → 408 | 341×341 → 401×276 / như cũ / 91 → 233 |

- Ô "trước" của tranh vuông và dọc là ô vuông của bàn, tranh nằm trong ô; ô "sau" là chính tranh. Khung truyện ngang là
  343 × 341 ở cả hai bản.
- Tên dài nhất trong khung truyện: cỡ 15 năm dòng → cỡ 18 sáu dòng (chữ máy 1,35: tám dòng dọc, chín dòng ngang).
- Phần đọc là cả khung truyện trừ chân nút, vì phần đầu cuộn cùng truyện: sau Skip 233 ở mọi tranh trên A23 ngang, 212 trên
  640 × 360; khi phần đầu còn đứng yên, tên dài nhất ngang còn 64. Lúc mở, truyện bắt đầu ngay dưới phần đầu: tên dài nhất
  ở 179 dưới mép khung (chữ máy 1,35: 315 ngang, 288 dọc; 640 × 360: 259), Niagara ở 83.
- Chữ máy 1,35 và máy nhỏ (384 × 729 dọc, 640 × 360 ngang): ba nút luôn nằm đủ trong khung, mọi tranh. Phần đọc nhỏ nhất
  sau Skip là 212 (640 × 360); trước đây là 64.
- Máy tính bảng (ảnh dựng; có thanh trạng thái 24 và thanh điều hướng 48): 600 × 960, 960 × 600, 800 × 1280, 1280 × 800,
  sáng và tối, chữ máy 1 và 1,35: không có gì chồng nhau, cắt chữ hay ra ngoài màn. Trên 800 × 1280 dọc, trước → sau: mỗi
  dòng truyện 92–100 → 77–78 chữ cái; tranh vuông 594 × 568 → 746 × 713; tranh dọc 423 × 568 → 530 × 713; tranh ngang và
  tên dài nhất giữ 784 rộng (bị bề rộng giữ). Tên dài nhất với truyện dài nhất (Pheasant and Snake): 74 chữ cái một dòng;
  ở chữ máy 1,35 sau Skip ba nút đủ, thấy "Time played". Máy tính bảng nhỏ dọc 66–69 chữ cái, 960 × 600 ngang 50–56:
  không đổi.
- Máy tính bảng cầm ngang, màn hoàn thành (có thanh 24 và 48), trước "21 cho tablet lớn" (bản ở máy, chưa đẩy) → sau: 1280 × 800 khung truyện 590 × 589 → 590 × 728
  (không có thanh: 590 × 782), chữ 16 → 21, mỗi dòng 69–78 → 50–56 chữ cái; 1366 × 1024 khung 633 × 632 → 633 × 952, mỗi
  dòng 77–84 → 60–62. Tranh giữ đúng cỡ và chỗ so với bản ngay trước đó (1280 × 800: vuông 649 × 621, ngang 649 × 307, tên dài nhất 649 × 443).
  *Đợt 20: 1280 × 800 có thanh nay tranh 728, khung truyện 451 × 728; không thanh, tranh 782, khung 397 × 782 (mục 17.16).*
  *Đợt 21: vì vậy câu dưới không còn đúng ở 1280 × 800: sau Skip, 73 truyện trên 125 phải cuộn khi có thanh, 90 khi không có
  (theo dáng thật của bàn từng tranh, mục 17.16 và 17.17).*
  Ở chữ máy 1, cả 125 truyện của game hiện trọn sau Skip, kèm "Time played" và ba nút, không phải cuộn, ở cả 1280 × 800
  (có và không có thanh) và 1366 × 1024 (tính bằng hàm bố cục, chữ đo bằng phông của game trong test, chưa chạy trên máy). Ở chữ máy 1,35 truyện cuộn (1280 × 800 tên dài nhất:
  cuộn 280), ba nút luôn ở chân khung; 1366 × 1024 hiện trọn 119 truyện trên 125 (trước 102). 960 × 600 và điện thoại
  ngang: đúng số cũ.
- Chữ máy 2,0: chữ truyện 34 (dọc) và 32 (ngang); tên vẽ ra bằng đúng cỡ đó. *Đợt 15: tên nay theo chữ máy tới cùng,
  tên ngắn vẽ ra 42 (mục 17.11).*
- Ảnh: `VINTAGE-PLAY/menu-dot-13.jpg` (màn chơi, menu đóng và mở, dọc và ngang, sáng và tối; câu hỏi Restart với
  "Keep Playing" đúng chỗ cũ), `VINTAGE-PLAY/hoan-thanh-dot-13.jpg` (tranh vuông, trước và sau),
  `VINTAGE-PLAY/ten-dai-dot-13.jpg` (tên dài nhất: cỡ 15 của bản cũ, phần đầu đứng yên, cạnh cỡ 18 của bản này lúc mở và
  sau Skip; số đo trên chính các ảnh), `VINTAGE-PLAY/huy-hieu-dot-13.jpg` (ảnh cận huy hiệu ở góc khung lúc truyện mới mở,
  bản cũ và bản này), `VINTAGE-PLAY/cuon-doc-dot-13.jpg` và `VINTAGE-PLAY/cuon-ngang-dot-13.jpg` (phần đầu cuộn theo
  truyện, dọc và ngang, tên dài nhất và Niagara: lúc mở, đang cuộn, sau Skip, sáng và tối, cạnh bản trước). Ở thư mục
  chung của dự án, không trong nhánh: máy tính bảng lớn bản này (`tablet-doc-21.jpg`, `tablet-ngang-21.jpg`;
  `tablet-doc.jpg` và `tablet-ngang.jpg` là bản trước, có ghi "TRƯỚC"), cột tên màn ngang trước và sau
  (`cot-ten-ngang-truoc-sau.jpg`), dải khung hình cảnh mở tranh (`mo-tranh-khung-hinh.jpg`). Tên chủ đề trên ảnh là chủ
  đề thật của từng tranh.

### 17.3 Chỗ lệch cho Paul

1. **Một nút menu ở màn chơi** thay nút lùi và Restart: lệch PLAY-1 §2.20 (erratum của phòng build thêm ở `fbabf61`, sửa tới
   `141a5a59`, thay erratum nháp cũ `8009080238`, còn chờ soát và §0). Lời chat 24/12/2026
   10:28 sáng (bản nháp) và 11:27 sáng; Paul chưa ghi nhận. *Đợt 15: người dùng giữ menu 3 gạch (trả lời trong chat chính, 25/12
   12:19 trưa, cho câu 1 của bản soát `8051838967`; ghi nhận ở issue #2 `8051988238` và `8052005632`).*
2. **Màn hoàn thành không có thanh trên:** cùng nguồn; Paul chưa ghi nhận.
3. **Tên trong khung truyện tối thiểu 18** và lớn theo chữ truyện khi chữ máy quá 1,35: theo câu 12:01 và "Ok nhé" 12:26.
   Chỗ lệch "tên dưới 17" của đợt 12 (mục 16.3 điểm 3) không còn.
4. **Phần đầu khung truyện cuộn theo truyện**, không đứng yên, màn dọc và màn ngang, mọi tên: theo câu 12:50 "Cho cuộn theo
   truyện" và 1:32 "cuộn lên hết luôn cả ngang dọc", "Cả tên ngắn tên dài luôn cho gọn". Huy hiệu cuộn cùng tên và bị cắt
   ở viền khung: cách cho huy hiệu là em chọn.
5. **Huy hiệu ở góc khung truyện** dời xuống 6 (hở trên bằng hở phải, 10,5): theo câu 12:26 (đọc là hở mép trên bằng mép
   phải); số 12 là em chọn.
6. **Máy tính bảng lớn cầm dọc:** chữ truyện 21, khung truyện 40% chiều cao: theo câu 7:28 tối "Làm cả hai". Cỡ tên 26 và
   22 là phòng Duet chọn cho khớp trang nháp PR #208, không phải lời anh. *Đợt 15: người dùng giữ chữ 21 và tên 26/22
   (trả lời trong chat chính, 25/12 12:19 trưa; ghi nhận `8052005632` mục 3, tỉ lệ ở `8052178511`, bảng cầm dọc ở `8052304288`).
   Đợt 16: khung truyện 40% chiều cao khi cầm dọc cũng được giữ (25/12 2:42 chiều "Ok e", ghi nhận `8055136060` câu 2).
   Nói rõ hơn: chữ truyện khi cầm dọc lớn theo bề ngang khung ở mọi cửa sổ có cạnh
   ngắn từ 600, không riêng máy tính bảng lớn (bảng ở mục 17.11); khung 40% chỉ ở máy tính bảng lớn.*
7. **Máy tính bảng lớn cầm ngang:** chữ truyện 21: theo câu 10:40 tối "21 cho tablet lớn". Tên 26 và 22, khung truyện chạy
   hết chiều cao an toàn và luật máy nào là máy tính bảng lớn (mục 17.8) là phòng Duet và em chọn, không phải lời anh.
   *Đợt 15: người dùng giữ như vậy (trả lời trong chat chính, 25/12 12:19 trưa; ghi nhận `8052005632`); mốc 700 và 1000 dp vẫn là
   phòng Duet chọn. Đợt 16: khung truyện cao hết màn khi cầm ngang được giữ (`8055136060` câu 2).*
8. **Menu trong ván trái cả MENU-1 §3** ("Menu Pause đầy đủ trong ván (Resume/Restart/Quit): không có ở bước này",
   dòng đầu của §3), ngoài PLAY-1 §2.20. Erratum của phòng build (thêm ở `fbabf61`, sửa tới `141a5a59`; thay erratum nháp cũ `8009080238`) thêm
   ngoại lệ vintage cho dòng đó; còn chờ soát và §0. Thứ tự "Keep Playing" rồi "Restart" trong câu hỏi là
   em chọn (lời chat không nói); ở `5bc1fc4` "Keep playing" cũng đứng trước.
9. **Sàn bàn 40% ở màn chơi** (tên dài nhường tới 60% của bàn) và **tên dài ở màn chơi không lớn theo chữ máy** (thu tới
   cỡ hiện ra 17 rồi bàn mới nhường, lời 10:23 sáng "Nếu v thì cho cỡ chữ nhỏ đi nhé"): Paul chưa ghi nhận.
10. **Sau Skip trên điện thoại tên có thể đã cuộn khuất**, kéo lên là thấy lại: đúng lời
    "cuộn lên hết luôn", ghi ra để Paul biết.
11. **Tranh co lại rồi mới nở ra ở cảnh mở tranh** (mục 17.1): ảnh tĩnh không cho thấy; Paul cần xem dải khung hình hoặc
    trên máy.

### 17.4 Bản soát `8012635615`

- **Đóng thêm:** 02 (Restart ở màn hoàn thành: không còn nút trên; từ mục 17.8 menu cũng không mở được trên màn hoàn
  thành), 10 (các dòng tài liệu đã nêu, cùng các dòng hai bản soát ở máy nêu thêm, mục 17.8).
- **05:** người dùng đã trả lời trong chat (bàn được nhỏ hơn 10%), chưa phải §0.
- **Còn:** 06 (mục cũ của `8009676665`), 07 (erratum PLAY-1 và MENU-1 là việc của phòng build). Từng mục cũ của
  `8009676665`: mục 17.10.

### 17.5 Test

- **Viết lại:** `vintage_top_bar_test.dart` (VTB-01..06: một nút menu, vị trí, biến mất ở 100%; Back to Home lưu ván; phím
  Back của Android lúc chơi và ở 100%; thứ tự và vị trí các dòng menu, Restart hỏi lại, Settings mở Sound, Keep Playing giữ
  đồng hồ; chạm lạc; máy đọc màn hình chỉ thấy "Menu", ở 100% không thấy; ba gạch được vẽ).
- **Sửa ca của chính PR này** cho nút menu và màn hoàn thành mới: arrows glide, box settings, bugfix, clock save, finish,
  hint, layout, long name, motion, portrait name, rect board, rules, shell, touch, tray, whole painting; thêm vào harness
  `menuKey`, `openMenu`, `askRestart`, `restartFromMenu`, `expectRectNear`, `testPictureAspect`.
- **Thêm:** VLN-09 (tên không bao giờ nhỏ hơn chữ truyện, chữ máy 1 và 2, dọc và ngang); VLS-01 kiểm tranh hoàn thành ở mép
  trên (dọc) và ở giữa cột trái (ngang); VWP-01 kiểm tranh rộng hết màn dọc và khung theo hình tranh; VWP-03 (từng khung hình
  lúc tranh mở ra, tranh không ra ngoài vùng an toàn); VTB-01 (nút menu không còn ở 100%; lúc đang mờ đi thì xem VTB-05 ở
  mục 17.8); VLS-08 và VLS-09 (huy
  hiệu hở trên bằng hở phải, không đè tên, dòng số mảnh và truyện; dọc và ngang, sáng và tối, chữ thường và 1,35, tên ngắn,
  tên dài nhất, không có dòng tác giả; sau khi huy hiệu chạy xong và sau Skip).
- **Cho phần đầu cuộn theo truyện:** VLN-10 viết lại (A23 dọc, A23 ngang và 640 × 360; tên dài nhất và Niagara; sáng và
  tối; chữ máy 1 và 1,35: lúc mở phần đầu đủ ở trên, truyện ngay dưới, huy hiệu đúng chỗ; kéo thì tên, dòng số mảnh và huy
  hiệu lên đúng bằng nhau, huy hiệu bị cắt ở viền khung; kéo lên lại về chỗ cũ; Skip thì thấy "Time played", ba nút dưới
  chữ và bấm được. Thêm: màn dọc khung truyện giữ cỡ, chữ cuộn chiếm cả khung trên chân nút; truyện ngắn chỉ cần kéo 60,
  sau Skip không còn gì để cuộn và tên vẫn thấy; 560 × 280 và 540 × 270 ở chữ máy to; thứ tự máy đọc màn hình đọc, dọc và
  ngang; xoay máy cả hai chiều khi đang cuộn). Sửa VLN-01, VLN-04, VLN-05 (phần đầu luôn trong chữ cuộn, chỉ một chỗ
  cuộn) và cách VLS-08, VLS-09 đo huy hiệu.
- **Cho máy tính bảng:** VLN-11 (cỡ chữ truyện theo bề rộng, 17 và 16 ở điện thoại và màn ngang, 21 là trần; tên ngắn 26
  và 21; tên dài nhất với truyện dài nhất ở 800 × 1280, 600 × 960, 1280 × 800, 960 × 600 và A23, chữ máy 1 và 1,35: tên
  không nhỏ hơn chữ truyện, đủ chữ; sau Skip "Time played" và ba nút đủ; kéo lên thấy lại tên). VLS-01 thêm phần của khung
  truyện: 40% trên máy tính bảng lớn dọc, 52% ở máy tính bảng nhỏ và điện thoại. VRB-01 sửa số ghim của 800 × 1280 cho
  khung truyện 40%. *Đợt 20: VLS-01 nay giữ khung truyện là phần còn lại, sàn 300, ở máy gập và tablet cầm dọc, và 52% ở
  điện thoại; VRB-01 ghim số mới của 800 × 1280 (mục 17.16).*
- **Cho máy tính bảng cầm ngang:** file mới `vintage_tablet_side_test.dart` dùng font thật của game (Fraunces, Atkinson
  Hyperlegible): VTS-01 (1280 × 800 có và không có thanh, 1366 × 1024: cả 125 truyện, sau Skip, hiện trọn ở chữ 21, tên 26
  hoặc 22, không nhỏ hơn chữ truyện, "Time played" và ba nút, không cuộn, 45–70 chữ cái một dòng; tên ngắn 26 và tên dài
  nhất 22, sáng và tối; chữ máy 1,35 thì truyện cuộn, tên và ba nút đủ); VTS-02 (960 × 600 có và không có thanh, điện thoại
  ngang: chữ 16, tên 21, khung giữa màn như cũ). VLN-11 thêm 1280 × 800, 1366 × 1024 và 960 × 600 ngang (cỡ chữ, cỡ tên,
  khung hết chiều cao, ba nút ở chân khung, tranh không nhỏ đi; máy nhỏ giữ khung giữa màn). VLS-01 thêm danh sách máy nào
  là máy tính bảng lớn và sửa số ghim 1280 × 800; VRB-01 sửa số ghim khung truyện và huy hiệu 1280 × 800.
- Do chính phiên viết code viết và khoá: không độc lập, cần code owner duyệt.
- **Cố ý làm hỏng code**, mỗi lần một chỗ: 12 cách (menu không có Back to Home làm gì; Restart không hỏi lại; nút menu còn
  nhận chạm ở 100%; tranh hoàn thành dưới thanh trên cũ; tranh hoàn thành vuông lại; màn ngang giữ cột cũ; cảnh mở tranh phóng
  sai chiều; tên về cỡ 15; tên được nhỏ hơn chữ truyện; phím Back của Android bị chặn ở 100%; huy hiệu về chỗ cũ; phần đầu
  khung truyện không giữ chỗ cho huy hiệu). Khi đó cả 12 làm test đỏ; hai cách (nút menu lúc mờ đi, cảnh mở tranh) lần đầu
  không đỏ, nên em thêm VTB-01 và VWP-03. *Sửa sau bản soát ở máy:* câu "cả 12 làm test đỏ" không đúng với bản `fa2f1f2`,
  vì ở đó phép kiểm "tên không nhỏ hơn chữ truyện" so tên với dòng số mảnh chứ không phải chữ truyện, nên bỏ luật đó vẫn
  xanh. Các con số 12, 9, 8 và 7 trong mục này là lần chạy trước; lần chạy lại trên cây mới ở mục 17.8.
- **Cố ý làm hỏng phần cuộn theo truyện:** 9 cách (huy hiệu không được báo tên đã lên bao nhiêu; truyện ngắn phải kéo xa
  hơn 60; sau Skip vẫn còn chỗ cuộn thừa; phần đầu thấp hơn huy hiệu; phần đầu có chỗ cuộn riêng bên trong; truyện đứng trước
  phần đầu; xoay máy mà huy hiệu không theo; huy hiệu không bị cắt; cắt sai chỗ). Cả 9 làm test đỏ; cách "phần đầu có chỗ
  cuộn riêng" lần đầu không đỏ, nên em sửa phép kiểm "chỉ một chỗ cuộn" cho đếm từ tên.
- **Cố ý làm hỏng phần máy tính bảng:** 8 cách (chữ truyện không to lên; to lên cả ở điện thoại; to lên cả màn ngang; to
  quá 21; khung truyện vẫn 52%; khung 40% cả ở máy nhỏ và điện thoại; tên không lớn theo; tên dài không lớn theo). Cả 8 làm
  test đỏ.
- **Cố ý làm hỏng phần máy tính bảng cầm ngang:** 7 cách (chữ không lên 21; máy tính bảng nhỏ cũng tính là lớn; điện thoại
  cũng tính là lớn; khung vẫn giữa màn; khung hết chiều cao cả ở máy nhỏ; màn chơi không báo cho khung truyện; tên không lớn
  theo). Cả 7 làm test đỏ.

### 17.6 Chưa kiểm được

- Máy thật: chưa ai thử nút menu, màn hoàn thành mới và phần đầu cuộn theo truyện trên A23.
- Máy tính bảng thật: chưa có; mọi số máy tính bảng là ảnh dựng với thanh hệ thống giả định (24 trên, 48 dưới).
- Phím Back của Android trên máy thật (đã kiểm bằng test, chưa trên máy).

### 17.7 Kết quả chạy tại chỗ

Trên main `cc8e1853` (đã nằm trong nhánh), sau các sửa ở mục 17.8: `flutter analyze` sạch; cả bộ 1677 phép thử đạt (890
test khác, không đổi, cộng 787 của màn vintage); 787 phép thử này đạt thêm ở một thứ tự ngẫu nhiên (seed 24122026);
`tool/verify_tests_lock.sh`, `tool/test_verify_tests_lock.sh` và 41 cổng tĩnh đạt. Đầu `harness/tests.lock` lên 189 dòng vì
một file test mới của đợt 13 (`vintage_tablet_side_test.dart`); các file khác chỉ là file test của chính PR này.

### 17.8 Sửa theo các bản soát ở máy, đêm 24 rạng 25/12 (bản `fa2f1f2`, rồi `b9d3d27d`)

Hai bản soát chạy trên bản ở máy, chưa đẩy: bố cục, chữ, ảnh, tài liệu (nhóm B) và test, cổng, khoá test (nhóm C) do
một nhóm người soát, người soát C báo giữa chừng máy đổi mô hình; logic chơi, lưu ván, đồng hồ và công tắc (nhóm A) do hai
người soát khác. Bản sửa (`b9d3d27d`) được soát lại ở máy ngày 25/12 bởi phiên điều hành, không độc lập với lần soát
trước: không còn lỗi phải sửa; ba
việc nhỏ làm thêm (luật máy tính bảng lớn chung cho hai PR, chữ trong comment, test xoay máy khi mảnh cuối đang bay). Mục
này là việc em làm theo các phát hiện, mỗi điều đã kiểm lại trước khi sửa.

- **Hộp menu, chạm lạc (soát B 1.1, soát A A.1 đến A.4).** Chạm đúp "Restart" ở chữ máy từ 1,2 xoá ván, vì câu hỏi đẩy nút
  "Restart" xác nhận xuống dưới ngón tay; lỡ bấm "Restart" rồi bấm vào chỗ "Keep Playing" vừa nằm xoá ván ở mọi cỡ chữ, cả
  vài giây sau; chạm đúp "Settings" đổi Theme hoặc Keep screen on; chạm đúp "Keep Playing" thì cú thứ hai đặt mảnh đang
  chọn; một ngón giữ nút menu trong khi ngón kia đặt mảnh cuối thì hộp mở đè lên truyện. Đã tái hiện cả năm. Sửa:
  - Câu hỏi "Start this puzzle again?" đứng đúng chỗ của "Back to Home" và cao bằng nó (đo như dòng đó được dựng, cùng bề
    rộng và cỡ chữ; câu hỏi một dòng, nhỏ lại nếu không vừa), rồi "Keep Playing" đúng chỗ cũ, rồi "Restart". Thứ tự là em
    chọn, ghi ở 17.3 điểm 8.
  - Hộp không nhận chạm khi vừa mở, vừa đổi nội dung (câu hỏi, Settings) hay vừa đóng, cho tới khi không có chạm nào trong
    một khoảng chạm đúp (300 ms, `menuSwapQuiet`); máy đọc màn hình cũng chờ khoảng đó trong hộp. Vừa đóng thì cả màn chờ.
  - Menu không mở trên màn hoàn thành (`_openMenu`).
- **Cột tên màn ngang (soát B 1.8):** không còn chừa 56 dp cho nút Restart đã bỏ; tên bắt đầu ngay dưới nút menu. Tính trên
  125 tên của game (bàn bằng hàm bố cục, chữ đo bằng phông của game trong test, chưa chạy trên máy), trước → sau: 568 × 320 bàn nhỏ nhất 40,4% → 51,8% (chữ 1,35: 40,4% → 48,2%), tên dưới 17
  2 → 0 (chữ 1,35: 3 → 0), tên bị cắt 2 → 0; 640 × 360 bàn nhỏ nhất 68,2% → 71,2% (chữ 1,35: 62,2% → 71,2%); A23 ngang bàn
  không còn phải nhường (trước nhỏ nhất 99,1%, chữ 1,35: 94,2%). Ở cả 384 × 729, A23 dọc, A23 ngang, 640 × 360 và 568 × 320,
  chữ thường và chữ 1,35, cả 125 tên hiện đủ, không tên nào vẽ dưới 17 (cỡ hiện ra; ở chữ 1,35 cỡ chữ từ 12,6 sp, mục 17.10). Ảnh `cot-ten-ngang-truoc-sau.jpg` (thư mục chung).
- **Luật máy tính bảng lớn (soát B 2.2, rồi lần soát lại):** máy tính bảng lớn là cửa sổ có cạnh ngắn từ 700 và cạnh dài
  từ 1000, dọc và ngang như nhau, nên một máy không đổi loại khi xoay (`VintageLayout.isLargeTablet`). Một luật cho cả PR
  #205 và trang nháp PR #208, do phiên điều hành chốt theo lần soát lại. So với `fa2f1f2`: điện thoại gập mở ra 673 × 841
  khung truyện 657 × 308 (40%) → 657 × 400 (52%), tranh 449 → 357; 841 × 673 chữ 21 trong khung 370 × 601 → chữ 16 trong
  370 × 370 như điện thoại; 852 × 883 cũng không phải máy tính bảng lớn (cạnh dài dưới 1000): khung truyện dọc 52% như
  điện thoại, nhưng chữ truyện dọc vẫn lớn theo bề ngang khung, 21 và tên 26/22 (đính chính đợt 15, mục 17.11); cầm
  ngang (883 × 852) chữ 16 như điện thoại. 768 × 1024, 1024 × 768 và 753 × 1205 vẫn là máy tính bảng lớn
  cả hai chiều (bản `b9d3d27d` từng xếp 768 × 1024 và 1024 × 768 như điện thoại: tranh nhỏ đi mà không được gì; 753 × 1205
  khi đó dọc là thường, ngang là lớn). 600 × 960, 960 × 600, điện thoại, và 800 × 1280, 1280 × 800, 1366 × 1024 không đổi.
  *Đợt 20: các luật cỡ của đợt 20 dùng một lớp khác: cửa sổ có cạnh ngắn từ 600 (máy gập và tablet, `8081170422` D). Lớp
  máy tính bảng lớn ở đây nay chỉ còn chọn cỡ chữ truyện và cho khung truyện cầm ngang chạy hết chiều cao; khung truyện dọc
  của 673 × 841 và 852 × 883 không còn 52% (mục 17.16).*
- **Phím Theme đang chọn (soát B mục 3):** nền đồng đậm, chữ kem trên đó tương phản 6,3:1 (trước 3,6:1), viền đồng; cao 48
  (trước 44).
- **Tên bị ngắt giữa chữ trong khung truyện (soát B mục 3):** cỡ tên nay là cỡ lớn nhất giữ được số dòng mà mọi chữ nguyên;
  không cỡ nào được thì như cũ. Sửa được ít: đo trong test 125 tên bằng phông của game, tên có chữ bị ngắt (không tính ngắt sau gạch nối)
  640 × 360 chữ 1,15: 12 → 9, chữ 1,35: 20 → 19; 568 × 320 chữ thường 15 → 15, chữ 1,35 40 → 40; A23 dọc và ngang chữ 1,35
  2 → 2; 841 × 673 chữ 1,35 2 → 2. Còn lại cho Paul (mục 17.9).
- **Chữ đậm của Android (soát B mục 3, nghi ngờ):** đúng là lỗi. Máy bật "Bold text" thì tên được đo ở nét 600 mà vẽ ở nét
  900: trên 12 tên dài nhất, màn chơi cắt tên ở A23 ngang (1 tên, chữ 1,35: 3), 640 × 360 (2; 4), 568 × 320 (6; 6), và màn
  dọc A23 tràn chỗ (4; 8 lỗi bố cục). Nay mọi phép đo tên (màn chơi dọc, ngang, khung truyện) đo theo nét thật vẽ
  (`VintageTextMeasure.drawn`): 0 ở mọi máy và cỡ trên.
- **Code chết:** bỏ `VintageGlyph.back`, `.restart` và nét vẽ của chúng; chú thích cũ còn nói Back và Restart đã sửa.
- **Test:**
  - Sửa ba test không bắt được lỗi: VLN-09 tìm chữ truyện bằng chính nội dung truyện (soát B 1.2); FS100-06 kiểm huy
    hiệu sau "Play again", truyện đã cuộn (1.3); VRB-04 thêm tranh 215:100 và 60:100, dọc và ngang (1.4).
  - Thêm: VTB-07 (chạm đúp Restart và Settings, A23 dọc và ngang, chữ 1, 1,2, 1,35 và 2); VTB-08 (lỡ bấm Restart rồi bấm
    chỗ "Keep Playing" sau 0,1, 0,5 và 2 giây, A23 dọc, ngang và 800 × 1280, bốn cỡ chữ; "Keep Playing" đúng chỗ cũ; chạm
    đúp "Keep Playing", "Done" hay ngoài hộp không đặt mảnh; chạm lúc hộp vừa mở không làm gì; menu không mở trên màn hoàn
    thành); VTB-05 lúc nút menu đang mờ đi (120 ms sau mảnh cuối: máy đọc màn hình không đọc "Menu", chạm không mở gì) và
    tên đọc của hộp ("Start this puzzle again?", "Settings"); VLN-03 sàn 40% (tên dài hơn mọi tên của game); VLN-12 khung
    thấp dưới 300 giữ tên một dòng, và chữ không bị ngắt khi cỡ nhỏ hơn giữ được; VLN-13 chữ đậm; phím Theme (cao, màu,
    tương phản); luật máy tính bảng lớn mới trong `vintage_layout_test.dart` (danh sách máy, và mọi cỡ từ 560 tới 1500, dọc
    và ngang, có và không có thanh hệ thống, cùng một kết quả), VTS-02 và VTS-03; FS100-07 (phép thử của lần soát lại:
    xoay máy 0 tới 1000 ms sau mảnh cuối, chạm hay kéo, A23 và máy tính bảng, bật và tắt giảm chuyển động: luôn tới màn
    hoàn thành, đúng một lần).
  - Phép kiểm F1 đến F4 của người soát A (`A1-21_test.dart`): F1, F3, F4 xanh như đã viết; F2 xanh khi chờ hết khoảng
    chặn sau "Done" (bản viết mở lại menu 100 ms sau "Done", lúc màn vừa đóng hộp và đang chờ). F5 đến F8 thuộc mục 17.9,
    chưa sửa, vẫn đỏ.
- **Cố ý làm hỏng code, chạy lại trên cây này**, mỗi lần một chỗ, chạy các file test liên quan: 30 cách cũ và mới (tên dưới
  chữ truyện; huy hiệu không về chỗ sau Play again; tranh hoàn thành theo hình bàn; bỏ sàn 40%; khung thấp vẫn hai dòng;
  nút menu lúc mờ đi còn đọc được; câu hỏi không có tên đọc; mốc 600 dọc; bỏ bề rộng tối thiểu khung ngang; cột tên giữ chỗ
  Restart; phím Theme 44 và màu cũ; Back to Home không làm gì; Restart không hỏi; nút menu còn nhận chạm ở 100%; tranh dưới
  thanh trên cũ; tên về 15; phím Back bị chặn ở 100%; huy hiệu về chỗ cũ; phần đầu không chừa chỗ cho huy hiệu; bảy cách cho
  máy tính bảng; tắt chặn chạm của hộp; không báo phần đầu đã cuộn bao nhiêu; cho phép ngắt giữa chữ), 2 cách cho chữ đậm
  và 5 cách cho hộp menu (thứ tự cũ, bỏ chặn lúc vừa đóng, bỏ chặn lúc vừa mở, menu mở được trên màn hoàn thành, câu hỏi
  không cao bằng dòng "Back to Home"). Cả 37 làm test đỏ. Sau lần soát lại, 3 cách cho luật máy tính bảng lớn (cạnh ngắn
  về 600; bỏ cạnh dài; màn dọc theo luật cũ): cả 3 đỏ.

### 17.9 Từ hai bản soát: để Paul quyết, và biết mà để sau

Để Paul hoặc James quyết, em không dựng:

1. Menu trong ván trái MENU-1 §3 (17.3 điểm 8; erratum của phòng build thêm ở `fbabf61`, sửa tới `141a5a59`, chờ soát và §0).
2. Sau Skip trên điện thoại tên có thể đã cuộn khuất (17.3 điểm 10).
3. Test, code và khoá test của đợt 13 do cùng một phiên viết và nằm trong cùng một commit, trái `harness/MUSE_STEPS.md`
   (test viết và khoá trước, bởi phiên khác). Cần code owner duyệt.
4. Kho công khai nêu tên và số đo của game "puffies." ở mục 9. Không thấy hình, màu hay code nào bị chép; giữ hay bỏ tên là
   quyền của anh.
5. Các chỗ lệch tài liệu chưa kê: UI-3 §2.3 khi bật TalkBack, INSET-1 §2.2(b) lề dưới nút, khoảng cách nút 8 so với
   `spacing_min_dp` 12, PLAY-1 §0.4 màn chia đôi (bàn còn 32 dp ở 384 × 428).
6. Tranh co lại rồi mới nở ra ở cảnh mở tranh (17.3 điểm 11, dải khung hình `mo-tranh-khung-hinh.jpg`).
7. Tên bị ngắt giữa chữ còn lại ở máy nhỏ và chữ to (17.8): hai cách có thể chọn, chữ của tên chạy hết bề rộng dưới huy
   hiệu, hoặc cho một chữ quá dài nhỏ hơn 18.
8. Từ soát logic: gợi ý hồi lại 3 khi thoát ra vào lại (*đợt 22 sửa: đã làm trong #205, không chờ #192 và #196 nữa; số
   gợi ý đi theo ván dở, mục 17.18. Câu cũ ở đây ghi VGR-07 và FS100-06 ghim điều ngược với PLAY-1 §2.12; câu đó sai: hai ca
   chỉ kiểm Restart và Play again cho ván mới có 3 gợi ý, đúng §2.12, nên giữ nguyên*); "Next painting" sau tranh free cuối của chủ đề mở thẳng cửa hàng, không báo trước (khớp lời chat, chỉ cần
   ghi nhận); phím Back của Android ở câu hỏi và Settings đóng cả hộp, không lùi về menu (an toàn); bấm Skip sớm khi truyện
   dài thì hiệu ứng huy hiệu lúc đủ mảnh cuộn đi mất (PLAY-1 §2.20(D)(2)); xoay máy thì khay giữ chỗ cuộn theo điểm ảnh, không
   theo mảnh đang xem; đồng hồ ngầm dừng khi mở menu và tờ Sound, trái MENU-1 §0.5(1) (đã khai ở E3, E5); ván mới giải mã
   tranh hai lần, PLAY-1 §2.13(A) và §2.10 nói khác nhau, chưa đo trên A23.

Biết mà để sau (nhỏ, chưa sửa):

- "Next painting" không xét level (`app.dart`): nay cả 125 tranh đều level 1 nên không ai gặp; ngày có tranh level 2, người
  đã mua sẽ bị đưa vào trang bán đúng gói họ đang có. Nên sửa trước bản cập nhật lớn 5 chủ đề nếu dùng level 2.
- Tờ Sound đang mở thì máy đọc màn hình vẫn dời được mảnh (đồng hồ đứng).
- BT-12: xoay máy trong 260 ms sau khi đặt mảnh, mảnh trong khay lệch rồi trượt về. DND-05-08: nhấc mảnh lúc khay đang dồn
  chỗ, mảnh nhảy rồi mới theo ngón.
- Bật Reduce Motion lúc đang đọc truyện thì mũi tên vẫn nhún.
- Cuộn khay thì nền và huy hiệu vẽ lại mỗi khung hình (chưa đo trên A23).
- Lưu lúc rời màn chậm khoảng 0,45 giây; kệ có thể hiện "88%, Continue" cho tranh vừa xong nếu máy ghi chậm, tự đúng lần
  tải sau (màn chơi hiện tại cũng vậy).
- Không gì cảnh báo nếu dựng bản phát hành có bật công tắc: nên thêm một dòng vào danh sách phát hành.
- Khoảng chặn 300 ms của hộp menu (lần soát lại): vừa đóng hộp mà kéo mảnh ngay thì cú kéo đó không ăn, phải kéo lại; bấm
  Restart hai lần cách nhau hơn 300 ms thì vẫn chơi lại từ đầu, vì đó là hai lần bấm có chủ ý vào cùng chữ "Restart".
- Mã test VTS-01, VTS-02 trùng ở hai file; 5 MB ảnh trong nhánh, nhiều ảnh của các đợt cũ; `run_gates.sh` (ngoài kho)
  nay trả mã lỗi khi có cổng hỏng.

### 17.10 Đợt 14 (25/12/2026): đối chiếu bản soát `8049280784` (head `5bc1fc4d`, 11 mục)

Bản soát trên GitHub của phòng Game design (CHỈNH, 11 mục, soát viên tính bằng awk, không chạy test), cùng hai đính chính
`8049705659` và `8049725120`. Đối chiếu với cây `b5fa95ef` (đợt 13, chưa đẩy lúc soát), đo bằng phông thật trong test.

| Mục | Ở `b5fa95ef` | Đợt 14 |
|---|---|---|
| 01 tên dài trong khung truyện ở 15 | Đã sửa: nhỏ nhất 18 (`leastTitleSize`), theo lời chat 12:01 và "Ok nhé" 12:26 (24/12). VLN-01, VLN-09. | — |
| 02 tên màn chơi 12,6 sp khi chữ máy to | Theo lời chat 10:23 "Nếu v thì cho cỡ chữ nhỏ đi nhé" (trả lời câu tên dài 7 dòng khi máy để chữ to); khác mốc `8009455554` mục 3 (8:26, 17 sp). | Không đổi; chờ chọn. Số ở dưới. |
| 03 bàn nhường tới 60% | Theo lời chat 9:50 "Ok cho nhỏ hơn 10% đi"; sàn 40% và cách tính theo cạnh là em chọn. | Không đổi; chờ chọn. *Đợt 15: người dùng xác nhận (`8050884949` mục 2; đợt 19 bỏ `8051139448`, ghi nhận về tên trong khung truyện).* |
| 04 Restart sau khi ghép xong | Đã sửa: không còn nút trên; menu không mở trên màn hoàn thành (`_openMenu`). VTB-08. | — |
| 05 màn ngang chữ to: tên dưới 17 sp dù cột còn chỗ | Còn thật: bề rộng hẹp được thử ở cỡ nhỏ nhất (12,6 sp), không ở 17. | Đã sửa (`_LandscapeName`). VLN-15. |
| 06 phần đầu khung truyện che dòng cuối của tên | Đã sửa: phần đầu cuộn theo truyện (lời 12:50 và 1:32). VLN-04, VLN-05 (A23 ngang chữ 1,35: ba nút đủ, mọi dòng của tên kéo tới được). Không còn phải chọn giữa cuộn và chữ dưới 17. | — |
| 07 bỏ khối tên ở trên màn hoàn thành | Theo lời chat 10:43 (24/12); Paul chưa ghi nhận. | — |
| 08 ghi nhận và tài liệu lệch code | Mục 17 viết lại ở đợt 13. | Sửa thêm các dòng còn lệch: 12.2, 13 (mục 8.5 điểm 5), 15.4, 16.1, 16.2, 16.4, 17.1, 17.8. |
| 09 PR205-06 và PR205-07 | PR205-07 (erratum) là việc của phòng build (`8008869064` mục 4). PR205-06: bảng dưới. | R9-DOC-02 và DLT-06 sửa chữ. |
| 10 màn dọc, tranh ngang tính chỗ tên theo bàn vuông | Còn thật. | Đã sửa (`wideSlack` trong bố cục dọc). VLN-14. |
| 11 mục 16 và chú thích nói sai code | Còn: mục 16.1 ("chỗ duy nhất dưới 17", PR205-03), chú thích bố cục và màn chơi còn tả nút lùi, Restart, hộp Restart. | Đã sửa. |

**Số mục 02** (bàn vuông, cả 125 tên; bàn tính bằng hàm bố cục, chữ đo bằng phông của game trong test, chưa
chạy trên máy). Ở chữ máy 1,35 cỡ chữ nhỏ nhất của tên ở màn chơi là
17 × 17 / 22,95 = **12,59 sp**, hiện ra 17 dp. Số tên dưới 17 sp / số tên ở đúng 12,59 / bàn nhường nhiều nhất:

| Màn | Chữ thường | Chữ máy 1,35, `b5fa95ef` | Chữ máy 1,35, đợt 14 |
|---|---|---|---|
| A23 dọc 384 × 729 | 0 / 0 / 18,9% | 81 / 62 / 20,3% | 81 / 62 / 20,3% |
| A23 dọc có thanh, 384 × 856 | 0 / 0 / 0% | 13 / 2 / 2,8% | 13 / 2 / 2,8% |
| A23 ngang 784,7 × 359,8 | 0 / 0 / 0% | 37 / 6 / 0% | 18 / 0 / 0% (nhỏ nhất 13 sp) |
| Ngang có thanh, 856 × 384 | 0 / 0 / 0% | 35 / 6 / 0% | 18 / 1 / 0% |

Ở chữ thường không tên nào dưới 17 sp. Bàn nhường tính theo cạnh, so với tên ngắn; 18,9% theo cạnh là khoảng 34% theo
diện tích. Hai tên Hokusai là hai ca bàn nhường nhiều nhất ở 384 × 729.

**Số mục 10** (47 tranh ngang trong 54 tranh `full`, tên thật, hình thật; tính trong test như mục 02, chưa chạy trên
máy). Bàn không đổi ở cả 54 tranh. Số tên dưới
cỡ lớn nhất (21) ở chữ thường / số tên dưới 17 sp ở chữ 1,35, trước → sau: 384 × 729: 27 → 1 / 28 → 2; 384 × 856 có thanh:
1 → 0 / 2 → 0. Bảy tranh dọc không đổi. Tên vẫn đứng đúng chỗ như trên bàn vuông (khoảng hạ xuống tính theo bàn vuông);
chỗ của bàn ngang chỉ cho tên cao thêm.

**PR205-06, các mục cũ của `8009676665` ở head này:**

| Mục | Trạng thái |
|---|---|
| BT-02 VGR-07, FS100-06 ghim bấm Gợi ý không lưu | Còn; sửa cùng lúc nối lưu số gợi ý, sau #192 và #196 (lời 23/12 "Chờ PR 192 và 196"). *Đợt 22: lưu đã làm (mục 17.18). Hai ca này chỉ kiểm Restart và Play again cho ván mới có 3 gợi ý, đúng §2.12, nên giữ nguyên; ca rời ván, tắt app, ván cũ, số hỏng là test mới.* |
| BT-04 VTS, VMO đo số painter tự báo | Còn. |
| BT-05 test viền chỉ đo độ sáng; nét đứt chỉ ở cạnh đáy trên tablet | Còn. |
| BT-06 hai ca "không lộ đáp án" không so hình ô đúng với ô sai | Còn. |
| BT-07 vùng mũi tên, thanh cuộn, nút Gợi ý hết lượt không có ca điểm ảnh | Còn một phần. |
| BT-08 phần lớn ca chỉ chạy sáng, chữ 1,0 | Còn một phần (đợt 12, 13 thêm nhiều ca chữ 1,35 và tối cho tên và hộp menu). |
| BT-09 VMO-19 thiếu phép đo mảnh cuối bám bàn đang dời | Còn. |
| BT-11 A23 dọc của harness 384 × 729 | Còn một phần: VPN, VRB, VLN-04/05/06/13/14 chạy thêm 384 × 856 có thanh. |
| BT-12 xoay máy trong 260 ms sau khi đặt mảnh | Còn (mục 17.9). |
| DND-05-08 nhấc mảnh khi khay còn dồn chỗ | Còn (mục 17.9). |
| R9-DOC-02 | Đã sửa chữ (mục 12.2). |
| DLT-03 đoạn cũ ở mục 12 tả ngược quyết | Chưa tìm ra đoạn bản soát chỉ (dòng 226 ở head cũ); chưa sửa. |
| DLT-06 2–5 khung hình | Đã ghi số của bản soát (mục 8.5 điểm 5); chưa đo lại. |
| MOTION-PIN-07 test khoá số chuyển động | Chờ Paul thử trên A23. |
| C-TEST-06 test do cùng phiên viết và khoá | Vẫn vậy; kết quả chạy ở mục 17.7 và dưới đây. Cần code owner duyệt. |

**Test đợt 14** (do chính phiên viết code viết và khoá, không độc lập, cần code owner duyệt): VLN-14 (4 ca: 384 × 729 và
384 × 856 có thanh, chữ 1 và 1,35; 47 tranh ngang: bàn như với tên ngắn, mỗi khe giữ ít nhất khe nhỏ nhất, tên dưới 21
chỉ khi không còn chỗ) và VLN-15 (2 ca: A23 ngang và 856 × 384 có thanh ở chữ 1,35: tên vừa cột ở 17 thì không dưới 17).
Cố ý làm hỏng code, mỗi lần một chỗ, cả 5 làm test đỏ: thử bề rộng hẹp ở cỡ nhỏ nhất như cũ; bỏ phần bàn ngang khỏi chỗ
còn lại; không tính bàn ngang ở đâu cả; cho bàn ngang thêm 30 dp không có thật; cho tên hạ xuống theo chỗ của bàn ngang
(tên đổi chỗ giữa các tranh, VRB-01 đỏ).

**Cho phòng build khi chạy bản thật:** màn mới chỉ có khi dựng với `--dart-define=PAPERFOX_VINTAGE_PLAY=true` (mặc định
tắt). Cần thử trên A23 thật: cảm giác hút và nhấc mảnh (các số đang khoá), tiếng lúc nhả, chặn chạm 300 ms quanh hộp menu,
tên dài ở chữ máy to (1,35) dọc và ngang, bàn nhỏ lại với hai tên Hokusai, màn hoàn thành và phần đầu cuộn theo truyện,
xoay máy lúc đang đọc truyện, nút Back của Android ở hộp menu.

### 17.11 Đợt 15 (25/12/2026): sửa theo bản soát `8051838967` (head `5262fa39`, 10 mục)

Nguồn: bản soát `8051838967` của phòng Game design (CHỈNH, 10 mục PR205C-01 tới 10; soát viên tính bằng awk, không chạy
test). Người dùng trả lời năm gợi ý của phiên điều phối trong chat chính, 25/12/2026 12:19 trưa (ghi nhận `8052005632`): giữ menu 3 gạch; máy tính
bảng lớn giữ chữ truyện 21, tên 26 và 22; màn rất nhỏ bỏ dòng chủ đề để tên hiện đủ; ở chữ máy lớn nhất tên trong khung
truyện to theo chữ máy, chỉ thu khi có chữ bị gãy; tên dài là tên hơn hai dòng ở 21, thu tới 18, mọi máy như nhau. Lời
chat, chưa phải §0; điều phối ghi nhận ở issue #2: `8051988238` (menu), `8052005632` (năm câu trả lời), `8052178511`
(cách hiểu, tỉ lệ máy tính bảng, luật dấu gạch dài, space_1_16 giữ 21), `8052304288` (công thức và bảng cầm dọc). Mọi số
dưới đây đo bằng phông thật của game trong test, cả 125 tên.

| Mục | Đợt 15 |
|---|---|
| 01 (cao) tên bị cắt hoặc dưới 17 ở cửa sổ rất nhỏ | Đã sửa. Màn dọc: tên cùng dòng chủ đề được lấy cả khe dưới; vẫn thiếu thì dòng chủ đề bỏ, khe còn 2 (`portraitNameGapTight`), tên không hạ xuống, dòng khít lại (1,1 → 1,0). Màn ngang: vạch, chủ đề, số mảnh bỏ, tên lấy cả cột, dòng khít lại (1,12 → 1,0); một chữ rộng hơn cột ở cỡ nhỏ nhất thì gãy trong chữ chứ không nhỏ dưới 17. VLN-17. |
| 02 menu 3 gạch | Giữ như đang dựng: lời 24/12 10:28 sáng (bản nháp), 11:27 sáng ("Cỡ 17 3 gạch"), 25/12 12:19 trưa. Paul chưa ghi nhận; erratum PLAY-1 §2.20 và MENU-1 là việc của phòng build. |
| 03 tên trong khung truyện bị kẹp ở 1,35 | Đã sửa: tên theo chữ máy tới cùng như truyện; 21 tới 18 để giữ hai dòng; hơn hai dòng ở 18 thì 18, bao nhiêu dòng cũng được; chỉ nhỏ hơn 18 khi một chữ sẽ bị gãy, không nhỏ hơn chữ truyện vẽ ra. VLN-19. |
| 04 máy tính bảng lớn | Giữ (lời 24/12 7:28 tối "Làm cả hai", 10:40 tối "21 cho tablet lớn"; 25/12 12:19 trưa). Mốc 700 và 1000 dp là phòng Duet chọn. Bảng cầm dọc ở dưới, kiểm lại bằng VLN-18. |
| 05 mô tả PR | Viết lại sau khi đẩy. |
| 06 BT-12, DND-05-08 | Đã sửa: xoay máy lúc khay đang dồn thì các mảnh đáp ngay chỗ mới, không trượt từ chỗ cũ; nhấc mảnh lúc khay đang dồn thì mảnh lên từ đúng chỗ đang vẽ (`_slotDrawn`). Chỗ chạm vẫn là chỗ cuối, như VTS-01. VTS-04, VTS-05: đỏ trước khi sửa (4 ca, lệch 93 tới 108 dp), xanh sau. |
| 07 số cũ ở mục 16 | 1200 → 1150 ms (17.1); bảng 16.2 ghi rõ là số đợt 12, số mới ở bảng dưới, có dòng 720 × 360; nguồn `8050884949` và `8051139448` cho sàn 40% và cỡ 17 nhìn thấy (16.1, 16.3, 17.10). Số 52,2% không thấy trong tài liệu ở `5262fa39` (568 × 320 ở 17.8 đã ghi 51,8%). |
| 08 chú thích và tên ca test cũ | Sửa chú thích tên màn dọc ("trên một dòng"), tên ca VLN-02 ("dưới Back và Restart"), VLN-12 (một dòng), VGR-07 ("trong hộp"), chú thích VST, WF-04, VPN và harness ("hộp Restart"). |
| 09 dấu gạch dài | Đã sửa: một dòng được xuống trước hay sau dấu gạch dài (`VintageTextMeasure.unbreakable`); bề rộng cột ngang vẫn chọn theo cả chữ như trước, nên không tên nào nhỏ đi. VLN-16. |
| 10 tài liệu phát hành và CI | Việc của phòng build; đợt này không đổi `ci.yml` hay tài liệu phát hành. |

**Màn chơi, cửa sổ rất nhỏ** (số tên bị cắt / số tên hiện ra dưới 17, ở chữ máy 1 · 1,35 · 2; `5262fa39` → đợt 15; ở
mọi dòng bàn còn ít nhất 40%):

| Cửa sổ | `5262fa39` | Đợt 15 |
|---|---|---|
| 320 × 533 | 0 · 2 · 2 / 0 | 0 / 0 |
| 320 × 568 có thanh (24, 48) | 2 · 2 · 2 / 0 | 0 / 0 |
| 320 × 569 có thanh | 2 · 2 · 2 / 0 | 0 / 0 |
| 533 × 320 có thanh (24, trái 48) | 0 · 2 · 2 / 3 · 3 · 3 | 0 / 0 |
| 568 × 320 có thanh | 0 / 1 · 2 · 2 | 0 / 0 |
| A23 chia đôi, dọc 384 × 428 (không thanh; có thanh 27) | 3 · 16 · 16; 16 · 16 · 16 / 0 | 0 / 0 |
| A23 chia đôi, ngang 424 × 384 có thanh (24, 16) | 0 · 2 · 2 / 29 · 29 · 29 | 0 / 0 |
| A23 chia đôi, ngang 400 × 384 có thanh 24 | 0 · 2 · 2 / 35 · 35 · 35 | 0 / 0 |
| A23 chia đôi, ngang 392 × 360 | 0 · 2 · 2 / 44 · 44 · 44 | 0 / 0 |
| 384 × 380 có thanh 27 (cửa sổ em tự đặt) | 0 · 2 · 2 / 51 · 52 · 52 | 0 / 2 · 2 · 2 |
| 720 × 360 | 0 / 0, bàn nhường nhiều nhất 16,8% (đợt 12) | 0 / 0, nhiều nhất 6,7% |
| 568 × 320 | 0 / 0 | 0 / 0, nhiều nhất 44,7% (chữ 1,35: 51,8%) |

- Ở cửa sổ chia đôi, bàn chỉ còn 12 tới 36 dp (sàn 40% của một bàn vốn đã nhỏ); cột tên ngang chỉ 89 tới 115 dp, nên vài
  chữ Latin dài gãy trong chữ (ví dụ "(Minob / ugawa"). Ở 384 × 380 có thanh 27 (cao dùng được 353, nên xếp ngang), hai tên
  Hokusai dài nhất cần 306 dp ở cỡ 17 trong cột cao 275: hai tên đó còn 16 (chữ 1) và 16,2 hiện ra (chữ 1,35). Không cắt.
- *Đợt 16 sửa câu này (bản soát `8054849581`, D-05): trước đây ghi dòng chủ đề chỉ bỏ ở 533 × 320 có thanh (2 tên), sai.*
  Đếm lại bằng test, cả 125 tên, chữ máy 1 · 1,35 · 2: 533 × 320 có thanh 2 · 2 · 2; 568 × 320 có thanh 1 · 2 · 2; A23 chia
  đôi dọc 384 × 428 không thanh: 2 · 2 · 2, có thanh 27: 2 · 3 · 3; A23 chia đôi ngang 424 × 384 có thanh (24, 16):
  27 · 27 · 27, 400 × 384 có thanh 24: 34 · 34 · 34, 392 × 360: 43 · 43 · 43; 384 × 380 có thanh 27: 50 · 51 · 51. 360 × 640, 390 × 844,
  412 × 915, 320 × 533, 320 × 568 và 320 × 569 có thanh, 640 × 360, 720 × 360, 568 × 320, 768 × 1024, 852 × 883: không tên
  nào. A23 dọc, dọc có thanh và ngang: không tên nào (VLN-17). Các cửa sổ chia đôi khác ở mục 17.12.
- So với `5262fa39` trên 33 cửa sổ, 3 cỡ chữ: không tên nào nhỏ đi, không bàn nào nhỏ đi. A23 dọc (384 × 729 và 384 × 856
  có thanh): giống hệt ở cả ba cỡ chữ.

**Khung truyện** (cỡ tên theo sp: số tên ở mỗi cỡ; số tên có chữ gãy giữa chữ; `5262fa39` → đợt 15):

| Màn | Chữ máy 1 | Chữ máy 1,35 | Chữ máy 2 |
|---|---|---|---|
| A23 dọc 384 × 729 | không đổi | không đổi | cả 125 ở cỡ chữ truyện (34 vẽ ra) → 21: 40, 19: 5, 18: 65, 17: 15; gãy 10 → 10 |
| A23 ngang | không đổi | không đổi | cả 125 ở 32 vẽ ra → 21: 36, 20: 1, 19: 3, 18: 64, 17: 3, 16: 18; gãy 14 → 14 |
| 568 × 320 (khung dưới 300 cao) | 21: 11, 18: 111 → 21: 40, 18: 67, 17: 1, 16: 14; gãy 14 → 7 | gãy 39 → 30 | gãy 84 → 84 |
| 640 × 360 | gãy 1 → 0 | gãy 19 → 14 | gãy 41 → 41 |
| 320 × 533 (khung dưới 300 cao) | 21: 28, 18: 89 → 21: 69, 18: 52 | gãy 7 → 0 | gãy 33 → 33 |
| 800 × 1280, 768 × 1024, 852 × 883, 1280 × 800 | không đổi | không đổi | tên to theo chữ máy (800 × 1280: 26 sp cho 94 tên, vẽ ra 52); không gãy |

- Soát viên ước tính bỏ kẹp thì A23 gãy 15 (dọc) và 19 (ngang); ở đây vẫn 10 và 14, vì tên nhỏ lại tới cỡ chữ truyện
  khi một chữ sẽ gãy.
- Ở chữ máy 1, tên dưới 18 chỉ có ở màn ngang hẹp (568 × 320: 15 tên, 16 hoặc 17 sp, để giữ chữ nguyên); trên A23 không có.

**Cầm dọc, cạnh ngắn từ 600 dp** (không vùng khuất hai bên): chữ truyện = làm tròn của (bề ngang màn − 47) / 36, trong
khoảng 17 tới 21; tên = làm tròn của 21 và 18 nhân (chữ truyện / 17). Bảng do phiên điều phối tính từ code; kiểm lại bằng
VLN-18 ở hai bên mỗi mốc, đúng cả:

| Bề ngang | Chữ truyện | Tên ngắn / tên dài |
|---|---|---|
| dưới 677 | 17 | 21 / 18 |
| từ 677 | 18 | 22 / 19 |
| từ 713 | 19 | 23 / 20 |
| từ 749 | 20 | 25 / 21 |
| từ 785 | 21 | 26 / 22 |

768 × 1024: chữ 20, tên 25 và 21. Máy gập 852 × 883 cầm dọc: chữ 21, tên 26 và 22; chỉ khung truyện 52% chiều cao là như
điện thoại (không phải máy tính bảng lớn: cạnh dài dưới 1000). Cầm ngang 883 × 852: chữ 16, tên 21 và 18, như điện thoại.
*Đợt 20: 852 × 883 cầm dọc nay theo luật máy gập: tranh bằng khung giấy lúc chơi, khung truyện là phần còn lại (352), không
còn 52% (`8081170422` B và D; mục 17.16).*

**Test đợt 15** (do chính phiên viết code viết và khoá, không độc lập, cần code owner duyệt): VTS-04, VTS-05 (khay);
VLN-16 (dấu gạch dài, 4 màn); VLN-17 (9 cửa sổ × 3 cỡ chữ, cả 125 tên: đủ chữ, hiện ra từ 17, bàn từ 40%, dòng số mảnh
đúng chữ; và A23 dọc, dọc có thanh, ngang ở chữ 1 và 1,35: dòng chủ đề luôn còn); VLN-18 (16 ca cầm dọc); VLN-19 (A23 dọc
và ngang chữ 2: tên ngắn vẽ ra 42; cả 125 tên theo luật mới, gãy không quá 10 và 14). Sửa ca của chính PR này: VLN-12 (hai
dòng ở mọi khung), cách VLN-01, VLN-04, VLN-05 kiểm cỡ tên (luật chữ nguyên, đo bằng hệ số chữ của chính tên), tên ca VLN-02,
VGR-07.

VTS-04 và VTS-05 đỏ trên code trước khi sửa. Cố ý làm hỏng code, mỗi lần một chỗ: dấu gạch dài (1), màn rất nhỏ (4: tên dọc
không bao giờ bỏ dòng chủ đề; tên ngang nhỏ dưới 17 khi chữ rộng; không thu khe; dòng tên ngang không khít), khung truyện (3:
kẹp lại 1,35; không thu khi chữ gãy; một dòng ở khung thấp), dòng số mảnh (1). Cả 9 làm test đỏ.

**Lỗi chính em gây ra rồi tự bắt được trong đợt:** khi thêm dấu gạch dài, một danh sách đặt tên `pieces` che mất số mảnh,
nên dòng dưới tên ở màn ngang hiện danh sách chữ thay cho "16 pieces". Bắt được nhờ soi ảnh; đã sửa trước khi đẩy, VLN-17
nay kiểm dòng đó đúng từng chữ.

**Chưa kiểm được:** máy thật (A23, chữ máy to, chia đôi màn); cỡ cửa sổ chia đôi của A23 là em ước theo thanh hệ thống, chưa
đo trên máy; phóng chữ phi tuyến của Android 14; chữ đậm của máy ở chữ 2 trong khung truyện. Dòng "LANDSCAPES · 16 PIEC…"
ở 320 × 533 chữ 1,35 bị cắt ở dòng chủ đề (không phải tên), có từ trước; chưa sửa vì không trong 10 mục.

### 17.12 Đợt 16 (25/12/2026): sửa theo bản soát `8054849581` (head `4032c411`, 11 điểm)

Nguồn: bản soát `8054849581` của phòng Game design (CHỈNH, 11 điểm D-01 tới D-11). Lời chat 25/12/2026 2:42 chiều "Ok e",
trả lời ba câu của bản soát qua phiên điều phối; điều phối ghi nhận ở issue #2 `8055136060`: (1) tên trong khung truyện
chỉ xuống dưới 18 khi có chữ bị gãy, không bao giờ nhỏ hơn chữ truyện, ở mọi cỡ chữ máy, giữ như code; (2) máy tính bảng
lớn giữ như code; (3) cửa sổ chia đôi: tên phải đủ, cả hai nửa của A23, chỉ miễn khi bàn nhỏ tới mức không chơi được, và
phòng build ghi rõ số đo cửa sổ được miễn. Lời chat, chưa phải §0. Mọi số dưới đây đo bằng phông thật của game trong test,
cả 125 tên, chữ máy 1 · 1,35 · 2.

| Điểm | Đợt 16 |
|---|---|
| D-01 (cao) nửa dưới A23 và 360 × 800 chia đôi cắt tên | Đã sửa nửa dưới A23. Gốc lỗi: ở 384 × 428 có thanh dưới 48 bàn đã ở sàn 40%, dòng chủ đề đã bỏ, khe đã còn 2, mà hai tên Hokusai dài nhất (`landscapes_1_10`, `landscapes_1_13`) vẫn cần khoảng 85 dp trong chỗ khoảng 78. Chỗ duy nhất còn lại mà không làm bàn nhỏ dưới sàn là hàng nhãn "Preview" và "Hint" (19 dp ở chữ 1). Nay, chỉ ở màn dọc và chỉ khi tên trơn vẫn không vừa, hàng nhãn nhường chỗ cho tên; bàn giữ nguyên cỡ; hai nút vẫn có tên cho máy đọc màn hình ("Preview", "Hint, 3 left"). Cách soát viên gợi ý (thêm cửa sổ vào VLN-17, chọn key theo `device.landscape`, bỏ hàng nhãn) đúng gốc: key phải theo cả cửa sổ vì layout chọn dọc hay ngang theo cả cửa sổ; nửa dưới A23 có vùng an toàn 384 × 380 (rộng hơn cao) nhưng vẫn xếp dọc. 360 × 800 chia đôi: được miễn, bàn không tên chỉ 0 tới 15 dp (bảng dưới). |
| D-02 (cao) tên khung truyện 16 tới 17 ở màn nhỏ cầm ngang | Giữ như code (`8055136060` câu 1). Thêm VLN-20: cả 125 tên ở 568 × 320, 533 × 320 có thanh và 640 × 360, ba cỡ chữ; tên dưới 18 chỉ khi một chữ của nó rộng quá dòng ở 18, rồi lớn nhất mà mọi chữ còn nguyên, không nhỏ hơn chữ truyện. |
| D-03 space_1_16 | Thêm ca vào VLN-16: "The Celestial Globe—Southern Hemisphere" trên A23 ngang ở 21, đủ chữ. |
| D-04 bảng mục 3 | Sửa dòng F1, F2 (menu 3 gạch, hộp bốn dòng, Sound trong Settings), H2 (tên khung truyện theo đủ cỡ chữ máy). |
| D-05 số tên mất dòng chủ đề | Sửa câu ở mục 17.11 bằng số đếm lại; các cửa sổ chia đôi khác ở bảng dưới. |
| D-06 mô tả PR | Sửa câu "luôn đủ chữ" và câu dẫn VLN-17 cho 400 × 384 (nay VLN-17 có cửa sổ này). |
| D-07, D-10 | Việc của phòng build; đợt này không đổi `ci.yml` hay tài liệu phát hành. |
| D-08 nguồn | Code, test và tài liệu dẫn thêm các ghi nhận `8051988238`, `8052005632`, `8052178511`, `8052304288` và `8055136060` bên cạnh lời chat. |
| D-09 chú thích, tham số `bare` | Sửa chú thích của `_blockHeight`, `leastHeight` (cỡ nhỏ nhất là 17 nhìn thấy ở mọi cỡ chữ máy, và nghĩa của `bare`), của `labelHeight` và `vintageLayoutFor`. |
| D-11 tên model trong commit | Commit đợt này không có dòng ghi tên model. Commit `4032c411` đã đẩy thì để nguyên (không viết lại lịch sử). |

**Cửa sổ chia đôi và cửa sổ nhỏ** (số tên bị cắt / số tên hiện ra dưới 17, chữ máy 1 · 1,35 · 2; `4032c411` → đợt 16;
"bàn không tên" là cạnh bàn nếu không có tên, ở chữ 1; "nhãn" là số tên mà hàng nhãn nhường chỗ):

| Cửa sổ | `4032c411` | Đợt 16 | Bàn không tên | Nhãn | Mất dòng chủ đề |
|---|---|---|---|---|---|
| A23 nửa trên, dọc 384 × 428 không thanh | 0 / 0 | 0 / 0 | 49 dp | 0 | 2 · 2 · 2 |
| A23 nửa trên, dọc 384 × 428 có thanh 27 | 0 / 0 | 0 / 0 | 32 dp | 0 | 2 · 3 · 3 |
| A23 nửa dưới, dọc 384 × 428 có thanh dưới 48 | 2 · 2 · 2 / 0 | 0 / 0 | 11 dp | 2 · 2 · 2 | 3 · 16 · 16 |
| A23 chia đôi ngang 424 × 384 có thanh (24, 16) | 0 / 0 | 0 / 0 | 85 dp | 0 | 27 |
| A23 chia đôi ngang 428 × 384 | 0 / 0 | 0 / 0 | 89 dp | 0 | 25 |
| A23 chia đôi ngang 400 × 384 có thanh 24 | 0 / 0 | 0 / 0 | 61 dp | 0 | 34 |
| A23 chia đôi ngang 392 × 360 | 0 / 0 | 0 / 0 | 53 dp | 0 | 43 |
| 390 × 844 chia đôi, 390 × 422 thanh trên 24 | 0 / 0 | 0 / 0 | 28 dp | 0 | 3 |
| 390 × 844 chia đôi, 390 × 422 thanh dưới 34 | 2 · 2 · 2 / 0 | 0 / 0 | 18 dp | 2 · 2 · 2 | 3 |
| 393 × 852 chia đôi, 393 × 426 thanh trên 24 hoặc dưới 24 | 0 / 0 | 0 / 0 | 30 dp | 0 | 3 |
| 412 × 915 chia đôi, 412 × 457 thanh trên 24 hoặc dưới 48 | 0 / 0 | 0 / 0 | 55 và 31 dp | 0 | 2 |
| 412 × 915 chia đôi ngang 457 × 412 có thanh (24, 16) | 0 / 0 | 0 / 0 | 118 dp | 0 | 14 |
| 433 × 412 có thanh 24 | 0 / 0 | 0 / 0 | 94 dp | 0 | 19 · 21 · 21 |
| 426 × 393 có thanh (24, 16) | 0 / 0 | 0 / 0 | 87 dp | 0 | 25 |
| **Miễn:** 360 × 800 chia đôi, 360 × 400 thanh trên 24 | 2 · 2 · 2 / 0 | 2 · 0 · 0 / 0 | 15 dp (9 ở chữ 1,35) | 2 · 2 · 2 | 3 |
| **Miễn:** 360 × 800 chia đôi, 360 × 400 thanh dưới 48 | 3 · 3 · 3 / 0 | 3 · 3 · 3 / 0 | 0 dp | 0 | 66 |
| **Miễn:** 360 × 780 chia đôi, 360 × 390 thanh trên 24 | 2 · 3 · 3 / 0 | 2 · 3 · 3 / 0 | 5 dp (0 ở chữ 1,35) | 2 · 0 · 0 | 3 · 66 · 66 |
| **Miễn:** 360 × 780 chia đôi, 360 × 390 thanh dưới 48 | 3 · 3 · 3 / 0 | 3 · 3 · 3 / 0 | 0 dp | 0 | 66 |
| **Miễn:** 800 × 360 chia đôi ngang, 400 × 360 có thanh (24, 16) | 0 / 1 · 1 · 1 | 0 / 1 · 1 · 1 (16 ở chữ 1) | 61 dp | 0 | 34 |
| **Miễn:** 376 × 360 có thanh 24 | 0 · 2 · 2 / 2 · 2 · 2 | 0 · 2 · 2 / 2 · 2 · 2 (15 ở chữ 1; ở 1,35 và 2 hai tên vừa bị cắt vừa hiện 16,2) | 37 dp | 0 | 64 |
| **Miễn:** 384 × 380 có thanh 27 (cửa sổ em tự đặt) | 0 / 2 · 2 · 2 | 0 / 2 · 2 · 2 (16 và 16,2) | 45 dp | 0 | 50 · 51 · 51 |

- **Mốc "không chơi được" là em đặt**, vì lời chat và ghi nhận không cho số: bàn không tên dưới 72 dp (1,5 lần sàn chạm
  48 dp của màn: ở bàn 3 × 3 mỗi ô chưa tới nửa sàn chạm). Soát viên từng đề nghị 11 dp; đó là số của soát viên. Bảy cửa
  sổ được miễn ở trên đều có bàn không tên từ 0 tới 61 dp. *(Đợt 17 sửa: câu "đổi mốc thì chỉ cần đổi một hằng trong VLN-17"
  ở đây sai, vì danh sách miễn ở đợt 16 đặt tay; từ đợt 17 việc miễn đi theo đúng một hằng, mục 17.13. Người dùng giữ
  mốc 72 dp cho mọi dòng trong chat chính 25/12 5:40 chiều, ghi nhận `8058922266` câu 1.)*
- *(Đợt 17 sửa dòng 376 × 360 ở bảng trên: trước ghi 0 tên dưới 17 ở chữ 1,35 và 2, vì cột "dưới 17" khi đó chỉ đếm tên còn
  đủ; hai tên bị cắt ở đó cũng hiện 16,2. Từ đợt 17, cột "dưới 17" đếm mọi tên hiện dưới 17.)*
- **Điều anh nên biết:** ở cửa sổ chia đôi cầm dọc, kể cả hai nửa A23, bàn chỉ còn 2 tới 55 dp (*đợt 17 sửa: trước ghi
  5 tới 55; nửa dưới A23 xuống 2 dp ở chữ máy 1,35 và 2*), nhỏ tới mức khó chơi dù tên
  đủ. Tên đủ là theo lời chat; game có nên chơi được ở cửa sổ chia đôi dọc hay không là việc thiết kế, em không tự đổi.
- Không cửa sổ nào ở trên có bàn nhỏ đi so với `4032c411`. So 30 cửa sổ có số đo ở cả hai bản (A23 dọc, dọc có thanh,
  ngang, điện thoại, máy tính bảng, cửa sổ nhỏ), ba cỡ chữ: không tên nào nhỏ đi, không bàn nào nhỏ đi; A23 toàn màn
  giống hệt. *(Đợt 17: 46 là số cửa sổ đo ở đợt 16, 30 là số cửa sổ có số đo ở cả hai bản để so; mô tả PR khi đó chỉ ghi
  46. Số so ở đợt 17 ở mục 17.13.)* Hàng nhãn chỉ nhường ở 4 cửa sổ trên, đều cho đúng hai tên Hokusai.

**Khung truyện ở màn nhỏ cầm ngang** (số tên dưới 18, tính theo cỡ trước khi nhân chữ máy; VLN-20): 568 × 320: 15 · 40 · 97;
533 × 320 có thanh: 40 · 88 · 120; 640 × 360: 0 · 19 · 71. Ở chữ 1,35 và 2 tên hiện ra vẫn lớn theo chữ máy, không nhỏ hơn
chữ truyện. Mỗi tên dưới 18 đều có một chữ rộng quá dòng ở cỡ lớn hơn một bậc.

**Máy tính bảng lớn:** giữ như code (`8055136060` câu 2): cầm dọc khung truyện 40% chiều cao, chữ truyện 21, tên 26 và 22;
cầm ngang khung cao hết vùng an toàn. Không đổi code.

**Test đợt 16** (do chính phiên viết code viết và khoá, không độc lập, cần code owner duyệt): VLN-17 lúc đó 27 cửa sổ × 3 cỡ
chữ (thêm nửa dưới A23, 400 × 384, các cửa sổ chia đôi hay gặp và 7 cửa sổ được miễn), key theo `device.landscape`; ở cửa
sổ được miễn, tên chưa đủ chỉ được khi bàn không tên dưới mốc; hàng nhãn chỉ nhường ở nửa dưới A23 và 390 × 422 thanh dưới,
tối đa 2 tên, và lớp nút vẫn phủ cửa sổ; ở A23 toàn màn hàng nhãn luôn còn. Một ca mới: nửa dưới A23, tên dài nhất, không
nhãn, tên đủ, hai nút vẫn có tên cho máy đọc màn hình, nút menu vẫn mở hộp. VLN-16 thêm ca space_1_16. VLN-20 (9 ca). Không đổi test có từ trước PR.

Cố ý làm hỏng code, mỗi lần một chỗ: không bao giờ bỏ hàng nhãn (7 ca đỏ); bỏ hàng nhãn ngay khi khe đã khít (đỏ ở các cửa
sổ nhỏ); xoá tên "Preview" cho máy đọc màn hình (đỏ); cho tên ngang lên 4 dòng (space_1_16 ra 25, đỏ); cho tên khung truyện
nhỏ hơn mức chữ cần (đỏ 8 trên 9 ca VLN-20; ca còn lại không có tên nào dưới 18). Cả 5 làm test đỏ, cùng lỗi lớp nút ở dưới (6). Một lần thử không
làm đỏ: bỏ việc tách ở dấu gạch dài vẫn để space_1_16 ở 21, vì ở A23 ngang chữ "Globe—Southern" vẫn vừa ở 21; ca này giữ
cỡ, không kiểm việc tách.

**Lỗi chính em gây ra rồi tự bắt được trong đợt:** bản đầu của bước bỏ nhãn để lại một ô rỗng không đặt chỗ trong lớp chứa
các nút. Lớp đó co về đúng cỡ ô ấy, nên ở bốn cửa sổ mà nhãn nhường chỗ cả màn chơi trống trơn, không vẽ gì và không nhận
chạm, dù test đo vị trí vẫn đạt. Bắt được nhờ soi ảnh; đã sửa trước khi đẩy (ô ấy nay được đặt chỗ, cỡ 0). Test mới kiểm
lớp nút vẫn phủ cả cửa sổ và nút menu vẫn mở hộp; trên code lỗi, test này đỏ (lớp cao 0).

**Chưa kiểm được:** máy thật (A23 chia đôi, cả hai nửa; chữ máy to); cỡ cửa sổ chia đôi là em ước theo thanh hệ thống, chưa
đo trên máy; trình đọc màn hình thật (TalkBack) với hai nút không nhãn.

### 17.13 Đợt 17 (25/12/2026): sửa theo bản soát `8058284695` (head `586b21e7`, 12 điểm)

Nguồn: bản soát `8058284695` của phòng Game design (CHỈNH, 12 điểm PR205E-01 tới 12, một điểm cao; số cửa sổ của soát
viên tính từ code, không chạy trên máy). Bốn câu trả lời của người dùng trong chat chính, 25/12/2026 5:40 chiều, ghi nhận
ở issue #2 `8058922266`: (1) mốc 72 dp giữ, áp cho mọi dòng của bảng, "bàn không tên" tính ở chữ 1; (2) "Ok e" lúc 2:42
chiều là của người dùng, gõ trong chat chính (ghi nhận `8055136060`); (3) nửa dưới A23 chia đôi dọc giữ như vậy: tên đủ,
hai tranh Hokusai mất chữ "Preview" và "Hint", không nhắc mở toàn màn hình; (4) chữ máy dưới 1: tên vẫn hiện tối thiểu 17
nhìn thấy. Lời chat, chưa phải §0, chưa phải lời cho gộp. Theo `8058922266`, đây là H1: phòng Duet đẩy một lần, rồi phòng
build thêm D-07 và D-10 lên trên (H2). Mọi số dưới đây đo bằng phông thật của game trong test, cả 125 tên, chữ máy 0,85 · 1 ·
1,35 · 2 và chữ đậm ở chữ 1.

| Điểm | Đợt 17 |
|---|---|
| PR205E-01 (cao) | Đúng. Các bước cuối ở màn dọc (khe khít, bỏ dòng chủ đề, bỏ hàng nhãn) chỉ chạy khi bàn còn trên 0. Nay chạy cả khi bàn đã về 0. Thêm hai bước sau cùng: tên lấy chỗ 44 dp bên phải vốn để trống cho tên đứng giữa (còn 4); khi bàn bằng 0, tấm nền rỗng và hai khe quanh nó cũng nhường chỗ cho tên. Ở cửa sổ rộng 384 có thanh dưới 48, mọi tên đủ từ 402 dp chiều cao trở lên, ở mọi cỡ chữ và với chữ đậm. VLN-17 thêm 384 × 423, 384 × 411, 384 × 402 (thanh dưới 48), 384 × 412 (không thanh và thanh trên 27), 393 × 426 thanh dưới 48, 360 × 380 và 384 × 400 thanh dưới 48. |
| PR205E-02 | Đúng ở `586b21e7`. Harness nay bật được chữ đậm; VLN-17 chạy cả chữ đậm ở chữ 1 trên 38 cửa sổ. Nửa dưới A23 với chữ đậm: đủ cả 125 tên. |
| PR205E-03 | Câu "đổi một hằng trong VLN-17" ở mục 17.12 sai (đã ghi sửa ở đó). Nay VLN-17 có một hằng, `unplayable` = 1,5 × sàn chạm = 72 dp, và một bảng số đo. Một cửa sổ chỉ được có tên bị cắt hoặc dưới 17 khi bàn không tên ở chữ 1 dưới hằng đó; nửa dưới A23 cầm dọc không bao giờ được miễn (câu 3). Đổi mốc là đổi một dòng; cửa sổ nào không còn được miễn sẽ đỏ cho tới khi tên có chỗ. |
| PR205E-04 | VLN-17 giữ cho từng cửa sổ, từng cỡ chữ: số tên bị cắt, số tên hiện dưới 17, số tên mất hàng nhãn, số tên mất dòng chủ đề. Không cửa sổ nào được hơn số đo ở bảng dưới. |
| PR205E-05 | Sửa dòng H2 ở bảng mục 3. Câu 4: cỡ nhỏ nhất của tên ở màn chơi nay là 17 nhìn thấy ở mọi cỡ chữ máy (20 ở chữ 0,85; trước là 17, hiện ra 14,45). Màn ngang cũng bắt đầu từ cỡ đó. Thêm VLN-21: điện thoại và máy tính bảng, hai chiều, chữ 0,85 và 0,9. *(Đợt 18: ở màn ngang, trong cửa sổ được miễn, tên nay xuống tới 14 nhìn thấy; mục 17.14.)* |
| PR205E-06 | Sửa "5 tới 55 dp" thành 2 tới 55 ở mục 17.12. |
| PR205E-07 | Mô tả PR nay có danh sách các cửa sổ đã đo còn có tên ngắn và một con số cửa sổ đem so (*đợt 19 sửa: trước ghi "danh sách đủ"; danh sách chỉ gồm các cửa sổ đã đo, bản soát `83ae8f4` tìm thêm cửa sổ chưa đo, PR205G-01*). Ba ví dụ của soát viên đo bằng VLN-17 (bảng measured ở `8fb6793`): 393 × 426 thanh dưới 48 và 384 × 412 đủ tên; 360 × 380 thanh dưới 48 còn cắt 2 tên (bàn không tên dưới 72 dp, được miễn). *(Đợt 25: bỏ vế "360 × 380 không thanh đủ tên", vì không test nào có cửa sổ đó.)* |
| PR205E-08 | Sửa chú thích của `nameBoardGive`, của hộp menu (treo dưới nút menu, không còn nút Restart), của khối tên ở màn ngang và của `_nameLeast`. |
| PR205E-09 | Code, test và tài liệu dẫn ghi nhận làm nguồn, và ghi lời là câu trả lời trong chat chính, không trích như nguyên văn của ghi nhận. |
| PR205E-10 | VLN-20 giữ số tên dưới 18 không quá số đo ở `586b21e7` (568 × 320: 15, 40, 97; 533 × 320 có thanh: 40, 88, 120; 640 × 360: 0, 19, 71). Sửa lý do ở ca space_1_16: ở 21 tên đủ ba dòng dù có xuống dòng ở dấu gạch dài hay không, nên ca này giữ cỡ; việc xuống dòng do các ca khác giữ. |
| PR205E-11 | Khi hàng nhãn nhường chỗ, huy hiệu cách khay 6 dp (trước 0). VLN-17 kiểm khe này ở mọi cửa sổ bỏ nhãn. |
| PR205E-12 | Phần đầu tài liệu thêm đợt 14 tới 17. |
| D-07, D-10 | Không có trong H1 (`8fb6793`). Theo `8058922266`, phòng build thêm hai commit lên trên H1: `fbabf61` (D-07: erratum ở đầu PLAY-1 và MENU-1) và `996fe3b` (D-10: bước dựng có cờ trong `ci.yml`, lệnh dựng có cờ trong `docs/release/build_release.md`). Hai commit đó là của phòng build, không phải của đợt 17. |

**Cửa sổ có bàn không tên dưới 72 dp** (được miễn theo câu 1). Mỗi ô là số tên, theo thứ tự chữ 0,85 · 1 · 1,35 · 2 · chữ
đậm ở chữ 1; một số là cả năm như nhau. Cỡ các nửa chia đôi là em ước theo thanh hệ thống, chưa đo trên máy. *Ghi chú đợt
20: bốn dòng "A23 nửa dưới" không được miễn: nửa dưới A23 giữ luật tên đủ, từ 17 (`8058922266` mục 3; `8075652330` câu 4).
Bốn cửa sổ đó vẫn đạt luật (không tên bị cắt, không tên dưới 17); từ đợt 19 chúng nằm ở bảng giữ luật của mục 17.14.*
*Đợt 21 ghi chú: bảng này và đoạn ngay dưới nó là số đo của đợt 17 (H1 `8fb6793`). Các đợt sau đổi bố cục, nên số hiện nay
là số ghim trong VLN-17 (bảng `measured` trong test) và các bảng ở mục 17.14 và 17.15; từ đợt 19 tỉ lệ miễn không tính
thanh của máy (`8075652330` câu 1).*

| Cửa sổ | Bàn không tên | Bị cắt | Dưới 17 | Mất nhãn | Mất dòng chủ đề |
|---|---|---|---|---|---|
| A23 nửa trên, 384 × 428 không thanh | 49 dp | 0 | 0 | 0 · 0 · 0 · 0 · 2 | 2 |
| A23 nửa trên, 384 × 428 thanh trên 27 | 32 dp | 0 | 0 | 0 · 0 · 0 · 0 · 2 | 2 · 2 · 3 · 3 · 2 |
| A23 nửa trên, 384 × 412 không thanh | 33 dp | 0 | 0 | 0 · 0 · 0 · 0 · 2 | 2 · 2 · 3 · 3 · 2 |
| A23 nửa trên, 384 × 412 thanh trên 27 | 16 dp | 0 | 0 | 2 | 3 |
| A23 nửa dưới, 384 × 428 thanh dưới 48 | 11 dp | 0 | 0 | 2 | 3 · 3 · 16 · 16 · 3 |
| A23 nửa dưới, 384 × 423 thanh dưới 48 | 6 dp | 0 | 0 | 2 · 2 · 0 · 0 · 2 | 3 |
| A23 nửa dưới, 384 × 411 thanh dưới 48 | 0 dp | 0 | 0 | 2 | 3 |
| A23 nửa dưới, 384 × 402 thanh dưới 48 | 0 dp | 0 | 0 | 2 · 2 · 3 · 3 · 2 | 3 · 3 · 16 · 16 · 3 |
| A23 chia đôi ngang 400 × 384 thanh 24 | 61 dp | 0 | 0 · 0 · 0 · 0 · 1 | 0 | 34 · 34 · 34 · 34 · 45 |
| A23 chia đôi ngang 392 × 360 | 53 dp | 0 | 0 · 0 · 0 · 0 · 2 | 0 | 43 · 43 · 43 · 43 · 55 |
| 390 × 422 thanh trên 24 | 28 dp | 0 | 0 | 0 · 0 · 0 · 0 · 2 | 3 |
| 390 × 422 thanh dưới 34 | 18 dp | 0 | 0 | 2 | 3 |
| 393 × 426 thanh trên 24 hoặc dưới 24 | 30 dp | 0 | 0 | 0 · 0 · 0 · 0 · 1 | 2 · 3 · 3 · 3 · 3 |
| 393 × 426 thanh dưới 48 | 6 dp | 0 | 0 | 2 · 2 · 0 · 0 · 2 | 3 |
| 412 × 457 thanh trên 24 | 55 dp | 0 | 0 | 0 | 2 |
| 412 × 457 thanh dưới 48 | 31 dp | 0 | 0 | 0 | 2 · 2 · 2 · 2 · 3 |
| 360 × 400 thanh trên 24 | 15 dp | 0 | 0 | 2 | 3 · 3 · 3 · 3 · 4 |
| 360 × 400 thanh dưới 48 | 0 dp | 0 | 0 | 2 | 3 · 3 · 24 · 24 · 4 |
| 360 × 390 thanh trên 24 | 5 dp | 0 | 0 | 2 | 3 · 3 · 3 · 3 · 4 |
| 360 × 390 thanh dưới 48 | 0 dp | **2** | 0 | 2 · 2 · 3 · 3 · 2 | 24 · 24 · 24 · 24 · 27 |
| 360 × 380 thanh dưới 48 | 0 dp | **2** | 0 | 3 · 3 · 3 · 3 · 4 | 24 · 24 · 66 · 66 · 27 |
| 384 × 400 thanh dưới 48 | 0 dp | **1 · 1 · 1 · 1 · 2** | 0 | 2 · 2 · 3 · 3 · 2 | 3 · 16 · 16 · 16 · 21 |
| 400 × 360 thanh (24, 16) | 61 dp | 0 | **1 · 1 · 1 · 1 · 2** | 0 | 34 · 34 · 34 · 34 · 45 |
| 376 × 360 thanh trên 24 | 37 dp | **0 · 0 · 2 · 2 · 0** | **2** | 0 | 64 · 64 · 64 · 64 · 77 |
| 384 × 380 thanh trên 27 | 45 dp | 0 | **2** | 0 | 50 · 50 · 51 · 51 · 66 |

Ở 376 × 360, chữ 1,35 và 2, hai tên bị cắt cũng là hai tên hiện dưới 17. **Tên nhỏ nhất hiện ra** ở màn chơi trong mọi cửa
sổ đã đo: 14, ở 376 × 360 với chữ đậm, chữ 1 ("View from the Other Side of Fuji from the Minobu River…"); không chữ đậm thì
15 (376 × 360, chữ 1). Ở màn ngang, mức cuối cùng của tên vẫn là 12 theo đơn vị logic như các đợt trước (*đợt 18: nay
là 14 nhìn thấy ở mọi cỡ chữ*). **Trong 38 cửa sổ đã đo ở đợt này, các cửa sổ còn có tên ngắn** (in đậm ở
trên): 360 × 390 và 360 × 380 thanh dưới 48 (2 tên cắt), 384 × 400 thanh dưới 48 (1 tên cắt, chữ đậm 2), 376 × 360 (2 tên dưới
17, ở 1,35 và 2 bị cắt), 384 × 380 (2 tên dưới 17), 400 × 360 (1 tên dưới 17, chữ đậm 2), và hai nửa A23 chia đôi ngang chỉ khi
bật chữ đậm: 400 × 384 (1 tên) và 392 × 360 (2 tên). Cả tám có bàn không tên từ 0 tới 61 dp. *(Đợt 18 sửa: đây không
phải danh sách đủ. Bản soát `8063777428` tìm thêm cửa sổ có tên ngắn ngoài 38 cửa sổ này, kể cả cửa sổ có bàn không tên từ
72 dp; xem mục 17.14.)*

**Cửa sổ có bàn không tên từ 72 dp trở lên** trong VLN-17: không tên nào bị cắt hay dưới 17 ở cả năm cách đo. A23 dọc (384 ×
729 và 384 × 856 có thanh) và ngang (784,7 × 359,8) giữ dòng chủ đề và hàng nhãn ở mọi tên, kể cả chữ 0,85. Dòng chủ đề mất ở
533 × 320 có thanh (2 tên), 568 × 320 có thanh (1 · 1 · 2 · 2 · 2), A23 chia đôi ngang 424 × 384 có thanh (bàn không tên 85
dp; 27, chữ đậm 31), 457 × 412 có thanh (118 dp; 14, chữ đậm 17), 433 × 412 (94 dp; 19 · 19 · 21 · 21 · 27) và 426 × 393 có thanh
(87 dp; 25, chữ đậm 31). 320 × 533 và 320 × 568/569 có thanh không mất gì.

**So với `586b21e7`:** 46 cửa sổ đo ở cả hai bản (các cửa sổ thêm ở đợt này không nằm trong 46 cửa sổ đó) (A23 dọc, ngang, chia đôi; điện thoại; máy tính bảng; cửa sổ nhỏ), chữ 1 ·
1,35 · 2: không bàn nào nhỏ đi. Tên nhỏ đi chỉ ở 360 × 400 và 360 × 390 thanh dưới 48, chữ 1,35 và 2 (21 tới 32 tên, vẫn từ
17,6 nhìn thấy, 22 tới 24 tên khác to lên): ở đó bàn đã bằng 0 ở cả hai bản; nay tên nhỏ tới 17 trước rồi mới bỏ dòng chủ đề,
nên số tên mất dòng chủ đề giảm (360 × 400: 66 còn 24) và không tên nào bị cắt (trước 3). Ở chữ 0,85 (55 cửa sổ): tên to lên
(nay đọc như 17), nên bàn của tên dài nay bằng bàn ở chữ 1; ví dụ A23 dọc, 16 tên có bàn nhỏ hơn `586b21e7`, nhiều nhất từ
317 còn 286 dp (ở chữ 1 là 284); A23 ngang không đổi.

**Điều anh nên biết:**
- Ở cửa sổ có bàn gần 0, khay không hiện mảnh nào, và ở `586b21e7` cũng vậy (ảnh chụp 384 × 411, 393 × 426, 360 × 380 thanh
  dưới 48): mảnh nhỏ theo bàn. Ở những cửa sổ đó game không chơi được dù tên đủ. Có nên chơi ở cửa sổ chia đôi dọc hay không
  là việc thiết kế; em không tự đổi.
- Bước tên lấy chỗ bên phải chỉ chạy khi các bước trước vẫn chưa đủ (ví dụ 393 × 426 thanh dưới 48 với chữ đậm). Khi đó
  khối tên lệch sang phải so với giữa màn, vì bên trái vẫn là nút menu. Nửa dưới A23 ở 384 × 428 và 384 × 402, chữ 1, không cần bước này.

**Đo cỡ thật của hai nửa A23 khi chia đôi** (chưa ai đo; các cỡ ở trên là ước): cài bản debug có công tắc trên A23, mở chia
đôi màn hình, rồi đọc cỡ cửa sổ và khoảng thanh hệ thống, bằng một trong hai cách. (a) Flutter DevTools, thẻ Inspector: chọn
`MediaQuery`, đọc `size` và `padding` (đơn vị dp, đúng thứ layout dùng). (b) `adb shell dumpsys window windows`: khung của cửa
sổ game tính bằng px; chia cho mật độ (`adb shell wm density`, ví dụ 450 dpi là 2,8125) ra dp; thanh trạng thái và thanh điều
hướng đọc ở `dumpsys window` phần insets. Cần đo cả hai nửa, cả hai chiều, và với thanh điều hướng kiểu nút lẫn kiểu cử chỉ.
Có số thật thì thêm đúng cỡ đó vào VLN-17.

**Test:** `flutter analyze` sạch; 1933 phép thử đạt (890 khác, không đổi, cộng 1043 của màn vintage), 1043 đạt thêm ở thứ
tự ngẫu nhiên; khoá test (189 dòng; đổi dòng của `vintage_long_name_test.dart` và `vintage_test_harness.dart`) và 41 cổng
tĩnh đạt; trên cây ghép với main `082434b3` cũng vậy. VLN-17 lúc đó (đợt 17) 38 cửa sổ, mỗi cửa sổ năm cách đo (chữ 0,85, 1, 1,35, 2 và
chữ đậm) với bảng số đo; VLN-21 mới (12 ca); VLN-20 có giới hạn trên. Không đổi test có từ trước PR.

**Lỗi chính em gây ra rồi tự bắt được trong đợt:** harness mới đặt chữ đậm bằng một tham số mặc định tắt, nên đè lên chữ đậm
mà VLN-13 bật ở cài đặt của máy; 4 ca VLN-13 đỏ ở lần chạy cả bộ đầu tiên. Đã sửa trước khi đẩy: tham số tắt thì giữ cài đặt
của máy.

Cố ý làm hỏng code, mỗi lần một chỗ, cả 6 làm test đỏ: trả lại điều kiện "bàn trên 0" (E-01); bỏ bước tên lấy chỗ bên phải;
không bao giờ bỏ tấm nền rỗng; bỏ khe 6 dp của huy hiệu; cỡ nhỏ nhất về lại 17 theo đơn vị logic dưới chữ 1; layout đo tên
không theo chữ đậm.

**Chưa kiểm được:** máy thật (A23 chia đôi, chữ máy to, chữ đậm, chữ máy 0,85); cỡ thật của các nửa chia đôi; TalkBack với
hai nút không nhãn.

### 17.14 Đợt 18: sửa theo bản soát `8063777428` (head `996fe3b9`)

*Đợt 24 thêm:* mọi số của mục này lấy trong test với phông của game; cỡ bàn do hàm bố cục tính; chưa chạy trên máy.

Nguồn: bản soát `8063777428` của phòng Game design (CHỈNH, 11 điểm PR205F-01 tới 11; số cửa sổ của soát viên tính từ code,
không chạy trên máy). Câu trả lời của người dùng, ghi nhận ở issue #2 `8064528592` (25/12/2026 10:00 tối) và `8065008296`
(10:44 tối): (1) hộp hỏi lại khi bấm Restart giữ hai dòng "Keep Playing" và "Restart", cho cả #205 và #208; (2) cửa sổ chia
không đều, tức game chiếm khoảng một phần ba màn hình trở xuống, tối đa 35% (ví dụ 412 × 313 của 412 × 915), được miễn luật
"tên đủ, từ 17", kể cả khi bàn không tên từ 72 dp; chia đôi và toàn màn hình giữ luật, mốc 72 dp giữ như cũ; (3) cỡ nhỏ nhất
của tên ở màn chơi ngang là 14 nhìn thấy ở mọi cỡ chữ máy, chỉ trong cửa sổ được miễn (*đợt 21 ghi chú: từ đợt 19, hai tên
Hokusai cũng được ở 14 tới 16 ở cửa sổ ngang trên 35% khi bàn đã ở sàn 40% và hai khe đã khép, `8075652330` câu 2; mục
17.15*); tên trong khung truyện không đổi;
(4) PR205F-07 xử lý khi gộp squash, PR205F-11 để nguyên, lỗi 360 × 380 sửa trong lần đẩy này. Lời chat, chưa phải §0, chưa
phải lời cho gộp. Phòng Duet đẩy một lần PR205F-04, 05, 06, 08, 09, 10 và lỗi 360 × 380; phòng build đẩy PR205F-01, 02, 03
lên trên. Tỉ lệ "một phần ba" đo theo diện tích cửa sổ trên diện tích màn, không tính thanh của máy, ở cả cửa sổ và màn
(`8075652330` câu 1; với cửa sổ chia trên dưới, đo theo diện tích hay theo chiều cao cho cùng số). *Đợt 21 sửa: đợt 18 ghi
tỉ lệ "tính cả thanh hệ thống và vạch chia" (ghi nhận `8065008296`); từ đợt 19 không tính thanh, số đã tính lại ở mục 17.15.*

| Điểm | Đợt 18 |
|---|---|
| PR205F-04 | Đúng. Ở `996fe3b` em đo trong test ra đúng số của soát viên (bảng dưới). Quét rộng hơn trong test thì thấy tên dưới 17 ở nhiều cửa sổ ngang em quét, rộng khoảng 411 tới 460 dp và cao tới 360 (không phải mọi cửa sổ trong khoảng đó; *đợt 19 sửa: trước ghi "mọi cửa sổ"*), cả ở cửa sổ chia đôi (như 420 × 360, nửa của điện thoại 360 × 840 nằm ngang), nơi luật vẫn giữ. Sửa ở code: ở màn ngang, khi bàn đã ở sàn 40% mà tên dài vẫn thiếu chỗ ở 17 kể cả khi bỏ các dòng dưới tên, hai khe hai bên bàn khép từ 13 xuống 6 dp, và cột tên chạy từ 4 dp dưới nút menu tới đáy vùng an toàn (trước là 12 dưới nút và 8 trên đáy). Bàn không nhỏ thêm. Bước này chỉ chạy khi cần: ở A23 ngang và 640 × 360 khe vẫn 13 (VLN-22). Câu 3: mức cuối của tên ngang nay là cỡ hiện ra như 14 ở mọi cỡ chữ máy; trước là 12 theo đơn vị logic, hiện 10,2 ở chữ 0,85 và 16,2 ở chữ 1,35 và 2, nên ở 1,35 và 2 tên bị cắt thay vì nhỏ thêm (VLN-23). Câu 2: VLN-17 miễn cửa sổ chiếm tối đa 35% màn gốc theo diện tích, với bảng màn gốc trong test. VLN-17 thêm 16 cửa sổ, nay 54 (kể cả A23 dọc, dọc có thanh và ngang). Câu "danh sách đủ" ở mục 17.13 và trong mô tả PR đổi thành "trong 38 cửa sổ đã đo" và ghi rằng danh sách đó không đủ. |
| PR205F-05 | Sửa dòng đầu tài liệu (không còn "Không contract nào bị sửa"), dòng tệp ở mục 2 (contract và `ci.yml` đổi trong hai commit của phòng build), bốn chỗ dẫn erratum nháp `8009080238` (nay dẫn erratum của phòng build ở `fbabf61`, chờ soát và §0), và dòng D-07, D-10 ở bảng mục 17.13 (ghi đúng hai commit `fbabf61` và `996fe3b`). |
| PR205F-06 | VLN-17 kiểm mọi tên không đè nút menu, tấm nền, Preview, huy hiệu, Hint và khay, ở cả 54 cửa sổ của đợt 18 (từ đợt 20 là 67, mục 17.16) và năm cách đo. Kiểm này bắt được một lỗi thật: ở 360 × 375 thanh dưới 48, chữ 1,35 và 2, 42 tên chồng lên đỉnh huy hiệu 4 dp, vì cửa sổ quá thấp cho cả thanh trên, hàng nút và khay. Nay vùng tên dừng ở mép trên hàng nút, và khi thiếu chỗ thì hàng nhãn dưới Preview và Hint nhường như ở các cửa sổ nhỏ khác (ở đó 24 tên mất nhãn, trước 3). VLN-03 nay bắt buộc 640 × 360 (chữ 1 và 1,35) và 360 × 640 (chữ 1,35) không có tên bị cắt hay dưới 17, kể cả khi bàn ở sàn. |
| PR205F-08 | Bảng mục 3 dẫn contract theo số mục (§), không theo số dòng; không còn chỗ nào dẫn `PLAY-1.md` hay `MENU-1.md` theo dòng. Phần đầu tài liệu ghi ở đợt 9 và đợt 10 rằng đợt 13 đã thay thanh trên và hộp ba dòng, và ghi câu 1 (hai dòng). |
| PR205F-09 | Chú thích sàn 40% ở `vintage_layout.dart` dẫn `8050884949` mục 2; câu "down to [nameBoardGive]" nay nói bàn nhường tối đa sáu phần mười và giữ bốn phần mười. Mục 16.3 của tài liệu sửa nguồn như vậy. Khoá test tính lại cho `vintage_long_name_test.dart`. |
| PR205F-10 | Mô tả PR, đoạn đợt 15: dẫn ghi nhận `8052005632` cho câu trả lời lúc 12:19 trưa, không trích lời chat. |
| 360 × 380 thanh dưới 48 | Đúng: khi bàn bằng 0 mà tên ngắn, tấm nền rỗng 12 dp vẫn được vẽ và chồng lên huy hiệu (trong test em thấy chồng 5 dp ở chữ 1, 11 dp ở chữ 1,35; soát viên ghi `586b21e7` cũng vậy). Nay bàn bằng 0 thì không vẽ tấm nền, với mọi tên (VLN-24). Chưa thử trên máy thật. |
| PR205F-01, 02, 03, 07, 11 | 01 tới 03 là erratum của phòng build, đẩy lên trên sau lần này; em không sửa contract. 07 xử lý khi gộp squash, 11 để nguyên (câu 4). |

**Các cửa sổ của PR205F-04.** Màn gốc và kiểu chia là em ước theo cỡ cửa sổ, chưa đo trên máy. Số lấy trong test, cả 125 tên, chữ máy
0,85 · 1 · 1,35 · 2 và chữ đậm ở chữ 1. *Đợt 21 sửa: phần chiếm ở ba dòng một phần ba nay ghi không tính thanh
(`8075652330` câu 1); đợt 18 ghi tính cả thanh (34,2%, 34,1%, 34,2%). Bảng tính lại ở mục 17.15.*

| Cửa sổ | Màn gốc, phần chiếm (diện tích) | Bàn không tên | Ở `996fe3b` | Đợt 18 |
|---|---|---|---|---|
| 412 × 313 thanh trên 24 | một phần ba của 412 × 915, 34,3% không tính thanh: chia không đều, được miễn | 73 dp | hai tên Hokusai hiện 15,3 · 15 · 16,2 · 16,2 · 15; bị cắt ở 1,35 và 2 | đủ, từ 17 ở bốn cỡ chữ; chữ đậm: hai tên 16, đủ |
| 411,43 × 312 thanh trên 24 | một phần ba của 411,43 × 914,29, 34,2% không tính thanh: chia không đều, được miễn | 72 dp | như 412 × 313 | như 412 × 313 |
| 428 × 317 thanh (24, 16) | một phần ba của 428 × 926, 31,3% không tính thanh: chia không đều, được miễn | 89 dp | hai tên hiện 16,15 · 16 · 16,2 · 16,2 · 15 | đủ, từ 17 ở cả năm cách đo |
| 415 × 360 thanh (24, 16) | nửa của 360 × 830 nằm ngang, 50%: chia đôi, giữ luật | 76 dp | hai tên hiện 16,15 · 16 · 16,2 · 16,2 (chữ đậm 17) | đủ, từ 17 ở cả năm cách đo |
| 360 × 375 | nửa của 360 × 750 dọc, 50%: chia đôi; bàn dưới 72 dp nên được miễn | 4 dp | không thanh: đủ; soát viên ghi cắt 2 (em không đo thanh dưới 48 ở `996fe3b`) | không thanh và thanh trên 24: đủ; thanh dưới 48: cắt 2, chữ đậm 3 |
| 385 × 360 | nửa của 360 × 770 nằm ngang, 50%: chia đôi; bàn dưới 72 dp nên được miễn | 46 dp | hai tên hiện 16,15 · 16 · 16,2 · 16,2 · 15 | đủ, từ 17 ở cả năm cách đo |

Kiểm thêm trong test theo ghi nhận `8064528592`: phần hai phần ba của 412 × 915 (412 × 598, thanh trên 24 hoặc thanh dưới 16 và 48) và
của A23 384 × 856 (384 × 559, thanh trên 27 hoặc dưới 48): mọi tên đủ, từ 17, không mất dòng chủ đề hay hàng nhãn. *Đợt 21
ghi chú: đợt 18 ghi hai phần này 65,4% và 65,3%, tính cả thanh; không tính thanh thì từ 65% tới 69%, vẫn giữ luật.* Phần một
phần ba của A23 (384 × 293 thanh trên 27, 34,1% không tính thanh, đợt 18 ghi 34,2% tính thanh; bàn không tên 45 dp): được miễn; hai tên dưới 17 (nhỏ nhất 14,3
ở chữ 1,35 và 2, 14 với chữ đậm), không tên nào bị cắt.

**Cửa sổ được miễn** (bàn không tên dưới 72 dp, hoặc chiếm tối đa 35% màn; trừ nửa dưới A23 khi chia đôi dọc, ở bảng
cửa sổ giữ luật bên dưới). (*Đợt 19: tỉ lệ nay tính không gồm thanh của máy; tính lại ở mục 17.15, danh sách không đổi.*) Mỗi ô là số tên, theo thứ tự chữ 0,85 · 1 · 1,35 ·
2 · chữ đậm ở chữ 1; một số là cả năm như nhau. Cỡ các nửa chia đôi là em ước theo thanh hệ thống, chưa đo trên máy.

| Cửa sổ | Bàn không tên | Bị cắt | Dưới 17 | Mất nhãn | Mất dòng chủ đề |
|---|---|---|---|---|---|
| A23 chia đôi, 384 × 428 không thanh | 49 dp | 0 | 0 | 0 · 0 · 0 · 0 · 2 | 2 |
| A23 chia đôi, 384 × 428 thanh trên 27 | 32 dp | 0 | 0 | 0 · 0 · 0 · 0 · 2 | 2 · 2 · 3 · 3 · 2 |
| A23 chia đôi, 384 × 412 không thanh | 33 dp | 0 | 0 | 0 · 0 · 0 · 0 · 2 | 2 · 2 · 3 · 3 · 2 |
| A23 chia đôi, 384 × 412 thanh trên 27 | 16 dp | 0 | 0 | 2 | 3 |
| A23 chia đôi, 400 × 384 thanh trên 24 | 61 dp | 0 | 0 | 0 | 27 · 27 · 27 · 27 · 31 |
| A23 chia đôi, 392 × 360 không thanh | 53 dp | 0 | 0 | 0 | 31 · 31 · 31 · 31 · 34 |
| 390 × 422 thanh trên 24 | 28 dp | 0 | 0 | 0 · 0 · 0 · 0 · 2 | 3 |
| 390 × 422 thanh dưới 34 | 18 dp | 0 | 0 | 2 | 3 |
| 393 × 426 thanh trên 24 | 30 dp | 0 | 0 | 0 · 0 · 0 · 0 · 1 | 2 · 3 · 3 · 3 · 3 |
| 393 × 426 thanh dưới 24 | 30 dp | 0 | 0 | 0 · 0 · 0 · 0 · 1 | 2 · 3 · 3 · 3 · 3 |
| 393 × 426 thanh dưới 48 | 6 dp | 0 | 0 | 2 · 2 · 0 · 0 · 2 | 3 |
| 412 × 457 thanh trên 24 | 55 dp | 0 | 0 | 0 | 2 |
| 412 × 457 thanh dưới 48 | 31 dp | 0 | 0 | 0 | 2 · 2 · 2 · 2 · 3 |
| 360 × 400 thanh trên 24 | 15 dp | 0 | 0 | 2 | 3 · 3 · 3 · 3 · 4 |
| 360 × 400 thanh dưới 48 | 0 dp | 0 | 0 | 2 | 3 · 3 · 24 · 24 · 4 |
| 360 × 390 thanh trên 24 | 5 dp | 0 | 0 | 2 | 3 · 3 · 3 · 3 · 4 |
| 360 × 390 thanh dưới 48 | 0 dp | **2** | 0 | 2 · 2 · 3 · 3 · 2 | 24 · 24 · 24 · 24 · 27 |
| 360 × 380 thanh dưới 48 | 0 dp | **2** | 0 | 3 · 3 · 3 · 3 · 4 | 24 · 24 · 66 · 66 · 27 |
| 384 × 400 thanh dưới 48 | 0 dp | **1 · 1 · 1 · 1 · 2** | 0 | 2 · 2 · 3 · 3 · 2 | 3 · 16 · 16 · 16 · 21 |
| 400 × 360 thanh (24, 16) | 61 dp | 0 | 0 | 0 | 27 · 27 · 27 · 27 · 31 |
| 376 × 360 thanh trên 24 | 37 dp | 0 | **0 · 0 · 0 · 0 · 1** | 0 | 35 · 35 · 35 · 35 · 45 |
| 384 × 380 thanh trên 27 | 45 dp | 0 | 0 | 0 | 34 · 34 · 35 · 35 · 38 |
| một phần ba, 412 × 313 thanh trên 24 | 73 dp | 0 | **0 · 0 · 0 · 0 · 2** | 0 | 21 · 21 · 23 · 23 · 29 |
| một phần ba, 411,43 × 312 thanh trên 24 | 72 dp | 0 | **0 · 0 · 0 · 0 · 2** | 0 | 21 · 21 · 23 · 23 · 29 |
| một phần ba, 428 × 317 thanh (24, 16) | 89 dp | 0 | 0 | 0 | 17 · 17 · 17 · 17 · 21 |
| 360 × 375 không thanh | 4 dp | 0 | 0 | 2 | 3 · 3 · 3 · 3 · 4 |
| 360 × 375 thanh trên 24 | 0 dp | 0 | 0 | 2 | 3 · 3 · 24 · 24 · 4 |
| 360 × 375 thanh dưới 48 | 0 dp | **2 · 2 · 2 · 2 · 3** | 0 | 3 · 3 · 24 · 24 · 4 | 24 · 24 · 66 · 66 · 27 |
| 385 × 360 không thanh | 46 dp | 0 | 0 | 0 | 34 · 34 · 35 · 35 · 38 |
| 385 × 360 thanh (24, 16) | 46 dp | 0 | 0 | 0 | 35 · 35 · 36 · 36 · 39 |
| một phần ba, 384 × 293 thanh trên 27 | 45 dp | 0 | **2** | 0 | 40 · 44 · 44 · 44 · 46 |

Ở các cửa sổ ngang được miễn (A23 400 × 384 và 392 × 360, 400 × 360, 376 × 360, 384 × 380, 385 × 360, ba cửa sổ một phần
ba và 384 × 293), không tên nào bị cắt ở cả năm cách đo; trước đợt này, 376 × 360 cắt 2 tên ở chữ 1,35 và 2. Tên bị cắt chỉ
còn ở bốn cửa sổ dọc có bàn không tên 0 dp: 360 × 390, 360 × 380 và 360 × 375 thanh dưới 48 (2 tên, chữ đậm ở 360 × 375: 3)
và 384 × 400 thanh dưới 48 (1, chữ đậm 2). Màn dọc không đổi theo câu 3: tên dọc không nhỏ dưới 17, và khi bàn bằng 0 mà vẫn
thiếu chỗ thì tên bị cắt. **Tên nhỏ nhất hiện ra** trong mọi cửa sổ đã đo: 14 (384 × 293, chữ đậm); không kể chữ đậm, 14,3
(384 × 293, chữ 1,35 và 2). Không cửa sổ nào ngoài 384 × 293 có tên dưới 16.

**Cửa sổ giữ luật** (bàn không tên từ 72 dp, chiếm hơn 35% màn; và nửa dưới A23 khi chia đôi dọc dù bàn dưới 72 dp, theo
`8058922266` mục 3: tên hiện đủ): không tên nào bị cắt hay dưới 17, không tên nào đè nút hay bàn, ở cả năm cách đo.
(*Đợt 19 sửa: bốn cửa sổ nửa dưới A23 trước nằm nhầm ở bảng được miễn, PR205H-01; test VLN-17 vẫn kiểm chúng giữ luật;
người dùng xác nhận nửa dưới A23 không được miễn, ghi nhận `8075652330` câu 4.*)
Ở nửa dưới A23 tên mất hàng nhãn và dòng chủ đề như bảng; ở các cửa sổ khác trong bảng chỉ dòng chủ đề mất; còn lại (A23 dọc, dọc có thanh và ngang; 320 × 533,
320 × 568 và 320 × 569 có thanh; bốn cửa sổ hai phần ba) không mất gì.

| Cửa sổ | Bàn không tên | Bị cắt | Dưới 17 | Mất nhãn | Mất dòng chủ đề |
|---|---|---|---|---|---|
| A23 chia đôi, 384 × 428 thanh dưới 48 | 11 dp | 0 | 0 | 2 | 3 · 3 · 16 · 16 · 3 |
| A23 chia đôi, 384 × 423 thanh dưới 48 | 6 dp | 0 | 0 | 2 · 2 · 0 · 0 · 2 | 3 |
| A23 chia đôi, 384 × 411 thanh dưới 48 | 0 dp | 0 | 0 | 2 | 3 |
| A23 chia đôi, 384 × 402 thanh dưới 48 | 0 dp | 0 | 0 | 2 · 2 · 3 · 3 · 2 | 3 · 3 · 16 · 16 · 3 |
| 533 × 320 thanh trên 24, trái 48 | 160 dp | 0 | 0 | 0 | 2 |
| 568 × 320 thanh trên 24, trái 48 | 195 dp | 0 | 0 | 0 | 1 · 1 · 2 · 2 · 2 |
| A23 chia đôi, 424 × 384 thanh (24, 16) | 85 dp | 0 | 0 | 0 | 16 · 16 · 17 · 17 · 20 |
| 457 × 412 thanh (24, 16) | 118 dp | 0 | 0 | 0 | 7 · 7 · 7 · 7 · 14 |
| 433 × 412 thanh trên 24 | 94 dp | 0 | 0 | 0 | 14 · 14 · 16 · 16 · 18 |
| 426 × 393 thanh (24, 16) | 87 dp | 0 | 0 | 0 | 16 · 16 · 16 · 16 · 20 |
| 415 × 360 thanh (24, 16) | 76 dp | 0 | 0 | 0 | 21 · 21 · 21 · 21 · 26 |
| 420 × 360 thanh (24, 16) | 81 dp | 0 | 0 | 0 | 19 · 19 · 19 · 19 · 24 |
| 425 × 360 thanh trên 24 | 86 dp | 0 | 0 | 0 | 17 · 17 · 17 · 17 · 21 |

**Sàn 14 chỉ trong cửa sổ được miễn** (*tiêu đề của đợt 18; từ đợt 19 thêm hai tên Hokusai ở màn ngang, xem ghi chú cuối
đoạn*)**:** em chọn cách test chứng minh, không thêm điều kiện trong code. Code không biết cửa sổ
nào là chia không đều (máy không báo điều đó). Mức 14 là bước cuối cùng, sau khi bàn đã ở sàn, dòng dưới tên đã bỏ và hai
khe quanh bàn đã khép. VLN-17 kiểm ở mọi cửa sổ không được miễn trong các cửa sổ đo (54 ở đợt 18; 67 từ đợt 20), ở cả năm cách đo,
rằng mọi tên đủ và từ 17, nên ở những cửa sổ đó không tên nào tới bước 14. Cửa sổ ngoài các cửa sổ đo thì chưa đo. *Ghi chú đợt 20: từ đợt 19
còn luật (3) (`8075652330` câu 2): ở màn ngang, cửa sổ trên một phần ba mà bàn không tên từ 72 dp, khi bàn đã ở sàn 40% và
hai khe đã khép, hai tên Hokusai được ở 14 tới 16, tên vẫn đủ. Nay VLN-17 có 67 cửa sổ; tên dưới 17 ở cửa sổ không được miễn
chỉ là hai tên Hokusai (VLN-17, VLN-25). Xem mục 17.15 và 17.16.*

**So với `996fe3b`:** 55 cửa sổ của đợt 17 (A23 dọc, ngang, chia đôi; điện thoại; máy tính bảng; cửa sổ nhỏ), chữ 0,85 · 1 ·
1,35 · 2 và chữ đậm: không bàn nào nhỏ đi, không tên nào nhỏ đi; tên to lên ở các cửa sổ nhỏ (bước khe 6 dp ở màn ngang,
tấm nền rỗng bỏ ở màn dọc).

**Điều anh nên biết:**
- Ở màn ngang, khi bước khe 6 dp chạy, bàn sát cột tên và khay hơn (6 dp thay vì 13). Chỉ xảy ra với tên dài ở cửa sổ ngang
  hẹp; em chưa xem trên máy thật.
- Ở cửa sổ dọc quá thấp cho cả thanh trên, hàng nút và khay (360 × 375 thanh dưới 48, chữ to), vùng tên nay ngắn hơn thanh
  trên 52 dp; hai tên dài nhất vẫn bị cắt (chữ đậm: 3), như ở các cửa sổ dọc khác có bàn không tên 0 dp (bảng trên), và
  nhiều tên hơn mất hàng nhãn. (*Đợt 19 sửa: trước ghi "tên vẫn đủ", trái bảng.*)

**Test:** `flutter analyze` sạch; 2024 phép thử đạt (890 khác, không đổi, cộng 1134 của màn vintage), 1134 đạt thêm ở thứ tự ngẫu nhiên. Khoá test (189 dòng; đổi dòng của `vintage_long_name_test.dart`) và 41 cổng
tĩnh đạt; trên cây ghép với main `082434b3` cũng vậy. VLN-17 lúc đó (đợt 18) 54 cửa sổ, mỗi cửa sổ năm cách đo, kiểm thêm tên không đè
nút và bàn, và tên ngang không dưới 14; VLN-22 (khe 6 dp, 4 ca), VLN-23 (mức 14, 4 ca), VLN-24 (không tấm nền rỗng, tên trên
hàng nút, 3 ca) mới. Không đổi test có từ trước PR.

Cố ý làm hỏng code, mỗi lần một chỗ, cả 4 làm test đỏ: tấm nền rỗng chỉ bỏ khi khe đã khít (VLN-24); bỏ bước khe 6 dp
(VLN-22 và VLN-17 ở 415 × 360, 420 × 360); mức cuối về lại 12 theo đơn vị logic (VLN-23); bỏ giới hạn vùng tên trên hàng nút
(VLN-17 và VLN-24 ở 360 × 375).

**Chưa kiểm được:** máy thật (A23 chia đôi và chia ba, chữ máy to, chữ đậm, khe 6 dp); cỡ thật của các cửa sổ chia; TalkBack.

### 17.15 Đợt 19: sửa theo bản soát `8068785690` (head `83ae8f45`) và hai bản soát sau

Phòng build sửa PR205G-02, 03, 07 và các điểm H, J, L (erratum PLAY-1 §2.20 và MENU-1 §3; các commit `0757e7e4`,
`c57fae41`, `e0a18d4d` và sau). Phần của phòng Duet:

| Điểm | Đã làm |
|---|---|
| PR205G-01 | Đúng: em chạy lại trong test, ra đúng số mô hình của soát viên (bảng dưới). Theo câu trả lời cho hai gợi ý ở câu hỏi 1 và 2 của bản soát (ghi nhận `8075652330` câu 1 và 2): (1) mức 35% tính không gồm thanh của máy, tức phần cửa sổ trừ thanh của nó chia cho màn hình trừ thanh của máy; (2) ở màn ngang, phần màn lớn hơn một phần ba mà bàn không tên từ 72 dp, khi bàn đã ở sàn 40% và hai khe đã khép, tên được nhỏ dưới 17, tới 14 nhìn thấy, nhưng vẫn đủ, không bị cắt; bàn không nhỏ dưới 40%. Màn dọc giữ 17. Code xếp màn không đổi (bước khe và mức 14 đã có từ đợt 18); đổi ở VLN-17 và chú thích. |
| PR205G-04 | Năm chú thích nay dẫn `8064528592` (câu trả lời), không dẫn `8063777428` (bản soát); cách đo theo diện tích dẫn `8065081303`. |
| PR205G-05 | Sửa chú thích VLN-23 (trước nói không tên nào trong VLN-17 cần mức 14; thật ra 384 × 293 chữ đậm có hai tên ở 14) và chú thích VLN-17 (chỉ đúng với các cửa sổ có trong danh sách); thêm chú thích cho `landscapeNameBareWidth`; chú thích VLN-01 bỏ luật một dòng cũ (bản soát `8071284481`). |
| PR205G-06 | Sửa các dòng tài liệu soát viên nêu: nguồn sàn 40% chỉ còn `8050884949` mục 2; "mọi cửa sổ 411 tới 460" thành "nhiều cửa sổ em quét"; "danh sách đủ" thành danh sách các cửa sổ đã đo; 360 × 375 thanh dưới 48 vẫn cắt 2 tên, không phải "tên vẫn đủ"; erratum dẫn cả các commit sửa sau `fbabf61`; mô tả PR theo head mới. |
| PR205H-01 (phần tài liệu) | Bảng 17.14: bốn cửa sổ nửa dưới A23 chuyển sang bảng giữ luật. |

**Câu 1, cách tính** (`8075652330` câu 1): một phần ba = (rộng − thanh trái, phải) × (cao − thanh trên, dưới) của cửa sổ,
chia cho cùng phép tính của màn hình với thanh của máy, tối đa 35%. Thanh được trừ ở cửa sổ là thanh tên cửa sổ trong VLN-17
nêu: "bar" là thanh trạng thái ở trên, 24 dp (A23: 27); "nav" là thanh điều hướng ở dưới, 48 dp (trừ khi tên ghi số khác,
như "nav" 34 hay 24 ở 390 × 422 và 393 × 426); "bars" là cả hai; máy nằm ngang chia trái phải thì thanh điều hướng ở bên phải,
48 dp. Thanh được trừ ở màn hình là thanh trạng thái và thanh điều hướng của máy: 412 × 915, 411 × 731 và 360 × 800 là 24
và 48; A23 384 × 856 là 27 và 48; 428 × 926 là 24 và 16; 915 × 412 nằm ngang là 24 ở trên và 48 bên phải. Thanh của các
màn chia là em ước, chưa đo trên máy. Ví dụ: phần dưới 412 × 324 có thanh 48 của 412 × 915 là 276 / 843 = 32,7% (trước
tính cả thanh là 35,4%), nên được miễn; 411 × 256 có thanh 48 của 411 × 731 là 208 / 659 = 31,6%, được miễn, và cửa sổ
này cắt 1 tên ở 14 (chữ đậm: 2).

**Tính lại các cửa sổ ở mục 17.14 theo cách không thanh:**

| Cửa sổ | Màn gốc, thanh của máy | Tính cả thanh (đợt 18) | Không thanh (đợt 19) | Loại |
|---|---|---|---|---|
| 412 × 313 thanh trên 24 | 412 × 915, 24 và 48 | 34,2% | 289 / 843 = 34,3% | một phần ba, được miễn |
| 411,43 × 312 thanh trên 24 | 411,43 × 914,29, 24 và 48 | 34,1% | 288 / 842,29 = 34,2% | một phần ba, được miễn |
| 428 × 317 thanh (24, 16) | 428 × 926, 24 và 16 | 34,2% | 277 / 886 = 31,3% | một phần ba, được miễn |
| 384 × 293 thanh trên 27 | 384 × 856, 27 và 48 | 34,2% | 266 / 781 = 34,1% | một phần ba, được miễn |
| 412 × 598 thanh trên 24 · thanh dưới 48 | 412 × 915, 24 và 48 | 65,4% | 68,1% · 65,2% | hai phần ba, giữ luật |
| 384 × 559 thanh trên 27 · thanh dưới 48 | 384 × 856, 27 và 48 | 65,3% | 68,1% · 65,4% | hai phần ba, giữ luật |

Các cửa sổ khác ở bảng được miễn của mục 17.14 được miễn vì bàn không tên dưới 72 dp, không vì tỉ lệ; các cửa sổ ở bảng giữ
luật là nửa màn, toàn màn, hai phần ba hay nửa dưới A23, không cửa sổ nào xuống tới 35% khi bỏ thanh. Vì vậy cả hai danh
sách của mục 17.14 không đổi.

**Quét 180 cửa sổ** từ trên 35% tới dưới 44% màn tính cả thanh (412 × 915, 411 × 731, 384 × 856, 393 × 873, 360 × 800 chia
trên dưới; 915 × 412 và 731 × 411 chia trái phải), năm cách đo: 30 cửa sổ có bàn không tên từ 72 dp vẫn có tên dưới 17,
bàn không tên của cả 30 chỉ 72 tới 73 dp và bàn đã ở sàn (29 tới 30 dp): 6 của 412 × 915 (nhỏ nhất 15,65) và cả 24 của
411 × 731 (nhỏ nhất 14). Các máy khác có bàn dưới 72 dp nên đã được miễn; ở đó 360 × 800 chia trên dưới cắt 2 tên ở 14
(màn ngang), và chia trái phải cắt 2 tới 3 tên ở 17 (màn dọc). Không tên nào đè nút hay bàn. Cách tính không gồm thanh chỉ
gỡ 8 trong 30 cửa sổ (các phần dưới có thanh 48); 22 cửa sổ còn lại thuộc câu 2.

**Cửa sổ mới trong VLN-17** (số tên, theo thứ tự chữ 0,85 · 1 · 1,35 · 2 · chữ đậm; cột "Tỉ lệ" không gồm thanh, cột
"Tính cả thanh" theo cách của đợt 18):

| Cửa sổ | Tỉ lệ | Tính cả thanh | Bàn không tên | Loại | Bị cắt | Dưới 17 | Nhỏ nhất |
|---|---|---|---|---|---|---|---|
| 412 × 324 thanh dưới 48 | 32,7% | 35,4% | 73 dp | một phần ba, được miễn | 0 | 1 · 1 · 1 · 1 · 2 | 15,65 |
| 412 × 321 thanh trên 24 | 35,2% | 35,1% | 73 dp | trên một phần ba, bàn ở sàn | 0 | 0 · 0 · 0 · 0 · 2 | 16 |
| 412 × 345 thanh dưới 48 | 35,2% | 37,7% | 73 dp | trên một phần ba, bàn ở sàn | 0 | 0 · 0 · 0 · 0 · 2 | 16 |
| 412 × 357 thanh dưới 48 | 36,7% | 39,0% | 73 dp | giữ luật | 0 | 0 | 17 |
| 411 × 268 không thanh | 40,7% | 36,7% | 72 dp | trên một phần ba, bàn ở sàn | 0 | 2 | 15 |
| 411 × 268 thanh trên 24 | 37,0% | 36,7% | 72 dp | trên một phần ba, bàn ở sàn | 0 | 2 | 14 |
| 411 × 256 thanh dưới 48 | 31,6% | 35,0% | 72 dp | một phần ba, được miễn | 1 · 1 · 1 · 1 · 2 | 3 | 14 |
| 411 × 300 thanh trên 24 | 41,9% | 41,0% | 72 dp | trên một phần ba, bàn ở sàn | 0 | 1 · 1 · 1 · 1 · 2 | 15,65 |
| 411 × 321 thanh dưới 48 | 41,4% | 43,9% | 72 dp | trên một phần ba, bàn ở sàn | 0 | 1 · 1 · 1 · 1 · 2 | 15,65 |
| 360 × 293 thanh dưới 48 | 33,7% | 36,6% | 21 dp | bàn dưới mốc và một phần ba, được miễn | 2 | 3 · 3 · 3 · 3 · 4 | 14 |
| 337 × 412 thanh trên 24, phải 48 (máy nằm ngang, màn dọc) | 33,3% | 36,8% | 49 dp | một phần ba, được miễn | 0 · 0 · 0 · 0 · 2 | 0 | 17 |

Bốn cửa sổ được miễn mới (412 × 324 thanh dưới 48, 411 × 256 thanh dưới 48, 360 × 293 thanh dưới 48, 337 × 412) tính cả
thanh đều trên 35%; không tính thanh thì dưới 35%, nên được miễn theo `8075652330` câu 1 (360 × 293 còn được miễn vì bàn
dưới 72 dp). *Ghi chú đợt 20: hai cột tỉ lệ thêm ở đợt 20.*

VLN-17 kiểm thêm: ở cửa sổ không được miễn, tên dưới 17 chỉ ở màn ngang, tên đủ, bàn ở sàn 40% và hai khe 6 dp
(`8075652330` câu 2); cửa sổ dọc trên 35% giữ đủ từ 17. Nửa dưới A23 vẫn giữ luật (`8075652330` câu 4). Khung truyện vẫn chọn
cỡ tên từ 21 xuống 18 mà không chữ nào bị gãy (`8075652330` câu 3; VLN-12), như code đã làm.

**Test:** `flutter analyze` sạch; 2079 phép thử đạt (890 khác, không đổi, cộng 1189 của màn vintage), 1189 đạt thêm ở thứ
tự ngẫu nhiên; khoá test (189 dòng; đổi dòng của `vintage_long_name_test.dart`) và 41 cổng tĩnh đạt; trên cây ghép với main
`082434b3` cũng vậy (2079 đạt, có đo độ phủ). Sau khi thêm nguồn `8075652330` (chỉ chú thích và tài liệu), em chạy lại
analyze, khoá test và 525 phép thử của tệp tên dài trên cả hai cây, 41 cổng trên nhánh và 40 cổng trên cây ghép; cổng độ phủ
cần lần chạy đủ có độ phủ, đã đạt ở lần trước, khi code đã như bây giờ. VLN-17 lúc đó (đợt 19) 65 cửa sổ, mỗi cửa sổ năm cách đo. Không đổi test có từ trước
PR.

Cố ý làm hỏng code hay test, mỗi lần một chỗ, cả 3 làm test đỏ: bỏ bước khe 6 dp (VLN-17 ở các cửa sổ mới); giữ bàn ở 50%
thay vì 40% (VLN-17); tính tỉ lệ gồm cả thanh (VLN-17 ở 411 × 256 thanh dưới 48).

**Chưa kiểm được:** máy thật (cỡ thật và thanh thật của các cửa sổ chia, chữ máy to, chữ đậm); TalkBack.

### 17.16 Đợt 20: sửa theo bản soát `8078602274` (head `4c83326`)

Phòng build sửa M-01 tới M-07 (dòng 3 của PLAY-1, commit `d86548f8`), rồi sửa dòng đó lần nữa theo `8079404084` (commit
`141a5a59`); em không sửa contract. Phần của phòng Duet, M-08 tới M-15, em đã kiểm từng điểm trên code trước khi sửa, cả tám
điểm đều đúng. Người dùng trả lời Q1 tới Q4 (ghi ở `8079232870`) và bốn điểm còn chờ (ghi ở `8079404084`): luật (3) chỉ cho
hai khoá `landscapes_1_10` và `landscapes_1_13`; ở cửa sổ không được miễn, tên khác không dưới 17 và không cắt; thanh giữ số
trong test; màn ngang khi bàn bằng 0 bỏ khung giấy. Sau đó người dùng chọn năm chỗ đổi cỡ và trả lời các câu theo sau
(`8080221222`, `8080860426`, `8081170422`, `8081298442`, `8081429069`; mục dưới). Bỏ câu trích, chỉ dẫn bản ghi. Lời chat, chưa phải §0.

| Điểm | Đã làm |
|---|---|
| M-08 | Ba chú thích trong code (`vintage_layout.dart`: chú thích `nameBoardGive` và chú thích bước khe khép; `vintage_play_screen.dart`: chú thích bước mức cuối) nay nêu cả luật (3): ở màn ngang, cửa sổ trên một phần ba mà bàn đã ở sàn và khe đã khép. Bỏ chữ "vừa qua mốc". |
| M-09 | Chú thích VLN-23: trong VLN-17, tên của game tới mức 14 ở 384 × 293 thanh trên và 411 × 268 thanh trên (chữ đậm), và ở 411 × 256 thanh dưới 48 và 360 × 293 thanh dưới 48 (mọi cỡ chữ). |
| M-10 | Tên nhóm VLN-17 thêm ngoại lệ thứ ba: ở màn ngang, bàn ở bốn phần mười và khe đã khép, chỉ hai tên Hokusai, tên đủ, 14 tới 16. |
| M-11 | Bỏ câu trích và giờ chat ở 3 chỗ trong code, 4 chỗ trong test và 2 chỗ trong tài liệu (dòng đợt 19 ở đầu tài liệu, dòng PR205G-01 ở mục 17.15); chỉ dẫn `8075652330`. |
| M-12 | Mức 35% thành một hằng số trong test (`_thirdMost`), VLN-17 dùng nó. VLN-25 mới: hai cửa sổ ngay dưới mức (412 × 342 thanh dưới 48 và 412 × 318 thanh trên 24, cùng 34,9%) là một phần ba, hai cửa sổ ngay trên mức (412 × 345 thanh dưới 48 và 412 × 321 thanh trên 24, cùng 35,2%) thì không; ở 411 × 268 thanh trên 24, tên dưới 17 đúng là hai tên Hokusai, cả hai đủ, từ 14 tới dưới 17, bàn ở sàn; mọi tên khác đủ, từ 17. VLN-17 thêm kiểm: ở cửa sổ không được miễn, tên dưới 17 phải là một trong hai tên Hokusai. VLN-17 thêm hai cửa sổ ngay dưới mức. Khoá test tính lại. |
| M-13 | Mục 17.13: ghi chú bốn dòng "A23 nửa dưới" không được miễn (`8058922266` mục 3; `8075652330` câu 4). Mục 17.14: ghi chú cách tính không thanh ở câu "tính cả thanh", ghi chú tỉ lệ không thanh dưới bảng PR205F-04, ghi chú luật (3) ở đoạn "Sàn 14 chỉ trong cửa sổ được miễn". Mục 17.15: bảng cửa sổ mới thêm cột tỉ lệ tính cả thanh, và một câu cho bốn cửa sổ được miễn mới. Lời của các mục cũ giữ nguyên, chỉ thêm ghi chú. |
| M-14 | Mục 17.8 bỏ tên mô hình. |
| M-15 | Mô tả PR theo head mới (sau lần đẩy). |
| Khoá theo tên (`8079404084` câu 1, 2) | Test đọc tên của hai khoá từ `content/manifest.json` (`_hokusaiKeys`; phải ra đúng hai tên). VLN-17 kiểm từng tên: ở cửa sổ không được miễn, tên dưới 17 phải là một trong hai khoá, mọi tên khác đủ và từ 17. Lối thoát cũ "màn ngang không cắt" nay chỉ cho tối đa hai tên dưới 17 (hai khoá) và không tên nào bị cắt; tên dọc từ 17 ở mọi cửa sổ (`8080860426`). Đo lại 67 cửa sổ × 5 cách đặt cỡ chữ (335 lượt) trên code đợt 20: không tên khác nào dưới 17 hay bị cắt; 24 cửa sổ tốt hơn bảng cũ (ít tên bị cắt hơn, ít nhãn hay dòng chủ đề phải bỏ hơn), không cửa sổ nào tệ hơn; bảng `measured` nay ghi đúng số đo ở head này. Test cho máy đọc màn hình (hai nút giữ tên khi nhãn dưới Preview và Hint bỏ) dời từ nửa dưới A23 384 × 428 thanh dưới 48, nơi nhãn nay còn, sang 384 × 402 thanh dưới 48, nơi nhãn vẫn bỏ. |
| Câu 4 (`8079404084` câu 4) | Màn ngang: bàn bằng 0 thì không vẽ khung giấy, ở màn chơi và màn hoàn thành (`matRect` và `doneMatRect` bằng 0), như màn dọc. Trước đây khung 1 tới 12 dp đứng trống ở cửa sổ rộng 328 tới 339 (không thanh cạnh) hay 362 tới 373 (thanh cạnh 48). VLN-26 mới: quét bề rộng 300 tới 400 dp, ba chiều cao, ba kiểu thanh, và ba cửa sổ có thể gặp trên màn máy, dựng trong test (339 × 200; 330 × 200 thanh trên; 373 × 240 thanh trên và thanh trái 48). Bỏ phần sửa thì VLN-26 đỏ. |
| Erratum | Các dòng "sửa tới" nay tới `141a5a59`, và danh sách commit của phòng build có `4c833264`, `d86548f8` và `141a5a59`. Em đọc dòng 3 của PLAY-1 ở `141a5a59`: luật (3) ghi hai khoá `landscapes_1_10` và `landscapes_1_13`; tên khác ở cửa sổ không được miễn không dưới 17 và không cắt, kể cả khi bàn ở sàn 40% và khe đã khép; mỗi máy ghi đủ hai thanh như VLN-17 (thanh trên 24 của A23 chia đôi cầm ngang là số ước); khi bàn bằng 0 không vẽ khung giấy, cả màn dọc và ngang. Code, test và tài liệu của đợt 20 khớp với dòng đó; dòng đó nói màn hoàn thành, code bỏ khung ở cả màn chơi. Dòng 3 chưa nói về năm chỗ đổi cỡ ở dưới, và còn ghi khung truyện cầm dọc của tablet lớn là 40% chiều cao: đợt 20 lệch câu đó (chỗ lệch 4 ở dưới). |

**Hai cửa sổ mới trong VLN-17** (số tên, theo thứ tự chữ 0,85 · 1 · 1,35 · 2 · chữ đậm):

| Cửa sổ | Tỉ lệ | Tính cả thanh | Bàn không tên | Loại | Bị cắt | Dưới 17 | Nhỏ nhất |
|---|---|---|---|---|---|---|---|
| 412 × 342 thanh dưới 48 | 294 / 843 = 34,9% | 37,4% | 73 dp | một phần ba, được miễn | 0 | 0 · 0 · 0 · 0 · 2 | 16 |
| 412 × 318 thanh trên 24 | 294 / 843 = 34,9% | 34,8% | 73 dp | một phần ba, được miễn | 0 | 0 · 0 · 0 · 0 · 2 | 16 |

Cố ý làm hỏng test, mỗi lần một chỗ, cả 4 làm test đỏ: mức 0,36 thay 0,35 (VLN-25); mức 0,34 (VLN-25); tính tỉ lệ gồm cả
thanh (VLN-25); chỉ cho một tên Hokusai dưới 17 (VLN-25 và VLN-17 ở 411 × 268 thanh trên 24).

**Năm chỗ đổi cỡ và các quyết sau đó** (`8080221222`; sáu trả lời ở `8080860426`; A tới E ở `8081170422`, lời người dùng ở
`8081298442`; mảnh hai bên mốc 600 ở `8081429069`; lời chat 26/12/2026, chưa phải §0; các chỗ lệch PLAY-1 kê ở `8080221430`
và `8080860666`). Số đích lấy từ bản tính hình học trên `4c83326` (tính bằng hàm bố cục, chưa chạy trên máy; mục H-01 tới H-05, chưa có bản ghi
trên issue #2); số tính trên code đợt 20 khớp số đích, trừ H-02 (dưới).

| Chỗ | Code đợt 20 |
|---|---|
| 1. Cột tên màn ngang 100 thay 128 | Bàn vuông: cột 100; hai bậc cho cửa sổ hẹp (96 khi bàn dưới 280, 62 khi bàn dưới 240) giữ nguyên (`8080860426` điểm 7). Tên vẫn theo các luật đã chốt: đủ, từ 17, trừ hai khoá của luật (3). *Đợt 21: người dùng giữ hai trần 280 và 240 (và 311, 273 với bàn không vuông) sau bản soát `8084920012` điểm 1; dòng này vẫn đúng. Lý do ở mục 17.17.* |
| 2 và 5. Mảnh khay cầm dọc khi chiều cao ghìm bàn | Mảnh nhỏ lại vừa đủ cho bàn lấy hết chiều cao, không dưới `min(80, max(48, làm tròn lên của 0,75 × cỡ thường))` (`8081429069`; `8081170422` C và E). Đây là mức dưới, không phải cỡ cố định. Ở điện thoại cỡ thường 48 tới 75, nên mức dưới là ba phần tư, không dưới 48; ở máy gập và tablet cỡ thường 107 tới 120, nên mức dưới là 80. Mức dưới khác "ba phần tư" chỉ ở cửa sổ có cỡ thường trên 106 (rộng 556 tới 599 khi cầm dọc là điện thoại), nên không có bậc nhảy ở mốc 600: 599 × 960 và 600 × 960 đều 564 không thanh, 512 có thanh trên 24 và dưới 48. Bàn đã rộng hết màn thì mảnh giữ cỡ. |
| 3. Cạnh ngắn từ 600, cầm ngang, ghép xong | Khung truyện rộng ít nhất 360 dp trước, tranh lấy phần còn lại, tới cỡ khung giấy lúc chơi (`8080860426` điểm 4 và 8; `8081170422` D). Tranh vẫn bên trái, khung truyện bên phải. Thay kiểu chia đôi chọn ngày 22/12. Điện thoại cầm ngang (640 × 360) không có khung 360. |
| 4. Cạnh ngắn từ 600, cầm dọc, ghép xong | Tranh bằng khung giấy lúc chơi; khung truyện là phần còn lại, cao `max(300, h − 12 − cao khung giấy lúc chơi)`; khi không đủ 300 thì khung giữ 300, tranh lấy phần còn lại (`8081170422` B). Bỏ hẳn 40% và 52% cho lớp này. Điện thoại giữ 52% và sàn 300 (`8080860426` điểm 5). *Đợt 21: 52% và 40% trở lại làm mức khung truyện được giữ khi tranh còn chỗ to thêm (phần dư trả cho tranh), để tranh không nhỏ hơn ở `4c83326`; tranh đã hết bề rộng thì khung truyện vẫn lấy phần còn lại và có thể cao hơn mức đó (mục 17.17).* |
| Tablet lớn cầm ngang: truyện cuộn | Người dùng chọn giữ tranh to (`8080860426` điểm 8): ở 1280 × 800, khung truyện hẹp lại (366 tới 590, theo dáng bàn của từng tranh) nên sau Skip truyện cỡ 21 phải cuộn ở 73 trên 125 truyện khi có thanh hệ thống, 90 khi không có; trước Skip 106 và 121 truyện hiện đủ chữ; ở 1024 × 768 cả 125 truyện phải cuộn sau Skip, trước Skip hiện đủ 48 (có thanh) và 92 (không thanh); 1366 × 1024 không truyện nào. *Đợt 21 sửa số: bản đợt 20 ghi 54 và 81, coi bàn của mọi tranh là vuông; 54 tranh `full` có bàn theo dáng tranh, nên khung truyện hẹp hơn.* Chữ truyện vẫn 21, tên 22 tới 26. Bấm Skip: truyện tới cuối, ba nút và dòng giờ chơi hiện trong khung nhìn và bấm được ngay; trước Skip có mũi tên báo còn chữ (VTS-01). |
| Lỗi bàn nhỏ cầm ngang | Mức cần là bàn lấy hết chỗ trống; cửa sổ rộng thêm thì bàn không nhỏ lại; bàn của tranh dọc lấy hết chiều cao trống; không dùng mốc ô 48 dp hay 40% cỡ gốc (`8080860426` điểm 1). H-01: bàn không vuông nay dùng cùng hai bậc 96 và 62 với bàn vuông (bề rộng lấy số lớn nhất của `room − 100`, `min(room − 96, 311)`, `min(room − 62, 273)`; chiều cao lấy hết). Luật "không nhỏ lại" chỉ cho màn ngang (`8081170422` A). |
| H-02, làm lại | Lần đầu em sửa H-02 bằng cách cho bàn lấy lại chỗ của dòng chủ đề khi dòng đó bỏ (568 × 320 chữ 1,35: bàn 78 lên 108). Quét bề rộng cửa sổ với tên thật thì cách đó làm bàn nhỏ lại 2 tới 75 dp, một lần, khi cửa sổ rộng tới chỗ dòng chủ đề quay lại, với tên rất dài (từ 66 chữ). Cách làm lại: bàn giữ ở sàn như trước, và tên giữ cỡ nhỏ nhất của nó (đọc như 17) khi dòng chủ đề đã bỏ hay hai khe đã khép, không vẽ to hơn vào chỗ trống đó. Như vậy luật "tên nhỏ về 17 trước, rồi bàn mới nhường" đúng, và bàn không nhỏ lại khi cửa sổ rộng ra. Ở 568 × 320 chữ 1,35, hai tên dài nhất nay đọc 17 thay 20,3, bàn vẫn 78. |

**Các chữ chưa có định nghĩa, nay đã chốt** (lời chat, chưa phải §0):

- **Máy gập và tablet** (chỗ 2, 3, 4): cửa sổ có cạnh ngắn từ 600 dp, cầm dọc hay cầm ngang (`8081170422` D). Cầm dọc thì cạnh
  ngắn là bề rộng, nên khớp "rộng từ 600" của `8080860426` điểm 3. Có chỗ đọc chỗ 3 là "cửa sổ ngang rộng từ 600 dp"; cạnh
  ngắn là đúng, vì điện thoại cầm ngang cũng rộng hơn 600 (A23 784,7 × 359,8; 844 × 390; 915 × 412) mà phải giữ cách chia hôm
  nay. Lớp này gồm 673 × 841, 852 × 883, máy gập cầm ngang 841 × 673 và mọi tablet.
- **Chiều cao ghìm bàn** (chỗ 2, 5): với cỡ mảnh hôm nay, bàn thấp hơn bề rộng còn lại. Tính theo dáng tranh từ vuông tới 1,5
  (tranh dọc tính như tranh vuông), ở mọi cửa sổ cầm dọc, gồm cả hai nửa màn chia đôi.
- **Dáng ngắn** (chỗ 5): mọi điện thoại cầm dọc mà chiều cao ghìm bàn (`8080860426` điểm 2; 360 × 640 là ví dụ), nên đổi cả
  384 × 729, 411 × 731, 360 × 740, 320 × 568 và nửa dưới A23 chia đôi. A23 (384 × 856 có thanh), 412 × 915 và 360 × 800 không
  đổi.
- **Một phần tư** (chỗ 5): làm tròn lên (`8081170422` E: 0,75 × 69 = 51,75 thành 52), không dưới 48, và mức dưới không trên 80
  (`8081429069`).
- **360** (chỗ 3): bề rộng khung truyện, chỉ ở cửa sổ cạnh ngắn từ 600 cầm ngang (`8081170422` D). Ở máy gập 841 × 673 khung
  truyện thắng: tranh ghép xong 440 dp, bàn lúc chơi 464.
- **Mức cần**: như dòng "Lỗi bàn nhỏ cầm ngang" ở bảng trên.
- **Điện thoại giữ 52%**: giữ sàn 300.

**Số trước và sau** (hàm xếp màn, tranh vuông, 16 mảnh; trước là `141a5a59`, sau là đợt 20; "tranh ghép xong" là cả khung
giấy, ảnh bên trong nhỏ hơn 12 dp):

| Cửa sổ (thanh) | Bàn | Mảnh khay | Tranh ghép xong | Khung truyện |
|---|---|---|---|---|
| 360 × 640 (trên 24, dưới 48) | 217 → 242 | 64 → 48 | 256 | 344 × 300 |
| 320 × 568 (24, 48) | 159 → 170 | 55 → 48 | 184 | 304 × 300 |
| 411 × 731 (24, 48) | 291 → 319 | 75 → 57 | 304 | 395 × 343 |
| 360 × 740 (24, 48) | 317 → 332 | 64 → 54 | 309 | 344 × 347 |
| 384 × 729 | 350 → 356 | 69 → 65 | 328 | 368 × 369 |
| A23 384 × 856 (27, 48) | 356 | 69 | 363 | 368 × 406 |
| A23 chia đôi, nửa dưới 384 × 428 (dưới 48) | 11 → 37 | 69 → 52 | 58 | 368 × 300 |
| 599 × 960 và 600 × 960 | 509 → 564 | 116 → 80 | | |
| 599 × 960 và 600 × 960 (24, 48) | 457 → 512 | 116 → 80 | | |
| 673 × 841 | 384 → 445 | 120 → 80 | 382 → 457 | 657 × 427 → 657 × 352 |
| 852 × 883 | 426 → 487 | 120 → 80 | 402 → 499 | 836 × 449 → 836 × 352 |
| 600 × 960 (24, 48) | 457 → 512 | 116 → 80 | 414 → 524 | 584 × 462 → 584 × 352 |
| 768 × 1024 (24, 48) | 515 → 576 | 120 → 80 | 559 → 588 | 752 × 381 → 752 × 352 |
| 800 × 1280 (24, 48) | 771 → 772 | 120 → 119 | 713 → 784 | 784 × 483 → 784 × 412 |
| A23 784,7 × 359,8 | 329 | 56 | 342 | 343 × 341 |
| 720 × 360 | 315 → 330 | 56 | 342 | 310 × 320 |
| 841 × 673 (24, 24) | 436 → 464 | 56 | 430 → 440 | 370 × 370 → 360 × 380 |
| 960 × 600 (24, 48) | 516 | 64 | 489 → 528 | 430 × 429 → 360 × 499 |
| 1024 × 768 (24, 48) | 581 → 609 | 69 | 521 → 623 | 462 × 696 → 360 × 696 |
| 1280 × 800 (24, 48) | 716 | 90 | 649 → 728 | 590 × 728 → 451 × 728 |
| 1280 × 800 | 770 | 90 | 649 → 782 | 590 × 782 → 397 × 782 |

Ở 800 × 1280 chiều cao ghìm bàn 1 dp, nên mảnh nhường 1 dp và bàn lấy hết bề rộng. 360 × 640 không thanh: bàn 269 → 294;
427 × 640: 246 → 275. A23 cầm ngang với tranh 1,5: bàn 379 × 253 lên 407 × 271 (cột 100). Trong 303.360 cỡ cửa sổ và dáng
tranh tính bằng hàm xếp màn ở head (chưa chạy trên máy): 0 bàn nhỏ hơn trước, 141.553 bàn to hơn; cầm ngang và khi cửa sổ cao ra, không chỗ nào bàn nhỏ lại
khi cửa sổ to ra (trước có 624 chỗ cầm ngang); không chỗ nào ra ngoài vùng an toàn; ở cửa sổ cạnh ngắn từ 600 cầm ngang, khung
truyện không hẹp dưới 360 ở chỗ trước đây đã từ 360. 64 cửa sổ dọc ghim trong test, ba dáng tranh: không bàn nào nhỏ hơn ở
`4c83326` (VLS-03).

**Ô bàn ở máy nhỏ cầm ngang** (16 mảnh, ô = bàn / 4, chữ máy 1,35; tên dài nhất của game / tên ngắn; trước → sau):

| Cửa sổ (thanh) | Tên dài nhất | Tên ngắn |
|---|---|---|
| 640 × 360 | 53,8 | 66,8 |
| 640 × 360 (trên 24, phải 48) | 45,3 | 58,3 |
| 568 × 320 | 28,8 | 55,8 |
| 568 × 320 (trên 24, trái 48) | 19,5 | 47,3 |
| 533 × 320 (trên 24, trái 48) | 16,0 | 38,5 |
| 720 × 360 | 73,8 | 78,8 → 82,5 |

Số 41 dp ở 640 × 360 của đợt 12 nay là 53,8. Ô nhỏ còn ở bốn cửa sổ nhỏ nhất trên đây, chủ yếu với tên dài, khi bàn ở sàn 40%
cho tên; đó là mức người dùng giữ (`8080860426` điểm 1: luật 40% khi tên dài giữ như cũ).

**Sàn 14 của tên ngang trong code không gắn với hai khoá** (`8080860426` nêu ở `vintage_play_screen.dart`): sàn đó phục vụ cả
cửa sổ được miễn, nơi mọi tên ngang được tới 14, và code không biết cửa sổ nào được miễn (cỡ màn sau một cửa sổ chia không có
trong code). Gắn sàn vào hai khoá thì tên khác trong cửa sổ được miễn sẽ bị cắt. Luật theo tên được giữ bằng test: VLN-17 kiểm
từng tên ở 67 cửa sổ, VLN-25 ở mốc 35%; một tên mới cần dưới 17 ở cửa sổ không được miễn sẽ làm VLN-17 đỏ, như `8079404084`
câu 2 muốn. Màn dọc không có sàn 14: VLN-17 nay đòi tên dọc từ 17 ở mọi cửa sổ (dòng 3 của PLAY-1: sàn 14 chỉ cho màn ngang).

**Chỗ lệch cho Paul** (theo `8080221430`, `8080860666`, `8081170422`; em không sửa contract):

1. Cột tên 100: PLAY-1 chưa có quy định cột tên; tài liệu cũ ghi cột không hẹp hơn mức tối thiểu đang có (128), mock vẽ 140.
2. Mảnh khay cầm dọc với mức dưới `min(80, max(48, làm tròn lên 0,75 × cỡ thường))` khi chiều cao ghìm bàn: lệch PLAY-1 dòng 17
   và 284 (§2.17 (B): thân mảnh không nhỏ hơn nền) và dòng 375 (quyết (a) ngày 21/12, `7907453012`: thiếu chỗ thì thân giữ nền,
   bàn nhận phần thiếu); 80 thấp hơn nền 92 của §2.12; dựa vào §0.4 (dòng 69 tới 71). *Đợt 21 sửa: trước ghi "đề xuất, chờ
   Paul"; dòng 33 của PLAY-1 ghi Paul đã duyệt §0.4 ở comment `7839783342` (PR #177, 18/12/2026); tiêu đề "chờ
   Paul phán" ở dòng 69 là hồ sơ lúc soạn.* Ở điện thoại thấp và
   máy gập, cỡ mảnh còn tuỳ dáng tranh: tranh rộng lấy hết bề rộng thì cần mảnh nhường ít hơn.
3. Cạnh ngắn từ 600 cầm ngang, ghép xong: PLAY-1 chưa có quy định màn hoàn thành ngang; đổi kiểu chia đôi 22/12; khung truyện
   rộng ít nhất 360 dp và giữ trước tranh.
4. Cạnh ngắn từ 600 cầm dọc, ghép xong: dòng 3 của PLAY-1 ghi khung truyện cầm dọc của tablet lớn là 40% chiều cao (quyết
   `8055136060` mục 2); nay khung truyện là phần còn lại, sàn 300: 800 × 1280 có thanh còn 412 (34% chiều cao an toàn), 768 ×
   1024 còn 352; 52% của máy gập (tài liệu mục 17.8 và 17.11) cũng bỏ. Điện thoại 52% với sàn 300 chưa có trong PLAY-1.
5. Dòng 3 của PLAY-1 ghi luật cho tên khác "đã có trong mã và test ở bản Duet `1aba519`": ở head này luật đó có trong test
   (VLN-17 theo tên), không có trong code (đoạn trên).

**Biết mà để sau** (từ bản tính hình học bằng hàm bố cục, chưa chạy trên máy; đợt 20 không sửa):

- H-03: 411 × 256 thanh dưới 48, giữa hai mũi tên khay còn 12 dp (6 dp ở chữ 1,35); vẫn kéo mảnh lên được.
- H-04: khung truyện cầm ngang ở máy gập mở thấp hơn chỗ có (841 × 673 nay 360 × 380, còn trống trên và dưới).
- H-05: nét viền 1 dp vẽ ngoài `matRect`, cầm ngang lấn 1 dp vào thanh trên.
- Cầm dọc, bàn có thể nhỏ đi khi cửa sổ rộng ra (người dùng chấp nhận, `8081170422` A; 17.066 trên 303.360 cỡ tính bằng hàm bố cục, chưa chạy trên máy; trước 28.418),
  nhưng không bàn nào nhỏ hơn ở `4c83326`.

**Test đổi theo luật mới** (test của PR này; test có từ trước PR không đổi):

- VLS-01: số màn hoàn thành ở 1280 × 800; khung truyện cầm dọc: cửa sổ cạnh ngắn từ 600 là phần còn lại, sàn 300 (thêm 600 ×
  1400 có thanh, nơi khung truyện cao hơn 52%), điện thoại 52% như cũ.
- VLS-03 mới, 6 test: cầm ngang không bàn nào nhỏ lại khi cửa sổ rộng hay cao thêm (sáu dáng tranh, ba kiểu thanh); bàn cao lấy
  hết chiều cao còn trống; mảnh khay cầm dọc; tranh ghép xong to bằng khung giấy lúc chơi; 64 cửa sổ dọc đã ghim, ba dáng tranh,
  không bàn nào nhỏ hơn ở `4c83326` (số của `4c83326` ghi sẵn trong test); cao 960, rộng 556 tới 960, bàn dọc không nhỏ lại,
  599 và 600 đều 564 không thanh và 512 có thanh, mảnh 80 (từ 961 cửa sổ rộng hơn cao, xếp theo màn ngang). Chạy trên code
  `141a5a59`, bốn test đầu và test cao 960 đỏ.
- VRB-01: số gốc của bàn vuông ở 384 × 729, 1280 × 800 và 800 × 1280; ca bàn không vuông: khay và nút giữ chỗ, trừ khi chiều
  cao ghìm bàn vuông, khi đó tranh rộng cần mảnh nhường ít hơn (mảnh to hơn, đáy khay giữ).
- VTS-01: truyện ở 1280 × 800 nay có thể cuộn: test bấm Skip rồi kiểm truyện tới cuối, chữ 21, ba nút và dòng giờ chơi trong
  khung nhìn và bấm được; thêm test mũi tên báo còn chữ trước Skip.
- VLN-11: 960 × 600 tính tranh ghép xong theo luật chỗ 3.
- VLN-17: khoá theo tên; tên dọc từ 17 ở mọi cửa sổ; ở màn ngang, bàn ở sàn cho tên thì tên đọc tối đa 17 (H-02); bảng số đo
  mới; test máy đọc màn hình dời cửa sổ (bảng trên).
- VLN-26 mới (bàn bằng 0, không khung giấy). VLN-27 mới: ba chiều cao, hai cỡ chữ, bốn tên dài nhất và một tên ngắn, bề rộng từ
  361 tới 1000 mỗi 3 dp: bàn ngang không nhỏ lại khi cửa sổ rộng ra; chạy trên cách sửa H-02 lần đầu thì đỏ.

Ảnh trước và sau (A23, máy gập, tablet, 360 × 640; dọc và ngang; màn chơi và ghép xong; sáng và tối) nằm trong thư mục dự án
của phòng Duet, không trong repo.

### 17.17 Đợt 21: sửa theo hai bản soát trên head `64563a8` (F-1, F-2, số truyện; verdict `8084920012`)

Phòng Game design soát `64563a8` hai lần. Bản soát thứ nhất: không lỗi nặng hay vừa; hình học màn chơi đạt; màn hoàn thành đạt
nếu sửa F-2; ba lỗi nhẹ (F-1, F-2, F-3) và một chỗ sai số trong tài liệu. Em kiểm từng điểm trên code trước khi sửa: cả bốn đúng,
và F-2 rộng hơn bản soát nêu. F-3 (cửa sổ rất nhỏ nay có bàn 1 tới 23 dp) giữ như cũ: đó là cỡ cửa sổ đã miễn. Verdict thứ hai
`8084920012` (CHỈNH, 9 điểm) soát cùng head. Người dùng trả lời trong chat, ghi nhận ở `8084403456` (xếp sát khay) và
`8085413655` (giữ trần bàn ngang; xếp sát ở mọi máy gập mở và tablet; sửa giờ, địa danh và câu nêu xác nhận). Câu trả lời từng
điểm của Paul, người dùng chuyển lại trong chat, ghi nhận ở `8086189333`: điểm 4 nhận khung truyện cầm dọc ở máy gập và tablet
là phần còn lại, ít nhất 300; điểm 6 nhận khay xếp sát và mũi tên 70% bề rộng khay; điểm 11 nhận chung các chỗ lệch ở mục 3,
gồm cỡ bàn cầm ngang. Lời chat, chưa phải §0, chưa phải lời cho gộp.

| Điểm | Đã làm |
|---|---|
| F-2 | Cầm dọc ở máy gập và tablet (cạnh ngắn từ 600), tranh ghép xong bằng khung giấy lúc chơi (đợt 20, `8081170422` B), nên ở chỗ khung giấy lúc chơi nhỏ so với chiều cao, tranh ghép xong nhỏ hơn ở `4c83326`. Em tính bằng hàm bố cục ở head (chưa chạy trên máy) ảnh bên trong khung giấy (tranh người chơi thấy) ở 327.336 trường hợp cầm dọc (rộng 600 tới 996, cao từ bằng bề rộng tới 1500, ba kiểu thanh, 23 dáng tranh): ở `64563a8` có 25.096 trường hợp nhỏ hơn, không chỉ ở cửa sổ gần vuông thấp mà cả tranh dọc ở cửa sổ cao (nặng nhất tranh `focal_crop` dáng 0,601 ở 702 × 1492: 514 × 856 còn 405 × 674). Sửa: khi tranh còn chỗ to thêm, khung truyện không giữ quá phần nó có ở `4c83326` (52%, tablet lớn 40%), phần dư trả cho tranh; tranh đã hết bề rộng thì khung truyện vẫn lấy phần còn lại, có thể cao hơn mức đó; ở chỗ còn lại vẫn theo luật đợt 20. Chỉ dùng mức 52% như bản thử của bên soát thì còn 8.345 trường hợp nhỏ hơn, ở tablet lớn. Với mức theo phần cũ: 0 trường hợp nhỏ hơn trong 327.336 cầm dọc; điện thoại cầm dọc 0, trừ 1.978 trường hợp ở cửa sổ hồi `4c83326` không có bàn (F-3). Cầm ngang: trước điểm 2 bên dưới cũng 0 trong 571.803 trường hợp (rộng 480 tới 1400); điểm 2 làm tranh ghép xong hẹp đi ở một dải, ghi ở dòng điểm 2. Khoảng 2% bên soát thấy ở 600 × 600 có thanh là viền giấy: tranh lúc chơi to hơn nên viền giấy quanh tranh ghép xong mỏng hơn, còn ảnh bên trong to hơn (606 × 606, tranh 2,42: khung giấy 590 × 269 còn 590 × 262,5, ảnh rộng hơn). |
| F-1 | Cầm dọc, khi mảnh khay nhỏ hơn một phần ba khay, ô của mỗi mảnh không rộng hơn làm tròn lên của 1,54 × cỡ mảnh. Gồm mảnh nhỏ lại vì chiều cao ghìm bàn (`8084403456`) và mảnh dừng ở trần 120 trên tablet và máy gập mở (`8085413655` mục 5). Luật: `slotWidth = core < floor(thirds / 1,54) ? min(thirds, ceil(core × 1,54)) : thirds`, `thirds = floor((inner − 12) / 3)`. Bàn và cỡ mảnh không đổi. Máy mà mảnh lấp đủ một phần ba khay giữ ba ô một hàng: A23, 412 × 915, 360 × 800, 600 × 1400 có thanh (ở đó xếp sát chỉ hẹp ô tối đa 1,5 và lòi một mẩu mảnh thứ tư). Kéo mảnh, mũi tên và thanh cuộn vẫn đúng với mảnh cuối thấy một phần: chạm vào phần thấy được thì nhấc mảnh lên được; phần khuất sau mép khay không nhận chạm; mũi tên đưa tới mảnh cuối thấy trọn, thanh cuộn tới cuối. |
| Số truyện phải cuộn | Mục 17.16, dòng "Tablet lớn cầm ngang", và ghi chú đầu `vintage_tablet_side_test.dart` nay ghi số theo dáng thật của bàn từng tranh (bảng dưới). Em tính lại bằng hàm bố cục, chữ đo bằng phông của game trong test: khớp số bên soát. Code không đổi. |

**Verdict `8084920012`, từng điểm:**

| Điểm | Đã làm |
|---|---|
| 1. Trần 280/240 và 311/273 | Giữ, theo `8085413655` mục 4 (thay quyết bỏ trần ở `8080860426`); mục 1 của verdict không còn là lỗi. Lý do: bỏ trần thì cột tên phải xuống 62 để bàn không nhỏ lại; em tính bằng hàm bố cục, với chữ đo bằng phông của game trong test (chưa chạy trên máy), ở 640 × 360, 667 × 375, 800 × 600 và 841 × 673: 41 tới 46 trên 125 tên nhỏ đi và 30 tới 35 tên thêm dòng, có tên từ 25 xuống 17, và dòng chủ đề bị cắt (ví dụ "LANDM…" ở 640 × 360); bàn chỉ to thêm khoảng 30 (640 × 360: 267 → 301). Với trần, bàn ngang không bao giờ nhỏ lại khi cửa sổ rộng thêm, chỉ đứng yên một đoạn (ví dụ H = 300, bàn đứng ở 228 cho W từ 568 tới 600, như verdict tính). Dòng "1. Cột tên màn ngang 100 thay 128" ở mục 17.16 vẫn đúng; code có chú thích lý do ở chỗ trần. |
| 2. Khung truyện ngang dưới 360 | Sửa. Cầm ngang, cạnh ngắn từ 600: khung truyện giữ 360 trước, tranh lấy phần còn lại; điện thoại giữ cách chia đôi. 700 × 600: khung 300 → 360, khung giấy tranh ghép xong 359 → 299; 800 × 600: 350 → 360, tranh 409 → 399; 841 × 673 và rộng hơn: không đổi. Tranh ghép xong hẹp đi chỉ ở dải này (cạnh ngắn từ 600, rộng tới khoảng 820). Test VLS cầm ngang đổi theo (dòng "Elsewhere on its side"): từ cạnh ngắn 600 khung truyện ≥ 360 và chạm mép phải vùng an toàn; điện thoại giữ cận chia đôi như cũ; 700 × 600 và 800 × 600 ghim 360. |
| 3. Lối thoát trong test tên | Bỏ `spared \|\| (device.landscape && cutMost == 0 && underMost <= 2)` ở VLN-17. Cửa sổ không được miễn: mọi tên kiểm từng tên (đủ; dưới 17 chỉ hai khoá `landscapes_1_10`, `landscapes_1_13`, ở màn ngang, bàn ở sàn 40%, khe đã khép). |
| 4. Chú thích tầng bố cục | `nameBoardGive` và chú thích khép khe nay nêu đúng hai khoá và nói code không phân biệt tên; luật theo tên do VLN-17 và VLN-25 giữ. |
| 5. Lời chat trích nguyên | Bỏ ở 12 chỗ (tài liệu 6, code 3, test 3); nay dẫn ghi nhận `7992793330`. |
| 6. Câu nêu xác nhận | Dòng 3: bản vẽ chốt James duyệt trong chat, chưa phải §0. Mục 7.3 (hai chỗ): comment `7974853417` ký tên Paul, đăng từ tài khoản chủ repo, không tính là §0. Mục 13 (PR nền): "nếu Paul duyệt thì gộp trước". |
| 7. Giờ kèm múi giờ, địa danh | Phần của tài liệu này: bỏ giờ kèm địa danh ở dòng nguồn mục 15. Phần PLAY-1 dòng 3 là tệp của phòng build, đã sạch ở `d943353`; đợt này đặt lên trên commit đó, dòng 3 giữ nguyên. |
| 8. Số cũ | Mục 17.13: ghi chú bảng cửa sổ dưới 72 dp là số của đợt 17. Mục 17.14: câu tỉ lệ một phần ba sửa sang cách không tính thanh, ghi cách cũ; câu (3) thêm ghi chú luật Hokusai; dòng PR205F-06 và đoạn "Sàn 14" ghi 54 cửa sổ là số đợt 18 (từ đợt 20 là 67: 64 cửa sổ nhỏ và 3 cửa sổ A23); ba dòng một phần ba và phần A23 ghi tỉ lệ không tính thanh; tiêu đề "Sàn 14" ghi là tiêu đề đợt 18. Các câu "VLN-17 nay N cửa sổ" ở đợt 16 tới 19 ghi "lúc đó". Mô tả PR: số 65 và 54 ghi rõ là số của đợt 19 và 18. |
| 9. Giới hạn chữ dòng | `vintage_tablet_side_test.dart`: chú thích vì sao sàn là 28 (từ đợt 20 tranh giữ cỡ, khung truyện có thể hẹp tới 360, một dòng cỡ 21 chứa từ 29 chữ). |

**Khay cầm dọc** (16 mảnh; ô trước → sau; số mảnh thấy một lúc trước → sau):

| Cửa sổ (thanh) | Cỡ mảnh | Ô | Mảnh thấy |
|---|---|---|---|
| 600 × 960 (trên 24, dưới 48) | 80 | 179 → 124 | 3 → 4,3 |
| 673 × 841 (24, 24) | 80 | 204 → 124 | 3 → 4,9 |
| 852 × 883 (24, 24) | 80 | 263 → 124 | 3 → 6,2 |
| 768 × 1024 (24, 48) | 80 | 235 → 124 | 3 → 5,6 |
| 1024 × 1366 (24, 48) | 80 | 321 → 124 | 3 → 7,6 |
| 800 × 1280 (24, 48) | 119 | 246 → 184 | 3 → 4 |
| 800 × 1280 không thanh | 120 | 246 → 185 | 3 → 4 |
| 1200 × 1920 (24, 48) | 120 | 379 → 185 | 3 → 6,1 |
| 360 × 640 (24, 48) | 48 | 99 → 74 | 3 → 4 |
| 411 × 731 (24, 48) | 57 | 116 → 88 | 3 → 3,9 |
| A23 384 × 856 (27, 48) | 69 | 107 | 3 |


**Truyện ở tablet lớn cầm ngang** (chữ 21, cả 125 truyện; bàn theo dáng tranh: 54 tranh `full` theo dáng tranh tới 1,5, 71 tranh
`focal_crop` bàn vuông; trong ngoặc là số đợt 20 ghi, coi mọi bàn là vuông):

| Cửa sổ | Khung truyện rộng | Trước Skip hiện đủ chữ | Sau Skip phải cuộn |
|---|---|---|---|
| 1280 × 800, có thanh | 366 tới 590 | 106 | 73 (54) |
| 1280 × 800, không thanh | 366 tới 590 | 121 | 90 (81) |
| 1024 × 768, có thanh | 360 tới 455 | 48 | 125 |
| 1024 × 768, không thanh | 360 tới 419 | 92 | 125 |
| 1366 × 1024, có thanh | 388 tới 627 | 125 | 0 |

Truyện nào phải cuộn cũng có mũi tên báo còn chữ; bấm Skip thì truyện tới cuối, dòng giờ chơi và ba nút hiện trong khung nhìn
và bấm được ngay (VTS-01). Người dùng chọn giữ tranh to dựa trên số cũ; điều phối đã báo số đúng, lựa chọn giữ nguyên trừ khi
người dùng đổi.

**Hai chỗ lệch PLAY-1 thêm vào mục 3** (bên điều phối chỉ ra; em kiểm ở PLAY-1 tại `d943353`):

- **A7, cỡ bàn ngang:** PLAY-1 §2.3 ghi bàn vuông ngang `S = min(H − 16, 0,575 · W)` với H là body dưới AppBar, A23 288 theo
  §0.2(b); PLAY-1 dòng 33 ghi Paul duyệt §0.2 tới §0.4 ở comment `7839783342` (PR #177, 18/12/2026; em đọc comment đó ở nguồn).
  Bàn vintage khác, có trần hay không: A23 cả màn nằm ngang 335, 640 × 360 là 267 (công thức với AppBar 56 ra 288). Chờ Paul phán.
- **B7, ô khay:** PLAY-1 §2.12 ghi `pitchW = max(48, pw + 12)`, §2.17(B) giữ công thức đó. Khay vintage dùng một phần ba khay, và
  từ đợt này làm tròn lên của 1,54 × cỡ mảnh ở máy gập mở và tablet. Chờ Paul phán. *Sửa câu của đợt 21 trước: em đã ghi "PLAY-1
  không ghi ba mảnh một hàng cho khay vintage, nên chỗ này không vào danh sách PLAY-1"; câu đó sai, khay lệch PLAY-1 ở công
  thức ô.* Cách cuộn (khay vintage là dải cuộn bằng vuốt và ◀ ▶ như §2.12, không lật trang ba mảnh; mũi tên đi 0,7 khung nhìn
  thay vì một khung nhìn, quán tính theo Flutter) đã có ở dòng B6.
- Dòng 2 của danh sách lệch ở mục 17.16 (mảnh khay dưới nền): dòng 33 của PLAY-1 ghi §0.4 đã được Paul duyệt ở `7839783342`;
  trước ghi "đề xuất, chờ Paul".

**Chỗ lệch cho Paul** (em không sửa contract):

1. Khay cầm dọc xếp sát (F-1): lệch bản vẽ gốc đã duyệt (ba mảnh một hàng; mục B3 và phần "Dọc" ở đầu tài liệu) và lệch
   PLAY-1 §2.12, §2.17(B) ở công thức ô (dòng B7). Theo `8084403456` và `8085413655` mục 5.
2. Khung truyện cầm dọc ở máy gập và tablet (F-2): luật đợt 20 là "phần còn lại, sàn 300" (`8081170422` B); nay thêm một mức:
   khi tranh còn chỗ to thêm, khung truyện không giữ quá phần nó có ở `4c83326` (52%, tablet lớn 40%), phần dư trả cho tranh, nên
   ở chỗ khung giấy lúc chơi nhỏ so với chiều cao, tranh ghép xong to hơn khung giấy lúc chơi. Đây không phải trần của khung
   truyện: tranh đã hết bề rộng thì khung truyện vẫn lấy phần còn lại, có thể cao hơn mức đó (bên soát tính bằng hàm bố cục, chưa chạy trên máy, với 125 tranh: 800 × 1280
   có thanh, 109 tranh có khung truyện trên 40%, cao nhất 71,7%; 600 × 960 có thanh, 27 tranh trên 52%). Điểm 4 của `8086189333` nhận luật đợt 20 ("phần còn lại, ít nhất 300"); mức này
   có sau câu trả lời đó, nên là chỗ lệch thêm. Dòng 3 của PLAY-1 đã sửa cho khớp ở `0adaa69` (*đợt 23 sửa câu này*).
   *Đợt 22: Paul trả lời trong chat là nhận mức này (tranh ghép xong to hơn lúc chơi ở vài cửa sổ hiếm; câu 5 của `8087066075`); chưa phải §0.*
3. Trần bàn ngang 280/240 và 311/273 với bậc cột tên 96 và 62 (`8085413655` mục 4): bàn đứng yên một đoạn khi cửa sổ rộng thêm.
4. Khung truyện ngang từ cạnh ngắn 600 rộng ít nhất 360, giữ trước tranh (verdict điểm 2): tranh ghép xong hẹp đi ở dải rộng tới
   khoảng 820.
5. Cỡ bàn ngang (A7).

**Test mới và test đổi** (test của PR này; test có từ trước PR không đổi):

- VLS-02 mới: cầm dọc, mảnh nhỏ hơn một phần ba khay thì ô bằng làm tròn lên của 1,54 × cỡ mảnh và khay thấy hơn ba mảnh (600 ×
  960, 673 × 841, 852 × 883, 768 × 1024, 1024 × 1366, 360 × 640, 411 × 731, 800 × 1280 không thanh, 1200 × 1920 có thanh);
  mảnh lấp đủ một phần ba thì ba ô lấp đầy khay (A23, 412 × 915, 360 × 800, 600 × 1400). Đỏ trên `64563a8`.
- VLS-03 mới: cầm dọc ở máy gập và tablet, không tranh ghép xong nào nhỏ hơn ở `4c83326`: 17 cửa sổ (gần vuông, cao, và các
  tablet đã ghim), không thanh và thanh 24 và 48, tám tranh (`full` dáng 0,601, 0,8, 1,33, bàn dừng ở mức dài 1,5 lần nên tranh 0,601 chơi trên bàn 0,667; `focal_crop` dáng 0,601, 0,75, 1,33,
  2,42; chưa có ảnh), 272 dòng, số của `4c83326` ghi sẵn trong test. Trên `64563a8`, 78 dòng nhỏ hơn.
- VTC-01 mới (`vintage_tray_close_test.dart`): 600 × 960, 768 × 1024 và 852 × 883, 36 mảnh: hơn ba mảnh thấy trọn, một mảnh thấy
  một phần; kéo từ phần khuất sau mép khay không nhấc gì; kéo từ phần thấy được thì đặt đúng ô; mũi tên tới cuối thì mảnh cuối
  thấy trọn và thanh cuộn tới cuối, rồi về đầu. Đỏ trên `64563a8`.
- Test cầm ngang khung truyện (VLS, dòng "Elsewhere on its side"): đổi theo điểm 2. VLN-17: bỏ lối thoát theo số đếm (điểm 3).
- Chú thích đổi ở `vintage_tablet_side_test.dart`, `vintage_arrows_glide_test.dart`, `vintage_finish_test.dart`,
  `vintage_tray_fling_test.dart` (điểm 5 và 9).

### 17.18 Đợt 22: số gợi ý đi theo ván dở

Quyết trong chat (26/12/2026; ghi nhận `8086893429` của phòng build và mục 1 của `8086914986` của điều phối; lời chat, chưa phải
§0, chưa phải lời cho gộp) thay câu trả lời điểm 7 của `8086189333` (bản tạm cho tester): lưu số gợi ý ngay trong #205, không chờ #192 và #196. Code theo PLAY-1 §2.12 bản gốc.
§0 của #205 kê lại các mục còn hiệu lực của PR #190, gồm gợi ý 3 lần mỗi ván và điểm 7 theo nội dung mới (`8086914986` mục 4);
công thức N ở mục (e) bỏ theo panorama và các cổng còn mở ở mục (4) của `7863373232` không kê vào §0 (`8087057711`).

| Việc | Đã làm |
|---|---|
| Nơi lưu | Một dòng của bảng `settings` (khoá, giá trị) sẵn có cho mỗi ván dở: khoá `vintage_hints_used/<image_id>/<grid_size>`, giá trị là số gợi ý đã dùng. Không đổi schema, không đổi test khoá có từ trước (`test/data/app_database_test.dart` vẫn ghim schema 2). Mã ở `lib/features/vintage_play/vintage_hint_count.dart`. |
| Ghi | Ngay lúc một gợi ý được đếm (cùng hàng đợi với các lần lưu). Mỗi điểm lưu ghi bản lưu và số gợi ý trong một transaction, nên hai thứ không lệch nhau. Ván chưa đặt mảnh nào không có bản lưu; *đợt 23 sửa:* số đã dùng của ván đó vẫn giữ ở dòng này (điểm lưu xoá bản lưu nhưng ghi đúng số đã dùng, không ghi 0). |
| Đọc | `app.dart` đọc số cùng lúc nạp ván dở, ở cả hai đường (thẻ Continue ở màn chính và câu hỏi ở màn chọn chế độ), rồi đưa vào màn chơi. *Đợt 23 sửa:* đọc cả khi không có bản lưu (ván chưa đặt mảnh nào); không đọc khi vừa chọn "New game" hay vừa xoá bản lưu không đọc được. Đọc lỗi thì tính là chưa dùng; ván vẫn được tiếp tục. |
| Không hồi lượt | Rời ván (Back to Home) rồi vào lại: còn đúng số lượt lúc rời. App bị tắt ngay sau một gợi ý: số đã ghi lúc đếm, mở lại vẫn đúng. *Đợt 23:* cả khi ván chưa đặt mảnh nào, và khi đặt rồi kéo hết mảnh về khay. |
| Về 3 | Ván mới, Restart và Play again về 3; kết thúc ván thì số về 0 cùng việc xoá bản lưu, trong một transaction (`endVintageGame`): Restart, Play again, bản lưu hỏng (màn chơi không dùng số được truyền vào), *đợt 23 thêm:* ghép xong (`app.dart`), "New game" ở câu hỏi của màn chọn chế độ, bản lưu không đọc được (cả hai đường). *Đợt 23 bỏ:* gỡ hết mảnh khỏi bàn không còn đưa số về 0. |
| Ván cũ, số hỏng | Ván lưu trước đợt này (không có dòng) tính là chưa dùng. Giá trị không phải số nguyên tính là chưa dùng; số ngoài 0 tới 3 thì kẹp (9 thành 3, -1 thành 0). Không vứt ván vì số này. |
| Khi PR #196 vào main | PR #196 (head `8a1ea17`) thêm cột `hints_used` (mặc định 0) vào bảng ván dở, schema 3. Đề xuất cho lần nối: migration lên schema 3 đọc các dòng `vintage_hints_used/...` vào cột của bản lưu cùng (image_id, grid_size) rồi xoá các dòng đó; màn vintage đọc và ghi cột thay vì dòng settings; transaction ở điểm lưu giữ nguyên. Ván không có dòng thì cột là 0, đúng mặc định. *Đợt 23 sửa (`8089185606` mục 3):* ván chưa đặt mảnh nào không có bản lưu, nên dòng settings của ván đó phải được giữ, không xoá, và màn vintage vẫn đọc dòng đó khi không có bản lưu (cột chỉ thay dòng ở ván có bản lưu). |
| Giới hạn | Màn chơi cũ (công tắc tắt) không đọc và không ghi dòng này. **Ca đã biết, mức nhẹ** (*đợt 23 rộng thêm*): ở bản tắt, các đường kết thúc ván của shell (màn cũ ghép xong, "New game" ở câu hỏi của màn chọn chế độ) xoá bản lưu mà không đưa dòng số về 0, và màn cũ mở ván mới cùng tranh, cùng lưới mà không đụng dòng đó. Nên nếu một ván vintage đã dùng gợi ý (có hay chưa đặt mảnh nào), rồi ván cùng tranh, cùng lưới được chơi hay kết thúc ở bản tắt, thì bản bật mở lại tranh đó (ván mới tinh hoặc ván do màn cũ lưu) sẽ đọc số của ván vintage trước (vẫn kẹp 0 tới 3); số này được ghi lại cùng mỗi lần lưu, nên ở tới hết ván đó, cho tới Restart, Play again, ghép xong hoặc "New game". Từ đợt 23 ca này gặp cả khi ván vintage chưa đặt mảnh nào, vì dòng số nay sống cả khi không có bản lưu. Thiếu nhiều nhất 3 gợi ý trong một ván; không mất mảnh, không mất ván. Chỉ gặp khi trên cùng một máy chạy bản bật, rồi bản tắt, rồi lại bản bật (ví dụ tester nhận một bản tắt sau bản bật); người chỉ dùng một loại bản không gặp. Chiều ngược lại đúng: ván vintage chơi tiếp ở bản tắt rồi về bản bật giữ đúng số đã dùng. Để nguyên: sửa gọn phải ghi số về 0 ở các đường của bản tắt (`app.dart`, đường màn cũ), nghĩa là đụng đường của màn chơi cũ. |

**Test** (do chính phiên viết code viết và khoá, không độc lập, cần code owner duyệt; test có từ trước PR không đổi; VGR-07 và
FS100-06 giữ nguyên vì chúng chỉ kiểm Restart và Play again cho ván mới có 3 gợi ý):

- VHS-01 tới VHS-05 (file mới `vintage_hint_save_test.dart`): đọc số lưu (rỗng, chữ, số lẻ, ngoài 0 tới 3, đọc lỗi); ghi ngay lúc
  đếm, chưa có bản lưu; lần lưu đầu mang số, trong một transaction; rời màn thì ghi bản lưu và số cùng nhau; ván dở còn 3, 2, 1,
  0 lượt theo số đã dùng; 0 lượt thì bấm không đếm, không ghi; ván mới luôn 3; số 9 và -4 được kẹp, bàn giữ nguyên; Restart, bản
  lưu hỏng và gỡ hết mảnh đưa số về 0. *Đợt 23 đổi hai ca (ván chưa đặt mảnh giữ số; gỡ hết mảnh giữ số), mục 17.19.*
- WF-05 (thêm vào `vintage_shell_test.dart`, app thật trên cơ sở dữ liệu thật): dùng một gợi ý, Back to Home, vào lại qua màn
  chọn chế độ: còn 2; app tắt ngay sau gợi ý (số đã ghi trước khi rời), app mới mở cùng tệp: còn 2; ván lưu trước khi có số: 3;
  số lưu "9", "-1", "two": 0, 3, 3 lượt và ván giữ nguyên; Restart: 3 lượt, bản lưu mất, số về 0; "New game": 3 lượt, gợi ý đầu
  ghi 1.

**Câu trả lời của Paul trong chat sau bản đối chiếu của bên soát** (ghi nhận `8087066075`; lời chat, chưa phải §0): viền ô sắp thả trên nền tối giữ cách
vẽ hiện nay, chỉ cho màn vintage; A3 nhận; H2 nhận; độ trôi của khay (B6) nhận tạm, xem lại trên A23; mức 52% và 40% khung
truyện cầm dọc được giữ khi tranh còn chỗ to thêm (tranh ghép xong to hơn lúc chơi ở vài cửa sổ hiếm) nhận; bàn cầm dọc trên tablet không dừng ở 640 (A8)
nhận, cho màn vintage. Ghi ở mục 3 (A7, A8, phần "Trạng thái chờ §0") và mục 17.17.

**Chỗ nhỏ trong tài liệu đã sửa (N1 tới N4 của bản đối chiếu):** phần "Trạng thái chờ §0" dẫn đúng dòng B7, A7 và mục 17.17 (câu
của phòng build, phòng Duet chỉ sửa dẫn); thêm các dòng của mục 3 còn thiếu tên và điểm 10; mục 7.3 ghi PLAY-1 §2.11 đã đổi ở
`112768a`; dòng A7 thêm cỡ bàn ngang của tranh giữ tỉ lệ gốc. Dòng G3 và mục 17.9 điểm 8 sửa theo đợt này.

### 17.19 Đợt 23: số gợi ý giữ cả khi ván chưa đặt mảnh nào

Bản soát `8089070763` trên `aa7205a` (CHỈNH, mục 1): ván chưa đặt mảnh nào, rời ván rồi vào lại vẫn hồi đủ 3 gợi ý. Quyết (a),
ghi ở `8089185606` (lời chat, chưa phải §0, chưa phải lời cho gộp): số gợi ý đã dùng phải giữ cả khi ván chưa đặt mảnh nào, đúng
quyết chặn hồi gợi ý ở `8086914986`. Không đổi schema. Màn chơi cũ không đổi hành vi.

| Đường | Ở `aa7205a` | Nay |
|---|---|---|
| Chưa đặt mảnh nào, dùng gợi ý, rời ván rồi vào lại | điểm lưu ghi số về 0; không có bản lưu nên `app.dart` không đọc số: còn 3 | điểm lưu ghi đúng số đã dùng; `app.dart` đọc số cả khi không có bản lưu: còn đúng số |
| Đặt mảnh rồi kéo hết về khay | điểm lưu ghi số về 0 ngay lúc kéo | số giữ nguyên |
| Chưa đặt mảnh nào, app xuống nền rồi bị tắt | điểm lưu lúc xuống nền ghi số về 0 | số giữ nguyên |
| Restart, Play again | 3, số về 0 | như cũ |
| Ghép xong (`app.dart`, đường vintage) | xoá bản lưu, số cũ còn | xoá bản lưu và đưa số về 0 trong một transaction |
| "New game" ở câu hỏi của màn chọn chế độ | xoá bản lưu, số cũ còn | xoá bản lưu và đưa số về 0 trong một transaction; ván mới có 3 |
| Bản lưu không đọc được (thẻ Continue, màn chọn chế độ) | xoá bản lưu, số cũ còn | xoá bản lưu và đưa số về 0 trong một transaction; ván mới có 3 |
| Bản lưu hỏng (màn chơi kiểm không qua) | 3, số về 0 | như cũ; màn chơi không dùng số được truyền vào |
| Đổi cỡ lưới | mỗi cỡ một dòng | như cũ |

Đường mở ván: thẻ Continue ở màn chính chỉ hiện khi có bản lưu, nên ván chưa đặt mảnh nào chỉ mở lại qua màn chọn chế độ;
"Next painting" cũng đi qua kệ và màn chọn chế độ. Hai đường trong `app.dart` đều đọc số khi không có bản lưu và không đọc khi vừa
chọn "New game" hay vừa xoá bản lưu không đọc được. Mã: `endVintageGame` (xoá bản lưu và đưa số về 0, một transaction) ở
`vintage_hint_count.dart`, dùng ở màn chơi (Restart, Play again, bản lưu hỏng) và ở `app.dart` (ghép xong, "New game", bản lưu
không đọc được; chỉ khi bật công tắc). Restart khi bàn trống vẫn cho lại 3 gợi ý và khay chia y hệt; đó
là ván mới theo luật "ván mới có 3", hướng (a) không chặn đường này.

**Ca bật, tắt, bật rộng thêm:** ghi ở dòng "Giới hạn" của mục 17.18. Dòng số nay sống cả khi không có bản lưu, nên ca này gặp cả
khi ván vintage chưa đặt mảnh nào. Không sửa trong đợt này: sửa gọn phải ghi số về 0 ở các đường của bản tắt, nghĩa là đụng đường
của màn chơi cũ.

**Test** (do chính phiên viết code viết và khoá, không độc lập, cần code owner duyệt; test có từ trước PR không đổi):

- Đổi theo quyết mới (test của PR này): VHS-03 "ván chưa đặt mảnh nào giữ số được truyền vào" (trước: "ván chia mới luôn 3"),
  VHS-05 "gỡ hết mảnh khỏi bàn: bản lưu mất, số giữ" (trước: số về 0). VHS-05 "bản lưu kiểm không qua" giữ nguyên và xanh.
- VHS-06 mới (2 ca, `vintage_hint_save_test.dart`): rời màn và app xuống nền khi chưa đặt mảnh nào, số giữ.
- WF-06 mới (9 ca, `vintage_shell_test.dart`, app thật trên cơ sở dữ liệu thật): chưa đặt mảnh, rời ván, mở lại qua màn chọn chế
  độ: còn 2; đặt rồi kéo về khay, rời, mở lại: còn 2; xuống nền rồi tắt app, app mới: còn 1; Restart khi bàn trống: 3, mở lại 3;
  ghép xong sau một gợi ý: số về 0, Play again 3, mở lại 3; "New game" khi ván cũ đã dùng 3: rời ngay, mở lại 3; bản lưu không
  đọc được ở màn chọn chế độ và ở thẻ Continue: số về 0, ván mới 3; số ghi không được thì bản lưu cũng không giữ (transaction có
  rollback thật, cơ sở dữ liệu thật; bản soát nêu test cũ chỉ đếm lần gọi).
- Chạy trên mã `aa7205a` trước khi sửa: 5 trong 7 ca WF-06 viết lúc đầu đỏ (Restart và transaction xanh, đúng vì hai đường đó
  đã đúng) và 4 ca VHS đỏ (hai ca đổi, hai ca VHS-06); hai ca bản lưu không đọc được viết sau, kiểm bằng cách thử làm hỏng dưới đây.
- **Thử làm hỏng từng chỗ sửa**, mỗi lần một chỗ, chạy hai tệp test: điểm lưu ghi 0 khi chưa đặt mảnh (6 ca đỏ); màn chọn chế độ
  không đọc số khi không có bản lưu (3 ca); "New game" giữ số (1); bản lưu không đọc được giữ số, màn chọn chế độ (1) và thẻ
  Continue (1); ghép xong giữ số (1); bản lưu hỏng dùng số được truyền vào (1, VHS-05 giữ nguyên); điểm lưu bỏ transaction (2).
  Lần nào cũng có test đỏ.

**Mục 5 của bản soát (chữ "đo"):** các số tính bằng hàm bố cục nay ghi "tính bằng hàm bố cục, chưa chạy trên máy" ở các dòng bên
soát nêu (tóm tắt đợt 20, dòng A7, mục 10.2 và dòng R6-NAME-08, mục 17.16 phần số đích, số bàn, phần "Biết mà để sau", mục 17.17
dòng F-2, dòng verdict điểm 1 và chỗ lệch 2). Dòng ở mục 10.1 "đã đo lại trên A23" nay là "ở cỡ A23 trong test": số ở dòng đó không
lấy từ máy A23 thật. *Đợt 24 sửa:* câu từng ở đây nói các chỗ "đo" khác chỉ là đo trong test hoặc phủ định; sai, vì
nhiều mục vẫn dùng "đo" cho số tính (bản soát `8090996908` điểm 1). Đợt 24 rà lại cả tệp và đổi các chỗ đó; danh sách đủ ở
mục 17.20. Câu cũ ở mục 17.17 chỗ lệch 2 về dòng 3 của PLAY-1 nay ghi là đã khớp ở `0adaa69`.

**Hai việc nhỏ:** chú thích mã ghi "một phần ba màn" nay ghi 35% diện tích như test (`vintage_layout.dart`,
`vintage_play_screen.dart`); test transaction nay kiểm rollback thật (trên).

**Phần PLAY-1** (mục 2, 3, 4 của bản soát, và dòng 191 theo `8089185606` mục 3) là của phòng build; phòng Duet không sửa contract.

### 17.20 Đợt 24: sửa chữ và test theo bản soát `8090996908` (head `88e9a7f`)

Nguồn: bản soát `8090996908` của phòng Game design trên `88e9a7f` (CHỈNH: mã và luật gợi ý đã đạt, còn chữ và test), và bản
rà chỗ cùng loại của phòng soát (gợi ý; phòng Duet đối chiếu với mã rồi mới dùng). Một commit trên `88e9a7f`, không đổi hành vi
mã, không sửa contract. Lời chat, chưa phải §0, chưa phải lời cho gộp.

| Điểm | Đã làm |
|---|---|
| 1 (phải sửa), chữ "đo" | Rà cả tệp: 158 chỗ "đo" ở `88e9a7f`, đổi 31 chỗ. Số do hàm bố cục tính nay ghi "tính", kèm căn cứ và "chưa chạy trên máy": vùng mũi tên trước khi sửa (7.2), bảng 125 tên ở 15.3 và câu về nó ở 15.7, bảng và tiêu đề 16.2 (tiêu đề 17.2 cũng vậy, nay là "Số tính bằng hàm bố cục"), truyện trên A23 và chữ một dòng ở máy tính bảng lớn (17.1), truyện hiện trọn (17.2), cột tên màn ngang (17.8), số mục 02 và 10 (17.10), "bàn không tên" (17.13), số truyện phải cuộn (17.17); hai chỗ nói bảng cầm dọc được đo lại bằng VLN-18 nay ghi "kiểm lại" (17.11). Chỗ đo trong test mà câu chưa nói thì thêm "trong test": nút Play again (10), chữ bị ngắt (17.8), ví dụ của soát viên (17.13), năm chỗ ở 17.14, một ở 17.15. Câu ở mục 17.19 viết lại. *Đợt 25 (bản soát `8092873231` điểm 2): nút Play again (10) nay ghi FS100-02 kiểm ở màn ngang có thanh, các cỡ khác chưa có test; câu về truyện trên A23 và số "120 trên 125" ở 17.1 đã bỏ, vì không test nào chạy 125 truyện ở cỡ A23; ba ví dụ của soát viên (17.13) dẫn VLN-17 ở `8fb6793`, vế "360 × 380 không thanh" đã bỏ vì không có test.* 127 chỗ giữ: phủ định hay việc chưa làm (28), đo trong test có nêu test (58), đo kích thước tệp ảnh (1), hành vi của mã lúc chạy như mã đo chữ hay đo màu (20), tên, định nghĩa hay chữ trích (20). Ngoài chữ "đo": "A23 dọc thật", "A23 thật" (15.3, 16.2, 17.2) và "màn thật" (17.16) nay ghi là cỡ A23 hay cửa sổ dựng trong test; mục 17.14 thêm câu mở nói số lấy trong test; đầu tệp có đoạn "Số trong tệp này lấy từ đâu". |
| 2, tên ca test | Ca WF-06 "app sent away" nay ghi hai gợi ý và còn một, đúng thân ca. Rà tên các ca VHS, WF-05, WF-06 có số gợi ý: thêm một ca lệch, VHS-06 "after a hint" mà thân ca dùng hai gợi ý, nay ghi "after two hints". |
| 3, bản lưu đã mất | Hai ca bản lưu không đọc được (màn chọn chế độ, thẻ Continue) và ca "New game" (theo bản rà cùng loại) nay kiểm thêm dòng bản lưu: có một dòng trước, không còn dòng nào sau. Đọc bằng một select thẳng vào bảng, vì `_SaveUnreadableDao` làm `inProgressFor` báo lỗi và các hàm đọc danh sách bỏ qua dòng hỏng. Thử làm hỏng: ở mỗi đường, chỉ ghi số về 0 mà không xoá bản lưu: ca của đường đó đỏ ở phép kiểm mới. |
| 4, chú thích | `vintage_hint_count.dart` kê đủ nơi số gợi ý kết thúc cùng ván: màn chơi (Restart, Play again, bản lưu hỏng) và shell, chỉ khi bật công tắc (ghép xong, "New game", bản lưu không đọc được ở cả hai đường). Chỉ chú thích. |
| 5, "máy thử" | *Đợt 25:* câu về lần chạy của bên soát ở dòng "Giới hạn" mục 17.18 đã bỏ (bản soát `8092873231` điểm 1). |
| 6, khoá test | `harness/tests.lock`: băm mới cho `vintage_shell_test.dart` và `vintage_hint_save_test.dart`; số mục giữ 191. |

**Chưa thuộc verdict, không làm ở PR này** (bản soát ghi): PR chưa có review và chưa có người được yêu cầu review; theo
`MUSE_STEPS.md`, test và `tests.lock` cần James soát riêng, và commit này lại đổi test, `tests.lock` cùng chú thích mã một lần;
`.github/CODEOWNERS` và số mục ở `VERIFY-LOCK-1.md` là lỗi có sẵn ngoài PR này; chưa có §0 trên head cuối.

### 17.21 Đợt 25: hai điểm của bản soát `8092873231` (head `0a0a3cc`)

Chỉ sửa chữ, theo ghi nhận `8093073662` (lời trong chat, chưa phải §0, chưa phải lời cho gộp):

1. Bỏ câu về lần chạy của bên soát ở dòng "Giới hạn" mục 17.18; dòng điểm 5 của bảng 17.20 ghi việc bỏ đó. Cùng loại: bỏ
   "(bên soát chạy thấy vậy)" ở mục 17.19.
2. Ba chỗ "đo trong test" chưa có test đủ:
   - Nút Play again (mục 10): FS100-02 chỉ kiểm ở màn ngang có thanh; nay ghi vậy, các cỡ khác chưa có test, chưa chạy trên máy.
   - Truyện trên A23 (mục 17.1 và mục 17.3 điểm 10): bỏ câu "Trên A23 không truyện nào của game vừa khung …" và số "(A23 dọc
     120 trên 125 tranh, ngang cả 125)", vì hàm bố cục không đo chữ truyện và không test nào chạy 125 truyện ở cỡ A23. Hai chỗ
     đó, và điểm 2 của danh sách ở mục 17.9, nay ghi tên "có thể đã cuộn" lên khỏi khung hay cuộn khuất.
   - Dòng PR205E-07 (mục 17.13): ba ví dụ dẫn VLN-17, bảng measured ở `8fb6793`; bỏ vế "360 × 380 không thanh đủ tên" vì không
     test nào có cửa sổ đó.

   Ba chỗ này không dùng chữ "tính bằng hàm bố cục" mà ghi nhận `8093073662` nêu, vì các số đó không ra riêng từ hàm bố cục.

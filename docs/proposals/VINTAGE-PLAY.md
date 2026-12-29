# VINTAGE-PLAY — màn chơi vintage "Bản chốt · v 22/12 e" (bản nháp, chưa phải contract)

**Trạng thái:** bản nháp để Paul soát. James đã duyệt bản vẽ chốt trong chat ngày 22/12/2026 (lời chat, không phải §0) và yêu cầu dựng
đúng bản vẽ đó bằng Flutter cho Android, kể cả ở những chỗ bản vẽ lệch contract PLAY-1, rồi kê mọi
chỗ lệch để Paul quyết. File này là danh sách đó. Các commit của phòng Duet không sửa contract nào. Hai erratum ở đầu
PLAY-1 và MENU-1 do phòng build thêm ở commit `fbabf61` (D-07); phòng build sửa chúng và thêm các đoạn riêng cho màn vintage trong
PLAY-1 ở các commit sau (`fc489c34`, `5a2d1fdc`, `ed0bf246`, `83ae8f45`, `0757e7e4`, `c57fae41`, `e0a18d4d`, `4c833264`, `d86548f8`, `141a5a59`, `d943353`, `112768a`, `7719f19`, `c8eae75`, `03ab232`, `0adaa69`, `c8b4b49`, `158a11b`), còn chờ soát và chờ §0 của Paul.

**Trạng thái sau khi gộp.** PR #205 đã gộp vào `main` ở `1fdbc2e`, theo §0 của Paul ở head `7ac1446` (issue #2, `8110500152`, 22 mục). Các chỗ ghi "bản nháp", "chưa phải §0", "chờ §0" hay "chờ Paul" dưới đây là trạng thái lúc viết, trừ các câu có mốc "sau khi gộp #205", "sau khi gộp #214" hay "sau lời duyệt `8171071368`". PR #214 (nút menu màn dọc ở góc trên phải, mục 18) đã gộp ở `1116dc6`; chủ kho duyệt dòng 1.1b ở comment `8167531552` trên PR đó. Chủ kho duyệt dòng 1.8b (dòng B8 ở mục 3) ở comment `8171071368` trên PR #212, dẫn số đo trên A23 ở issue #2 `8170184570`. Dòng 4.22 tới 4.24 (mục 17.9 điểm 5): lời duyệt `8171071368` cho sửa mã; sửa ở PR riêng (mục 19). Tên tranh màn dọc dưới nút menu và dòng đầu khung truyện viết hoa: mục 20. Số dòng là của bảng A ở mô tả PR #205.

Code nằm sau một công tắc, **mặc định tắt**. Không bật thì app, các test đã khoá và bản build CI
chạy y như trước.

**Số trong tệp này lấy từ đâu** (*đợt 24*): chưa số nào về cỡ bàn, cỡ tên, khay hay chuyển động của màn vintage được đo
trên máy thật. "Đo" và "số đo" là số lấy trong test (`flutter test` trên máy tính, với phông của game): đo điểm ảnh hay vị trí
trên màn dựng trong test, hay đo chữ bằng phông của game. Số do hàm bố cục tính ra ghi là "tính", không gọi là "đo". "Cỡ A23" và "cỡ A23 thật" là cửa sổ cùng cỡ màn A23 dựng trong test; chỉ "trên A23 thật" và "máy A23 thật" là
nói chiếc máy. Số đầu vào có gốc ngoài test: cỡ màn A23: 784,7 × 359,8 và 384 × 729 lấy theo PLAY-1; 384 × 856 theo ảnh chụp màn A23 mà người dùng gửi trong chat (mục 10.2); số thanh hệ thống của A23 là
ước lượng (mục 3, dòng A7).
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
là câu §0 của Paul vì tài khoản dùng chung. Đổi contract vẫn là việc của
Paul trên GitHub. *Sau đó phòng build đã đổi §2.11 ở `112768a`, chờ §0 của Paul (mục 7.4).*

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
*Cập nhật:* trong chat người dùng chọn cách 2, "Chờ PR 192 và 196" (mục 12.2); đợt 22 đã lưu số gợi ý ngay trong #205 (mục 17.18).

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
hai dòng "Keep Playing" và "Restart". Người dùng giữ hai dòng đó (câu 1 của bản soát
`8063777428`, ghi nhận `8064528592`), thay ghi nhận `8008387645`.*

**Đợt 11 (24/12/2026):** "Settings" trong hộp Restart nay mở phần Settings ngay trong hộp: Sound, Theme, Keep screen
on và "Done", dùng chung giá trị với Settings ở menu chính ("Dựng cả ba mục"). Cùng đợt, theo ba câu trả lời cho bản
soát `8008560532` (ghi ở comment `8008869064`): Skip có ngay khi khung truyện hiện, không chờ 0,9 giây; tên tranh luôn
hiện đủ ở khung truyện và ở màn ngang hẹp, chữ nhỏ lại tới 17 trước rồi bàn mới nhường, tối đa 10%; "Play again" giữ
nguyên ở màn hoàn thành. Sửa thêm các điểm của bản soát không cần Paul quyết (R10-CLOCK-06, R10-TRAY-07, R10-TEST-08,
R10-DOC-09). Lời chat, chưa phải §0. Chi tiết ở **mục 15**.

**Đợt 12 (24/12/2026):** bốn lời chat. "Ok cho nhỏ hơn 10% đi": bàn nhường cho tên quá 10% khi cần, tới sàn 40%.
"Nếu v thì cho cỡ chữ nhỏ đi nhé": khi máy để chữ to, tên ở màn chơi thu tới cỡ hiện ra như 17 ở chữ thường rồi bàn mới
nhường. Một lời khác: màn hoàn thành bỏ khối tên ở trên, tên chỉ hiện trong khung truyện, tên dài trong đó nhỏ đi
(cỡ 15), tranh và khung truyện to hơn. Bản nháp nút menu ở nhánh riêng, chưa vào PR. Sửa 7 trong 10 mục của bản soát
`8012635615`. Chi tiết ở **mục 16**.

**Đợt 13 (24/12/2026):** "Cỡ 17 3 gạch": màn chơi chỉ còn một nút menu 3 gạch ở góc trên trái thay nút lùi và Restart (*từ 29/12/2026 màn dọc ở góc trên phải, mục 18*); menu có
"Back to Home", "Keep Playing", "Restart" (hỏi lại trước) và "Settings" (bên trong như cũ). Màn hoàn thành không còn nút nào ở
trên: tranh lên sát thanh trạng thái, theo hình cả bức tranh, rộng hết màn dọc khi chiều cao cho phép; màn ngang tranh dùng
cả cột trái. Tên trong khung truyện từ 21 nhỏ dần tới 18, không bao giờ nhỏ hơn chữ truyện; cỡ 15 của đợt 12 bỏ. Huy hiệu ở góc
khung truyện hở mép trên bằng mép phải. Phần đầu khung truyện (dòng số mảnh, tên, tác giả, huy hiệu) luôn cuộn đi cùng
truyện, màn dọc và màn ngang, mọi tên ("Cho cuộn theo truyện"; "cuộn lên hết luôn cả ngang dọc"; "Cả tên ngắn tên dài luôn
cho gọn"). Lời chat, chưa phải §0; lệch PLAY-1 §2.20. Erratum của phòng build cho menu này (thêm ở `fbabf61`; thay erratum nháp cũ
`8009080238`) còn chờ soát và chờ Paul ghi nhận. Chi tiết ở **mục 17**.

**Đợt 14 (25/12/2026):** sửa theo bản soát `8049280784` (head `5bc1fc4d`): màn ngang chữ máy to, màn dọc tranh ngang,
tài liệu và chú thích. Chi tiết ở **mục 17.10**.

**Đợt 15 (25/12/2026):** sửa theo bản soát `8051838967` (head `5262fa39`): cửa sổ rất nhỏ bỏ dòng chủ đề để tên đủ,
tên trong khung truyện to theo chữ máy, dòng được xuống ở dấu gạch dài, hai lỗi khay. Chi tiết ở **mục 17.11**.

**Đợt 16 (25/12/2026):** sửa theo bản soát `8054849581` (head `4032c411`): cửa sổ chia đôi, hàng nhãn dưới Preview và
Hint nhường chỗ cho tên; mốc "bàn không chơi được" 72 dp. Chi tiết ở **mục 17.12**.

**Đợt 17 (25/12/2026):** sửa theo bản soát `8058284695` (head `586b21e7`) và bốn câu trả lời trong chat (ghi nhận `8058922266`): bước cuối chạy cả khi bàn đã về 0, tên lấy chỗ trống bên phải và chỗ của tấm nền rỗng, chữ đậm, chữ máy dưới
1 vẫn hiện từ 17, huy hiệu không sát khay. Lời chat, chưa phải §0. Chi tiết ở **mục 17.13**.

**Đợt 18 (25/12/2026):** sửa theo bản soát `8063777428` (head `996fe3b9`) và ba câu trả lời trong chat (ghi nhận `8064528592`): màn ngang, tên dài lấy chỗ của khe quanh bàn trước khi nhỏ đi, và mức cuối của tên là 14 nhìn
thấy ở mọi cỡ chữ; cửa sổ chiếm 35% màn hình trở xuống được miễn; bàn bằng 0 thì không vẽ tấm nền rỗng; tên không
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
máy gập và tablet, khi khung truyện còn đủ rộng 360 (cầm ngang) hay cao 300 (cầm dọc)); bàn ngang không nhỏ lại khi cửa sổ rộng ra; tên không vẽ to hơn 17 khi bàn
ở sàn cho nó. Chi tiết, các chữ đã chốt và
các chỗ lệch cho Paul ở **mục 17.16**.

**Đợt 21 (26/12/2026):** sửa F-1 và F-2 (phòng Duet tự nêu, ghi ở commit `66b9e85`) và verdict `8084920012` của phòng Game design (9 điểm) trên
head `64563a8`, và theo quyết chat ghi ở `8084403456` và `8085413655` (chưa phải §0): tranh ghép xong cầm dọc ở máy gập và tablet không
nhỏ hơn ở `4c83326`; khay cầm dọc xếp sát ở máy gập mở, tablet và điện thoại dáng ngắn khi mảnh nhỏ hơn cỡ mảnh lấp đủ một phần ba khay, nên thấy hơn ba mảnh;
khung truyện ngang từ cạnh ngắn 600 rộng ít nhất 360; trần bàn ngang giữ như ở `64563a8`; sửa số cũ, lời chat và câu nêu xác
nhận trong tài liệu; thêm hai chỗ lệch PLAY-1 vào mục 3 (A7 cỡ bàn ngang, B7 ô khay). Chi tiết và chỗ lệch cho Paul ở
**mục 17.17**.

**Đợt 22 (26/12/2026):** số gợi ý đã dùng đi theo ván dở, theo quyết mới trong chat (ghi nhận `8086893429` và `8086914986`, chưa phải §0):
ghi ngay lúc đếm, rời ván rồi vào lại hay app bị tắt không hồi lượt; không đổi schema. Ghi thêm các câu trả lời của Paul
trong chat, bốn chỗ nhỏ trong tài liệu và dòng A8 (trần bàn 640 cầm dọc). Chi tiết ở **mục 17.18**.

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

**Đợt 26 (26/12/2026):** dọn chữ cả tệp theo bản soát `8101912649` trên `31ff347`. Không đổi mã, test hay `tests.lock`. Chi tiết ở
**mục 17.22**.

**Đợt 27 (27/12/2026):** sửa theo verdict `8104178478` trên `e07e63e`: câu sai về truyện ở tablet lớn, câu về issue #2, định
nghĩa "đo", các câu cũ đứng cạnh ghi chú phủ định chúng, và bảng câu đợt 26 đã bỏ theo mục. Chỉ sửa chữ. Chi tiết ở **mục 17.23**.

## 1. Thử

```
flutter run --dart-define=PAPERFOX_VINTAGE_PLAY=true
flutter build apk --debug --dart-define=PAPERFOX_VINTAGE_PLAY=true
```

Trong test: `MyApp(vintagePlay: true)`.

## 2. Có gì

*Ảnh trong mục này là bản đợt 1 (22/12/2026), đã khác nhiều: thanh trên, menu, màn hoàn thành và tên tranh. Ảnh đợt 13 ở
mục 17.2.*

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

Ảnh trên **không
phải ảnh chụp từ máy thật.** Ảnh dựng ở đợt 1 (head `5a43466`); đợt 2 không đổi bố cục, nhưng thứ
tự mảnh trong khay của ván mới giờ theo màu nên khác ảnh, và ảnh chưa có viền ô đích lúc kéo.

- **Ngang:** một nút menu 3 gạch ở góc trái trên (đợt 13; đợt 9 tới 12 là nút lùi và nút Restart); cột trái là tên tranh, vạch đồng, tên chủ đề, số mảnh; bên
  phải là Preview / huy hiệu đếm bằng đồng / Hint (nến) nằm trên khay gỗ 2 cột cuộn lên xuống.
- **Dọc:** nút menu 3 gạch góc phải trên (từ 29/12/2026, mục 18; từ đợt 13 tới lúc đó ở góc trái trên), tên tranh ở giữa trên cùng, khay một hàng 3 mảnh có phím ◀ ▶ và
  thanh cuộn màu đồng. *Đợt 21: khi mảnh khay nhỏ hơn cỡ mảnh lấp đủ một phần ba khay (làm tròn xuống của một phần ba khay chia 1,54; máy gập mở, tablet, kể cả khi mảnh dừng ở 120, và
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
| A1 | Không có AppBar. Menu là một nút tròn riêng (ngang 48dp, dọc vẽ 40dp chạm 48dp); tên tranh là khối chữ riêng. | Giữ AppBar; không thêm chrome mới ngoài hàng nút §2.20. | PLAY-1 §0.2(b), §2.11 (trên `main`), §2.15(E), §3 |
| A2 | Ngang: Preview / huy hiệu / Hint nằm ở cột phải, ngay trên khay. | Mọi bề mặt ngang: cụm này nằm trong AppBar. | PLAY-1 §2.20(A), (F) |
| A3 | Huy hiệu 64dp, màu đồng riêng. Preview và Hint là nút tròn 48dp với hình vẽ riêng (con mắt, cây nến); Hint ghi "Hint" kèm chấm số lượt. | Huy hiệu 42dp, chỉ dùng màu token; icon `Icons.visibility_outlined` và `lightbulb_outline`; nhãn "Hint · x". | PLAY-1 §2.20(D) |
| A4 | Chữ "pieces" trong huy hiệu và "Time played" là chữ nghiêng giả lập (phông Fraunces đóng gói không có bản nghiêng). | Cấm nghiêng giả cho chữ huy hiệu. | PLAY-1 §2.20(G) |
| A5 | Bảng màu riêng `VintagePalette` trong `lib/theme/` (kem, gỗ, đồng, ngà). | Một `ThemeExtension` `PaperFoxTokens` chứa mọi màu của app. | UI-1 D1 (UI-1.md:27) |
| A6 | Hình học riêng trong `vintage_layout.dart`. | Một nguồn hình học cho màn chơi. | LAND-1 I4 |
| A7 | *Đợt 21 thêm.* Ngang, bàn vuông (tranh `focal_crop`): cỡ bàn theo luật riêng của màn vintage (không AppBar, cột tên, trần 280/240 cho cột tên hẹp, khay hai cột). A23 cả màn nằm ngang: bàn 335; 640 × 360: bàn 267; 1280 × 800 không thanh: bàn 770 (tính bằng hàm bố cục, chưa chạy trên máy). **Điều kiện tính hai số 335 và 267** (tính bằng hàm bố cục ở head, chưa chạy trên máy): A23 856 × 384 dp, thanh trên 27, thanh phải 48 (thanh dưới 0 hay 10 cho cùng số; số thanh của A23 là ước lượng theo test, chưa đo trên máy): khung giấy 347, bàn 335. 640 × 360 dp, không thanh: khung giấy 279, bàn 267 (bàn bằng khung giấy trừ 12). Cả hai ở chữ máy 1, lưới 3 hay 6 cho cùng số, với tên vừa cột ở cỡ 17 trở lên (tên ngắn và vừa; bên điều phối tính với tên cỡ 24, `8086097460`): tên như vậy không đổi bàn. Chỉ tên thiếu chỗ ở 17 mới làm bàn nhường, tới sàn 40%. *Đợt 22 thêm:* 54 tranh giữ tỉ lệ gốc cũng có cỡ bàn ngang khác §2.3; ví dụ tranh tỉ lệ 1,40 trên A23 cả màn nằm ngang (thanh như trên; tính bằng hàm bố cục, chưa chạy trên máy): vintage 445 × 317, luật khoảng 403 × 288. | Ngang, vuông/crop: `S = min(H − 16, 0,575 · W)`, H là body dưới AppBar; A23 288 (§0.2(b), body 784,7 × 303,8). Cùng công thức với AppBar 56: 640 × 360 ra 288, 1280 × 800 ra 728; bên điều phối tính 285 cho A23 với thanh trên 27 (`8086097460`). | PLAY-1 §2.3, §0.2(b) (Paul duyệt §0.2 ở comment `7839783342`, PR #177, 18/12/2026, theo ghi ở dòng 33 của PLAY-1). Chờ §0 của Paul (trong chat, điểm 11 của `8086189333` nhận chung cỡ bàn cầm ngang; chưa phải §0). |
| A8 | *Đợt 22 thêm (bên soát chỉ ra, T1 ở `8087666117`).* Cầm dọc trên tablet, bàn không có trần 640 (số tính bằng hàm bố cục, chưa chạy trên máy): bàn vuông, không thanh: 711 × 1191 là 683, 834 × 1112 là 716, 820 × 1180 là 784, 800 × 1280 là 772, 1024 × 1366 là 970, 1200 × 1920 là 1172 (ba cỡ bị chiều cao chặn nhỏ đi khi có thanh: chỉ thanh trên 24 là 702, 770, 956; thanh trên 24 và thanh dưới 20 là 692, 760, 946). Có từ trước, không do đợt này. | Bàn cầm dọc dừng ở 640 (§0.2(c); dòng 33 của PLAY-1 ghi §0.2 được duyệt ở `7839783342`; ý (a) của `7863373232` nhắc lại; `8086914986` mục 4 không dùng comment đó làm căn cứ cho #205). | PLAY-1 §0.2(c), §2.3, §2.12. Câu trả lời của Paul trong chat: nhận, cho màn vintage (câu 6 của `8087066075`, chưa phải §0); PLAY-1 dòng 120 nay ghi trần 640 là luật cho PR #192 và PR #196 (`158a11b`); chờ §0. |

### B. Khay

| # | Bản chốt | Contract | Nguồn |
|---|---|---|---|
| B1 | Ngang, mọi tranh: khay 2 cột rộng khoảng 1/4 màn (211–340dp), cuộn dọc bằng vuốt và bằng hai dải mũi tên ▲ ▼. Đợt 2: luật cử chỉ 12dp/18dp của thanh dọc (§2.12) được dùng cho cả khay ngang này, đổi trục. | Ngang không phải panorama: khay lưới hiện đủ mảnh, không cuộn. Panorama: khay B 2 cột lật trang bằng ▲/▼ 64×48, không cuộn bằng cử chỉ, không thanh cuộn (§2.11 trên `main`; nhánh này ghi bỏ ở `112768a`, chờ §0). | PLAY-1 §2.1, §2.11, §2.12, §2.13(B) |
| B2 | Khay gỗ nâu có viền trong màu kem và bóng đổ. | Lòng khay phẳng `#5A3F2A` / `#4A3222`, không viền kem. | PLAY-1 §2.19 |
| B3 | Dọc: một hàng 3 mảnh, thân mảnh theo bề rộng màn (48–120dp; *đợt 20: khi chiều cao ghìm bàn, mảnh nhỏ lại vừa đủ, không dưới min(80, max(48, làm tròn lên 0,75 × cỡ thường)), `8081429069`; chờ §0 của Paul, mục 17.16*; *đợt 21: khi mảnh nhỏ hơn cỡ mảnh lấp đủ một phần ba khay (làm tròn xuống của một phần ba khay chia 1,54), ô không rộng hơn làm tròn lên của 1,54 × cỡ mảnh, khay thấy hơn 3 mảnh, `8084403456` và `8085413655` mục 5; lệch bản vẽ gốc, chờ §0 của Paul; ô khay xem B7, mục 17.17*); phím ◀ ▶ vẽ 52×38 (chạm ≥48); thanh cuộn màu đồng. | Cỡ mảnh theo luật nền/nới §2.17; nút ◀ ▶ ≥64×48; rãnh và cục trượt giữ `progressTrack` / `progressFill`. | PLAY-1 §2.12, §2.17, §2.19; PLAY-1 dòng 17, 274 và 365 nay có đoạn riêng cho màn vintage theo dòng này (`03ab232`), chờ soát và §0 |
| B4 | Đợt 2: ván mới gom màu theo đúng công thức §2.13(A); tranh `a1p1` 3×3 ra đúng dãy ghim trong contract. | **Khớp** (đợt 1 còn xáo ngẫu nhiên). | PLAY-1 §2.13(A) |
| B5 | Đợt 2: dính theo ô chứa tâm mảnh, bỏ dung sai; lift động L48; cỡ mảnh khi kéo 1,0–1,5× ô; kéo thẳng từ khay. | **Khớp** (đợt 1 còn dùng `Board.snapTarget` và nhấn giữ). | PLAY-1 §2.6 |
| B6 | Khay cuộn có quán tính theo ma sát sẵn của Flutter; mũi tên cuộn 0,7 khung nhìn mỗi lần bấm. Đợt 4: mảnh dồn chỗ trượt 260 ms, giảm tốc dần (phần này **khớp**; đợt 1–3 dồn chỗ ngay). | Quán tính hệ số 0,92 mỗi tick; dồn chỗ trượt 260 ms; nút cuộn đúng một khung nhìn, mờ ở hai đầu. | PLAY-1 §2.12 |
| B7 | *Đợt 21 thêm.* Dọc: ô mỗi mảnh trong khay là một phần ba khay (tới đợt 20; A23 ô 107 cho mảnh 69). Từ đợt 21, khi mảnh nhỏ hơn cỡ mảnh lấp đủ một phần ba khay (làm tròn xuống của một phần ba khay chia 1,54; ở A23 là 69, bằng mảnh, nên A23 giữ ô 107), ô bằng làm tròn lên của 1,54 × cỡ mảnh (tính bằng hàm bố cục, chưa chạy trên máy: 600 × 960 ô 124 cho mảnh 80; 800 × 1280 ô 185 cho mảnh 120), theo `8084403456` và `8085413655` mục 5. | Ô thanh `pitchW = max(48, pw + 12)`: mảnh cộng 12, sàn 48 (lấy cỡ mảnh 69 của A23 làm `pw` thì ô 81); §2.17(B) giữ đúng công thức này. | PLAY-1 §2.12, §2.17(B). Chờ §0 của Paul (trong chat, điểm 6 của `8086189333` nhận khay xếp sát; chưa phải §0). |
| B8 | *Đợt 26 thêm.* Vùng nhận mảnh: tâm mảnh lệch ra ngoài mép bàn tới 12 dp vẫn tính vào ô ở mép. Số 12 là hằng `kVintageTargetInflate` (`vintage_geometry.dart` dòng 33, dùng ở dòng 172); mã chưa có assert so số này với khe; test `vintage_geometry_test.dart` chỉ ghim số 12. | §2.6 trên `main` (dòng 141): vùng nới là "hằng số dẫn xuất ≤ khe, có assert". Từ `c8b4b49`, PLAY-1 dòng 143 ghi theo mã vintage: hằng số 12, chưa có assert. | PLAY-1 §2.6. *Sau khi gộp #205:* §0 của Paul (`8110500152` mục 11) nhận chung mục 3 này nhưng không nêu tên chỗ B8. Trả lời trong chat ngày 29/12/2026 là nhận: thả lệch ra ngoài mép bàn chừng 2 mm (số 12 dp) vẫn tính vào ô ở mép; câu hỏi đó không nêu việc mã chưa có assert. Lời chat, chưa phải §0. *Sau lời duyệt `8171071368`:* chủ kho duyệt dòng 1.8b (bảng A ở mô tả PR #205) ở comment `8171071368` trên PR #212, giữ 12 dp. Số đo trên A23 (issue #2, `8170184570`): tâm mảnh lệch 12,0 dp ra ngoài mép vẫn vào ô ở mép, lệch 14,2 dp thì không; 12 dp trên A23 là khoảng 2,1 mm. Mã vẫn chưa có assert cho số này. |

B6 là phần của §2.12 mà bên soát không đưa vào 6 luật cần gắn; em ghi ra để Paul biết còn lệch.

### C. Tranh trên bàn

| # | Bản chốt | Contract | Nguồn |
|---|---|---|---|
| C1 | Bản vẽ chốt: bàn luôn vuông, mọi tranh cắt vuông quanh tiêu điểm (Niagara vẽ như vậy); PR này làm vậy tới đợt 6. **Từ đợt 7:** 54 tranh full chơi trên bàn chữ nhật đúng tỉ lệ tranh, không cắt, không giãn, dài nhất 1,50; 71 tranh `focal_crop` giữ bàn vuông; tranh full dài hơn 1,50 (7 tranh, mục 14.2) bị game cắt tại tiêu điểm cho tới khi bên nội dung cắt. Panorama bỏ (mục 7.3). | 54 tranh `original_ratio` (Niagara là một) chơi đúng tỉ lệ thật: bàn chữ nhật, không cắt, không giãn; panorama khoá ngang (PLAY-1 §2.11 trên `main`; nhánh này ghi bỏ panorama ở `112768a`, chờ §0 của Paul). Trên main hiện 54 tranh này là `full` (ép cả tranh vào ô vuông) trong lúc chờ PLAY-1. | CROP-1 §0 câu 5 và 12, §2 (CROP-1.md:15, 23, 68); PLAY-1 §2.1, §2.11 |
| C2 | Bản vẽ chốt: màn hoàn thành là bản cắt vuông đó. **Từ đợt 6:** màn hoàn thành hiện cả bức tranh đúng tỉ lệ (mục 10.4) — **khớp**, cả với 7 tranh dài hơn 1,50: trên bàn chúng bị cắt về 1,50, còn màn hoàn thành hiện trọn bức (*đợt 11 sửa dòng này: trước đây ghi sai là còn bị cắt*); từ đợt 13 khung tranh ở màn hoàn thành theo hình cả bức tranh, không theo khung của bàn (mục 17.1). | Màn hoàn thành hiện trọn tranh. | CROP-1 §2.7 (CROP-1.md:99) |

Với 54 tranh original, bảng đo của CROP-1 ghi rõ chủ thể không lọt khung vuông. Cắt vuông như bản
chốt nghĩa là 54 tranh đó mất hai bên (hoặc trên dưới). Tới đợt 6 đây là chỗ lệch lớn nhất về nội dung; từ đợt 7
chỉ còn 7 tranh dài hơn 1,50 bị cắt (mục 11, mục 14.2).

### D. Hoàn thành

| # | Bản chốt | Contract | Nguồn |
|---|---|---|---|
| D1 | Không mở route `CompletionScreen`. Truyện hiện ngay trên màn chơi. | Route riêng `CompletionScreen`, `markSolved` rồi `pushReplacement`. | S1-05 §4 (S1-05.md:124); UI-3 (UI-3.md:205) |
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
| F1 | Từ đợt 13: một nút menu 3 gạch ở góc trên trái thay nút lùi và Restart; từ 29/12/2026 màn dọc ở góc trên phải, hộp treo dưới nút, sát mép phải (mục 18). Hộp mở ra có bốn dòng "Back to Home", "Keep Playing", "Restart", "Settings"; Sound nằm trong Settings của hộp, cùng Theme và Keep screen on. Màn hoàn thành không có nút trên. (*Đợt 16 sửa dòng này: trước đây còn tả "Sound" là một dòng của menu cũ.*) | Sound là một action riêng trên AppBar. | MENU-1 §2.5; PLAY-1 §2.20(A) |
| F2 | "Restart" trong hộp hỏi lại "Start this puzzle again?" với "Keep Playing" và "Restart"; "Back to Home" rời ván, ván vẫn lưu. (*Đợt 16 sửa: trước đây ghi "Back to themes".*) Lời chat, ghi nhận `8051988238`, `8052005632` mục 1 và `8064528592` câu 1. | Không có menu Pause/Restart/Quit trong ván. Erratum `fbabf61` đã thêm ngoại lệ cho màn vintage, chờ §0. | MENU-1 §3 |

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
| H2 | Chữ phần khung (nhãn nút, tên tranh ở màn chơi, dòng số mảnh trong khung truyện, Skip, 3 nút, dòng thời gian) ngừng lớn ở 1,35×; ở mọi cỡ chữ máy, kể cả dưới 1, tên ở màn chơi hiện ra từ 17, trừ các cửa sổ có bàn không chơi được ở mục 17.12 và 17.13 và, từ đợt 18, các cửa sổ chiếm 35% màn hình trở xuống (mục 17.14; từ đợt 19 tính không gồm thanh của máy) và, từ đợt 19, ở màn ngang, phần màn lớn hơn mà bàn đã ở sàn và khe đã khép (mục 17.15); ở màn ngang tên không bao giờ dưới 14 nhìn thấy (*đợt 17 sửa: trước ghi "không bao giờ dưới 17", sai ở các cửa sổ đó và ở chữ máy dưới 1; chữ máy dưới 1 vẫn hiện từ 17 theo câu trả lời trong chat, ghi nhận `8058922266` câu 4*). Truyện, và từ đợt 15 cả tên trong khung truyện, theo đủ cỡ chữ của máy; tên trong khung truyện chỉ nhỏ dưới 18 khi một chữ sẽ bị gãy, không nhỏ hơn chữ truyện (mục 17.11, 17.12). (*Đợt 16 sửa: trước đây ghi cả đầu khung truyện ngừng ở 1,35.*) | Không kẹp cỡ chữ. | PLAY-1 §2.15(E), §2.20(E); thresholds.yaml:18 |

### I. Quy trình

| # | Việc | Ghi chú |
|---|---|---|
| I1 | Công tắc mặc định tắt. | 25 file test đã khoá gọi `JigsawPlayScreen`, và `.maestro/persistence_restart.yaml` khẳng định "Completed" / "Play again". Bật mặc định cần PR test đi trước theo quy trình. |
| I2 | Đợt 2: PR này **có** thêm 12 file test mới trong `test/features/vintage_play/` và khoá chúng trong `harness/tests.lock`. | Quy trình của kho: PR test riêng đi trước, người viết code không tự viết và tự khoá test (`harness/MUSE_STEPS.md`). Ở đây James bảo phiên dựng viết cả test, nên test **không độc lập** với code. Thay đổi trong `test/` và `tests.lock` cần code owner duyệt. Xem mục 7.1. |
| I3 | Không thêm phông hay ảnh. | Tấm gỗ "Next painting" vẽ bằng code, không dùng ảnh Canva của bản vẽ (PLAY-1 §3 cấm asset mới). |

### Trạng thái chờ §0 — cập nhật 26/12/2026 (phòng build ghi)

Theo câu trả lời của Paul trong chat, người dùng chuyển lại (chưa phải §0), các chỗ lệch dưới đây Paul đã nhận; tất cả vẫn **chờ §0 của Paul trên head cuối**, ký một lần theo trình tự `8085530100`:

- **Điểm 6 — khay cầm dọc:** xếp sát như quyết 5 của `8085413655` (dòng B3 và B7, mục 17.17; *phòng Duet sửa dẫn ở đợt 22*) và **bước mũi tên 70% bề rộng khay mỗi lần bấm** (dòng B6: bản chốt cuộn 0,7 khung nhìn mỗi lần bấm; contract §2.12 ghi nút cuộn đúng một khung nhìn) — Paul nhận, **thay** "một khung nhìn" ghi ở `7863373232` (PR #190; điểm 6 của `8086189333` ghi "nhận" cho cả hai phần, chữ "đã ký" trong điểm 6 nói về "một khung nhìn" của `7863373232`; comment `7863373232` không còn dùng làm căn cứ cho #205, `8086893429` mục 4).
- **Điểm 11 — nhận chung các chỗ lệch còn lại của mục 3 này:** không thanh tiêu đề (A1, A2), khay gỗ (B2), cầm ngang khay hai cột cuộn được (B1), màn hoàn thành ngay trên màn chơi với ba nút (D1, D3), bỏ con dấu và nghi thức Masterpiece (D5), đồng hồ đứng khi mở menu hoặc rời app (E3, E4), nút nhỏ nhất 48 (H1), và cỡ bàn cầm ngang (A7; kích thước, thanh và tên dùng cho hai số 335 và 267 đã ghi ở dòng A7, bên điều phối kiểm hai số ở `8086097460`; *phòng Duet sửa dẫn ở đợt 22*).
- **Bốn mục kê tên riêng** (theo ghi nhận của điều phối: văn bản §0 phải kê tên riêng từng mục, `8086364372`): chữ nghiêng giả lập (A4), bảng màu riêng `VintagePalette` (A5), chuông hoàn thành đổi chỗ kêu (D6), và **Theme + Keep screen on có ở cả hai menu** (F1 và mục 15.5 điểm 1).
- *Phòng Duet thêm ở đợt 22 (chưa phải §0):* các dòng khác của mục 3 cũng thuộc điểm 11 (nhận chung) và cần có tên trong văn bản §0: nút chỉ hiện sau khi đọc hết hoặc Skip (D2), nhãn "Time played" (D4), `best_time` là giờ lắp ghép thuần (E5). Paul trả lời riêng trong chat (ghi nhận `8087066075`, chưa phải §0): hình con mắt và cây nến, số lượt là chấm đồng (A3): nhận; chữ phần khung ngừng lớn ở 1,35× (H2): nhận; khay trôi theo đà của Flutter (phần quán tính của B6): nhận tạm, xem lại trên A23; tranh ghép xong to hơn lúc chơi ở vài cửa sổ hiếm, vì khi tranh còn chỗ to thêm thì khung truyện không giữ quá 52% (tablet lớn 40%) (mục 17.17): nhận; bàn cầm dọc trên tablet không dừng ở 640 (dòng A8): nhận, cho màn vintage; viền ô sắp thả trên nền tối giữ cách vẽ hiện nay, chỉ cho màn vintage (PLAY-1 dòng 143; `8087666117` mục S1). **Điểm 10 — bảy tranh dài hơn 1,50 bị cắt trên bàn (CROP-1 §2.4):** câu trả lời của Paul trong chat là nhận tạm (điểm 10 của `8086189333`); chưa ghi ở PLAY-1, CROP-1 hay danh sách này trước đây.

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
   trượt và mờ dần, hiện ngay trạng thái cuối. *Sau mục 19:* TalkBack bật thì cũng bỏ cảnh mở, hiện ngay trạng thái cuối.
6. **Ảnh tranh không tải được:** mảnh tô màu phẳng, vẫn chơi được.
7. **Nút lùi của máy:** đang mở menu thì đóng menu; không thì rời ván (ván được lưu).
8. **Wakelock, tờ Sound, rung khi đặt mảnh:** dùng lại đúng dây nối của màn chơi hiện tại. Đợt 2:
   màn hình chỉ được giữ sáng trong lúc lắp ghép; giải xong thì thả, "Play again" thì giữ lại.
9. **(Đợt 2) Thả mảnh về đúng ô nó đang nằm:** không tiếng, không lời đọc, không ghi lưu. Trước đó
   (và trên màn chơi hiện tại) ca này vẫn kêu và ghi lưu lại.
10. **(Đợt 2) Chờ chia bài:** ván mới chờ thứ tự màu tính xong rồi mới hiện mảnh trong khay; trong
    lúc chờ khay trống, không thao tác được, giờ chưa chạy. Chưa đo trên máy thật là chờ bao lâu.
11. **(Đợt 2) Sau khi truyện lộ dòng thời gian và 3 nút:** đọc tới cuối thì 3 nút chỉ nhận chạm sau 0,8 giây; bấm Skip thì nút nhận chạm ngay, trừ ở chỗ Skip vừa nằm, để cú
    bấm thứ hai vào "Skip ›" không trúng "Play again" (lỗi 5 của bên soát).
12. **(Đợt 3, đã bỏ ở đợt 8 và đợt 10) Ngoại lệ của "chạm lúc khay đang trôi chỉ dừng khay":** lúc đầu bấm
    mũi tên lúc khay còn đang trôi thì vẫn cuộn tiếp một bước. Nay cú bấm đó chỉ làm khay dừng, kể cả trong 260 ms
    khay chạy sau một lần bấm mũi tên (mục 14; bản soát `47fc92f` câu 3, ghi nhận `7992793330`). Chạm vào bàn lúc khay đang
    trôi thì khay dừng và cú chạm vẫn có tác dụng trên bàn.
13. **(Đợt 3) Chạm vào dải mũi tên lúc khay đứng yên là bấm mũi tên,** kể cả khi có mảnh nằm dưới dải: muốn lấy
    mảnh đó thì kéo nó ra, hoặc cuộn cho nó ra khỏi dải rồi chạm.

Một điều thấy được khi cắt vuông: vài ảnh tranh có sẵn viền tối trong file (ví dụ `a1p1`), nên mép
bàn lộ một vạch tối ở trên và dưới. Đó là dữ liệu ảnh, PR này không đụng `content/`.

## 5. Đã kiểm gì

Trên head của đợt 4, theo CI (ghi nhận ở `7976382448`):

- `flutter analyze`: sạch.
- `flutter test`: **1224/1224 đạt** = 875 test đã khoá từ trước (công tắc tắt, không file nào đổi)
  + 349 phép thử của màn vintage (313 của đợt 1–3, mục 7.1, và 36 của đợt 4, mục 8.6).
- Toàn bộ cổng tĩnh của `ci.yml`: engine purity, tests lock, 32 bước `check_e_step.sh`, 6 bước E
  và độ phủ engine đều đạt.

## 6. Chưa kiểm được

- **Phòng Duet chưa chạy trên máy Android thật hay máy ảo.** Môi trường dựng không có Android SDK nên cũng
  chưa build được APK có bật công tắc. CI build APK debug với công tắc tắt; từ `996fe3b` CI còn build một AAB có cờ, chỉ để
  kiểm biên dịch. *Paul có cầm bản bật công tắc trên A23 và nhận xét bằng lời (`7969724781`, `7976383082`), chưa phải §0.*
- Vì vậy chưa đo: độ mượt khi kéo mảnh và cuộn khay trên máy yếu, phông chữ và bóng đổ thật trên
  màn hình máy, tai thỏ / lỗ camera / thanh điều hướng cử chỉ, rung, âm thanh, TalkBack thật.
- Chưa so từng điểm ảnh với bản vẽ.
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

Lúc đợt 3: 14 file trong `test/features/vintage_play/` (13 file test + 1 file dùng chung), 313 phép thử
(đợt 2: 12 file, 276 phép thử; đợt 3 thêm 2 file, 37 phép thử). Mỗi tên phép thử bắt đầu bằng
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
  mà code cũ ở head `5a43466` không có. Vì vậy em không có bảng "ca nào đỏ trước khi sửa" cho
  đợt 2. Đợt 3, test gợi ý gọi tham số mới của khay mà code cũ không có.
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
| FS100-03, 05 | Ba nút bấm được ngay khi lộ. | Ba nút nhận chạm sau 0,8 giây (cách sửa lỗi 5). *Đợt 10: sau Skip nhận chạm ngay, trừ chỗ Skip vừa nằm (mục 14.3).* |
| VLS-02 | Vùng chạm mũi tên ≥ 48. | Đúng, nhưng vì vậy vùng chạm mũi tên trên lấn 2dp vào hàng mảnh đầu, và trên A23 ngang vùng mũi tên dưới che vào hàng thứ hai (xem lỗi 9). Test "tới được" bằng chạm tính theo điểm chạm lùi vào 4dp; từ đợt 3 kéo thì tới được mọi mảnh đang lộ (VBUG-09). |

### 7.2 10 lỗi — sửa cả 10 (8 ở đợt 2; lỗi 7 và 9 ở đợt 3, theo lựa chọn của James)

| # | Lỗi bên soát nêu | Đã làm | Test |
|---|---|---|---|
| 1 | Gợi ý trừ lượt khi không làm gì | Bấm khi đang kéo, đang giữ Preview, hoặc gợi ý trước còn sáng: không trừ lượt. | VBUG-01 |
| 2 | Giữ màn hình sáng sau khi giải xong | Thả ở mảnh cuối; "Play again"/Restart sau khi giải thì giữ lại. | VBUG-02 (màn và shell) |
| 3 | Menu mở mà trình đọc màn hình vẫn đặt được mảnh, dùng được Hint | Khi menu mở: chạm, Hint, mũi tên, Preview đều bị bỏ qua; lớp menu chặn semantics bên dưới. | VBUG-03 |
| 4 | Hệ điều hành huỷ cử chỉ giữa lúc kéo thì mảnh vẫn bị đặt | Huỷ chỉ trả mảnh về chỗ cũ: không đặt, không tiếng, không ghi lưu. | VBUG-04 |
| 5 | Skip rồi bấm lại có thể trúng "Play again" | Ba nút chỉ nhận chạm sau 0,8 giây kể từ lúc lộ; bấm đúp Skip vô hại. *Đợt 10: sau Skip nhận chạm ngay, trừ chỗ Skip vừa nằm (mục 14.3).* Không thêm hộp hỏi lại. | VBUG-05 |
| 6 | Kéo ngắn 13–18dp trong khay vừa cuộn vừa chọn nhầm | Một ngưỡng 12dp quyết cuộn hay nhấc; đã cuộn thì không còn là chạm. | VBUG-06, VTG-01 |
| 7 | Chạm để dừng khay đang trôi bị coi là chạm mảnh | Đợt 3, James chọn: cú chạm bắt được khay đang trôi chỉ làm khay dừng; không chọn, không nhấc mảnh. Ngón đó vẫn cuộn tiếp được. | VBUG-07 |
| 8 | Xoay máy khi đang đọc truyện thì không lộ thời gian và ba nút | Mốc cuộn bị kẹp lại mà không báo. Giờ khung truyện kiểm lại mốc cuộn khi kích thước đổi. | VBUG-08 |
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
| 4 | Gợi ý: lưu `hints_used`; sáng mảnh cùng ô nhà 1,6 giây (§2.12) | **Phần nhìn thấy đã gắn ở đợt 3** (James chọn): mảnh đầu khay và ô nhà cùng sáng 1,6 giây, khay cuộn về mảnh đó; test VHT-01 … 03. **Phần lưu số lượt:** lúc đợt 2 chưa làm (thoát ván rồi vào lại có lại 3 lượt). Đợt 22 đã làm theo quyết trong chat ngày 26/12 (ghi nhận `8086893429` và `8086914986` mục 1): số gợi ý đi theo ván dở, lưu ở bảng `settings`, không đổi schema (mục 17.18, dòng G3). *Sau khi gộp #205:* Paul đã ký ở §0 `8110500152` mục 7, gồm cả nơi lưu. |
| 5 | Panorama: khoá ngang, tấm Start, khay lật trang (§2.11) | **Không dựng.** James quyết ngày 23/12/2026: bỏ bố cục panorama, một bố cục cho mọi tranh (nguyên văn: "Bỏ panorama"). Quyết định này đổi quyết định của Paul ghi trong PLAY-1 §2.11 ("Tự xoay ngang luôn", 19/12/2026). Comment `7974853417` trên PR này (tài khoản chủ kho, ký tên Paul, 23/12/2026) xác nhận bỏ khung panorama; bên soát chưa nhận comment `7974853417` là câu §0. Việc sửa §2.11 trên GitHub đã làm: PLAY-1 §2.11 đổi ở `112768a` (mục 7.4), chờ §0 của Paul. |
| 6 | Đo máy thật và hiệu năng trên A23 (§2.14) | **Không làm được ở đây:** môi trường dựng không có máy Android. |

**Hai điều Paul cần biết ở luật 4 và 5:**

- **Luật 4, phần lưu số lượt.** Lúc đợt 2 em ghi: cần thêm một cột vào bảng lưu ván dở; cổng SAVE-1 của kho ghim
  schema 2 và PR #196 (nháp, chưa gộp) đã thêm `hints_used` với schema 3, nên PR này không đổi schema lần hai; cột đó nên
  đến từ #196. Đợt 22 lưu số gợi ý ở bảng `settings`, không đổi schema (mục 17.18).
- **Luật 5, bỏ panorama.** PR này không gỡ, không thay tranh nào và không đụng danh mục tranh. James
  nói phòng build sẽ tìm tranh khác thay cho các tranh panorama.

### 7.4 Chưa làm và vì sao

- Lưu số lượt gợi ý đã dùng (luật 4): lúc đợt 2 chờ cột `hints_used` của PR #196; đợt 22 đã làm, số gợi ý đi theo ván
  dở (mục 17.18).
- Panorama (luật 5): không dựng, theo quyết định của James; comment `7974853417` trên PR ký tên Paul, đăng từ
  tài khoản chủ repo, không tính là §0 của Paul. *Đợt 22 sửa:* PLAY-1 §2.11 đã đổi ở `112768a` (bỏ panorama; câu trả lời
  của Paul trong chat, điểm 9 của `8086189333`, chưa phải §0); chờ §0 của Paul.
- Luật 6 và mọi phép đo trên máy thật: không có máy.
- Phần còn lại của §2.12 (quán tính 0,92, nút cuộn một khung nhìn): mục B6. Dồn chỗ trượt 260 ms
  đã làm ở đợt 4.
- Chuyển động "hít" khi mảnh rơi vào ô: đợt 1–3 chưa có (mảnh vào ô ngay lúc nhả tay). Paul cầm
  thử thấy thiếu, James bảo chỉnh: đợt 4 đã thêm (mục 8), đợt 5 chỉnh lại theo đoạn quay (mục 9).
- Ảnh chụp ở mục 2 chưa dựng lại cho đợt 2, 3, 4 và 5.
- Lúc đợt 2, phòng Duet không đăng comment nào lên issue #2; James chưa bảo đăng. Câu này chỉ nói về phòng Duet, không nói về
  comment của phòng build và phòng Game design ở các đợt 2 tới 10. Từ đợt 17, phòng Duet có đăng comment ở issue #2:
  `8059757285`, `8062380705` (25/12) và `8090518670` (26/12). Các chỗ lệch kỳ vọng nằm ở mục 7.1.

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
| Đang kéo | Mỗi lần ngón nhích dựng lại cả màn, vẽ lại khay. | Mảnh bám ngón 1:1, không làm trễ. Chỉ một lớp vẽ riêng (mảnh đang cầm và viền ô đích) vẽ lại; bàn và khay không dựng lại, không vẽ lại. |
| Nhả trên một ô | Mảnh hiện ngay trong ô. | Mảnh được **hút** vào ô trong 140–240 ms tuỳ quãng: lao nhanh lúc đầu rồi hãm êm (hơn nửa quãng trong 1/5 thời gian đầu, không vọt quá ô), tới nơi thì nhún nhẹ một lần (nhỏ đi 3,5% rồi trả về, 160 ms). Ô đúng hay ô sai chuyển động y hệt nhau: không lộ đáp án. **Đợt 5 đổi:** hút còn 33–120 ms, bỏ nhún (mục 9.3). |
| Nhả hụt; hệ thống huỷ cử chỉ; mở menu lúc đang cầm | Mảnh biến về chỗ cũ. | Mảnh trượt về chỗ cũ trong 200–340 ms, tăng rồi giảm tốc. Không tiếng, không lưu, như trước. |
| Mảnh bị đẩy khỏi ô (đổi chỗ) | Hiện ngay ở chỗ mới. | Trượt sang chỗ mới, nằm dưới mảnh vừa đặt. |
| Chạm mảnh rồi chạm ô | Hiện ngay trong ô. | Trượt từ chỗ nó nằm vào ô, cùng kiểu hút. |
| Kéo mảnh từ bàn về khay | Hiện ngay trong khay. | Trượt về khe của nó; các mảnh khác trượt mở chỗ. |
| Khay dồn chỗ | Dồn ngay. | Trượt 260 ms, giảm tốc dần (số của PLAY-1 §2.12). Chạm thì tính theo vị trí cuối, đúng contract. **Đợt 5 sửa:** khay không còn nhảy khi đang cuộn sát cuối (mục 9.6). |
| Số đếm trên huy hiệu | Cả màn dựng lại mỗi khung trong 320 ms. | Chỉ huy hiệu dựng lại. |
| Khung hình tới trễ | (không có chuyển động) | Mỗi khung chuyển động chỉ tiến tối đa 32 ms, nên máy khựng thì mảnh chậm lại một nhịp chứ không nhảy cóc. |
| Mảnh cuối | Hiện ngay, màn hoàn thành chạy. | Màn hoàn thành bắt đầu ngay lúc nhả tay như trước; mảnh được hút theo tấm bàn đang dời. |
| Máy bật "Xoá hiệu ứng động" | — | Không gì trượt: mọi thứ tới nơi ngay. |
| Xoay máy giữa chừng | — | Mảnh đang trượt tới nơi ngay. |

### 8.3 Không đổi

- Bàn cờ đổi, tiếng đặt mảnh, lời đọc cho TalkBack và điểm lưu vẫn xảy ra **ngay lúc nhả tay**
  (SOUND-1: mỗi lần phân giải đặt mảnh một lời gọi). Chuyển động chỉ là hình.
- Chỗ rơi vẫn là ô chứa tâm mảnh tại vị trí nhả; lift L48; cỡ mảnh khi kéo; viền ô đích nằm trên
  mảnh và cùng kiểu cho ô đúng lẫn ô sai; không cộng lệch chỗ bấm. Khi đã cầm yên, mảnh được vẽ y
  như trước (cùng chỗ, cùng cỡ, cùng bóng).
- Không file nào ngoài `lib/features/vintage_play/` và test của chính màn này (cùng các dòng khoá của chúng trong `harness/tests.lock` và tài liệu này) bị đổi. Công tắc vẫn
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

1. **Tiếng (và rung) phát lúc nhả tay hay lúc mảnh chạm ô.** Lúc đợt 4, tiếng
   phát lúc nhả; mảnh ngồi vào ô sau 0,14–0,24 giây, phần lớn quãng đi xong trong khoảng 50 ms đầu.
   Dời tiếng tới lúc chạm ô là đổi cách hiểu SOUND-1/SNAP-1 nên em không tự làm. *Đợt 5:* mảnh
   ngồi vào ô sau 33–120 ms, nên tiếng và hình gần như trùng nhau; tiếng vẫn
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
   màn mỗi khung; chưa tối ưu vì yêu cầu đợt này là kéo mảnh. *Mũi tên đi 0,7 khung nhìn (70% bề rộng khay); đợt 21 Paul nhận
   trong chat (`8086189333` điểm 6), chưa phải §0; dòng B6 ở mục 3.*

### 8.6 Test

- Thêm `test/features/vintage_play/vintage_motion_test.dart`, 36 phép thử ở đợt 4 (đợt 5: 39, xem
  mục 9.8):

  | Ca | Số phép thử | Kiểm gì |
  |---|---|---|
  | VMO-01 | 2 | Các con số: thời gian hút và trượt về theo quãng; đường cong hút đi hơn nửa quãng trong 1/5 thời gian đầu, không lùi, không vọt quá. |
  | VMO-02 | 5 | Mô hình chuyển động: khung đầu vẽ ở điểm xuất phát dù khung tới trễ; mỗi khung tiến tối đa 32 ms; hút xong nhún một lần rồi hết; trượt về không nhún; nhấc lên 120 ms trong khi vị trí theo luật có ngay; ngón không nhích thì không vẽ lại. |
  | VMO-10 | 2 | Kéo mảnh qua 12 bước: không dựng lại, bàn và khay không bị đánh dấu vẽ lại, chỉ lớp mảnh đang cầm vẽ lại; mảnh nằm đúng trên ngón từng bước. |
  | VMO-11 | 4 | Nhả trên ô: bàn cờ và tiếng đổi ngay trước khi vẽ khung nào; mảnh đi hơn nửa quãng trong 3 khung, không lùi, có nhún, tới nơi đúng hạn; ô sai: mảnh cũng trượt và tới nơi, không có tiếng. |
  | VMO-12 | 5 | Nhả hụt, bị hệ thống huỷ, mảnh trên bàn nhả ra ngoài: trượt về; không tiếng, không lưu (kiểm ở ca mảnh khay nhả hụt). |
  | VMO-13 | 4 | Nhấc: vẽ từ khe lên trong 120 ms; luật không chờ hình (nhả khi còn đang lên vẫn rơi đúng ô). |
  | VMO-14 | 2 | Máy xoá hiệu ứng động: nhấc, đặt, hụt, dồn khay đều tới nơi ngay. |
  | VMO-15 | 4 | Khay dồn chỗ 260 ms; chạm trúng mảnh ở vị trí cuối ngay từ khung đầu; mảnh về khay thì các mảnh khác mở chỗ. |
  | VMO-16 | 2 | Đổi chỗ: mảnh bị đẩy cũng trượt (sang ô khác, hoặc về khay), nằm dưới mảnh vừa đặt. |
  | VMO-17 | 2 | Chạm-chạm: mảnh trượt từ khe vào ô. |
  | VMO-18 | 1 | Số đếm chạy mà bàn và khay không dựng lại. |
  | VMO-19 | 1 | Mảnh cuối: hoàn thành tính ngay lúc nhả; mảnh ngồi đúng ô trên tấm bàn đang dời. |
  | VMO-20 | 2 | Xoay máy thì mảnh đang trượt tới nơi; bắt lại mảnh đang trượt về thì nhấc từ chỗ nó đang ở. |

- Sửa test cũ của chính PR này, không nới phép so nào: 13 dòng đọc vị trí và ô đích của mảnh đang
  cầm chuyển từ lớp vẽ khay sang lớp vẽ mới (cùng giá trị, cùng phép so); 4 ca soi điểm ảnh VLS-05
  thêm bước chờ mảnh tới nơi rồi mới soi; harness thêm `motionPainter`, `motionOf`, `traySliding`,
  `settleMotion`. Không test nào bị bỏ qua hay tắt; không test nào có từ trước PR này bị sửa.
- Như các đợt trước: test do **chính phiên viết code** viết và khoá, không độc lập, cần code owner
  duyệt.
- File test mới không biên dịch được với code cũ (chưa có `vintage_motion.dart`)
  nên không có lần chạy đỏ theo nghĩa đó.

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
ở đây), rồi "Viền đen đứt quãng" và "đen mờ nhé" khi được hỏi về viền ô đích. Cùng đợt, PR sửa theo bản soát lại
head `c181057` của bên soát (issue #2, comment `7976382448`, kết luận CHỈNH, 17 mục), mục 9.6.

Đoạn quay chỉ dùng để hiểu **cảm giác**. Không hình, màu, hiệu ứng hay tài nguyên nào của game đó
được chép; màn chơi vẫn là bản chốt của James.

### 9.1 Đoạn quay cho thấy gì

Em chỉ xem được **ảnh tĩnh cắt từ đoạn quay** và **không nghe được
tiếng**. Những gì thấy trên ảnh:

- Mảnh đang cầm nổi lên, có bóng đổ, bám theo ngón.
- Nhả gần đúng chỗ: mảnh nằm vào chỗ, bóng mất,
  mảnh nằm phẳng. Không có nhún.
- Sau đó một quầng sáng xanh nhạt phủ cả mảnh, kèm vài đốm lấp lánh nhỏ.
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
| Tiếng đặt mảnh | Lúc nhả tay; mảnh ngồi sau 0,14–0,24 giây. | Vẫn lúc nhả tay. Không đổi SOUND-1/SNAP-1. |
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
là mặt bàn.

- **Chỉ đen mờ, không mép kem:** trên tranh sáng và trên mặt bàn màu kem (chế độ sáng) đọc rõ. Trên tranh tối thì **gần như mất** (suy từ màu, chưa thử trên máy). Ở chế độ tối, mặt bàn gần đen nên phần
  viền nằm ngoài mảnh cũng mất. PLAY-1 §4 mục 9 đòi "viền đích thấy được cả hai mode".
- **Có mép kem (bản đang đẩy):** trên nền sáng mép kem lẫn vào nền, viền đọc là nét đứt đen mờ đúng
  như đã chọn. Trên nền tối, mép kem hiện ra thành hai sợi sáng mảnh ôm lấy nét đen, nên viền vẫn
  thấy.
- Test VTO-02 ghim điều này: với 9 mức xám từ đen tới trắng, ở cả hai chế độ, luôn có một bậc sáng
  tối ít nhất 3:1 ngang qua nét (cùng thước đo PLAY-1 dùng cho khay).

Giới hạn, nói thẳng: đây là tranh một màu và ảnh dựng trong test, không phải tranh thật trên máy
thật. Tranh nhiều chi tiết có thể nuốt một nét mảnh và mờ nhiều hơn tranh phẳng. Mắt Paul trên A23
mới phán được.

Nếu Paul muốn khác: chỉ đen, không mép kem → đặt `targetOutlineEdge` trong suốt (viền sẽ mất trên
tranh tối và ở chế độ tối; VTO-02 sẽ đỏ và phải sửa theo quyết định đó). Đậm hơn hay nhạt hơn → đổi
độ đục của `targetOutline`.

### 9.6 Bản soát lại `7976382448`: từng điểm

| Mục | Đối chiếu | Đợt 5 |
|---|---|---|
| DND-03 khay giật khi đặt mảnh lúc cuộn sát cuối | **Đúng.** Khi khay ngắn lại, độ cuộn chỉ được kéo về trong giới hạn ở bước dựng hình sau đó, còn cú trượt dồn chỗ thì tính theo khe cũ: cả khay nhảy rồi các mảnh sau chỗ trống trượt ngược về. | **Đã sửa.** Độ cuộn được kéo về ngay lúc mảnh rời khay, và mỗi mảnh trượt tới khe mới **từ đúng chỗ mắt đang thấy nó**. Không gì nhảy. Test VTS-01. |
| DND-05 hai thao tác cách nhau dưới 260 ms thì mảnh nhảy nhỏ | **Đúng.** Cú trượt thứ hai bắt đầu lại từ khe cũ. | **Đã sửa** bằng cùng cách: cú trượt mới tiếp từ chỗ mảnh đang ở. Test VTS-02 (mảnh thứ hai rời khay; mảnh từ bàn về khay khi khay còn đang dồn). |
| DND-04 120 ms đầu khi nhấc, hình đang đi lên còn viền tính theo tâm luật | **Đúng, và là cố ý** (mục 8.5 điểm 3): luật có hiệu lực ngay, viền nói đúng ô sẽ rơi nếu nhả ngay lúc đó. | Không đổi. Muốn mảnh có mặt trên ngón ngay khung đầu thì đặt `rise` về 0. Để Paul phán khi cầm máy. |
| DND-06 / T-04 thời lượng bị ghim cứng trong test đã khoá | **Đúng** ở VMO-01. | VMO-01 nay ghim **giới hạn**, không ghim từng số (mục 8.4). 260 ms của khay vẫn ghim vì đó là số của PLAY-1 §2.12. |
| T-02 / DND-07 không ca nào đo điểm ảnh viền; chỉ chạy chế độ sáng | **Đúng.** | Thêm `vintage_target_outline_test.dart` (VTO-01, VTO-02), đo điểm ảnh ở cả sáng và tối. |
| T-03 VMO-10 không bắt được việc bỏ RepaintBoundary | **Đúng.** | VMO-10 thêm phép kiểm: bàn, khay và lớp mảnh đang cầm mỗi cái nằm ngay dưới một RepaintBoundary riêng. |
| T-08 chưa có test mở menu khi đang cầm mảnh | **Đúng.** | Thêm VMO-21: mảnh về chỗ cũ, không đặt, không tiếng, không lưu; ngón cũ nhấc lên sau đó không làm gì. |
| DND-02 viền nét đứt đen chưa làm | Đúng lúc soát. | Đã làm (mục 9.4). |

**Không làm ở đợt 5, chờ Paul hoặc James (như bản soát nêu); trạng thái sau đó ghi ở từng dòng:**

- Luật panorama và 54 tranh `original_ratio` bị cắt vuông (L5, mục C1): đợt 7 cho 54 tranh bàn theo dáng tranh (mục 11);
  panorama bỏ, PLAY-1 §2.11 đổi ở `112768a` (mục 7.4), chờ §0.
- Lưu số lượt gợi ý đã dùng (L4 / DND-01): lúc đó chờ cột `hints_used` của PR #196; đợt 22 đã làm, số gợi ý đi theo ván dở
  (mục 17.18).
- Số đo trên A23 theo §2.14 (L6): chưa làm.
- Ai soát các test do chính phiên này viết và khoá (T-01): vẫn cần code owner duyệt.
- Lỗi 9 (chạm vào dải mũi tên) và một ca góc của lỗi 7 (mục B9 và B7 của bản soát): đợt 8 làm theo phương án 4a
  (`7977156314`, mục 12.1).
- Luật khay: khay hai cột cuộn, bước mũi tên 0,7, quán tính 0,92: dòng B6 ở mục 3 (mũi tên 0,7 Paul nhận trong chat ở
  `8086189333` điểm 6; quán tính nhận tạm ở `8087066075`; chưa phải §0).
- T-05, T-06, T-07 (bước đo hiệu năng của CI để `continue-on-error`; CI không build APK bật công tắc;
  cỡ A23 dọc trong harness thiếu 56 dp): nằm ở file CI và ở quyết định về harness, ngoài phạm vi
  phiên này được sửa. Phòng build thêm vào CI một bước build AAB có cờ ở `996fe3b` (chỉ kiểm biên dịch).

### 9.7 Chỗ lệch contract của đợt 5 — cần Paul

1. **Màu và kiểu viền ô đích.** Luật lúc đợt 5: viền hai lớp, ngoài trắng `selectOuter`, trong xanh
   `selectInnerThemed` (`#1565C0` sáng, `#64B5F6` tối; UI-1 §1 hàng 6, UI-2, "quyết định D của Paul"),
   PLAY-1 §2.6 dùng viền đó cho ô đích. Bản này vẽ nét đứt đen mờ có mép kem. Lựa chọn "Viền đen đứt
   quãng", "đen mờ nhé" là lời trong chat, chưa phải câu §0. Từ `112768a`, PLAY-1 §2.6 có erratum cho màn vintage ghi
   viền này (đen mờ 55%, mép kem, nét đứt; phòng build), chờ §0 của Paul. Viền **chọn** mảnh (chạm để chọn) và viền gợi ý
   không đổi.
2. **Mép kem của viền** là thứ em thêm để viền còn thấy được trên nền tối (mục 9.5). Paul nhận trong chat (`8086189333`
   điểm 8), chưa phải §0.
3. **Thời lượng hút 33–120 ms và bỏ nhún.** PLAY-1 §2.6 để việc ghim số tới khi nhìn trên máy; bản
   nháp FEEL-1 (PR #198) đang ghi 160–260 ms. Các số của đợt 5 theo đoạn quay, chưa ai cầm.
4. **Quầng sáng khi đặt đúng:** không làm (mục 9.2). Cần Paul quyết có đổi MENU-1 §0.1 mục 7 và
   SNAP-1 §0.1 hay không.
5. **Tiếng lúc nhả hay lúc chạm ô** (mục 8.5 điểm 1): vẫn lúc nhả; mảnh vào ô sau 33 tới 120 ms (điểm 3).
   *Đợt 14 (bản soát `8009676665`, DLT-06): đặt mảnh bằng hai lần chạm thì theo bản soát mất khoảng 5–8 khung ở 60 Hz,
   7–11 khung ở 90 Hz; em chưa đo lại.*

### 9.8 Test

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

### 9.9 Chưa kiểm được

- **Máy Android thật.** Không có máy: chưa ai cầm bản này. Cảm giác đặt mảnh, viền trên tranh thật
  và số khung hình trên A23 đều chờ Paul.
- **Tiếng.** Em không nghe được tiếng trong đoạn quay và không nghe được tiếng của bản dựng.
- Đoạn quay chỉ được xem qua ảnh tĩnh cắt ra.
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

- **Lúc đợt 6, đã đúng từ trước, không sửa:** Skip hiện và bấm được 0,9 giây sau khi bảng truyện mở (P0 FS100-01),
  không phụ thuộc việc cuộn truyện. Đợt 11 bỏ 0,9 giây: nay Skip có ngay khi khung truyện hiện (mục 15.2).
- **Đổi:** bấm Skip thì ngay khung hình kế tiếp đã có dòng "Time played" và ba nút, nguyên vẹn, truyện
  nhảy tới cuối (trước: trượt lên trong 380 ms).
- **Giữ một chỗ an toàn:** sau khi lộ ra, nút "Play again" nằm đúng chỗ Skip vừa bấm (FS100-02 kiểm ở màn ngang có thanh; các cỡ khác chưa có test, chưa chạy trên máy), nên chạm hai lần nhanh có thể chơi lại mất tranh vừa xong. Đợt 6 cho ba nút
  nhận chạm 1,2 giây sau lúc bấm Skip (0,8 giây khi máy xoá hiệu ứng động). Đợt 10 bỏ khoảng chờ đó: nay ba nút nhận chạm
  ngay, trừ chỗ Skip vừa nằm; chỗ đó nhận chạm lại khi đã qua một khoảng chạm đúp không có chạm nào
  (`VintageStoryPanel.skipSpotQuiet`, mục 14.3).

### 10.2 Tên tranh màn dọc

- Hạ 8 dp, lấy từ khoảng trống quanh bàn; máy chật không còn khoảng trống thì không hạ. *Từ 29/12/2026:* chỗ của tên theo mục 20.
- Tên dài **xuống hàng** thay vì cắt bằng "…": cỡ 21, không vừa thì 19, rồi 17. Khối tên nở xuống dưới,
  chỉ lấy phần trống phía trên bàn. Lúc đợt 6, bàn vuông không nhỏ đi và luôn cách khối tên ít nhất 12 dp. Các đợt 11, 12
  và 15 đổi luật này (mục 15.3, 16, 17.11): nay chỉ tên thiếu chỗ ở 17 mới làm bàn nhường, tới sàn 40%.
  *Đợt 10 (bản soát `7985895324`, R6-NAME-08):* bàn cao của tranh dọc (từ đợt 7) thì thấp đi khi tên dài. Tranh ở màn hoàn
  thành: trên điện thoại không đổi (đợt 12). Trên máy gập và tablet hẹp cầm dọc thì nhỏ đi ở vài tranh, vì từ đợt 20 tranh
  ghép xong bằng khung giấy lúc chơi (tính bằng hàm bố cục với tên và dáng thật của 125 tranh, chữ máy 1, có thanh, chưa chạy
  trên máy: 600 × 960 có 4 tranh, thấp đi nhiều nhất 9 dp; 673 × 841 có 12 tranh, nhiều nhất 28 dp; 852 × 883 có 3 tranh và
  711 × 1191 có 1 tranh, 9 dp; từ 753 × 1205 tới 1200 × 1920 không tranh nào). Nhận như vậy hay giới hạn số dòng tên là việc
  Paul quyết.
  Dòng đầu nằm ngang tâm nút menu. *Từ 29/12/2026:* chỗ của tên theo mục 20.
- Cỡ A23 thật theo ảnh (384 × 856 dp; thanh trên 27 và thanh dưới 48 là ước lượng, mục 3 dòng A7): mọi tên trong `content/manifest.json`
  hiện đủ, không cắt. Ví dụ tên Pantheon 2 dòng cỡ 21.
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
  hiện ngay. Bấm "Play again": bàn về hình lúc chơi (đợt 6 là ô vuông; từ đợt 7, tranh full có bàn chữ nhật, mục 11).
- Khớp CROP-1 §2.7 (màn hoàn thành hiện toàn tranh); khác mock của James (mock vẽ ô vuông).
- Lúc chơi không đổi: bàn vẫn là ô vuông cho tới lần đẩy bàn chữ nhật.

### 10.5 Thanh trên màn dọc

Lúc đợt 6, thanh trên giữ đúng mock chốt của James: tên tranh ở giữa, nút menu ở góc phải (Restart nằm trong menu),
không có nút lùi riêng; lời "Nút lùi và restart thôi" trong chat là cho thanh trên của PR #208. Đợt 9 và 10 (ghi ở đợt 11,
R9-DOC-03): thanh trên là nút lùi và nút Restart, Restart mở hộp có câu hỏi (mục 13, mục 14.1), giống PR #208. Từ đợt 13: một
nút menu 3 gạch ở góc trên trái thay hai nút đó (mục 17.1; dòng F1 ở mục 3). Từ 29/12/2026 nút ở góc trên phải, như mock chốt
(mục 18).

### 10.6 Chỗ lệch contract của đợt 6 — cần Paul

1. **P0 FS100-02** ghi "trượt 380 ms" khi bấm Skip; nay hiện ngay theo lời chat. Ba nút nhận chạm sau
   1,2 giây (em chọn để tránh chạm hai lần thành chơi lại). *Đợt 10:* không còn chờ 1,2 giây (mục 14.3).
2. **Tên màn dọc** xuống hàng và hạ 8 dp; bản chốt vẽ một dòng. Số 8 dp và thứ tự cỡ 21 → 19 → 17 là em
   chọn.
3. **Màn hoàn thành hiện cả bức tranh:** khớp CROP-1 §2.7, khác mock; thời điểm 550–1150 ms là em chọn.
4. **Màu mới `VintagePalette.layerFade`** (đen đặc, chỉ dùng độ trong của lớp để làm mờ đường ghép), đặt
   trong `lib/theme/` theo luật không dùng màu thô dưới `lib/features/`.
5. **Thanh trên** lúc đợt 6 khác PR #208 (mục 10.5); từ đợt 13 là một nút menu 3 gạch (mục 17.3 điểm 1).

### 10.7 Test

- **Mới, 13 phép thử** (đều do chính phiên viết code viết và khoá, không độc lập, cần code owner duyệt):

  | File | Ca | Số phép thử | Kiểm gì |
  |---|---|---|---|
  | `vintage_portrait_name_test.dart` | VPN-01 | 1 | Cỡ A23 thật: tên Pantheon 2 dòng cỡ 21, không cắt, nở xuống dưới, dòng đầu ngang tâm nút menu, bàn bằng cỡ khi tên ngắn, không đè menu hay bàn. |
  | | VPN-02 | 1 | Mọi tên trong manifest trên cỡ A23 thật: không tên nào bị cắt, không đè, bàn không đổi cỡ. |
  | | VPN-03 | 1 | Chữ phóng to 1,35 và 2 lần, một tên (Pantheon) ở cỡ A23: tên không cắt, bàn không đổi cỡ. |
  | | VPN-04 | 1 | Máy chật 384 × 729: khung tên và bàn như khi tên ngắn, cỡ chữ nhỏ lại (17 tới dưới 21), không đè; tên dài nhất bị cắt. *Đợt 11 và 12:* đổi (mục 15.3, 16). |
  | `vintage_whole_painting_test.dart` | VWP-01 | 4 | Đo điểm ảnh, A23 dọc và ngang: tranh ngang 4:3 hiện đủ bốn góc, không có đường ghép tối, khung giấy theo hình tranh; tranh dọc 1:2 hiện đủ bốn dải từ trên xuống dưới. |
  | | VWP-02 | 3 | Chưa mở trước khi bàn dừng, mở xong trong hơn một giây; máy xoá hiệu ứng động hiện ngay; "Play again" đưa bàn về ô vuông. |
  | `vintage_finish_test.dart` | FS100-02 | +2 | Khung hình ngay sau khi bấm Skip đã có dòng thời gian và ba nút nguyên vẹn (hai cỡ máy); ba nút chỉ nhận chạm sau 1,2 giây. *Đợt 10:* bỏ chờ 1,2 giây. |

- **Sửa** (file của chính PR này): `vintage_finish_test.dart` (FS100-02 theo lời chat; ca chạm hai lần);
  `vintage_bugfix_test.dart` (VBUG-05 chờ 1,2 giây sau Skip; *đợt 10:* bỏ chờ đó, nay kéo truyện tới cuối rồi kiểm ba nút chỉ
  nhận chạm 0,8 giây sau khi lộ, `VintageStoryPanel.footDelay`; sau Skip thì nhận chạm ngay, trừ chỗ nút Skip vừa nằm (mục 14.3 điểm 7)); `vintage_layout_test.dart` (số ghim VLS-01
  390 × 844 theo tên hạ 8 dp). Không test nào có từ trước PR này bị sửa; không test nào bị bỏ qua hay tắt.

### 10.8 Chưa kiểm được

- **Máy Android thật.** Chưa ai cầm bản này; ảnh A23 anh gửi là bản trước.
- Tên tranh trên máy thật có thể xuống dòng khác chút ít so với khi đo trong test.
- Lúc mở ra cả bức tranh chưa xem trên máy.
- Chưa build được APK bật công tắc ở đây (không có Android SDK), như các đợt trước.

## 11. Đợt 7 (23/12/2026): bàn chơi theo tỉ lệ tranh cho nhóm tranh full

Lời trong chat: "Đúng cả hai" (thay cho "bàn chơi giữ nguyên" trước đó). Đây là lời chat, chưa phải câu §0;
Paul ghi lên GitHub nếu nhận. Bên build ghi cùng quyết này ở issue #2 (comment `7982885018`, lời của bên
build, em đã đọc để đối chiếu): trần tỉ lệ 1,50 cho nhóm tranh full, cắt nhẹ các tranh dài hơn ở khâu sản
xuất nội dung, trong game bàn theo tỉ lệ tranh và không cắt thêm.

### 11.1 Đã đổi gì

- **Tranh `focal_crop` (71 tranh):** không đổi gì, vẫn bàn vuông như mock. Có test ghim rằng bố cục bàn
  vuông giống hệt trước.
- **Tranh full (không có `jigsaw_framing`, 54 tranh, kể cả 4 tranh panorama mà phòng build tìm tranh thay):** bàn là hình
  chữ nhật đúng tỉ lệ tranh, dài nhất 1,5 lần theo cả hai chiều. Tranh trong giới hạn đó hiện đủ cả bức,
  không cắt, không kéo giãn.
- **Tranh dài hơn 1,5** (chỉ còn vài tranh, bên nội dung sẽ cắt ở khâu sản xuất): cho tới khi được cắt,
  bàn dừng ở 1,5 và tranh được cắt cho vừa tại điểm focal (hoặc giữa tranh), không bao giờ kéo giãn.
  **Em không sửa ảnh hay manifest.**
- **Chỗ đặt bàn:**
  - Màn dọc: tranh ngang rộng bằng bàn vuông và thấp hơn (đổi ở đợt 20, mục 17.16); tranh dọc cao hơn bàn vuông, chỉ lấy phần trống
    tên tranh để lại, luôn cách tên ít nhất 12 dp (trừ ca chật của mục 17.11) và không chạm hàng nút hay khay.
  - Màn ngang: tranh ngang được rộng hơn bàn vuông, lấy bớt cột tên nhưng cột không hẹp hơn mức tối thiểu
    đang có; tranh dọc cao bằng bàn vuông, cột tên rộng ra. Khay và ba nút không dời chỗ. *Đợt 20: mức tối thiểu của cột tên
    nay là 100 (trước 128); bàn không vuông dùng cùng bậc 96 và 62 với bàn vuông, và tranh dọc lấy hết chiều cao trống, không còn
    cao bằng bàn vuông (`8080860426` điểm 1 và 7; mục 17.16).*
- **Mảnh hình chữ nhật:** đợt 7 cho tai và lõm theo cạnh ngắn của ô; đợt 10 đổi theo căn(rộng × cao) của ô, đúng PLAY-1
  §2.5 (`vintageKnobUnit`, mục 14.3). Tai và lõm nằm giữa mỗi cạnh. Ô vuông thì hình mảnh giống hệt màn chơi hiện tại. Khay thu mảnh theo cạnh dài để mảnh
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
3. **Hình tai mảnh trên ô chữ nhật:** S3-08 §4 ghim kích thước tai theo cạnh ô và chỉ nói tới ô vuông. Đợt 7
   lấy cạnh ngắn cho cả bốn cạnh và hỏi Paul. Đợt 10: bản soát `7985895324` (R7-TAI-01) chỉ ra PLAY-1 §2.5 đã ghim
   `u = sqrt(rộng × cao ô)`; theo câu trả lời ghi nhận `7992793330`, tai theo đúng công thức đó (mục 14.3), nên chỗ lệch này
   không còn.
4. **Bàn ẩn tới khi ảnh nạp xong** (chỉ với tranh full). Chưa đo trên máy thật.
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

- **Mới: `vintage_rect_board_test.dart`, 30 phép thử** (do chính phiên viết code viết và khoá, không độc lập,
  cần code owner duyệt):

  | Ca | Kiểm gì |
  |---|---|
  | VRB-01 | Hình của bàn cho từng loại tranh; phần tranh được hiện; bố cục bàn vuông giống hệt trước trên 7 cỡ máy và lưới 3, 4, 6; bàn chữ nhật 6 tỉ lệ × 7 cỡ máy × 2 lưới không chạm tên, menu, ba nút, khay, không nhỏ hơn bàn vuông theo cạnh dài; tranh dọc nhường chỗ cho tên dài; màn hoàn thành giữ tỉ lệ; hình mảnh chữ nhật (tai theo cạnh ngắn, nằm giữa cạnh, ô vuông giống hệt hình cũ). *Đợt 10:* tai theo `u` = căn(rộng × cao). |
  | VRB-02 | Đo điểm ảnh trên A23 dọc, ngang và cỡ A23 thật: tranh ngang và dọc hiện đủ hai mép mà cắt vuông sẽ bỏ; tranh 3:1 cắt về 1,5 tại giữa, không kéo giãn; tranh `focal_crop` vẫn vuông; hình trong mảnh không bị kéo dọc. |
  | VRB-03 | Thả mảnh gần mép dài của ô chữ nhật vẫn vào đúng ô; chọn rồi chạm đặt đúng ô; chạm gần mép dài chọn đúng mảnh (ô rộng và ô cao); ô của lớp đọc màn hình là ô chữ nhật; viền ô đích chạy theo ô chữ nhật (đo điểm ảnh ở góc). |
  | VRB-04 | Màn hoàn thành của tranh full: cả bức, giữ tỉ lệ, đủ hai mép (đo điểm ảnh), dọc và ngang. |
  | VRB-05 | Bàn tranh full ẩn tới khi ảnh nạp xong rồi hiện đúng tỉ lệ; ảnh lỗi thì bàn vuông và hiện; tranh `focal_crop` hiện ngay. |
  | VRB-06 | Thứ tự màu của tranh full đo cả bức, của `focal_crop` đo phần vuông. |

- **Sửa `vintage_test_harness.dart`** (file của chính PR này): `testAsset` ghi `focal_crop`, thêm `fullAsset`,
  hai hàm `cellCentre` và `cellRect` dùng chiều rộng và chiều cao ô (ô vuông thì như cũ). Không test nào có
  từ trước PR này bị sửa; không test nào bị bỏ qua hay tắt.
- Các test mới gọi tên hàm mới nên không chạy được trên `bf77d15`.

### 11.4 Chưa kiểm được

- **Máy Android thật.** Chưa ai cầm bàn chữ nhật; bàn ẩn lúc mở tranh chưa đo thời gian trên máy.
- Chưa xem với 54 tranh thật trong game.
- Chưa build được APK bật công tắc ở đây, như các đợt trước.

## 12. Đợt 8 (23/12/2026): chạm vào khay đang trôi; số gợi ý đã dùng

Lời trong chat: "Sửa cả hai", trả lời câu hỏi có sửa cả hai lỗi bản soát `db26202` nêu không (issue #2,
comment `7983370755`, điểm 1 và 2). Lời chat, chưa phải câu §0.

### 12.1 Khay đang trôi: đã sửa

Quyết của Paul, phòng build ghi ở issue #2, comment `7977156314` (phương án 4a, truyền qua chat, chưa phải §0):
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
- **Sửa thêm, cùng chỗ:** cú vuốt trước đây chỉ dừng hẳn sau nhiều giây,
  khi đã chậm tới mức mắt không thấy. Suốt lúc đó khay trông như đứng yên mà vẫn "đang trôi", nên cú chạm vào mảnh chỉ làm khay dừng (lỗi
  có ở bản trước). Nay cú vuốt dừng khi chậm hơn 10 dp mỗi giây (khoảng một
  phần sáu điểm ảnh mỗi khung hình). Số nằm ở `VintageFeel.flingRestSpeed`.

### 12.2 Số gợi ý đã dùng (đợt 8 chưa làm; đợt 22 đã làm, mục 17.18)

Quyết của Paul, phòng build ghi ở issue #2, comment `7976731465` (chưa phải §0): mỗi ván đúng 3 gợi ý, Continue
không cấp thêm, `hints_used` lưu cùng ván, và chỉ **một** lần đổi schema, phối hợp với PR #196.

Em đã đọc PR #192 và PR #196 (chỉ đọc, không đẩy gì lên đó):

- PR #192 (nháp, nhánh `test/play1-geometry`, gộp vào `main`) thêm trường `hintsUsed` vào `InProgressSave`,
  hằng `kHintsPerGame = 3`, sửa các test khoá của bảng ván dở và schema (`test/data/app_database_test.dart`,
  `test/data/in_progress_dao_test.dart`), thêm `test/data/play1_hints_used_test.dart`.
- PR #196 (nháp, nhánh `feat/play-1`, gộp vào nhánh của #192) thêm cột `hints_used` (mặc định 0), nâng schema
  lên 3 với một bước nâng cấp chỉ thêm cột, và cho DAO đọc, ghi cột đó (giá trị ngoài 0..3 được kẹp lại).

Lúc đợt 8, trên `main` có test khoá `UNIT-DB-15 schemaVersion is 2`. Em ghi lúc đó: muốn lưu `hints_used` trong PR #205
theo cách của #196 thì phải đổi schema và sửa test khoá đó, là test có từ trước PR này; em không sửa test có từ trước. Đợt
22 lưu ở bảng `settings`, không đổi schema, không sửa test đó (mục 17.18).

Hai cách em đưa lúc đợt 8:

1. **Một PR nền nhỏ từ `main`** chỉ gồm phần lưu số gợi ý của #192 và #196 (trường, cột, nâng schema lên 3, DAO,
   các test đi kèm). Nếu Paul duyệt thì PR đó gộp trước; #196 và #205 cùng dựa vào đó. Sau đó em nối màn vintage: đọc số đã
   dùng khi Continue, ghi ở mỗi lần lưu.
2. **Chờ #192 và #196 vào `main`**, rồi em nối màn vintage. Không thêm PR, nhưng #205 chờ cả các phần còn dở của
   #196.

Ván lưu trước khi đổi: theo thiết kế của #196, cột mới mặc định 0, nên một ván đang dở từ trước đọc ra là chưa dùng
gợi ý nào và có lại 3 gợi ý một lần; từ đó số đã dùng được giữ.

Đi cùng việc này: bản soát hỏi Paul có sửa hai ca VGR-07 và FS100-06 cùng lúc không (câu hỏi 3). *Sửa đợt 14 (bản soát
`8009676665`, R9-DOC-02): bản trước ghi chỗ vướng là "Play again" có lại 3 gợi ý; chỗ vướng thật là hai ca đòi không có bản
lưu nào sau khi bấm Gợi ý.* Đợt 22
đọc lại: hai ca kiểm Restart và Play again cho ván mới có lại 3 gợi ý, và cũng đòi không có bản lưu ván nào sau gợi ý rồi
Restart hay Play again. Điều đó không ngược PLAY-1 §2.12, vì số gợi ý nằm ở bảng `settings`, không ở bản lưu ván, nên hai ca
giữ nguyên (mục 17.9 điểm 8, mục 17.10 dòng BT-02).

**Đã chọn (23/12, lời chat, chưa phải §0):** người dùng trả lời "Chờ PR 192 và 196", tức cách 2. Tài khoản dùng
chung nên tin nhắn không cho biết ai gõ. Vì vậy PR #205 không đổi schema, không sửa test khoá có từ trước và không
mở PR thêm. Đợt 22: quyết mới trong chat (26/12, ghi nhận
`8086893429`, chưa phải §0) thay lựa chọn này: lưu ngay trong #205, vẫn không đổi schema (mục 17.18).

### 12.3 Test

- **Mới: `vintage_tray_fling_test.dart`, 20 phép thử** (do chính phiên viết code viết và khoá, không độc lập,
  cần code owner duyệt): VTF-01 (khay ngang, ba cỡ máy: chạm mảnh dưới dải dưới, chạm dải trên, kéo từ mảnh dưới
  dải khi khay đang trôi đều chỉ dừng khay; khay đứng yên thì dải thắng), VTF-02 (khay dọc, hai cỡ máy: hai nút
  mũi tên khi khay đang trôi chỉ dừng khay; khi cú vuốt đã dừng thì nút bước như cũ), VTF-03 (cú vuốt dừng hẳn
  trong 4 giây, rồi chạm mảnh thì chọn được).
- Không test nào có từ trước PR này bị
  sửa; không test nào bị bỏ qua hay tắt.

### 12.4 Chưa kiểm được

- Máy thật: cảm giác dừng của cú vuốt (10 dp mỗi giây) chưa ai cầm trên A23.
- Số gợi ý đã dùng: lúc đợt 8 chưa làm, đã chọn chờ #192 và #196 (mục 12.2). Đợt 22 đã làm: số gợi ý đi theo ván dở (mục 17.18).

## 13. Đợt 9 (23/12/2026): thanh trên mới, nút lùi và Restart

*Đợt 10 thay bảng hai dòng của mục này bằng một hộp (mục 14.1); đợt 13 thay hộp đó bằng một nút menu 3 gạch (mục 17.1).
Mục 13 giữ lại để thấy đường đi.*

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

1. **PLAY-1 §2.20(A)** để Sound là action trên AppBar ở mọi bề mặt; ở đây Sound nằm trong Settings của hộp (đợt 9:
   Restart → Settings; từ đợt 13: nút menu → Settings).
   Cần Paul đăng §0 trên GitHub trước khi gộp (bên soát ghi ở `7985388092`). Erratum PLAY-1 §2.20 cho thanh trên phòng build
   đã thêm ở `fbabf61`, chờ soát và §0.
2. **MENU-1** ghi không có menu Pause/Restart/Quit trong ván (dòng F2 ở bảng mục 3). Bảng Restart của đợt 9 là một
   menu nhỏ trong ván; menu 3 gạch từ đợt 13 cũng vậy (mục 17.9 điểm 1).
3. **Bản vẽ chốt của James** có một nút menu (ngang góc trái, dọc góc phải). Đợt 9 và 10 là hai nút, vị trí và cỡ do em
   chọn theo bố cục sẵn có, chưa ai vẽ lại; từ đợt 13 lại một nút menu ở góc trên trái (mục 17.1). Từ 29/12/2026 màn dọc nút ở
   góc trên phải, màn ngang vẫn góc trên trái, đúng như bản vẽ (mục 18).
4. **"Settings" ở đợt 9 chỉ mở tờ Sound.** Trang Settings ở màn chính còn "Keep screen on", "Restore Purchases",
   "Support", "About". Đợt 11 thêm Theme và Keep screen on vào Settings trong ván (mục 15); "Restore Purchases",
   "Support", "About" vẫn không có trong ván. Paul quyết có cần thêm gì vào "Settings" trong ván. Lời chat ghi ở `8009163431`
   (chưa phải §0) chọn ba mục Sound, Theme và Keep screen on; ba mục kia chỉ ở menu chính (mục 15.1).
5. **Hỏi lại trước khi xoá ván.** Lời chọn "cách 1" không nhắc câu hỏi lại; đợt 9 giữ câu hỏi của menu cũ cho ván
   chưa xong để không mất ván vì chạm nhầm. Đợt 10 đổi (mục 14.1); từ đợt 13, "Restart" trong menu hỏi "Start this puzzle
   again?" (mục 17.1).
6. **Khối tên màn ngang thấp xuống 56** ở đợt 9 để chừa chỗ cho Restart dưới nút lùi; từ đợt 13 cột tên không còn chừa
   chỗ đó (mục 17.1).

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
- File test mới gọi nút lùi và Restart mà bản cũ `f905270` không có, nên không biên dịch được với bản cũ.

### 13.4 Chưa kiểm được

- Máy thật: hai nút và bảng chưa ai cầm trên A23; TalkBack chưa thử trên máy.
- Chữ lớn: bảng rộng cố định 210; chưa có test riêng cho bảng ở chữ lớn.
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

*Đợt 13 thay hộp này bằng menu 3 gạch bốn dòng "Back to Home", "Keep Playing", "Restart", "Settings"; "Restart" trong
menu hỏi lại "Start this puzzle again?" bằng hai dòng "Keep Playing" và "Restart" (người dùng giữ hai dòng đó, ghi nhận
`8064528592` câu 1), và menu không mở trên màn hoàn thành (mục 17.1). Phần dưới tả hộp của đợt 10.*

| Dọc, sáng | Dọc, tối |
|---|---|
| ![](VINTAGE-PLAY/hop-restart-doc-sang.jpg) | ![](VINTAGE-PLAY/hop-restart-doc-toi.jpg) |

| Ngang, sáng | Ngang, tối |
|---|---|
| ![](VINTAGE-PLAY/hop-restart-ngang-sang.jpg) | ![](VINTAGE-PLAY/hop-restart-ngang-toi.jpg) |

Ảnh chụp từ test ở cỡ A23 (384×729 và 784,7×359,8), tranh Niagara lưới 4×4; không phải ảnh máy thật.

- **Bấm Restart mở một hộp:** dòng "Start this puzzle again?", rồi "Keep playing", "Restart", "Settings", đúng thứ
  tự đó. Hộp chính là câu hỏi: "Restart" chơi lại ngay, không hỏi thêm lần nữa; "Keep playing" chỉ đóng hộp;
  "Settings" đóng hộp và mở tờ Sound như đợt 9. Shell không nối tờ Sound thì hộp không có "Settings".
- **Chạm nhầm Restart không mất gì:** chỉ mở hộp. Hộp mở thì đồng hồ dừng. Chạm ra ngoài, chạm lại Restart hay bấm
  nút lùi của máy đều đóng hộp.
- **Ván đã xong (100%):** em chọn dùng cùng hộp đó; "Restart" bắt đầu ván mới như nút "Play again" trong khung
  truyện. Một hộp cho mọi lúc dễ nhớ hơn, và ván đã xong đã được ghi là đã giải nên không mất gì.
- **Màu:** hộp lấy màu thẻ của giao diện, nên sáng khi chơi sáng và tối khi chơi tối; chữ và đường kẻ theo bàn
  chơi. Kiểu vẽ là của PR này, không chép giao diện album của PR #208.
- **Chỗ đặt:** màn dọc, hộp treo dưới Restart, canh phải theo nút. Màn ngang, hộp đứng bên phải hai nút, từ mép trên. Hộp rộng 210, luôn nằm trong vùng an toàn (test trên 10 cỡ
  máy, sáng và tối).
- **Trình đọc màn hình:** hộp được đọc bằng câu hỏi, rồi ba nút; dòng câu hỏi không bị đọc hai lần.

Mục 13.2 mục 5 (hỏi lại trước khi xoá ván) nay là: hộp chính là câu hỏi, nên "Restart" trong hộp xoá ván ngay. Mục
13.2 mục 1 (cần §0 cho thanh trên) vẫn nguyên; erratum PLAY-1 §2.20 phòng build đã thêm ở `fbabf61`, chờ soát và §0.

*Ghi sau (24/12/2026, lời chat, chưa phải §0):* issue #2 có hai ghi chú cũ hơn (`7993440410`, `7993753787`) nói hộp
hai dòng, không hỏi lại. Khi được hỏi giữ kiểu nào, người dùng trả lời "Ba dòng, có hỏi lại". Hộp giữ như mục này
tả: câu hỏi, rồi Keep playing, Restart, Settings.

### 14.2 Sửa theo bản soát `7985895324`

| Điểm | Đã làm |
|---|---|
| R7-TEST-03 | Ca VRB-01 "bàn vuông giống hệt trước" so một lời gọi với chính nó. Nay so với số in ra từ code bố cục trước đợt 7 (`bf77d15`) trên 7 cỡ máy × lưới 3, 4, 6: bàn, khung, màn hoàn thành, khung truyện, khay, tên, Preview, huy hiệu, Hint. Riêng khối tên màn ngang chỉ so mép trái, bề rộng và đáy, vì đợt 9 dời đỉnh của nó có chủ ý. |
| R7-TEST-04 | VPN-01 đến 04 lặng lẽ chạy trên bàn 4:3. Hàm tạo tranh thử nay giữ `jigsaw_framing` và tiêu điểm của tranh gốc, và mỗi ca kiểm là bàn vuông. Thêm VPN-05: tên dài trên bàn rộng của tranh full. |
| R7-TEST-05 | Thêm nhóm VRB-07 trên bàn chữ nhật, sáng và tối: Preview phủ cả bàn với cả bức tranh; Hint sáng ô nhà theo ô chữ nhật; kéo mảnh từ bàn sang ô trống, thả lên mảnh khác thì đổi chỗ; hình tranh liền qua tai sang ô bên, chỗ lõm cho thấy ô trống. Thêm một test hình học trên ô 1,5:1 cả hai chiều: tai nằm gọn trong cạnh, hai mảnh kề khớp đúng từng điểm, hai lõm đối nhau không chạm nhau. 31 ca P0 vẫn chạy trên bàn vuông như cũ. |
| R7-CONTENT-06 | Không có cổng nào giữ thứ tự gộp. Em không thêm cổng: cổng nằm trong `tool/`, ngoài phạm vi PR này. Em ghi rõ 7 tranh full dài hơn 1,50 ở head của đợt 10, đọc kích thước từ tệp `play.webp`, ngoài test: `a1p2` (2,07), `a1p23` (1,58), `landmarks_1_08` (2,42), `landmarks_1_23` (1,57), `landmarks_1_24` (2,15), `landscapes_1_08` (1,82), `space_1_02` (1,66, tranh dọc). Công tắc vẫn tắt. Trần 1,50 với tranh dài để sau (gợi ý 5). Thứ tự gộp với các PR cắt tranh là việc của Paul. |
| R7-DOC-07 | Dòng C1, C2 ở mục 3 đã sửa theo đợt 6 và 7. Mục 11.2 thêm PLAY-1 §2.2, §2.5 và §2.9 (CROP-1 §2.6). |
| R6-NAME-08 | Lúc đợt 10, mục 10.2 viết lại: bàn vuông không nhỏ đi; bàn cao của tranh dọc thì thấp đi khi tên dài, và tranh ở màn hoàn thành nhỏ đi khi tên dài. Hành vi lúc đó chưa đổi. Nhận như vậy hay giới hạn số dòng tên là câu cho Paul, không nằm trong bảy gợi ý. *Sau đó: tranh ghép xong trên điện thoại không còn nhỏ đi (đợt 12); trên máy gập và tablet hẹp cầm dọc vẫn nhỏ đi, ở vài tranh (mục 10.2, mục 14.4 điểm 6).* |
| R6-PERF-09 | Tên tranh không còn được đo lại mỗi khung hình. Kết quả đo được giữ theo chữ, cỡ chữ, bề rộng và cỡ chữ máy (file mới `vintage_text_measure.dart`, giữ tối đa 96 kết quả (đợt 12 nâng lên 512, mục 16.1), xoá hết khi phông chữ đổi). VPN-06: vuốt khay không đo lại lần nào; cả màn hoàn thành đo lại nhiều nhất 8 lần khi chỗ cho tên đổi, không phải mỗi khung hình. |

**Đã sửa từ trước (trong danh sách "Chưa sửa" của bản soát):** thanh trên theo quyết trong chat (đợt 9, `13787f6`);
dải mũi tên khi khay đang trôi sau cú vuốt (đợt 8, `f905270`).

**Hai điểm mức vừa cần Paul quyết, nay làm theo gợi ý:** R7-TAI-01 (tai mảnh) và R7-CHO-02 (chờ ảnh), mục 14.3.

### 14.3 Bảy gợi ý (ghi nhận `7992793330`)

1. **Tai mảnh:** theo PLAY-1 §2.5, `u = sqrt(rộng × cao ô)`; ô vuông thì như cũ. Ở ô dài nhất (1,5:1) tai sâu 0,245
   cạnh ngắn và đầu tai rộng 0,39 cạnh ngắn: tai cách góc hơn 20% cạnh, hai mảnh kề khớp đúng, hai lõm đối nhau còn
   cách nhau khoảng nửa ô. Trong khay mảnh vẫn vừa ô khay (tai sâu 0,16 thân, lề 0,25 thân). Hình tranh trong tai
   và hình mảnh lấy cùng một hàm. Mục 11.2 mục 3 (tai theo cạnh ngắn) không còn.
2. **Số gợi ý đã dùng:** lúc đợt 10 không đổi; chờ PR #192 và #196 lên main. Hai test khoá không đụng. *Đợt 22: đã lưu
   số gợi ý ở bảng `settings`, đi theo ván dở (mục 17.18).*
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

1. **Hộp Restart** (lời chat) thay bảng hai dòng của đợt 9; từ đợt 13 là menu 3 gạch (mục 17.1). Vẫn cần §0 cho thanh
   trên; erratum PLAY-1 §2.20 phòng build đã thêm ở `fbabf61`, chờ soát và §0.
2. **Cùng hộp ở 100%** (em chọn lúc đợt 10). Từ đợt 13 menu không mở trên màn hoàn thành, nên điểm này không còn (mục 17.1).
3. **Bấm mũi tên liên tục** (gợi ý 3) đảo lại lựa chọn đợt 3 của James.
4. **Chỗ Skip vừa nằm chặn chạm 300 ms** (em thêm cho gợi ý 7).
5. **Ảnh không tới mà cũng không lỗi:** không có giới hạn thời gian.
6. **Tên dài làm bàn của tranh dọc thấp đi; tranh ghép xong thì trên điện thoại không còn nhỏ đi (đợt 12), trên máy gập
   và tablet hẹp cầm dọc vẫn nhỏ đi ở vài tranh** (R6-NAME-08; số ở mục 10.2). Chưa đổi; nhận như vậy hay giới hạn số dòng tên
   là việc Paul quyết.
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

### 14.6 Chưa kiểm được

- Máy thật: hộp, Skip và khay chưa ai cầm trên A23; TalkBack chưa thử trên máy.
- Chờ ảnh: chưa đo trên máy thật ảnh nạp lâu bao nhiêu.
- Chữ lớn: hộp rộng cố định 210; chưa có test riêng cho hộp ở chữ lớn.
  *Đợt 11:* phần Settings có test ở chữ 1,35 và 2 (VST-07): hộp nằm trong màn hình, cuộn khi cần, tới được "Done".
- Tai mảnh mới: mới kiểm bằng hình học và điểm ảnh trong test, chưa nhìn trên máy với tranh thật.

## 15. Đợt 11 (24/12/2026): Settings trong hộp Restart; Skip không chờ; tên luôn hiện đủ; sửa theo bản soát `8008560532`

Nguồn: lời chat "Dựng cả ba mục" (24/12/2026), sau khi chọn Sound, Theme và Keep screen on
cho Settings trong ván; issue #2 comment `8009163431` ghi cách làm: dùng chung hai cài đặt `theme_mode` và
`keep_screen_on` với menu chính, và có test cho thấy đổi chúng không đổi ván, mảnh hay đồng hồ. Ba câu trả lời 1, 2, 3
cho bản soát `8008560532` được ghi ở comment `8008869064`; comment `8009455554` ghi cỡ 17 là sp (trong app, cỡ chữ
nhân theo cỡ chữ của máy, đúng như sp). Tất cả là lời chat, chưa phải §0.

### 15.1 Settings trong hộp Restart

*Đợt 13 thay hộp Restart bằng menu 3 gạch: "Settings" là một dòng của menu, "Restart" hỏi lại bằng hai dòng (mục 14.1,
mục 17.1). Phần dưới tả đợt 11; phần Settings không đổi.*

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
- Code: hộp ở `vintage_play_screen.dart` (`_menuLayer`, `_settingsRows`, `_ThemeChoice`,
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

*Đợt 12 đổi mục này: bàn không còn dừng ở 10% (mục 16). Các ca dưới đây là của đợt 11; bảng đã bỏ ở đợt 26.*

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
- Tên được đo đúng kiểu chữ lúc vẽ. Trước đợt này tên ở màn ngang được đo thiếu khoảng cách chữ của theme; nay đã khớp.

**Các ca cần hơn 10% (dừng và trình lại):** lúc đợt 11, bàn giữ ở 90%; ở màn ngang tên nhỏ dần dưới 17, tới 12, vẫn thiếu
thì cắt ở cuối; ở màn dọc tên giữ 17 và bị cắt ở cuối. Đợt 12 cho bàn nhường quá 10%, tới sàn 40% (mục 16.1). Ba hướng
đợt 11 đưa để Paul và James chọn: cho bàn nhường hơn 10% trên máy nhỏ; cho tên nhỏ hơn 17 ở các ca này (màn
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
| ERRATUM-05 erratum PLAY-1 §2.6, §2.12, §2.20 và MENU-1 | Phòng build viết (câu trả lời 4); lúc đợt 11 không ở PR này. *Sau đó phòng build thêm erratum vào nhánh này ở `fbabf61` và các commit sau (dòng 6), chờ soát và §0.* |
| R10-SETTING-10 "Setting" ở menu chính | Phòng build mở PR riêng (câu trả lời 5); PR này không chạm menu. |
| (C) "Play again" ở khung truyện | Giữ (câu trả lời 3). |
| R9-DOC-03 mục 10.5 tả menu cũ | Đã ghi chú (mục 10.5). |
| R9-ANH-04 ảnh vẽ Niagara trên bàn vuông | Ảnh đợt 11 vẽ Niagara đúng hình trong game; ảnh đợt 9 và 10 giữ nguyên, chỉ để xem hộp. |
| R9-TEN-05 tên ngang bị cắt ở chữ lớn | Đã làm theo mục 15.3; các ca cần hơn 10% làm ở đợt 12 (mục 16.1). |
| B-HINT-01, B-SCHEMA-03 (lưu số gợi ý) | Lúc đợt 11 chờ #192 và #196 (đã chọn trong chat). Đợt 22 đã làm: số gợi ý đi theo ván dở (mục 17.18). |
| R7-TRAN-150 trần 1,50 với tranh dọc | Để sau (đã chọn trong chat). |
| BT-02, BT-04, BT-05, BT-06, BT-09, BT-11, BT-12, R9-DOC-02, DLT-03, DLT-06, MOTION-PIN-07, DND-05-08; một phần: C-TEST-06, BT-07, BT-08 | Chưa sửa ở đợt 11. Mục 17.10 ghi trạng thái từng mục ở đợt 14 và các lần sửa sau đó (BT-12 và DND-05-08 đã sửa ở đợt 15; lưu số gợi ý đã làm ở đợt 22). MOTION-PIN-07 và các số chuyển động chờ Paul thử trên A23. *Đính chính đợt 14: bản trước ghi "không tìm thấy chữ đầy đủ trên GitHub"; chữ đầy đủ có ở comment `8009676665`. Từng mục ở mục 17.10.* |

### 15.5 Chỗ lệch cho Paul

1. **Theme và Keep screen on có ở hai nơi** (menu chính và hộp trong ván). MENU-1 §0.2 Q2 của Paul chọn "một cài đặt
   một nơi" cho Music và Sound Effects; đợt này theo lời chat cho hai cài đặt kia có thêm chỗ trong ván. Sound vẫn chỉ
   mở tờ Sound như MENU-1 §2.4 và §2.5.
2. **Chữ trên ba lựa chọn Theme** rút gọn "Light", "Dark", "Default" vì hộp hẹp (em chọn); trình đọc màn hình đọc đủ
   như menu chính.
3. **Bàn nhỏ lại cho tên:** đợt 11 tối đa 10% (lời chat), các ca cần hơn 10% ở mục 15.3; đợt 12 cho bàn nhường quá
   10%, tới sàn 40% (mục 16.1; sàn ghi nhận ở `8050884949` mục 2, chưa phải §0).
4. **Skip không chờ** (lời chat); nhịp 0,9 giây chỉ còn cho mũi tên "còn nữa" và việc kéo tới cuối (em chọn).
5. Vẫn nguyên từ mục 14.4: §0 cho thanh trên (erratum PLAY-1 §2.20 phòng build đã thêm ở `fbabf61`, chờ soát và §0); bấm mũi tên lần hai lúc khay còn chạy chỉ dừng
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
- Sau khi gộp main `4e3f9fc`, đầu `harness/tests.lock` tính lại trên 188 dòng.

### 15.7 Chưa kiểm được

- Máy thật: phần Settings, Skip và tên dài chưa ai cầm trên A23; TalkBack chưa thử trên máy.
- Đổi Theme giữa ván mới chạy trong test; chưa nhìn trên máy lúc cả app đổi màu sau hộp.
- Bảng số của mục 15.3 đã bỏ ở đợt 26 (mục 17.22); các ca còn lại ở đó chưa chạy trên máy thật.

## 16. Đợt 12 (24/12/2026): tên dài, chữ máy to, màn hoàn thành; sửa theo bản soát `8012635615`

Nguồn, đều là lời chat, chưa phải §0:

- 24/12/2026, trả lời câu hỏi tên dài của mục 15.3 (cùng câu Hokusai của PR #208): "Ok cho nhỏ hơn 10% đi".
- "Nếu v thì cho cỡ chữ nhỏ đi nhé" (khi máy để chữ to).
- Kèm ảnh bản nháp của PR #208: "Màn hoàn thành tranh tên chủ đề dài thì ở chỗ storie cho tên chủ đề nhỏ đi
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
  cần cho cỡ nhỏ nhất. Trước đây tên ở cỡ 21 lấy chỗ đó trước, ba tranh dọc mất 10,9% chiều cao bàn ở chữ thường (theo bản soát `8012635615`).
  *Đợt 14 (PR205B-10): phần này chỉ sửa bàn cao; bàn ngang (47 trên 54 tranh `full`) vẫn tính chỗ cho tên theo bàn vuông
  tới đợt 14 (mục 17.10).*
- **Màn hoàn thành, mọi tranh:** tên tranh, tên chủ đề và số mảnh ở trên không còn hiện khi tranh xong, ở màn dọc (màn
  ngang vốn đã không có). Tên chỉ hiện trong khung truyện. Màn dọc, đợt 12: tranh lên sát dưới hàng nút (cách 6 dp), to tới
  cỡ bàn lúc chơi, khung truyện nhận phần còn lại; không nút nào đè lên tranh. Từ đợt 13 không còn hàng nút ở trên: tranh lên
  sát dưới thanh trạng thái (mục 17.1). Trên điện thoại, tên dài không còn làm tranh ghép xong nhỏ đi; trên máy gập và
  tablet hẹp cầm dọc thì vẫn nhỏ đi ở vài tranh, vì từ đợt 20 tranh ghép xong lấy cỡ khung giấy lúc chơi (mục 10.2).
- **Tên trong khung truyện, đợt 12:** tên vừa hai dòng thì như cũ (21, nhỏ dần tới 17 để giữ hai dòng). Tên cần hơn hai
  dòng ở 17 là tên dài: cỡ 15 (nhỏ hơn 17 là 12%), bao nhiêu dòng cũng được, luôn đủ chữ, không dấu "…" (`longTitleSize`).
  Đợt 13 bỏ cỡ 15: tên trong khung truyện nhỏ nhất 18 (mục 17.1); từ đợt 15, chỉ khi một chữ sẽ gãy thì tên nhỏ hơn 18,
  không nhỏ hơn chữ truyện vẽ ra (16 ở điện thoại và tablet nhỏ cầm ngang, chữ máy 1; ở 568 × 320 chữ máy 1, VLN-20 giữ số tên dưới 18 không quá 15; `8055136060` câu 1; mục 17.11 dòng 03). Ở màn chơi, khi chữ máy to, cỡ chữ của tên cũng xuống dưới
  17 sp (17 chia cho cỡ chữ máy, 12,6 sp ở 1,35), như dòng "Chữ máy to, màn chơi" ở trên (bản soát `8049280784`, PR205B-11).
- **Khung truyện (PR205-01):** phần chân (thời gian và ba nút) được xếp trước, rồi phần đầu, rồi truyện; ba nút luôn đủ
  trong khung, kể cả chữ máy to. Phần đầu cuộn được khi cao hơn chỗ của nó. *Đợt 13: phần đầu nay là đoạn đầu của chữ
  cuộn, không còn chỗ riêng (mục 17).*
- **Skip sớm (PR205-04):** bấm Skip trong 0,9 giây đầu sau mảnh cuối không còn để mũi tên nhún chạy tiếp.
- **Bộ nhớ đo chữ (PR205-09):** 96 lên 512 kết quả.
- **Tài liệu (PR205-10):** sửa các dòng nói ngược code ở mục 2 (thanh trên, viền ô đích, số file), mục 4 điểm 12, mục 12 (cú bấm
  mũi tên trong 260 ms).
- **Nhánh (PR205-08):** đã gộp main `cc8e1853` và head `0ece2c0a` của phòng build; không cần force push.
- Code: `vintage_layout.dart`, `vintage_play_screen.dart`, `vintage_story_panel.dart`, `vintage_text_measure.dart`.

### 16.2 Ảnh

*Bảng số của mục này đã bỏ ở đợt 26 (mục 17.22).*

- Ảnh `VINTAGE-PLAY/ten-dai-dot-12.jpg` (màn chơi, dọc và ngang, sáng và tối, chữ thường và chữ máy 1,35) và
  `VINTAGE-PLAY/man-hoan-thanh-dot-12.jpg` (màn hoàn thành dọc với tên dài nhất, trước và sau). Chữ "LANDMARKS" trên
  ảnh là tên chủ đề do test đặt sẵn.

### 16.3 Chỗ lệch cho Paul

1. **Sàn 40%** là em chọn. *Đợt 15: người dùng xác nhận trong chat điều phối (`8050884949` mục 2).*
2. **Tên ở màn chơi không lớn theo chữ máy khi tên dài** (lời "Nếu v thì cho cỡ chữ nhỏ đi nhé"): lệch luật chữ phóng
   theo cỡ chữ máy. Tên ngắn còn chỗ vẫn lớn theo chữ máy; khung truyện vẫn phóng như cũ.
3. **Không còn khối tên ở trên màn hoàn thành:** theo lời chat 24/12/2026; Paul chưa ghi nhận. Cỡ 15 cho tên dài trong
  khung truyện của đợt 12 đã bỏ ở đợt 13 (tên trong khung truyện nhỏ nhất 18, mục 17). Từ đợt 15, chỉ khi một chữ sẽ gãy thì
  tên nhỏ hơn 18, không nhỏ hơn chữ truyện vẽ ra (16 ở điện thoại và tablet nhỏ cầm ngang, chữ máy 1; ở 568 × 320 chữ máy 1, VLN-20 giữ số tên dưới 18 không quá 15; `8055136060` câu 1; mục 17.11 dòng 03), nên chỗ lệch "dưới 17" ở
  khung truyện chỉ còn ở ca đó. Mốc 8009455554 mục 3 (tối thiểu 17) vẫn giữ ở màn chơi.
4. **Ca còn lại:** lúc đợt 12, 568 × 320 (tên dưới 17 hoặc bị cắt) ở màn chơi. Đã hết ở đợt 13: cột tên màn ngang hiện đủ
   cả 125 tên từ 17 ở 568 × 320, và VLN-03 đòi ca đó không có tên bị cắt hay dưới 17 (mục 17.8).
5. **Ô nhỏ trên máy nhỏ:** 640 × 360 với chữ máy 1,35 bàn nhường, ô 16 mảnh có thể dưới 48 dp.
6. **Restart ở màn hoàn thành (PR205-02):** lúc đợt 12 chờ người dùng chọn bản nháp nút menu. Đóng ở đợt 13: màn hoàn
   thành không còn nút nào ở trên (mục 17).

### 16.4 Bản soát `8012635615`

- **Đã sửa:** 01 (ba nút), 03 (bàn theo hình tranh; *bàn ngang chỉ sửa ở đợt 14*), 04 (Skip sớm), 05 (người dùng trả lời: không dừng ở 10%), 08
  (gộp main), 09 (bộ nhớ đo chữ), 10 (dòng tài liệu).
- **Chưa (lúc đợt 12):** 02 (chờ chọn bản nháp menu; đóng ở đợt 13, mục 17.4), 06 (mục cũ của `8009676665`, BT-12 và DND-05-08 còn trong code; đã sửa ở đợt 15, mục 17.11), 07 (erratum
  PLAY-1 và MENU-1 là việc của phòng build).

### 16.5 Test

- **Sửa ca của chính PR này:** VPN-01..04 (tranh hoàn thành nằm dưới hàng nút, không dưới tên), VLS-01 và VRB-01 (số của
  tranh hoàn thành màn dọc), VLN-01, VLN-04, VLN-05 (tên dài trong khung truyện ở 15), VLN-02, VLN-03 (sàn 40%, chữ máy
  1,35 hiện ra 17).
- **Thêm:** VLN-04 (phần đầu khung truyện), VLN-05 (ba nút đủ trong khung, 8 màn), VLN-06 (54 tranh `full` theo hình
  của chúng), VLN-07 (tên dài đo một lần), VLN-08 (màn hoàn thành không còn tên ngoài khung, tranh không bị nút đè),
  FS100-01 thêm ca Skip sớm.
- Do chính phiên viết code viết và khoá: không độc lập, cần code owner duyệt.

### 16.6 Chưa kiểm được

- Máy thật: chưa ai thử trên A23 bàn nhỏ ở chữ máy to, và màn hoàn thành mới.
- Màn dọc: lúc đợt 12, tranh ngang của nhóm cắt vuông (như Fuji) vẫn nằm trong ô vuông ở màn hoàn thành, nên còn khoảng
  trống dưới tranh. Đợt 13 đã làm: khung tranh ở màn hoàn thành theo hình cả bức tranh (mục 17.1).

## 17. Đợt 13 (24/12/2026): một nút menu; màn hoàn thành không còn nút trên; tên trong khung truyện từ 18

Nguồn, đều là lời chat, chưa phải §0; các lời này chưa có ghi nhận trên issue #2, trừ chỗ có dẫn số:

- 24/12/2026, bản nháp nút menu ("Chỉ bỏ mũi tên quay lại và nút restart thay bằng nút 3 gạch hoặc 3 chấm /
  Gồm : / Back to Home / Keep Playing / Restart / Settings / - settings bên trong vẫn như cũ").
- "Cỡ 17 3 gạch, mấy bức tranh vuông k làm to thêm được hả, vì khi bỏ tên chủ đề và 2 icon đi thì khoảng trống
  rất nhiều". Đọc là: tên ở màn chơi giữ tối thiểu 17; chọn 3 gạch; màn hoàn thành bỏ cả hai nút trên, tranh to ra.
- "Em chỉnh sửa đầy đủ bản hoàn thành chona xem để chốt đăng 1 lần sửa một lần".
- Khi xem cỡ 15: "Tên chủ đề mà nhỏ hơn chữ đọc truyện nhìn có mất cân đôi k". Đề xuất gửi lại người dùng: từ 21
  nhỏ dần tới 18, không bao giờ nhỏ hơn chữ truyện.
- "Ok nhé, logo icon 100% chỉnh vị trí lại cho đẹp , bên cạnh hở nhiều trong khi cạnh top chạm nhau". "Ok nhé"
  nhận cỡ 18; nửa sau nói về huy hiệu 16/16 ở góc khung truyện (trên hở 4,5, phải hở 10,5).
- Khi xem phần đọc 64 ở màn ngang và ảnh cách cho tên cuộn: "Cho cuộn theo truyện".
- Khi xem bản màn ngang: "Nếu cuộn tên chủ đề thì là cuộn lên hết luôn cả ngang dọc" và "Cả tên ngắn tên dài
  luôn cho gọn".
- "Em test thử giao diện màn hình tablet xem". Sau đó, trả lời câu hỏi về hai đề xuất cho máy tính bảng lớn cầm
  dọc (chữ truyện 17 lên 21; khung truyện 52% xuống 40% chiều cao): "Làm cả hai".
- Trả lời câu hỏi cỡ chữ truyện ở màn hoàn thành khi máy tính bảng cầm ngang: "21 cho tablet lớn".

### 17.1 Đã đổi

- **Màn chơi, một nút menu:** nút tròn 3 gạch ở góc trên trái, chỗ nút lùi cũ (*từ 29/12/2026 màn dọc ở góc trên phải, mục 18*),
  biểu tượng to hơn một chút (ngang 26, dọc 24). Bấm mở hộp dưới nút (màn ngang: cạnh nút): "Back to Home" (rời màn, ván được lưu), "Keep Playing" (chỉ đóng hộp),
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
  thoại giữ như trên. Đợt 21: cầm dọc, khi tranh còn to thêm được, khung truyện giữ không quá 52% (40% ở máy tính bảng lớn) và
  phần dư cho tranh, nên tranh có thể to hơn khung giấy lúc chơi; cầm ngang tranh tới cỡ lớn hơn giữa khung giấy lúc chơi và
  nửa chia đều (mục 17.17, F-2 và điểm 2).*
- **Cảnh mở tranh:** từ ô vuông lúc chơi, tranh dời tới chỗ mới trước, vẫn vuông (0 đến 500 ms), rồi mới mở ra thành cả
  bức (khoảng 550 đến 1150 ms), không giật (`_matOnTheWay`; `matOnScreen` của painter cho biết khung đang ở đâu). Vì vậy
  tranh co lại rồi mới nở ra. Dòng này trước đây ghi sai là "cùng lúc". Paul cần xem chuyển
  động này (mục 17.3).
- **Tên trong khung truyện:** 21, nhỏ dần tới 18 để giữ hai dòng; tên cần hơn hai dòng ở 18 thì giữ 18, xuống hàng, đủ chữ
  (`leastTitleSize`). Không bao giờ vẽ nhỏ hơn chữ truyện (17 màn dọc, 16 màn ngang): khi chữ máy lớn hơn trần 1,35 của phần
  đầu, tên lớn theo chữ truyện. Cỡ 15 của đợt 12 bỏ. *Đợt 15: tên theo chữ máy tới cùng như truyện; chỉ khi một chữ sẽ gãy thì tên nhỏ hơn 18, không nhỏ hơn chữ truyện vẽ ra (16 ở điện thoại và tablet nhỏ cầm ngang, chữ máy 1; ở 568 × 320 chữ máy 1, VLN-20 giữ số tên dưới 18 không quá 15; mục 17.11 dòng 03, VLN-19; giữ ở `8055136060` câu 1).*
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
- **Máy tính bảng lớn cầm dọc:** chữ truyện to theo bề rộng khung, 17 lên tới 21, cho mỗi dòng gần 75 chữ cái (mức đặt trong `storySizeFor`: một dòng 36 em; số chữ thật mỗi dòng chưa chạy trên máy). Tên trong khung giữ tỉ lệ của điện thoại (21 và 18 trên chữ truyện 17): 26 cho
  tên ngắn, 22 cho tên dài, trên chữ truyện 21. Ở màn hoàn thành, khung truyện giữ 40% chiều cao thay 52%, tranh lấy phần
  còn lại. 600 × 960 và điện thoại giữ cỡ chữ cũ; màn ngang xem mục dưới; máy nào là máy tính bảng lớn: mục 17.8.
  *Đợt 20: khung truyện 40% này không còn: ở máy gập và tablet cầm dọc (cạnh ngắn từ 600, kể cả 600 × 960) khung truyện là
  phần tranh để lại, sàn 300 (`8081170422` B; mục 17.16). Đợt 21: 52% và 40% còn là mức khung truyện được giữ khi tranh còn to
  thêm (mục 17.17 F-2).*
- **Máy tính bảng lớn cầm ngang:** chữ truyện 21 thay 16, tên 26 (ngắn) và 22 (dài), như khi cầm dọc. Luật "máy tính bảng
  lớn" (`VintageLayout.largeTablet`) đổi ở mục 17.8 cho khỏi bắt nhầm điện thoại gập mở ra; 600 × 960 vẫn không phải
  (cạnh ngắn dưới 700). Trên máy tính bảng lớn cầm ngang
  khung truyện chạy hết chiều cao an toàn (từ mép trên tới mép dưới vùng an toàn, không còn chừa trên dưới); bề rộng
  khung, chỗ và cỡ tranh giữ như cũ. Máy tính bảng nhỏ và điện thoại cầm ngang giữ chữ 16, tên 21 và 18, khung giữa màn.
  *Đợt 20: tranh nay to bằng khung giấy lúc chơi, khung truyện rộng ít nhất 360 và truyện dài thì cuộn (`8080860426` điểm 8;
  mục 17.16). Đợt 21: tranh tới cỡ lớn hơn giữa khung giấy lúc chơi và nửa chia đều, khung truyện vẫn giữ 360 (mục 17.17).*
- Code: `vintage_layout.dart`, `vintage_play_screen.dart`, `vintage_board_painter.dart`, `vintage_story_panel.dart`,
  `vintage_icons.dart`.

### 17.2 Số tính bằng hàm bố cục

- Tên dài nhất trong khung truyện: cỡ 15 → cỡ 18.
- Phần đọc là cả khung truyện trừ chân nút, vì phần đầu cuộn cùng truyện. Lúc mở, truyện bắt đầu ngay dưới phần đầu.
- Chữ máy 1,35 và máy nhỏ (384 × 729 dọc, 640 × 360 ngang): ba nút luôn nằm đủ trong khung.
- Máy tính bảng (có thanh trạng thái 24 và thanh điều hướng 48): 600 × 960, 960 × 600, 800 × 1280, 1280 × 800,
  chữ máy 1 và 1,35: không có gì chồng nhau, cắt chữ hay ra ngoài màn. Tên dài nhất với truyện dài nhất (Pheasant and
  Snake), chữ máy 1,35, sau Skip: ba nút đủ, thấy "Time played".
- Máy tính bảng cầm ngang, màn hoàn thành: chữ truyện 16 → 21.
  *Đợt 20: 1280 × 800 có thanh nay tranh 728, khung truyện 451 × 728; không thanh, tranh 782, khung 397 × 782 (tranh vuông;
  tính bằng hàm bố cục, chưa chạy trên máy).*
  Số truyện phải cuộn sau Skip ở chữ máy 1, theo dáng bàn của từng tranh (tính bằng hàm bố cục, chữ theo phông của game;
  chưa chạy trên máy; không test nào tính các số này): 1280 × 800 có thanh 73 trên 125, không thanh 90; 1024 × 768 có thanh
  cả 125; 1366 × 1024 có thanh không truyện nào. Truyện phải cuộn thì sau Skip truyện tới cuối, "Time played" và ba nút
  ở chân khung (VTS-01 kiểm trên bàn vuông). Ở chữ máy 1,35 truyện cuộn, ba nút luôn ở chân khung. 960 × 600 (có và không
  có thanh) và điện thoại ngang giữ chữ truyện 16 và tên 21 (VTS-02).
- Chữ máy 2,0: chữ truyện 34 (dọc) và 32 (ngang); tên vẽ ra bằng đúng cỡ đó. *Đợt 15: tên nay theo chữ máy tới cùng,
  tên ngắn vẽ ra 42 (mục 17.11).*
- Ảnh: `VINTAGE-PLAY/menu-dot-13.jpg` (màn chơi, menu đóng và mở, dọc và ngang, sáng và tối; câu hỏi Restart với
  "Keep Playing" đúng chỗ cũ), `VINTAGE-PLAY/hoan-thanh-dot-13.jpg` (tranh vuông, trước và sau),
  `VINTAGE-PLAY/ten-dai-dot-13.jpg` (tên dài nhất: cỡ 15 của bản cũ, phần đầu đứng yên, cạnh cỡ 18 của bản này lúc mở và
  sau Skip), `VINTAGE-PLAY/huy-hieu-dot-13.jpg` (ảnh cận huy hiệu ở góc khung lúc truyện mới mở,
  bản cũ và bản này), `VINTAGE-PLAY/cuon-doc-dot-13.jpg` và `VINTAGE-PLAY/cuon-ngang-dot-13.jpg` (phần đầu cuộn theo
  truyện, dọc và ngang, tên dài nhất và Niagara: lúc mở, đang cuộn, sau Skip, sáng và tối, cạnh bản trước). Tên chủ đề trên ảnh là chủ đề thật của từng tranh.

### 17.3 Chỗ lệch cho Paul

1. **Một nút menu ở màn chơi** thay nút lùi và Restart: lệch PLAY-1 §2.20 (erratum của phòng build thêm ở `fbabf61`, thay erratum nháp cũ `8009080238`, còn chờ soát và §0). Lời chat 24/12/2026
   (bản nháp, rồi "Cỡ 17 3 gạch"); Paul chưa ghi nhận. *Đợt 15: người dùng giữ menu 3 gạch (trả lời trong chat chính, 25/12,
   cho câu 1 của bản soát `8051838967`; ghi nhận ở issue #2 `8051988238` và `8052005632`).*
2. **Màn hoàn thành không có thanh trên:** cùng nguồn; Paul chưa ghi nhận.
3. **Tên trong khung truyện tối thiểu 18** và lớn theo chữ truyện khi chữ máy quá 1,35: theo câu "Tên chủ đề mà nhỏ hơn chữ đọc truyện…" và "Ok nhé" (24/12).
   Lúc đợt 13, chỗ lệch "tên dưới 17" của đợt 12 (mục 16.3 điểm 3) không còn. *Đợt 15: tên theo chữ máy tới cùng như truyện; chỉ khi một chữ sẽ gãy thì tên nhỏ hơn 18, không nhỏ hơn chữ truyện vẽ ra (16 ở điện thoại và tablet nhỏ cầm ngang, chữ máy 1; ở 568 × 320 chữ máy 1, VLN-20 giữ số tên dưới 18 không quá 15; mục 17.11 dòng 03, VLN-19; giữ ở `8055136060` câu 1); chỗ lệch "dưới 17" ở khung
   truyện chỉ còn ở ca đó (mục 16.3 điểm 3).*
4. **Phần đầu khung truyện cuộn theo truyện**, không đứng yên, màn dọc và màn ngang, mọi tên: theo câu "Cho cuộn theo
   truyện" và câu "cuộn lên hết luôn cả ngang dọc", "Cả tên ngắn tên dài luôn cho gọn". Huy hiệu cuộn cùng tên và bị cắt
   ở viền khung: cách cho huy hiệu là em chọn.
5. **Huy hiệu ở góc khung truyện** dời xuống 6 (hở trên bằng hở phải, 10,5): theo câu "logo icon 100% chỉnh vị trí lại cho đẹp" (đọc là hở mép trên bằng mép
   phải); số 12 là em chọn.
6. **Máy tính bảng lớn cầm dọc:** chữ truyện 21, khung truyện 40% chiều cao: theo câu "Làm cả hai". Cỡ tên 26 và
   22 là phòng Duet chọn cho khớp trang nháp PR #208, không phải lời anh. *Đợt 15: người dùng giữ chữ 21 và tên 26/22
   (trả lời trong chat chính, 25/12; ghi nhận `8052005632` mục 3, tỉ lệ ở `8052178511`, bảng cầm dọc ở `8052304288`).
   Đợt 16: khung truyện 40% chiều cao khi cầm dọc cũng được giữ (25/12, "Ok e", ghi nhận `8055136060` câu 2).
   Nói rõ hơn: chữ truyện khi cầm dọc lớn theo bề ngang khung ở mọi cửa sổ có cạnh
   ngắn từ 600, không riêng máy tính bảng lớn; khung 40% chỉ ở máy tính bảng lớn. Đợt 20 và 21: khung 40% không còn là chiều
   cao cố định; ở máy gập và tablet cầm dọc khung truyện là phần tranh để lại, sàn 300, và 40% còn là mức khung truyện được
   giữ khi tranh còn to thêm (mục 17.16, mục 17.17 F-2).*
7. **Máy tính bảng lớn cầm ngang:** chữ truyện 21: theo câu "21 cho tablet lớn". Tên 26 và 22, khung truyện chạy
   hết chiều cao an toàn và luật máy nào là máy tính bảng lớn (mục 17.8) là phòng Duet và em chọn, không phải lời anh.
   *Đợt 15: người dùng giữ như vậy (trả lời trong chat chính, 25/12; ghi nhận `8052005632`); mốc 700 và 1000 dp vẫn là
   phòng Duet chọn. Đợt 16: khung truyện cao hết màn khi cầm ngang được giữ (`8055136060` câu 2).*
8. **Menu trong ván trái cả MENU-1 §3** ("Menu Pause đầy đủ trong ván (Resume/Restart/Quit): không có ở bước này",
   dòng đầu của §3), ngoài PLAY-1 §2.20. Erratum của phòng build (thêm ở `fbabf61`; thay erratum nháp cũ `8009080238`) thêm
   ngoại lệ vintage cho dòng đó; còn chờ soát và §0. Thứ tự "Keep Playing" rồi "Restart" trong câu hỏi là
   em chọn (lời chat không nói); ở `5bc1fc4` "Keep playing" cũng đứng trước.
9. **Sàn bàn 40% ở màn chơi** (tên dài nhường tới 60% của bàn) và **tên dài ở màn chơi không lớn theo chữ máy** (thu tới
   cỡ hiện ra 17 rồi bàn mới nhường, lời "Nếu v thì cho cỡ chữ nhỏ đi nhé"): Paul chưa ghi nhận.
10. **Sau Skip trên điện thoại tên có thể đã cuộn khuất**, kéo lên là thấy lại: đúng lời
    "cuộn lên hết luôn", ghi ra để Paul biết.
11. **Tranh co lại rồi mới nở ra ở cảnh mở tranh** (mục 17.1): ảnh tĩnh không cho thấy; Paul cần xem trên máy.

### 17.4 Bản soát `8012635615`

- **Đóng thêm:** 02 (Restart ở màn hoàn thành: không còn nút trên; từ mục 17.8 menu cũng không mở được trên màn hoàn
  thành), 10 (các dòng tài liệu đã nêu, mục 17.8).
- **05:** người dùng đã trả lời trong chat (bàn được nhỏ hơn 10%), chưa phải §0.
- **Còn (lúc đợt 13):** 06 (mục cũ của `8009676665`; BT-12 và DND-05-08 đã sửa ở đợt 15, mục 17.11 dòng 06), 07 (erratum
  PLAY-1 và MENU-1 là việc của phòng build; đã thêm ở `fbabf61`, chờ soát và §0). Từng mục cũ của `8009676665`: mục 17.10.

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
  Hyperlegible): VTS-01 (bàn vuông; 1280 × 800 có và không có thanh, 1366 × 1024 có thanh: cả 125 truyện, sau Skip truyện tới cuối, ở chữ
  21, tên 26 hoặc 22, không nhỏ hơn chữ truyện, "Time played" và ba nút trong khung nhìn, 28 tới 70 chữ cái một dòng; tên ngắn 26 và tên dài
  nhất 22, sáng và tối; chữ máy 1,35 thì truyện cuộn, tên và ba nút đủ); VTS-02 (960 × 600 có và không có thanh, điện thoại
  ngang: chữ 16, tên 21, khung giữa màn như cũ). VLN-11 thêm 1280 × 800, 1366 × 1024 và 960 × 600 ngang (cỡ chữ, cỡ tên,
  khung hết chiều cao, ba nút ở chân khung, tranh không nhỏ đi; máy nhỏ giữ khung giữa màn). VLS-01 thêm danh sách máy nào
  là máy tính bảng lớn và sửa số ghim 1280 × 800; VRB-01 sửa số ghim khung truyện và huy hiệu 1280 × 800.
- Do chính phiên viết code viết và khoá: không độc lập, cần code owner duyệt.

### 17.6 Chưa kiểm được

- Máy thật: chưa ai thử nút menu, màn hoàn thành mới và phần đầu cuộn theo truyện trên A23.
- Máy tính bảng thật: chưa có; mọi số máy tính bảng là ảnh dựng với thanh hệ thống giả định (24 trên, 48 dưới).
- Phím Back của Android trên máy thật (đã kiểm bằng test, chưa trên máy).

### 17.7 Khoá test

Đầu `harness/tests.lock` lên 189 dòng vì
một file test mới của đợt 13 (`vintage_tablet_side_test.dart`); các file khác chỉ là file test của chính PR này.

### 17.8 Sửa trong đêm 24 rạng 25/12 (đợt 13)

- **Hộp menu, chạm lạc.** Chạm đúp "Restart" ở chữ máy từ 1,2 xoá ván, vì câu hỏi đẩy nút
  "Restart" xác nhận xuống dưới ngón tay; lỡ bấm "Restart" rồi bấm vào chỗ "Keep Playing" vừa nằm xoá ván ở mọi cỡ chữ, cả
  vài giây sau; chạm đúp "Settings" đổi Theme hoặc Keep screen on; chạm đúp "Keep Playing" thì cú thứ hai đặt mảnh đang
  chọn; một ngón giữ nút menu trong khi ngón kia đặt mảnh cuối thì hộp mở đè lên truyện. Sửa:
  - Câu hỏi "Start this puzzle again?" đứng đúng chỗ của "Back to Home" và cao bằng nó (đo như dòng đó được dựng, cùng bề
    rộng và cỡ chữ; câu hỏi một dòng, nhỏ lại nếu không vừa), rồi "Keep Playing" đúng chỗ cũ, rồi "Restart". Thứ tự là em
    chọn, ghi ở 17.3 điểm 8.
  - Hộp không nhận chạm khi vừa mở, vừa đổi nội dung (câu hỏi, Settings) hay vừa đóng, cho tới khi không có chạm nào trong
    một khoảng chạm đúp (300 ms, `menuSwapQuiet`); máy đọc màn hình cũng chờ khoảng đó trong hộp. Vừa đóng thì cả màn chờ.
  - Menu không mở trên màn hoàn thành (`_openMenu`).
- **Cột tên màn ngang:** không còn chừa 56 dp cho nút Restart đã bỏ; tên bắt đầu ngay dưới nút menu. Ở cả 384 × 729, A23 dọc, A23 ngang, 640 × 360 và 568 × 320,
  chữ thường và chữ 1,35, cả 125 tên hiện đủ, không tên nào vẽ dưới 17 (cỡ hiện ra; ở chữ 1,35 cỡ chữ từ 12,6 sp, mục 17.10).
- **Luật máy tính bảng lớn:** máy tính bảng lớn là cửa sổ có cạnh ngắn từ 700 và cạnh dài
  từ 1000, dọc và ngang như nhau, nên một máy không đổi loại khi xoay (`VintageLayout.isLargeTablet`). Một luật cho cả PR
  #205 và trang nháp PR #208. 852 × 883 cũng không phải máy tính bảng lớn (cạnh dài dưới 1000), nhưng chữ truyện dọc vẫn lớn
  theo bề ngang khung, 21 và tên 26/22 (mục 17.11); cầm
  ngang (883 × 852) chữ 16 như điện thoại. 768 × 1024, 1024 × 768 và 753 × 1205 vẫn là máy tính bảng lớn
  cả hai chiều. 600 × 960, 960 × 600, điện thoại, và 800 × 1280, 1280 × 800, 1366 × 1024 không đổi.
  *Đợt 20: các luật cỡ của đợt 20 dùng một lớp khác: cửa sổ có cạnh ngắn từ 600 (máy gập và tablet, `8081170422` D). Lớp
  máy tính bảng lớn ở đây chọn cỡ chữ truyện và cho khung truyện cầm ngang chạy hết chiều cao; khung truyện dọc
  của 673 × 841 và 852 × 883, ở đợt 13 là 52% như điện thoại, từ đợt 20 không còn 52% (mục 17.16); đợt 21: 52% còn là mức
  khung truyện được giữ khi tranh còn to thêm (mục 17.17 F-2).*
- **Phím Theme đang chọn:** nền đồng đậm, chữ kem trên đó tương phản 6,3:1 (trước 3,6:1; hai số tính từ màu trong mã, VST kiểm từ 4,5:1), viền đồng; cao 48
  (trước 44).
- **Tên bị ngắt giữa chữ trong khung truyện:** cỡ tên nay là cỡ lớn nhất giữ được số dòng mà mọi chữ nguyên;
  không cỡ nào được thì như cũ. Lúc đợt 13 còn lại cho Paul (mục 17.9 điểm 7). *Đợt 15 dựng cách thứ hai: chỉ khi một chữ
  sẽ gãy thì tên nhỏ hơn 18, tới cỡ chữ truyện (mục 17.11 dòng 03); đợt 16 người dùng giữ như code (`8055136060` câu 1).*
- **Chữ đậm của Android:** đúng là lỗi. Máy bật "Bold text" thì tên được đo ở nét 600 mà vẽ ở nét
  900. Nay mọi phép đo tên (màn chơi dọc, ngang, khung truyện) đo theo nét thật vẽ
  (`VintageTextMeasure.drawn`).
- **Code chết:** bỏ `VintageGlyph.back`, `.restart` và nét vẽ của chúng; chú thích cũ còn nói Back và Restart đã sửa.
- **Test:**
  - Sửa ba test không bắt được lỗi: VLN-09 tìm chữ truyện bằng chính nội dung truyện; FS100-06 kiểm huy
    hiệu sau "Play again", truyện đã cuộn; VRB-04 thêm tranh 215:100 và 60:100, dọc và ngang.
  - Thêm: VTB-07 (chạm đúp Restart và Settings, A23 dọc và ngang, chữ 1, 1,2, 1,35 và 2); VTB-08 (lỡ bấm Restart rồi bấm
    chỗ "Keep Playing" sau 0,1, 0,5 và 2 giây, A23 dọc, ngang và 800 × 1280, bốn cỡ chữ; "Keep Playing" đúng chỗ cũ; chạm
    đúp "Keep Playing", "Done" hay ngoài hộp không đặt mảnh; chạm lúc hộp vừa mở không làm gì; menu không mở trên màn hoàn
    thành); VTB-05 lúc nút menu đang mờ đi (120 ms sau mảnh cuối: máy đọc màn hình không đọc "Menu", chạm không mở gì) và
    tên đọc của hộp ("Start this puzzle again?", "Settings"); VLN-03 sàn 40% (tên dài hơn mọi tên của game); VLN-12 khung
    thấp dưới 300 giữ tên một dòng (đợt 15 đổi: hai dòng ở mọi khung, mục 17.11), và chữ không bị ngắt khi cỡ nhỏ
    hơn giữ được; VLN-13 chữ đậm; phím Theme (cao, màu,
    tương phản); luật máy tính bảng lớn mới trong `vintage_layout_test.dart` (danh sách máy, và mọi cỡ từ 560 tới 1500, dọc
    và ngang, có và không có thanh hệ thống, cùng một kết quả), VTS-02 và VTS-03; FS100-07
    (xoay máy 0 tới 1000 ms sau mảnh cuối, chạm hay kéo, A23 và máy tính bảng, bật và tắt giảm chuyển động: luôn tới màn
    hoàn thành, đúng một lần).

### 17.9 Để Paul quyết, và biết mà để sau

Để Paul hoặc James quyết, em không dựng:

1. Menu trong ván trái MENU-1 §3 (17.3 điểm 8; erratum của phòng build thêm ở `fbabf61`, chờ soát và §0).
2. Sau Skip trên điện thoại tên có thể đã cuộn khuất (17.3 điểm 10).
3. Test, code và khoá test của đợt 13 do cùng một phiên viết và nằm trong cùng một commit, trái `harness/MUSE_STEPS.md`
   (test viết và khoá trước, bởi phiên khác). Cần code owner duyệt.
4. Kho công khai nêu tên game "puffies." ở mục 9. Giữ hay bỏ tên là
   quyền của anh.
5. Các chỗ lệch tài liệu chưa kê: UI-3 §2.3 khi bật TalkBack, INSET-1 §2.2(b) lề dưới nút, khoảng cách nút 8 so với
   `spacing_min_dp` 12, PLAY-1 §0.4 màn chia đôi. *Sau khi gộp #205:* ba chỗ đầu là dòng 4.22 (TalkBack), 4.23 (lề dưới nút)
   và 4.24 (khoảng cách 8) của bảng A ở mô tả PR #205. Trả lời trong chat ngày 29/12/2026 lúc đầu là nhận cả ba. *Sau lời
   duyệt `8171071368`:* comment đó, của chủ kho trên PR #212, ghi "dòng 4.22, 4.23, 4.24 cho sửa code theo mô tả trong PR
   này"; mô tả PR #212 không nêu ba dòng này. Cùng ngày, trong chat, chọn sửa cả ba trong mã, nên cả ba sửa cho đúng ba luật
   trên, ở PR riêng (mục 19).
6. Tranh co lại rồi mới nở ra ở cảnh mở tranh (17.3 điểm 11).
7. Tên bị ngắt giữa chữ còn lại ở máy nhỏ và chữ to (17.8): lúc đợt 13 có hai cách để chọn, chữ của tên chạy hết bề rộng
   dưới huy hiệu, hoặc cho một chữ quá dài nhỏ hơn 18. *Đợt 15 dựng cách thứ hai (mục 17.11 dòng 03); đợt 16 người dùng giữ
   (`8055136060` câu 1).*
8. Gợi ý: lúc đợt 13, thoát ra vào lại thì có lại 3 gợi ý; đợt 22 đã làm trong #205, số gợi ý đi theo ván dở (mục 17.18).
   VGR-07 và FS100-06 kiểm ván mới sau Restart và Play again có 3 gợi ý và chưa có bản lưu nào; số gợi ý nằm ở bảng
   `settings`, nên hai ca vẫn đúng với PLAY-1 §2.12 và giữ nguyên; "Next painting" sau tranh free cuối của chủ đề mở thẳng cửa hàng, không báo trước (khớp lời chat, chỉ cần
   ghi nhận); phím Back của Android ở câu hỏi và Settings đóng cả hộp, không lùi về menu (an toàn); bấm Skip sớm khi truyện
   dài thì hiệu ứng huy hiệu lúc đủ mảnh cuộn đi mất (PLAY-1 §2.20(D)(2)); xoay máy thì khay giữ chỗ cuộn theo điểm ảnh, không
   theo mảnh đang xem; đồng hồ ngầm dừng khi mở menu và tờ Sound, trái MENU-1 §0.5(1) (đã khai ở E3, E5); ván mới giải mã
   tranh hai lần, PLAY-1 §2.13(A) và §2.10 nói khác nhau, chưa đo trên A23.

Biết mà để sau (nhỏ, chưa sửa):

- "Next painting" không xét level (`app.dart`): nay cả 125 tranh đều level 1 nên không ai gặp; ngày có tranh level 2, người
  đã mua sẽ bị đưa vào trang bán đúng gói họ đang có. Nên sửa trước bản cập nhật lớn 5 chủ đề nếu dùng level 2.
- Tờ Sound đang mở thì máy đọc màn hình vẫn dời được mảnh (đồng hồ đứng).
- Bật Reduce Motion lúc đang đọc truyện thì mũi tên vẫn nhún.
- Cuộn khay thì nền và huy hiệu vẽ lại mỗi khung hình (chưa đo trên A23).
- Lưu lúc rời màn chậm; kệ có thể hiện "88%, Continue" cho tranh vừa xong nếu máy ghi chậm, tự đúng lần
  tải sau (màn chơi hiện tại cũng vậy).
- Khoảng chặn 300 ms của hộp menu: vừa đóng hộp mà kéo mảnh ngay thì cú kéo đó không ăn, phải kéo lại; bấm
  Restart hai lần cách nhau hơn 300 ms thì vẫn chơi lại từ đầu, vì đó là hai lần bấm có chủ ý vào cùng chữ "Restart".
- Mã test trùng ở hai file: VTS-01 tới VTS-03 (`vintage_tablet_side_test.dart` và `vintage_tray_slide_test.dart`) và VBUG-02
  (`vintage_bugfix_test.dart` và `vintage_shell_test.dart`); 5 MB ảnh trong nhánh, nhiều ảnh của các đợt cũ.

Đã xong từ danh sách này: đợt 13 ghi chưa có gì cảnh báo khi dựng bản phát hành có bật công tắc. Phòng build đã thêm ở
`996fe3b`: `docs/release/build_release.md` ghi cờ mặc định tắt, bản production dùng lệnh thường cho tới khi có quyết riêng,
và bản có cờ phải mở thử một ván vintage trên máy thật trước khi tải lên.

### 17.10 Đợt 14 (25/12/2026): đối chiếu bản soát `8049280784` (head `5bc1fc4d`, 11 mục)

Bản soát trên GitHub của phòng Game design (CHỈNH, 11 mục, soát viên tính bằng awk, không chạy test), cùng hai đính chính
`8049705659` và `8049725120`. Đối chiếu với commit `b7452cf` (đợt 13).

| Mục | Ở `b7452cf` | Đợt 14 |
|---|---|---|
| 01 tên dài trong khung truyện ở 15 | Đã sửa: nhỏ nhất 18 (`leastTitleSize`), theo câu "Tên chủ đề mà nhỏ hơn chữ đọc truyện…" và "Ok nhé" (24/12). VLN-01, VLN-09. | — |
| 02 tên màn chơi 12,6 sp khi chữ máy to | Theo lời chat "Nếu v thì cho cỡ chữ nhỏ đi nhé" (trả lời câu tên dài 7 dòng khi máy để chữ to); khác mốc `8009455554` mục 3 (17 sp). | Không đổi; chờ chọn. *Đợt 15: người dùng xác nhận cỡ 17 nhìn thấy (`8050884949`, `8051139448`; mục 16.1).* |
| 03 bàn nhường tới 60% | Theo lời chat "Ok cho nhỏ hơn 10% đi"; sàn 40% và cách tính theo cạnh là em chọn. | Không đổi; chờ chọn. *Đợt 15: người dùng xác nhận (`8050884949` mục 2; đợt 19 bỏ `8051139448`, ghi nhận về tên trong khung truyện).* |
| 04 Restart sau khi ghép xong | Đã sửa: không còn nút trên; menu không mở trên màn hoàn thành (`_openMenu`). VTB-08. | — |
| 05 màn ngang chữ to: tên dưới 17 sp dù cột còn chỗ | Còn thật: bề rộng hẹp được thử ở cỡ nhỏ nhất (12,6 sp), không ở 17. | Đã sửa (`_LandscapeName`). VLN-15. |
| 06 phần đầu khung truyện che dòng cuối của tên | Đã sửa: phần đầu cuộn theo truyện (câu "Cho cuộn theo truyện" và câu "cuộn lên hết luôn cả ngang dọc"). VLN-04, VLN-05 (A23 ngang chữ 1,35: ba nút đủ, mọi dòng của tên kéo tới được). Không còn phải chọn giữa cuộn và chữ dưới 17. | — |
| 07 bỏ khối tên ở trên màn hoàn thành | Theo lời chat 24/12 (mục 16); Paul chưa ghi nhận. | — |
| 08 ghi nhận và tài liệu lệch code | Mục 17 viết lại ở đợt 13. | Sửa thêm các dòng còn lệch: 12.2, 13 (mục 9.7 điểm 5), 15.4, 16.1, 16.2, 16.4, 17.1, 17.8. |
| 09 PR205-06 và PR205-07 | PR205-07 (erratum) là việc của phòng build (`8008869064` mục 4). PR205-06: bảng dưới. | R9-DOC-02 và DLT-06 sửa chữ. |
| 10 màn dọc, tranh ngang tính chỗ tên theo bàn vuông | Còn thật. | Đã sửa (`wideSlack` trong bố cục dọc). VLN-14. |
| 11 mục 16 và chú thích nói sai code | Còn: mục 16.1 ("chỗ duy nhất dưới 17", PR205-03), chú thích bố cục và màn chơi còn tả nút lùi, Restart, hộp Restart. | Đã sửa. |

**Số mục 02.** Ở chữ máy 1,35 cỡ chữ nhỏ nhất của tên ở màn chơi là
17 × 17 / 22,95 = **12,59 sp**, hiện ra 17 dp. Ở chữ thường không tên nào dưới 17 sp (ở các cửa sổ của VLN-03).

**Số mục 10** (47 tranh ngang trong 54 tranh `full`, tên thật, hình thật). Tên vẫn đứng đúng chỗ như trên bàn vuông (khoảng hạ xuống tính theo bàn vuông);
chỗ của bàn ngang chỉ cho tên cao thêm. *Từ 29/12/2026:* chỗ của tên theo mục 20.

**PR205-06, các mục cũ của `8009676665`:** trạng thái ghi ở đợt 14; các dòng đã sửa sau đó ghi đợt sửa. Các đợt sau không
ghi sửa các dòng còn lại.

| Mục | Trạng thái |
|---|---|
| BT-02 VGR-07, FS100-06 ghim bấm Gợi ý không lưu | Không phải lỗi (đợt 22): hai ca kiểm ván mới sau Restart và Play again có 3 gợi ý và chưa có bản lưu nào; số gợi ý nằm ở bảng `settings`, nên hai ca vẫn đúng với §2.12 và giữ nguyên. Lưu số gợi ý đã làm ở đợt 22 (mục 17.18); ca rời ván, tắt app, ván cũ, số hỏng là test mới. |
| BT-04 VTS, VMO đo số painter tự báo | Còn. |
| BT-05 test viền chỉ đo độ sáng; nét đứt chỉ ở cạnh đáy trên tablet | Còn. |
| BT-06 hai ca "không lộ đáp án" không so hình ô đúng với ô sai | Còn. |
| BT-07 vùng mũi tên, thanh cuộn, nút Gợi ý hết lượt không có ca điểm ảnh | Còn một phần. |
| BT-08 phần lớn ca chỉ chạy sáng, chữ 1,0 | Còn một phần (đợt 12, 13 thêm nhiều ca chữ 1,35 và tối cho tên và hộp menu). |
| BT-09 VMO-19 thiếu phép đo mảnh cuối bám bàn đang dời | Còn. |
| BT-11 A23 dọc của harness 384 × 729 | Còn một phần: VPN, VRB, VLN-04/05/06/13/14 chạy thêm 384 × 856 có thanh. |
| BT-12 xoay máy trong 260 ms sau khi đặt mảnh | Đã sửa ở đợt 15 (mục 17.11, dòng 06). |
| DND-05-08 nhấc mảnh khi khay còn dồn chỗ | Đã sửa ở đợt 15 (mục 17.11, dòng 06). |
| R9-DOC-02 | Đã sửa chữ (mục 12.2). |
| DLT-03 đoạn cũ ở mục 12 tả ngược quyết | Chưa tìm ra đoạn bản soát chỉ (dòng 226 ở head cũ); chưa sửa. |
| DLT-06 2–5 khung hình | Đã ghi số của bản soát (mục 9.7 điểm 5); chưa đo lại. |
| MOTION-PIN-07 test khoá số chuyển động | Chờ Paul thử trên A23. |
| C-TEST-06 test do cùng phiên viết và khoá | Vẫn vậy. Cần code owner duyệt. |

**Test đợt 14** (do chính phiên viết code viết và khoá, không độc lập, cần code owner duyệt): VLN-14 (4 ca: 384 × 729 và
384 × 856 có thanh, chữ 1 và 1,35; 47 tranh ngang: bàn như với tên ngắn, mỗi khe giữ ít nhất khe nhỏ nhất, tên dưới 21
chỉ khi không còn chỗ) và VLN-15 (2 ca: A23 ngang và 856 × 384 có thanh ở chữ 1,35: tên vừa cột ở 17 thì không dưới 17).

**Cho phòng build khi chạy bản thật:** màn mới chỉ có khi dựng với `--dart-define=PAPERFOX_VINTAGE_PLAY=true` (mặc định
tắt). Cần thử trên A23 thật: cảm giác hút và nhấc mảnh (các số đang khoá), tiếng lúc nhả, chặn chạm 300 ms quanh hộp menu,
tên dài ở chữ máy to (1,35) dọc và ngang, bàn nhỏ lại với hai tên Hokusai, màn hoàn thành và phần đầu cuộn theo truyện,
xoay máy lúc đang đọc truyện, nút Back của Android ở hộp menu.

### 17.11 Đợt 15 (25/12/2026): sửa theo bản soát `8051838967` (head `5262fa39`, 10 mục)

Nguồn: bản soát `8051838967` của phòng Game design (CHỈNH, 10 mục PR205C-01 tới 10; soát viên tính bằng awk, không chạy
test). Người dùng trả lời năm gợi ý của phiên điều phối trong chat chính, 25/12/2026 (ghi nhận `8052005632`): giữ menu 3 gạch; máy tính
bảng lớn giữ chữ truyện 21, tên 26 và 22; màn rất nhỏ bỏ dòng chủ đề để tên hiện đủ; ở chữ máy lớn nhất tên trong khung
truyện to theo chữ máy, chỉ thu khi có chữ bị gãy; tên dài là tên hơn hai dòng ở 21, thu tới 18, mọi máy như nhau. Lời
chat, chưa phải §0; điều phối ghi nhận ở issue #2: `8051988238` (menu), `8052005632` (năm câu trả lời), `8052178511`
(cách hiểu, tỉ lệ máy tính bảng, luật dấu gạch dài, space_1_16 giữ 21), `8052304288` (công thức và bảng cầm dọc).

| Mục | Đợt 15 |
|---|---|
| 01 (cao) tên bị cắt hoặc dưới 17 ở cửa sổ rất nhỏ | Đã sửa. Màn dọc: tên cùng dòng chủ đề được lấy cả khe dưới; vẫn thiếu thì dòng chủ đề bỏ, khe còn 2 (`portraitNameGapTight`), tên không hạ xuống, dòng khít lại (1,1 → 1,0). Màn ngang: vạch, chủ đề, số mảnh bỏ, tên lấy cả cột, dòng khít lại (1,12 → 1,0); một chữ rộng hơn cột ở cỡ nhỏ nhất thì gãy trong chữ chứ không nhỏ dưới 17. VLN-17. |
| 02 menu 3 gạch | Giữ như đang dựng: lời 24/12 (bản nháp, rồi "Cỡ 17 3 gạch"), 25/12. Paul chưa ghi nhận; erratum PLAY-1 §2.20 và MENU-1 là việc của phòng build. |
| 03 tên trong khung truyện bị kẹp ở 1,35 | Đã sửa: tên theo chữ máy tới cùng như truyện; 21 tới 18 để giữ hai dòng; hơn hai dòng ở 18 thì 18, bao nhiêu dòng cũng được; chỉ nhỏ hơn 18 khi một chữ sẽ bị gãy, không nhỏ hơn chữ truyện vẽ ra. VLN-19. |
| 04 máy tính bảng lớn | Giữ (lời 24/12 "Làm cả hai", "21 cho tablet lớn"; 25/12). Mốc 700 và 1000 dp là phòng Duet chọn. Bảng cầm dọc ở dưới; VLN-18 ghim số. |
| 05 mô tả PR | Viết lại sau khi đẩy. |
| 06 BT-12, DND-05-08 | Đã sửa: xoay máy lúc khay đang dồn thì các mảnh đáp ngay chỗ mới, không trượt từ chỗ cũ; nhấc mảnh lúc khay đang dồn thì mảnh lên từ đúng chỗ đang vẽ (`_slotDrawn`). Chỗ chạm vẫn là chỗ cuối, như VTS-01. VTS-04, VTS-05. |
| 07 số cũ ở mục 16 | 1200 → 1150 ms (17.1); nguồn `8050884949` và `8051139448` cho sàn 40% và cỡ 17 nhìn thấy (16.1, 16.3, 17.10). Số 52,2% không thấy trong tài liệu ở `5262fa39`. |
| 08 chú thích và tên ca test cũ | Sửa chú thích tên màn dọc ("trên một dòng"), tên ca VLN-02 ("dưới Back và Restart"), VLN-12 (một dòng), VGR-07 ("trong hộp"), chú thích VST, WF-04, VPN và harness ("hộp Restart"). |
| 09 dấu gạch dài | Đã sửa: một dòng được xuống trước hay sau dấu gạch dài (`VintageTextMeasure.unbreakable`); bề rộng cột ngang vẫn chọn theo cả chữ như trước, nên không tên nào nhỏ đi. VLN-16. |
| 10 tài liệu phát hành và CI | Việc của phòng build; đợt này không đổi `ci.yml` hay tài liệu phát hành. |

- *Đợt 16 sửa câu này (bản soát `8054849581`, D-05): trước đây ghi dòng chủ đề chỉ bỏ ở 533 × 320 có thanh (2 tên), sai.*
  A23 dọc, dọc có thanh và ngang: không tên nào mất dòng chủ đề (VLN-17). Các cửa sổ chia đôi khác ở mục 17.12.

- Soát viên ước tính bỏ kẹp thì A23 gãy 15 (dọc) và 19 (ngang); ở đây không quá 10 và 14, vì tên nhỏ lại tới cỡ chữ truyện
  khi một chữ sẽ gãy.
- Ở chữ máy 1, tên dưới 18 có ở màn ngang hẹp (568 × 320: VLN-20 giữ số tên dưới 18 không quá 15; không nhỏ hơn chữ truyện
  16; để giữ chữ nguyên).

**Cầm dọc, cạnh ngắn từ 600 dp** (không vùng khuất hai bên): chữ truyện = làm tròn của (bề ngang màn − 47) / 36, trong
khoảng 17 tới 21; tên = làm tròn của 21 và 18 nhân (chữ truyện / 17). Bảng do phiên điều phối tính từ code; VLN-18 ghim số ở
hai bên mỗi mốc:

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
còn 52% (`8081170422` B và D; mục 17.16); đợt 21: 52% còn là mức khung truyện được giữ khi tranh còn to thêm
(mục 17.17 F-2).*

**Test đợt 15** (do chính phiên viết code viết và khoá, không độc lập, cần code owner duyệt): VTS-04, VTS-05 (khay);
VLN-16 (dấu gạch dài, 4 màn); VLN-17 (9 cửa sổ × 3 cỡ chữ, cả 125 tên: đủ chữ, hiện ra từ 17, bàn từ 40%, dòng số mảnh
đúng chữ; và A23 dọc, dọc có thanh, ngang ở chữ 1 và 1,35: dòng chủ đề luôn còn); VLN-18 (16 ca cầm dọc); VLN-19 (A23 dọc
và ngang chữ 2: tên ngắn vẽ ra 42; cả 125 tên theo luật mới, gãy không quá 10 và 14). Sửa ca của chính PR này: VLN-12 (hai
dòng ở mọi khung), cách VLN-01, VLN-04, VLN-05 kiểm cỡ tên (luật chữ nguyên, đo bằng hệ số chữ của chính tên), tên ca VLN-02,
VGR-07.

**Chưa kiểm được:** máy thật (A23, chữ máy to, chia đôi màn); cỡ cửa sổ chia đôi của A23 là em ước theo thanh hệ thống, chưa
đo trên máy; phóng chữ phi tuyến của Android 14; chữ đậm của máy ở chữ 2 trong khung truyện. Dòng "LANDSCAPES · 16 PIEC…"
ở 320 × 533 chữ 1,35 bị cắt ở dòng chủ đề (không phải tên), có từ trước; chưa sửa vì không trong 10 mục.

### 17.12 Đợt 16 (25/12/2026): sửa theo bản soát `8054849581` (head `4032c411`, 11 điểm)

Nguồn: bản soát `8054849581` của phòng Game design (CHỈNH, 11 điểm D-01 tới D-11). Lời chat 25/12/2026 "Ok e",
trả lời ba câu của bản soát qua phiên điều phối; điều phối ghi nhận ở issue #2 `8055136060`: (1) tên trong khung truyện
chỉ xuống dưới 18 khi có chữ bị gãy, không bao giờ nhỏ hơn chữ truyện, ở mọi cỡ chữ máy, giữ như code; (2) máy tính bảng
lớn giữ như code; (3) cửa sổ chia đôi: tên phải đủ, cả hai nửa của A23, chỉ miễn khi bàn nhỏ tới mức không chơi được, và
phòng build ghi rõ số đo cửa sổ được miễn. Lời chat, chưa phải §0.

| Điểm | Đợt 16 |
|---|---|
| D-01 (cao) nửa dưới A23 và 360 × 800 chia đôi cắt tên | Đã sửa nửa dưới A23. Gốc lỗi: ở 384 × 428 có thanh dưới 48 bàn đã ở sàn 40%, dòng chủ đề đã bỏ, khe đã còn 2, mà hai tên Hokusai dài nhất (`landscapes_1_10`, `landscapes_1_13`) vẫn bị cắt. Chỗ duy nhất còn lại mà không làm bàn nhỏ dưới sàn là hàng nhãn "Preview" và "Hint" (19 dp ở chữ 1). Nay, chỉ ở màn dọc và chỉ khi tên trơn vẫn không vừa, hàng nhãn nhường chỗ cho tên; bàn giữ nguyên cỡ; hai nút vẫn có tên cho máy đọc màn hình ("Preview", "Hint, 3 left"). Cách soát viên gợi ý (thêm cửa sổ vào VLN-17, chọn key theo `device.landscape`, bỏ hàng nhãn) đúng gốc: key phải theo cả cửa sổ vì layout chọn dọc hay ngang theo cả cửa sổ; nửa dưới A23 có vùng an toàn 384 × 380 (rộng hơn cao) nhưng vẫn xếp dọc. 360 × 800 chia đôi: được miễn (bảng dưới). |
| D-02 (cao) tên khung truyện 16 tới 17 ở màn nhỏ cầm ngang | Giữ như code (`8055136060` câu 1). Thêm VLN-20: cả 125 tên ở 568 × 320, 533 × 320 có thanh và 640 × 360, ba cỡ chữ; tên dưới 18 chỉ khi một chữ của nó rộng quá dòng ở 18, rồi lớn nhất mà mọi chữ còn nguyên, không nhỏ hơn chữ truyện. |
| D-03 space_1_16 | Thêm ca vào VLN-16: "The Celestial Globe—Southern Hemisphere" trên A23 ngang ở 21, đủ chữ. |
| D-04 bảng mục 3 | Sửa dòng F1, F2 (menu 3 gạch, hộp bốn dòng, Sound trong Settings), H2 (tên khung truyện theo đủ cỡ chữ máy). |
| D-05 số tên mất dòng chủ đề | Sửa câu ở mục 17.11. |
| D-06 mô tả PR | Sửa câu "luôn đủ chữ" và câu dẫn VLN-17 cho 400 × 384 (nay VLN-17 có cửa sổ này). |
| D-07, D-10 | Việc của phòng build; đợt này không đổi `ci.yml` hay tài liệu phát hành. |
| D-08 nguồn | Code, test và tài liệu dẫn thêm các ghi nhận `8051988238`, `8052005632`, `8052178511`, `8052304288` và `8055136060` bên cạnh lời chat. |
| D-09 chú thích, tham số `bare` | Sửa chú thích của `_blockHeight`, `leastHeight` (nghĩa của `bare`), của `labelHeight` và `vintageLayoutFor`. |
| D-11 tên model trong commit | Commit đợt này không có dòng ghi tên model. Commit `4032c411` đã đẩy thì để nguyên (không viết lại lịch sử). |

**Cửa sổ chia đôi và cửa sổ nhỏ trong VLN-17 ở `586b21e7`** (chữ máy 1, 1,35 và 2). Ở mọi cửa sổ, bàn không dưới sàn 40%.

| Cửa sổ | Test ghim |
|---|---|
| A23 nửa trên, dọc 384 × 428 không thanh | Không tên nào bị cắt hay dưới 17; hàng nhãn không nhường |
| A23 nửa trên, dọc 384 × 428 có thanh 27 | Không tên nào bị cắt hay dưới 17; hàng nhãn không nhường |
| A23 nửa dưới, dọc 384 × 428 có thanh dưới 48 | Không tên nào bị cắt hay dưới 17; hàng nhãn nhường tối đa 2 tên |
| A23 chia đôi ngang 424 × 384 có thanh (24, 16) | Không tên nào bị cắt hay dưới 17; hàng nhãn không nhường |
| A23 chia đôi ngang 400 × 384 có thanh 24 | Không tên nào bị cắt hay dưới 17; hàng nhãn không nhường |
| A23 chia đôi ngang 392 × 360 | Không tên nào bị cắt hay dưới 17; hàng nhãn không nhường |
| 390 × 844 chia đôi, 390 × 422 thanh trên 24 | Không tên nào bị cắt hay dưới 17; hàng nhãn không nhường |
| 390 × 844 chia đôi, 390 × 422 thanh dưới 34 | Không tên nào bị cắt hay dưới 17; hàng nhãn nhường tối đa 2 tên |
| 393 × 852 chia đôi, 393 × 426 thanh trên 24 hoặc dưới 24 | Không tên nào bị cắt hay dưới 17; hàng nhãn không nhường |
| 412 × 915 chia đôi, 412 × 457 thanh trên 24 hoặc dưới 48 | Không tên nào bị cắt hay dưới 17; hàng nhãn không nhường |
| 412 × 915 chia đôi ngang 457 × 412 có thanh (24, 16) | Không tên nào bị cắt hay dưới 17; hàng nhãn không nhường |
| 433 × 412 có thanh 24 | Không tên nào bị cắt hay dưới 17; hàng nhãn không nhường |
| 426 × 393 có thanh (24, 16) | Không tên nào bị cắt hay dưới 17; hàng nhãn không nhường |
| **Miễn:** 360 × 800 chia đôi, 360 × 400 thanh trên 24 | Miễn: tên dưới 17 hay bị cắt chỉ khi bàn không tên dưới 72 dp |
| **Miễn:** 360 × 800 chia đôi, 360 × 400 thanh dưới 48 | Miễn: tên dưới 17 hay bị cắt chỉ khi bàn không tên dưới 72 dp |
| **Miễn:** 360 × 780 chia đôi, 360 × 390 thanh trên 24 | Miễn: tên dưới 17 hay bị cắt chỉ khi bàn không tên dưới 72 dp |
| **Miễn:** 360 × 780 chia đôi, 360 × 390 thanh dưới 48 | Miễn: tên dưới 17 hay bị cắt chỉ khi bàn không tên dưới 72 dp |
| **Miễn:** 800 × 360 chia đôi ngang, 400 × 360 có thanh (24, 16) | Miễn: tên dưới 17 hay bị cắt chỉ khi bàn không tên dưới 72 dp |
| **Miễn:** 376 × 360 có thanh 24 | Miễn: tên dưới 17 hay bị cắt chỉ khi bàn không tên dưới 72 dp |
| **Miễn:** 384 × 380 có thanh 27 (cửa sổ em tự đặt) | Miễn: tên dưới 17 hay bị cắt chỉ khi bàn không tên dưới 72 dp |

- **Mốc "không chơi được" là em đặt**, vì lời chat và ghi nhận không cho số: bàn không tên dưới 72 dp (1,5 lần sàn chạm
  48 dp của màn: ở bàn 3 × 3 mỗi ô chưa tới nửa sàn chạm). Soát viên từng đề nghị 11 dp; đó là số của soát viên. *(Đợt 17 sửa: câu "đổi mốc thì chỉ cần đổi một hằng trong VLN-17"
  ở đây sai, vì danh sách miễn ở đợt 16 đặt tay; từ đợt 17 việc miễn đi theo đúng một hằng, mục 17.13. Người dùng giữ
  mốc 72 dp cho mọi dòng trong chat chính 25/12, ghi nhận `8058922266` câu 1.)*
- **Điều anh nên biết:** ở cửa sổ chia đôi cầm dọc, kể cả hai nửa A23, bàn có thể nhỏ tới mức khó chơi dù tên
  đủ (tính bằng hàm bố cục, chưa chạy trên máy). Tên đủ là theo lời chat; game có nên chơi được ở cửa sổ chia đôi dọc hay không là việc thiết kế, em không tự đổi.
- Test còn 320 × 533, 320 × 568, 320 × 569, 533 × 320 và 568 × 320: cũng không tên nào bị cắt hay dưới 17, hàng nhãn không nhường.
- Ở cửa sổ không được miễn, hàng nhãn chỉ nhường ở hai cửa sổ có ghi ở bảng trên.

**Khung truyện ở màn nhỏ cầm ngang** (số tên dưới 18, tính theo cỡ trước khi nhân chữ máy; VLN-20 giữ các số này làm mức
trên, không so bằng): 568 × 320: 15 · 40 · 97;
533 × 320 có thanh: 40 · 88 · 120; 640 × 360: 0 · 19 · 71. Ở chữ 1,35 và 2 tên hiện ra vẫn lớn theo chữ máy, không nhỏ hơn
chữ truyện. Mỗi tên dưới 18 đều có một chữ rộng quá dòng ở cỡ lớn hơn một bậc.

**Máy tính bảng lớn:** giữ như code (`8055136060` câu 2): cầm dọc khung truyện 40% chiều cao, chữ truyện 21, tên 26 và 22;
cầm ngang khung cao hết vùng an toàn. Không đổi code. *Đợt 20 và 21: khung 40% không còn là chiều cao cố định; khung truyện
cầm dọc là phần tranh để lại, sàn 300, và 40% còn là mức khung truyện được giữ khi tranh còn to thêm (mục 17.16, mục 17.17 F-2).*

**Test đợt 16** (do chính phiên viết code viết và khoá, không độc lập, cần code owner duyệt): VLN-17 lúc đó 27 cửa sổ × 3 cỡ
chữ (thêm nửa dưới A23, 400 × 384, các cửa sổ chia đôi hay gặp và 7 cửa sổ được miễn), key theo `device.landscape`; ở cửa
sổ được miễn, tên chưa đủ chỉ được khi bàn không tên dưới mốc; hàng nhãn nhường ở nửa dưới A23 và 390 × 422 thanh dưới,
tối đa 2 tên, và lớp nút vẫn phủ cửa sổ; ở A23 toàn màn hàng nhãn luôn còn. Một ca mới: nửa dưới A23, tên dài nhất, không
nhãn, tên đủ, hai nút vẫn có tên cho máy đọc màn hình, nút menu vẫn mở hộp. VLN-16 thêm ca space_1_16. VLN-20 (9 ca). Không đổi test có từ trước PR.

**Chưa kiểm được:** máy thật (A23 chia đôi, cả hai nửa; chữ máy to); cỡ cửa sổ chia đôi là em ước theo thanh hệ thống, chưa
đo trên máy; trình đọc màn hình thật (TalkBack) với hai nút không nhãn.

### 17.13 Đợt 17 (25/12/2026): sửa theo bản soát `8058284695` (head `586b21e7`, 12 điểm)

Nguồn: bản soát `8058284695` của phòng Game design (CHỈNH, 12 điểm PR205E-01 tới 12, một điểm cao; số cửa sổ của soát
viên tính từ code, không chạy trên máy). Bốn câu trả lời của người dùng trong chat chính, 25/12/2026, ghi nhận
ở issue #2 `8058922266`: (1) mốc 72 dp giữ, áp cho mọi dòng của bảng, "bàn không tên" tính ở chữ 1; (2) "Ok e" lúc 2:42
chiều là của người dùng, gõ trong chat chính (ghi nhận `8055136060`); (3) nửa dưới A23 chia đôi dọc giữ như vậy: tên đủ,
hai tranh Hokusai mất chữ "Preview" và "Hint", không nhắc mở toàn màn hình; (4) chữ máy dưới 1: tên vẫn hiện tối thiểu 17
nhìn thấy. Lời chat, chưa phải §0, chưa phải lời cho gộp. Theo `8058922266`, đây là H1: phòng Duet đẩy một lần, rồi phòng
build thêm D-07 và D-10 lên trên (H2).

| Điểm | Đợt 17 |
|---|---|
| PR205E-01 (cao) | Đúng. Các bước cuối ở màn dọc (khe khít, bỏ dòng chủ đề, bỏ hàng nhãn) chỉ chạy khi bàn còn trên 0. Nay chạy cả khi bàn đã về 0. Thêm hai bước sau cùng: tên lấy chỗ 44 dp bên phải vốn để trống cho tên đứng giữa (còn 4); khi bàn bằng 0, tấm nền rỗng và hai khe quanh nó cũng nhường chỗ cho tên. VLN-17 thêm 384 × 423, 384 × 411, 384 × 402 (thanh dưới 48), 384 × 412 (không thanh và thanh trên 27), 393 × 426 thanh dưới 48, 360 × 380 và 384 × 400 thanh dưới 48. |
| PR205E-02 | Đúng ở `586b21e7`. Harness nay bật được chữ đậm; VLN-17 chạy cả chữ đậm ở chữ 1 trên 38 cửa sổ. Nửa dưới A23 với chữ đậm: đủ cả 125 tên. |
| PR205E-03 | Câu "đổi một hằng trong VLN-17" ở mục 17.12 sai (đã ghi sửa ở đó). Nay VLN-17 có một hằng, `unplayable` = 1,5 × sàn chạm = 72 dp, và một bảng số đo. Một cửa sổ chỉ được có tên bị cắt hoặc dưới 17 khi bàn không tên ở chữ 1 dưới hằng đó; nửa dưới A23 cầm dọc không bao giờ được miễn (câu 3). Đổi mốc là đổi một dòng; cửa sổ nào không còn được miễn sẽ đỏ cho tới khi tên có chỗ. |
| PR205E-04 | VLN-17 giữ cho từng cửa sổ, từng cỡ chữ: số tên bị cắt, số tên hiện dưới 17, số tên mất hàng nhãn, số tên mất dòng chủ đề. Không cửa sổ nào được hơn số đo ở bảng dưới. |
| PR205E-05 | Sửa dòng H2 ở bảng mục 3. Câu 4: cỡ nhỏ nhất của tên ở màn chơi nay là 17 nhìn thấy ở mọi cỡ chữ máy (20 ở chữ 0,85; trước là 17, hiện ra 14,45). Màn ngang cũng bắt đầu từ cỡ đó. Thêm VLN-21: điện thoại và máy tính bảng, hai chiều, chữ 0,85 và 0,9. *(Đợt 18: ở màn ngang, trong cửa sổ được miễn, tên nay xuống tới 14 nhìn thấy; mục 17.14.)* |
| PR205E-06 | Sửa "5 tới 55 dp" thành 2 tới 55 ở mục 17.12 (số này đã bỏ ở đợt 26). |
| PR205E-07 | Mô tả PR nay có danh sách các cửa sổ đã đo còn có tên ngắn và một con số cửa sổ đem so (*đợt 19 sửa: trước ghi "danh sách đủ"; danh sách chỉ gồm các cửa sổ đã đo, bản soát `83ae8f4` tìm thêm cửa sổ chưa đo, PR205G-01*). Ba ví dụ của soát viên, theo bảng measured của VLN-17 ở `8fb6793`: 393 × 426 thanh dưới 48 và 384 × 412 đủ tên; 360 × 380 thanh dưới 48 còn cắt 2 tên (bàn không tên dưới 72 dp, được miễn). Ở head, bảng đó ghi 360 × 380 thanh dưới 48 không còn tên bị cắt. *(Đợt 25: bỏ vế "360 × 380 không thanh đủ tên", vì không test nào có cửa sổ đó.)* |
| PR205E-08 | Sửa chú thích của `nameBoardGive`, của hộp menu (treo dưới nút menu, không còn nút Restart), của khối tên ở màn ngang và của `_nameLeast`. |
| PR205E-09 | Code, test và tài liệu dẫn ghi nhận làm nguồn, và ghi lời là câu trả lời trong chat chính, không trích như nguyên văn của ghi nhận. |
| PR205E-10 | VLN-20 giữ số tên dưới 18 không quá số đo ở `586b21e7` (568 × 320: 15, 40, 97; 533 × 320 có thanh: 40, 88, 120; 640 × 360: 0, 19, 71). Sửa lý do ở ca space_1_16: ca này giữ cỡ; việc xuống dòng do các ca khác giữ. |
| PR205E-11 | Khi hàng nhãn nhường chỗ, huy hiệu cách khay 6 dp (trước 0). VLN-17 kiểm khe này ở mọi cửa sổ bỏ nhãn. |
| PR205E-12 | Phần đầu tài liệu thêm đợt 14 tới 17. |
| D-07, D-10 | Không có trong H1 (`8fb6793`). Theo `8058922266`, phòng build thêm hai commit lên trên H1: `fbabf61` (D-07: erratum ở đầu PLAY-1 và MENU-1) và `996fe3b` (D-10: bước dựng có cờ trong `ci.yml`, lệnh dựng có cờ trong `docs/release/build_release.md`). Hai commit đó là của phòng build, không phải của đợt 17. |

**Cửa sổ có bàn không tên dưới 72 dp** (được miễn theo câu 1). Mỗi ô là số tên, theo thứ tự chữ 0,85 · 1 · 1,35 · 2 · chữ
đậm ở chữ 1; một số là cả năm như nhau. Cỡ các nửa chia đôi là em ước theo thanh hệ thống, chưa đo trên máy. *Ghi chú đợt
20: bốn dòng "A23 nửa dưới" không được miễn: nửa dưới A23 giữ luật tên đủ, từ 17 (`8058922266` mục 3; `8075652330` câu 4).
Bốn cửa sổ đó vẫn đạt luật (không tên bị cắt, không tên dưới 17); từ đợt 19 chúng nằm ở bảng giữ luật của mục 17.14.*
*Đợt 21 ghi chú: bảng này và đoạn ngay dưới nó là số đo của đợt 17 (H1 `8fb6793`). Các đợt sau đổi bố cục, nên số hiện nay
là số ghim trong VLN-17 (bảng `measured` trong test); các bảng ở mục 17.14 và 17.15 là số của đợt 18 và 19; từ đợt 19 tỉ lệ miễn không tính
thanh của máy (`8075652330` câu 1).*

| Cửa sổ | Bị cắt | Dưới 17 | Mất nhãn | Mất dòng chủ đề |
|---|---|---|---|---|
| A23 nửa trên, 384 × 428 không thanh | 0 | 0 | 0 · 0 · 0 · 0 · 2 | 2 |
| A23 nửa trên, 384 × 428 thanh trên 27 | 0 | 0 | 0 · 0 · 0 · 0 · 2 | 2 · 2 · 3 · 3 · 2 |
| A23 nửa trên, 384 × 412 không thanh | 0 | 0 | 0 · 0 · 0 · 0 · 2 | 2 · 2 · 3 · 3 · 2 |
| A23 nửa trên, 384 × 412 thanh trên 27 | 0 | 0 | 2 | 3 |
| A23 nửa dưới, 384 × 428 thanh dưới 48 | 0 | 0 | 2 | 3 · 3 · 16 · 16 · 3 |
| A23 nửa dưới, 384 × 423 thanh dưới 48 | 0 | 0 | 2 · 2 · 0 · 0 · 2 | 3 |
| A23 nửa dưới, 384 × 411 thanh dưới 48 | 0 | 0 | 2 | 3 |
| A23 nửa dưới, 384 × 402 thanh dưới 48 | 0 | 0 | 2 · 2 · 3 · 3 · 2 | 3 · 3 · 16 · 16 · 3 |
| A23 chia đôi ngang 400 × 384 thanh 24 | 0 | 0 · 0 · 0 · 0 · 1 | 0 | 34 · 34 · 34 · 34 · 45 |
| A23 chia đôi ngang 392 × 360 | 0 | 0 · 0 · 0 · 0 · 2 | 0 | 43 · 43 · 43 · 43 · 55 |
| 390 × 422 thanh trên 24 | 0 | 0 | 0 · 0 · 0 · 0 · 2 | 3 |
| 390 × 422 thanh dưới 34 | 0 | 0 | 2 | 3 |
| 393 × 426 thanh trên 24 hoặc dưới 24 | 0 | 0 | 0 · 0 · 0 · 0 · 1 | 2 · 3 · 3 · 3 · 3 |
| 393 × 426 thanh dưới 48 | 0 | 0 | 2 · 2 · 0 · 0 · 2 | 3 |
| 412 × 457 thanh trên 24 | 0 | 0 | 0 | 2 |
| 412 × 457 thanh dưới 48 | 0 | 0 | 0 | 2 · 2 · 2 · 2 · 3 |
| 360 × 400 thanh trên 24 | 0 | 0 | 2 | 3 · 3 · 3 · 3 · 4 |
| 360 × 400 thanh dưới 48 | 0 | 0 | 2 | 3 · 3 · 24 · 24 · 4 |
| 360 × 390 thanh trên 24 | 0 | 0 | 2 | 3 · 3 · 3 · 3 · 4 |
| 360 × 390 thanh dưới 48 | **2** | 0 | 2 · 2 · 3 · 3 · 2 | 24 · 24 · 24 · 24 · 27 |
| 360 × 380 thanh dưới 48 | **2** | 0 | 3 · 3 · 3 · 3 · 4 | 24 · 24 · 66 · 66 · 27 |
| 384 × 400 thanh dưới 48 | **1 · 1 · 1 · 1 · 2** | 0 | 2 · 2 · 3 · 3 · 2 | 3 · 16 · 16 · 16 · 21 |
| 400 × 360 thanh (24, 16) | 0 | **1 · 1 · 1 · 1 · 2** | 0 | 34 · 34 · 34 · 34 · 45 |
| 376 × 360 thanh trên 24 | **0 · 0 · 2 · 2 · 0** | **2** | 0 | 64 · 64 · 64 · 64 · 77 |
| 384 × 380 thanh trên 27 | 0 | **2** | 0 | 50 · 50 · 51 · 51 · 66 |

**Mức cuối của tên** ở màn ngang ở đợt 17 vẫn là 12 theo đơn vị logic như các đợt trước; từ đợt 18 là 14 nhìn thấy ở mọi
cỡ chữ (VLN-17 giữ tên ngang không dưới 14; từ đợt 20 VLN-17 đòi tên dọc từ 17 ở mọi cửa sổ, mục 17.16). **Trong 38 cửa sổ đã đo ở đợt này, các cửa sổ còn có tên ngắn** (in đậm ở
trên): 360 × 390 và 360 × 380 thanh dưới 48 (2 tên cắt), 384 × 400 thanh dưới 48 (1 tên cắt, chữ đậm 2), 376 × 360 (2 tên dưới
17, ở 1,35 và 2 bị cắt), 384 × 380 (2 tên dưới 17), 400 × 360 (1 tên dưới 17, chữ đậm 2), và hai nửa A23 chia đôi ngang chỉ khi
bật chữ đậm: 400 × 384 (1 tên) và 392 × 360 (2 tên). *(Đợt 18 sửa: đây không
phải danh sách đủ. Bản soát `8063777428` tìm thêm cửa sổ có tên ngắn ngoài 38 cửa sổ này, kể cả cửa sổ có bàn không tên từ
72 dp; xem mục 17.14.)*

**Các cửa sổ khác** trong VLN-17 (số của đợt 17): không tên nào bị cắt hay dưới 17 ở cả năm cách đo. A23 dọc (384 ×
729 và 384 × 856 có thanh) và ngang (784,7 × 359,8) giữ dòng chủ đề và hàng nhãn ở mọi tên, kể cả chữ 0,85. Dòng chủ đề mất ở
533 × 320 có thanh (2 tên), 568 × 320 có thanh (1 · 1 · 2 · 2 · 2), A23 chia đôi ngang 424 × 384 có thanh (27, chữ đậm 31),
457 × 412 có thanh (14, chữ đậm 17), 433 × 412 (19 · 19 · 21 · 21 · 27) và 426 × 393 có thanh
(25, chữ đậm 31). 320 × 533 và 320 × 568/569 có thanh không mất gì.

**Điều anh nên biết:**
- Ở cửa sổ có bàn gần 0, game không chơi được dù tên đủ. Có nên chơi ở cửa sổ chia đôi dọc hay không
  là việc thiết kế; em không tự đổi.
- Theo mã, khi bàn bằng 0 thì khay cũng không vẽ mảnh nào (mảnh trong khay vẽ theo cỡ ô của bàn, `VintageTrayPainter`); bàn
  còn trên 0 thì khay vẫn vẽ. Không test nào ghim.
- Bước tên lấy chỗ bên phải chỉ chạy khi các bước trước vẫn chưa đủ. Khi đó
  khối tên lệch sang phải so với giữa màn, vì bên trái vẫn là nút menu. *Từ 29/12/2026 nút menu ở bên phải, nên bước này lấy
  chỗ bên trái và khối tên lệch sang trái (mục 18).*

**Đo cỡ thật của hai nửa A23 khi chia đôi** (chưa ai đo; các cỡ ở trên là ước): cài bản debug có công tắc trên A23, mở chia
đôi màn hình, rồi đọc cỡ cửa sổ và khoảng thanh hệ thống, bằng một trong hai cách. (a) Flutter DevTools, thẻ Inspector: chọn
`MediaQuery`, đọc `size` và `padding` (đơn vị dp, đúng thứ layout dùng). (b) `adb shell dumpsys window windows`: khung của cửa
sổ game tính bằng px; chia cho mật độ (`adb shell wm density`, ví dụ 450 dpi là 2,8125) ra dp; thanh trạng thái và thanh điều
hướng đọc ở `dumpsys window` phần insets. Cần đo cả hai nửa, cả hai chiều, và với thanh điều hướng kiểu nút lẫn kiểu cử chỉ.
Có số thật thì thêm đúng cỡ đó vào VLN-17.

**Test:** khoá test 189 dòng, đổi dòng của `vintage_long_name_test.dart` và `vintage_test_harness.dart`. VLN-17 lúc đó (đợt 17) 38 cửa sổ, mỗi cửa sổ năm cách đo (chữ 0,85, 1, 1,35, 2 và
chữ đậm) với bảng số đo; VLN-21 mới (12 ca); VLN-20 có giới hạn trên. Không đổi test có từ trước PR.

**Chưa kiểm được:** máy thật (A23 chia đôi, chữ máy to, chữ đậm, chữ máy 0,85); cỡ thật của các nửa chia đôi; TalkBack với
hai nút không nhãn.

### 17.14 Đợt 18: sửa theo bản soát `8063777428` (head `996fe3b9`)

*Đợt 24 thêm, đợt 27 sửa:* số tên ở các bảng của mục này là số VLN-17 ghim ở `2558366` (đợt 18), đo bằng phông của game;
chưa chạy trên máy. VLN-17 giữ các số làm mức trên, không so bằng. Ở head bảng `measured` của VLN-17 đã khác: ví dụ 360 × 380,
360 × 390, 384 × 400 và 360 × 375 thanh dưới 48 nay không tên nào bị cắt.

Nguồn: bản soát `8063777428` của phòng Game design (CHỈNH, 11 điểm PR205F-01 tới 11; số cửa sổ của soát viên tính từ code,
không chạy trên máy). Câu trả lời của người dùng, ghi nhận ở issue #2 `8064528592` (25/12/2026) và `8065008296`: (1) hộp hỏi lại khi bấm Restart giữ hai dòng "Keep Playing" và "Restart", cho cả #205 và #208; (2) cửa sổ chia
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
| PR205F-04 | Đúng. Sửa ở code: ở màn ngang, khi bàn đã ở sàn 40% mà tên dài vẫn thiếu chỗ ở 17 kể cả khi bỏ các dòng dưới tên, hai khe hai bên bàn khép từ 13 xuống 6 dp, và cột tên chạy từ 4 dp dưới nút menu tới đáy vùng an toàn (trước là 12 dưới nút và 8 trên đáy). Bàn không nhỏ thêm. Bước này chỉ chạy khi cần: ở A23 ngang và 640 × 360 khe vẫn 13 (VLN-22). Câu 3: mức cuối của tên ngang nay là cỡ hiện ra như 14 ở mọi cỡ chữ máy; trước là 12 theo đơn vị logic, hiện 10,2 ở chữ 0,85 và 16,2 ở chữ 1,35 và 2, nên ở 1,35 và 2 tên bị cắt thay vì nhỏ thêm (VLN-23). Câu 2: VLN-17 miễn cửa sổ chiếm tối đa 35% màn gốc theo diện tích, với bảng màn gốc trong test. VLN-17 thêm 16 cửa sổ, nay 54 (kể cả A23 dọc, dọc có thanh và ngang). |
| PR205F-05 | Sửa dòng đầu tài liệu (không còn "Không contract nào bị sửa"), dòng tệp ở mục 2 (contract và `ci.yml` đổi trong hai commit của phòng build), bốn chỗ dẫn erratum nháp `8009080238` (nay dẫn erratum của phòng build ở `fbabf61`, chờ soát và §0), và dòng D-07, D-10 ở bảng mục 17.13 (ghi đúng hai commit `fbabf61` và `996fe3b`). |
| PR205F-06 | VLN-17 kiểm mọi tên không đè nút menu, tấm nền, Preview, huy hiệu, Hint và khay, ở cả 54 cửa sổ của đợt 18 (từ đợt 20 là 67, mục 17.16) và năm cách đo. Ở 360 × 375 thanh dưới 48 với chữ to, cửa sổ quá thấp cho cả thanh trên, hàng nút và khay: nay vùng tên dừng ở mép trên hàng nút, và khi thiếu chỗ thì hàng nhãn dưới Preview và Hint nhường như ở các cửa sổ nhỏ khác (lúc đợt 18, ở đó 24 tên mất nhãn). VLN-03 nay bắt buộc 640 × 360 (chữ 1 và 1,35) và 360 × 640 (chữ 1,35) không có tên bị cắt hay dưới 17, kể cả khi bàn ở sàn. |
| PR205F-08 | Bảng mục 3 dẫn contract theo số mục (§), không theo số dòng; lúc đó không còn chỗ nào dẫn `PLAY-1.md` hay `MENU-1.md` theo dòng. Phần đầu tài liệu ghi ở đợt 9 và đợt 10 rằng đợt 13 đã thay thanh trên và hộp ba dòng, và ghi câu 1 (hai dòng). |
| PR205F-09 | Chú thích sàn 40% ở `vintage_layout.dart` dẫn `8050884949` mục 2; câu "down to [nameBoardGive]" nay nói bàn nhường tối đa sáu phần mười và giữ bốn phần mười. Mục 16.3 của tài liệu sửa nguồn như vậy. Khoá test tính lại cho `vintage_long_name_test.dart`. |
| PR205F-10 | Mô tả PR, đoạn đợt 15: dẫn ghi nhận `8052005632` cho câu trả lời của đợt 15, không trích lời chat. |
| 360 × 380 thanh dưới 48 | Đúng theo code, chưa xác minh đầy đủ: khi bàn bằng 0 mà tên ngắn, tấm nền rỗng 12 dp vẫn được vẽ và chồng lên huy hiệu (bản soát `8063777428` ghi điều này là ghi nhận chưa xác minh đầy đủ, tính từ code, và ghi `586b21e7` cũng vậy). Nay bàn bằng 0 thì không vẽ tấm nền. VLN-24 kiểm ở cửa sổ này (chữ 1 và 1,35) với ba tên: Niagara, Pantheon (`_pantheon`) và The Oxbow (`_oxbow`). Chưa thử trên máy thật. |
| PR205F-01, 02, 03, 07, 11 | 01 tới 03 là erratum của phòng build, đẩy lên trên sau lần này; em không sửa contract. 07 xử lý khi gộp squash, 11 để nguyên (câu 4). |

**Các cửa sổ của PR205F-04.** Màn gốc và kiểu chia là em ước theo cỡ cửa sổ, chưa đo trên máy. Số lấy trong test, cả 125 tên, chữ máy
0,85 · 1 · 1,35 · 2 và chữ đậm ở chữ 1. *Đợt 21 sửa: phần chiếm ở ba dòng một phần ba nay ghi không tính thanh
(`8075652330` câu 1); đợt 18 ghi tính cả thanh (34,2%, 34,1%, 34,2%). Bảng tính lại ở mục 17.15.*

| Cửa sổ | Màn gốc, phần chiếm (diện tích) | Ở `996fe3b` | Đợt 18 |
|---|---|---|---|
| 412 × 313 thanh trên 24 | một phần ba của 412 × 915, 34,3% không tính thanh: chia không đều, được miễn | hai tên Hokusai bị cắt ở 1,35 và 2 (`8063777428`) | đủ, từ 17 ở bốn cỡ chữ; chữ đậm: hai tên dưới 17, đủ |
| 411,43 × 312 thanh trên 24 | một phần ba của 411,43 × 914,29, 34,2% không tính thanh: chia không đều, được miễn | như 412 × 313 (`8063777428`) | như 412 × 313 |
| 428 × 317 thanh (24, 16) | một phần ba của 428 × 926, 31,3% không tính thanh: chia không đều, được miễn | hai tên hiện 16 (`8063777428`) | đủ, từ 17 ở cả năm cách đo |
| 415 × 360 thanh (24, 16) | nửa của 360 × 830 nằm ngang, 50%: chia đôi, giữ luật | hai tên hiện 16 (`8063777428`) | đủ, từ 17 ở cả năm cách đo |
| 360 × 375 | nửa của 360 × 750 dọc, 50%: chia đôi; bàn dưới 72 dp nên được miễn | soát viên ghi cắt 2 | không thanh và thanh trên 24: đủ; thanh dưới 48: cắt 2, chữ đậm 3 |
| 385 × 360 | nửa của 360 × 770 nằm ngang, 50%: chia đôi; bàn dưới 72 dp nên được miễn | hai tên hiện 16 (`8063777428`) | đủ, từ 17 ở cả năm cách đo |

Kiểm thêm trong test theo ghi nhận `8064528592`: phần hai phần ba của 412 × 915 (412 × 598, thanh trên 24 hoặc thanh dưới 48) và
của A23 384 × 856 (384 × 559, thanh trên 27 hoặc dưới 48): mọi tên đủ, từ 17, không mất dòng chủ đề hay hàng nhãn. *Đợt 21
ghi chú: đợt 18 ghi hai phần này 65,4% và 65,3%, tính cả thanh; không tính thanh thì từ 65% tới 69%, vẫn giữ luật.* Phần một
phần ba của A23 (384 × 293 thanh trên 27, 34,1% không tính thanh, đợt 18 ghi 34,2% tính thanh): được miễn; hai tên dưới 17, không tên nào bị cắt.

**Cửa sổ được miễn** (bàn không tên dưới 72 dp, hoặc chiếm tối đa 35% màn; trừ nửa dưới A23 khi chia đôi dọc, ở bảng
cửa sổ giữ luật bên dưới). (*Đợt 19: tỉ lệ nay tính không gồm thanh của máy; tính lại ở mục 17.15, danh sách không đổi.*) Mỗi ô là số tên, theo thứ tự chữ 0,85 · 1 · 1,35 ·
2 · chữ đậm ở chữ 1; một số là cả năm như nhau. Cỡ các nửa chia đôi là em ước theo thanh hệ thống, chưa đo trên máy.

| Cửa sổ | Bị cắt | Dưới 17 | Mất nhãn | Mất dòng chủ đề |
|---|---|---|---|---|
| A23 chia đôi, 384 × 428 không thanh | 0 | 0 | 0 · 0 · 0 · 0 · 2 | 2 |
| A23 chia đôi, 384 × 428 thanh trên 27 | 0 | 0 | 0 · 0 · 0 · 0 · 2 | 2 · 2 · 3 · 3 · 2 |
| A23 chia đôi, 384 × 412 không thanh | 0 | 0 | 0 · 0 · 0 · 0 · 2 | 2 · 2 · 3 · 3 · 2 |
| A23 chia đôi, 384 × 412 thanh trên 27 | 0 | 0 | 2 | 3 |
| A23 chia đôi, 400 × 384 thanh trên 24 | 0 | 0 | 0 | 27 · 27 · 27 · 27 · 31 |
| A23 chia đôi, 392 × 360 không thanh | 0 | 0 | 0 | 31 · 31 · 31 · 31 · 34 |
| 390 × 422 thanh trên 24 | 0 | 0 | 0 · 0 · 0 · 0 · 2 | 3 |
| 390 × 422 thanh dưới 34 | 0 | 0 | 2 | 3 |
| 393 × 426 thanh trên 24 | 0 | 0 | 0 · 0 · 0 · 0 · 1 | 2 · 3 · 3 · 3 · 3 |
| 393 × 426 thanh dưới 24 | 0 | 0 | 0 · 0 · 0 · 0 · 1 | 2 · 3 · 3 · 3 · 3 |
| 393 × 426 thanh dưới 48 | 0 | 0 | 2 · 2 · 0 · 0 · 2 | 3 |
| 412 × 457 thanh trên 24 | 0 | 0 | 0 | 2 |
| 412 × 457 thanh dưới 48 | 0 | 0 | 0 | 2 · 2 · 2 · 2 · 3 |
| 360 × 400 thanh trên 24 | 0 | 0 | 2 | 3 · 3 · 3 · 3 · 4 |
| 360 × 400 thanh dưới 48 | 0 | 0 | 2 | 3 · 3 · 24 · 24 · 4 |
| 360 × 390 thanh trên 24 | 0 | 0 | 2 | 3 · 3 · 3 · 3 · 4 |
| 360 × 390 thanh dưới 48 | **2** | 0 | 2 · 2 · 3 · 3 · 2 | 24 · 24 · 24 · 24 · 27 |
| 360 × 380 thanh dưới 48 | **2** | 0 | 3 · 3 · 3 · 3 · 4 | 24 · 24 · 66 · 66 · 27 |
| 384 × 400 thanh dưới 48 | **1 · 1 · 1 · 1 · 2** | 0 | 2 · 2 · 3 · 3 · 2 | 3 · 16 · 16 · 16 · 21 |
| 400 × 360 thanh (24, 16) | 0 | 0 | 0 | 27 · 27 · 27 · 27 · 31 |
| 376 × 360 thanh trên 24 | 0 | **0 · 0 · 0 · 0 · 1** | 0 | 35 · 35 · 35 · 35 · 45 |
| 384 × 380 thanh trên 27 | 0 | 0 | 0 | 34 · 34 · 35 · 35 · 38 |
| một phần ba, 412 × 313 thanh trên 24 | 0 | **0 · 0 · 0 · 0 · 2** | 0 | 21 · 21 · 23 · 23 · 29 |
| một phần ba, 411,43 × 312 thanh trên 24 | 0 | **0 · 0 · 0 · 0 · 2** | 0 | 21 · 21 · 23 · 23 · 29 |
| một phần ba, 428 × 317 thanh (24, 16) | 0 | 0 | 0 | 17 · 17 · 17 · 17 · 21 |
| 360 × 375 không thanh | 0 | 0 | 2 | 3 · 3 · 3 · 3 · 4 |
| 360 × 375 thanh trên 24 | 0 | 0 | 2 | 3 · 3 · 24 · 24 · 4 |
| 360 × 375 thanh dưới 48 | **2 · 2 · 2 · 2 · 3** | 0 | 3 · 3 · 24 · 24 · 4 | 24 · 24 · 66 · 66 · 27 |
| 385 × 360 không thanh | 0 | 0 | 0 | 34 · 34 · 35 · 35 · 38 |
| 385 × 360 thanh (24, 16) | 0 | 0 | 0 | 35 · 35 · 36 · 36 · 39 |
| một phần ba, 384 × 293 thanh trên 27 | 0 | **2** | 0 | 40 · 44 · 44 · 44 · 46 |

Ở các cửa sổ ngang được miễn (A23 400 × 384 và 392 × 360, 400 × 360, 376 × 360, 384 × 380, 385 × 360, ba cửa sổ một phần
ba và 384 × 293), không tên nào bị cắt ở cả năm cách đo; trước đợt này, 376 × 360 cắt 2 tên ở chữ 1,35 và 2. Ở đợt 18, tên bị cắt chỉ
còn ở bốn cửa sổ dọc: 360 × 390, 360 × 380 và 360 × 375 thanh dưới 48 (2 tên, chữ đậm ở 360 × 375: 3)
và 384 × 400 thanh dưới 48 (1, chữ đậm 2). Màn dọc không đổi theo câu 3: tên dọc không nhỏ dưới 17, và khi bàn bằng 0 mà vẫn
thiếu chỗ thì tên bị cắt. *Ở head cả bốn cửa sổ đó không còn tên nào bị cắt (bảng `measured` của VLN-17).*

**Cửa sổ giữ luật** (bàn không tên từ 72 dp, chiếm hơn 35% màn; và nửa dưới A23 khi chia đôi dọc dù bàn dưới 72 dp, theo
`8058922266` mục 3: tên hiện đủ): không tên nào bị cắt hay dưới 17, không tên nào đè nút hay bàn, ở cả năm cách đo.
(*Đợt 19 sửa: bốn cửa sổ nửa dưới A23 trước nằm nhầm ở bảng được miễn, PR205H-01; test VLN-17 vẫn kiểm chúng giữ luật;
người dùng xác nhận nửa dưới A23 không được miễn, ghi nhận `8075652330` câu 4.*)
Ở nửa dưới A23 tên mất hàng nhãn và dòng chủ đề như bảng; ở các cửa sổ khác trong bảng chỉ dòng chủ đề mất; còn lại (A23 dọc, dọc có thanh và ngang; 320 × 533,
320 × 568 và 320 × 569 có thanh; bốn cửa sổ hai phần ba) không mất gì.

| Cửa sổ | Bị cắt | Dưới 17 | Mất nhãn | Mất dòng chủ đề |
|---|---|---|---|---|
| A23 chia đôi, 384 × 428 thanh dưới 48 | 0 | 0 | 2 | 3 · 3 · 16 · 16 · 3 |
| A23 chia đôi, 384 × 423 thanh dưới 48 | 0 | 0 | 2 · 2 · 0 · 0 · 2 | 3 |
| A23 chia đôi, 384 × 411 thanh dưới 48 | 0 | 0 | 2 | 3 |
| A23 chia đôi, 384 × 402 thanh dưới 48 | 0 | 0 | 2 · 2 · 3 · 3 · 2 | 3 · 3 · 16 · 16 · 3 |
| 533 × 320 thanh trên 24, trái 48 | 0 | 0 | 0 | 2 |
| 568 × 320 thanh trên 24, trái 48 | 0 | 0 | 0 | 1 · 1 · 2 · 2 · 2 |
| A23 chia đôi, 424 × 384 thanh (24, 16) | 0 | 0 | 0 | 16 · 16 · 17 · 17 · 20 |
| 457 × 412 thanh (24, 16) | 0 | 0 | 0 | 7 · 7 · 7 · 7 · 14 |
| 433 × 412 thanh trên 24 | 0 | 0 | 0 | 14 · 14 · 16 · 16 · 18 |
| 426 × 393 thanh (24, 16) | 0 | 0 | 0 | 16 · 16 · 16 · 16 · 20 |
| 415 × 360 thanh (24, 16) | 0 | 0 | 0 | 21 · 21 · 21 · 21 · 26 |
| 420 × 360 thanh (24, 16) | 0 | 0 | 0 | 19 · 19 · 19 · 19 · 24 |
| 425 × 360 thanh trên 24 | 0 | 0 | 0 | 17 · 17 · 17 · 17 · 21 |

**Sàn 14 chỉ trong cửa sổ được miễn** (*tiêu đề của đợt 18; từ đợt 19 thêm hai tên Hokusai ở màn ngang, xem ghi chú cuối
đoạn*)**:** em chọn cách test chứng minh, không thêm điều kiện trong code. Code không biết cửa sổ
nào là chia không đều (máy không báo điều đó). Mức 14 là bước cuối cùng, sau khi bàn đã ở sàn, dòng dưới tên đã bỏ và hai
khe quanh bàn đã khép. VLN-17 kiểm ở mọi cửa sổ không được miễn trong các cửa sổ đo (54 ở đợt 18), ở cả năm cách đo,
rằng mọi tên đủ và từ 17, nên ở những cửa sổ đó không tên nào tới bước 14. Cửa sổ ngoài các cửa sổ đo thì chưa đo. *Ghi chú đợt 20: từ đợt 19
còn luật (3) (`8075652330` câu 2): ở màn ngang, cửa sổ trên một phần ba mà bàn không tên từ 72 dp, khi bàn đã ở sàn 40% và
hai khe đã khép, hai tên Hokusai được ở 14 tới 16, tên vẫn đủ. Nay VLN-17 có 67 cửa sổ; tên dưới 17 ở cửa sổ không được miễn
chỉ là hai tên Hokusai (VLN-17, VLN-25). Xem mục 17.15 và 17.16.*

**Điều anh nên biết:**
- Ở màn ngang, khi bước khe 6 dp chạy, bàn sát cột tên và khay hơn (6 dp thay vì 13). Chỉ xảy ra với tên dài ở cửa sổ ngang
  hẹp; em chưa xem trên máy thật.
- Ở cửa sổ dọc quá thấp cho cả thanh trên, hàng nút và khay (360 × 375 thanh dưới 48, chữ to), vùng tên nay ngắn hơn thanh
  trên 52 dp; lúc đợt 18 hai tên vẫn bị cắt (chữ đậm: 3), như ở các cửa sổ dọc khác (bảng trên). (*Đợt 19 sửa: trước ghi "tên vẫn đủ", trái bảng.*)
  *Ở head không còn tên nào bị cắt ở cửa sổ này (bảng `measured` của VLN-17).*

**Test:** khoá test 189 dòng, đổi dòng của `vintage_long_name_test.dart`. VLN-17 lúc đó (đợt 18) 54 cửa sổ, mỗi cửa sổ năm cách đo, kiểm thêm tên không đè
nút và bàn, và tên ngang không dưới 14; VLN-22 (khe 6 dp, 4 ca), VLN-23 (mức 14, 4 ca), VLN-24 (không tấm nền rỗng, tên trên
hàng nút, 3 ca) mới. Không đổi test có từ trước PR.

**Chưa kiểm được:** máy thật (A23 chia đôi và chia ba, chữ máy to, chữ đậm, khe 6 dp); cỡ thật của các cửa sổ chia; TalkBack.

### 17.15 Đợt 19: sửa theo bản soát `8068785690` (head `83ae8f45`) và hai bản soát sau

Phòng build sửa PR205G-02, 03, 07 và các điểm H, J, L (erratum PLAY-1 §2.20 và MENU-1 §3; các commit `0757e7e4`,
`c57fae41`, `e0a18d4d` và sau). Phần của phòng Duet:

| Điểm | Đã làm |
|---|---|
| PR205G-01 | Đúng. Theo câu trả lời cho hai gợi ý ở câu hỏi 1 và 2 của bản soát (ghi nhận `8075652330` câu 1 và 2): (1) mức 35% tính không gồm thanh của máy, tức phần cửa sổ trừ thanh của nó chia cho màn hình trừ thanh của máy; (2) ở màn ngang, phần màn lớn hơn một phần ba mà bàn không tên từ 72 dp, khi bàn đã ở sàn 40% và hai khe đã khép, tên được nhỏ dưới 17, tới 14 nhìn thấy, nhưng vẫn đủ, không bị cắt; bàn không nhỏ dưới 40%. Màn dọc giữ 17. Code xếp màn không đổi (bước khe và mức 14 đã có từ đợt 18); đổi ở VLN-17 và chú thích. |
| PR205G-04 | Năm chú thích nay dẫn `8064528592` (câu trả lời), không dẫn `8063777428` (bản soát); cách đo theo diện tích dẫn `8065081303`. |
| PR205G-05 | Sửa chú thích VLN-23 (trước nói không tên nào trong VLN-17 cần mức 14) và chú thích VLN-17 (chỉ đúng với các cửa sổ có trong danh sách); thêm chú thích cho `landscapeNameBareWidth`; chú thích VLN-01 bỏ luật một dòng cũ (bản soát `8071284481`). |
| PR205G-06 | Sửa các dòng tài liệu soát viên nêu: nguồn sàn 40% chỉ còn `8050884949` mục 2; bỏ "mọi cửa sổ 411 tới 460"; "danh sách đủ" thành danh sách các cửa sổ đã đo; 360 × 375 thanh dưới 48 vẫn cắt 2 tên, không phải "tên vẫn đủ"; erratum dẫn cả các commit sửa sau `fbabf61`; mô tả PR theo head mới. |
| PR205H-01 (phần tài liệu) | Bảng 17.14: bốn cửa sổ nửa dưới A23 chuyển sang bảng giữ luật. |

**Câu 1, cách tính** (`8075652330` câu 1): một phần ba = (rộng − thanh trái, phải) × (cao − thanh trên, dưới) của cửa sổ,
chia cho cùng phép tính của màn hình với thanh của máy, tối đa 35%. Thanh được trừ ở cửa sổ là thanh tên cửa sổ trong VLN-17
nêu: "bar" là thanh trạng thái ở trên, 24 dp (A23: 27); "nav" là thanh điều hướng ở dưới, 48 dp (trừ khi cửa sổ trong test ghi số khác,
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

Các cửa sổ khác ở bảng được miễn của mục 17.14 được miễn vì lúc đợt 19 bàn không tên dưới 72 dp (VLN-17), không vì tỉ lệ; các cửa sổ ở bảng giữ
luật là nửa màn, toàn màn, hai phần ba hay nửa dưới A23, không cửa sổ nào xuống tới 35% khi bỏ thanh. Vì vậy cả hai danh
sách của mục 17.14 không đổi.

**Cửa sổ mới trong VLN-17** (số tên, theo thứ tự chữ 0,85 · 1 · 1,35 · 2 · chữ đậm; cột "Tỉ lệ" không gồm thanh, cột
"Tính cả thanh" theo cách của đợt 18):

| Cửa sổ | Tỉ lệ | Tính cả thanh | Loại | Bị cắt | Dưới 17 |
|---|---|---|---|---|---|
| 412 × 324 thanh dưới 48 | 32,7% | 35,4% | một phần ba, được miễn | 0 | 1 · 1 · 1 · 1 · 2 |
| 412 × 321 thanh trên 24 | 35,2% | 35,1% | trên một phần ba | 0 | 0 · 0 · 0 · 0 · 2 |
| 412 × 345 thanh dưới 48 | 35,2% | 37,7% | trên một phần ba | 0 | 0 · 0 · 0 · 0 · 2 |
| 412 × 357 thanh dưới 48 | 36,7% | 39,0% | giữ luật | 0 | 0 |
| 411 × 268 không thanh | 40,7% | 36,7% | trên một phần ba, bàn ở sàn | 0 | 2 |
| 411 × 268 thanh trên 24 | 37,0% | 36,7% | trên một phần ba, bàn ở sàn | 0 | 2 |
| 411 × 256 thanh dưới 48 | 31,6% | 35,0% | một phần ba, được miễn | 1 · 1 · 1 · 1 · 2 | 3 |
| 411 × 300 thanh trên 24 | 41,9% | 41,0% | trên một phần ba, bàn ở sàn | 0 | 1 · 1 · 1 · 1 · 2 |
| 411 × 321 thanh dưới 48 | 41,4% | 43,9% | trên một phần ba | 0 | 1 · 1 · 1 · 1 · 2 |
| 360 × 293 thanh dưới 48 | 33,7% | 36,6% | một phần ba, được miễn | 2 | 3 · 3 · 3 · 3 · 4 |
| 337 × 412 thanh trên 24, phải 48 (máy nằm ngang, màn dọc) | 33,3% | 36,8% | một phần ba, được miễn | 0 · 0 · 0 · 0 · 2 | 0 |

Bốn cửa sổ được miễn mới (412 × 324 thanh dưới 48, 411 × 256 thanh dưới 48, 360 × 293 thanh dưới 48, 337 × 412) tính cả
thanh đều trên 35%; không tính thanh thì dưới 35%, nên được miễn theo `8075652330` câu 1 (360 × 293 còn được miễn vì bàn dưới 72 dp). *Ghi chú đợt 20: hai cột tỉ lệ thêm ở đợt 20.*

VLN-17 kiểm thêm: ở cửa sổ không được miễn, tên dưới 17 chỉ ở màn ngang, tên đủ, bàn ở sàn 40% và hai khe 6 dp
(`8075652330` câu 2); cửa sổ dọc trên 35% giữ đủ từ 17. Nửa dưới A23 vẫn giữ luật (`8075652330` câu 4). Khung truyện vẫn chọn
cỡ tên từ 21 xuống 18 mà không chữ nào bị gãy (`8075652330` câu 3; VLN-12), như code đã làm.

**Test:** khoá test 189 dòng, đổi dòng của `vintage_long_name_test.dart`. VLN-17 lúc đó (đợt 19) 65 cửa sổ, mỗi cửa sổ năm cách đo. Không đổi test có từ trước
PR.

**Chưa kiểm được:** máy thật (cỡ thật và thanh thật của các cửa sổ chia, chữ máy to, chữ đậm); TalkBack.

### 17.16 Đợt 20: sửa theo bản soát `8078602274` (head `4c83326`)

Phòng build sửa M-01 tới M-07 (dòng 3 của PLAY-1, commit `d86548f8`), rồi sửa dòng đó lần nữa theo `8079404084` (commit
`141a5a59`); em không sửa contract. Phần của phòng Duet: M-08 tới M-15. Người dùng trả lời Q1 tới Q4 (ghi ở `8079232870`) và bốn điểm còn chờ (ghi ở `8079404084`): luật (3) chỉ cho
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
| Khoá theo tên (`8079404084` câu 1, 2) | Test đọc tên của hai khoá từ `content/manifest.json` (`_hokusaiKeys`; phải ra đúng hai tên). VLN-17 kiểm từng tên: ở cửa sổ không được miễn, tên dưới 17 phải là một trong hai khoá, mọi tên khác đủ và từ 17. Lối thoát cũ "màn ngang không cắt" nay chỉ cho tối đa hai tên dưới 17 (hai khoá) và không tên nào bị cắt; tên dọc từ 17 ở mọi cửa sổ (`8080860426`). Bảng `measured` (67 cửa sổ × 5 cách đặt cỡ chữ): 24 cửa sổ tốt hơn bảng cũ (ít tên bị cắt hơn, ít nhãn hay dòng chủ đề phải bỏ hơn), không cửa sổ nào tệ hơn. Test cho máy đọc màn hình (hai nút giữ tên khi nhãn dưới Preview và Hint bỏ) dời từ nửa dưới A23 384 × 428 thanh dưới 48, nơi nhãn nay còn, sang 384 × 402 thanh dưới 48, nơi nhãn vẫn bỏ. |
| Câu 4 (`8079404084` câu 4) | Màn ngang: bàn bằng 0 thì không vẽ khung giấy, ở màn chơi và màn hoàn thành (`matRect` và `doneMatRect` bằng 0), như màn dọc. VLN-26 mới: quét bề rộng 300 tới 400 dp, ba chiều cao, ba kiểu thanh, và ba cửa sổ có thể gặp trên màn máy, dựng trong test (339 × 200; 330 × 200 thanh trên; 373 × 240 thanh trên và thanh trái 48). |
| Erratum | Em đọc dòng 3 của PLAY-1 ở `141a5a59`: luật (3) ghi hai khoá `landscapes_1_10` và `landscapes_1_13`; tên khác ở cửa sổ không được miễn không dưới 17 và không cắt, kể cả khi bàn ở sàn 40% và khe đã khép; mỗi máy ghi đủ hai thanh như VLN-17 (thanh trên 24 của A23 chia đôi cầm ngang là số ước); khi bàn bằng 0 không vẽ khung giấy, cả màn dọc và ngang. Code, test và tài liệu của đợt 20 khớp với dòng đó; dòng đó nói màn hoàn thành, code bỏ khung ở cả màn chơi. Dòng 3 chưa nói về năm chỗ đổi cỡ ở dưới, và còn ghi khung truyện cầm dọc của tablet lớn là 40% chiều cao: đợt 20 lệch câu đó (chỗ lệch 4 ở dưới). |

**Hai cửa sổ mới trong VLN-17** (số tên, theo thứ tự chữ 0,85 · 1 · 1,35 · 2 · chữ đậm):

| Cửa sổ | Tỉ lệ | Tính cả thanh | Loại | Bị cắt | Dưới 17 |
|---|---|---|---|---|---|
| 412 × 342 thanh dưới 48 | 294 / 843 = 34,9% | 37,4% | một phần ba, được miễn | 0 | 0 · 0 · 0 · 0 · 2 |
| 412 × 318 thanh trên 24 | 294 / 843 = 34,9% | 34,8% | một phần ba, được miễn | 0 | 0 · 0 · 0 · 0 · 2 |

**Năm chỗ đổi cỡ và các quyết sau đó** (`8080221222`; sáu trả lời ở `8080860426`; A tới E ở `8081170422`, lời người dùng ở
`8081298442`; mảnh hai bên mốc 600 ở `8081429069`; lời chat 26/12/2026, chưa phải §0; các chỗ lệch PLAY-1 kê ở `8080221430`
và `8080860666`). Số đích tính bằng hàm bố cục trên `4c83326`, chưa chạy trên máy.

| Chỗ | Code đợt 20 |
|---|---|
| 1. Cột tên màn ngang 100 thay 128 | Bàn vuông: cột 100; hai bậc cho cửa sổ hẹp (96 khi bàn dưới 280, 62 khi bàn dưới 240) giữ nguyên (`8080860426` điểm 7). Tên vẫn theo các luật đã chốt: đủ, từ 17, trừ hai khoá của luật (3). *Đợt 21: người dùng giữ hai trần 280 và 240 (và 311, 273 với bàn không vuông) sau bản soát `8084920012` điểm 1; dòng này vẫn đúng. Lý do ở mục 17.17.* |
| 2 và 5. Mảnh khay cầm dọc khi chiều cao ghìm bàn | Mảnh nhỏ lại vừa đủ cho bàn lấy hết chiều cao, không dưới `min(80, max(48, làm tròn lên của 0,75 × cỡ thường))` (`8081429069`; `8081170422` C và E). Đây là mức dưới, không phải cỡ cố định. Mức dưới khác "ba phần tư" chỉ ở cửa sổ có cỡ thường trên 106 (rộng 556 tới 599 khi cầm dọc là điện thoại), nên không có bậc nhảy ở mốc 600: 599 × 960 và 600 × 960 đều 564 không thanh, 512 có thanh trên 24 và dưới 48. Bàn đã rộng hết màn thì mảnh giữ cỡ. |
| 3. Cạnh ngắn từ 600, cầm ngang, ghép xong | Khung truyện rộng ít nhất 360 dp trước, tranh lấy phần còn lại, tới cỡ khung giấy lúc chơi (`8080860426` điểm 4 và 8; `8081170422` D). Tranh vẫn bên trái, khung truyện bên phải. Thay kiểu chia đôi chọn ngày 22/12. Điện thoại cầm ngang (640 × 360) không có khung 360. *Đợt 21: tranh tới cỡ lớn hơn giữa khung giấy lúc chơi và nửa chia đều; khung truyện giữ 360 trước (mục 17.17 điểm 2).* |
| 4. Cạnh ngắn từ 600, cầm dọc, ghép xong | Tranh bằng khung giấy lúc chơi; khung truyện là phần còn lại, cao `max(300, h − 12 − cao khung giấy lúc chơi)`; khi không đủ 300 thì khung giữ 300, tranh lấy phần còn lại (`8081170422` B). Bỏ hẳn 40% và 52% cho lớp này. Điện thoại giữ 52% và sàn 300 (`8080860426` điểm 5). *Đợt 21: 52% và 40% trở lại làm mức khung truyện được giữ khi tranh còn chỗ to thêm (phần dư trả cho tranh), để tranh không nhỏ hơn ở `4c83326`; tranh đã hết bề rộng thì khung truyện vẫn lấy phần còn lại và có thể cao hơn mức đó (mục 17.17).* |
| Tablet lớn cầm ngang: truyện cuộn | Người dùng chọn giữ tranh to (`8080860426` điểm 8): ở 1280 × 800, khung truyện hẹp lại (theo dáng bàn của từng tranh) nên sau Skip truyện dài cỡ 21 phải cuộn. Chữ truyện vẫn 21, tên 22 tới 26. Bấm Skip: truyện tới cuối, ba nút và dòng giờ chơi hiện trong khung nhìn và bấm được ngay; trước Skip có mũi tên báo còn chữ (VTS-01). |
| Lỗi bàn nhỏ cầm ngang | Mức cần là bàn lấy hết chỗ trống; cửa sổ rộng thêm thì bàn không nhỏ lại; bàn của tranh dọc lấy hết chiều cao trống; không dùng mốc ô 48 dp hay 40% cỡ gốc (`8080860426` điểm 1). Bàn không vuông nay dùng cùng hai bậc 96 và 62 với bàn vuông (bề rộng lấy số lớn nhất của `room − 100`, `min(room − 96, 311)`, `min(room − 62, 273)`; chiều cao lấy hết). Luật "không nhỏ lại" chỉ cho màn ngang (`8081170422` A). |
| Tên khi bàn ở sàn, làm lại | Lần đầu em sửa điểm này bằng cách cho bàn lấy lại chỗ của dòng chủ đề khi dòng đó bỏ. Cách làm lại: bàn giữ ở sàn như trước, và tên giữ cỡ nhỏ nhất của nó (đọc như 17) khi dòng chủ đề đã bỏ hay hai khe đã khép, không vẽ to hơn vào chỗ trống đó. Như vậy luật "tên nhỏ về 17 trước, rồi bàn mới nhường" đúng, và bàn không nhỏ lại khi cửa sổ rộng ra. |

**Các chữ chưa có định nghĩa, nay đã chốt** (lời chat, chưa phải §0):

- **Máy gập và tablet** (chỗ 2, 3, 4): cửa sổ có cạnh ngắn từ 600 dp, cầm dọc hay cầm ngang (`8081170422` D). Cầm dọc thì cạnh
  ngắn là bề rộng, nên khớp "rộng từ 600" của `8080860426` điểm 3. Có chỗ đọc chỗ 3 là "cửa sổ ngang rộng từ 600 dp"; cạnh
  ngắn là đúng, vì điện thoại cầm ngang cũng rộng hơn 600 (A23 784,7 × 359,8; 844 × 390; 915 × 412) mà phải giữ cách chia hôm
  nay. Lớp này gồm 673 × 841, 852 × 883, máy gập cầm ngang 841 × 673 và mọi tablet.
- **Chiều cao ghìm bàn** (chỗ 2, 5): với cỡ mảnh hôm nay, bàn thấp hơn bề rộng còn lại. Tính theo dáng tranh từ vuông tới 1,5
  (tranh dọc tính như tranh vuông), ở mọi cửa sổ cầm dọc, gồm cả hai nửa màn chia đôi.
- **Dáng ngắn** (chỗ 5): mọi điện thoại cầm dọc mà chiều cao ghìm bàn (`8080860426` điểm 2; 360 × 640 là ví dụ), nên đổi cả
  384 × 729, 411 × 731 và nửa dưới A23 chia đôi. A23 (384 × 856 có thanh) và 412 × 915 không
  đổi.
- **Một phần tư** (chỗ 5): làm tròn lên (`8081170422` E: 0,75 × 69 = 51,75 thành 52), không dưới 48, và mức dưới không trên 80
  (`8081429069`).
- **360** (chỗ 3): bề rộng khung truyện, chỉ ở cửa sổ cạnh ngắn từ 600 cầm ngang (`8081170422` D). Ở máy gập 841 × 673 khung
  truyện thắng.
- **Mức cần**: như dòng "Lỗi bàn nhỏ cầm ngang" ở bảng trên.
- **Điện thoại giữ 52%**: giữ sàn 300.

**Số trước và sau** (tính bằng hàm bố cục, chưa chạy trên máy; tranh vuông, 16 mảnh; trước là `141a5a59`, sau là đợt 20; "—" là không ghi):

| Cửa sổ (thanh) | Bàn | Mảnh khay |
|---|---|---|
| 360 × 640 (trên 24, dưới 48) | 217 → 242 | — |
| 411 × 731 (24, 48) | 291 → 319 | — |
| 384 × 729 | 350 → 356 | 69 → 65 |
| A23 384 × 856 (27, 48) | 356 | 69 |
| 599 × 960 và 600 × 960 | 509 → 564 | 116 → 80 |
| 599 × 960 và 600 × 960 (24, 48) | 457 → 512 | 116 → 80 |
| 768 × 1024 (24, 48) | 515 → 576 | 120 → 80 |
| 800 × 1280 (24, 48) | 771 → 772 | — |
| A23 784,7 × 359,8 | 329 | 56 |
| 1280 × 800 | 770 | 90 |

Ở 800 × 1280 bàn lấy hết bề rộng. Tính như bảng: 360 × 640 không thanh, bàn 269 → 294;
427 × 640: 246 → 275. 64 cửa sổ dọc ghim trong test, ba dáng tranh: không bàn nào nhỏ hơn ở
`4c83326` (VLS-03).

**Ô bàn ở máy nhỏ cầm ngang.** Ô nhỏ còn ở các cửa sổ nhỏ nhất, chủ yếu với tên dài, khi bàn ở sàn 40%
cho tên; đó là mức người dùng giữ (`8080860426` điểm 1: luật 40% khi tên dài giữ như cũ).

**Sàn 14 của tên ngang trong code không gắn với hai khoá** (`8080860426` nêu ở `vintage_play_screen.dart`): sàn đó phục vụ cả
cửa sổ được miễn, nơi mọi tên ngang được tới 14, và code không biết cửa sổ nào được miễn (cỡ màn sau một cửa sổ chia không có
trong code). Gắn sàn vào hai khoá thì tên khác trong cửa sổ được miễn sẽ bị cắt. Luật theo tên được giữ bằng test: VLN-17 kiểm
từng tên ở 67 cửa sổ, VLN-25 ở mốc 35%; một tên mới cần dưới 17 ở cửa sổ không được miễn sẽ làm VLN-17 đỏ, như `8079404084`
câu 2 muốn. Màn dọc không có sàn 14: VLN-17 nay đòi tên dọc từ 17 ở mọi cửa sổ (dòng 3 của PLAY-1: sàn 14 chỉ cho màn ngang).

**Chỗ lệch cho Paul** (theo `8080221430`, `8080860666`, `8081170422`; em không sửa contract):

1. Cột tên 100: PLAY-1 chưa có quy định cột tên; tài liệu cũ ghi cột không hẹp hơn mức tối thiểu đang có (128), mock vẽ 140.
2. Mảnh khay cầm dọc với mức dưới `min(80, max(48, làm tròn lên 0,75 × cỡ thường))` khi chiều cao ghìm bàn: lệch PLAY-1 dòng 17
   và 274 (§2.17 (B): thân mảnh không nhỏ hơn nền) và dòng 365 (quyết (a) ngày 21/12, `7907453012`: thiếu chỗ thì thân giữ nền,
   bàn nhận phần thiếu); 80 thấp hơn nền 92 của §2.12; dựa vào §0.4 (dòng 69 tới 71). *Ghi thêm ở đợt 27: từ `03ab232` (phòng build),
   PLAY-1 dòng 17, 274 và 365 có đoạn riêng cho màn vintage theo dòng B3, chờ soát và §0.* *Đợt 21 sửa: trước ghi "đề xuất, chờ
   Paul"; dòng 33 của PLAY-1 ghi Paul đã duyệt §0.4 ở comment `7839783342` (PR #177, 18/12/2026); tiêu đề "chờ
   Paul phán" ở dòng 69 là hồ sơ lúc soạn.* Ở điện thoại thấp và
   máy gập, cỡ mảnh còn tuỳ dáng tranh: tranh rộng lấy hết bề rộng thì cần mảnh nhường ít hơn.
3. Cạnh ngắn từ 600 cầm ngang, ghép xong: PLAY-1 chưa có quy định màn hoàn thành ngang; đổi kiểu chia đôi 22/12; khung truyện
   rộng ít nhất 360 dp và giữ trước tranh.
4. Cạnh ngắn từ 600 cầm dọc, ghép xong: dòng 3 của PLAY-1 ghi khung truyện cầm dọc của tablet lớn là 40% chiều cao (quyết
   `8055136060` mục 2); nay khung truyện là phần còn lại, sàn 300: 800 × 1280 có thanh còn 412 (34% chiều cao an toàn), 768 ×
   1024 còn 352; 52% của máy gập (tài liệu mục 17.8 và 17.11) cũng bỏ. (Đã sửa ở `112768a`: dòng 3 nay ghi khung truyện là
   phần còn lại, ít nhất 300 dp. Đợt 21: 52% và 40% còn là mức khung truyện được giữ khi tranh còn to thêm, mục 17.17 F-2.) Điện thoại 52% với sàn 300 chưa có trong PLAY-1.
5. Dòng 3 của PLAY-1 ghi luật cho tên khác "đã có trong mã và test ở bản Duet `1aba519`": ở head này luật đó có trong test
   (VLN-17 theo tên), không có trong code (đoạn trên). (Đã sửa ở `03ab232`.)

**Biết mà để sau** (số tính bằng hàm bố cục, chưa chạy trên máy; đợt 20 không sửa):

- 411 × 256 thanh dưới 48, giữa hai mũi tên khay còn ít chỗ.
- Khung truyện cầm ngang ở máy gập mở thấp hơn chỗ có (841 × 673, còn trống trên và dưới).
- Nét viền 1 dp vẽ ngoài `matRect`, cầm ngang lấn 1 dp vào thanh trên.
- Cầm dọc, bàn có thể nhỏ đi khi cửa sổ rộng ra (người dùng chấp nhận, `8081170422` A).

**Test đổi theo luật mới** (test của PR này; test có từ trước PR không đổi):

- VLS-01: số màn hoàn thành ở 1280 × 800; khung truyện cầm dọc: cửa sổ cạnh ngắn từ 600 là phần còn lại, sàn 300 (thêm 600 ×
  1400 có thanh, nơi khung truyện cao hơn 52%), điện thoại 52% như cũ.
- VLS-03 mới, 6 test: cầm ngang không bàn nào nhỏ lại khi cửa sổ rộng hay cao thêm (sáu dáng tranh, ba kiểu thanh); bàn cao lấy
  hết chiều cao còn trống; mảnh khay cầm dọc; tranh ghép xong to bằng khung giấy lúc chơi; 64 cửa sổ dọc đã ghim, ba dáng tranh,
  không bàn nào nhỏ hơn ở `4c83326` (số của `4c83326` ghi sẵn trong test); cao 960, rộng 556 tới 960, bàn dọc không nhỏ lại,
  599 và 600 đều 564 không thanh và 512 có thanh, mảnh 80 (từ 961 cửa sổ rộng hơn cao, xếp theo màn ngang).
- VRB-01: số gốc của bàn vuông ở 384 × 729, 1280 × 800 và 800 × 1280; ca bàn không vuông: khay và nút giữ chỗ, trừ khi chiều
  cao ghìm bàn vuông, khi đó tranh rộng cần mảnh nhường ít hơn (mảnh to hơn, đáy khay giữ).
- VTS-01: truyện ở 1280 × 800 nay có thể cuộn: test bấm Skip rồi kiểm truyện tới cuối, chữ 21, ba nút và dòng giờ chơi trong
  khung nhìn và bấm được; thêm test mũi tên báo còn chữ trước Skip (ở truyện dài nhất, 1280 × 800 không thanh).
- VLN-11: 960 × 600 tính tranh ghép xong theo luật chỗ 3.
- VLN-17: khoá theo tên; tên dọc từ 17 ở mọi cửa sổ; ở màn ngang, bàn ở sàn cho tên thì tên đọc tối đa 17; bảng số đo
  mới; test máy đọc màn hình dời cửa sổ (bảng trên).
- VLN-26 mới (bàn bằng 0, không khung giấy). VLN-27 mới: ba chiều cao, hai cỡ chữ, bốn tên dài nhất và một tên ngắn, bề rộng
  tới 1000 mỗi 3 dp: bàn ngang không nhỏ lại khi cửa sổ rộng ra.

### 17.17 Đợt 21: sửa F-1, F-2 và verdict `8084920012` trên head `64563a8`

F-1, F-2, F-3 là ba điểm nhẹ phòng Duet sửa ở đợt này (ghi ở message commit `66b9e85`). F-3 (cửa sổ rất nhỏ) giữ như
cũ: đó là cỡ cửa sổ đã miễn. Verdict `8084920012` (CHỈNH, 9 điểm) soát cùng head. Người dùng trả lời trong chat, ghi nhận ở `8084403456` (xếp sát khay) và
`8085413655` (giữ trần bàn ngang; xếp sát ở mọi máy gập mở và tablet; sửa giờ, địa danh và câu nêu xác nhận). Câu trả lời từng
điểm của Paul, người dùng chuyển lại trong chat, ghi nhận ở `8086189333`: điểm 4 nhận khung truyện cầm dọc ở máy gập và tablet
là phần còn lại, ít nhất 300; điểm 6 nhận khay xếp sát và mũi tên 70% bề rộng khay; điểm 11 nhận chung các chỗ lệch ở mục 3,
gồm cỡ bàn cầm ngang. Lời chat, chưa phải §0, chưa phải lời cho gộp.

| Điểm | Đã làm |
|---|---|
| F-2 | Cầm dọc ở máy gập và tablet (cạnh ngắn từ 600), tranh ghép xong bằng khung giấy lúc chơi (đợt 20, `8081170422` B), nên ở chỗ khung giấy lúc chơi nhỏ so với chiều cao, tranh ghép xong nhỏ hơn ở `4c83326` (tính bằng hàm bố cục, chưa chạy trên máy: ví dụ tranh `focal_crop` dáng 0,601 ở 702 × 1492, ảnh bên trong khung giấy: 514 × 856 còn 405 × 674). Sửa: khi tranh còn chỗ to thêm, khung truyện không giữ quá phần nó có ở `4c83326` (52%, tablet lớn 40%), phần dư trả cho tranh; tranh đã hết bề rộng thì khung truyện vẫn lấy phần còn lại, có thể cao hơn mức đó; ở chỗ còn lại vẫn theo luật đợt 20. Cầm ngang: điểm 2 làm tranh ghép xong hẹp đi ở một dải, ghi ở dòng điểm 2. Tranh lúc chơi to hơn nên viền giấy quanh tranh ghép xong mỏng hơn, còn ảnh bên trong to hơn. |
| F-1 | Cầm dọc, khi mảnh khay nhỏ hơn cỡ mảnh lấp đủ một phần ba khay (làm tròn xuống của một phần ba khay chia 1,54), ô của mỗi mảnh không rộng hơn làm tròn lên của 1,54 × cỡ mảnh. Gồm mảnh nhỏ lại vì chiều cao ghìm bàn (`8084403456`) và mảnh dừng ở trần 120 trên tablet và máy gập mở (`8085413655` mục 5). Luật: `slotWidth = core < floor(thirds / 1,54) ? min(thirds, ceil(core × 1,54)) : thirds`, `thirds = floor((inner − 12) / 3)`. Bàn và cỡ mảnh không đổi. Máy mà mảnh lấp đủ một phần ba khay giữ ba ô một hàng: A23 (384 × 856 có thanh), 412 × 915, 360 × 800, 600 × 1400 có thanh (ở đó xếp sát chỉ hẹp ô tối đa 1,5 và lòi một mẩu mảnh thứ tư). Kéo mảnh, mũi tên và thanh cuộn vẫn đúng với mảnh cuối thấy một phần: chạm vào phần thấy được thì nhấc mảnh lên được; phần khuất sau mép khay không nhận chạm; mũi tên đưa tới mảnh cuối thấy trọn, thanh cuộn tới cuối. |
| Số truyện phải cuộn | Số theo dáng thật của bàn từng tranh, tính bằng hàm bố cục (chưa chạy trên máy): 1280 × 800 có thanh 73 trên 125, không thanh 90 (mục 17.2). Ghi chú đầu `vintage_tablet_side_test.dart` chép lại các số này; không test nào tính chúng. Code không đổi. |

**Verdict `8084920012`, từng điểm:**

| Điểm | Đã làm |
|---|---|
| 1. Trần 280/240 và 311/273 | Giữ, theo `8085413655` mục 4 (thay quyết bỏ trần ở `8080860426`); mục 1 của verdict không còn là lỗi. Lý do: bỏ trần thì cột tên phải xuống 62 để bàn không nhỏ lại (lý do đầy đủ ở `8085413655` mục 4); bàn chỉ to thêm khoảng 30. Với trần, bàn ngang không bao giờ nhỏ lại khi cửa sổ rộng thêm, chỉ đứng yên một đoạn (ví dụ H = 300, bàn đứng ở 228 cho W từ 568 tới 600, như verdict tính). Dòng "1. Cột tên màn ngang 100 thay 128" ở mục 17.16 vẫn đúng; code có chú thích lý do ở chỗ trần. |
| 2. Khung truyện ngang dưới 360 | Sửa. Cầm ngang, cạnh ngắn từ 600: khung truyện giữ 360 trước, tranh lấy phần còn lại, tới cỡ lớn hơn giữa khung giấy lúc chơi và nửa chia đều; điện thoại giữ cách chia đôi. Tính bằng hàm bố cục, chưa chạy trên máy (test ghim 360): 700 × 600: khung 300 → 360, khung giấy tranh ghép xong 359 → 299; 800 × 600: 350 → 360, tranh 409 → 399; 841 × 673 và rộng hơn: không đổi. Tranh ghép xong hẹp đi chỉ ở dải này (cạnh ngắn từ 600, rộng tới khoảng 820). Test VLS cầm ngang đổi theo (dòng "Elsewhere on its side"): từ cạnh ngắn 600 khung truyện ≥ 360 và chạm mép phải vùng an toàn; điện thoại giữ cận chia đôi như cũ; 700 × 600 và 800 × 600 ghim 360. |
| 3. Lối thoát trong test tên | Bỏ `spared \|\| (device.landscape && cutMost == 0 && underMost <= 2)` ở VLN-17. Cửa sổ không được miễn: mọi tên kiểm từng tên (đủ; dưới 17 chỉ hai khoá `landscapes_1_10`, `landscapes_1_13`, ở màn ngang, bàn ở sàn 40%, khe đã khép). |
| 4. Chú thích tầng bố cục | `nameBoardGive` và chú thích khép khe nay nêu đúng hai khoá và nói code không phân biệt tên; luật theo tên do VLN-17 và VLN-25 giữ. |
| 5. Lời chat trích nguyên | Bỏ ở 12 chỗ (tài liệu 6, code 3, test 3); nay dẫn ghi nhận `7992793330`. |
| 6. Câu nêu xác nhận | Dòng 3: bản vẽ chốt James duyệt trong chat, chưa phải §0. Mục 7.3 (hai chỗ): comment `7974853417` ký tên Paul, đăng từ tài khoản chủ repo, không tính là §0. Mục 12 (PR nền): "nếu Paul duyệt thì gộp trước". |
| 7. Giờ kèm múi giờ, địa danh | Phần của tài liệu này: bỏ giờ kèm địa danh ở dòng nguồn mục 15. Phần PLAY-1 dòng 3 là tệp của phòng build, đã sạch ở `d943353`; đợt này đặt lên trên commit đó, dòng 3 giữ nguyên. |
| 8. Số cũ | Mục 17.13: ghi chú bảng cửa sổ dưới 72 dp là số của đợt 17. Mục 17.14: câu tỉ lệ một phần ba sửa sang cách không tính thanh, ghi cách cũ; câu (3) thêm ghi chú luật Hokusai; dòng PR205F-06 và đoạn "Sàn 14" ghi 54 cửa sổ là số đợt 18 (từ đợt 20 là 67: 64 cửa sổ nhỏ và 3 cửa sổ A23); ba dòng một phần ba và phần A23 ghi tỉ lệ không tính thanh; tiêu đề "Sàn 14" ghi là tiêu đề đợt 18. Các câu "VLN-17 nay N cửa sổ" ở đợt 16 tới 19 ghi "lúc đó". Mô tả PR: số 65 và 54 ghi rõ là số của đợt 19 và 18. |
| 9. Giới hạn chữ dòng | `vintage_tablet_side_test.dart`: chú thích vì sao sàn là 28 (từ đợt 20 tranh giữ cỡ, khung truyện có thể hẹp tới 360). |

**Khay cầm dọc** (tính bằng hàm bố cục, chưa chạy trên máy; 16 mảnh; ô trước → sau; số mảnh thấy một lúc trước → sau):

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

VTS-01 kiểm mũi tên báo còn chữ ở truyện dài nhất (1280 × 800 không thanh), và kiểm Skip ở cả 125 truyện: truyện tới cuối, dòng
giờ chơi và ba nút hiện trong khung nhìn và bấm được ngay. Người dùng chọn giữ tranh to (`8080860426` điểm 8); lựa chọn giữ nguyên trừ khi
người dùng đổi.

**Hai chỗ lệch PLAY-1 thêm vào mục 3** (bên điều phối chỉ ra; PLAY-1 tại `d943353`):

- **A7, cỡ bàn ngang:** PLAY-1 §2.3 ghi bàn vuông ngang `S = min(H − 16, 0,575 · W)` với H là body dưới AppBar, A23 288 theo
  §0.2(b); PLAY-1 dòng 33 ghi Paul duyệt §0.2 tới §0.4 ở comment `7839783342` (PR #177, 18/12/2026).
  Bàn vintage khác, có trần hay không: A23 cả màn nằm ngang 335, 640 × 360 là 267 (công thức với AppBar 56 ra 288). Chờ Paul phán.
- **B7, ô khay:** PLAY-1 §2.12 ghi `pitchW = max(48, pw + 12)`, §2.17(B) giữ công thức đó. Khay vintage dùng một phần ba khay, và
  từ đợt này làm tròn lên của 1,54 × cỡ mảnh ở máy gập mở, tablet và điện thoại dáng ngắn, khi mảnh nhỏ hơn cỡ mảnh lấp đủ một phần ba khay (dòng F-1). Chờ Paul phán. *Sửa câu của đợt 21 trước: em đã ghi "PLAY-1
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
   truyện: tranh đã hết bề rộng thì khung truyện vẫn lấy phần còn lại, có thể cao hơn mức đó. Điểm 4 của `8086189333` nhận luật đợt 20 ("phần còn lại, ít nhất 300"); mức này
   có sau câu trả lời đó, nên là chỗ lệch thêm. Ví dụ ở 800 × 1280 có thanh, 110 trên 125 tranh cho khung truyện cao hơn 40%
   (tính bằng hàm bố cục ở head, chưa chạy trên máy; `8087733528` mục 1 ghi 109, thiếu một tranh sát mức 40%, `maps_1_04`). Dòng 3 của PLAY-1 đã sửa cho khớp ở `0adaa69` (*đợt 23 sửa câu này*).
   *Đợt 22: Paul trả lời trong chat là nhận mức này (tranh ghép xong to hơn lúc chơi ở vài cửa sổ hiếm; câu 5 của `8087066075`); chưa phải §0.*
3. Trần bàn ngang 280/240 và 311/273 với bậc cột tên 96 và 62 (`8085413655` mục 4): bàn đứng yên một đoạn khi cửa sổ rộng thêm.
4. Khung truyện ngang từ cạnh ngắn 600 rộng ít nhất 360, giữ trước tranh (verdict điểm 2): tranh ghép xong hẹp đi ở dải rộng tới
   khoảng 820.
5. Cỡ bàn ngang (A7).

**Test mới và test đổi** (test của PR này; test có từ trước PR không đổi):

- VLS-02 mới: cầm dọc, mảnh nhỏ hơn cỡ mảnh lấp đủ một phần ba khay thì ô bằng làm tròn lên của 1,54 × cỡ mảnh và khay thấy hơn ba mảnh (600 ×
  960, 673 × 841, 852 × 883, 768 × 1024, 1024 × 1366, 360 × 640, 411 × 731, 800 × 1280 không thanh, 1200 × 1920 có thanh);
  mảnh lấp đủ một phần ba thì ba ô lấp đầy khay (A23, 412 × 915, 360 × 800, 600 × 1400).
- VLS-03 mới: cầm dọc ở máy gập và tablet, không tranh ghép xong nào nhỏ hơn ở `4c83326`: 17 cửa sổ (gần vuông, cao, và các
  tablet đã ghim), không thanh và thanh 24 và 48, tám tranh (`full` dáng 0,601, 0,8, 1,33, bàn dừng ở mức dài 1,5 lần nên tranh 0,601 chơi trên bàn 0,667; `focal_crop` dáng 0,601, 0,75, 1,33,
  2,42; chưa có ảnh), 272 dòng, số của `4c83326` ghi sẵn trong test.
- VTC-01 mới (`vintage_tray_close_test.dart`): 600 × 960, 768 × 1024 và 852 × 883, 36 mảnh: hơn ba mảnh thấy trọn, một mảnh thấy
  một phần; kéo từ phần khuất sau mép khay không nhấc gì; kéo từ phần thấy được thì đặt đúng ô; mũi tên tới cuối thì mảnh cuối
  thấy trọn và thanh cuộn tới cuối, rồi về đầu.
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
FS100-06 kiểm ván mới sau Restart và Play again có 3 gợi ý và chưa có bản lưu nào; số gợi ý nằm ở bảng `settings`, nên hai ca
vẫn đúng với PLAY-1 §2.12 và giữ nguyên):

- VHS-01 tới VHS-05 (file mới `vintage_hint_save_test.dart`): đọc số lưu (rỗng, chữ, số lẻ, ngoài 0 tới 3, đọc lỗi); ghi ngay lúc
  đếm, chưa có bản lưu; lần lưu đầu mang số, trong một transaction; rời màn thì ghi bản lưu và số cùng nhau; ván dở còn 3, 2, 1,
  0 lượt theo số đã dùng; 0 lượt thì bấm không đếm, không ghi; ván mới luôn 3; số 9 và -4 được kẹp, bàn giữ nguyên; Restart, bản
  lưu hỏng và gỡ hết mảnh đưa số về 0. *Đợt 23 đổi hai ca (ván chưa đặt mảnh giữ số; gỡ hết mảnh giữ số), mục 17.19.*
- WF-05 (thêm vào `vintage_shell_test.dart`, app thật trên cơ sở dữ liệu thật): dùng một gợi ý, Back to Home, vào lại qua màn
  chọn chế độ: còn 2; app tắt ngay sau gợi ý (số đã ghi trước khi rời), app mới mở cùng tệp: còn 2; ván lưu trước khi có số: 3;
  số lưu "9", "-1", "two": 0, 3, 3 lượt và ván giữ nguyên; Restart: 3 lượt, bản lưu mất, số về 0; "New game": 3 lượt, gợi ý đầu
  ghi 1.

**Câu trả lời của Paul trong chat** (ghi nhận `8087066075`; lời chat, chưa phải §0): viền ô sắp thả trên nền tối giữ cách
vẽ hiện nay, chỉ cho màn vintage (PLAY-1 dòng 143; `8087666117` mục S1); A3 nhận; H2 nhận; độ trôi của khay (B6) nhận tạm, xem lại trên A23; mức 52% và 40% khung
truyện cầm dọc được giữ khi tranh còn chỗ to thêm (tranh ghép xong to hơn lúc chơi ở vài cửa sổ hiếm) nhận; bàn cầm dọc trên tablet không dừng ở 640 (A8)
nhận, cho màn vintage. Ghi ở mục 3 (A7, A8, phần "Trạng thái chờ §0") và mục 17.17.

**Bốn chỗ nhỏ trong tài liệu đã sửa:** phần "Trạng thái chờ §0" dẫn đúng dòng B7, A7 và mục 17.17 (câu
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
  VHS-05 "gỡ hết mảnh khỏi bàn: bản lưu mất, số giữ" (trước: số về 0). VHS-05 "bản lưu kiểm không qua" giữ nguyên.
- VHS-06 mới (2 ca, `vintage_hint_save_test.dart`): rời màn và app xuống nền khi chưa đặt mảnh nào, số giữ.
- WF-06 mới (9 ca, `vintage_shell_test.dart`, app thật trên cơ sở dữ liệu thật): chưa đặt mảnh, rời ván, mở lại qua màn chọn chế
  độ: còn 2; đặt rồi kéo về khay, rời, mở lại: còn 2; xuống nền rồi tắt app, app mới: còn 1; Restart khi bàn trống: 3, mở lại 3;
  ghép xong sau một gợi ý: số về 0, Play again 3, mở lại 3; "New game" khi ván cũ đã dùng 3: rời ngay, mở lại 3; bản lưu không
  đọc được ở màn chọn chế độ và ở thẻ Continue: số về 0, ván mới 3; số ghi không được thì bản lưu cũng không giữ (transaction có
  rollback thật, cơ sở dữ liệu thật; bản soát nêu test cũ chỉ đếm lần gọi).

**Mục 5 của bản soát (chữ "đo"):** các số tính bằng hàm bố cục nay ghi "tính bằng hàm bố cục, chưa chạy trên máy" ở các dòng bên
soát nêu (tóm tắt đợt 20, dòng A7, mục 10.2 và dòng R6-NAME-08, mục 17.16 phần số đích, số bàn, phần "Biết mà để sau", mục 17.17
dòng F-2, dòng verdict điểm 1 và chỗ lệch 2). Dòng ở mục 10.1 "đã đo lại trên A23" nay là "ở cỡ A23 trong test": số ở dòng đó không
lấy từ máy A23 thật. *Đợt 24 sửa:* câu từng ở đây nói các chỗ "đo" khác chỉ là đo trong test hoặc phủ định; sai, vì
nhiều mục vẫn dùng "đo" cho số tính (bản soát `8090996908` điểm 1). Đợt 24 rà lại cả tệp và đổi các chỗ đó; danh sách ở
mục 17.20. Câu cũ ở mục 17.17 chỗ lệch 2 về dòng 3 của PLAY-1 nay ghi là đã khớp ở `0adaa69`. *Đợt 26 đổi tiếp các chỗ kê ở đoạn
này (nhiều bảng và số đã bỏ, mục 17.22); đoạn này chỉ còn là lịch sử.*

**Hai việc nhỏ:** chú thích mã ghi "một phần ba màn" nay ghi 35% diện tích như test (`vintage_layout.dart`,
`vintage_play_screen.dart`); test transaction nay kiểm rollback thật (trên).

**Phần PLAY-1** (mục 2, 3, 4 của bản soát, và dòng 191 theo `8089185606` mục 3) là của phòng build; phòng Duet không sửa contract.

### 17.20 Đợt 24: sửa chữ và test theo bản soát `8090996908` (head `88e9a7f`)

Nguồn: bản soát `8090996908` của phòng Game design trên `88e9a7f` (CHỈNH: mã và luật gợi ý đã đạt, còn chữ và test).
Một commit trên `88e9a7f`, không đổi hành vi
mã, không sửa contract. Lời chat, chưa phải §0, chưa phải lời cho gộp.

| Điểm | Đã làm |
|---|---|
| 1 (phải sửa), chữ "đo" | *Đợt 26 đổi tiếp các chỗ kê ở dòng này (mục 17.22); dòng này chỉ còn là lịch sử.* Rà cả tệp: 158 chỗ "đo" ở `88e9a7f`. Số do hàm bố cục tính nay ghi "tính", kèm căn cứ và "chưa chạy trên máy": vùng mũi tên trước khi sửa (7.2), bảng 125 tên ở 15.3 và câu về nó ở 15.7, bảng và tiêu đề 16.2 (tiêu đề 17.2 cũng vậy, nay là "Số tính bằng hàm bố cục"; các bảng này bỏ ở đợt 26), truyện trên A23 và chữ một dòng ở máy tính bảng lớn (17.1), truyện hiện trọn (17.2), cột tên màn ngang (17.8), số mục 02 và 10 (17.10), "bàn không tên" (17.13), hai chỗ nói bảng cầm dọc được đo lại bằng VLN-18 nay ghi "kiểm lại" (17.11; đợt 27 đổi tiếp thành "VLN-18 ghim số"). Chỗ đo trong test mà câu chưa nói thì thêm "trong test": chữ bị ngắt (17.8), năm chỗ ở 17.14, một ở 17.15. Câu ở mục 17.19 viết lại. *Đợt 25 (bản soát `8092873231` điểm 2): nút Play again (10) nay ghi FS100-02 kiểm ở màn ngang có thanh, các cỡ khác chưa có test; câu về truyện trên A23 và số "120 trên 125" ở 17.1 đã bỏ, vì không test nào chạy 125 truyện ở cỡ A23; ba ví dụ của soát viên (17.13) dẫn VLN-17 ở `8fb6793`, vế "360 × 380 không thanh" đã bỏ vì không có test.* Chỗ giữ: phủ định hay việc chưa làm, đo trong test có nêu test, đo kích thước tệp ảnh, hành vi của mã lúc chạy như mã đo chữ hay đo màu, tên, định nghĩa hay chữ trích. Ngoài chữ "đo": "A23 dọc thật", "A23 thật" (15.3, 16.2, 17.2) và "màn thật" (17.16) nay ghi là cỡ A23 hay cửa sổ dựng trong test; mục 17.14 thêm câu mở nói số lấy trong test; đầu tệp có đoạn "Số trong tệp này lấy từ đâu". |
| 2, tên ca test | Ca WF-06 "app sent away" nay ghi hai gợi ý và còn một, đúng thân ca. Rà tên các ca VHS, WF-05, WF-06 có số gợi ý: thêm một ca lệch, VHS-06 "after a hint" mà thân ca dùng hai gợi ý, nay ghi "after two hints". |
| 3, bản lưu đã mất | Hai ca bản lưu không đọc được (màn chọn chế độ, thẻ Continue) và ca "New game" nay kiểm thêm dòng bản lưu: có một dòng trước, không còn dòng nào sau. Đọc bằng một select thẳng vào bảng, vì `_SaveUnreadableDao` làm `inProgressFor` báo lỗi và các hàm đọc danh sách bỏ qua dòng hỏng. |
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
     120 trên 125 tranh, ngang cả 125)", vì hàm bố cục không đo chữ truyện và không test nào chạy chữ của 125 truyện ở cỡ A23. Hai chỗ
     đó, và điểm 2 của danh sách ở mục 17.9, nay ghi tên "có thể đã cuộn" lên khỏi khung hay cuộn khuất.
   - Dòng PR205E-07 (mục 17.13): ba ví dụ dẫn VLN-17, bảng measured ở `8fb6793`; bỏ vế "360 × 380 không thanh đủ tên" vì không
     test nào có cửa sổ đó.

   Ba chỗ này không dùng chữ "tính bằng hàm bố cục" mà ghi nhận `8093073662` nêu, vì các số đó không ra riêng từ hàm bố cục.

### 17.22 Đợt 26: dọn chữ cả tệp (bản soát `8101912649`, head `31ff347`)

Chỉ sửa chữ. Đã bỏ các loại câu sau khi không dẫn được comment, commit có trên GitHub hay test ở head. *Đợt 27 thêm loại 6
tới 8 và bảng theo mục bên dưới (verdict `8104178478`), và khôi phục các câu bỏ nhầm.*

1. Câu kể một lần chạy test, đo, soát, tái hiện hay thử làm hỏng mã: số phép thử đạt tại chỗ, thứ tự ngẫu nhiên, "đỏ trước,
   xanh sau", các lần soát không có ghi nhận trên GitHub (mục 17.4, 17.7, 17.8), và câu "em đã kiểm từng điểm trên code".
2. Mã commit, tree và ảnh không có trên GitHub (một commit và một tree đã bỏ; các ảnh ở thư mục chung). *Đợt 28 sửa:* tree
   `b5fa95ef` không thuộc loại này. GitHub có tree đó (24 mục); nó là tree của commit `b7452cf`, và đợt 26 đổi mục 17.10 sang dẫn
   commit đó.
3. Câu sai so với head: sửa theo mã hay test, hoặc bỏ.
4. Mọi giờ chat mà ghi nhận được dẫn không ghi.
5. Chỗ trỏ tới thứ ngoài kho (thư mục chung, `run_gates.sh`, bộ kiểm và tệp test ngoài kho), số mục của các bản soát đã bỏ,
   và tên điểm chỉ đặt trong tài liệu này (H-01 tới H-05, N1 tới N4): bỏ tên, giữ nội dung.
6. Bảng số đã bỏ, cùng câu dẫn và ghi chú đi với bảng: bảng 125 tên ở mục 15.3; bảng số ở mục 16.2; bảng tranh dọc và ngang
   ở 17.2; bảng số mục 02 ở 17.10; hai bảng ở 17.11 (màn chơi ở cửa sổ rất nhỏ, và khung truyện theo cỡ chữ máy); bảng ô bàn ở máy nhỏ
   cầm ngang (tên dài nhất và tên ngắn) ở 17.16; bảng truyện ở tablet lớn cầm ngang ở 17.17. Bảng cửa sổ ở 17.12 nay chỉ còn
   điều test ở `586b21e7` ghim. Cột "Bàn không tên" bỏ ở 17.12 tới 17.16. Cột "Nhỏ nhất" (cỡ tên nhỏ nhất) bỏ ở bảng cửa sổ
   mới trong VLN-17 của 17.15 (11 hàng) và 17.16 (2 hàng); ở ba hàng của 17.15 (412 × 321, 412 × 345, 411 × 321) cột Loại bỏ
   vế "bàn ở sàn", và ở hàng 360 × 293 bỏ vế "bàn dưới mốc" (lý do miễn ghi lại ở câu dưới bảng). Bảng "Số trước và sau" ở 17.16 bỏ hai cột "Tranh ghép xong" và "Khung truyện" (có số ở 19 trên 21 hàng),
   bỏ 11 hàng (320 × 568, 360 × 740, nửa dưới A23 384 × 428 thanh dưới 48, 673 × 841, 852 × 883, hàng thứ hai của 600 × 960
   có thanh, 720 × 360, 841 × 673, 960 × 600, 1024 × 768, 1280 × 800 có thanh), và ba ô mảnh khay thành "—" (360 × 640,
   411 × 731, 800 × 1280). Đợt 27 không đưa các số này lại, vì không test nào ghim chúng.
7. Việc đã xong, dẫn được chỗ làm (*đợt 27 thêm*).
8. Số của đợt cũ không ghi nguồn hay nhãn tính, mà không ai tính lại ở head (*đợt 27 thêm*).

"Bỏ nhầm" là câu không thuộc loại nào ở trên; đợt 27 khôi phục các câu đó.

| Mục | Đợt 26 bỏ | Loại | Đợt 27 |
|---|---|---|---|
| Đầu tệp | Mã các commit sửa contract của phòng build ở dòng 6; nguồn các mốc thời gian của đoạn quay "puffies."; số 303.360 cỡ cửa sổ; giờ chat; "theo hai bản soát"; tên H-01, H-02, N1 tới N4 | Mã commit: bỏ nhầm; giờ chat: 4; tên: 5; còn lại: 1 | Khôi phục mã commit, kê cả tám commit sau `141a5a59`. Định nghĩa "đo" không còn gồm số tính (mục 17.23). |
| 2 | Câu ảnh do `flutter test` dựng; dẫn ảnh ở mục 17.2; mã `fbabf61`, `996fe3b` | 1, 6; mã commit: bỏ nhầm | Khôi phục hai mã commit. |
| 3, dòng A1, B1 và C1 | Dẫn §2.11, luật khay panorama và vế "panorama khoá ngang" | Bỏ nhầm: PLAY-1 trên `main` vẫn có §2.11; nhánh này ghi bỏ ở `112768a` | Khôi phục, ghi là luật trên `main`, nhánh này ghi bỏ, chờ §0. |
| 3 (phần đợt 22), 17.18 | "chỉ cho màn vintage" ở viền ô sắp thả | Bỏ nhầm | Khôi phục, dẫn PLAY-1 dòng 143 và `8087666117` mục S1. |
| 3, dòng A7 | Ví dụ tranh tỉ lệ 1,40 | Bỏ nhầm | Khôi phục, ghi nhãn tính; số bàn 770 cũng ghi nhãn tính. |
| 3, dưới dòng H2 | Câu "đã thử" chữ 2,0× trên màn 320 dp | 1 | — |
| 3, phần chờ §0, điểm 6 | Vế dẫn `7863373232` | Bỏ nhầm | Khôi phục, ghi rõ comment đó không còn là căn cứ cho #205. |
| 5 | Số phép thử đạt, thứ tự ngẫu nhiên, đỏ trước khi sửa; bộ kiểm 208 phép thử ngoài kho | 1; 5 | — |
| 6 | Câu so bằng mắt từng ảnh | 1 | — |
| 7.1 | Câu đỏ trước khi sửa của lỗi 7 và 9; dòng FS100-03, 05 | 1; dòng FS100-03: bỏ nhầm | Khôi phục dòng FS100-03, 05 với ghi chú đợt 10. |
| 7.2 | "Mũi tên là ngoại lệ (mục 4, điểm 12)"; "đã xác nhận là lỗi thật"; số vùng mũi tên trước khi sửa | 3 (bỏ ở đợt 8 và 10); 1; số: bỏ nhầm | Khôi phục số, có nhãn tính. |
| 7.3 | "Còn lại cho Paul: sửa §2.11 trên GitHub"; câu 54 tranh `original_ratio` bị cắt vuông | 7 (`112768a`); 3 (từ đợt 7 bàn theo dáng tranh, mục 11) | Dòng 5 ghi việc đã làm. Dòng 4 viết lại theo đợt 22. |
| 7.4 | Câu chưa đăng gì lên issue #2 | Bỏ nhầm (đúng lúc viết) | Khôi phục có mốc và ba mã comment. |
| 8.5, 9.3 | "2 đến 5 khung hình" (8.5, 9.3); "tiếng và hình gần như trùng nhau" (9.3) | 8 | Bỏ số này ở 9.7 điểm 5 theo. |
| 8.2 | "Khung đầu tiên luôn vẽ mảnh ở điểm xuất phát" | 3 (từ đợt 5 cú hút đi gần hết quãng ngay khung đầu, VMO-11) | — |
| 8.6, 9.8, 11.3, 12.3, 13.3, 14.5, 15.6, 16.5, 16.7 của `31ff347` (đợt 26 bỏ cả mục), 17.5, 17.7, 17.19 | Số phép thử đạt tại chỗ, thứ tự ngẫu nhiên, seed, đỏ trước xanh sau, các lần làm hỏng mã, CI đỏ ở `0ece2c0a` | 1 | — |
| 9 (đầu mục) | "từng điểm được đối chiếu với code trước khi làm" | 1 | — |
| 9.1, 9.9 | Số khung hình đếm trên ảnh cắt của đoạn quay | 1 | — |
| 9.5 | Câu dựng thử và đo viền trên tranh một màu | 1 | — |
| 9.6 | "Đã đối chiếu với code"; số mảnh nhảy 92 và 113 dp; "các file test vintage khác vẫn chỉ chạy chế độ sáng" | 1; 1; 3 (các đợt sau thêm ca tối, mục 17.10 dòng BT-08) | — |
| 10.1 | Câu kiểm lại ở cỡ A23 trong test | 1 | Viết lại có mốc (đợt 6, 10, 11). |
| 10.2 | Tên dài nhất 5 dòng cỡ 17; máy chật: tên một dòng, tên rất dài cắt "…"; vế tranh ở màn hoàn thành nhỏ đi khi tên dài | 1; 3 (tên luôn đủ từ đợt 11); vế màn hoàn thành: bỏ nhầm | Câu bàn vuông không nhỏ đi viết lại có mốc. Khôi phục vế màn hoàn thành: điện thoại không còn, máy gập và tablet hẹp cầm dọc vẫn nhỏ đi ở vài tranh, có số tính với tên và dáng thật của 125 tranh. |
| 10.8, 15.7 | Câu xem bằng ảnh, đo chữ trong test | 1 | — |
| 10.7 | "Bàn nhường tối đa 10%; chỉ tên cần hơn thế mới bị cắt"; các lần chạy | 3 (đợt 12 bỏ trần 10%); 1 | — |
| 11.1 | "trên mọi cỡ máy và mọi cỡ lưới" | 1 | — |
| 11.2 | "Thường chỉ vài khung hình" | 1 | Điểm 3 viết lại: chỗ lệch tai mảnh không còn từ đợt 10. |
| 11.4 | Câu chỉ xem bằng ảnh dựng trong test | 1 | — |
| 12.1 | Khoảng 7 giây và 3 giây của cú vuốt; VTF-03 đỏ trên `47fc92f` | 1 | — |
| 13 (đầu mục) | "phần về nút lùi, hai nút ở thanh trên và trình đọc màn hình vẫn đúng" | 3 (đợt 13 chỉ còn một nút menu) | Thêm ghi chú đợt 13. |
| 13.4, 14.6 | Câu hỏi xuống hàng ở chữ máy lớn (quan sát lúc chạy) | 1 (dòng "chưa có test riêng" còn giữ) | — |
| 14.1 | Ảnh ở thư mục chung; câu 568 × 320 bị tràn | 5; 1 | — |
| 14.2 | Số khoảng 20% của bản soát | 1 | Dòng R6-NAME-08 thêm mốc đợt 10 và ghi chú sau đó. |
| 15.1 | `_questionRows` | 3 (không còn trong mã) | — |
| 15.3, 16.2 | Bảng số và câu đi với bảng | 6 | Câu các ca cần hơn 10% viết lại có mốc. |
| 16 (đầu mục) | Giờ chat | 4 | — |
| 16.1 | Số lần đo lại tên lúc hoàn thành | 1 | Màn hoàn thành dọc và tên trong khung truyện viết lại có mốc. |
| 16.3 | Giờ chat; số tên ở chữ 1,35 của bảng đã bỏ | 4; 6 | Điểm 3 và 6 viết lại có mốc. |
| 17 (đầu mục) | Giờ chat | 4 | — |
| 17.1 | Số cảnh mở tranh của Fuji, dải khung hình ở thư mục chung; luật tên lớn theo chữ truyện khi chữ máy lớn hơn 1,35; 77–78 chữ cái trên 800 × 1280; lý do khung hết chiều cao | 8, 5; luật tên: bỏ nhầm; 8; 8 | Khôi phục luật tên của đợt 13 và thêm luật đợt 15 (tên theo chữ máy tới cùng, nhỏ hơn 18 chỉ khi một chữ sẽ gãy). Ghi nhãn cho "gần 75 chữ cái". |
| 17.2 | Bảng tranh dọc và ngang; số chữ mỗi dòng và cỡ khung ở tablet; số truyện hiện trọn ở 1366 × 1024; ảnh ở thư mục chung; phần đọc sau Skip 233, 212, 64; chỗ tên dưới mép khung | 6; 8; 1; 5; 8; 8 | Bỏ câu sai "cả 125 truyện hiện trọn"; số truyện phải cuộn tính lại ở head, có nhãn tính. |
| 17.3 | Giờ chat; dải khung hình cho Paul xem | 4; 5 (việc Paul cần xem cảnh mở tranh vẫn ở điểm 11) | — |
| 17.4 | "các dòng hai bản soát ở máy nêu thêm" | 1 | — |
| 17.8 | Các lần soát ở máy không có ghi nhận, số trước và sau, phép kiểm F1 tới F8 của tệp test ngoài kho, ảnh, các lần làm hỏng mã | 1; 5 | Luật máy tính bảng lớn: câu 852 × 883 viết lại có mốc. |
| 17.9 | "Từ hai bản soát"; "không thấy hình, màu hay code nào bị chép"; lỗi nhấc mảnh lúc khay dồn chỗ; cảnh báo bản phát hành có bật công tắc; `run_gates.sh`; "bàn còn 32 dp ở 384 × 428"; "chậm khoảng 0,45 giây" | 1; 1; 7 (đợt 15, mục 17.11 dòng 06); 7 (`996fe3b`); 5; 8; 8 | Ghi cảnh báo phát hành là việc đã xong, dẫn `996fe3b`. Điểm 8 viết lại theo đợt 22. |
| 17.10 | Tree `b5fa95ef` (nay dẫn commit `b7452cf` của nó); giờ chat; bảng số mục 02; các lần làm hỏng mã; "bàn không đổi ở cả 54 tranh"; số tên nhỏ đi ở "Số mục 10" (384 × 729: 27 còn 1, 28 còn 2; 384 × 856: 1 còn 0, 2 còn 0) | —; 4; 6; 1; 1; 1 | BT-12 và DND-05-08 ghi đã sửa ở đợt 15; BT-02 theo đợt 22; trạng thái các dòng khác ghi là của đợt 14. Tree: không thuộc loại nào, đợt 26 chỉ đổi cách dẫn (xem câu *đợt 28 sửa* ở loại 2). |
| 17.11 | Câu dẫn và hai bảng; giờ chat; đỏ trước khi sửa; số ở cửa sổ chia đôi và 384 × 380; so với `5262fa39`; chuyện lỗi tự bắt | 6; 4; 1; 1; 1; 1 | Bỏ "đúng cả" ở câu VLN-18. |
| 17.12 | Câu dẫn và cột của bảng; so 30 cửa sổ; các lần làm hỏng mã; chuyện lỗi tự bắt | 6; 1; 1; 1 | — |
| 17.13 | Câu đo ở cửa sổ rộng 384; số so với `586b21e7`; khay không hiện mảnh ở cửa sổ có bàn gần 0; số phép thử; làm hỏng mã; chuyện lỗi tự bắt; ví dụ 393 × 426 và nửa dưới A23 ở bước tên lấy chỗ bên phải | 1; 1 | Ghi câu khay theo mã: bàn bằng 0 thì khay không vẽ mảnh nào, bàn còn trên 0 thì khay vẫn vẽ; không test nào ghim (câu cũ ghi khay trống cả ở 384 × 411 và 393 × 426, không còn đúng ở head). Mức cuối của tên viết lại có mốc; bỏ câu "tên nhỏ nhất hiện ra … 14" (không test nào ở `8fb6793` ghi cỡ nhỏ nhất). |
| 17.14 | Số đo các cửa sổ và lần quét rộng hơn; so với `996fe3b`; số phép thử; làm hỏng mã | 1; 6 | Dòng 360 × 380 dẫn lại `8063777428` với vế "tính từ code; chưa xác minh đầy đủ". |
| 17.15 | Chạy lại số của soát viên; quét 180 cửa sổ; số phép thử; làm hỏng mã; lý do miễn ở hai câu: cửa sổ khác ở bảng được miễn của 17.14 (bàn không tên dưới 72 dp), và 360 × 293 (bàn dưới 72 dp) | 1; lý do miễn: bỏ nhầm | Khôi phục hai lý do miễn (VLN-17, hằng `unplayable` 72 dp); câu đầu ghi "lúc đợt 19", vì ở head có cửa sổ bàn đã qua mốc. |
| 17.16 | "Đã kiểm từng điểm trên code"; khung 1 tới 12 dp trên mã cũ; danh sách commit của phòng build; tên H-01 tới H-05; khoảng cỡ mảnh và số truyện trước Skip; quét 303.360; bảng ô bàn; ảnh ngoài kho; số của cách sửa đầu cho tên khi bàn ở sàn (78 lên 108; 2 tới 75 dp); 841 × 673: 440 và 464; 360 × 740 và 320 × 568 trong danh sách máy dáng ngắn; hai cột, 11 hàng và ba ô của bảng "Số trước và sau" (loại 6); bốn lần làm hỏng test và các test đỏ trên `141a5a59`; tranh 1,5 trên A23 ngang (379 × 253 lên 407 × 271); hai tên dài nhất 17 thay 20,3 ở 568 × 320; 12 dp và 6 dp giữa hai mũi tên khay ở 411 × 256 | 1; 1; bỏ nhầm; 5; 8; 1; 6; 5; 1; 8; 8; 6; 1; 8; 8; 8 | Danh sách commit khôi phục ở dòng 6; số truyện phải cuộn sau Skip tính lại ở mục 17.2. |
| 17.17 | "Kiểm từng điểm trên code"; các lượt quét 327.336 và 571.803; số tên nhỏ đi ở bốn cửa sổ; bảng truyện ở tablet lớn cầm ngang; câu kiểm PLAY-1 tại `d943353`; "đỏ trên `64563a8`"; 71,7% và 27 tranh; 109 tranh có khung truyện trên 40% ở 800 × 1280; "hình học màn chơi đạt" của lượt soát thứ nhất; 606 × 606 và khoảng 2% viền giấy; 267 lên 301 ở 640 × 360; bàn 1 tới 23 dp ở F-3 | 1; 1; 1; 6; 1; 1; 1; số 109: bỏ nhầm (có ở `8087733528` mục 1); 1; 1; 8; 8 | Dòng số truyện phải cuộn ghi nguồn là hàm bố cục. Khôi phục câu 109 trên 125 ở chỗ lệch 2; tính lại ở head là 110. |
| 17.18 | Tên N1 tới N4 | 5 | — |
| 17.20 | Số chỗ "đo" đã đổi; câu làm hỏng mã ở từng đường; "bản rà cùng loại" | 1; 1 | Định nghĩa "đo" đổi ở đợt 27 (mục 17.23). |

Thêm dòng B8 ở mục 3 (vùng nhận mảnh nới 12 dp, chờ Paul).

Các ghi chú của đợt 23, 24 và 25 nói về các bảng và số này (mục 17.19, 17.20, 17.21) nay chỉ còn là lịch sử.

#### Đợt 28 ghi thêm (verdict `8107868312` trên `0b048e1`; chỉ sửa chữ)

Các câu sửa hay khôi phục và lý do. Dòng mục 17.11 dưới đây và hai dòng "Đợt 28 ghi thêm" ở cuối mục 17.23 là đính chính: chúng ghi
thay đổi của đợt 27 mà đợt 27 chưa ghi.

- Mục 3, phần chờ §0, điểm 6: vế trong ngoặc đọc sai `8086189333`. Điểm 6 của comment đó ghi "nhận" cho cả hai phần; chữ
  "đã ký" trong điểm 6 nói về `7863373232`.
- Mục 7.3, hàng 4: khôi phục "cần Paul", vì quyết 26/12 về số gợi ý là lời chat, chưa phải §0.
- Mục 7.4: câu về issue #2 lúc đợt 2 nay ghi rõ là của phòng Duet, vì tệp này dẫn comment của phòng build và phòng Game design
  trên issue #2 trong các đợt 2 tới 10.
- Mục 10.7: VBUG-05 ghi theo điều test kiểm ở head. Hằng `skipFootDelay` đã bỏ khỏi mã ở đợt 10.
- Mục 12.2: khôi phục câu sửa của đợt 14 (R9-DOC-02), vì câu còn đúng và mục 17.10 dẫn về mục 12.2.
- Mục 13.2: điểm 3 khôi phục "chưa ai vẽ lại", vì câu còn đúng với kiểu hai nút (mục 13.4). Điểm 4 khôi phục câu hỏi cho Paul,
  kèm chỗ ghi lời chat.
- Mục 14.2: tỉ lệ của 7 tranh đọc từ kích thước tệp, không phải số đo trong test (số giữ nguyên). "Vài lần" nay là 8 lần, mức
  VPN-06 đặt.
- *Đính chính.* Mục 17.11, câu 568 × 320 ở chữ máy 1: đợt 27 bỏ cỡ "16 hoặc 17 sp" của các tên dưới 18 mà chưa ghi ở đây. Lý do: không test
  nào ghim hai cỡ đó. VLN-20 giữ số tên dưới 18 không quá 15 và mỗi tên không nhỏ hơn chữ truyện, không ghim cỡ từng tên.
- Mục 17.14, dòng 360 × 380: bỏ "với mọi tên", vì VLN-24 chỉ kiểm ba tên.
- Bảng trên: 16.7 ghi rõ là mục của `31ff347`; lý do của tree `b5fa95ef` sửa ở loại 2 và ở dòng 17.10. Mục 17.23: danh sách mã
  test trùng thêm VTS-01 và VTS-02.

### 17.23 Đợt 27 (27/12/2026): sửa theo verdict `8104178478` trên `e07e63e`

Chỉ sửa chữ của tệp này. Không đổi mã, test, `tests.lock` hay contract.

- **Mục chặn 1, truyện ở tablet lớn cầm ngang (mục 17.2, 17.5 và 17.17):** bỏ câu "cả 125 truyện hiện trọn, không phải
  cuộn, ở cả 1280 × 800". Số truyện phải cuộn sau Skip ở chữ máy 1, theo dáng bàn từng tranh (tính bằng hàm bố cục, chưa chạy
  trên máy): 1280 × 800 có thanh 73 trên 125, không thanh 90; 1024 × 768 có thanh cả 125; 1366 × 1024 có thanh không truyện nào.
  Ghi chú đầu `vintage_tablet_side_test.dart` chép lại 73, 90 và 1024 × 768 cả 125 (không chép số của 1366 × 1024); không test
  nào tính chúng. Dòng VTS-01 ở mục 17.5 nay ghi
  đúng như test: bàn vuông, ba cỡ máy, mỗi dòng 28 tới 70 chữ cái.
- **Mục chặn 2, issue #2 (mục 7.4):** khôi phục câu chưa đăng gì lúc đợt 2, kèm mốc: từ đợt 17 phòng Duet đăng `8059757285`,
  `8062380705` và `8090518670`.
- **Định nghĩa "đo" ở đầu tệp:** "đo" nay chỉ là số lấy trong test (điểm ảnh, vị trí, chữ đo bằng phông của game); số do hàm
  bố cục tính ra ghi là "tính". Rà lại cả tệp theo định nghĩa đó: các chữ "đo" còn lại nói đo trong test, mã của game đo chữ hay
  màu, việc đo trên máy thật chưa làm, hay cách đếm của VLN-17. Số bàn 770 ở dòng A7 và số khung ở mục 17.2 thêm nhãn tính;
  "gần 75 chữ cái" ở mục 17.1 ghi là mức đặt trong `storySizeFor`.
- **Ghi chú nhỏ của verdict:** câu VLN-18 ở mục 17.11 bỏ "đúng cả"; dòng 360 × 380 ở mục 17.14 dẫn lại `8063777428`; BT-12 và
  DND-05-08 ở mục 17.10 ghi đã sửa ở đợt 15; mã commit ở dòng 6 và mục 2; dòng FS100-03, 05 ở mục 7.1; vế `7863373232` ở mục 3.
- **Câu cũ đứng cạnh ghi chú phủ định nó:** viết lại có mốc hay bỏ, ở mục 7.3 (dòng 4 và 5), 7.4, 10.1, 10.2, 10.4, 10.5, 11.1
  (mảnh chữ nhật), 11.2 điểm 3, 12.2, 12.4, 13.2, 15.3, 15.4, 15.5, 16.1, 16.3, 16.6, 17.8 (luật máy tính bảng lớn), 17.9 điểm 8,
  16.4, 17.10 (bảng các mục cũ) và 17.13 (mức cuối của tên). Chữ cũng đổi ở đầu tệp và các mục 7.2, 8.5, 9.6, 9.7, 10.6, 10.7, 13 (đầu
  mục), 14.2, 14.3, 15.7, 17.4, 17.12, 17.15, 17.16, 17.18, 17.19 và 17.20.
- **Câu đợt 26 đã bỏ:** bảng theo mục ở mục 17.22; câu bỏ nhầm đã khôi phục.
- **Các câu khác sửa cho khớp mã và test:** luật khép ô khay ghi đúng như mã (mảnh nhỏ hơn cỡ mảnh lấp đủ một phần ba khay)
  ở mọi chỗ; tên trong khung truyện từ đợt 15 (theo chữ máy tới cùng, nhỏ hơn 18 chỉ khi một chữ sẽ gãy) ở 16.1, 16.3, 17.1,
  17.3; ghi chú đợt 13 cho hộp Restart (14.1, 14.4, 15.1); erratum §2.20 đã thêm ở `fbabf61` (13.2, 14.4, 15.5); ghi chú đợt
  20 và 21 cho 52% và 40%; bảng 17.14 là số ghim ở `2558366`; câu khay khi bàn bằng 0 theo mã; tranh ghép xong nhỏ đi khi tên
  dài trên máy gập và tablet hẹp cầm dọc, ở vài tranh (10.2, có số tính; 14.4 điểm 6 dẫn về 10.2); VGR-07 và FS100-06 cũng đòi không có bản lưu; mã test
  trùng gồm VTS-01, VTS-02, VTS-03 và VBUG-02; tám commit contract sau `141a5a59` ở dòng 6; panorama trên `main` ở mục 3; bảng 17.22 kê thêm các câu đã bỏ.
- **Đợt 28 ghi thêm, mục 11.1:** đợt 27 đổi "54 tranh, trừ 4 tranh panorama đang được thay" thành "54 tranh, kể cả 4 tranh
  panorama mà phòng build tìm tranh thay", vì `content/manifest.json` có 54 mục không có `jigsaw_framing`, gồm cả 4 tranh đó.
- **Đợt 28 ghi thêm, mục 7.4:** đợt 27 đổi "nằm ở đây và ở mô tả PR" thành "nằm ở mục 7.1", nơi có bảng các chỗ lệch đó.

## 18. Sau khi gộp #205 (29/12/2026): nút menu màn dọc ở góc trên phải

PR #205 đã gộp vào `main` ở `1fdbc2e`. PR #214 (gộp ở `1116dc6`) dời nút menu của màn chơi khi cầm dọc; màn ngang giữ nguyên.

- **Nguồn:** trả lời trong chat ngày 29/12/2026 cho câu hỏi về góc đặt nút menu (dòng 1.1b của bảng A ở mô tả PR #205): màn dọc
  góc phải, màn ngang giữ nguyên. Lời chat, chưa phải §0. Bản vẽ chốt ngày 22/12 có nút ở góc trái khi cầm ngang và góc phải
  khi cầm dọc (mục 13.2 điểm 3), nên nay mã khớp bản vẽ ở cả hai chiều. §0 của Paul cho #205 (`8110500152`) không nêu góc ở điểm 1; điểm 11 nhận chung
  mục 3 của VINTAGE-PLAY, nơi dòng F1 lúc đó ghi góc trên trái. Lời duyệt dòng 1.1b ở #214 (`8167531552`) thay phần góc đó cho màn dọc.
  PLAY-1 và MENU-1 không có câu nào nêu góc của nút; erratum PLAY-1 §2.20 (VINTAGE) chỉ ghi một nút menu ở thanh trên. Không
  câu luật nào phải đổi.
- **Mã:** `vintage_layout.dart`, bố cục dọc: nút menu 40 ở góc trên phải của vùng an toàn, cách mép trên 6; chỗ để trống 40
  nay ở góc trên trái; tên vẫn đứng giữa, chừa 44 mỗi bên. Bước cuối khi tên dài vẫn thiếu chỗ (mục 17.13) nay lấy chỗ bên
  trái, xa nút; bên có nút luôn giữ 44. `vintage_play_screen.dart`: màn dọc hộp menu treo dưới nút, cách 4, sát mép phải; màn
  ngang hộp vẫn đứng cạnh nút, từ mép trên. Bố cục chọn dọc hay ngang một lần (`VintageLayout.landscape`), nên máy gập,
  tablet và cửa sổ chia màn hình theo cùng một luật. *Từ 29/12/2026:* chỗ của tên theo mục 20.
- **Test:** thêm `vintage_menu_corner_test.dart` (VMC-01 tới 03): góc nút trong bố cục ở 14 cửa sổ dọc và 11 cửa sổ ngang,
  lưới 3 và 6; nút và hộp trên màn, sáng và tối; sáu tên dài nhất ở chữ máy 1, 1,35 và 2, có chữ đậm, không chạm vùng chạm
  của nút, nằm giữa chỗ của nó, và lấy chỗ xa nút ở hai cửa sổ cần bước cuối. Sửa bốn test ghim góc cũ: VLS-01 (390 × 844:
  nút 342, 16, 382, 56; chỗ để trống 8, 16, 48, 56), VTB-01, VTB-03 và VST-01 (màn dọc: nút ở góc phải, hộp sát mép phải).
  Khoá test tính lại cho bốn tệp: một tệp mới và ba tệp sửa. Test do chính phiên viết code viết và khoá, không độc lập; cần code owner duyệt.
- **Chưa kiểm:** chưa chạy trên máy thật. Bản tester `versionCode 8` dựng từ `1fdbc2e` (`8113594063`), nên vẫn có nút ở
  góc trái khi cầm dọc. Màn này không có bản web. Ảnh `menu-dot-13.jpg` (mục 17.2) chụp trước ngày này nên màn dọc còn nút
  ở góc trái. Cầm dọc, máy đọc màn hình nay đọc tên tranh trước nút Menu; chưa thử TalkBack trên máy thật.
- **Dòng 1.1b:** nay là "nút menu ở góc trên phải khi cầm dọc, góc trên trái khi cầm ngang, như bản vẽ chốt"; lời chat
  ngày 29/12/2026. *Sau khi gộp #214:* chủ kho duyệt dòng này ở `8167531552` (head `d544912`) và PR đã gộp ở `1116dc6`.

## 19. Màn hoàn thành theo UI-3 §2.3, INSET-1 §2.2(b) và `spacing_min_dp` (dòng 4.22 tới 4.24)

- **Nguồn:** comment `8171071368` của chủ kho trên PR #212: "dòng 4.22, 4.23, 4.24 cho sửa code theo mô tả trong PR này". Mô tả
  PR #212 không nêu ba dòng này; cùng ngày, trong chat, chọn sửa cả ba trong mã. Số dòng là của bảng A ở mô tả PR #205. Ba chỗ
  lệch này kê ở mục 17.9 điểm 5.
- **Dòng 4.22, UI-3 §2.3:** khi `MediaQuery.disableAnimations` hoặc `MediaQuery.accessibleNavigation` bật thì không chạy
  controller, vẽ ngay trạng thái cuối từ khung đầu. Trước đây màn vintage chỉ bỏ cảnh mở khi bật giảm chuyển động; bật máy
  đọc màn hình thì cảnh mở vẫn chạy, chỉ thời gian và ba nút hiện ngay. Nay `vintage_play_screen.dart` bỏ cảnh mở, đếm xong
  ngay và đặt mảnh cuối vào ô ngay khi một trong hai bật. Bật một trong hai lúc cảnh mở đang chạy thì nhảy ngay tới trạng thái
  cuối, cả khi mảnh cuối còn đang bay về ô. Bật lúc thời gian và ba nút đang hiện dần thì truyện xuống tới cuối mới, "Time
  played" và ba nút nằm trọn trong khung. Tắt trên màn đã xong thì không chạy lại gì. Phần còn lại của ván (khay trượt, mảnh
  bay) vẫn theo giảm chuyển động như trước, trừ mảnh cuối: có máy đọc màn hình thì mảnh cuối về ô ngay.
- **Dòng 4.23, INSET-1 §2.2(b):** đáy nút thấp nhất (vùng chạm 48) cách mép vùng an toàn (màn hình trừ `MediaQuery.padding`)
  đúng 24 khi cầm dọc, 16 khi cầm ngang, sai lệch 0,5. Trước đây, ở hầu hết cửa sổ, là 14,5 tới 15 khi không có thanh hệ
  thống và 4,5 khi có thanh đáy. `vintage_story_panel.dart` nay nhận `footBottom`, khoảng dưới hàng nút trong khung truyện, do màn tính theo mép vùng
  an toàn. Khung truyện, tranh và chỗ của chúng không đổi. Ngoại lệ, chưa sửa, bố cục giữ nguyên: ở nhiều cửa sổ ngang khung
  truyện dừng trên mép vùng an toàn, nên nút thấp nhất cách mép xa hơn 16, và gần đáy khung hơn trước 3. Gồm điện thoại có bề
  rộng tới khoảng 2,1 lần chiều cao, tuỳ thanh hệ thống, máy gập và tablet nhỏ; càng gần vuông càng xa. Số sau khi sửa: 732 × 412
  có thanh trạng thái 24 và thanh phải 48 là 40,5; 823 × 411 cùng thanh là 28; 821 × 440 không thanh 42,5; 640 × 360 không thanh
  22,5; 457 × 412 có thanh trạng thái 24 và thanh đáy 16 là 27,5; 841 × 673 có thanh trạng thái 24 và thanh đáy 16 là 128, có
  thanh đáy 48 là 112; 800 × 600 có thanh trạng thái 24 và thanh đáy 48 là 96; 960 × 600 không thanh 53, có thanh trạng thái 24
  và thanh đáy 16 là 32, có thanh đáy 48 đúng 16. Ở 960 × 600, bảy tranh dọc chơi theo dáng của chúng còn xa hơn: 58,5 tới 88,
  47 tới 67 và 44 tới 51 (đo bằng test widget, theo cỡ ảnh của từng tranh). A23 (856 × 384), 844 × 390, 915 × 412 và tablet lớn
  đúng 16; cầm dọc mọi cửa sổ đã đo đúng 24. Đây là chỗ lệch so với INSET-1 §2.2(b), để Paul thấy khi ký; chủ kho duyệt ở `8178083699`, chưa phải §0 (xem dòng 4.24).
- **Dòng 4.24, `spacing_min_dp` 12:** "Back to themes" và "Play again" nay cách nhau 12 (trước là 8), cả phần vẽ và vùng chạm.
- **Tấm gỗ "Next painting" và hàng nút ngà:** cùng luật 12. Trước khi sửa, phần vẽ của hai hàng cách 13 ở chữ máy 1 và 10 ở
  hầu hết cửa sổ khi chữ máy 1,35 và 2; vùng chạm 48 của hai hàng sát nhau, cách 0, ở mọi cửa sổ đã đo. Người dùng chọn thêm 2 giữa hai hàng (chat, 29/12/2026; lời chat, chưa phải §0); vùng chữ của truyện nhường 2, tranh, khung truyện, lề 24 và 16 và khoảng 12 giữa hai nút
  ngà không đổi. Sau khi sửa, phần vẽ cách 15 ở chữ máy 1; ở chữ máy 1,35 và 2 cách 12 ở hầu hết cửa sổ, gồm A23, 412 × 915,
  440 × 821, 360 × 640 và tablet, dọc và ngang, 12,2 ở bề rộng 320, 14 ở 640 × 360, 15 ở 568 × 320 và ở 457 × 412 có thanh
  trạng thái 24 và thanh đáy 48. Vùng chạm 48 của hai hàng nay cách 2 ở mọi cửa sổ đã đo: dưới 12 nếu tính theo vùng chạm, để Paul thấy khi ký. *Sau bản soát:* chủ kho duyệt chỗ lệch này và chỗ lệch cầm ngang của dòng 4.23 trên PR #216 ở `8178083699`; comment không nêu head, nên chưa phải §0 cho bản cuối.
- **Test:** `vintage_finish_rules_test.dart`, 118 ca, nạp phông của game (Fraunces, Atkinson Hyperlegible). VFR-01 (dòng
  4.22: máy đọc màn hình bật từ đầu, bật giữa cảnh mở, tắt trên màn đã xong; giảm chuyển động bật giữa cảnh mở; 412 × 915 và
  915 × 412 có thanh hệ thống). VFR-01b tới VFR-01f: có máy đọc màn hình thì mảnh cuối về ô ngay; bật lúc đang đếm thì đếm
  xong ngay; bật máy đọc hoặc giảm chuyển động lúc thời gian và ba nút đang hiện thì cả bốn trong khung; giảm chuyển động bật
  khi truyện đã lên thì không gì chạy nữa; bật máy đọc khi truyện đã lên mà ba nút chưa hiện thì ba nút hiện ngay và bấm được. VFR-01g: bật máy đọc hoặc giảm
  chuyển động lúc mảnh cuối còn bay thì mảnh về ô ngay, không lỗi. VFR-02 (dòng 4.23: 15 cửa sổ dọc và ngang, có và không có
  thanh hệ thống, thanh ở đáy, cạnh trái và cạnh phải, chữ máy 1, 1,35 và 2, ở cuối cuộn của hàng nút). VFR-02b: bốn cửa sổ ngang có khung truyện dừng trên mép vùng an toàn, nút thấp nhất cách mép từ 16 trở lên và đúng số đo của từng cửa sổ (821 × 440: 42,5; 640 × 360: 22,5; 960 × 600: 53; 841 × 673 không thanh: 149); kiểm cả hai phía từ bản soát `8177816064`, trước đó chỉ kiểm cận dưới 16. VFR-03 (dòng 4.24: sáu cửa sổ).
  VFR-04 (tấm gỗ và hàng ngà: 13 cửa sổ dọc và ngang, chữ máy 1, 1,35 và 2; phần vẽ cách từ 12 trở lên, vùng chạm cách 2).
  Người viết: VFR-01b tới VFR-01f và VFR-02b (16 ca) do một phiên đọc độc lập viết, phiên viết code đọc lại từng ca trước khi thêm; vế kiểm hai phía của VFR-02b do phiên viết code thêm sau bản soát; 102 ca còn lại do chính phiên viết code viết và khoá, không độc lập. Cần code owner duyệt. Trên `main` `aa1ef43` cả 118 ca hỏng (114 trước khi VFR-02b kiểm hai phía: bốn ca VFR-02b khi đó đạt, vì chỉ kiểm cận dưới 16); trên `7f35622`, commit trước của nhánh này, 49 ca hỏng; sau khi sửa
  cả 118 đạt. Không test cũ nào ghim số 8, lề đáy cũ hay khoảng giữa hai hàng: 1326 ca vintage cũ vẫn đạt. Khoá test thêm
  một tệp.
- **Mốc đo của dòng 4.23 và 4.24:** số 24 và 16 tính từ đáy vùng chạm 48 của nút thấp nhất tới mép vùng an toàn. Nút ngà vẽ cao 30 ở giữa vùng chạm 48, cách đáy vùng chạm 9, nên từ đáy phần vẽ tới mép là 33 khi cầm dọc và 25 khi cầm ngang. Tấm gỗ vẽ cao 40 trong vùng chạm 48, nên ở chữ máy 1 phần vẽ của tấm gỗ cách phần vẽ hàng ngà 4 + 2 + 9 = 15. INSET-1 §2.2(b) ghi "khoảng cách đáy nút tới mép vùng an toàn", không nói vùng chạm hay phần vẽ; ca 13 của nó ghi "Back to themes" ở 784–832, cao 48, tức khung của nút gồm cả vùng chạm, và mã đo theo cách đó. Khung truyện dựng riêng, không qua màn chơi (chỉ ở vài test cũ), giữ lề dưới hàng nút 3 như trước dòng 4.23; màn chơi luôn truyền lề của nó. *Số đo trên A23 thật của phòng build (`8178163958`, head `9bcc3b4`):* 34,1 khi cầm dọc tính từ mép trong của đường vàng ngoài của nút ngà (đường này dày 1), nên khớp 33 cộng 1; 25,2 khi cầm ngang tính từ mép ngoài của phần vẽ, nên khớp 25; 18,8 giữa tấm gỗ và hàng ngà khớp nếu tính tới đường vàng trong của nút ngà, nằm cách mép 3 tới 4 (15 cộng khoảng 3,5); đây là suy ra từ hình vẽ, cần phòng build cho biết hai mốc đã dùng. Ba mốc này đối chiếu trên ảnh dựng từ test widget ở mật độ của A23 (2,8125 điểm ảnh mỗi dp), cùng tranh và cùng cỡ cửa sổ; chưa đối chiếu trên ảnh chụp từ máy. Trên ảnh dựng đó, viền dưới của khung truyện nằm ở 806,4 tới 808,2 khi cầm dọc, đúng mép vùng an toàn, và 372,3 tới 374 khi cầm ngang, cách mép 10; hai số 24,2 và khoảng 10 "tới mép dưới thẻ" trong `8178163958` không khớp viền nào thấy trên ảnh dựng, cần hỏi phòng build mép nào đã dùng.
- **Đo bằng test widget, với phông của game, trước và sau khi sửa** (28 cửa sổ dọc, ngang và tablet, có và không có thanh hệ
  thống; tranh vuông, ngang và dọc; chữ máy 1, 1,35, 2 và 2 đậm): tranh ghép xong và khung truyện không đổi cỡ ở cửa sổ
  nào. Vùng chữ của truyện ngắn đi 3 tới 21,5; dài thêm 1 ở 640 × 360, 821 × 440, 841 × 673 có thanh đáy 48 và 960 × 600
  không thanh, nơi khung truyện dừng trên mép vùng an toàn, và ở 960 × 600 có thanh đáy 48, nơi nút trước cách mép 19, nay
  16. Sau Skip cả ba nút và "Time played" nằm trọn trong khung truyện, hàng nút không phải cuộn, ba nút bấm được, không lỗi,
  ở mọi cỡ đã đo. Ở 1280 × 800 có thanh, chữ máy 1, số truyện phải cuộn sau Skip tăng từ 73 lên 86 trên 125 (đếm trên màn,
  mỗi tranh theo cỡ ảnh của nó); không thanh 86 cả trước và sau khi sửa (mục 17.2 ghi 90); 1024 × 768 có thanh vẫn cả 125;
  1366 × 1024 có thanh vẫn không truyện nào. Dù cuộn, "Time played" và ba nút vẫn trong khung ở cả 125 truyện. Số 73 và 90
  ở mục 17.2, 17.17, 17.23 và ở ghi chú đầu `vintage_tablet_side_test.dart` là trước khi sửa.
- **Chưa kiểm:** chưa chạy trên máy thật, chưa thử TalkBack trên máy thật. Màn này không có bản web.

## 20. Tên tranh màn dọc dưới nút menu; dòng đầu khung truyện viết hoa (29/12/2026)

- **Nguồn:** lời trong chat ngày 29/12/2026: tên tranh khi cầm dọc đứng sát nút menu, cần hạ xuống (nhắc lại lời ngày
  23/12, mục 10 và 10.2); lời chat, chưa phải §0. Comment issue #2 `8177558967` ghi việc này với hai điều: bàn không nhỏ đi, màn ngang
  giữ nguyên. Dòng "9 pieces · finished" ở đầu khung truyện: Paul thấy trên máy thật (`8178117360`), và trong chat cùng ngày
  chọn viết hoa "9 PIECES · FINISHED"; lời chat, chưa phải §0. Dòng dưới tên khi cầm ngang viết hoa "36 PIECES" theo cùng
  lần trả lời trong chat (điểm 6 dưới đây).
- **Mã, tên tranh:** `vintage_layout.dart`, bố cục dọc. Bàn vẫn tính đúng như trước, kể cả phần bàn nhường cho tên dài và
  phần tranh dọc cao thêm; sau đó tên chỉ lấy phần còn thừa quanh khung giấy, ngoài hai khe tối thiểu, và khung giấy đứng
  giữa phần còn lại. Thứ tự thử: (1) hạ hẳn xuống dưới nút: vùng tên bắt đầu cách mép trên vùng an toàn 52, chữ cách phần
  vẽ của nút ít nhất 12 (`spacing_min_dp`), cách mỗi bên 12 thay cho 44, không cao hơn khi đứng cạnh nút; (2) không đủ chỗ
  thì đứng cạnh nút nhưng cách phần vẽ của nút 12, mỗi bên 52, khi cỡ nhỏ nhất (17) vẫn vừa: tên nhỏ đi trong bậc đã chốt
  hoặc thêm dòng, lấy từ phần thừa, không lấy của bàn; phần thừa còn lại hạ tên thêm chút; (3) còn lại giữ như trước, mỗi
  bên 44, cách phần vẽ của nút 4. Mỗi tranh tính theo bàn của chính nó: bỏ luật cũ "tên đứng cùng chỗ dù tranh dáng nào"
  (ghi trong mã và ở mục 17.10, đoạn "Số mục 10"; không có trong luật), nên trong cùng một cửa sổ tranh ngang có thể hạ còn tranh vuông thì không.
  Hằng `portraitNameUnderKey` 52, `portraitNameUnderKeyInset` 12, `portraitNameKeyGap` 12. Màn ngang không đổi.
- **Đo bằng test widget, phông của game, mỗi tranh theo cỡ ảnh của nó, chữ máy 1, 125 tranh** (dưới nút / cạnh nút cách 12 /
  cách 4 như trước; trước khi sửa không tranh nào dưới nút):
  A23 384 × 856 có thanh: 83 / 40 / 2 (trước: 0 / 45 / 80); 390 × 844: 115 / 10 / 0 (0 / 46 / 79); 440 × 821: 45 / 77 / 3
  (0 / 65 / 60); máy thấp: 320 × 568: 0 / 106 / 19 (0 / 31 / 94), 360 × 640: 0 / 119 / 6 (0 / 45 / 80), 384 × 640:
  0 / 118 / 7 (0 / 56 / 69), 411 × 731 có thanh trạng thái 24 và thanh đáy 48: 0 / 118 / 7 (0 / 57 / 68); máy gập: 600 × 960
  cùng thanh: 15 / 110 / 0 (0 / 95 / 30), 673 × 841 cùng thanh: 0 / 123 / 2 (0 / 106 / 19); tablet: 768 × 1024 cùng thanh:
  0 / 124 / 1 (0 / 117 / 8), 800 × 1280 cùng thanh: 47 / 78 / 0 (0 / 118 / 7). Trên A23 hai tên còn cách 4 là hai tên
  Hokusai (`landscapes_1_10`, `landscapes_1_13`, năm dòng). Bàn không đổi cỡ ở cả 1375 lần đo. Để giữ 12 ở cạnh nút, 32 lần
  tên nhỏ từ 21 xuống 19 và 23 lần từ 19 xuống 17; không tên nào dưới 17, không tên nào bị cắt. Khoảng trên và dưới khung
  giấy lệch nhau nhiều nhất 25 ở mọi cửa sổ đã đo (trước là 29, ở 390 × 844). Màn ngang: tên và bàn của bảy tranh ở ba cửa
  sổ ngang giống hệt trước. Ở chữ máy 1,35 và 2, trên A23: 41 / 82 / 2 (trước: 0 / 24 / 101); 13 tên nhỏ đi một bậc (bốn từ 21
  xuống 19, ba từ 19 xuống 17, ba từ 17 xuống 15, ba từ 15 xuống 13), không tên nào dưới 17 tính cả chữ máy; bàn không đổi cỡ.
- **Mã, chữ trong tên:** `vintage_play_screen.dart`, tên khi cầm dọc. Cạnh nút, dòng của tên hẹp hơn trước 16 (mỗi bên 52 thay
  cho 44). Cách chọn cỡ chỉ hỏi tên có đủ chiều cao không, nên ở máy hẹp khi chữ máy từ 1,35 một chữ dài hơn dòng bị bẻ đôi ở
  cỡ to, tốn ít dòng hơn (một người đọc độc lập thấy ngày 29/12/2026: 360 × 822 khi chữ máy 1,35; 360 × 780 khi chữ máy 2 và
  chữ đậm; 344 × 882 có thanh). Nay cỡ nào làm một chữ dài hơn dòng (chừa 1 cho làm tròn, như khi cầm ngang) thì bỏ qua, trừ
  cỡ nhỏ nhất. Chỉ cỡ vẽ của tên đổi; bàn và chỗ của tên tính như trước. Ở chữ máy 1, cả 1375 lần đo ở trên giống hệt trước
  khi thêm bước này.
- **Mã, dòng đầu khung truyện:** `vintage_story_panel.dart` vẽ dòng này bằng chữ hoa, cỡ và độ đậm giữ nguyên (13, 700), và
  đưa cho máy đọc màn hình đúng chữ như trước ("9 pieces · finished"), để máy đọc thành chữ, không đánh vần. Chữ hoa rộng hơn,
  và ở khung truyện hẹp dòng không vừa một hàng ở cỡ 13. Ở đó dòng nhỏ đi vừa đủ (cỡ tính theo phần mười), không còn dấu ba
  chấm; nơi một hàng sẽ nhìn thấy dưới 11 (`kickerLeast`), dòng viết thành hai hàng, "9 PIECES" trên "FINISHED", cả hai ở cỡ
  vừa cả hai; máy đọc vẫn đọc nguyên câu. Nơi đã vừa giữ 13 một hàng. Đo bằng test widget, 9 và 36 mảnh, chữ máy 1, 1,35 và 2
  (cỡ nhìn thấy, tính cả chữ máy, ở 36 mảnh; một người đọc độc lập đo trước, ngày 29/12/2026, đã đo lại):
  - một hàng, nhỏ đi: 568 × 320 nhỏ nhất 12,0 (12,1 khi chữ máy 1); 600 × 480 có thanh trên 24 và dưới 48: 13,5; có thanh
    trên 24 và phải 48: 12,0 cả khi chữ máy 1; 640 × 360 có thanh trên 24 và phải 48: 13,8, có thanh trên 24 và dưới 48 hay
    không thanh: 15,4, các cỡ này khi chữ máy 1,35 và 2; 667 × 375: 16,6, chỉ 36 mảnh; 280 × 653 cầm dọc: 14,8; 240 × 600
    cầm dọc: 11,1 cả khi chữ máy 1;
  - hai hàng: 457 × 412 có thanh, 480 × 320, 500 × 384 có thanh trên 27 và phải 48, 520 × 360, 560 × 384 có thanh trên 27
    và phải 48: từ 13; 440 × 412 có thanh trên 24: 13,5; 428 × 384 có thanh trên 27 (nửa màn A23): 12,3; 420 × 360 có thanh
    trên 24: 11,5; 412 × 260: 10,7; 404 × 384 có thanh trên 27 (nửa màn A23): 10,0; 428 × 384 có thanh trên 27 và phải 48:
    8,9, nhỏ nhất đã đo. Ở 533 × 320, 9 mảnh một hàng 11,1, 36 mảnh hai hàng 13.
  Trước khi sửa, chữ thường đã bị cắt ở 568 × 320 khi chữ máy 1,35 và 2; ở các cửa sổ thêm chưa đo chữ thường. Đầu khung
  truyện hai hàng không chạm huy hiệu ở góc (VKC-03). Ở các cửa sổ khác đã đo (sáu cửa sổ dọc khác, gồm 600 × 960 và
  800 × 1280; A23 cầm ngang, 732 × 412 có thanh, 821 × 440, 960 × 600, 841 × 673, 1280 × 800) dòng giữ 13 một hàng.
- **Mã, dòng tác giả ở màn hoàn thành:** `vintage_play_screen.dart`. Manifest ghi người vẽ khuyết danh là "anonymous", chữ
  thường; năm tranh (`maps_1_02`, `maps_1_12`, `maps_1_23`, `landmarks_1_06`, `landmarks_1_13`) hiện "anonymous · năm". Nay
  vẽ "Anonymous", như các dòng khác của màn hoàn thành viết hoa chữ đầu; manifest không đổi, tên khác vẽ đúng như ghi (tên có
  "van" hay chữ thường đầu khác giữ nguyên). Việc này theo điểm 2 của `8178117360` (rà các dòng khác trên màn hoàn thành).
  Không thấy luật nào nói cách vẽ dòng tác giả: S1-01 chỉ ghi `creator` lấy từ `creator.name`.
- **Mã, dòng dưới tên khi cầm ngang:** `vintage_play_screen.dart`. Dòng đếm mảnh dưới chủ đề viết hoa, "36 PIECES", như dòng
  đầu khung truyện; máy đọc màn hình vẫn được đưa chữ "36 pieces" để đọc thành chữ. Cỡ 13, độ đậm thường, như trước. Ở cột tên
  hẹp, dòng nhỏ đi vừa đủ để trọn một hàng, tùy tranh (cách tìm cỡ dùng chung với dòng đầu khung truyện,
  `VintageTextMeasure.sizeOnOneLine`); dòng giữ chiều cao như ở cỡ 13 (`strutStyle`), nên tên ở trên đứng đúng chỗ cũ.
  Đo 125 tranh ở 36 mảnh (một người đọc độc lập đo trước, đã đo lại): 568 × 320, cột hẹp nhất 62: chữ máy 1, 26 tranh nhỏ đi;
  chữ máy 1,35 và 2, 67 tranh, nhỏ nhất 12,3 tính cả chữ máy (11,7 khi bật chữ đậm), và trước PR này 43 tranh ở đó chỉ còn
  hiện số; 640 × 360 có thanh trên 24 và phải 48, chữ máy 1,35 và 2: 34 tranh, nhỏ nhất 13,5, trước chỉ hiện số ở 19 tranh (20 khi bật chữ đậm);
  640 × 360 không thanh, 667 × 375 và A23 cầm ngang: không tranh nào nhỏ đi. Màn dọc không đổi: dòng "ANIMALS · 36 PIECES"
  vốn đã viết hoa.
- **Test:** thêm `vintage_name_key_test.dart`, 242 ca, và `vintage_side_count_test.dart`, 168 ca. VNK-04 tới VNK-06 và VKC-03,
  VKC-04 do một người đọc độc lập viết, gộp vào đây (VKC-03 thêm hai nửa màn A23); các ca khác do chính phiên viết mã viết và
  khoá, không độc lập; cần code owner duyệt.
  - VNK-01: A23, 125 tranh: bàn đúng cỡ như `main`, mỗi tên dưới nút (cách mỗi bên 12) hoặc cách nút 12, trừ đúng hai tên
    Hokusai; tên đủ, không dưới 17; đếm 83 / 40 / 2. VNK-02: mười cửa sổ dọc khác, bảy tranh: bàn như `main`, chỗ của tên như
    đã đo. VNK-03: ba cửa sổ ngang, bảy tranh: tên và bàn như `main`. VNK-04: A23, 125 tranh: cỡ tên 21 ở 112 tranh, 19 ở 6, 17
    ở 7. VNK-05: 384 × 428 có thanh đáy 48, khe đã khép: tên giữ chỗ cũ, mỗi bên 44. VNK-06: ba cửa sổ hẹp khi chữ máy 1,35 và
    2 đậm, bảy tranh: không chữ nào bị bẻ đôi, cỡ thấy được từ 17. VNK-07: 344 × 882 có thanh khi chữ máy 1,35 và 360 × 822 khi
    chữ máy 2 đậm: tên và bàn đúng chỗ đã đo. VNK-08: 568 × 320 khi chữ máy 1,35, ba tranh có dòng đếm nhỏ đi: tên khi cầm
    ngang đứng đúng chỗ như `main`.
  - VKC-01: bốn cửa sổ dọc và ngang, 9 và 36 mảnh, chữ máy 1, 1,35 và 2, sáng và tối: dòng đầu khung truyện vẽ chữ hoa, máy
    đọc đọc chữ như trước, một hàng, cỡ 13. VKC-02, 108 ca: sáu cửa sổ giữ một hàng (568 × 320, 600 × 480 có thanh, 640 × 360
    có và không có thanh, 667 × 375, 280 × 653), 9, 16 và 36 mảnh, chữ máy 1, 1,35 và 2, sáng và tối: trọn một hàng, giữ 13 nơi
    vừa, nơi không vừa thì không nhỏ hơn mức cần (lớn thêm 0,1 là không vừa) và không nhỏ hơn số đã đo. VKC-03, 60 ca: mười cửa
    sổ, 9 và 36 mảnh, chữ máy 1, 1,35 và 2 đậm: hai hàng ở sáu cửa sổ hẹp, một hàng ở bốn cửa sổ còn lại, không bị cắt, đọc
    nguyên câu, không chạm huy hiệu, không nhỏ hơn số đã đo. VKC-04: năm tranh khuyết danh hiện "Anonymous". VKC-05: cỡ 13 và
    chữ đậm của dòng, mức 11.
  - VSC-01, 168 ca: bảy cửa sổ ngang (568 × 320, 640 × 360, A23, 732 × 412 có thanh, 821 × 440, 960 × 600, 1280 × 800 có thanh
    trạng thái), 9, 16 và 36 mảnh, chữ máy 1, 1,35, 2 và 2 đậm, sáng và tối: dòng dưới tên viết hoa, độ đậm thường, máy đọc
    đọc chữ thường, trọn một hàng, giữ 13 nơi vừa và không nhỏ hơn mức cần nơi không vừa; dòng phải có mặt ở mọi ca.
  - Bản hỏng đều làm đỏ. Phần tên: không bao giờ hạ dưới nút, đứng cạnh nút cách 44, bàn nhường 20 cho tên, bỏ bước bỏ qua cỡ
    làm gãy chữ (3 ca), tên cạnh nút không thêm dòng từ phần thừa (1 ca), đo chiều cao theo bề rộng cũ 44 mỗi bên (2 ca), bỏ
    điều kiện khe đã khép (1 ca), bỏ trần chiều cao khi ở dưới nút (1 ca), bỏ trần khoảng hạ khi ở cạnh nút (1 ca), bỏ chiều
    cao giữ cho dòng đếm (VNK-08, 3 ca). Dòng đầu khung truyện: bỏ chữ hoa, bỏ chữ cho máy đọc, không bao giờ nhỏ đi (126 ca),
    luôn 12 (210 ca), nhỏ hơn mức cần 0,2 (86 ca), luôn một hàng (36 ca), bỏ "Anonymous" (1 ca). Dòng dưới tên: bản cũ (168
    ca), luôn 13 (18 ca), nhỏ hơn mức cần 0,2 (18 ca), bỏ chữ cho máy đọc (168 ca), đậm (168 ca), đo không tính chữ đậm (6 ca).
  - Sửa test cũ: VLS-01 (390 × 844), VRB-01 (bốn cửa sổ dọc ghim số, và tên không còn cùng chỗ với bàn vuông khi cầm dọc),
    VMC-01 tới 03 (dưới nút cách mỗi bên 12; bước cuối là 4, không phải 12), VPN-01 và VPN-05 (dùng "The Rocky Mountains,
    Lander's Peak", hai dòng; "Views of Rome: The Pantheon" nay một dòng dưới nút). Các ca tìm dòng đầu khung truyện tìm theo
    chữ hoa (`vintage_finish_test.dart`, `vintage_bugfix_test.dart`, `vintage_long_name_test.dart`, `vintage_shell_test.dart`)
    hay theo khoá (VLN-10, vì ở test không nạp phông của game dòng có thể xuống hai hàng); ca đọc thứ tự cho máy đọc trong
    `vintage_long_name_test.dart` không phải sửa. Hai nhóm VLN-17 tìm "9 PIECES" khi cầm ngang.
- **Chỗ lệch để Paul thấy khi ký:** (1) mục 18 ghi tên đứng giữa, chừa 44 mỗi bên; nay dưới nút chừa 12, cạnh nút 52 khi cỡ
  17 vẫn vừa. (2) Luật cũ trong mã "tên đứng cùng chỗ dù tranh dáng nào" bỏ. (3) Tên ở cạnh nút có thể nhỏ từ 21 xuống 19,
  hoặc 19 xuống 17, để giữ 12; sàn 17 của erratum PLAY-1 §2.20 (VINTAGE) giữ nguyên. (4) Dòng đầu khung truyện: bảng so ở
  ALBUM-UI.md ghi PR #205 "16 pieces · finished", chữ thường; nay viết hoa. (5) Ở các cửa sổ có khung truyện hẹp kể trên,
  dòng đó nhỏ hơn 13 để không bị cắt, một hàng từ 11,1; chưa có lời của Paul hay của người dùng về cách sửa này.
  (6) Khi cầm ngang, dòng dưới tên viết hoa "36 PIECES": trong chat cùng ngày, gợi ý này được đưa ra cùng câu hỏi có đẩy cả
  vào PR #216 không, và câu trả lời là đẩy; lời chat, chưa phải §0. (7) Ở cột tên hẹp, dòng đó nhỏ hơn 13,
  nhỏ nhất 12,3 tính cả chữ máy (11,7 khi bật chữ đậm). (8) Nơi một hàng sẽ nhìn thấy dưới 11, dòng đầu khung truyện viết hai
  hàng; ở nửa màn A23 cầm ngang nhỏ nhất 10,0, và 8,9 khi có thêm thanh phải 48. (9) Dòng tác giả "Anonymous" thay cho
  "anonymous" của manifest, chỉ khi vẽ ở màn hoàn thành; manifest không đổi. Erratum PLAY-1 §2.20 (VINTAGE) không có câu nào về chỗ của tên so với nút hay về
  cách viết các dòng này, nên không câu luật nào phải đổi. Cả chín điểm đều chưa phải §0; (5), (8) và (9) chưa có lời của
  Paul hay của người dùng.
- **Chưa kiểm:** chưa chạy trên máy thật. Màn này không có bản web. Phòng build ghi ở `8178163958` rằng khi tắt cả ba tỉ lệ
  hoạt ảnh của máy, thả mảnh cuối qua adb ba lần không ăn; một phép thử tạm (không nằm trong PR) kéo mảnh cuối và mảnh thường về ô với
  giảm chuyển động bật từ đầu hay bật giữa ván, ở 384 × 729 và 412 × 915, đều ăn, nên chưa thấy đường nào trong mã gây ra.

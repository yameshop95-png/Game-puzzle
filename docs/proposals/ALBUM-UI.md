# ALBUM-UI — giao diện "Mảnh cuối" cho PaperFox (bản nháp để soát, chưa phải contract)

**Trạng thái:** bản nháp để bên soát và Paul xem. PR này chỉ thêm tài liệu, một bản
dựng thử bằng HTML, các script kiểm (`ALBUM-UI/tools/`) và ảnh kiểm vào `docs/proposals/`. Không có dòng code game, test, contract,
`config/`, `content/` hay CI nào bị đổi.

**Trạng thái sau khi gộp.** PR #208 đã gộp vào `main` ở `5ef0646`, theo §0 của Paul ở head `72d9664` (8101697022, trên
trang PR #208): giữ ba quy tắc cửa sổ nhỏ, nhận "Tranh tự sáng", nhận độ tối khoảng 53% và đĩa khoá 18–34 dp cho bản nháp
này, khi dựng vào game sẽ chốt lại bằng erratum riêng; hai tệp nhận diện giữ nguyên văn. PR #205 đã gộp ở `1fdbc2e`, theo §0 ở
head `7ac1446` (issue #2, 8110500152). Các chỗ ghi "chưa phải §0", "chờ §0" hay "chưa gộp" dưới đây là trạng thái lúc viết.

Yêu cầu ngày 23/12/2026 (bản Paul và James thống nhất, issue #2, 7984908946): một giao diện hoàn toàn mới, mang bản sắc riêng của PaperFox, không
chung chung, không giống bộ giao diện có sẵn, không có vẻ "AI vẽ"; luật chơi hiện tại giữ nguyên.
Các chỗ lệch contract kê ở mục 5; phần đã có §0 thì theo đoạn trạng thái ở trên. Sau khi PR này mở, James yêu cầu thêm một chỗ ở
màn hoàn thành (mục 3, điểm 9; issue #2, 7975777654); thay đổi đó đã có trong bản dựng thử ở đây.

**Vòng sửa sau bản soát (23/12/2026).** Phòng Game design đã soát PR này ở head `5d14e94` và đăng
kết quả trên issue #2 (7975777654): cần chỉnh cả mã lẫn tài liệu, 16 mục, kèm 13 câu hỏi cho Paul. Commit thứ
tư của PR sửa các mục không cần ai quyết (lỗi trong bản dựng thử, script, và các chỗ tài liệu ghi
sai hoặc ghi thiếu). Các mục tuỳ vào câu trả lời của Paul thì **không đổi thiết kế**: bản nháp giữ
như đã chốt, và mục 5 kê từng điểm kèm điều khoản contract. Mục 10 đối chiếu từng mục và từng câu
hỏi của bản soát với tài liệu này.

**Vòng theo câu trả lời trong chat (23/12/2026, commit thứ năm).** Sau bản soát, chủ dự án trả lời
các câu hỏi theo số trong chat (issue #2, 7982760827 ghi câu 1, 3, 5, 8 tới 12), rồi nói rõ thêm một phần câu 2, câu 4, 6, 7 và sửa câu 9 vào buổi chiều (7983099781; câu 13 ở 7983270392). Bên dựng nháp không tự
xác minh được tin nào là của James, tin nào là của Paul, nên **các câu trả lời này chưa phải quyết
định của Paul**: điểm nào đổi contract đã khoá vẫn chờ Paul ghi trên PR. Commit thứ năm dựng các
câu trả lời rõ vào bản dựng thử: thanh trên màn chơi chỉ còn nút lùi và Restart; nút Skip hiện sẵn
và bấm là hiện ngay ba nút; "Next painting" có luật; tranh chưa mua ở màn chính hiện mờ, có ổ khoá
(`4bea8e4` thay luật này: chưa mua thì màn chính chỉ đổi giữa hai bức free, không ổ khoá; mục 2).
Mục 11 ghi đủ 13 câu.

**Câu 4, trả lời thêm lúc 17:52 và 17:55 (commit thứ sáu).** Màn hoàn thành hiện cả bức tranh. Bàn
chơi của nhóm tranh tỉ lệ gốc (không có `jigsaw_framing`) là hình chữ nhật đúng hình bản in, cạnh
dài tối đa 1,5 lần cạnh ngắn, game không cắt vuông thêm; nhóm `focal_crop` giữ bàn vuông (issue #2, 7983099781 mục 2 và 3; 7982885018). Commit thứ
sáu dựng cả hai, cũng là lời trong chat, chưa phải quyết định của Paul.

**Bộ tài liệu nhận diện trong PR (commit `6fac6f8`) và commit thứ bảy.** Tài khoản chủ repo đã đưa
vào PR thư mục `docs/proposals/NHAN-DIEN-PAPERFOX/`: bản báo cáo gửi bên dựng, bản rà khác biệt
`RA-KHAC-BIET-2026-12-23.md` và hai concept, ghi là của Paul; commit `ca93fc4` sửa mục 1 của bản báo
cáo để bỏ panorama. Bên dựng nháp để nguyên thư mục đó.
Mục 12 đối chiếu bản dựng thử với năm yếu tố và danh sách cấm của bộ tài liệu. Ba chỗ lệch được sửa ở
commit thứ bảy theo câu trả lời trong chat lúc 19:07 ngày 23/12 ("Sửa cả ba"; lời trong chat, không có ghi nhận trên issue #2), cũng chưa phải quyết
định của Paul: tên tranh không còn bị cắt bằng dấu ba chấm; nhãn có số catalogue; bàn chơi có khung
trong phần lề sẵn có.

**Hộp Restart (commit thứ tám).** Trong chat 23/12, chủ dự án trả lời lúc 22:44 "Giữ như cũ", lúc 22:45 "Chỉ thêm nút setting", lúc 22:46
"Đổi thứ tự keep playing , restart và setting" (lời trong chat, không có ghi nhận trên issue #2). Commit thứ tám giữ hộp hỏi lại, thêm dòng Settings và
xếp các dòng dưới câu "Start this puzzle again?" theo thứ tự Keep playing, Restart, Settings. Thanh
trên vẫn chỉ có nút lùi và Restart. Đây cũng là lời trong chat, chưa phải quyết định của Paul. Còn mở:
câu 2 (bức kế là Masterpiece hoặc đã giải). Bốn tranh thay ở câu 5: phòng build ghi Paul đã duyệt tranh và truyện qua
chat (7978237662, 7980100775), và ngày 25/12 người dùng xác nhận trong chat điều phối là đã duyệt (D6, 8058699930); chưa phải
§0 (mục 21).

**Hộp Restart nền tối và bản soát `54646e9` (commit thứ chín).** Lúc 23:11 ngày 23/12, chủ dự án nhắc hộp mới cần có "cả 2 bản dọc ngang sáng tối" (lời trong chat, không có ghi nhận trên issue #2). Ở commit thứ tám hộp
và phần Settings vẫn nền trắng khi chơi nền tối; commit thứ chín đổi cả hai sang nền nâu sẫm của game
khi chơi nền tối. Lúc đó bản dựng thử chỉ có màn dọc (mục 5, điểm 32), nên hộp ở màn ngang thuộc PR #205; máy tính
bảng cầm ngang có từ 24/12 (mục 19), điện thoại cầm ngang vẫn chưa.
Lúc 23:16, chủ dự án trả lời "Sửa cả hai PR" (lời trong chat, không có ghi nhận trên issue #2): sửa các mục của bản soát `54646e9` của phòng Game
design (issue #2, comment 7991472667) không cần Paul quyết. Mục 13 kê từng mục: phần đã sửa, phần
nằm trong tệp của Paul để nguyên, và năm câu hỏi chờ Paul. Cả hai câu là lời trong chat, chưa phải
quyết định của Paul.

**Năm câu hỏi của bản soát `54646e9` (commit thứ mười).** Lúc 23:32 ngày 23/12, năm câu được đưa ra
trong chat, mỗi câu kèm một gợi ý, và câu trả lời trong chat chọn cả năm gợi ý (ghi nhận ở issue #2, 7992814437). Tài
khoản dùng chung nên bên dựng nháp không biết ai bấm; đây là lời trong chat, chưa phải §0 của Paul. Commit thứ mười dựng ba câu:
tên tranh luôn hiện đủ ở mọi màn, tên dài xuống dòng và nhỏ lại, không rút gọn (câu 1); số "No. N"
giữ cố định theo chỗ treo (câu 2); tai mảnh trên ô chữ nhật theo công thức của PLAY-1 §2.5 (câu 5).
Câu 3 (khung bàn trên nền tối) và câu 4 (trần 1,50 với tranh dọc) giữ như cũ. Mục 13 ghi từng câu.

**Hộp Restart ba dòng, "Settings" và bản soát `d61460b` (commit thứ mười một).** Ghi chép của phòng
Game design lúc gần nửa đêm 23/12 (issue #2, 7993440410 và 7993753787) ghi hộp Restart hai dòng,
không hỏi lại; bản soát `d61460b` (7993689995, R1) theo ghi chép đó. Lúc 7:34 sáng 24/12, khi được hỏi
giữ kiểu nào, câu trả lời trong chat là "Ba dòng, có hỏi lại" (ghi ở 8008387645): hộp giữ như đã dựng (câu "Start this
puzzle again?", rồi Keep playing, Restart, Settings), và hai ghi chép kia cũ hơn câu trả lời này. Cùng
buổi sáng, "Settings" có chữ s được xác nhận cho mọi chỗ trong game (phòng Game design ghi ở
8007657811); menu chính của bản nháp đổi "Setting" thành "Settings". Commit thứ mười một cũng sửa các
mục khác của bản soát không cần Paul quyết (mục 14). Tất cả là lời trong chat, chưa phải §0 của Paul.

**Settings trong ván, nhãn Restart và tiếng Anh cho cả bản nháp (commit thứ mười hai).** Bản soát
`b167721` (issue #2, 8008869417) ra ba mục nhỏ trong tài liệu và hỏi lại hai câu. Lúc 8:11 sáng 24/12,
câu trả lời trong chat là "Dựng cả ba mục" (ghi ở 8009163431 mục 1): Settings trong ván có Sound, Theme và Keep screen on, như bản
nháp đã dựng. Nhãn trong hộp là "Restart"; "Play again" giữ ở màn hoàn thành khi đã ghép xong, "Restart"
chỉ dùng khi đang chơi (câu trả lời 3, sáng 24/12, ghi ở 8008869064). Lúc 8:10, trong phòng Game design
có câu "toàn bộ phải bằng tiếng anh hết" (ghi ở 8008966320): từ commit thứ mười hai, thanh công cụ, bảng
tuỳ chọn, tiêu đề, mô tả và `lang` của trang bản nháp cũng bằng tiếng Anh. Tài liệu nội bộ, kể cả tệp
này, vẫn viết tiếng Việt. Mục 15 kê từng mục. Tất cả là lời trong chat, chưa phải §0 của Paul.

**Tên tranh không nhỏ hơn 17 (commit thứ mười ba).** Lúc 8:25 sáng 24/12, trong chat phòng build, Paul
chốt cỡ nhỏ nhất của tên tranh là 17, tính bằng sp trong app thật, và áp cho cả bản dựng thử này (issue #2,
8009455554, mục 3; ngày 25/12 người dùng xác nhận đổi lại trong chat điều phối: 17 là cỡ nhìn thấy, không phải sp,
8050884949 mục 4, mục 21); luật tên dài ở 8008869064 mục 2: tên luôn đủ, xuống dòng, không "…", thu chữ trước,
nhỏ nhất 17, rồi bàn nhường chỗ, bàn nhỏ quá 10% thì dừng và trình lại. Đo ở bản dựng thử (`tools/t14_floor.js`, mục 16), tên
Hokusai dài nhất cả bộ làm bàn phải nhỏ đi 14 đến 21% ở cửa sổ 440×767 (khung cỡ A23) và cửa sổ nhỏ hơn. Trình lại trong chat, câu trả
lời lúc 9:50 sáng 24/12 là "Ok cho nhỏ hơn 10% đi" (cùng ý ghi cho PR #205 ở 8050842069 mục 3 và 8050884949 mục 2): cho bàn nhỏ đi quá 10% khi cần. Commit thứ mười ba dựng
theo đó; mục 16 ghi số đo. Tất cả là lời trong chat, chưa phải §0 của Paul. Số catalogue "No. N" và khung
bàn nền tối giữ nguyên (văn bản thống nhất, issue #2 comment 8011856107, L7 và D1): có lời xác nhận trong chat tối 23/12
(7992814437), 8010993382 đưa hai mục này về chờ xác nhận lại, và ngày 25/12 người dùng xác nhận cả hai trong chat điều phối
(8058699930): số cố định, tranh thay mang số của chỗ cũ; khung bàn nền tối giữ như hiện tại. Chưa phải §0 (mục 21).

Các thay đổi ngày 24/12 dưới đây (vòng 15 và 16) làm ở máy và vào PR cùng nhau ở `4bea8e4` (vòng 17);
hai commit giữa (`13395e1`, `45a3165`) chỉ đổi tài liệu.

**Màn hoàn thành không còn tên ở trên (vào PR ở `4bea8e4`).** Lúc 10:43 sáng 24/12, câu trả lời trong chat là: tên ở trên "bỏ đi luôn", tranh to
ra và phần đọc truyện rộng ra, áp cho mọi tranh; tên chỉ hiện ở phần truyện, tên ngắn "cỡ chữ bình thường",
tên dài "thu nhỏ lại 10%-15%" (lời 10:43 có ghi ở 8049385570). Bản đầu cho tên dài 15 px; khi xem cỡ đó chủ dự án hỏi "Tên chủ đề mà nhỏ hơn chữ đọc truyện nhìn có mất cân đôi k", rồi lúc 12:26 nhận cỡ 18: "Ok nhé" (lời trong chat, chép ở `VINTAGE-PLAY.md` mục 17). `4bea8e4`
dựng theo đó, cùng luật với PR #205 để hai bên khớp (cỡ 18 có ghi nhận ở 8050884949 mục 1): tên thu từ 21 xuống 18 px cho vừa hai dòng; tên cần quá hai
dòng ngay ở 18 px giữ 18 px và xuống dòng. 18 nhỏ hơn cỡ thường 21 là 14%, tên luôn to hơn chữ truyện và không đi
dưới sàn 17 của 8009455554 mục 3. Mục 18 ghi số đo. Vòng 18 sửa luật này cho đúng `titleSizeFor` của PR #205 ở
head `4032c41`: chỉ xuống dưới 18 khi một chữ rộng hơn dòng, không bao giờ dưới cỡ chữ truyện, và ở máy tính bảng hai cỡ
nhân theo cỡ chữ truyện (mục 21). Lời trong chat, chưa phải §0. Màn chơi và nhãn màn chính giữ
sàn 17 như cũ.

**Nút menu ba gạch, màn hoàn thành không có nút ở trên (cũng vào PR ở `4bea8e4`).** Lúc 10:28 sáng 24/12, chủ dự án nhắn thay nút lùi và nút Restart bằng "nút 3 gạch hoặc 3 chấm" gồm Back to Home, Keep Playing, Restart, Settings, phần Settings bên trong như cũ. Lúc 11:27, câu trả lời là "Cỡ 17 3 gạch, mấy bức tranh vuông k làm to thêm được hả, vì khi bỏ tên chủ đề và 2 icon đi thì khoảng trống rất nhiều" (lời trong chat, chép ở `VINTAGE-PLAY.md` mục 17). `4bea8e4` dựng: màn chơi có một nút
ba gạch bên trái, tên tranh vẫn nhỏ nhất 17 px; menu có Back to Home, Keep Playing, Restart, Settings (menu này có ghi nhận ở 8052005632 mục 1); Restart vẫn
hỏi "Start this puzzle again?" với Restart và Keep Playing. Màn hoàn thành không còn nút nào ở trên (lối ra là các
nút trong khung truyện); bản in lên sát đỉnh khung game và dùng hết bề rộng khi đủ cao. Mục 18 ghi số đo. Lời trong
chat, chưa phải §0; thanh trên đổi PLAY-1 §2.20, Paul cần ghi lại.

**Huy hiệu 16/16 và ảnh tranh nét (cũng vào PR ở `4bea8e4`).** Lúc 12:26 trưa 24/12, cùng tin "Ok nhé", chủ dự án
nhắc huy hiệu ở góc khung truyện ("logo icon 100%") chạm đường viền trong ở cạnh trên mà bên phải còn hở (lời trong chat, không có ghi nhận trên issue #2). Huy hiệu nay
cách đường viền trong đều 10 px ở trên và bên phải, giữ cỡ 64. Trước đó trang nháp chỉ có bản lớn của 19 tranh, các tranh khác ở màn xem tranh phóng ảnh tường cao 264 lên. Trang nháp riêng
nay có bản lớn (1100 px cạnh dài) của cả 125 tranh, cắt từ ảnh `play.webp` trong `content/packs/` của game như
`prep2.py` làm (`tools/prep_large.py`). PR này không thêm các ảnh đó để repo công khai không nặng thêm khoảng 15 MB:
bản sao ở `prototype/` vẫn giữ 19 bản lớn, các tranh khác ở màn xem tranh dùng ảnh tường. Bấm vào ô tranh trên tường
là bắt đầu tải bản lớn, và khung tranh chỉ mở khi bản lớn đã sẵn, nên chuyến bay không dừng ở ảnh mờ. Lời trong chat,
chưa phải §0. Mười tranh màn chính lúc đó chỉ đạt khoảng 62 đến 84% độ nét iPhone cần ở 3x (tính từ cỡ `img/h-*.webp` và `heroGeom()` ở
440×821, chưa chạy), vì `play.webp` của game dài nhất 1600 px; muốn nét đủ thì cần ảnh gốc lớn hơn cho mười tranh đó. Việc này chờ Paul và phòng dựng quyết, bản nháp chưa đổi.

**Đầu khung truyện cuộn theo truyện (cũng vào PR ở `4bea8e4`).** Lúc 13:32 trưa 24/12, câu trả lời trong chat là
"Nếu cuộn tên chủ đề thì là cuộn lên hết luôn cả ngang dọc" và "Cả tên ngắn tên dài luôn cho gọn" (ý cuộn cùng truyện có ghi ở 8050884949 mục 1). Ở màn hoàn thành,
dòng No., tên, tác giả và huy hiệu 16/16 nay là phần đầu của chữ cuộn, với mọi tên. Lúc mở, đầu khung hiện đủ ở trên
và huy hiệu vẫn cách đường viền trong 10 px ở trên và bên phải. Khi kéo đọc, đầu khung và huy hiệu lên cùng chữ, bị cắt
ở đường viền trong, không đè lên tranh hay lên chữ; kéo ngược lại thì hiện lại. Skip vẫn hiện ngay Time played và ba
nút. Huy hiệu bay từ màn chơi trên lớp riêng: lúc bay và lúc đếm nó đi theo độ cuộn, rồi được vẽ vào chính đầu khung
nên cuộn liền với chữ. Cỡ tranh và khung truyện không đổi. Lúc đó bản nháp chỉ dựng màn dọc (máy tính bảng cầm ngang có từ
24/12, mục 19); màn ngang của điện thoại ở PR #205. Lời trong
chat, chưa phải §0; màn hoàn thành của game có hợp đồng riêng (UI-3, UI-3.1, S4-05), việc ghi lại thuộc Paul.

**Màn khởi động không còn vỡ (cũng vào PR ở `4bea8e4`).** Lúc 14:29 trưa 24/12, chủ dự án báo "màn hình khởi động bị lỗi
như này" (lời trong chat, không có ghi nhận trên issue #2): bảng gỗ PaperFox và nút ba gạch chồng lên nhau ở góc trái, không có tranh, phòng tối, con cáo lệch phải. Hai đường dẫn tới đúng hình đó, cả hai tái
hiện được trên WebKit máy tính (`tools/boot/`):

- Ảnh bìa màn chính (`img/h-<id>.webp`) không tải được: lệnh vẽ ảnh hỏng báo lỗi "in the 'broken' state", màn chính
  dừng giữa chừng, bảng tên và nút menu nằm ở chỗ mặc định chồng lên nhau, màn mở đầu không chạy nên phòng tối.
- Trang được xếp khi khung còn hẹp hoặc bằng 0 (app có thể dựng trang trước khi hiện) và máy không báo đổi cỡ: màn chính
  xếp theo khung hẹp và không tự xếp lại. Ở khung cỡ 0, khung vẽ của từng mảnh nhận cỡ âm, trình duyệt hiểu thành
  khoảng bốn tỉ điểm ảnh và treo.

`4bea8e4` chặn cả hai:
mảnh chưa có ảnh vẽ màu thẻ thay vì báo lỗi, ảnh bìa hỏng thì dùng ảnh vuông của tranh, ảnh đến muộn thì vẽ lại; màn
chính chỉ dựng khi khung ít nhất 240×420, trước đó hiện màn chờ (phòng tối, chữ PaperFox, con dấu cáo); khung đổi cỡ
thì tự đo lại, kể cả khi máy không báo (theo dõi cỡ của chính khung, và nhìn lại bốn lần mỗi giây trong sáu giây đầu);
màn mở đầu cũng chạy ở lần chạm đầu hoặc sau ba giây nếu app vẫn báo trang đang ẩn; phông và ảnh lúc mở chờ nhiều
nhất năm giây rồi hai giây nữa. Lúc mở, trang không tải tệp ảnh lớn nào (125 bản lớn chỉ tải
ở màn xem tranh và màn chơi), nên chúng không làm lúc mở nặng hơn.

**Chữ PaperFox kiểu 3 (cũng vào PR ở `4bea8e4`).** Lúc 14:31 và 14:34 trưa 24/12, chủ dự án hỏi chữ PaperFox có
kiểu nào "nhẹ nhàng mềm mại" hơn, rồi chọn "Kiểu 3" (lời trong chat, không có ghi nhận trên issue #2): phông Berkshire Swash (Astigmatic, giấy phép SIL Open
Font License 1.1). Tệp phông lấy nguyên từ `github.com/google/fonts` (`ofl/berkshireswash/`), kèm `fonts/OFL-BerkshireSwash.txt`;
phông này chưa có trong `assets/fonts/` của game. Chỉ chữ PaperFox trên bảng gỗ màn chính và ở màn chờ đổi; tên tranh và
chữ khác giữ nguyên. Cỡ 32 khi vừa; chữ canh giữa bảng, mỗi bên hở ít nhất 12% bề rộng bảng, nên máy hẹp thì cỡ chữ lùi
tới khi vừa (26 ở 440×821 và cỡ A23; `tools/t21_mark.js`). Lời trong chat, chưa phải §0.

**Màn chính theo gói đã mua (cũng vào PR ở `4bea8e4`).** Lúc 16:31 chiều 24/12, chủ dự án viết: "khách chưa mua gói
thì em random 2 tấm free thôi, khi nào khách mua gói thì mới random 10 tấm" (lời trong chat, chép ở issue #2, 8166379728 việc 1, chưa phải §0; nửa đầu chép ở `tools/prep4.py` dòng 20–21). Hai bức đầu của mỗi chủ đề là free (`freePuzzlesPerTheme` 2 trong `config/game_config.json`), và trong
10 bức đã chọn chỉ landmarks_1_02 (Canaletto) là free. Bức free thứ hai là landscapes_1_02, Jalais Hill, Pontoise
(Pissarro, 1867), không phải Masterpiece; người dựng chọn, chủ dự án chưa xác nhận, nên đổi bức khác chỉ cần sửa một dòng
`TURN_FREE` trong `js/app.js` và một mục trong `tools/prep4.py`. Chưa mua gói: màn chính chỉ đổi qua lại hai bức này,
không ổ khoá, nút Continue vào chơi luôn. Đã mua: đủ 10 bức như trước. Bức nhớ từ lần mở trước mà thuộc danh sách kia
thì lần mở này lấy một bức bất kỳ của danh sách đúng. Công tắc Bought trong Options đổi danh sách ngay: ở màn chính thì
sang bức kế, có màn mở đầu; ở phòng tranh thì đổi lặng lẽ; ở màn chơi và màn hoàn thành thì giữ bức đang chơi. Ảnh màn
chính của Jalais Hill cắt từ `play.webp` của game bằng `tools/prep4.py` (`ONLY=landscapes_1_02`), vào trong 2% mỗi cạnh
để không lộ viền khung mảnh của tệp gốc. Lời trong chat, chưa phải §0; game thật chọn tranh màn chính thế nào là việc của
PR #205 và Paul.

**Dòng Jigsaw Puzzles dưới chữ PaperFox (cũng vào PR ở `4bea8e4`).** Lúc 16:32, chủ dự án viết: "logo paperfox em để
hàng chữ nhỏ vừa ở dưới nữa là Jigsaw Puzzles" (lời trong chat, không có ghi nhận trên issue #2). Dưới chữ PaperFox trên bảng gỗ, và ở màn chờ, có thêm dòng JIGSAW
PUZZLES: chữ in hoa giãn bằng Atkinson Hyperlegible Bold của game, như dòng chủ đề trên nhãn tranh; cỡ khoảng một phần ba
chữ PaperFox, không dưới 8,5 px và không rộng hơn chữ PaperFox (9,4 px ở 440×821 và cỡ A23; `tools/t21_mark.js`). Mỗi dòng canh giữa bảng theo
chiều ngang, cả cặp canh giữa theo chiều dọc, dòng nhỏ không chạm chân chữ p. measureText của WebKit (Safari cũng là
WebKit) không cho biên trái phải của nét chữ, nên mỗi dòng đo theo
hộp của chính nó trên trang, bỏ khoảng giãn sau chữ cuối. Đo lại trên ảnh chụp (`tools/inkcheck.py`): hai bên lệch nhau
dưới 1 px ở cả bốn cỡ. Lời trong chat, chưa phải §0.

**Hiệu ứng logo khi mở app (cũng vào PR ở `4bea8e4`).** Lúc 17:51 chiều 24/12, chủ dự án hỏi: "Hiệu ứng lần đầu mở
app đâu logo mảnh ghép lại đó" (lời trong chat, không có ghi nhận trên issue #2). Đó là bản PaperFoxtail v11 với âm A, chốt ngày 15/12 và đã có trong game
(`harness/contracts/SPLASH.md` §0.1, `lib/features/splash/`); trang nháp chưa có. Trang nháp nay mở bằng đúng hiệu ứng
đó, theo luật của game: lần mở đầu chạy trọn 7,9 giây có âm, chạm không bỏ qua; từ lần thứ hai chỉ hiện logo đứng yên
1,2 giây, không âm, chạm để bỏ qua; chỉ ghi "đã xem" khi bản dài chạy hết; tệp không tải được thì vào thẳng, không ghi.
Rồi trang mờ dần 0,4 giây (như game chuyển sang app) vào màn chính, và màn chính chạy cảnh mở của riêng nó (phòng tối,
hai đèn rọi, mảnh lật). Trang dùng nguyên tệp `paperfoxtail-intro-v11@2x.mp4` (1024×1216, âm A ở trong,
1,18 MB), đặt trong khung game trên nền giấy màu `PaperFoxTokens.light.surface` (#FAF5EA), vừa trọn và canh
giữa như painter của game; logo đứng yên là khung hình cuối của chính video. Dòng Opening logo trong Options (ngoài khung
game) xem lại lúc nào cũng được: First open hoặc Later open, rồi tới cảnh mở màn chính. Tên PaperFoxtail trong hiệu ứng
và tên PaperFox trên bảng gỗ giữ như cũ. Hoạt ảnh và âm không đổi. Lời trong chat, chưa phải §0.

Những chỗ game còn để mở thì người dựng chọn cho trang nháp, chờ Paul: nền tối vẫn hiện hiệu ứng trên nền giấy như game
(dark mode của màn chào còn mở, §0.3), rồi mờ vào phòng tối; bật giảm chuyển động thì chỉ hiện logo đứng yên 1,2 giây và
không ghi "đã xem", để lần mở đầu tiên không bật vẫn được xem bản dài (giảm chuyển động còn mở, §0.3), còn First open
trong Options vẫn chạy bản dài như Swap painting; nút xem lại nằm trong Options của bản nháp, không phải Settings của game
(§0.1 để sau). Trình duyệt khác app ở mấy điểm mà game không gặp: Safari trên iPhone và Chrome trên Android thường không
cho phát tiếng khi trang chưa được chạm, nên lần mở đầu của trang nháp có thể chạy không tiếng (vẫn trọn và vẫn ghi "đã
xem", như game khi tắt Âm thanh); First open trong Options là một lần chạm nên có tiếng. Trình duyệt không cho tự phát
video chút nào (như iPhone ở chế độ nguồn điện thấp) thì hiện logo đứng yên 1,2 giây, không ghi. Safari chỉ phát video khi máy chủ gửi được từng đoạn tệp; nếu máy chủ của trang không làm vậy, trang tải cả
tệp một lần rồi phát. Video không bắt đầu
trong 4 giây, hay dừng giữa chừng quá 3 giây, thì vào thẳng, không ghi. Trang nháp không có công tắc Âm thanh thật, nên
luật "tắt Âm thanh thì chạy không tiếng" chỉ ở game. Lần mở đầu tải thêm video 1,18 MB, phát được ngay khi phần đầu tới
(chỉ mục nằm ở đầu tệp), và màn chính tải cùng lúc trong 7,9 giây đó; chạy xong thì trang tải sẵn logo đứng yên (135 KB)
cho lần sau, và các lần sau không tải video.

**Máy tính bảng (cũng vào PR ở `4bea8e4`).** Lúc 19:12 tối 24/12, chủ dự án viết: "Em test thử giao diện màn hình tablet
xem" (lời trong chat, không có ghi nhận trên issue #2). Trang nháp được chụp ở sáu cỡ cửa sổ (600×960, 800×1280, 1024×1366 cầm dọc; 960×600, 1280×800, 1366×1024 cầm ngang),
mười hai màn mỗi cỡ (bản `tab.sh` ở máy lúc đó; bản trong PR chụp 17 màn), sáng và tối, kèm xoay máy: không màn nào có chữ hay nút ra ngoài khung, bị cắt hay đè nhau (`tools/tab.sh` với `tools/taudit.js`, xoay bằng `tools/rot.sh`; mục 19).
Khung game của trang nháp khi đó là một cột rộng tối đa 384 như điện thoại, nên trên máy tính bảng hai bên là nền tối và
màn cao để trống nhiều. Lúc 19:52, câu trả lời trong chat cho cách bày là "Rộng hết màn" (lời trong chat, không có ghi nhận trên issue #2): cầm dọc thì khung game rộng hết
bề ngang, và chữ, nút, con cáo, thẻ Xem tranh phóng theo chiều cao (tới 1,7 lần); điện thoại vẫn là cột 384. Lúc 21:06, câu trả lời
trong chat là "Vẽ bản ngang" (lời trong chat, không có ghi nhận trên issue #2): máy tính bảng cầm ngang có bản vẽ riêng cho mọi màn (mục 19). Lúc 19:28, cho màn
hoàn thành ở máy tính bảng lớn cầm dọc, câu trả lời trong chat là "Làm cả hai", cho cả hai PR: chữ truyện từ 17 lên 21 và
khung truyện cao ít nhất 40% thay cho 52%, để tranh to hơn (lời trong chat, chép ở `VINTAGE-PLAY.md` mục 17, 8080221430 dẫn lại; chưa phải §0; chữ 21 và 40% có ghi nhận sau ở 8052005632 mục 3 và 8055136060 mục 2). Luật đó đã đổi hai lần: từ vòng 17, máy
lớn là cửa sổ có cạnh ngắn từ 700 và cạnh dài từ 1000 (mục 20); từ vòng 18, cầm dọc với cửa sổ rộng từ 600 thì chữ truyện to
dần theo bề ngang cửa sổ, 18 từ 677, 19 từ 713, 20 từ 749, 21 từ 785, và tên trong khung truyện nhân cùng hệ số, 26 và 22 khi
chữ 21 (lời trong chat 25/12, 8052005632 mục 3, 8052178511 mục 2, 8052304288; mục 21). Điện thoại không đổi. Lời trong
chat, chưa phải §0: điểm này đổi PLAY-1 §2.20 nên vẫn chờ Paul ghi. Vòng 23 đổi luật đó cho máy gập và máy tính bảng cầm
dọc: tranh to bằng khung giấy lúc chơi, khung truyện là phần còn lại dưới tranh, ít nhất 300; khi tranh còn chỗ to thêm, khung
truyện không giữ quá 52% chiều cao (từ vòng 24, 40% ở máy tính bảng lớn), phần dư trả cho tranh (mục 27).

**Hai bản soát ngày 25/12 (vòng 17 và vòng 18).** Hai người soát độc lập đọc bản vá vòng 16 (bản soát ngoài repo, không có trên issue #2); vòng 17 sửa mọi lỗi họ
nêu (mục 20). Phòng Game design soát head `4bea8e4`: CHỈNH, 13 điểm (8055265801); vòng 18 sửa đủ 13 điểm, đo cửa sổ chia
đôi màn hình (`tools/t18_split.js`), và đối chiếu lại từng số bản nháp chép từ PR #205 với head `4032c41` của nó, rồi theo thêm head `586b21e`
ở một bước (mục 21). D1, D6, D7 của mốc 8011856107 được người dùng xác nhận trong chat điều phối ngày 25/12 (8058699930);
mốc miễn "bàn dưới 72" và cỡ 17 nhìn thấy khi chữ máy dưới 1 có ghi nhận ở 8058922266. Đều là lời trong chat, chưa phải §0.

**Vòng 19 (25/12/2026): phòng tranh "tranh tự sáng", bản soát `8ea470e` và PR #205 ở `996fe3b`.** Ở phòng tranh, tranh chưa
chơi (cả bức còn khoá) tối đi một chút, và lần lượt từng bức, chọn ngẫu nhiên, sáng lên đúng màu thật rồi tối lại. Câu trả lời
trong chat lúc 20:49 ngày 25/12 là "Tranh tự sáng", sau khi một kiểu đèn sân khấu tròn được thử trên trang nháp (mục 23).
Vòng này cũng sửa chín điểm của bản soát `8ea470e` (8060605428, mục 22) và cho bản nháp theo ba luật mới của PR #205 ở head `996fe3b` cho
cửa sổ thấp nhất (mục 21). Cả hai có ghi nhận sau ở issue #2, 8066432367: câu 1 giữ ba luật đó, căn cứ kích thước màn chơi
theo #205; câu 2 xác nhận "Tranh tự sáng". Đều là lời trong chat, chưa phải §0; tường phòng tranh mới lệch SHELF-VIS-1 §0.1, §2.1
và §3 nên chờ §0 của Paul (mục 5, điểm 41).

**Vòng 20 (25/12/2026): bản soát `6ac5949` và PR #205 ở `2558366`.** Phòng Game design soát head `6ac5949`: CHỈNH, 9 điểm,
không điểm cao (8066124983); vòng này sửa đủ 9 điểm (mục 24). Hai câu hỏi của bản soát có câu trả lời trong chat, ghi ở
8066432367 (cùng nội dung 8066400643): giữ ba luật cửa sổ nhỏ của PR #205 trong bản nháp; xác nhận "Tranh tự sáng" với bốn ý
đã dựng và bỏ kiểu đèn sân khấu tròn. Bản nháp cũng theo PR #205 ở head `2558366` (mục 21). Lời trong chat, chưa phải §0 và
chưa phải lời cho gộp; các chỗ tường phòng tranh lệch SHELF-VIS-1 chờ §0 của Paul, và bản nháp giữ như hiện tại tới khi Paul
quyết (mục 5, điểm 41).

**Vòng 21 (26/12/2026): bản soát `c880864`.** Phòng Game design soát head `c880864`: CHỈNH (nhẹ), 8 điểm, PR208H-01 tới 08
(8070171911); vòng này sửa đủ 8 điểm (mục 25). Hai câu hỏi của bản soát (mục mở 1 và 2) có câu trả lời trong chat điều phối, ghi ở issue #2,
8075652330 mục 6 và 5: giữ quầng sáng ấm đứng yên sau tranh đã mở; cửa sổ nhỏ của #208 làm y như PR #205; cùng ghi nhận, mục 2 cho PR #205 nhận
tên cầm ngang 14 tới 16 nhìn thấy cả ở cửa sổ trên 35% (bản nháp vẫn giữ 17). Lời trong chat, chưa phải §0 và chưa phải lời cho
gộp. Danh sách lệch SHELF-VIS-1 cho Paul nay ghi đúng ô T5 và nói rõ các chỗ đi ngược §0.1, phần đã chốt (mục 5, điểm 41;
vòng 22 ghi đủ cả năm chỗ, mục 26).
Bản nháp đọc lại theo PR #205 ở head `4c83326`; cách xếp màn của nó vẫn y như `2558366`, từ đó chỉ đổi chú thích, phép thử,
erratum và tài liệu (mục 21).

**Vòng 22 (26/12/2026): bản soát `957dd0a`.** Phòng Game design soát head `957dd0a`: CHỈNH (nhẹ), 8 điểm, J-01 tới J-08
(8078602530); vòng này sửa đủ 8 điểm (mục 26). Danh sách lệch SHELF-VIS-1 cho Paul nay ghi cả năm chỗ trái §0.1 (điểm 41);
màn hoàn thành khi bàn bằng 0 không vẽ tranh nào, như PR #205, theo câu trả lời trong chat điều phối (ghi ở issue #2, 8079232870); một ván ở
cửa sổ có bàn bằng 0 nay tới được màn hoàn thành (J-07). Lời trong chat, chưa phải §0 và chưa phải lời cho gộp. Bản nháp
đọc lại theo PR #205 ở head `d86548f`, chỉ thêm erratum so với `4c83326` (mục 21). Vòng này cũng sửa ba lỗi
của bản nháp thấy trên máy thử game ngày 26/12 (8084332988; ghi ở đầu `tools/t38_keys.js`, `tools/t39_clock.js`, `tools/t40_read.js`): Time played
và ba nút nay hiện khi đọc hết truyện ở mọi cỡ; ở màn thấp, ô cỡ lưới, Jigsaw và Words đứng ở đáy màn xem tranh; Time played
không đếm lúc trang chạy nền (mục 26).

**Vòng 23 (26/12/2026): năm chỗ đổi cỡ của PR #205.** Bản nháp theo năm chỗ đổi cỡ của đợt 20 của PR #205 (`64563a8`); luật
ô khay xếp sát và mức tối thiểu của khung truyện cầm dọc (F-2) lấy từ đợt 21 của nó (`66b9e85`); cùng
các quyết sau đó (ghi ở issue #2: 8080221222, 8080860426, 8081170422, 8081429069; VINTAGE-PLAY.md mục 17.16): cột tên cầm ngang 100;
mảnh khay cầm dọc nhỏ lại khi chiều cao ghìm bàn; tranh ghép xong ở máy gập và máy tính bảng không nhỏ hơn khung giấy lúc
chơi; khung truyện cầm dọc ở máy gập và máy tính bảng là phần còn lại, ít nhất 300. Ở 1280×800 hai nửa của màn hoàn thành
không còn đều: người dùng chọn giữ tranh to cho PR #205 (8080860426 điểm 8); đưa lựa chọn đó vào bản nháp
chưa phải lời người dùng cho #208. Đồng hồ giờ chơi nay dừng cả khi hộp menu mở, như PR #205 ở `0a0a3cc`; ở màn xem tranh của
máy thấp, chữ GRID SIZE luôn có 10 px giấy trống phía trên, nên dòng truyện mờ không chạm nhãn. Khi mảnh khay cầm dọc đã nhỏ
lại, các ô xếp sát theo mảnh (máy gập mở thấy gần 5 mảnh; câu trả lời trong chat 26/12 cho PR #205, bản nháp theo, ghi ở issue #2, 8084403456),
và theo câu trả lời thứ hai cùng ngày (ghi ở 8085413655, mục 4 và 5) ô cũng xếp sát ở máy tính bảng cầm dọc mà mảnh dừng ở 120; cũng
theo câu đó, các trần của bàn cầm ngang giữ như PR #205 (đợt 20 và 21 cùng giữ); khung truyện cầm ngang ở máy gập và máy tính
bảng không hẹp dưới 360 (bản soát 8084920012 mục 2), và ở màn hoàn thành cầm dọc của máy gập và máy tính bảng tranh không nhỏ
hơn phần 52% để lại (mức `storyMost` của đợt 21). Vòng này cũng sửa
ba điểm tài liệu của bản soát `274129b` (8084332988); hai tệp nhận diện giữ nguyên văn theo câu trả lời trong chat (8058699930 mục 3), ghi chú
ở mục 21 nói rõ chúng chưa phải §0. Lời trong chat, chưa phải
§0 và chưa phải lời cho gộp (mục 27; điểm 42 cho Paul).

**Vòng 24 (26/12/2026): bản soát `a141e0e`.** Phòng Game design soát head `a141e0e`: CHỈNH, chỉ phần tài liệu (8087134452).
Vòng này ghi nguồn: các chỗ ghim PR #205 ở `64563a8` ghi đợt 20 (`64563a8`) hay đợt 21 (`66b9e85`) tuỳ chỗ, và dòng
"Paul xác nhận" ở điểm 25 dẫn bản ghi trong chat (7982760827 mục 12). Phần xếp màn của bản nháp theo đợt 21 của PR #205; hai
chỗ còn lệch đợt 21 đã theo: ở máy tính bảng lớn cầm dọc, khi tranh còn chỗ to thêm, khung truyện không giữ quá 40% chiều cao (vòng 23 dùng 52%),
và cặp tranh, truyện cầm ngang không căn giữa nữa. Thêm điểm 43 cho Paul (ba câu trả lời 12 tới 14 cho PR này, ghi ở 8086189333) và runner
`tools/run38_rig.sh` cho các phép thử của máy thử (mục 28). Lời trong chat, chưa phải §0 và chưa phải lời cho gộp.

**Vòng 25 (26/12/2026): bản soát `e595b50`.** Phòng Game design soát head `e595b50`: CHỈNH, chỉ phần tài liệu (8090996730).
Vòng này mở từng commit được dẫn mà kiểm lại nguồn: đợt 21 của PR #205 là `66b9e85` ở mọi chỗ (`c8eae75` là commit tài liệu
sau đó, `vintage_layout.dart` giống hệt); số 1,54 và sàn 52% của khung truyện có từ `ea2f9c0`, 40% của máy tính bảng lớn từ
`5608dd4`; đợt 21 thêm luật ô khay xếp sát (`thirdCore`) và mức `storyMost` cho cạnh ngắn từ 600 (cùng luật cầm ngang ở dòng 3
của bảng mục 27); câu "Paul xác nhận" ở
điểm 20 dẫn 7982760827 mục 11; phần xếp màn đối chiếu tới `0a0a3cc`, từ `66b9e85` tới đó `vintage_layout.dart` chỉ đổi
chú thích. Cùng vài chỗ nhẹ: lý do khung 384 ở dòng 412×953, chú thích `js/app.js` cho khớp mã (mã chạy không đổi),
`tools/run38_rig.sh` chặt hơn và `tools/README.md` (mục 29). Lời trong chat, chưa phải §0 và chưa phải lời cho gộp.

Người soát không cần đọc gì ngoài PR này.

## 1. Thử

Bản dựng thử là một trang web tĩnh, không cần Flutter:

```
cd docs/proposals/ALBUM-UI/prototype
python3 -m http.server 8765
```

Mở `http://localhost:8765/` trong trình duyệt, thu cửa sổ về cỡ điện thoại dọc (khung của bản nháp
rộng tối đa 384; em đã chụp kiểm ở cửa sổ rộng 360 đến 440 (`tools/run7.sh`); cửa sổ cỡ máy tính bảng cầm dọc thì khung rộng hết màn, mục 19). Thanh tối trên cùng ("Draft 4", ô chọn màn,
"Swap painting", "Options") là công cụ của bản nháp, **không thuộc giao diện game**. Đến commit thứ mười
một, thanh này và bảng Options ghi tiếng Việt ("Bản nháp 4", "Mở bức kế", "Tuỳ chọn", "Đã mua", "Khay
giấy"); từ commit thứ mười hai mọi chữ trên trang là tiếng Anh. Các ghi chép kiểm cũ ở mục 7 giữ tên cũ.

Tham số trên địa chỉ để nhảy thẳng tới một trạng thái (dùng khi chụp kiểm):

| Tham số | Tác dụng |
|---|---|
| `s=wall` / `view` / `play` / `done` | mở thẳng phòng tranh, màn xem tranh, màn chơi, màn hoàn thành |
| `pick=1..10` hoặc `pick=<mã tranh>` | chọn bức ở màn chính (mặc định: bức kế tiếp lượt trước) |
| `still=1` | bỏ đoạn mở đầu, đứng yên |
| `intro=first` / `later` / `off` | ép hiệu ứng logo kiểu lần đầu, kiểu lần sau, hoặc bỏ; không có thì theo "đã xem" (có `s=`, `still=1`, `now=1` hay `#màn` thì không hiệu ứng) |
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
  game opens the Store for the Level 1 Pack" (đến commit thứ mười, `d61460b`, dòng này bằng tiếng Việt).
- Menu chỉ là danh sách mục. Chế độ Words và màn ngang của điện thoại chưa dựng; máy tính bảng cầm ngang có bản vẽ riêng
  từ 24/12 (mục 19).
- "Next painting" mới có luật cho bức kế đã mở hoặc chưa mua. Khi bức kế là Masterpiece, hoặc vừa
  xong bức cuối của chủ đề, bản dựng thử quay về phòng tranh và hiện một dòng báo (mục 5, điểm 10).
- Mục "The Story" ở màn xem tranh chỉ có ở 16 trên 125 tranh (mười bức của màn chính,
  `landscapes_1_02` và năm bức của màn chính trước 29/12, mục 6). Trong mười tranh luôn mở (hai vị trí đầu mỗi chủ đề), 8 bức không có mục này.
  Đây là do bản dựng thử chỉ chép 16 câu chuyện, không phải đề xuất bỏ câu chuyện.
- Ảnh lớn cho màn xem tranh chỉ có ở 24 tranh (19 trước 29/12). Khi bật "Bought" (`pack=1`), 96 trên 120 tranh mở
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
đề, nên **người chưa mua thấy màn chính có ổ khoá ở 9 trên 10 lần mở** (mục 5, điểm 6). `4bea8e4` bỏ luật
này: người chưa mua chỉ thấy hai bức free (`landmarks_1_02`, `landscapes_1_02`), không ổ khoá, Continue vào chơi luôn;
mua rồi mới đủ mười bức (đoạn "Màn chính theo gói đã mua" ở trên). Tranh khoá mờ vẫn có trong phòng tranh.

**Đoạn mở đầu (khoảng 4 giây).** Màn hình tối, chỉ bảng PaperFox còn sáng. Hai luồng đèn sân khấu
quét từ hai bên vào và giao nhau trên tranh. Cả bộ ghép đang nằm úp mặt gỗ nâu; từng mảnh nhấc lên,
lật mặt rồi đáp xuống, lan theo vòng từ chỗ hai luồng đèn giao nhau ra ngoài. Khi đứng yên, hai
luồng đèn đung đưa rất chậm và cứ khoảng 8 đến 10 giây có một mảnh tự lật rồi lật lại. Nút Continue
bấm được ngay từ đầu; chạm nhầm vào tranh không cắt ngang hiệu ứng. Máy bật "Giảm chuyển động" thì
đoạn mở đầu không tự chạy; nút "Swap painting" của thanh công cụ vẫn cho xem một lần, xong thì trang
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
chỗ của nó trên tường. Từ vòng 19, tranh chưa chơi tối đi một chút khi nằm yên, và lần lượt từng bức sáng lên đúng màu thật
rồi tối lại (mục 23).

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
"Done" đóng hộp, ván giữ nguyên. Các dòng cài đặt trong bản nháp chỉ để xem, chưa bật tắt được. Quy tắc cho game, theo
trả lời trong chat ghi ở issue #2 comment 8009163431 (chưa phải §0): Settings trong ván dùng chung giá trị với Settings ở
menu chính (Theme dùng khóa `themeModeSettingKey`, Keep screen on dùng khóa `keepScreenOnSettingKey`); đổi hai mục này không
làm mất ván, không đổi mảnh, không khởi động lại đồng hồ; Restore Purchases, Support và About chỉ ở menu chính. Từ `4bea8e4`
(mục 18), nút lùi và nút Restart gộp thành **một nút menu ba gạch** bên trái thanh trên; menu có
"Back to Home", "Keep Playing", "Restart", "Settings"; "Restart" hỏi "Start this puzzle again?" với "Keep Playing"
rồi "Restart" (từ 24/12 tối Keep Playing đứng trước, ở đúng chỗ của nó trong menu, và hộp bỏ qua chạm trong 300 ms sau
khi mở, đổi hay đóng; mục 19); "Settings" mở phần cài đặt như trên.

**Hoàn thành.** Ngay khi mảnh cuối vào chỗ, tranh trượt lên; từ 550 ms các đường nét của mảnh ghép mờ đi trong 30% đầu
của lần mở cả bức, và ô tranh hiện liền một bức, không còn nét cắt nào (ảnh 09). Từ
commit thứ sáu, ngay sau đó ô vuông mở ra thành **cả bản in**: khung giấy giãn hoặc hẹp lại về đúng
hình bức tranh trong khi tranh lùi xa dần, tới 1150 ms (từ vòng 18, như PR #205 ở `4032c41`; `app.js`, hàm `finish` và
`showFull`; mục 21; tới vòng 17 đường nét tan trong khoảng nửa giây và ô mở trong 0,7 giây), bắt đầu từ đúng chỗ ô vuông đang nằm (ảnh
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

Các lựa chọn dưới đây tới bên dựng nháp qua kênh làm việc của chủ dự án và được ghi dưới tên James. Bên dựng nháp không tự xác minh được từng tin là của James hay của
Paul. Vì vậy **không câu nào trong mục này được tính là quyết định của Paul**; chỗ nào là ý của
chính Paul thì nhờ Paul xác nhận trên PR. Chữ "chốt" ở mục này là chốt bản nháp, chưa phải đồng ý đưa vào game.

1. Giao diện mới hoàn toàn, luật chơi giữ nguyên (issue #2, 7984908946).
2. Một bố cục cho mọi bức tranh ("Bỏ panorama", issue #2, 7977250246). Xem mục 5, điểm 9.
3. Dấu "đã giải" dùng ảnh cáo chính thức của game (issue #2, 7982760827 mục 10), thu nhỏ trong khung tròn, không vẽ lại và
   không để trống (cách bản nháp làm).
4. Vòng 1 tới vòng 3 của bản nháp đã bị vòng 4 thay trước khi mở PR (mục 9; `81b5478` mở PR với bản vòng 4).
5. Màn chính của bản nháp được nhận trong chat 23/12: "Đẹp rồi", "Được rồi", "Vừa rồi" (không có ghi nhận trên issue #2).
6. Mười bức, mỗi chủ đề hai bức, thay nhau ở màn chính, mỗi lần mở một bức ("Chọn khoảng 10 bức tranh màu đẹp thay nhau
   trên màn chính mỗi lần mở mới nhé", "10 bứa trong 5 chủ đề nhé", lời trong chat 23/12, chép ở 8166379728 việc 1; mục 6).
7. Tranh ở màn chính không bao giờ là tranh Masterpiece: "Nhớ k dc láy bảb masterpiece" (lời trong chat 23/12, chép ở
   issue #2, 8166379728 việc 1; luật chép ở `tools/prep4.py` dòng 34–35). Masterpiece đang ghép dở vẫn có thể hiện để hỏi chơi
   tiếp (7983099781 mục 6). Xem mục 5, điểm 7.
8. Các lựa chọn từ 22/12 đã có ở PR #205 vẫn giữ (issue #2, 7947813485, tin chuyển tiếp chưa xác nhận; 7964385732): không có đồng hồ lúc chơi; thời gian chỉ là một
   dòng nhỏ ở cuối câu chuyện; lúc 100% hiện câu chuyện trước, nút sau, có "Skip ›"; đếm mảnh bằng
   huy hiệu đồng. Các lựa chọn này lệch contract ở vài chỗ; xem mục 5, điểm 1 và 3.
9. Ở màn hoàn thành, bỏ các đường nét của mảnh ghép để tranh thành một bức liền. James yêu cầu (issue #2,
   7975777654); thay đổi có từ commit thứ ba của PR này.

Câu trả lời cho 13 câu hỏi của bản soát ghi riêng ở mục 11, theo cùng cách: lời trong chat, chưa
phải quyết định của Paul.

Bản nháp cũng làm theo bản yêu cầu nhận diện ngày 23/12/2026 (issue #2, 7984908946; bản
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
- Hint viền đen và vàng `#FFD600` (`paper_fox_tokens.dart` trên `main`); 3 lần mỗi ván là PLAY-1 §2.12 (§0 của Paul cho PR #205:
  8110500152 mục 22); trên `main` có ở màn chơi vintage (`vintage_play_screen.dart`, `hintsPerGame` = 3, công tắc mặc định
  tắt), màn chơi cũ chưa đếm. Không có đồng hồ lúc chơi (PLAY-1 §2.20(E)).
- Tranh khoá: lớp phủ `#140F0A` 40%. Từ vòng 19, ở tường phòng tranh, tranh khoá chưa chơi có thêm lớp .22 lúc nằm yên (tối
  khoảng 53%) và đĩa khoá chỉ hiện trong lượt sáng của nó: lệch SHELF-VIS-1, kê ở mục 5, điểm 41. Masterpiece chưa giải:
  nền đen, dấu "?", giấu tên.
- Các câu "Collection Archive · n of m Prints Restored", "{n} of {m} solved", "Includes 1
  Masterpiece", "The Level 1 Pack unlocks all remaining prints": giữ nguyên văn.
- Màu trong dải kem, nâu, đồng. Chữ Fraunces và Atkinson Hyperlegible của game; từ `4bea8e4`, chữ PaperFox
  trên bảng gỗ màn chính là Berkshire Swash (mục 18), phông chưa có trong game.

**Lấy từ PR #205 (đọc công thức ở head `afe63aa`; vòng 18 đối chiếu lại từng số với head `4032c41`, mục 21), chưa phải luật của game trên `main`.** Các phần
này lệch contract đúng như PR #205 đã kê cho Paul; bản nháp không làm chúng thành luật:

- Bố cục màn chơi dọc: thanh tên 52, bo 6, hàng Preview / huy hiệu 64 / Hint, khay 3 ô có phím và
  thanh cuộn, mảnh trong khay viền kem (mục 5, điểm 3).
- Huy hiệu đồng đếm "đúng/tổng" và chữ "pieces" (mục 5, điểm 3).
- Preview: giữ nút để xem tranh mờ 70%.
- Lúc 100%: câu chuyện trước; đọc tới cuối hoặc "Skip ›" mới có "Time played" và ba nút (mục 5,
  điểm 1).
- "Restart" hỏi lại trước khi xoá ván, cùng lời với menu màn chơi của PR #205 (mục 5, điểm 4).
  Từ `4bea8e4`, thanh trên của bản nháp giống PR #205: một nút menu ba gạch (mục 18).
  Từ #214 (gộp ở `1116dc6`), game đặt nút này ở góc trên phải khi cầm dọc; trang nháp vẫn để ở bên trái.

**Bàn ghép theo nhóm tranh (từ commit thứ sáu):** 71 tranh nhóm `focal_crop` giữ bàn vuông cắt
theo tiêu điểm, đúng cách game cắt. Nhóm tỉ lệ gốc chơi trên bàn chữ nhật đúng hình bản in, như
CROP-1 §2.4 (mục 5, điểm 2). Trước commit này, bản nháp cắt vuông mọi bức.

## 5. Chỗ lệch game hiện tại và contract — chờ Paul

Đề xuất này đổi màn chính, kệ, lớp áo màn chơi và màn hoàn thành. PLAY-1 §3 để "chrome/AppBar
mới", "sửa shelf/completion" và "token/font/asset mới" ngoài phạm vi, nên nếu Paul nhận thì cần
contract riêng cho từng phần; PR này không sửa contract nào.

Bản nháp **không tự quyết** điểm nào dưới đây. Thiết kế giữ như bản nháp đã chốt; mỗi điểm ghi
contract nói gì, bản nháp làm gì, và câu hỏi tương ứng của bản soát (issue #2, 7975777654). Nhiều điểm trùng với bảng chỗ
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
   - Trả lời trong chat 23/12 (mục 11; issue #2, 7982760827 mục 1): câu chuyện trước, nút sau khi đọc xong; nút Skip hiện sẵn
     ngay từ đầu cho ai không muốn đọc, và bấm Skip thì dòng "Time played" cùng ba nút hiện ngay.
     Từ commit thứ năm, Skip là nút có khung vẽ 65×34, hiện cùng lúc với câu chuyện; bấm vào thì
     ba nút nằm trong khung nhìn ngay khung hình kế và rõ hẳn sau 0,2 giây (`tools/t7_skip.js`). Trước đó Skip là chữ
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
   - Trả lời trong chat 23/12 (issue #2, 7982760827 câu 4; 7983099781 mục 2 và 3): lúc 14:35 "theo khuôn ô sẵn"; lúc 17:52 màn hoàn thành hiện **cả
     bức tranh**; lúc 17:55 xác nhận bàn của nhóm tỉ lệ gốc là hình chữ nhật theo tỉ lệ tranh, cạnh
     dài tối đa 1,5 lần cạnh ngắn, game không cắt vuông thêm, nhóm `focal_crop` không đổi. Theo ghi
     nhận của phòng build trên issue #2 (7982885018), tranh dài quá 1,5 sẽ được cắt nhẹ ở khâu sản xuất nội dung.
     Trong mười bức, không bức nào dài quá 1,5. Riêng tranh dọc, trần 1,50 đo theo chiều nào thì để sau (câu 4,
     mục 13; 7992814437 mục 4).
   - Bản dựng thử từ commit thứ sáu: bốn bức tỉ lệ gốc (`a1p18`, `space_1_11`, `maps_1_21`,
     `maps_1_16`) chơi trên bàn chữ nhật cả bản in, lưới g×g ô chữ nhật; mảnh trong khay giữ hình ô
     (CROP-1 §2.4 mục 1, 2, 5). Tai mảnh: tới commit thứ chín co theo từng trục; từ commit thứ mười
     theo PLAY-1 §2.5 (§0.2(e)): `u = căn(rộng ô × cao ô)`, tai sâu `0,20u` ở cả bốn cạnh, tâm tai ở
     giữa cạnh thật, như PR #205 từ `a87946b` (`vintage_piece_path.dart` dòng 37; câu 5, mục 13). Ô vuông thì hình mảnh không đổi. `prep4.py` cắt bàn theo trần
     1,5 nếu cần và ghi vào `js/picks.js` hình bản in (`ar`), hình bàn (`bar`) và chỗ bàn nằm trong
     bản in (`crop`). Màn hoàn thành của cả mười bức hiện cả bản in (`tools/t7_full.js` đo hình dạng
     và vị trí, mục 7). Tờ hoàng đạo `space_1_11` nay chơi và hoàn thành với đủ đầu giám mục và đầu
     Venus.
   - Phép đo `tools/seam5.js` (mục 7) so bàn ghép với ảnh bàn ghép vẽ liền (ô vuông với nhóm
     `focal_crop`, cả bản in với nhóm tỉ lệ gốc). Phần "đủ tranh" ở màn hoàn thành đo bằng
     `tools/t7_full.js`.
   - Vẫn chờ Paul: CROP-1 §2.4 chưa ghi trần 1,5 (phòng build ghi sẽ có erratum, 7982885018), và cỡ "vùng bàn
     được cấp lại" của §2.4 mục 1; bản nháp dùng ô bàn vuông 356 của PR #205. Màn hoàn thành hiện
     cả bản in nay khớp PLAY-1 §2.8 và CROP-1 §1.
3. **Hình học màn chơi không phải của PLAY-1.**
   - Contract: PLAY-1 §2.20(C) ghi trên máy A23 dọc 384×729 bàn 368×368 và thân mảnh 120×120;
     sửa đổi §2.17 ngày 20/12/2026 ghi Paul chốt "Mảnh thanh 120dp"; §2.20(D)(2) huy hiệu 42 dp
     đã chốt.
   - Bản nháp, đo trên trang ở khung rộng 384 (cửa sổ 440×821; `tools/run7.sh`, lượt `measure`, `size4` (`maps_1_21`) và `size5` (`space_1_11`),
     `t6_measure.js`): khung giấy quanh bàn 368, **tranh
     trong khung 356×356** (bàn chữ nhật của nhóm tỉ lệ gốc: 356×272 với Alexandria, 293×379 với tờ
     hoàng đạo, điểm 37); ô khay 107×107, **thân mảnh trong khay 69** (tính từ `geom()` ở `72d9664`, chưa đo; công thức của PR #205: ô
     chia 1,54, kẹp trong khoảng 48 đến 120); **huy hiệu 64** (`app.js`, chưa đo); nút Hint và menu 48×48, nút Preview
     48×48 (`app.css`, chưa đo); phím khay vẽ 52×38 (`app.css`, chưa đo).
   - PR #205 kê cùng chỗ lệch ở mục A3 (huy hiệu 64, nút 48), A6 (hình học riêng) và B3 (cỡ mảnh
     và phím khay).
   - Bản trước của tài liệu xếp các số này vào "luật giữ nguyên" và nói giữ hình học PLAY-1: sai,
     đã sửa ở mục 4.
   - Trả lời trong chat 23/12 (issue #2, 7982760827 mục 3): theo PR #205 (mảnh 69, bàn 356, huy hiệu 64), đúng như bản dựng thử.
   - Vẫn chờ Paul: các số này trái PLAY-1 §2.17 và §2.20(C)(D) đã chốt.

### B. Lệch contract khác (bản soát xếp mức trung bình)

4. **Màn chơi: thanh trên và menu.**
   - Contract: bản soát dẫn MENU-1 §2.5.1 và PLAY-1 §2.20(A). PR #205 kê ở mục A1 (giữ AppBar,
     không thêm chrome mới), F1 (Sound là một action riêng trên AppBar; MENU-1, PLAY-1 §2.20(A))
     và F2 (không có menu Pause/Restart/Quit trong ván; MENU-1).
   - Trả lời trong chat 23/12 (issue #2, 7983099781 mục 1, đính chính mục 9 của 7982760827): thanh trên chỉ có nút lùi và
     Restart; Sound để trong phần cài đặt.
   - Bản nháp từ commit thứ năm: nút lùi bên trái (về phòng tranh của bức đang chơi), tên tranh ở
     giữa, nút Restart bên phải, cả hai nút 48×48; không còn nút ba gạch và nút Sound trên màn
     chơi. Restart hỏi "Start this puzzle again?" (có từ commit thứ tư). Commit
     thứ tám dựng hộp hỏi lại với ba dòng Keep playing, Restart, Settings (ảnh 17); Settings mở phần cài đặt của ván trong cùng hộp,
     có Sound, Theme, Keep screen on và "Done". Menu chính ở màn chính (Store, Sound, Settings,
     Privacy) giữ như cũ; từ commit thứ mười một ghi "Settings" có chữ s. Lúc 7:34 sáng 24/12, câu
     trả lời trong chat giữ hộp ba dòng có hỏi lại (ghi ở 8008387645), thay cho ghi chép hai dòng không hỏi lại của phòng
     Game design lúc gần nửa đêm (mục 14, R1). PR #205 ở head `435577e` cũng dựng hộp ba dòng có hỏi
     lại.
   - Trả lời trong chat lúc 8:11 sáng 24/12 ("Dựng cả ba mục", ghi ở 8009163431 mục 1): Settings trong ván có Sound, Theme và
     Keep screen on, như bản nháp đã dựng. Nhãn trong hộp là "Restart"; "Play again" giữ ở màn hoàn
     thành khi đã ghép xong, "Restart" chỉ dùng khi đang chơi vì nó xoá ván dở và có hỏi lại (câu trả
     lời 3 sáng 24/12, ghi ở 8008869064). Bản dựng thử đã đúng cả hai; mục 15, D1 và D2.
   - Trả lời trong chat lúc 10:28 và 11:27 ngày 24/12 ("Cỡ 17 3 gạch"; menu ghi ở 8051988238 và 8052005632 mục 1): nút lùi và Restart gộp thành một nút
     menu ba gạch với Back to Home, Keep Playing, Restart, Settings; Restart vẫn hỏi lại; màn hoàn thành không có
     nút ở trên. `4bea8e4` dựng như vậy (mục 18). Đổi PLAY-1 §2.20; chờ Paul ghi lại.
   - Vẫn chờ Paul: MENU-1 §2.5.1 và PLAY-1 §2.20(A) (Sound là một action riêng trên AppBar);
     "Restart" trong ván trái MENU-1 (PR #205 mục F2); Settings, từ `4bea8e4` là dòng thứ tư
     của menu ba gạch (không còn trong hộp Restart), cũng là một mục menu trong ván.
5. **Màn chính thay Bàn đọc và năm folio.**
   - Contract: UI-5 §0.1 mục 2 ghi hướng thiết kế kệ là Hướng 3 "Bàn đọc & Tủ lưu trữ" do Paul
     chốt (bản soát ghi ngày 14/12); UI-5 §2.1 đến §2.3 tả Bàn đọc và các folio.
   - Bản nháp: màn chính là một bức tranh phủ gần kín màn hình; không còn Bàn đọc, không còn danh
     sách năm chủ đề. Vào phòng tranh bằng dòng "Collection Archive…" (hoặc vuốt lên, điểm 11).
   - Bản trước xếp việc này vào "phần nhìn": sai chỗ, đã chuyển lên đây.
   - Trả lời trong chat 23/12: "Bỏ màn cũ đó đi", tức bỏ Bàn đọc và năm folio (lời trong chat, không có ghi nhận trên
     issue #2; 7983099781 mục 5 ghi rằng ghi nhận đó không đổi cấu trúc UI-5 §2.1).
   - Vẫn chờ Paul: Hướng 3 là lựa chọn Paul chốt ở UI-5 §0.1; bỏ nó cần Paul sửa UI-5.
6. **Luật chọn tranh cho màn chính, và tranh còn khoá.**
   - Contract: UI-5 §2.2: khi có ván dở, đích của Bàn đọc do `computeContinueCard` quyết định (bản
     lưu hợp lệ mới nhất, thuộc tập mở được). SHELF-VIS-1 §2.3: Continue và Suggested "chỉ từ tập
     mở được: không dim, không khoá".
   - Trả lời trong chat 23/12 (issue #2, 7983099781 mục 5): tranh chưa mua hiện mờ và có hình ổ khoá.
   - Trả lời trong chat 24/12, 16:31 (thay câu trên): "khách chưa mua gói thì em random 2 tấm free thôi, khi nào khách mua
     gói thì mới random 10 tấm" (nửa đầu chép ở `tools/prep4.py`; lời trong chat, chép ở issue #2, 8166379728 việc 1).
   - Bản nháp từ `4bea8e4`: chưa mua thì đổi giữa `landmarks_1_02` (một trong mười bức) và
     `landscapes_1_02` (người dựng chọn, chưa xác nhận), không ổ khoá, Continue vào chơi luôn; đã mua
     thì đủ mười bức, không xét bản lưu. Từ commit thứ năm đến thứ mười ba, bức chưa mua hiện mờ với ổ
     khoá, nhãn có dòng "Level 1 Pack", nút là "Store", nên người chưa mua thấy ổ khoá ở 9 trên 10
     lần mở; luật đó đã bỏ. Tranh khoá mờ vẫn có trong phòng tranh.
   - Vẫn chờ Paul: SHELF-VIS-1 §2.3 chỉ cho tranh mở được lên Continue và Suggested; hai bức free
     khớp luật đó, nhưng đổi bức theo gói đã mua và chọn bức free thứ hai cần Paul ghi (UI-5). Chữ mới ở
     điểm 14; luật khi có ván dở ở điểm 26.
7. **Masterpiece ở màn chính.**
   - Contract: SHELF-VIS-1 §2.3: Suggested không bao giờ là Masterpiece, nhưng "Continue giữ
     nguyên hoàn toàn, kể cả masterpiece đang dở" (UI5-T1-10).
   - Bản nháp theo luật ở mục 3, điểm 7: tranh ở màn chính không bao giờ là Masterpiece. Luật này
     khớp với vế Suggested và **trái** vế Continue: một ván Masterpiece đang dở sẽ không hiện ở
     màn chính. Theo bản soát, nếu nhận thì UI5-T1-10 và SHV-T1-10 đỏ.
   - Năm bức Masterpiece trong `content/manifest.json`: `landscapes_1_06`, `space_1_24`,
     `maps_1_24`, `a1p24`, `landmarks_1_24`. Mười bức và hai bức dự bị đều không thuộc nhóm
     này; `tools/prep4.py` dừng và báo lỗi nếu danh sách có Masterpiece.
   - Trả lời trong chat 23/12 (issue #2, 7983099781 mục 6): Masterpiece đang ghép dở vẫn có thể hiện ở màn chính để hỏi chơi
     tiếp. Mười bức xoay vòng vẫn không có Masterpiece. Câu trả lời này khớp vế Continue của
     SHELF-VIS-1 §2.3.
   - Bản dựng thử chưa dựng phần này, vì nó không có bản lưu thật (điểm 26).
8. **Khay.**
   - Contract: PLAY-1 §2.19 (sửa đổi 21/12/2026): khay nâu đậm lõm, lòng `#5A3F2A` / `#4A3222`,
     Paul chọn 21/12 (bản soát ghi phần này chưa có trong code trên `main`). PR #205 kê ở mục B2.
   - Bản nháp: khay là một thanh đồng, mỗi mảnh treo trên dây có kẹp; mảnh nghiêng rất nhẹ và đung
     đưa khi cuộn (chỉ là hình, không thêm luật xoay mảnh). Có phương án khay giấy ("Paper"). Bản trước xếp
     việc này vào "phần nhìn" và tả là thay "khay gỗ": sai, đã chuyển lên đây.
   - Trả lời trong chat 23/12 (issue #2, 7982760827 mục 8): đổi sang thanh treo, như bản dựng thử.
   - Vẫn chờ Paul: PLAY-1 §2.19 (sửa đổi 21/12/2026) đang ghi khay nâu đậm lõm.
9. **Panorama.**
   - Contract: PLAY-1 §2.11 (sửa đổi 19/12/2026, ghi Paul chốt "Tự xoay ngang luôn") khoá ngang
     màn chơi cho tranh panorama và dùng khay lật trang. Bản yêu cầu 23/12 lúc đầu ghi giữ §2.11;
     commit `ca93fc4` của tài khoản chủ repo đã bỏ ý đó ở mục 1 của bản báo cáo, còn bản rà khác
     biệt vẫn ghi (mục 13, F10). Theo D7, tệp đó giữ nguyên văn, kèm ghi chú đính chính ở mục 21 (người dùng
     xác nhận trong chat điều phối 25/12, 8058699930; chưa phải §0). CROP-1 §2.4 ghi "không thay tranh".
   - Bản nháp theo lựa chọn "Bỏ panorama" (mục 3, điểm 2) theo nghĩa **một bố cục cho mọi tranh**.
     Bốn bức ngang (`landmarks_1_08`, `landmarks_1_24`, `a1p2`, `landscapes_1_08`) vẫn treo trên
     tường như game hiện tại; bản nháp không bỏ và không thay bức nào.
   - Trả lời trong chat 23/12 (issue #2, 7982760827 mục 5): bỏ việc bắt buộc xoay ngang và bỏ hẳn bốn bức; thay bằng bốn bức
     khác, bức Masterpiece (`landmarks_1_24`) thay bằng một Masterpiece khác. Bên dựng game tìm tranh thay (7978237662); bên dựng nháp không chọn tranh nào cho game. Bản
     dựng thử vẫn treo bốn bức cũ: bốn bức thay và bốn truyện được phòng build ghi là Paul đã duyệt qua chat
     (7978237662, 7980100775) và được người dùng xác nhận trong chat điều phối ngày 25/12 (D6, 8058699930); chưa phải §0,
     và chưa vào `content/` của game (mục 21).
   - Vẫn chờ Paul: CROP-1 §2.4 ghi "không thay tranh" và PLAY-1 §2.11 (19/12/2026) ghi tự xoay
     ngang; cả hai cần Paul sửa trên GitHub.
10. **"Next painting" chưa có luật.**
    - Contract: UI-3 và INSET-1 chỉ có hai nút; "Next puzzle" ngoài phạm vi (PR #205 mục D3).
    - Trả lời trong chat 23/12 (issue #2, 7983099781 mục 4): có nút; bức kế chưa mua thì bấm vào mở Store để mua gói Level. Còn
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
    - Chưa kiểm được trên điện thoại: chỉ `.w-hang` và lớp mở đầu `.spl` khai `touch-action` (`app.css` dòng 311 và 48), nên trình duyệt trên máy
      có thể tự cuộn và huỷ cú vuốt. Lối vào chắc chắn là dòng "Collection Archive…".
    - Chờ Paul: có nhận vuốt lên là một lối vào phòng tranh không?

### C. Lệch contract khác, đã kê từ các vòng trước

12. **Dấu cáo thay dấu "PF".** UI-3 §2.4 (nhắc lại ở UI-3.1 và UI-4) định nghĩa dấu hoàn thành là
    đĩa `disc` + vòng `tertiaryFox` + "chữ/monogram ngắn ở giữa" (UI-4 dòng 261 ghi monogram "PF"), "Không dùng widget `Image`", không thêm file nhị phân, và
    test đã khoá có `find.text('PF')`. Bản nháp dùng ảnh cáo chính thức (mục 3, điểm 3). Trả lời
    trong chat 23/12 (issue #2, 7982760827 mục 10): đổi sang ảnh cáo. Vẫn chờ Paul: bản soát ghi UI-3 §2.4 để ngỏ nâng cấp này,
    nhưng phải tạo lại golden và mở khoá các ca test.
13. **Tường phòng tranh lệch SHELF-VIS-1.** So với ma trận trạng thái ở SHELF-VIS-1 §3:
    - tranh treo đúng tỉ lệ gốc, không có dòng tên dưới từng tranh (tên vẫn có cho trình đọc màn
      hình);
    - tranh khoá chưa giải (T4) chỉ có đĩa khoá ở tâm trong lượt sáng của nó (từ vòng 19, điểm 41), nhỏ hơn 36 dp; lúc nằm
      yên không có, chỉ một đĩa khoá cạnh dòng "The Level 1 Pack…"; tranh khoá đã giải (T5) không bao giờ có đĩa khoá và vẫn
      có dấu cáo (điểm 41);
    - Masterpiece chưa giải (T6, T7) có nền đen, "?" và viền vàng nhưng **không có pill
      "Masterpiece"**;
    - tranh đang dở (T2) hiện một mảnh gỗ nhỏ, **không có huy hiệu %**;
    - tranh thường đã giải (T3) hiện dấu cáo, **không có ngày hoàn thành**;
    - Masterpiece đã giải (T8, T9): bản nháp vẽ mọi Masterpiece là ô đen có "?", kể cả khi đã giải (`js/app.js`, hàm
      `buildWall`), trong khi dòng T8 là "Rõ (lộ tranh)" với mộc vàng, pill, viền và ngày, và dòng T9 là dim 40% với đĩa khoá
      tâm. Dữ liệu của bản nháp không có Masterpiece nào đã giải, nên trang không hiện ca này (bản soát 8078602530, J-06).
      Câu trả lời của Paul trong chat cho ba điểm của tường (8086189333, điểm 12 tới 14) ở điểm 43.
14. **Chữ mới trên màn hình.** "Room II · Landscapes" (màn xem tranh), "5 of 16 pieces", số La Mã
    I đến V (phòng tranh), mục "The Story" ở màn xem tranh, tên bảo tàng cạnh tác giả; từ commit thứ
    năm thêm "Level 1 Pack" và "Store" ở màn chính khi tranh chưa mua. Từ commit thứ bảy có số
    catalogue "No. N" ở bốn màn: màn chính ("Landscapes · No. 38"; số đứng chỗ "Room II" vì nhãn
    hẹp, nên màn chính không còn "Room II"), thanh trên màn chơi ("NO. 38 · LANDSCAPES · 16 PIECES"),
    màn hoàn thành ("No. 38 · 16 pieces · finished") và màn xem tranh ("No. 38 · 13 of 25"). Từ
    commit thứ tám có "Settings", "Done" và ba dòng cài đặt trong hộp Restart (từ `4bea8e4` ở menu ba gạch). Các chuỗi của kệ đang
    được duyệt nguyên văn trong UI-5.
15. **Asset và màu mới.** Mặt sau mảnh ghép màu nâu vải bìa, hạt giấy, hình cáo ghép từ 14 mảnh
    splash, khung gỗ (hai sắc nâu) và đường chỉ (bốn sắc vàng đồng), hai luồng đèn. PLAY-1 §3 để
    "token/font/asset mới" ngoài phạm vi; các màu này chưa phải token của game.
16. **Khung nhưng chưa có passe-partout ở màn chính.** Bản yêu cầu ghi "khung + passe-partout".
    Màn chính hiện chỉ có khung gỗ sát tranh; thêm lớp giấy bo thì tranh nhỏ đi. Có khung, mỗi ô
    ghép ở bề rộng 384 đã nhỏ từ 76,8 còn 72,8 (tính từ `heroGeom()` ở `72d9664`, chưa chạy).
17. **Chấm số lần gợi ý.** Nền mực chữ kem (tính từ `app.css` ở `72d9664`: 13,6:1) thay cho nền đồng chữ kem của PR #205
    (tính từ `vintage_palette.dart` ở `aa7205a`: khoảng 3,6:1).
18. **Vùng chạm dưới 56.** `harness/thresholds.yaml:15` ghi `touch_target_dp: 56` cho điều khiển;
    sàn 48 cho nút phụ mới là đề xuất chờ Paul (PR #205 mục H1). Khung 384; menu và Hint đo bằng `tools/run7.sh`, lượt `measure` (`t6_measure.js`), Skip vẽ 65×34 đo bằng `t7_skip.js`, các
    số còn lại tính từ `app.css` ở `72d9664`, chưa đo:
    Preview, Hint và nút menu 48×48 (trước `4bea8e4` là nút lùi và Restart); ba nút cuối màn hoàn thành vẽ cao 40 và 30, vùng chạm
    cao 48; "Skip ›" từ commit thứ năm vẽ 65×34, vùng chạm 81×52; ô chọn lưới, Jigsaw và Words cao
    54. Đĩa ổ khoá ở màn chính chỉ là hình, không phải nút. Ở vòng này em
    nới vùng chạm (không đổi hình vẽ) của hai chỗ còn dưới 48: phím khay vẽ 52×38, vùng chạm nay
    52×48; nút Continue vẽ cao 46, vùng chạm nay cao 48. Không nút nào đạt 56.

### D. Lệch game hiện tại ở phần nhìn

19. Tranh ở màn chính bị cắt theo khung dọc 5 cột và bỏ lề giấy trắng của bản in, bản đồ. Đây là
    ảnh bìa của màn chính; việc cắt bàn ghép là điểm 2.
20. Tường phòng tranh màu nâu đậm ngay cả khi giao diện để Sáng. Màn chính và màn chơi vẫn theo
    Sáng hoặc Tối. Trả lời trong chat 23/12: nhận. Người dùng xác nhận trong chat đó là quyết của Paul (ghi ở issue #2,
    7982760827 mục 11); lời trong chat, chưa phải §0, và trên head này chưa có §0.
21. Trên nền Sáng, lúc mở đầu màn hình tối đi khoảng nửa giây rồi mới sáng đèn.
22. Mảnh tự lật khi màn chính đứng yên là em thêm, để lúc nào cũng thấy hiệu ứng lật. Bỏ được.
23. Lúc 100%, đường nét mảnh ghép tan đi và ô tranh hiện liền (mục 3, điểm 9). PR #205 ở `4032c41`
    cũng bỏ đường nét: chúng mờ đi trong 30% đầu của lần mở cả bức (`vintage_board_painter.dart`, `seamsGoneAt` 0,3);
    bản nháp theo từ vòng 18 (mục 21).
24. Thanh công cụ của bản nháp có nút "Swap painting" (trước là "Mở bức kế") cho xem lại đoạn mở đầu kể cả khi máy bật "Giảm
    chuyển động". Đây là công cụ của bản nháp, không đề xuất cho game.
25. **Nhãn "5 of 16" và hình "thiếu đúng một mảnh" không khớp nhau.** Màn chính vẽ bộ ghép gần xong
    (thiếu một mảnh) trong khi nhãn ghi 5 trên 16, và sau Continue còn 11 mảnh chưa đặt; người
    chơi dễ hiểu là chỉ còn một mảnh. Trả lời trong chat 23/12: giữ ý "mảnh cuối"; bản dựng thử
    giữ nguyên. Người dùng xác nhận trong chat đó là quyết của Paul (ghi ở issue #2, 7982760827 mục 12); lời trong chat,
    chưa phải §0, và trên head này chưa có §0.

Thêm ngày 24/12 (mục 19): chữ đầu đoạn to (drop cap) ở khung truyện của màn hoàn thành, 55 px ở điện thoại và 68 px ở
máy tính bảng lớn dọc và ngang. Game ở PR #205 (`aa7205a`) không có; bỏ các dòng `.s-text::first-letter` là bằng game.

### E. Luật cho mười bức ở màn chính (cần viết thành luật nếu nhận)

26. **Đang có ván ghép dở.** Bản nháp gộp hai việc: bức tới lượt cũng là bức "đang ghép dở" (5
    trên 16 mảnh). Game thật cần luật: lúc đang ghép dở thì màn chính hiện bức đó hay bức tới
    lượt, và nhãn cùng nút Continue đi theo bức nào (liên quan điểm 6). Câu trả lời 7 (mục 11; issue #2, 7983099781 mục 6) thêm
    một trường hợp: Masterpiece đang ghép dở hiện ở màn chính để hỏi chơi tiếp.
27. **Tên tranh.** Từ commit thứ mười, mọi màn hiện **tên đầy đủ** trong manifest, không rút gọn,
    không dấu "…" (câu 1, mục 13). Từ commit thứ mười ba, tên **không bao giờ nhỏ hơn 17 px** (17 là cỡ
    nhìn thấy, cả trong game: khoảng 12,6 sp ở chữ máy 1,35, lời trong chat 25/12 ở 8050884949 mục 4; mục 16). Thanh trên màn chơi: một dòng nhỏ dần từ 21 tới 17 px, vẫn dài thì xuống
    dòng ở 17 px; khối tên lớn dần xuống dưới, và bàn chơi nhường chỗ: khung bàn dịch xuống trong phần
    trống của bàn vuông, không đủ thì bàn nhỏ lại (có thể quá 10%, theo câu trả lời lúc 9:50 ngày 24/12, "Ok cho nhỏ hơn 10% đi"; cùng ý ghi cho PR #205 ở
    8050842069 mục 3).
    Nhãn màn chính: nhỏ dần tới 17 px, rồi dùng nét 700 và khoảng cách khít hơn; vẫn không vừa giữa khung
    tranh và dải Collection Archive thì bức tranh màn chính bớt một hàng mảnh. Màn hoàn thành: từ `4bea8e4`
    không còn khối tên ở trên; tên chỉ hiện trong khung truyện, thu từ 21 xuống 18 px cho vừa
    hai dòng, cần quá hai dòng ngay ở 18 px thì giữ 18 px và xuống dòng, theo lời trong chat lúc 10:43 và
    12:26 ngày 24/12 và cùng luật với PR #205 (ghi ở 8050884949 mục 1 và 8052005632 mục 5; mục 18; từ vòng 18 chỉ dưới 18 khi một chữ rộng hơn dòng, không
    dưới cỡ chữ truyện, mục 21). Trước `4bea8e4`,
    tên ở khung truyện nhỏ nhất 17 px và phần truyện cuộn nhường chỗ. Tên dài nhất trong cả 125 bức (145 ký tự,
    `landscapes_1_10`) đã thử trên cả mười bức (`tools/t14_floor.js`; mục 7, mục 16). Trước commit thứ mười ba, nhãn màn chính
    xuống tới 12 px và thanh trên tới 11 px. Ảnh 04 và ảnh 15 chụp
    trước commit thứ mười. Tên tác giả vẫn bỏ phần trong ngoặc. Cột "Tên ngắn trên nhãn" ở mục 6 nay
    chỉ còn dùng cho ô chọn tranh của thanh công cụ bản nháp, không hiện trong giao diện.
28. **Phòng Space** từ 29/12 có hai bản khắc một màu, cùng của Andreas Cellarius (`space_1_12`, `space_1_23`).
29. **Không còn bức nào của Hokusai** từ 29/12 (trước đó có ba: sóng lớn, Phú Sĩ đỏ, gà trống).
30. **Năm trong manifest không khớp câu chuyện, ở hai bức** (hai bức này không còn ở màn chính từ 29/12). Số liệu có sẵn trên `main`, PR này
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

32. Màn ngang của điện thoại (câu trả lời 5 bỏ việc bắt buộc xoay ngang; máy tính bảng cầm ngang có từ 24/12, mục 19); Menu, Store, Settings, Sound (mới có
    danh sách mục); chế độ Words; kéo thả thật; hành vi khi chạm tranh khoá và Masterpiece; luật cho
    "Next painting" khi bức kế là Masterpiece hoặc hết chủ đề (điểm 10); Masterpiece đang dở ở màn
    chính (điểm 7).

### H. Thêm từ bản soát độc lập ngày 25/12 (mục 20; bản soát ngoài repo, không có trên issue #2)

Các điểm trả lời trong chat được ghi là câu trả lời trong chat, chưa phải §0; điểm nào đổi contract đã khoá vẫn chờ Paul.

33. **Màn chính theo gói đã mua.** Chưa mua: hai bức free thay nhau; đã mua: mười bức (câu trả lời 24/12, 16:31, nửa đầu chép ở `tools/prep4.py`; lời trong chat, chép ở issue #2, 8166379728 việc 1).
    Bức free thứ hai `landscapes_1_02` là người dựng chọn. SHELF-VIS-1 §2.3, UI-5.
34. **Phông Berkshire Swash và dòng Jigsaw Puzzles** dưới chữ PaperFox, nếu đưa vào game (phông chưa có trong
    `assets/fonts/`).
35. **Logo mở đầu:** ở nền tối, khi máy bật giảm chuyển động, và chỗ đặt nút xem lại (SPLASH §0.1, §0.3).
36. **Bố cục máy tính bảng, cầm dọc và cầm ngang** (LAND-1), gồm luật máy lớn ở mục 20; tên 26 xuống 22 trong khung
    truyện của máy lớn theo lời trong chat 25/12 (8052005632 mục 3), chữ truyện cầm dọc theo bảng mốc ở mục 21.
37. **Bàn của tranh giữ tỉ lệ riêng khi cầm dọc.** Đến vòng 17 trang nháp giữ bàn trong diện tích ô vuông, nhỏ hơn trong
    game (Alexandria ở 375×667: 253×194 ở `4bea8e4`, 330×253 từ `8ea470e`; tính từ `geom()`). Vòng 18 theo cách đo của PR #205 (`_portrait`, `fit()`): bàn dùng
    hết bề ngang hoặc hết chiều cao còn trống (mục 21; Zodiac ở 430×932 nay 356×460, đo bằng `t6_measure.js`). Còn chờ Paul vì đổi
    PLAY-1 §2.20 như PR #205.
38. **Khác PR #205: tên ở thanh trên màn chơi khi cầm dọc.** Trang nháp nhỏ dần tới 17 rồi mới xuống dòng; game ở
    `aa7205a` xuống dòng ở 21 trước (`_sizesFor`, `vintage_play_screen.dart`). Saint Mark's ở 440×821: 17 px hai dòng ở trang
    nháp (`tools/t8_label.js`, lượt `label8` của `run7.sh`).
39. **Khác PR #205: Back to Home rồi Continue** luôn về ván mẫu (13 mảnh đã đặt thành 5, gợi ý về 3), vì trang nháp
    không có bản lưu thật (điểm 26); game mở ván đang dở cùng số gợi ý đã dùng: từ đợt 22 của PR #205 (`f47cdf6`), vào lại
    hay app bị tắt không hồi lượt gợi ý (quyết mới ghi ở issue #2, 8086893429; lời trong chat, chưa phải §0). Ở `aa7205a`,
    ván chưa đặt mảnh nào vẫn hồi đủ 3 (bản soát 8089070763 mục 1); PR #205 sửa ca này ở đợt 23 (`88e9a7f`), gồm cả ca đặt
    mảnh rồi gỡ hết về khay (quyết ghi ở issue #2, 8089185606 và 8089495633; lời trong chat, chưa phải §0).
40. **Khác PR #205: tên ở cửa sổ được miễn.** Cửa sổ chỉ được miễn hiện đủ tên khi bàn chưa nhường dưới 72 (lời trong chat
    25/12, ghi ở 8058922266). Từ vòng 19 (bản nháp theo PR #205 ở `996fe3b`) không cửa sổ nào trong bảng ở mục 21 còn được
    miễn; thấp hơn nữa thì có (360×360 và 320×400, với hai tên dài nhất, trên tranh vuông `landscapes_1_13`; `tools/t18_split.js`
    ở `72d9664`). Ở đó bản nháp giữ cỡ 17 nhìn thấy và
    dừng ở dòng nguyên cuối cùng, không "…". Câu trả lời trong chat, ghi ở 8065081303: giữ đúng như vậy (cỡ 17, dừng ở dòng
    nguyên cuối, không "…"); lời trong chat, chưa phải §0. Cột tên cầm ngang của PR #205 cho tên nhỏ tiếp dưới 17 khi vẫn
    thiếu chỗ (bàn đã ở sàn 40%, khe đã khép): tới 12 ở `996fe3b`, tới 14 nhìn thấy từ `2558366`. Mã không xét cửa sổ có được
    miễn hay không; vòng 20 ghi sai là chỉ ở cửa sổ được miễn (bản soát 8070171911, PR208H-03). Câu
    trả lời trong chat điều phối, ghi ở 8075652330 câu 1 và 2 (PR205G-01): mức 35% không tính thanh của máy (diện tích cửa sổ trừ thanh, chia cho diện tích màn hình trừ thanh); ở cửa sổ cầm ngang trên 35%, khi bàn đã ở sàn 40% và khe đã khép, hai tên Hokusai được nhỏ tới 14 đến 16 nhìn thấy, không dưới 14, vẫn hiện đủ, bàn không nhỏ dưới 40%; cửa sổ dọc trên 35% vẫn giữ luật đủ từ 17. Lời trong
    chat, chưa phải §0. Bản nháp vẫn giữ 17 (8065081303).

Bản soát còn ghi (bản soát ngoài repo, không có trên issue #2): sau Skip ba nút không nhận chạm trong 0,8 giây (`app.js` ở
`45a3165`), trong khi lời chọn ngày 23/12 là nhận ngay, chỉ chặn 0,3 giây ở chỗ Skip (7982760827 mục 1; 8008869064 mục 1). Vòng 17 đã sửa theo lời chọn đó (mục 20). Vòng 18 thêm hai chi tiết của PR #205: chỗ Skip tính rộng
thêm 8 px mỗi phía và mỗi chạm ở đó tính lại 300 ms; ba nút hiện bằng cách khác (đọc tới cuối, truyện vừa khung) nhận chạm
sau 800 ms (mục 21). Báo cáo gốc của người soát còn nêu hai
điểm nhỏ: truyện vừa khung thì trang nháp tự hiện giờ chơi và ba nút, còn game (PR #205 ở `aa7205a`, `vintage_story_panel.dart`) chờ kéo 60 và ghim nút ở chân khung;
vài vùng chạm dưới 48 ngoài điểm 18 (dải Collection Archive 46 trên điện thoại, mũi tên khay 44 ở máy tính bảng cầm ngang;
tính từ `app.css` dòng 234 và `app.js` dòng 816 ở `72d9664`, chưa chạy).

### I. Thêm ở vòng 19 (25/12)

41. **Phòng tranh: tranh tự sáng** (mục 23). Lời chọn trong chat lúc 20:49 ngày 25/12, ghi nhận ở 8066432367 câu 2 (cùng nội
    dung 8066400643); lời trong chat, chưa phải §0. Các chỗ lệch SHELF-VIS-1 dưới đây chờ §0 của Paul, và bản nháp giữ như
    hiện tại tới khi Paul quyết. Cả năm chỗ dưới đây đi ngược §0.1 của SHELF-VIS-1, phần ghi "Đã chốt trước (không mở lại)": mục 1
    (Paul 15–16/12: tranh khoá chỉ dim nhẹ, vẫn nhận ra tranh, có ổ khoá đè trên; tranh mở được chưa giải thì rõ), mục 2 (Paul
    16/12: "hình mờ có hình ổ khoá") và mục 4 (Paul chọn 19/12: dim 40%). Paul phải mở lại chính các quyết đó, không chỉ duyệt
    một chỗ lệch (bản soát 8070171911, PR208H-01; bản soát 8078602530, J-01):
    - lúc nằm yên, tranh mở chưa chơi (T1) có lớp `#0C0804` độ đục .42: trái §0.1 mục 1 ("Free/mở được chưa giải → rõ, không
      mờ"; quyết này bỏ lớp mờ 0,45 của UI-4 khỏi mọi tranh chưa giải, và lớp .42 gần với lớp đã bỏ đó) và §3 dòng T1 ("Rõ");
    - lúc nằm yên, tranh khoá chưa giải (T4) có lớp .22 trên lớp `#140F0A` 40% của game, tối khoảng 53% (1 − 0,60 × 0,78 =
      0,532): trái §0.1 mục 4 ("Dim 40%"), §2.1 (một lớp duy nhất, alpha 0,40) và dòng T4 ("Dim 40%");
    - trong lượt sáng, tranh khoá chưa giải (T4) bỏ lớp 40%: trái §0.1 mục 4 (dim 40%) và mục 1 (tranh khoá dim nhẹ), và dòng
      T4 (dim 40% luôn có);
    - đĩa khoá ở tâm tranh khoá chưa giải (T4) chỉ hiện trong lượt sáng, nên lúc nằm yên không có ổ khoá đè trên: trái §0.1
      mục 1 và mục 2, và dòng T4 (luôn có); cạnh bằng .36 cạnh ngắn của tranh, từ 18 tới 34 px (§2.1: 36 dp), viền 1 (§2.1:
      1,5), hình lỗ khoá của bản nháp rộng 56% đĩa (§2.1: `Icons.lock` 20 dp); màu kem `#FAF5EA` và mực `#2E2620` như §2.1
      (các số của đĩa là §2.1, theo đề xuất ở §0.2 mục 5, chưa phải §0.1);
    - tranh khoá đã giải (T5) không bao giờ vào lượt sáng (chỉ tranh chưa chơi được chọn), nên giữ đúng lớp 40% của dòng T5,
      không có lớp .22 và không bỏ lớp 40%. Nhưng đĩa khoá của nó không bao giờ hiện, nên không có ổ khoá đè trên: trái §0.1
      mục 1 và mục 2, và dòng T5 ("Đĩa khoá tâm"); và dấu cáo của tranh đã giải vẫn được vẽ (`js/app.js`, hàm `buildWall`),
      trong khi dòng T5 ghi "không mộc" và §3 mục 2 cho khoá thắng đã giải. Ba tranh đã giải trong dữ liệu của bản nháp đều
      là bức đầu của chủ đề, luôn mở, nên trang nháp không có ô T5 nào; nhánh mã thì có. Vòng 20 ghi T5 vào hai chỗ lệch của
      lượt sáng, sai vì T5 không bao giờ sáng.
    Quầng sáng ấm đứng yên sau mỗi tranh đã mở (lớp `.pool`, giữ theo 8075652330 câu 6) không nằm trong danh sách trên:
    SHELF-VIS-1 không nói tới lớp nào sau hay quanh tranh, và quầng không đổi điểm ảnh nào của tranh (mục 23). Nó là một thứ
    mới của tường phòng tranh (điểm 13), Paul duyệt cùng §0.
    Không dùng filter, blur hay shader (§2.1 vẫn giữ). Masterpiece không bao giờ được chọn: bên dựng chọn vậy vì §2.2 không cho
    lộ tranh trước khi giải, và ghi chú của điều phối ở 8066432367 đọc "Bức còn khoá cũng được chọn" là tranh khoá thường.

### J. Thêm ở vòng 23 và 24 (26/12)

42. **Năm chỗ đổi cỡ theo PR #205** (đợt 20 ở `64563a8`, đợt 21 ở `66b9e85`; mục 27). Cùng các chỗ lệch PLAY-1 mà PR #205 kê cho Paul ở VINTAGE-PLAY.md
    17.16 (theo 8080221430, 8080860666, 8081170422): (1) cột tên cầm ngang 100: PLAY-1 chưa quy định cột tên, mock vẽ cột 128 và tên rộng 140
    (`vintage_layout.dart` dòng 585–586 ở `64563a8`; VINTAGE-PLAY.md dòng 1297 ở `4c83326`), bản nháp và PR #205 trước đây dùng 128; (2) mảnh khay cầm dọc nhỏ lại tới `min(80, max(48, làm tròn lên 0,75 × cỡ
    thường))` khi chiều cao ghìm bàn: lệch PLAY-1 §2.17 (B) (thân mảnh không nhỏ hơn nền) và quyết (a) ngày 21/12
    (`7907453012`: thiếu chỗ thì thân giữ nền, bàn nhận phần thiếu); 80 thấp hơn nền 92 của §2.12; (3) màn hoàn thành cầm
    ngang ở máy gập và máy tính bảng: bỏ kiểu chia đôi chọn ngày 22/12, khung truyện rộng ít nhất 360 và giữ trước tranh, và từ đợt 21 cặp tranh, truyện không căn giữa;
    (4) khung truyện cầm dọc ở máy gập và máy tính bảng là phần còn lại, ít nhất 300, thay 40% của máy tính bảng lớn
    (8055136060 mục 2) và 52% của máy gập, nhưng từ đợt 21 tranh không nhỏ hơn phần 52%, hay 40% ở máy tính bảng lớn, để lại
    (52% có từ `ea2f9c0`, 40% từ `5608dd4`; `64563a8` bỏ chúng cho lớp máy này, đợt 21 (`66b9e85`) đưa lại thành mức `storyMost`, được giữ khi tranh còn chỗ to thêm; Paul nhận trong chat cho PR #205, ghi ở 8087066075 câu 5, chưa phải §0); (5) theo luật ô ba phần của đợt 21 (`thirdCore`; tỉ lệ 1,54 giữa ô và mảnh có từ `ea2f9c0`), khi mảnh khay đã nhỏ lại, ô
    xếp sát theo mảnh, khay thấy hơn ba mảnh một lúc, lệch bản vẽ gốc ba mảnh một hàng (câu trả lời trong chat 26/12 cho
    PR #205, ghi ở issue #2, 8084403456), và từ câu trả lời thứ hai cùng ngày (ghi ở 8085413655 mục 5; Paul nhận trong chat, 8086189333 điểm 6) cả ở máy tính bảng
    cầm dọc mà mảnh dừng ở trần 120. Thêm cho bản nháp: chia hai nửa không đều ở 1280×800, với truyện chữ 21 phải
    cuộn, là cách đọc của bên điều phối từ lựa chọn người dùng làm cho PR #205 (8080860426 điểm 8), chưa phải lời người dùng
    cho #208. Lời trong chat, chưa phải §0.
43. **Câu trả lời của Paul cho ba điểm của PR #208** (ghi ở issue #2, 8086189333, điểm 12 tới 14; lời Paul trong chat, người
    dùng chuyển lại, chưa phải §0). (12) Tranh tự sáng, ổ khoá chỉ hiện ở lượt sáng (điểm 41): Paul nhận cho bản nháp, thay ý
    (1) và (2) của `7859449701`; trước khi đưa vào game, cho vài người thử xem có nhầm tranh khoá với tranh mở không. (13) Tường
    tranh không ghi tên, ngày, phần trăm, chữ "Masterpiece", và tranh khoá đã giải chỉ có dấu cáo (điểm 13 và 41): Paul nhận,
    thay phần tương ứng của `7859449701`. (14) Masterpiece đã giải (điểm 13, T8 và T9): Paul giữ quyết cũ, hiện lại tranh và
    tên; sửa khi đưa vào game, nên bản nháp chưa đổi `buildWall`. Các chỗ lệch SHELF-VIS-1 ở điểm 13 và 41 vẫn cần §0 của Paul.

## 6. Mười bức tranh ở màn chính

**Thay năm bức (29/12).** Chủ dự án viết: "Ở màn chính nếu tên tranh dài bị cắt thì đừng chọn tấm nào có tên dài chỉ
chọn tên ngắn hoặc vừa thôi vì mình chỉ radom 10 tấm thôi mà, bản free thì chỉ có 2 tấm", rồi chọn năm bức thay: "1 B còn
lại A" (lời trong chat, chưa phải §0; lời đầu và danh sách ghi ở issue #2, 8166379728 việc 1). `landscapes_1_13` đổi thành `landscapes_1_19`, `landmarks_1_11` thành `landmarks_1_19`,
`space_1_11` thành `space_1_12`, `a1p18` thành `a1p13`, `space_1_25` thành `space_1_23`; hai bức free giữ nguyên. Không bức
nào là Masterpiece (`tools/prep4.py` kiểm). Năm bức cũ vẫn ở `js/picks.js` cho các phép thử ván dở có tên dài
(`?pick=landscapes_1_13`), không vào lượt nào. Các số đo ghi ở những mục khác và 19 tấm ảnh kiểm (`ALBUM-UI/anh/`) có trước
ngày này là trên mười bức cũ. Nhóm tỉ lệ gốc (bàn chữ nhật) trong mười bức nay là `landscapes_1_19`, `maps_1_21`, `a1p13`,
`maps_1_16`.
Năm bức mới mang theo ảnh màn chính, ảnh bàn và bản lớn của chúng (`img/h-`, `b-`, `l-<id>.webp`, khoảng 3,4 MB), nên từ
ngày này bản sao ở `prototype/` có 24 bản lớn; các chỗ ghi 19 bản lớn ở những mục khác là trước ngày này.

Tên, tác giả, năm chép từ `content/manifest.json` (`main` `1fdbc2e`). "Vị trí" là thứ tự của bức
trong chủ đề.

Từ commit thứ mười nhãn hiện tên trong manifest; cột "Tên ngắn" chỉ còn ở ô chọn tranh của thanh
công cụ bản nháp (mục 5, điểm 27).

| Lượt | Chủ đề | Tên trong manifest | Tên ngắn (thanh công cụ bản nháp) | Tác giả, năm | Vị trí | Mã |
|---|---|---|---|---|---|---|
| 1 | Landscapes | Indian Summer | | William Trost Richards, 1875 | 19 | `landscapes_1_19` |
| 2 | Animals | The Repast of the Lion | | Henri Rousseau, 1902 | 5 | `a1p5` |
| 3 | Landmarks | El Deir, Petra | | David Roberts, 1839 | 19 | `landmarks_1_19` |
| 4 | Maps | Alexandria | | Georg Braun, 1575 | 21 | `maps_1_21` |
| 5 | Space | Planisphaerium Copernicanum | | Andreas Cellarius, 1660 | 12 | `space_1_12` |
| 6 | Landscapes | Wheat Field with Cypresses | | Vincent van Gogh, 1889 | 21 | `landscapes_1_21` |
| 7 | Animals | The Animal Creation | | Currier & Ives, 1875 | 13 | `a1p13` |
| 8 | Landmarks | The Square of Saint Mark's, Venice | | Canaletto, 1742 | 2 | `landmarks_1_02` |
| 9 | Maps | Africa | | Carel Allard, 1690 | 16 | `maps_1_16` |
| 10 | Space | Theoria Lunae | | Andreas Cellarius, 1660 | 23 | `space_1_23` |

Cách đổi lượt trong bản nháp: mỗi lần mở trang mới, màn chính hiện bức kế tiếp bức lần trước, hết
mười bức thì quay lại (khi bật "Bought", `pack=1`; chưa mua thì chỉ hai bức free thay nhau, `app.js` `TURN_FREE`). Hai lượt liền nhau luôn khác chủ đề. Bức vừa hiện được nhớ trong trình
duyệt (`localStorage`); lần đầu mở, hoặc khi máy không cho nhớ, bắt đầu ở một bức bất kỳ. Nhãn, nút
Continue, màn chơi, câu chuyện và dấu "đang ghép dở" trong phòng tranh đều đi theo bức đang hiện.

Dự bị: `landscapes_1_25`, `maps_1_25`. Danh sách dự bị trước 29/12 còn `a1p21`, `space_1_13`, `space_1_21`, `maps_1_08`,
`landmarks_1_04`, `landmarks_1_15`, nay không dùng vì tên dài, và ba bức đã vào màn chính (`a1p13`, `landscapes_1_19`,
`landscapes_1_02`).

## 7. Đã kiểm gì

Tất cả kiểm trên máy tính, bằng WebKitGTK chạy ẩn (`tools/shot.py`), bản dựng phục vụ từ máy (`python3 -m http.server`
hoặc `tools/splsrv.py`). Không có lần kiểm nào trên điện thoại thật. Nhật ký và phần lớn ảnh của các lần chạy nằm ngoài repo (19 tấm ở `ALBUM-UI/anh/`):
số và kết quả trong mục này và các mục sau là kết quả của bên dựng; chỗ nào nêu tên script thì chạy lại được bằng script đó ở
commit của lần chạy.
`tools/README.md` kê các runner và cách gọi: `run7.sh`, `run29_tablet.sh`, `run30_land.sh`, `run27_intro.sh`, `t34run.sh`,
`t36run.sh`, và từ vòng 24 `run38_rig.sh` (các phép thử của máy thử: `t41_zero`, `t39_clock`, `t42_menuclock`, `t38_keys`,
`t40_read`; lượt thiếu dòng kết quả, có lỗi script hay dòng FAULT tính là FAILED, cuối in số lượt hỏng và thoát 1 nếu có).

**Chạy lại sau khi khung rộng hết màn khi cầm máy tính bảng dọc (cũng vào PR ở `4bea8e4`).** Cả 193 lượt `tools/run7.sh` chạy lại trên bản ở máy (chưa vào PR), một lượt mỗi lúc: 0 lỗi script, tệp thiếu vẫn chỉ là ảnh lớn
của landmarks_1_03. So với lượt chạy trước, 175 lượt ra y hệt. 18 lượt khác chỉ ở thời điểm: huy hiệu lúc chụp đang bay hay
đã đậu, gợi ý ở 0,6 giây lúc đã tắt lúc chưa, đường nét đang tan ở 0 ms, khay đang đung đưa nên ô mảnh đo 97,4 hay 98 (chạy
lại ba lần trên bản cũ và bản mới đều dao động như vậy), lượt `turn` nay kịp ghi dòng báo xoay máy ở 821×440. Ba màn hoàn
thành (`done440x767-4`, `done360x740-3`, `done360x740-10`) mà lượt trước báo còn khối tên và nút ở trên vì máy chạy hai nửa
cùng lúc, nay ra như khi chạy riêng: không còn khối tên, không nút ở trên. Trên điện thoại hệ số phóng luôn là 1 và khung vẫn
là cột 384 (`sizeFrame()` trong `app.js` ở `4bea8e4`), nên bố cục điện thoại không đổi.

**Chạy lại sau luật màn hoàn thành ở máy tính bảng (cũng vào PR ở `4bea8e4`).** Luật này sửa chung phần tính bố cục và
cỡ tên trong khung truyện (`geom()` và `fitStoryTitle()` trong `app.js` ở `4bea8e4`), nên các lượt màn hoàn thành, tên tranh và cuộn của điện thoại (`t15_names`, `t15_done`,
`t19_scroll`, ở 440×821, 440×767, 375×667, 360×740 và 430×932) chạy lại: 0 lỗi script, ra y hệt lượt
trước. Ở 800×1280 khung rộng cả bề ngang, khung truyện của tranh dọc `space_1_11` từ 635 xuống 488, tranh từ 430×556
lên 541×700; tranh ngang giữ cả bề ngang, chữ 21, tên 22 đến 26 (mục 19, `tools/tabdone.sh`).

**Chạy lại sau khi thêm hiệu ứng logo (cũng vào PR ở `4bea8e4`).** Cả 193 lượt `tools/run7.sh` chạy lại trên bản
ở máy (chưa vào PR), chia hai nửa chạy cùng lúc cho nhanh: 0 lỗi script, tệp thiếu vẫn chỉ là ảnh lớn của landmarks_1_03 như dưới
đây. So từng lượt với lượt chạy trước, bỏ qua các con số: 177 lượt ra y hệt. 16 lượt khác: năm lượt chỉ khác ở dòng báo dọn
bộ nhớ đệm hoặc ở chỗ cắt kết quả giữa hai nửa; tám lượt khác ở thời điểm (huy hiệu lúc chụp đang bay hay đã đậu, gợi ý ở
0,6 giây chưa tắt, Skip thiếu một khung chụp); ba lượt màn hoàn thành (`done440x767-4`, `done360x740-3`, `done360x740-10`)
báo còn khối tên và nút ở trên trong lúc máy chạy hai nửa cùng lúc. Chạy riêng lại bảy lượt có thể là lỗi thật thì cả bảy ra
như lượt trước: ba màn hoàn thành không còn khối tên, không nút ở trên; Skip và huy hiệu bay đúng; gợi ý ở 0,6 giây lúc đã
tắt lúc chưa, như các vòng trước, và luôn tắt ở 2,5 giây. Các lượt này không chạy hiệu ứng logo vì địa chỉ có `still=1`
hoặc `s=` (`js/splash.js` dòng 21); hiệu ứng có lượt chụp riêng (31 lần gọi `scn.sh` trong `tools/run27_intro.sh`, mục 18).

**Chạy lại ở vòng 15 (đầu khung truyện cuộn theo truyện, màn khởi động, chữ PaperFox kiểu 3, dòng Jigsaw
Puzzles, màn chính theo gói đã mua), trên bản ở máy (`prototype/`), trước khi vào PR ở `4bea8e4`.** Cả loạt `tools/run7.sh` chạy lại, 193
lượt, mỗi lượt một bộ nhớ đệm trình duyệt mới: 0 lỗi script. Danh sách tệp thiếu báo một tệp, ảnh lớn của
landmarks_1_03: lượt `next-b` bấm Next painting sang bức đó, và bản sao trong PR chỉ có 19 ảnh lớn nên màn xem tranh dùng
ảnh tường thay, như đã định; trang nháp riêng có đủ 125 ảnh lớn (`tools/prep_large.py`). Từ `4bea8e4`, chạm một ô tranh còn khoá cũng không tải trước ảnh lớn
của nó (`app.js` dòng 485 ở `4bea8e4`: chỉ ô `.wt.lit` tải trước). Mới trong lượt này:

- `scroll…` (5 cỡ × 5 bức, thêm tên dài sáng, tối): 35 trên 35 lượt, mở, cuộn giữa, Skip và cuộn về đầu đều đúng:
  huy hiệu cách viền 10 và 10, không đè tranh, không đè chữ truyện.
- `scrollfly…`: huy hiệu bay khi người chơi cuộn giữa lúc nó còn bay; cả 5 cỡ đều đậu vào đầu khung truyện rồi cuộn
  về đầu đúng chỗ. Ảnh chụp lúc 600 ms (và một lần lúc 1300 ms ở 360×740) bắt được huy hiệu đang bay ngang qua vài chữ,
  như lượt trước; máy thử chạy chậm thì có lúc huy hiệu chưa đậu ở 3200 ms, chạy riêng lại thì đậu đúng.
- `scrollshort…`: truyện vừa khung thì không có đoạn chạy đến cuối và hiện hết luôn; ở 430×932, 9 trong 10 bức vừa,
  ở các cỡ khác không bức nào vừa.
- `mark…` (`t21_mark.js`): Berkshire Swash và Atkinson đã tải; PaperFox và dòng Jigsaw Puzzles hở đều hai bên, cặp chữ
  hở đều trên dưới, ở 440×821, A23, 375×667 và 360×740 (bảng ở mục 18).
- `turns` (`t24_turns.js`): chưa mua thì chỉ 2 bức free, không ổ khoá; bật tắt Bought ở màn chính và ở phòng tranh đều
  đổi đúng danh sách (bảng ở mục 18).
- Màn khởi động (`tools/boot/`, chạy tay, không nằm trong `run7.sh`): bảng ở mục 18.

**Chạy lại ở commit thứ mười ba (tên không nhỏ hơn 17 px), trên đúng bản sao trong PR (`prototype/`).**
Cả loạt `tools/run7.sh` chạy lại và đều qua. Thêm `tools/t14_floor.js`: đặt tên dài nhất cả bộ (145 ký
tự) lên từng bức trong mười bức, đo nhãn màn chính rồi bấm Continue đo thanh trên màn chơi. `run7.sh`
chạy nó ở 440×821, cỡ A23 (440×767), 375×667 và 360×740 (cửa sổ thử đóng sau 30 giây, nên mỗi lượt hai hoặc ba
bức: `run7.sh` đặt `T14A`, `T14B` là 0 3, 3 6, 6 8, 8 10). Kết quả ở mọi cỡ và cả mười bức: tên đủ, 17 px, không cắt, thanh trên kết thúc trên khung bàn,
nhãn màn chính nằm trong dải giữa khung tranh và dải Collection Archive. Bàn nhỏ đi bao nhiêu và tranh
màn chính bớt mấy hàng ở mục 16. Tên dài nhất nền tối cũng chạy ở A23, 375×667 và 360×740
(`longd…`). Cửa sổ ngang 821×440 vẫn hiện ghi chú "Draft note" xoay dọc (lượt `turn` của `run7.sh`), vì bản dựng thử chưa có màn ngang cho điện
thoại; màn ngang điện thoại thuộc PR #205. Máy tính bảng cầm ngang (cạnh ngắn từ 600) có bản riêng (mục 19).

**Chạy lại ở commit thứ mười hai (thanh công cụ và bảng Options bằng tiếng Anh, lượt đo 375×667), trên
đúng bản sao trong PR (`prototype/`).** Cả loạt `tools/run7.sh` chạy lại và đều qua như commit thứ mười
một. `run7.sh` thêm lượt `long375` ở cửa sổ 375×667 (khung game 375×629), nên số đo ở cỡ này nay do bộ
kiểm đo, không còn là đo tay (D3, 8008869417). Nút khay đổi thành
"Rail" và "Paper" (`index.html` dòng 35 ở `f246f43`). Trang mang `lang="en"`, tiêu đề
"PaperFox Album UI Draft" (`index.html` dòng 2 và 6).

**Chạy lại ở commit thứ mười một ("Settings", chữ tiếng Anh trong khung game, tên dài ở cỡ A23), trên
đúng bản sao trong PR (`prototype/`).** Cả loạt `tools/run7.sh` chạy lại ở 440×821 và đều qua như commit
thứ mười. `run7.sh` nay nhận cỡ cửa sổ cho từng lượt chạy, và thêm hai lượt của `t8_long.js`:

- Cỡ A23: cửa sổ 440×767 cho khung game 384×729 như bản soát (N4, issue #2, 7993689995). Trước khi sửa, tên dài nhất (145 ký
  tự) ở 12 px kết thúc ở 115, khung bàn bắt đầu ở 112, tức chạm vào khung 3 điểm. Nay thanh trên nhỏ
  tiếp tới 11 px với dòng khít hơn: tên kết thúc ở 100, cách khung bàn 12. Nhãn màn chính ở cỡ này 13 px.
- Máy nhỏ 360×740 (khung game 360×702): tên kết thúc ở 107, khung bàn ở 112. Ở 375×667 (khung
  375×629): 100 và 112 (ở commit này đo tay; từ commit thứ mười hai là lượt `long375` của `run7.sh`). Cách cuối cùng (bỏ dòng "NO. 38 · LANDSCAPES · 16 PIECES" dưới tên nếu 11 px
  vẫn không vừa) chưa phải dùng ở cỡ nào đã thử.
- Menu chính ghi "Settings"; không còn chữ "Setting" thiếu s trong bản dựng thử (`git grep -w Setting b167721` trong `prototype/` không ra dòng nào).
- Trong khung game không còn chữ tiếng Việt: các ghi chú của bản nháp (Store, tranh khoá,
  Masterpiece, Next painting, Words, màn ngang) nay bằng tiếng Anh và mở đầu bằng "Draft note"; khung
  game mang `lang="en"` (`index.html` dòng 44 ở `b167721`). Ở commit này thanh công cụ của bản nháp và bảng Tuỳ chọn vẫn bằng tiếng Việt (`index.html` dòng 2 và 12 tới 42)
  vì là công cụ xem nháp, không thuộc game; lý do đó không còn áp dụng từ commit thứ mười hai.

**Chạy lại ở commit thứ mười (tên đầy đủ, số theo chỗ treo, tai mảnh theo PLAY-1 §2.5), trên đúng
bản sao trong PR (`prototype/`), cỡ 440×821.** Cả loạt `tools/run7.sh` chạy lại và đều qua: đường nét
lúc hoàn thành lệch 0 ở mọi lưới, kể cả hai bàn chữ nhật; cỡ khung và bàn không đổi. Thêm hai kịch bản:

- `tools/t8_long.js`: đặt tên dài nhất trong cả bộ (145 ký tự) lên bức đang hiện rồi đổi tranh bằng ô
  chọn của bản nháp. Nhãn màn chính: đủ tên, 12 px nét 700, mọi dòng trong nhãn, nhãn nằm dưới khung
  và trên dải Collection Archive, không đè con cáo, không dấu "…" (nền sáng, nền tối, tranh đã mua và
  chưa mua). Bấm Continue: thanh trên màn chơi đủ tên, 15 px, không chạm nút lùi hay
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
  `#8A7860` (`css/app.css` dòng 28 tới 29 và 380 tới 384 ở `8197d0f`). Hộp vẫn hỏi lại trước khi chơi lại; đóng Settings vẫn về đúng ván 8 trên 16.
- `t8_label.js` (F2, 7991472667) nay đo vị trí thật của từng dòng chữ so với ô của nó, và kiểm tên cùng dòng phụ
  ở thanh trên không chạm nút lùi và Restart; `t8_home.js` (mới) kiểm nhãn màn chính. Cả hai chạy với
  cả mười bức (F3). Mọi tên đều nằm trong ô ("inside"), không chỗ nào cắt bằng dấu ba chấm, mọi nhãn
  có số "No. N". Để chắc phép đo bắt được lỗi, ép một tên to quá ô thì cả hai script đều báo "SPILLS" (thông điệp
  `8197d0f`). Phép đo cho phép phần chữ nhô quá dòng do khoảng cách dòng hẹp (nửa phần chênh giữa
  chiều cao chữ và chiều cao dòng), vì đó không phải tràn.
- Hộp nền tối ở màn ngang của điện thoại không có ở đây; màn ngang điện thoại thuộc PR #205. Máy tính bảng cầm ngang có
  hộp nền tối (mục 19).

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
khi đó chỉ chạy năm bức (bản soát `54646e9`, 7991472667 F3; từ commit thứ chín `run7.sh` chạy đủ mười):

- Không chỗ nào trên màn cắt chữ bằng dấu ba chấm. Câu "không tên nào tràn khỏi ô" ở commit thứ bảy
  chưa được script kiểm hết (F2); commit thứ chín thêm phép đo chữ so với ô (khối commit thứ chín ở
  trên). Tên ở màn hoàn
  thành là tên đầy đủ trong manifest, nhỏ dần theo độ dài (21, 18 hoặc 16 px, `app.js` dòng 103 ở `54646e9`; từ commit thứ mười ba nhỏ
  nhất 17 px; từ `4bea8e4` thu từ 21 xuống 18 px cho vừa hai dòng, dài hơn thì giữ 18 px, mục 18; vòng 18 theo đúng PR #205, mục 21).
- Ở commit thứ bảy (đã thay từ commit thứ mười: tên đầy đủ ở mọi màn, mục 5 điểm 27; từ commit thứ
  mười ba không nhỏ hơn 17 px, mục 16): màn chơi và màn chính dùng tên đầy đủ khi tên dài tới 44 ký tự,
  quá thế thì dùng tên tới chỗ ngắt tự nhiên trong `picks.js` (ví dụ "Under the Wave off Kanagawa"),
  không dấu ba chấm (`app.js` dòng 51 tới 54 ở `54646e9`). Tên ở thanh trên nhỏ dần tới 15 px rồi mới xuống hai dòng (`fitName()`, dòng 119 tới 120).
- Số catalogue có ở nhãn màn chính, dòng dưới tên ở màn chơi, dòng trên tên ở màn hoàn thành và màn
  xem tranh (`app.js` dòng 102, 324 và 501 ở `54646e9`).
- Bàn chơi và cả bức tranh lúc 100% đều có khung, nền sáng và nền tối.

**Chạy lại ở commit thứ sáu (câu 4: cả bức tranh và bàn chữ nhật), trên đúng bản sao trong PR
(`prototype/`), cỡ 440×821.** Cả loạt `tools/run7.sh` dưới đây chạy lại sau commit này, thêm:

- Cả bức tranh lúc 100% (`tools/t7_full.js`), cả mười bức: khung cuối đúng hình bản in (chênh dưới
  0,1%), cả bản in nằm trong khung, ở trên bảng câu chuyện và trong màn hình, bàn ghép đã ẩn. Với
  sáu bức `focal_crop`, khung đầu của lúc mở ra trùng đúng ô bàn ghép (lệch dưới 1 điểm), và phần
  bản in hiện trong khung đầu đúng là phần bàn đã cắt; so ảnh chụp khung đầu với ảnh chụp bàn
  ghép (chế độ `freeze` và `board` của `t7_full.js` ở `a6fd6e1`; từ vòng 18 chỉ còn `freeze`) thì giống bằng mắt. Bốn bức tỉ lệ
  gốc không có lúc mở ra.
- Bàn chữ nhật: tờ hoàng đạo (dọc) 275×356, khung giấy 287×368, mảnh trong khay 83×107; Alexandria
  (ngang) 356×273, khung 368×285, mảnh trong khay 109×85. Đường nét lúc hoàn thành lệch 0 ở 3×3 và
  6×6 tranh dọc, 6×6 tranh ngang nền tối, 4×4 tranh ngang vào thẳng màn hoàn thành (`seam5.js` cùng `t6_seam.js`). Hint trên tranh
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
- Màn chính với bức chưa mua (`tools/t7_lock.js`, lúc đo `?still=1&pick=1`, tức `landscapes_1_13`; từ 29/12 mở `landscapes_1_19`, chạy lại cùng số): lớp mờ 364×510 màu
  `#140F0A` 40%, đĩa ổ khoá 48×48, dòng "Level 1 Pack", thước tiến độ ẩn, nút "Store". Bấm nút và
  chạm tranh: dòng báo Store, vẫn ở màn chính, không có mảnh bay. Trên tường, bức đó tối đèn và
  không có mảnh gỗ. Bật "Đã mua": hết lớp mờ và ổ khoá, Continue vào màn chơi.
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

- Bấm lần lượt qua mọi màn bằng `tools/flow4.js` (bỏ ở commit thứ năm, còn trong lịch sử commit, `14a0b62`), mở trang với `?still=1&pick=1` vì kịch bản đi
  theo bức số 1 (màn chính → phòng tranh → đổi phòng → tranh khoá → tranh đã mở → xem tranh →
  Jigsaw → đặt 11 mảnh → câu chuyện → Skip → về phòng tranh → về màn chính → đổi bức hai lần →
  chọn bức trong Tuỳ chọn → Continue → màn chơi): mọi bước tới đúng màn, không có lỗi script,
  không thiếu tệp. Bản trước của tài liệu không ghi lần chạy lại sau commit thứ ba; lần này chạy lại sau mọi thay đổi của commit thứ tư.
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
  (trước đây trang bỏ qua cài đặt này tới khi tải lại: `app.js` dòng 613 ở `5d14e94` thêm lớp `force` mà không bỏ); Continue vào thẳng màn chơi, không có mảnh
  bay; ghép xong thì đường nét mất ngay, đo ở 450 ms đã lệch 0.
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
- Đối chiếu `content/manifest.json`: không bức nào trong mười bức và hai bức dự bị là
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
- Bàn chữ nhật mới dựng cho bốn bức của bản dựng thử; 50 tranh tỉ lệ gốc còn lại chưa xem (54 tranh trong `content/manifest.json` không có `jigsaw_framing: focal_crop`). Tranh
  dài quá 1,5 chưa có bức nào để thử phần cắt theo trần.
- Các dòng trong phần Settings của menu ba gạch chỉ để xem: chưa bật tắt được Sound, Theme hay Keep
  screen on từ đó.
- Khung bàn chơi và số catalogue mới xem ở mười bức; khung chưa thử ở bàn 3×3 và 6×6 nền tối trên
  máy thật, và chưa đo độ tương phản của chỉ đồng trên nền tối.
- Hộp Restart nền tối có ở màn dọc và ở máy tính bảng cầm ngang; điện thoại cầm ngang chưa có.
- Tên rất dài ở 17 px, bàn nhỏ đi tới 24,1% (vòng 18, mục 21) và tranh màn chính bớt một hàng mới xem trên máy tính; chưa
  xem trên điện thoại thật và với chữ phóng to. Trong game, 17 là cỡ nhìn thấy (khoảng 12,6 sp ở chữ máy
  1,35, 8050884949 mục 4); trang nháp không giả lập chữ máy phóng to, nên chưa xem được trường hợp đó. Tai mảnh mới đo ở bàn 4×4; các lưới khác dùng cùng công thức nhưng chưa đo riêng.
- Ổ khoá và dòng "Level 1 Pack" ở màn chính chưa xét với chữ phóng to và TalkBack.
- Đoạn đường nét tan lúc hoàn thành chưa xem trên điện thoại thật.
- "Giảm chuyển động" mới kiểm phần do script điều khiển, bằng giả lập. Phần quy định trong CSS
  (`@media (prefers-reduced-motion: reduce)`) chưa kiểm được trên máy bật cài đặt này thật.
- Màn ngang của điện thoại chưa dựng. Máy tính bảng cầm ngang mới xem trên máy tính, chưa trên máy thật; iPad không bảo
  đảm khoá xoay (TN3192 của Apple), nên bản ngang là cách giữ màn đẹp khi máy xoay.
- Chữ phóng to 200% và TalkBack chưa xét.
- Tương phản chỉ tính theo cặp màu ở vòng 1 (chữ chính 13,7:1, chữ phụ 9,1:1; nền tối 13,6 / 8,9;
  tính từ màu của game, `lib/theme/paper_fox_tokens.dart` dòng 129 tới 132 và 159 tới 162). Chưa tính lại cho khung, bảng gỗ và vùng tối của đèn sân
  khấu ở vòng 3 và 4, chưa đo trên ảnh thật của máy.
- Mỗi lần mở tải thêm ảnh của một bức (khoảng 0,2 đến 1 MB); chưa đo trên mạng di động. Trong
  game thật ảnh nằm sẵn trong máy nên điểm này chỉ là của bản dựng thử.
- Hiệu ứng logo khi mở app: video H.264 không phát được trên WebKit máy tính của bên dựng, nên mới thử bằng bản thay
  hiện đúng khung hình của tệp (mục 18). Chưa nghe tiếng, chưa xem độ mượt, chưa thử trình duyệt chặn tiếng thật trên
  iPhone hay A23.
- Máy tính bảng mới xem trên máy tính, bằng cửa sổ cỡ máy tính bảng; chưa thử trên iPad hay máy tính bảng Android
  thật, chưa thử chia đôi màn hình. Cỡ là CSS px của cửa sổ, tính cả thanh công cụ cao 38 của bản nháp.
- Bản nháp chưa chạy qua Flutter: đây là HTML, CSS và canvas. Chưa có ước lượng công dựng lại
  bằng Flutter, và chưa biết hiệu ứng lật cùng đèn sân khấu tốn bao nhiêu trên máy yếu.
- CI của PR này chỉ cho biết PR không làm hỏng gì trong game; CI không kiểm bản dựng thử.

## 9. Trong PR có gì, để ngoài những gì

Trong PR (tất cả dưới `docs/proposals/`):

- `ALBUM-UI.md`: tài liệu này.
- `ALBUM-UI/prototype/`: bản dựng thử vòng 4 cùng các sửa đổi của commit thứ ba đến `72d9664`. Gồm
  `index.html`, `css/`, `js/`, `fonts/` (năm tệp phông giống hệt `assets/fonts/` của game, kèm hai
  tệp giấy phép OFL; từ `4bea8e4` thêm Berkshire Swash cho chữ PaperFox, lấy từ `google/fonts` kèm tệp OFL
  của nó, chưa có trong game) và `img/` (125 ảnh treo tường, 19 ảnh lớn cho màn xem tranh và cho cả bức tranh lúc 100%, 10 ảnh bàn ghép
  và 10 ảnh bìa màn chính, từ `4bea8e4` thêm ảnh bìa và ảnh bàn ghép của Jalais Hill cho khách chưa mua gói, hình cáo, hạt
  giấy), và `intro/` (từ `4bea8e4`: tệp video hiệu ứng logo (bản v11; hiệu ứng ở `harness/contracts/SPLASH.md` §0.1),
  1,18 MB, và khung hình cuối của nó làm logo đứng yên, 135 KB). Trang nháp riêng có thêm bản lớn của 106 tranh còn lại
  (`tools/prep_large.py`); PR không thêm chúng. Mọi ảnh tranh đều cắt và thu nhỏ từ
  `content/packs/` của game. PR #208 có 190 tệp, khoảng 13,1 MB (12,5 MiB); vòng 17 ghi 11 MB là sai. Từ 29/12 thêm 15 ảnh
  của năm bức mới (mục 6): 205 tệp, khoảng 16,5 MB (15,8 MiB), gồm 24 ảnh lớn, 16 ảnh bàn ghép và 16 ảnh bìa.
- `ALBUM-UI/anh/`: 19 tấm ảnh kiểm, khoảng 4,4 MB.
- `ALBUM-UI/tools/`:
  - `prep1.py`, `prep2.py`, `prep4.py`: cắt ảnh và sinh dữ liệu từ repo (cần Pillow). Chạy theo
    thứ tự đó vào một thư mục trống thì ra đủ mọi tệp sinh ra của `prototype/`; mỗi script cũng
    chạy riêng được.
  - `prep_large.py`: bản lớn (1100 px cạnh dài) của cả 125 tranh cho trang nháp riêng, làm như bản lớn của
    `prep2.py`, từ `play.webp` của game. Các ảnh này không nằm trong PR (khoảng 15 MB).
  - `boot/`: các trang thử màn khởi động (khung ẩn, cỡ 0, hẹp, lớn dần, giữ hẹp không báo đổi cỡ), máy chủ thử
    cho ảnh và phông đến chậm hoặc hỏng, và `shot2.py` chụp theo mốc giờ (`boot/README.md`).
  - `inkcheck.py`: đo khoảng hở hai bên và trên dưới của chữ trên bảng gỗ, từ chính ảnh chụp.
  - `run27_intro.sh`, `scn.sh`, `shot3.py`, `splsrv.py`, `vshim.js`: thử hiệu ứng logo (mục 18). `shot3.py` chụp theo mốc
    giờ, giả lập trình duyệt chặn tiếng và giảm chuyển động; `splsrv.py` là máy chủ thử cho tệp hỏng hay chậm;
    `vshim.js` chỉ để thử, thay phần phát video bằng khung hình của chính tệp (máy không có bộ giải mã H.264).
  - `tab.sh`, `taudit.js`, `tabsheet.py`, `rot.sh`, `tabdone.sh`: thử ở cỡ máy tính bảng (mục 19). `tab.sh` chụp 17 màn
    ở một cỡ (17 lần gọi `one`) và chạy `taudit.js` (chữ hay nút ra ngoài khung, bị cắt, đè nhau); `rot.sh` xoay máy bằng một khung
    cỡ máy tính bảng (`splsrv.py` phục vụ `zz-rot.html`); `tabdone.sh` đo màn hoàn thành; `shot3.py` có thêm `INJ`, một
    đoạn chạy trước trang, chỉ để thử khung game rộng cả bề ngang (trước khi trang tự rộng hết màn).
  - `run29_tablet.sh`: các lượt kiểm của `run7.sh` cho tên dài, màn chính, chữ PaperFox, màn hoàn thành và cuộn truyện,
    chạy ở 600×960, 800×1280 và 1024×1366 (51 lượt, mục 19). `run30_land.sh`: cũng các lượt đó ở 960×600, 1280×800
    và 1366×1024. `rotgame.sh`: xoay máy giữa ván và sau Skip, ghi số mảnh còn trong khay, bộ đếm, lượt gợi ý, đoạn cuối
    truyện và giờ chơi trước và sau khi xoay. `tab.sh` nay chụp thêm màn hoàn thành lúc mở, sau Skip và lúc màn chính
    đang mở đèn (17 màn mỗi cỡ).
  - `shot.py`, `rot.py`: chụp và mở lại trang bằng WebKitGTK.
  - `flow7.js` (thay `flow4.js`), `t7_lock.js`, `t7_next.js`, `t7_skip.js`, `t7_full.js`,
    `t7_again.js`, `t8_label.js`, `t8_home.js`, `t8_long.js`, `t9_settings.js`, `t10_knob.js`,
    `t14_floor.js`, `t15_done.js`, `t15_names.js`, `t19_scroll.js`, `t19_short.js`, `t21_mark.js`, `t24_turns.js`, `seam5.js`,
    `t6_seam.js`, `t6_swipe.js`, `t6_hint.js`, `t6_restart.js`, `t6_reduce.js`, `t6_measure.js`:
    các kịch bản kiểm ở mục 7. Chạy bằng `shot.py`, đưa nội dung tệp vào tham số script (các tệp
    `t6_seam`, `t6_hint`, `t6_reduce` cần `seam5.js` đứng trước). `run7.sh` chạy cả loạt với đúng
    địa chỉ của từng kịch bản.
  - Thêm từ vòng 16 đến vòng 18, chưa kê ở đây tới vòng 18 (bản soát 4bea8e4, 8055265801 C-12): `midmove.sh` (mảnh đang bay khi mở menu
    hay xoay máy, có ca `menuwait`), `spl_log.js` (ghi nhật ký cho các lượt logo mở đầu), `t31_sign.js` (biển tên phòng ở phòng tranh:
    khoảng hở giữa số La Mã và tên chủ đề, năm phòng), `t32_fit.js` (truyện vừa khung khi cầm ngang), `t33_box.js` (hộp menu và bộ chặn chạm),
    `t34_d1.js`, `t34_end.js`, `t34run.sh` (phép thử của bản soát độc lập, theo đầu tệp `t34_d1.js` và `t34run.sh` ngày 24/12; bản soát ngoài repo, không có trên issue #2), `t36_late.js`, `t36run.sh` (ảnh màn chính
    về trễ sau khi đổi tranh), `t7_wait.js` (Hint và Skip, chờ trang), và `t18_split.js` (vòng 18: màn chơi ở cửa sổ thấp, như
    nửa màn hình chia đôi; mục 21).
  - Thêm ở vòng 19: `t37_glow.js` (phòng tranh, tranh tự sáng; mục 23). Vòng 20 thêm vào `t37_glow.js`: đếm lượt chọn, chờ 6,5 giây sau khi rời
    tường, kiểm Reduce Motion sáng ngay (mục 24).
  - Thêm ở vòng 22 đến 25: `t38_keys.js`, `t39_clock.js`, `t40_read.js`, `t41_zero.js` (vòng 22, mục 26), `t42_menuclock.js`
    (vòng 23, mục 27), `run38_rig.sh` (vòng 24, mục 28) và `README.md` (vòng 25: các runner và cách gọi, mục 7).

Nguồn của các ảnh không phải tranh:

- `img/fox.webp`: ảnh cáo chính thức `assets/splash/card_fox.png`, chỉ thu nhỏ (`prep1.py`).
- `img/fox-body.webp`, `img/leaf.webp`, `img/leaf-sh4.webp`: ghép và chép từ `assets/splash/`
  (`prep2.py`). `prep2.py` còn sinh ba ảnh bóng `leaf-sh8`, `leaf-sh16`, `leaf-sh32` mà bản dựng
  thử không dùng, nên không đưa vào PR.
- `img/back.webp` (mặt sau mảnh ghép): `prep2.py` vẽ, màu lấy từ mảnh gỗ chính thức.
- `img/paper.png`, `img/paper-light.png` (hạt giấy): do script của vòng 1 vẽ từ nhiễu ngẫu nhiên
  và vài sợi giấy, **không lấy từ nguồn ngoài nào** (`prep1.py` dòng 14 tới 18). Hai tệp trong PR ra từ một lần chạy sau của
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

## 10. Đối chiếu với bản soát của phòng Game design (issue #2, comment 7975777654, soát ở head `5d14e94`)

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

Chủ dự án trả lời theo số câu của bản soát (issue #2: 7982760827, đính chính 7983021577, 7983099781, 7983270392). Bên dựng nháp không tự xác minh được tin là của James hay của
Paul, nên mỗi dòng dưới đây là **lời trong chat, chưa phải quyết định của Paul**. Câu trả lời được
tóm lại, không chép nguyên văn. Cột cuối là điều khoản đã khoá mà câu trả lời đổi; các điểm đó vẫn
cần Paul ghi trên PR.

| Câu | Trả lời trong chat | Bản dựng thử (commit thứ năm đến `4bea8e4`) | Còn mở | Contract cần Paul sửa (điểm ở mục 5) |
|---|---|---|---|---|
| 1. Màn hoàn thành | Câu chuyện trước, nút sau khi đọc xong; nút Skip hiện sẵn từ đầu cho ai không muốn đọc; bấm Skip thì ba nút và "Time played" hiện ngay (7982760827 mục 1) | Đã dựng: Skip có khung, hiện cùng câu chuyện; bấm là hiện ngay | | S4-05 C1, UI-3 §2.2 (1) |
| 2. Next painting | Có nút; bức kế chưa mua thì bấm vào mở Store mua gói Level (7983099781 mục 4) | Đã dựng; Masterpiece hoặc hết chủ đề thì về phòng tranh | Bức kế là Masterpiece hoặc đã giải | UI-3, INSET-1 (10) |
| 3. Hình học màn chơi | Theo PR #205 (7982760827 mục 3) | Giữ như đang dựng (69, 356, 64) | | PLAY-1 §2.17, §2.20(C)(D) (3) |
| 4. 54 tranh tỉ lệ gốc | Theo khuôn ô đang có (7982760827); sau đó: màn hoàn thành hiện cả bức tranh, và bàn nhóm tỉ lệ gốc là chữ nhật theo tỉ lệ tranh, cạnh dài tối đa 1,5 lần cạnh ngắn (7983099781 mục 2, 3); riêng tranh dọc, trần đo theo chiều nào thì để sau (7992814437 mục 4) | Đã dựng: bàn chữ nhật cho bốn bức tỉ lệ gốc; nhóm `focal_crop` giữ bàn vuông; cả mười bức hiện cả bản in lúc 100% | | CROP-1 §2.4 chưa ghi trần 1,5; nay khớp PLAY-1 §2.8 (2) |
| 5. Panorama | Bỏ bắt buộc xoay ngang, bỏ hẳn bốn bức, thay bằng bốn bức khác; Masterpiece thay bằng Masterpiece (7982760827 mục 5) | Chưa đổi tranh nào: bản dựng thử vẫn treo bốn bức cũ | Bốn bức thay và bốn truyện: phòng build ghi Paul đã duyệt qua chat (7978237662, 7980100775), người dùng xác nhận 25/12 (D6, 8058699930); chưa phải §0, chưa vào game | PLAY-1 §2.11, CROP-1 §2.4 (9) |
| 6. Màn chính | Bỏ màn Bàn đọc và năm folio ("Bỏ màn cũ đó đi", lời trong chat, không có ghi nhận trên issue #2); tranh chưa mua hiện mờ, có ổ khoá (7983099781 mục 5); ngày 24/12 đổi: "khách chưa mua gói thì em random 2 tấm free thôi, khi nào khách mua gói thì mới random 10 tấm" (nửa đầu trích ở `tools/prep4.py` dòng 20–21; lời trong chat, chép ở issue #2, 8166379728 việc 1) | Đã dựng; từ `4bea8e4` chưa mua là hai bức free, không ổ khoá | Bức free thứ hai (`landscapes_1_02`) do người dựng chọn | UI-5 §0.1, §2.1–2.3; SHELF-VIS-1 §2.3 (5, 6) |
| 7. Masterpiece đang dở | Vẫn có thể hiện ở màn chính để hỏi chơi tiếp (7983099781 mục 6) | Chưa dựng (không có bản lưu thật) | | Khớp SHELF-VIS-1 §2.3 (7) |
| 8. Khay | Đổi sang thanh treo (7982760827 mục 8) | Giữ thanh treo | | PLAY-1 §2.19 (8) |
| 9. Thanh trên màn chơi | Chỉ nút lùi và Restart; Sound để trong cài đặt (7983099781 mục 1, đính chính 7983021577). Lúc 7:34 sáng 24/12: giữ ba dòng, có hỏi lại (8008387645; đã thay: từ 25/12 câu hỏi có hai dòng Keep Playing và Restart, 8065008296 Q1, vì Settings đã ở menu ba gạch). Lúc 8:11: Settings trong ván có Sound, Theme và Keep screen on (8009163431 mục 1) | Đã dựng; từ `4bea8e4` Settings là dòng thứ tư của menu ba gạch và mở phần cài đặt (Sound, Theme, Keep screen on) trong cùng tấm menu; hộp Restart chỉ hỏi lại, nay hai dòng Keep Playing và Restart; từ commit thứ chín hộp đổi màu theo nền tối | Bản ngang ở PR #205 (bản dựng thử không có màn ngang trên điện thoại; máy tính bảng cầm ngang có từ mục 19) | MENU-1 §2.5.1, PLAY-1 §2.20(A) (4) |
| 10. Dấu đã giải | Đổi sang ảnh cáo (7982760827 mục 10) | Giữ ảnh cáo | | UI-3 §2.4 (12) |
| 11. Tường nâu đậm khi Sáng | Nhận (7982760827 mục 11) | Giữ | | (20) |
| 12. Tiến độ ở màn chính | Giữ ý "mảnh cuối" (7982760827 mục 12) | Giữ | | (25) |
| 13. Bản yêu cầu 23/12 | Xác nhận là yêu cầu của Paul (7983270392); sau đó bộ tài liệu được tài khoản chủ repo đưa vào PR (`6fac6f8`) | Để nguyên thư mục `NHAN-DIEN-PAPERFOX/`; ba chỗ lệch đã sửa theo câu "Sửa cả ba" (mục 12) | | (31) |

## 12. Đối chiếu với bộ tài liệu nhận diện của Paul (`NHAN-DIEN-PAPERFOX/`, commit `6fac6f8` và `ca93fc4`)

Bộ tài liệu do tài khoản chủ repo đưa vào PR, ghi là của Paul; bản rà `RA-KHAC-BIET-2026-12-23.md`
tự ghi các đề xuất ở mục C của nó chờ Paul phán. Bảng dưới đối chiếu bản dựng thử ở commit thứ bảy
với năm yếu tố (mục 4 của bản báo cáo) và danh sách cấm (mục 5). Ba chỗ "Đã sửa" làm theo câu trả lời
trong chat lúc 19:07 ngày 23/12 ("Sửa cả ba"; lời trong chat, không có ghi nhận trên issue #2), chưa phải quyết định của Paul.

| Yếu tố hoặc điều cấm | Bản dựng thử | Ghi chú cho Paul |
|---|---|---|
| 1. Nhãn tường: tên Fraunces, tác giả · năm, gạch đồng, số catalogue; không cắt cụt | Đã sửa: hết dấu ba chấm; thêm số "No. N" ở màn chính, màn chơi, màn hoàn thành, màn xem tranh | Số là cách đánh của bản nháp (thứ tự phòng × 25 + vị trí trong phòng), không lấy từ manifest; số thuộc về chỗ treo, tranh thay vào chỗ nào mang số của chỗ đó (câu 2, mục 13). Ở màn chính số đứng chỗ số La Mã của phòng vì nhãn hẹp. Từ commit thứ mười mọi màn hiện tên đầy đủ, tên dài xuống dòng và nhỏ lại (câu 1, mục 13). |
| 2. Khung tranh và lề giấy quanh bàn, trong phần lề sẵn có | Đã sửa: viền gỗ óc chó 2 px (`#5A3F2A` sáng, `#4A3222` tối, như khay §2.19) và chỉ đồng 1 px nằm trong lề giấy 6 px; bàn giữ đúng cỡ PR #205; cả bức tranh lúc 100% có cùng khung | Khung là "nét kép mảnh", mức nhẹ nhất bản rà cho phép khi lề hẹp. |
| 3. Chất giấy album in | Có từ vòng 1: hạt giấy trên nền, mỗi màn là một trang album | |
| 4. Dấu cáo, một asset chính thức, bỏ "PF" | Có: dấu dùng ảnh cáo chính thức của game (câu trả lời trong chat 23/12, ghi ở 7982760827 mục 10; chưa phải §0), không còn "PF" | Bản rà tả dấu cáo khắc nét đơn sắc; bản nháp dùng ảnh cáo có màu. |
| 5. Câu chuyện dạng trang plate: "THE STORY", gạch đồng | Có: khối "The Story", gạch đồng dưới tên, chữ đầu lớn; nghi thức #205 giữ nguyên | Chưa có số plate riêng; số catalogue đứng ở dòng trên tên. |
| Cấm màu ngoại lai (teal, tím) | Không có | |
| Cấm nút, chip viên thuốc và icon stock | Nút của bản nháp là bảng chữ nhật có viền, không có viên thuốc; ổ khoá là hình SVG vẽ riêng trên đĩa giấy | Hình ổ khoá vẫn là kiểu quen thuộc; Paul xem có cần đổi sang dấu cáo hay không. |
| Cấm thanh tiến trình Material mỏng | Màn chính dùng thước khắc vạch; thanh cuộn dưới khay vẫn theo PR #205 (vạch mảnh có phần đồng) | Paul xem thanh cuộn khay có tính là thanh tiến trình Material không. |
| Cấm watermark, chữ đè lên tranh | Không có | |
| Cấm HUD kiểu tycoon | Không có; số lượt Hint là một chấm tròn nhỏ màu mực | |
| Panorama §2.11 | Không dựng | Commit `ca93fc4` của tài khoản chủ repo sửa mục 1 của bản báo cáo: bỏ panorama, không giữ §2.11. Nay khớp với bản nháp (bỏ panorama: issue #2, 7977250246, theo comment 7974853417 trên PR #205; chưa phải §0). |

## 13. Bản soát `54646e9` của phòng Game design (issue #2, comment 7991472667)

Bản soát kết luận CHỈNH với 12 mục. Lúc 23:16 ngày 23/12 chủ dự án trả lời trong chat "Sửa cả hai
PR": sửa các mục không cần Paul quyết. Đây là lời trong chat (không có ghi nhận trên issue #2), chưa phải quyết định của Paul. Các tệp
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
| F10 | `RA-KHAC-BIET-2026-12-23.md` vẫn giữ panorama §2.11 | Tệp của Paul, để nguyên; ghi chú đính chính ở mục 21 (D7: giữ nguyên văn, thêm đính chính; người dùng xác nhận trong chat điều phối 25/12, 8058699930) |
| F11 | `RA-KHAC-BIET` và bản báo cáo ghi "đã duyệt" cho PR #205, chưa phải §0 | Tệp của Paul, để nguyên; ghi chú đính chính ở mục 21 (D7: giữ nguyên văn, thêm đính chính; người dùng xác nhận trong chat điều phối 25/12, 8058699930) |
| F12 | Bản báo cáo dẫn một thư mục không có trong repo, và dẫn kế hoạch v2 như đã chốt (nay đã có v3, v4) | Tệp của Paul, để nguyên; ghi chú đính chính ở mục 21 (D7: giữ nguyên văn, thêm đính chính; người dùng xác nhận trong chat điều phối 25/12, 8058699930) |

Năm câu hỏi của bản soát. Lúc 23:32 ngày 23/12 cả năm câu được đưa ra trong chat, mỗi câu kèm một gợi
ý, và câu trả lời trong chat chọn cả năm gợi ý (ghi nhận ở issue #2, 7992814437). Tài khoản dùng chung nên bên dựng nháp
không biết ai bấm; đây là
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
nhưng câu trả lời trong chat lúc 7:34 sáng 24/12 sau đó giữ ba dòng có hỏi lại (8008387645). Các mục còn lại được
sửa ở commit thứ mười một vì không cần Paul quyết.

| Mục | Bản soát nói | Xử lý ở commit thứ mười một |
|---|---|---|
| R1 | Hộp Restart vẫn có câu hỏi và ba dòng, trái ghi chép hai dòng | Giữ như đã dựng: câu trả lời 7:34 sáng 24/12 là "Ba dòng, có hỏi lại" (ghi nhận 8008387645); ghi chép kia cũ hơn. `t6_restart.js` và `t9_settings.js` giữ nguyên |
| R2 | Tài liệu không nói kiểu nào được xác nhận | Đã ghi ở phần mở đầu, mục 5 điểm 4 và mục 11 câu 9 |
| R3 | Hàng câu 9 ở mục 11 có sáu ô trong bảng năm cột | Đã sửa |
| R7 | Trần 1,50 với tranh dọc "để sau" chưa ghi ở mục 5 điểm 2 và mục 11 câu 4 | Đã ghi ở cả hai chỗ |
| N3 | Cột ở mục 11 ghi "commit thứ năm" | Đã đổi thành "commit thứ năm đến thứ mười một" |
| N4 | Ở cỡ A23 (384×729) tên dài có thể đè khung bàn | Đo thật (`t8_long.js`, cửa sổ 440×767): có chạm 3 điểm. Đã sửa: thanh trên nhỏ tiếp tới 11 px; nay cách khung bàn 12 (mục 7). Từ commit thứ mười ba tên không nhỏ hơn 17 px và bàn nhường chỗ (mục 16) |
| N5 | Ghi chú trong khung game còn tiếng Việt; thanh công cụ và `lang="vi"` | Đã sửa trong khung game (tiếng Anh, "Draft note", `lang="en"`); thanh công cụ bản nháp giữ tiếng Việt vì không thuộc game; từ commit thứ mười hai cũng sang tiếng Anh (mục 15) |
| R4, R5, R6 | Tên đủ, tai mảnh, mục 13 | Bản soát xác nhận đã đạt |
| F10, F11, F12 | Lỗi trong `NHAN-DIEN-PAPERFOX/` | Tệp của Paul, để nguyên; ghi chú đính chính ở mục 21 (D7: giữ nguyên văn, thêm đính chính; người dùng xác nhận trong chat điều phối 25/12, 8058699930) |

Hai câu hỏi của bản soát: câu 1 (chạm Restart xoá ván ngay hay hỏi lại) đã có câu trả lời lúc 7:34
(hỏi lại, 8008387645). Câu 2: "Settings" có chữ s đã được xác nhận (8007657811); nhãn trong hộp là "Restart" (mục 15, D1).

## 15. Bản soát `b167721` của phòng Game design (issue #2, comment 8008869417)

Bản soát kết luận CHỈNH với ba mục nhỏ, đều trong tài liệu, và hỏi lại hai câu. Commit thứ mười hai sửa
cả ba và dựng theo hai câu trả lời. Các câu trả lời là lời trong chat sáng 24/12, chưa phải §0 của Paul.

| Mục | Bản soát nói | Xử lý ở commit thứ mười hai |
|---|---|---|
| D1 | Tài liệu còn ghi nhãn "Chơi lại" chưa ai chốt | Đã sửa: nhãn trong hộp là "Restart"; "Play again" giữ ở màn hoàn thành khi đã ghép xong, "Restart" chỉ dùng khi đang chơi (câu trả lời 3, ghi ở 8008869064). Mục 5 điểm 4 và mục 14 |
| D2 | Mục Settings trong ván chưa có quyết mà tài liệu không ghi là câu hỏi mở | Đã có câu trả lời lúc 8:11 ("Dựng cả ba mục"): Sound, Theme và Keep screen on, như bản nháp (ghi nhận 8009163431 mục 1). Ghi ở phần mở đầu, mục 5 điểm 4 và mục 11 câu 9. Phần dựng vào game thuộc PR #205 |
| D3 | Số đo ở 375×667 không có lượt nào trong `run7.sh` | Đã thêm lượt `long375` (cửa sổ 375×667); mục 7 |
| N5 | Thanh công cụ, bảng Tuỳ chọn, tiêu đề, mô tả và `lang="vi"` của trang vẫn tiếng Việt | Đã sang tiếng Anh theo câu "toàn bộ phải bằng tiếng anh hết" lúc 8:10 trong phòng Game design (ghi ở 8008966320). Tài liệu nội bộ giữ tiếng Việt |
| F10, F11, F12 | Lỗi trong `NHAN-DIEN-PAPERFOX/` | Tệp của Paul, để nguyên; ghi chú đính chính ở mục 21 (D7: giữ nguyên văn, thêm đính chính; người dùng xác nhận trong chat điều phối 25/12, 8058699930) |

Ngoài PR này: "Settings" ở menu chính của game thật (`menu_screen.dart:165`) thuộc một PR nhỏ riêng của
phòng build (8008869064, câu 5); bản dựng thử không đụng vào mã game.

## 16. Tên tranh nhỏ nhất 17 và bàn nhường chỗ (commit thứ mười ba)

Nguồn: Paul trong chat phòng build lúc 8:25 sáng 24/12 (issue #2, 8009455554, mục 3): cỡ 17 tính bằng sp
trong app thật, áp cho cả bản dựng thử này (lời trong chat 25/12 đổi lại: 17 là cỡ nhìn thấy, 8050884949 mục 4). Luật tên dài: 8008869064 mục 2. Câu trả lời trong chat lúc 9:50
sáng 24/12: "Ok cho nhỏ hơn 10% đi", tức cho bàn nhỏ đi quá 10% khi cần (issue #2 chỉ ghi đây là câu trích qua bên dựng, 8013033170; ý này được người dùng xác nhận trong chat ngày 25/12 cho PR #205: 8050842069 mục 3, 8050884949 mục 2). Lời trong chat, chưa phải §0.

Đo với tên dài nhất cả bộ (145 ký tự) trên cả mười bức (`tools/t14_floor.js`). Bàn vuông là trường hợp
nhường nhiều nhất; tranh ngang thường không phải nhỏ lại vì khung bàn còn chỗ dịch xuống.

Bảng là số đo của commit thứ mười ba. Từ vòng 18 bàn nhường chỗ theo PR #205 (theo cạnh, sàn 40%),
nên số hiện hành ở bảng cửa sổ chia đôi của mục 21: với tên 145 ký tự, 440×821 nhỏ đi 3,7%, 440×767 17,4%, 375×667
24,1%, 360×740 23,9%.

| Cửa sổ (khung game) | Thanh trên | Bàn vuông nhỏ đi | Tranh màn chính |
|---|---|---|---|
| 440×821 (384×783) | 17 px, 5 dòng | 7,3% (356 thành 330) | bớt 1 trong 7 hàng |
| 440×767, cỡ A23 (384×729) | 17 px, 5 dòng | 14,3% (350 thành 300) | bớt 1 trong 6 hàng |
| 375×667 (375×629) | 17 px, 5 dòng | 19,8% (253 thành 203) | bớt 1 trong 5 hàng |
| 360×740 (360×702) | 17 px, 6 dòng | 20,8% (331 thành 262) | bớt 1 trong 6 hàng |
| 430×932 (384×894) | 17 px, 5 dòng | 0% | bớt 1 trong 8 hàng |

Từ vòng 18 tên 83 ký tự `landscapes_1_01` làm bàn nhỏ đi 12,3% ở A23, 17% ở 375×667
và 13% ở 360×740 (mục 21).

Máy để chữ to: lúc 10:23 sáng 24/12, câu trả lời trong chat là "Nếu v thì cho cỡ chữ nhỏ đi nhé". Bên dựng nháp hiểu là:
khi máy để chữ to, tên vẫn thu xuống cỡ 17 như lúc chữ thường rồi bàn mới nhường chỗ, cả cầm dọc và cầm
ngang; tên vẫn hiện đủ (người dùng xác nhận ý này trong chat ngày 25/12: 8050842069 mục 2). Bản dựng thử dùng px của trình duyệt, không phóng theo cỡ chữ của máy, nên không
có gì phải đổi trong bản dựng thử; phần dựng vào game thuộc PR #205. Lời trong chat, chưa phải §0.

Chưa làm: cỡ 17 nhìn thấy trên máy thật khi người dùng phóng to chữ; tranh màn chính bớt hàng mới xem trên máy
tính. Phần dựng vào game của luật này thuộc PR #205.

## 17. Bản soát `2a5c484` của phòng Game design (issue #2, comment 8012732222)

Bản soát kết luận CHỈNH với 7 mục, ở head trước commit thứ mười ba. Không phải §0.

| Mục | Xử lý |
|---|---|
| PR208-01, sàn chữ 17 | Dựng ở commit thứ mười ba (mục 16); bàn nhỏ quá 10% theo câu trả lời 9:50 |
| PR208-06, tài liệu tả sai mã | Đã sửa: điểm 27 ở mục 5 và mục 16 tả cỡ chữ mới; các dòng báo trích ở mục 1 nay là chữ tiếng Anh thật; khối commit thứ bảy ở mục 7 ghi rõ là cách cũ |
| PR208-04, báo cáo nhận diện dẫn thư mục `nhan-dien-paperfox-2026-12-23/` và kế hoạch thay tranh v2 | Đúng: dòng 2 của `NHAN-DIEN-PAPERFOX/BAO-CAO-GIAO-DIEN-MOI-CHO-DUET.md` dẫn tên thư mục khác thư mục trong PR, dòng 6 dẫn kế hoạch v2. Tệp của Paul để nguyên văn. D7: giữ nguyên văn và thêm ghi chú đính chính, phủ cả phần panorama §2.11 và các dòng ghi "#205 đã duyệt"; ngày 25/12 người dùng xác nhận trong chat điều phối (8058699930). Vòng 17 ghi sai là đã trả lời ngày 24/12, và dẫn 7993774362 (bản nháp erratum PLAY-1 §2.11 v5) như kế hoạch thay tranh. Ghi chú đính chính, đủ các điểm, ở mục 21: thư mục trong PR là `docs/proposals/NHAN-DIEN-PAPERFOX/`; kế hoạch thay tranh mới nhất là bản v8 (nháp, 8011886251) |
| PR208-02, 03, 05, 07 | Vòng 17 ghi sai là đã trả lời ngày 24/12. Ngày 25/12 người dùng xác nhận cả ba trong chat điều phối (8058699930), chưa phải §0. 05 ("No. N" cố định, tranh thay mang số của chỗ cũ; khung bàn nền tối giữ như hiện tại): trước đó có lời xác nhận trong chat tối 23/12 (7992814437), rồi 8010993382 đưa về chờ xác nhận lại. 07 (bốn tranh thay, bốn truyện): phòng build ghi Paul đã duyệt qua chat (7978237662, 7980100775), người dùng xác nhận là đã duyệt. 02 và 03 (tài liệu nhận diện): như D7 ở dòng trên (mục 21); các điểm đổi hợp đồng đã khoá vẫn chờ Paul (mục 5). Phần Settings của 07 không chờ ai: tới vòng 16 chưa làm; vòng 17 đã làm, mục 2 nay dẫn 8009163431 và ghi quy tắc dùng chung khóa với menu chính |

## 18. Màn hoàn thành mới, nút menu ba gạch và ảnh tranh nét (vào PR ở `4bea8e4`)

Nguồn, đều là lời trong chat ngày 24/12, chưa phải §0 (lời 10:43 có trích ở issue #2, 8049385570; lời 11:27 và 12:26 không có ghi nhận trên issue #2; ghi nhận ngày 25/12 ở cuối từng dòng):

- 10:28: bản nháp nút menu, "nút 3 gạch hoặc 3 chấm" gồm Back to Home, Keep Playing, Restart, Settings (chép ở `VINTAGE-PLAY.md` mục 17).
- 10:43: tên ở trên "bỏ đi luôn", tranh to ra, phần đọc truyện rộng ra, áp cho mọi tranh;
  tên chỉ ở phần truyện, tên ngắn "cỡ chữ bình thường", tên dài "thu nhỏ lại 10%-15%" (8050842069 mục 5).
- 11:27: "Cỡ 17 3 gạch" (menu: 8051988238; cỡ 17: 8050884949 mục 4).
- Khi xem cỡ 15: "Tên chủ đề mà nhỏ hơn chữ đọc truyện nhìn có mất cân đôi k" (chép ở `VINTAGE-PLAY.md` mục 17).
- 12:26: "Ok nhé" cho cỡ 18 (8050842069 mục 1).

Nút menu (người dùng giữ trong chat ngày 25/12, 8051988238) đổi PLAY-1 §2.20, nên Paul cần ghi lại.

**Màn chơi.** Một nút menu ba gạch bên trái thanh trên, 48×48, thay cho nút lùi và nút Restart. Menu mở ngay dưới
nút: Back to Home, Keep Playing, Restart, Settings. Restart hỏi "Start this puzzle again?" với Restart và Keep Playing
(từ 24/12 tối đổi thành Keep Playing rồi Restart, mục 19).
Settings mở phần cài đặt như trước (Sound, Theme, Keep screen on, Done). Tên tranh vẫn nhỏ nhất 17 px; dòng "No. N ·
chủ đề · số mảnh" luôn nằm trên khung bàn, kể cả với tên dài nhất, ở cả bốn cỡ máy (40 trên 40 lượt `t14_floor.js`).

**Màn hoàn thành, mọi tranh.**

- Không còn khối tên ở trên và không còn nút nào ở trên. Lối ra là các nút trong khung truyện (Next painting, Back to
  themes, Play again, Skip). Số "No. N" vẫn ở dòng trên tên trong khung truyện.
- Cả bản in, đúng tỉ lệ, lên sát đỉnh khung game (ở `4bea8e4` cách mép khung 18 px: vùng an toàn 10 cộng 8, `app.js` dòng 530 của commit đó; từ vòng 18 cách 10, `app.js` dòng 703) và dùng hết bề rộng khi đủ cao; tranh dọc thì theo chiều
  cao. Khung truyện lấy phần còn lại và không bao giờ thấp hơn ở `45a3165` (52% khung game, ít nhất 300) trên điện thoại
  và máy tính bảng nhỏ; máy tính bảng lớn cầm dọc dùng 40% (mục 19, luật máy lớn ở mục 20). Từ vòng 23, máy gập và máy
  tính bảng cầm dọc: tranh cao bằng khung giấy lúc chơi, khung truyện là phần còn lại, ít nhất 300; khi tranh còn chỗ to thêm, khung truyện không giữ quá 52% chiều cao (40% ở máy tính bảng lớn cầm dọc), phần dư trả cho tranh; tranh đã hết bề ngang thì khung truyện cao hơn mức đó (mục 27).
- Tên chỉ ở đầu khung truyện, cùng luật với PR #205: cỡ thường 21 px, thu từng điểm tới 18 px cho tới khi vừa hai
  dòng; tên cần quá hai dòng ngay ở 18 px giữ 18 px và xuống dòng. Luôn đủ, không "…", luôn to hơn chữ truyện (17 px),
  không đi dưới sàn 17 của 8009455554 mục 3. Vòng 18 sửa luật này cho đúng PR #205: dưới 18 chỉ khi một chữ rộng hơn dòng, không dưới cỡ chữ truyện
  (mục 21).
- Huy hiệu 16/16 (64 px) cách đường viền trong của khung truyện đều 10 px ở trên và bên phải (trước, tính từ `app.js` ở `45a3165`: 0 ở trên, 6 bên
  phải). Lúc đếm, huy hiệu phồng tới 1,06 lần nên khoảng hở nhỏ nhất là khoảng 8 px, vẫn không chạm đường viền.

Cả 125 tên (`tools/t15_names.js`; không tên nào lệch luật, không tên nào bị cắt):

| Khung game | 21 px | 19 đến 20 px | 18 px | Trong số 18 px, quá hai dòng |
|---|---|---|---|---|
| 384×783 (440×821), 384×729 (A23), 384×894 (430×932) | 90 | 8 | 27 | 25 |
| 375×629 (375×667) | 86 | 9 | 30 | 26 |
| 360×702 (360×740) | 81 | 11 | 33 | 31 |

So với `45a3165` (cỡ theo độ dài: trên 40 ký tự 18 px, trên 80 ký tự 17 px), tên dài không nhỏ hơn trước: ba tên dài
nhất từ 17 lên 18, các tên khác giữ 18 hoặc lên 19 đến 21 khi vừa hai dòng.

Bề rộng bản in, trước (`45a3165`, tính từ `geom()` và `fullRects()` của commit đó, chưa chạy) và sau (`tools/t15_done.js`):

| Cửa sổ | Gần vuông, Africa (1,16) | Ngang, tờ sóng (1,46) | Dọc, Zodiac (0,77) |
|---|---|---|---|
| 440×821 | 282 thành 354 | 281 thành 355 | 218 thành 257 |
| 440×767 (A23) | 256 thành 354 | 255 thành 354 | 198 thành 237 |
| 375×667 | 207 thành 301 | 205 thành 339 | 160 thành 198 |
| 360×740 | 243 thành 330 | 241 thành 329 | 188 thành 227 |

Không bức nào trong mười bức là vuông hẳn; Africa gần vuông nhất.

**Ảnh tranh nét.** Trước vòng này, trang nháp chỉ có bản lớn (1100 px cạnh dài) của 19 tranh; 106 tranh khác ở màn xem
tranh phóng ảnh tường cao 264 lên. Trang nháp riêng nay có bản lớn của cả 125
tranh, cắt từ `content/packs/<chủ đề>/1/<id>/play.webp` của game như `prep2.py` (`tools/prep_large.py`); ở cả năm cỡ
máy, bản lớn nét ít nhất 1,13 lần mức cần ở 3x (tính từ khung màn xem tranh trong `app.js` ở `4bea8e4`, chưa chạy). PR không thêm 106 ảnh này để repo công khai không nặng
thêm khoảng 15 MB; bản sao ở `prototype/` giữ 19 bản lớn và các tranh khác dùng ảnh tường. Bản lớn chỉ tải khi màn xem tranh cần: bấm
vào ô tranh là bắt đầu tải, và khung tranh chỉ mở khi bản lớn đã sẵn (ảnh đang bay đợi tại chỗ, nhiều nhất 1,5 giây),
nên chuyến bay không dừng ở ảnh mờ. Ảnh màn
chính cắt theo khung đã chọn từ `play.webp` của game (cạnh dài 1600); muốn nét hơn
cần ảnh gốc lớn hơn ảnh game đang có cho mười tranh màn chính (a1p5, a1p13, landmarks_1_02, landmarks_1_19,
landscapes_1_19, landscapes_1_21, maps_1_16, maps_1_21, space_1_12, space_1_23; danh sách từ 29/12, mục 6); việc này chờ Paul và phòng dựng quyết. Màn hoàn thành dùng bản lớn: nét đủ ở 440×821; ở 430×932 tranh dọc cần 1149 px,
bản lớn có 1100 (tính từ `geom()` và `fullRects()` ở `4bea8e4`, chưa chạy).

**Đầu khung truyện cuộn theo truyện.** Theo lời trong chat lúc 13:32 ngày 24/12 ("cuộn lên hết luôn cả ngang dọc",
"Cả tên ngắn tên dài luôn cho gọn"; xác nhận trong chat 25/12: 8050884949 mục 1), dòng No., tên, tác giả và huy hiệu 16/16 là phần đầu của chữ cuộn. Phần cuộn nằm
ngay trong đường viền trong của khung (cách mép 6), nên chữ, tên và huy hiệu bị cắt ở đường viền đó; các khoảng đệm
giữ mọi chữ đúng chỗ cũ. Huy hiệu bay từ màn chơi trên lớp riêng; lúc bay và đếm nó đi theo độ cuộn và bị cắt ở cùng
đường viền, rồi khi đếm xong được vẽ vào chính đầu khung, nên từ đó cuộn liền với chữ như một phần của trang.
`t19_scroll.js` đo ở năm cỡ máy (440×821, A23, 375×667, 360×740, 430×932), năm tranh có tên từ 6 đến 139 ký tự và tên
dài nhất, sáng và tối:

- Lúc mở: đầu khung đủ ở trên, huy hiệu cách đường viền trong 10 và 10.
- Đang cuộn: tên, tác giả và huy hiệu lên đúng bằng độ cuộn, bị cắt ở đường viền trong, không lần nào đè lên tranh
  hay lên chữ.
- Skip: Time played và ba nút hiện đủ ngay. Kéo ngược về đầu: như lúc mở.
- Cuộn trong lúc huy hiệu đang bay (cuộn 40 rồi 90 trong nửa giây đầu): huy hiệu vẫn về đúng chỗ, bị cắt ở đường viền
  khi đã cuộn qua; kéo về đầu thì lại cách 10 và 10.

Đầu khung cao 84 với tên một dòng, 180 với tên dài nhất. Chỗ đọc khi cuộn nay là cả khung trừ 12 (440×821 479, A23 425,
375×667 331, 360×740 414, 430×932 590; đầu khung và chỗ đọc theo `t19_scroll.js`); lúc mở, chữ truyện vẫn bắt đầu ngay dưới đầu khung như trước. Truyện vừa khung
(cả đầu khung) không còn đoạn cuộn thừa 60 để làm hiện nút, vì đoạn đó chỉ đẩy tên lên vô ích: phần cuối (Time played
và ba nút) tự hiện ngay dưới truyện khi khung truyện đã yên, không cuộn gì; nếu nút nằm dưới mép khung thì mũi tên nhắc
cuộn vẫn hiện. Truyện dài hơn khung giữ đoạn cuối ít nhất 60 như trước, và Skip như trước. Trong mười tranh của bản nháp,
chỉ ở 430×932 mới có truyện vừa khung (9 trong 10); ở bốn cỡ còn lại, truyện nào cũng dài hơn khung (`t19_short.js`).
Cỡ tranh và khung truyện không đổi.

**Màn khởi động.** Đã thử trên WebKit máy tính, bản trước và sau khi sửa (`tools/boot/`):

| Tình huống | Trước | Sau |
|---|---|---|
| Ảnh bìa màn chính 404 | lỗi "broken", màn chính dừng giữa chừng, bảng tên và nút menu chồng nhau ở góc | ảnh vuông của tranh thay vào, màn chính đủ |
| Khung hẹp 300 lúc mở, rồi rộng ra không có sự kiện đổi cỡ | xếp theo khung hẹp mãi | tự đo lại và xếp lại |
| Khung hẹp hoặc bằng 0, rồi rộng ra có sự kiện đổi cỡ | tự xếp lại (cỡ 0: trình duyệt treo) | màn chờ rồi màn chính đủ |
| Khung ẩn lúc mở rồi hiện | trình duyệt treo | màn chính đủ, màn mở đầu chạy |
| Phông và ảnh bìa đến chậm 7 giây | chờ | màn chờ tới 5 giây, dựng màn chính, ảnh đến thì vẽ lại |

Lúc mở bình thường (440×821 và A23, sáng và tối; ảnh theo giờ bằng `tools/boot/shot2.py`): màn chờ tới khoảng 1 giây, rồi phòng tối, đèn rọi, mảnh lật như
trước; màn chính đủ khoảng 6 giây. Chưa thử trong app
Claude Duet trên iPhone thật sau khi sửa.

**Chữ PaperFox kiểu 3 và dòng Jigsaw Puzzles.** Berkshire Swash cỡ 32 rộng hơn 76% bề rộng bảng, nên cỡ lùi cho mỗi bên
hở ít nhất 12% bảng. Dòng nhỏ bằng khoảng một phần ba, không dưới 8,5 px. Số đo của trang (`t21_mark.js`), rồi đo lại
trên ảnh chụp 3 lần (`inkcheck.py`, hai bên lệch nhau dưới 1 px ở mọi cỡ):

| Khung game | Bảng | PaperFox, hở mỗi bên | Jigsaw Puzzles, hở mỗi bên | Hở trên và dưới cặp chữ |
|---|---|---|---|---|
| 384×783 (440×821) | 146×73 | 26,0 px, 17,6 (12%) | 9,4 px, 25,0 | 18,6 |
| 384×729 (A23) | 146×73 | 26,0 px, 17,6 (12%) | 9,4 px, 25,0 | 18,6 |
| 375×629 | 142×71 | 25,4 px, 17,3 (12%) | 9,1 px, 24,4 | 17,7 |
| 360×702 | 138×69 | 24,4 px, 17,2 (13%) | 8,8 px, 24,3 | 17,7 |

Dòng nhỏ 9,4 px: ảnh phóng to đọc rõ, nhưng chưa xem trên máy thật.

**Màn chính theo gói đã mua** (`t24_turns.js`, mở ở Jalais Hill, chưa mua):

| Bước | Bức đang hiện | Danh sách đổi | Nút |
|---|---|---|---|
| Mở, chưa mua | Jalais Hill | 2 bức free | Continue, không ổ khoá |
| Swap painting hai lần | Saint Mark, rồi Jalais Hill | 2 bức free | Continue |
| Bật Bought ở màn chính | Great Wave (bức đầu của 10; chạy lại ngày 29/12 với danh sách mới, lượt `turns` của `run7.sh`: Indian Summer) | 10 bức | Continue |
| Tắt Bought ở màn chính | Saint Mark | 2 bức free | Continue |
| Bật Bought, Saint Mark ở lại (có trong 10) rồi Swap | bức kế trong 10 | 10 bức | Continue |
| Tắt Bought ở phòng tranh, về màn chính | Saint Mark | 2 bức free | Continue |

Lần mở sau nhớ bức lần trước (đọc từ mã: `firstPick()`, `app.js` dòng 102–107; chưa chạy): chưa mua sau Jalais Hill thì ra Saint Mark và ngược
lại; mở có gói sau một bức free nằm trong 10 thì ra bức kế trong 10; nhớ một bức không thuộc danh sách thì ra một bức bất kỳ
của danh sách đúng.

**Hiệu ứng logo khi mở app** (`js/splash.js`, `tools/run27_intro.sh`). WebKit trên máy của bên dựng không có bộ giải mã
H.264, nên phần phát video được thử bằng một bản thay chỉ để thử (`tools/vshim.js`):
nó hiện đúng các khung hình của tệp đã chốt (15 hình mỗi giây) và gửi các sự kiện playing, ended, error như trình duyệt
điện thoại. Mọi luật đều chạy qua đúng mã của trang; riêng phát video thật, tiếng và độ mượt trên iPhone hay A23 thì
chưa thử.

| Tình huống | Kết quả |
|---|---|
| Lần mở đầu, máy chưa mở trang | trọn 7,9 giây, mờ 0,4 giây vào phòng tối, đèn rọi; ghi "đã xem" |
| Chạm ở giây thứ 2 của lần đầu | không bỏ qua |
| Lần mở sau | logo đứng yên 1,2 giây, mờ vào màn chính, cảnh mở chạy |
| Chạm ở lần sau | bỏ qua ngay, mờ 0,4 giây |
| Trình duyệt chặn tiếng chưa chạm | chạy không tiếng, trọn, ghi "đã xem" |
| Trình duyệt chặn tự phát hẳn | logo đứng yên 1,2 giây, không ghi |
| Video báo lỗi (như máy chủ không gửi từng đoạn tệp) | tải cả tệp một lần rồi phát từ bộ nhớ, trọn, ghi "đã xem" |
| Video vẫn lỗi khi phát từ bộ nhớ, hoặc tệp 404 | vào thẳng, không ghi |
| Trình duyệt không phát được mp4 | vào thẳng ngay, không ghi |
| Video không bắt đầu | vào thẳng sau 4 giây, không ghi |
| Video dừng ở giây thứ 3 | vào thẳng sau 3 giây nữa, không ghi |
| Logo đứng yên 404, hoặc đến chậm 6 giây | vào thẳng ngay, hoặc sau 4 giây |
| Giảm chuyển động bật, máy chưa mở trang | logo đứng yên, không ghi; tắt đi rồi mở lại thì chạy bản dài |
| Nền tối | hiệu ứng trên nền giấy, mờ vào phòng tối, đèn rọi |
| First open trong Options, đang ở phòng tranh | về màn chính dưới hiệu ứng, chạy trọn, rồi cảnh mở màn chính |
| Later open trong Options, đang ở màn hoàn thành | logo đứng yên 1,2 giây, rồi cảnh mở màn chính |
| Đổi màn hoặc bấm Swap painting lúc hiệu ứng đang chạy | hiệu ứng tắt ngay, không ghi |

Logo vừa trọn và canh giữa ở 440×821, A23 (440×767), 375×667, 360×740 và 430×932, sáng và tối; nền giấy liền với nền
của video. Không có lúc nào trang trắng hay tối chớp giữa hiệu ứng, màn chờ và cảnh mở.
Lúc mở lần đầu trang tải thêm video 1,18 MB và `js/splash.js` 7 KB, rồi logo đứng yên
135 KB khi hiệu ứng xong; các lần sau không tải video.

Chưa làm (lúc đó): màn hoàn thành và nút menu ở màn ngang thuộc PR #205, vì bản dựng thử chỉ có màn dọc (máy tính bảng
cầm ngang có từ mục 19, điện thoại cầm ngang vẫn chưa); chưa xem trên iPhone hay
A23 thật sau khi sửa. Phần dựng vào game thuộc PR #205.

## 19. Máy tính bảng (24/12/2026)

Lúc 19:12 tối 24/12, chủ dự án viết: "Em test thử giao diện màn hình tablet xem" (lời trong chat, không có ghi nhận trên issue #2). Kiểm trên bản ở máy (chưa vào PR), bằng cửa
sổ WebKit cỡ máy tính bảng (CSS px, tính cả thanh công cụ 38 của bản nháp), sáng và tối, mười hai màn mỗi cỡ (bản `tab.sh` ở máy lúc đó): hiệu ứng
logo lần đầu và lần sau, màn chờ, màn chính chưa mua và đã mua, menu màn chính, phòng tranh, xem tranh, màn chơi, menu
ba gạch, Settings trong ván, màn hoàn thành. Tổng 144 ảnh, mỗi ảnh có `tools/taudit.js` dò chữ hay nút ra ngoài khung mà
không cuộn tới được, chữ bị hộp cắt, nút đè nhau.

| Cỡ cửa sổ | Khung game | Kết quả |
|---|---|---|
| 600×960 dọc | 384×922 | không lỗi |
| 800×1280 dọc | 384×1242 | không lỗi |
| 1024×1366 dọc | 384×1328 | không lỗi |
| 960×600 ngang | 384×562 | không lỗi; thẻ Xem tranh và khung truyện phải cuộn (từ vòng 22 ô cỡ lưới và hai nút đứng ở đáy màn, không phải cuộn, mục 26) |
| 1280×800 ngang | 384×762 | không lỗi |
| 1366×1024 ngang | 384×986 | không lỗi |

Ba điểm `taudit.js` báo là theo thiết kế hoặc do lúc chụp: nút con cáo ở màn chính lấn ra phải 8 như trên điện thoại;
bảng Settings trong ván che nút Preview vì là bảng nổi; màn hoàn thành 1280×800 nền tối báo đè một lần, chụp lại thì không.
Một ảnh màn hoàn thành 1024×1366 sáng chụp lúc tranh chưa tải xong (máy đang chạy ba lượt cùng lúc), chụp lại thì có
tranh. Xoay 800×1280 sang 1280×800 rồi về, ở bảy màn (`tools/rot.sh`): xếp lại đúng cỡ, không lỗi.

Không có lỗi rõ ràng để sửa. Điểm cần chọn: khung game là một cột rộng tối đa 384 (`#stage`), nên trên máy tính bảng hai
bên là nền tối, và cầm dọc thì màn chính, màn xem tranh và màn chơi để trống nhiều. Thử cho khung rộng cả bề ngang (chỉ để
thử, `INJ` trong `shot3.py`): cầm dọc ở 600×960, 800×1280 và 1024×1366 thì tranh màn chính, bàn chơi và màn hoàn thành to
ra theo màn, phòng tranh xếp bốn đến năm tranh mỗi hàng, không lỗi; chữ màn chính và thẻ Xem tranh vẫn cỡ điện thoại. Cầm ngang 1280×800 thì màn
chính cắt tranh và đẩy tên cùng Continue ra ngoài đáy, nên cầm ngang giữ cột. Đề xuất (chưa đưa lên trang): rộng cả bề
ngang khi cầm dọc, giữ cột khi cầm ngang.

**Màn hoàn thành ở máy tính bảng lớn cầm dọc.** Lúc 19:28, câu trả lời trong chat là "Làm cả hai" (lời trong chat, chép ở `VINTAGE-PLAY.md` mục 17, 8080221430 dẫn lại; chưa phải §0), cho cả hai PR: chữ
truyện 17 lên 21 (chữ hoa đầu 55 lên 68) và khung truyện cao ít nhất 40% chiều cao thay cho 52%, theo đề xuất của PR #205.
(Vòng 17 thay luật này, mục 20: máy lớn là cửa sổ có cạnh ngắn từ 700 và cạnh dài từ 1000; chữ truyện cầm dọc theo công
thức của game, 17 lên 21 theo bề ngang; 40% chỉ ở máy lớn.)
Tên tranh trong khung truyện theo chữ truyện: 26, nhỏ dần tới 22 khi dài quá hai dòng (trên điện thoại là 21 và 18). Luật
chạy khi khung game rộng từ 600 và cao hơn rộng (`geom()` và `fitStoryTitle()` trong `js/app.js`, lớp `tab-up` trong
`css/app.css`), nên điện thoại và máy tính bảng cầm ngang không đổi, và với cột 384 lúc đó thì luật chưa hiện ra. Đo ở
800×1280 khung rộng cả bề ngang (`tools/tabdone.sh`):

| Tranh | Trước | Sau |
|---|---|---|
| `space_1_11` (dọc) | chữ 17, tên 21; tranh 430×556; khung truyện 635 | chữ 21, tên 26; tranh 541×700; khung truyện 488 |
| `landscapes_1_13` (ngang, tên 139 ký tự) | chữ 17, tên 18; tranh 772×528; khung truyện 665 | chữ 21, tên 22; tranh giữ 772×528 |
| `landmarks_1_02` (ngang) | chữ 17, tên 21; tranh 754×558 | chữ 21, tên 26; tranh 772×571 |

Lời trong chat, chưa phải §0: điểm này đổi PLAY-1 §2.20, nên vẫn chờ Paul ghi. Tên 26 và 22 lúc đầu là người dựng chọn;
lời trong chat 25/12 giữ đúng hai số đó cho PR #205 (8052005632 mục 3), và bản soát #208 áp cho #208 (8055265801 C-09; mục 21).

**Rộng hết màn khi cầm dọc.** Lúc 19:52, câu trả lời trong chat là "Rộng hết màn" (lời trong chat, không có ghi nhận trên issue #2). Cửa sổ rộng từ 600 mà khung game cao hơn
rộng (vòng 18: hướng xét theo cửa sổ, không theo khung game, mục 21) thì khung rộng hết bề ngang (`sizeFrame()` trong `js/app.js`, lớp `wide`); cầm ngang, cửa sổ gần vuông và điện thoại
vẫn là cột 384. Khi đó những gì vẽ cho điện thoại phóng theo một hệ số, khung game cao hơn khung điện thoại 384×783 bao
nhiêu lần, từ 1 tới 1,7 (biến `--tk`): 1,18 ở 600×960, 1,59 ở 800×1280, 1,70 ở 1024×1366. Phóng theo hệ số đó:

- Màn chính: dòng chủ đề, tên tranh, tác giả, thanh mảnh, nút Continue, dòng Collection Archive, viền khung gỗ, chỗ dành cho
  nhãn dưới tranh (nên tranh có thể bớt một hàng mảnh), con cáo (tới 232 lần hệ số), menu màn chính. Chữ PaperFox và dòng
  Jigsaw Puzzles theo cỡ bảng gỗ: 41 và 15 px ở 600×960, 55 và 20 ở 800×1280, 71 và 26 ở 1024×1366 (điện thoại 32 và 11),
  vẫn hở đều 12 đến 13% mỗi bên (`t21_mark.js` trong `tools/run29_tablet.sh`); ba gạch của bảng menu cũng vậy.
- Phòng tranh: thanh trên, bảng tên phòng, thanh năm phòng, dòng Level 1 Pack, dấu đã xong; mỗi hàng tranh cao tới 150 lần
  hệ số, khoảng cách 8 lần hệ số.
- Xem tranh: tranh cao tới 300 lần hệ số, thẻ nhãn rộng tới 440 lần hệ số, chữ, ô lưới và hai nút; tranh và thẻ đứng giữa
  chiều cao khi còn chỗ, nên phần tối dưới thẻ chia đều trên dưới.
- Màn chờ: chữ PaperFox và con cáo.

Màn chơi giữ công thức của PR #205: bàn chơi to ra theo bề ngang, nút Preview, Hint và huy hiệu giữ cỡ điện thoại, mảnh trong khay to theo bề ngang tới 120 (`geom()` ở `4bea8e4`; `_portrait` trong `vintage_layout.dart` ở `5bc1fc4`).
Màn hoàn thành giữ luật 21 và 40% ở trên. Một lỗi tìm thấy và đã sửa: ở 600×960 tên dài nhất trên màn chính xuống 16,8 px (`t8_long.js` trong `tools/run29_tablet.sh`),
vì cỡ bắt đầu (27 lần hệ số) không phải số tròn; nay bước xuống không bao giờ dưới 17. Hàng cuối phòng tranh trong ảnh đề
xuất có ô trắng cạnh ô "?" chỉ vì ảnh chưa vẽ xong lúc chụp (3 giây, đèn phòng còn đang bật dần); chụp ở 5 đến 6 giây thì đủ 24
tranh và ô "?", không phải lỗi bố cục.

Kiểm (khung tự rộng, không dùng `INJ`):

| Lượt | Kết quả |
|---|---|
| `tools/tab.sh`, 600×960, 800×1280, 1024×1366, sáng và tối, 12 màn mỗi cỡ (72 ảnh; bản `tab.sh` ở máy lúc đó) | không chữ hay nút ra ngoài, bị cắt hay đè; con cáo lấn phải 8 lần hệ số như điện thoại; bảng Settings che nút Preview vì là bảng nổi |
| `tools/run29_tablet.sh`, 51 lượt | 0 lỗi script; tên dài nhất đủ ở màn chính (17 đến 24 px) và màn chơi (17); tên trong khung truyện 26 hoặc 22 (nhỏ nhất 22 ở 600 và 800, 25 ở 1024); màn hoàn thành không còn tên và nút ở trên; đầu khung truyện cuộn theo truyện; chữ PaperFox hở đều |
| Xoay 800×1280 sang 1280×800 rồi về (`tools/rot.sh`), 7 màn | cầm ngang là cột 384 (trước bản ngang ở dưới), cầm dọc rộng hết màn, không lỗi (màn chơi cần thêm khoảng 2 giây trong lượt thử) |
| Chưa mua và đã mua (`tools/tab.sh`, `home0` và `home1`) | màn chính chưa mua hiện bức free, đã mua hiện bức trong 10 |
| `tools/tab.sh`, cầm ngang 960×600, 1280×800, 1366×1024 (36 màn; bản `tab.sh` ở máy lúc đó) | khung vẫn 384 (trước bản ngang ở dưới) |

**Cầm ngang: bản vẽ riêng cho mọi màn.** Lúc 21:06, sau khi được khuyên vẽ bản ngang thay vì khoá dọc, câu trả lời trong
chat là "Vẽ bản ngang" (lời trong chat, không có ghi nhận trên issue #2). Cửa sổ có cạnh ngắn từ 600 và khung game rộng hơn cao (vòng 18: hướng xét theo cửa sổ, mục 21) thì khung rộng hết màn và mỗi màn có bố cục
riêng (`sizeFrame()` và biến `LAND` trong `js/app.js`, lớp `tab-land` trong `css/app.css`). Hệ số phóng tính theo chiều
cao khung, từ 1 khi cao tới 620, nhiều nhất 1,6: 1,00 ở 960×600, 1,23 ở 1280×800, 1,59 ở 1366×1024. Điện thoại cầm ngang
(cạnh ngắn dưới 600) và máy tính bảng cầm dọc không đổi. Cỡ chữ, nút, con cáo, chữ PaperFox của bản cầm dọc dùng chung
hệ số này.

- Màn chính: tranh trong khung gỗ cao hết màn bên trái, rộng hết phần cột bên phải chừa lại (cột ít nhất 320 lần hệ số).
  Mảnh vẫn vuông, mỗi mảnh ít nhất 96 lần hệ số; trong các số hàng giữ được cỡ đó, lấy số cho tranh rộng nhất, hoà thì
  năm hoặc sáu hàng: 5×5 mảnh cạnh 108 ở 960×600, 7×6 mảnh cạnh 123 ở 1280×800, 5×6 mảnh cạnh 159 ở 1366×1024. Bảng gỗ
  PaperFox (hai ô) và bảng menu (một ô) vẫn ở hàng trên; ô trống ở hàng dưới, cạnh cột cuối, như cầm dọc. Cột phải: nhãn
  tranh ở trên (dòng chủ đề, tên, tác giả, thanh mảnh, Continue), con cáo giữ mảnh cuối dưới nhãn, to theo chỗ còn lại
  (tới 300 lần hệ số), dòng Collection Archive ở chân cột thành hai dòng. Tên dài được bốn dòng ở cỡ đầy đủ trước khi
  nhỏ dần, không bao giờ dưới 17; cột không đủ thì con cáo nhỏ lại chứ tranh không bớt hàng. Menu mở ngay dưới nút đã bấm.
  Mảnh cuối vẫn bay từ con cáo vào ô trống; đèn rọi và mảnh lật như cầm dọc.
- Phòng tranh: cột trái rộng 26% (270 đến 340 lần hệ số) có nút về nhà và nút menu, dòng Collection Archive, bảng tên
  phòng, dòng Level 1 Pack và năm phòng xếp dọc ở chân cột (phòng đang xem có vạch đồng bên trái); tường 25 tranh lấy
  phần còn lại, theo cùng cách treo, mỗi hàng cao tới 150 lần hệ số.
- Xem tranh: tranh bên trái, to theo chiều cao; thẻ nhãn bên phải rộng 40% (340 đến 470 lần hệ số), đứng giữa chiều cao,
  tự cuộn khi chữ dài; dòng phòng ở trên đứng giữa phần tranh.
- Màn chơi: đúng số của PR #205 (`_landscape` trong `vintage_layout.dart`, không tính phần lề máy; vòng 18 đối chiếu lại ở
  head `4032c41` và sửa cột tên cùng bề ngang nút, mục 21): lề 14 hai bên, 8 trên,
  10 dưới; nút menu ba gạch ở góc trên trái, tên tranh giữa cột dưới nút; bàn giữa; Preview, huy hiệu và Hint trên khay
  rộng một phần tư bề ngang (211 đến 340). Khay hai cột, cuộn lên xuống, mũi tên ở trên và dưới, không có thanh cuộn. Kiểu
  thanh treo: mỗi hàng hai mảnh treo trên một đoạn thanh đồng riêng. Tên bắt đầu 25, xuống dòng, chỉ nhỏ dần (không dưới
  17) khi có chữ quá rộng, quá ba dòng hay khối tên không vừa cột; không vừa ở 17 thì bàn nhường, nhiều nhất sáu phần
  mười. Tên dài nhất (145 ký tự) vừa cột ở 17 px ở cả ba cỡ (`tools/run30_land.sh`, `t8_long.js`). Hộp menu đứng bên
  phải nút menu, từ trên xuống, như PR #205.
- Màn hoàn thành: tranh bên trái trong ô vuông cạnh `p`, truyện bên phải cùng rộng, cách 13; ô vuông 429 ở
  960×600, 589 ở 1280×800, 632 ở 1366×1024. (Vòng 17 sửa, mục 20: PR #205 từ vòng 13 cho tranh cả phần bên trái
  truyện, từ mép vùng an toàn tới cách truyện 13, nên tranh to hơn ô vuông này.) Chữ truyện 16 trên dòng 1,5 như PR #205; tên trong khung truyện 21, dài thì
  18; huy hiệu 16/16 cách viền trong 10 và 10. Khay trượt sang phải khi xong.
- Xoay máy giữa ván giữ ván: mảnh đã đặt, lượt gợi ý còn lại, đồng hồ, và nếu đã xong thì đoạn cuối truyện và giờ chơi.
  Trước đây xoay máy trả lượt gợi ý về 3 và tính lại giờ từ đầu, và bộ đếm đọc cho máy đọc màn hình báo 0 mảnh; nay đã sửa.
- Hiệu ứng logo và màn chờ không đổi: video và logo đứng yên vẫn đặt trọn giữa nền giấy như trong game.

Kiểm:

| Lượt | Kết quả |
|---|---|
| `tools/tab.sh`, 960×600, 1280×800, 1366×1024, sáng và tối, 15 màn mỗi cỡ (90 ảnh) | không chữ hay nút ra ngoài khung, bị cắt hay đè; con cáo lấn phải 4 lần hệ số như thiết kế; một lỗi tìm thấy và đã sửa: dòng số tranh dưới tên ở màn chơi tràn cột tên vì không được xuống dòng |
| `tools/run30_land.sh`, 51 lượt | 0 lỗi script; tên dài nhất đủ ở màn chính (21, 22 và 29 px) và màn chơi (17); tên ở màn chính 27 đến 33 px; tên trong khung truyện 21 hoặc 18, không cái nào dưới 18; chữ PaperFox hở đều 12% mỗi bên (39, 44 và 57 px); ba lượt báo "dưới khung", "trên bàn" và "đè tranh" chỉ vì các phép đo đó viết cho màn dọc, nơi tên ở dưới tranh |
| Xoay giữa ván (`tools/rotgame.sh`), từ 800×1280 và từ 1280×800 | khay giữ 5 mảnh, bộ đếm 11 trên 16, gợi ý còn 2; sau Skip vẫn hiện đoạn cuối và giờ chơi |
| Hiệu ứng logo lần sau ở 1280×800 (`tools/tab.sh`, `intro2` và `hopen`) | logo đứng yên giữa nền giấy, rồi phòng tối, đèn rọi, mảnh lật đủ, nhãn hiện dần |
| `tools/run7.sh`, cả 193 lượt điện thoại, chạy lại sau khi vẽ ngang | 0 lỗi script; 175 lượt y hệt lượt trước; 18 lượt khác chỉ ở thời điểm chụp (huy hiệu đang bay hay đã đậu, gợi ý ở 0,6 giây, đường nét đang tan, khay đang đung đưa nên ô mảnh đo 97,4 đến 98,2); chạy riêng từng lượt lúc máy rảnh thì 7 trong 18 ra y hệt, 11 lượt còn lại vẫn chỉ khác số đo giữa hiệu ứng, trạng thái cuối y hệt |
| `tools/run29_tablet.sh`, 51 lượt máy tính bảng cầm dọc, chạy lại | 0 lỗi script; 44 lượt y hệt; 4 lượt tên dài ra 17 px như lần chạy lại sau khi sửa cỡ 16,8 ở vòng trước; 3 lượt cuộn truyện chỉ khác vị trí cuộn giữa chừng (bản trước khi vẽ ngang chạy cùng lúc cũng dao động 206 đến 249 như vậy) |
| Màn hoàn thành ở 960×600, chụp lại lúc máy rảnh (`tools/tab.sh`, `done0`) | chữ truyện vừa khung nên đoạn cuối tự hiện ngay dưới chữ và Skip ẩn, như luật trên điện thoại; giờ chơi và ba nút nằm dưới, người chơi kéo xuống một chút (có mũi tên báo còn tiếp); ở 1280×800 và 1366×1024 đoạn cuối hiện trọn trong khung |

Còn chờ: tranh vẽ mới cho màn chính, phòng tranh và xem tranh khi cầm ngang là lời trong chat, chưa phải §0; LAND-1 có
màn ngang cho máy tính bảng nên Paul cần ghi lại các bố cục này.

**Cầm ngang: chữ truyện 21 ở máy tính bảng lớn, và bốn chỗ sửa.** Lúc 22:40 câu trả lời trong chat là "21 cho tablet lớn" (lời trong chat, không có ghi nhận trên issue #2)
(ảnh so sánh `vong16-ngang-de-xuat-chu-truyen.png`, ngoài PR). Ngưỡng lúc đó: cạnh ngắn của màn từ 600 và chiều
cao vùng an toàn từ 600 (lớp `big-land`, biến `BIGL` trong `sizeFrame()`); vòng 17 thay bằng một luật cho cả hai PR (mục 20). Khung game của trang nháp đứng cho vùng an toàn
khi không có thanh hệ thống: 1280×800 có khung 1280×762, 960×600 có khung 960×562. Vì vậy 960×600 là máy nhỏ ở cả hai bên
(trong game, máy này có thanh trên 24 và dưới 48, vùng an toàn 528). Khi lớn: chữ truyện 21 trên dòng 1,5 như game, chữ
đầu đoạn 68, tên trong khung truyện 26, tên dài bước xuống tới 22 như khi cầm dọc. Khung truyện cao hết vùng an toàn theo cùng luật của game: cách trên max(8, thanh trên),
cách dưới max(10, thanh dưới). Game cho 590×782 ở 1280×800 không thanh và 590×728 với thanh 24 và 48; trang nháp không có
thanh nên khung truyện là khung game trừ 18: 590×744 ở 1280×800, 633×968 ở 1366×1024. Bề rộng và chỗ tranh (cách trái 60,
ô vuông p = min(cao, (rộng − 73) / 2), cách truyện 13) không đổi, nên tranh vẫn to như trước. `tools/t32_fit.js` đặt từng
truyện vào khung: ở 1366×1024 cả 11 truyện có trong bản nháp (508 đến 610 chữ) không phải cuộn; ở 1280×800 mười truyện
không phải cuộn, còn Under the Wave và cặp tên dài nhất (145 chữ) với truyện dài nhất thừa 3 px, giờ chơi và ba nút vẫn
hiện trọn. Khung thấp hơn 600 giữ đúng PR #205: chữ 16 trên 1,5, khung truyện cao bằng ô tranh (ở 960×600 phải cuộn 141
đến 265 px). Điện thoại và máy tính bảng cầm dọc không đổi.

Khác với game, để Paul quyết: trang nháp có chữ đầu đoạn to (drop cap: 55 ở điện thoại, 68 ở máy tính bảng lớn dọc và
ngang); game ở PR #205 không có. Nếu Paul không nhận, bỏ các dòng `.s-text::first-letter` trong `css/app.css` là bằng game.

Bốn chỗ tìm thêm trong ảnh, đã xem và sửa:

- Phòng tranh cầm ngang: số phòng lớn (III, IV, có lúc II) đè lên tên phòng và dòng số tranh đã xong, vì số là một mục
  flex co lại dưới chữ của nó. Nay số có cột cố định bằng số rộng nhất (III, 1,36 lần cỡ chữ), cỡ 48 lần hệ số thay 56,
  cách chữ 12 lần hệ số; tên phòng bước xuống từng px khi một chữ không vừa cột, không dưới 22 lần hệ số (`fitSign()`).
  Phép đo mới `tools/t31_sign.js` đo khoảng hở giữa nét chữ của số và của tên cho cả năm phòng: 0 lỗi ở 11 cỡ (điện thoại
  440×821, 440×767, 375×667, 360×740, 430×932, máy tính bảng dọc 600×960, 800×1280, 1024×1366, ngang 960×600,
  1280×800, 1366×1024), sáng và tối. Điện thoại và máy tính bảng dọc vốn không bị.
- Menu màn chính ở nền tối: là lỗi của trang, không phải cách chụp, ở mọi cỡ: bảng vẫn trắng và dòng Settings luôn ghi
  "Theme: Light". Nay bảng tối như hộp Restart (nền paper-hi, chữ ink, đường kẻ cùng màu) và dòng ghi đúng giao diện
  đang dùng.
- Phòng tranh tối có ô trống: ảnh chưa tải xong lúc chụp. `tools/taudit.js` nay tính ảnh trên màn chưa tải là lỗi
  ("unloaded") và cả chữ tràn khỏi hộp của nó theo chiều ngang ("spill", lỗi số phòng ở trên lẽ ra đã bị bắt), ảnh phòng
  tranh chụp ở 6,5 giây.
- Vệt tối ở mép phải bức Saint Mark's: có sẵn trong ảnh của game (`content/packs/landmarks/1/landmarks_1_02/play.webp`,
  30 cột cuối là khối đá tối của toà nhà ở mép tranh), không do cắt hay khung; giữ nguyên.

Ảnh mới (`tools/tab.sh`, 17 màn mỗi cỡ, thêm tên dài nhất ở màn chơi và màn hoàn thành): 102 ảnh ở 960×600, 1280×800 và
1366×1024, sáng và tối, chụp khi máy rảnh. `tools/taudit.js` nay coi là chụp sớm khi còn mảnh đang bay, ảnh còn mờ dưới
0,85 (bóng lá của màn chính 0,9 là thiết kế), khung truyện dưới 0,99, màn còn đang chuyển sang màn sau, hay màn hoàn thành
chưa xong; `tab.sh` khi đó chụp lại tối đa hai lần, mỗi lần muộn 2,5 giây, và báo nếu vẫn sớm. Ảnh mở app lần đầu giữ
video ở 7,6 giây (`tools/vshim.js`, cờ `__HOLD`), lúc chữ PaperFoxtail đã hiện (chữ vào từ 6,6 giây). Bộ cuối: không ảnh
nào còn sớm, không chữ hay nút ra ngoài khung trừ con cáo lấn phải như thiết kế, không ảnh trống, không chữ tràn. Ở khay
của màn chơi, phép đo báo vài mảnh nằm dưới dải phím cuộn "More pieces" khi khay đầy: đó là mảnh còn cuộn tiếp dưới dải,
như PR #205.

Mảnh lệch chỗ trong ảnh màn chơi lần trước là ảnh chụp lúc mảnh còn bay (đồng hồ của trang chậm lại khi máy bận). Khi tìm,
có thêm một lỗi thật, ở mọi cỡ: xoay máy lúc một mảnh đang bay thì `relayout()` bỏ mảnh bay mà không trả bộ đếm `P.busy`,
lần đáp muộn đẩy bộ đếm xuống âm, và nếu đó là mảnh cuối thì ván dừng ở 16/16, không sang màn hoàn thành. Nay `relayout()`
dừng hiệu ứng và cho mảnh đáp ngay, mỗi mảnh chỉ đáp một lần (`place()`, `land()`). `tools/midmove.sh` (mở menu 80 ms sau
khi chạm, xoay giữa lúc mảnh bay, xoay lúc mảnh cuối bay) qua ở 1280×800 sáng và tối; xoay 1280↔800, 800↔1280 và 440↔821
mỗi chiều hai lần đều sang màn hoàn thành. Bản Flutter ở PR #205 là code khác, nên thử cùng cách: xoay máy lúc mảnh cuối
đang bay.

Chữ "Menu" đầu bảng menu màn chính nay phóng theo hệ số trên máy tính bảng dọc và ngang (22 lần hệ số); điện thoại giữ
nguyên.

Kiểm lại trên bản cuối: `tools/run30_land.sh` 51 lượt, 0 lỗi script. Chỗ khác lần trước là khung truyện cao hết vùng an
toàn và tên 26 hoặc 22; ba lượt khác vì máy bận thì chạy riêng lại y như cũ. `tools/t15_names.js` nay biết luật 26 xuống
22 của máy lớn: 125 tên, 0 tên sai luật (22 đến 26 ở máy lớn, 18 đến 21 ở 960×600 và điện thoại 440×821); nhật ký trong gói
vòng 16 chỉ có cho 960×600, nhật ký ở 1280×800 và 1366×1024 là kịch bản cũ (vòng 17 chạy lại đủ, mục
20). `tools/run7.sh` chạy lại đủ 193 lượt điện thoại vì màu menu màn chính đổi ở mọi cỡ: lượt đầu 122 lượt y như vòng trước,
71 lượt khác; chạy riêng 71 lượt đó thì 60 khớp, 11 chỉ khác số đo đọc giữa hiệu ứng. "0 lỗi script" ở đây chỉ nghĩa là
không có dòng báo lỗi; lượt không in kết quả lúc đó chưa tính là hỏng (từ vòng 17 thì tính).

**Hộp menu màn chơi: chạm hai lần không mất ván (24/12).** Bản soát PR #205 (mục A.1, A.2, A.4, dẫn ở đầu `tools/t33_box.js`) tìm thấy trong hộp menu của bản dựng đợt 13 ở máy (chú thích ở `vintage_play_screen.dart` dòng 2466–2470 ở `b7452cf`, nơi đã sửa): bấm Restart xong thì nút xác nhận "Restart" nằm đúng chỗ "Keep Playing" vừa
nằm, nên chạm vào chỗ cũ là mất ván. Trang nháp có cùng lỗi: ở 440×821 và 1280×800 nút "Restart" của câu hỏi che 100%
chỗ cũ của "Keep Playing" (`tools/t33_box.js`). Sửa như PR #205, cả hai việc: câu hỏi nay là "Start this puzzle again?", "Keep Playing",
"Restart", nên "Keep Playing" nằm đúng chỗ của nó trong menu (che 100% chỗ cũ, "Restart" che 0%, `t33_box.js`); và mọi chạm trong màn
chơi bị bỏ qua trong 300 ms sau khi hộp mở, đổi danh sách hay đóng (`boxHold()` trong `playBox()` và `closeMenus()`,
một bộ nghe ở pha capture của `#play`; từ vòng 17 nghe trên cả khung game, mục 20). Chỉ đổi thứ tự thì chạm đúp Restart sẽ
trúng "Restart" của câu hỏi; bộ chặn 300 ms giữ ván. Từ vòng 18, mỗi chạm lúc đang chặn tính lại 300 ms, như PR #205 (mục 21). Settings của trang nháp chỉ có dòng chữ, không có nút bật tắt, nên chạm đúp Settings vốn không đổi được Theme; bộ chặn vẫn áp dụng.
Phép đo mới `tools/t33_box.js`: chạm Keep Playing ngay khi menu mở, chạm nhanh vào chỗ cũ của Keep Playing sau Restart,
chạm đúp Restart, chạm đúp Settings, chạm khay ngay sau khi hộp đóng, mỗi lần chạm là bấm vào phần tử dưới giữa chỗ đó:
0 lỗi ở 440×821, 440×767, 800×1280, 1280×800, 960×600 và 1366×1024, sáng và tối (cầm ngang tối cần chờ 14 giây vì đồng hồ
của trang chạy chậm trên máy thử). Trên bản trước khi sửa, 7 trong 9 phép thử trượt. `t6_restart.js`, `t9_settings.js` và
`t14_floor.js` nay chờ 360 ms giữa hai lần bấm trong hộp; chạy lại ở 440×821, 800×1280 và 1280×800, kết quả như trước trừ
thứ tự hai nút của câu hỏi; nhưng hai lượt Settings ở 1280×800 không in kết quả và Restart chỉ chạy nền sáng (vòng 17 chạy lại, mục 20). Ảnh chụp lại (ngoài PR): `vong16-hop-menu-hoi-restart.png` (cửa sổ 440×821 và
1280×800, sáng và tối) và hai tấm `vong15-man-choi-menu-*.png` (cột "bấm Restart, hỏi lại"); ảnh máy tính bảng của
`tab.sh` không có câu hỏi Restart nên giữ nguyên.

Điện thoại cầm ngang chưa được yêu cầu. Phần dùng lại được: màn chơi và màn hoàn thành đã có ở PR #205 cho điện thoại
(cột tên co về 96 rồi 62, khay 211); thẻ Xem tranh dùng được, thẻ nhãn tự cuộn; màn chính dùng được với con cáo nhỏ hơn
(khung cao khoảng 390, tranh 4 hàng); cột trái của phòng tranh cần bản gọn hơn, vì năm phòng xếp dọc cao hơn khung.


## 20. Bản soát độc lập PR #208 và vòng sửa thứ mười bảy (25/12/2026)

Bản vá vòng 16 (`pr208-tren-45a3165.patch`) được hai người soát độc lập đọc ngày 25/12 (bản soát ngoài repo, không có trên issue #2),
kết luận "sửa trước rồi mới đẩy". Những gì đổi ở vòng này:

**Màn hoàn thành (mục 1.1 đến 1.3 của bản soát).**
- Truyện chỉ tính là vừa khung khi chữ, giờ chơi và ba nút cùng vừa (`storyOpen()`: đo một lần với đoạn cuối đặt vào nhưng
  ẩn). Trước đây chỉ đo chữ, nên ở 430×932 và 960×600, 9 trên 10 tranh mất Skip trong khi ba nút còn dưới mép 125 đến 189 px (800×1280: 3 tranh, 22 đến 132 px; `t34_end.js`, bảng dưới).
  Nay chưa vừa thì Skip ở lại cho tới khi người chơi đọc tới đoạn cuối hoặc bấm Skip. Dấu "còn tiếp" và lớp mờ ở chân khung
  được tính lại sau khi đoạn cuối hiện xong (800 ms), nên không nút nào nằm dưới lớp mờ.
- Cầm ngang, tranh lấy cả phần bên trái khung truyện, từ mép vùng an toàn tới cách truyện 13, như PR #205 (vòng 13 của nó):
  chỗ cho tranh ở 960×600 là 489×544 (trước là ô vuông 429), ở 1280×800 là 649×744 (trước 589), ở
  1366×1024 là 692×968 (trước 632); tranh vừa trọn trong chỗ đó, đúng tỉ lệ. Khung truyện giữ chỗ và cỡ như trước.
- Bấm Skip: ba nút nhận chạm ngay; chỉ chạm rơi đúng chỗ Skip vừa nằm trong 300 ms là bị bỏ qua (lời chọn trong chat ngày
  23/12, 8008869064 mục 1, ghi cho PR #205, chưa phải §0). Trước đây cả ba nút không nhận chạm trong 0,8 giây.

**Luật máy tính bảng lớn, một luật cho cả hai PR.** Máy lớn là cửa sổ có cạnh ngắn từ 700 và cạnh dài từ 1000, cầm dọc hay
ngang như nhau, đo trên cửa sổ (bề ngang `document.documentElement.clientWidth`, bề cao `innerHeight`), không đo khung game của bản nháp. Ngưỡng này do bên điều phối đặt cho cả hai PR sau lần xem lại thứ hai bản dựng đợt 13 ở máy (chú thích của `largeTablet`
trong `vintage_layout.dart`, có từ `5608dd4`); lời trong chat 25/12 giữ nó (8052005632 mục 3; 8052178511 mục 2; chưa phải §0).
PR #205 dùng cùng ngưỡng (`isLargeTablet` ở `4032c41`). Thay luật cũ "cạnh ngắn từ 600 và khung cao từ 600" (ngang) và "khung rộng
từ 600 và cao hơn rộng" (dọc).

| Cửa sổ | Lớn? | Chữ truyện | Tên trong khung truyện | Khung truyện |
|---|---|---|---|---|
| 440×821 (iPhone), 375×667 | không | 17 | 21, dài thì tới 18 | ít nhất 52% |
| 600×960 dọc | không | 17 | 21, tới 18 | ít nhất 52% |
| 768×1024 dọc | có | 20 | 25, tới 21 | ít nhất 40% |
| 800×1280, 1024×1366 dọc | có | 21 | 26, tới 22 | ít nhất 40% |
| 960×600 ngang | không | 16 | 21, tới 18 | cao bằng ô tranh |
| 1024×768, 1280×800, 1366×1024 ngang | có | 21 | 26, tới 22 | cao hết vùng an toàn |

Vòng 23: cột Khung truyện của các cửa sổ cầm dọc rộng từ 600 không còn đúng (nay là phần còn lại dưới tranh, ít nhất 300), và
cầm ngang tranh ghép xong không nhỏ hơn khung giấy lúc chơi khi khung truyện còn 360 (mục 27).

Cầm dọc, vòng 17 tính chữ truyện từ `storySizeFor` của PR #205, (bề ngang khung truyện bên trong − 28) / 36, làm tròn, từ 17
tới 21, nhưng lấy sai bề ngang bên trong là bề ngang cửa sổ trừ 3, nên ra (bề ngang − 31) / 36. Trong PR #205 khung truyện
cách mép 8 mỗi bên và có viền 1,5, nên bề ngang bên trong là bề ngang cửa sổ trừ 19 và công thức của nó là (bề ngang cửa sổ
− 47) / 36, đúng bảng của 8052304288. Lỗi là ở bản nháp chép sai, không ở PR #205 (bản soát 4bea8e4, 8055265801 C-01). Vòng 18 dùng
(bề ngang cửa sổ − 47) / 36, làm tròn nửa lên (mục 21). Tên trong khung truyện theo `titleSizeFor`: 21 và 18 nhân
cỡ chữ truyện / 17 (26 và 22 khi chữ 21). Chữ đầu đoạn to cũng theo tỉ lệ đó (55 nhân cỡ / 17, làm tròn). Khung truyện cao
ít nhất 40% ở máy lớn cầm dọc, 52% ở máy nhỏ. Cầm ngang: chữ 21 trên dòng 1,5 và khung truyện cao hết vùng an toàn ở máy lớn,
chữ 16 ở máy nhỏ, như vòng 16.

**Chạm nhanh và các lỗi nhỏ (mục 1.4 đến 1.9 và ba dòng cuối mục 1).**
- Chạm đúp Back to Home: chạm thứ hai rơi vào nút Continue của màn chính và vào lại màn chơi. Bộ chặn 300 ms nay nghe trên cả
  khung game, không chỉ màn chơi.
- Điện thoại cầm ngang lúc mở trang: màn chờ (z 60) che lời nhắc xoay máy (z 40). Lời nhắc nay ở trên (z 70), và màn chờ chỉ
  thuộc màn chính: sang màn khác thì bỏ. Lời nhắc nay ghi đúng: điện thoại cầm ngang chưa dựng.
- Logo mở đầu, video lỗi: trình duyệt báo lỗi rồi từ chối `play()` bằng `NotSupportedError`; trang coi lời từ chối là hỏng và
  bỏ qua đường dự phòng tải cả tệp. Nay bỏ qua lời từ chối đó, để `onerror` quyết. Phép thử giả lập (`vshim.js`) nay cũng
  từ chối như trình duyệt, cả hai thứ tự.
- Logo mở đầu, trình duyệt cứ báo trang đang ẩn: giấy che đứng mãi. Nay quá 15 giây thì đi tiếp (không ghi là đã xem), và một
  chạm lúc trang báo ẩn cũng đi tiếp.
- Chơi lại khi huy hiệu còn đang đếm: ván mới hiện 16/16. Nay `resetPlay()` dừng hiệu ứng đếm.
- Giữ Preview khi mảnh cuối vào chỗ: bản xem trước nằm lại trên màn hoàn thành. Nay nhả là ẩn, và ván mới ẩn nó.
- Nút menu bấm được trên màn hoàn thành. Nay không mở.
- Menu màn chính ghi "Level 1 not purchased" cả khi đã mua; nay theo tuỳ chọn Bought. Dòng giới thiệu trên trang nháp nay ghi
  hai bức free, hoặc mười bức khi đã mua.

Video logo của trang nháp riêng có trả lời theo từng phần (mã 206) hay không: bên dựng không kiểm được từ máy thử, vì trang
nháp là trang riêng, chỉ mở được khi đăng nhập. Safari trên iPhone cần trả lời theo từng phần để phát video từ địa chỉ; nếu
không có, video lỗi và trang đi đường dự phòng tải cả tệp. Sửa ở trên làm đường đó chạy được, nên cả hai trường hợp đều vào
được màn chính; chỉ thử trên iPhone thật mới biết lần mở đầu đi đường nào.

**Lời trong tài liệu (mục 4 của bản soát).** Bỏ hai câu trích chưa đối chiếu được với chat, ghi lại quyết định bằng lời của
bên dựng; sửa các đoạn còn tả màn chính mười bức có ổ khoá và các câu "chỉ có màn dọc"; sửa các số kiểm của vòng 16 cho
đúng với nhật ký (mục 19); thêm mục 5H.

**Lần soát lại trước khi đẩy (25/12, `ket-qua/pr208-ket-qua-soat-vong-2.md`; bản soát ngoài repo, không có trên issue #2).** Bản soát lại đọc bản vá vòng 17 và tìm ra
lỗi thật đứng sau lượt trượt 1 trên 98: nút đổi tranh của trang nháp (`turnTo()`, chọn tranh hoặc "Swap painting") chờ ảnh
màn chính của tranh mới về rồi gọi màn chính lên, kể cả khi người xem đã sang màn khác. Ảnh về trễ hơn ảnh bàn chơi thì
màn chính đè lên màn chơi hay màn hoàn thành vừa mở. Lỗi có từ trước vòng 17; game không có công cụ này. Bên dựng dựng lại
được bằng cách cho máy chủ thử giữ ảnh màn chính 4 giây (`tools/t36run.sh`): trang trước khi sửa trượt 6 trên 8 ca. Đã sửa:
- `turnTo()` không gọi màn chính lên khi con cáo đang đưa mảnh, hoặc khi người xem đã sang màn khác trong lúc chờ ảnh; màn
  chính được dựng lại cho tranh mới ở lần sau nó hiện. Bấm Continue khi ảnh tranh mới chưa về thì vào chơi luôn, không bay
  mảnh của tranh trước.
- `loadHero()`: ảnh về khi không ở màn chính (hoặc khi con cáo đang đưa mảnh) thì đánh dấu dựng lại, không giữ bố cục của
  tranh trước.
- `go('wall')` từ màn chính không đọc số đo màn chính khi số đo đó đang trống.
- Xoay máy: hướng máy đổi thì xếp lại ngay, không chờ 120 ms (mục B1 của bản soát lại). Ở màn hoàn thành đã hiện ba nút thì
  không cộng thêm chỗ 46 px cho Skip khi xếp lại (B2).
- Phép thử chờ trang thay vì chờ giờ cố định, vì trên máy thử một lần bay 340 ms có lúc kéo tới 3 giây và hiệu ứng mở màn
  hoàn thành có lúc đứng ở 0 ms nhiều giây: `t34_end.js` chờ màn hoàn thành mở xong (khung truyện sẵn, phần cuối đã hiện nếu
  truyện vừa khung), quá 12 giây thì tính trượt; `t15_done.js` chờ màn hoàn thành mở xong rồi mới đo, tối đa 12 giây; cả hai
  ghi thời gian chờ. `t8_long.js` chờ màn chơi tới 8 giây và in màn đang đứng cùng chữ thật trên nút, không còn câu ghi cứng
  "not bought"; cầm ngang thì đo cột tên bên trái bàn. `midmove.sh` thêm ca `menuwait` (mở menu giữa lúc mảnh bay rồi đặt
  nốt, mỗi bước chờ trang). `t7_wait.js` mới đo lại Hint và Skip theo cách đó. `t36_late.js` mới cho ca ảnh về trễ.
- Mục 17: sửa hai dòng còn ghi chờ trả lời D1, D6, D7 (vòng 17 ghi là đã trả lời trong chat ngày 24/12; điều đó sai, vòng 18
  sửa lại ở mục 17 và 21); mục 2 thêm quy tắc Settings trong ván theo 8009163431.

**Kiểm trên bản cuối.** Lượt nào không in kết quả tính là hỏng. Nhật ký đủ trong gói `vong-17b` (lần chạy sau lần soát lại); gói `vong-17` giữ nhật ký lần chạy đầu. Hai gói đó, cùng bản soát
lại `ket-qua/pr208-ket-qua-soat-vong-2.md` và báo cáo của hai người soát độc lập, nằm ngoài repo, trong thư mục làm việc của
bên dựng; PR không kèm chúng.

| Lượt | Kết quả |
|---|---|
| Phép thử của bản soát (`t34_d1`, `t34_end`) | d1: 4 cỡ × 2 nền, 0 lỗi (trên bản chưa sửa: 1.5, 1.6, S1 và S4 trượt). end: 9 cỡ × 5 lượt (mỗi lượt 2 tranh, `t34run.sh` dòng 10–11) × 2 nền = 90 lượt, 90 đạt (trên bản chưa sửa: 430×932 và 960×600 trượt 9 trên 10, 800×1280 trượt 3). Lượt trượt ở lần chạy đầu (1280×800 nền tối, `landmarks_1_11`) là lỗi thật của nút đổi tranh trên trang nháp: ảnh màn chính về trễ thì màn chính đè lên màn đang mở. Đã sửa ở `turnTo` (đoạn trên). Phép thử nay chờ màn mở xong rồi mới đo: màn hoàn thành mở sau 102 đến 1272 ms, sau Skip phần cuối vào khung sau tới 1448 ms. Ở lần chạy đầu, 6 trong 89 lượt đạt đã đo khi màn chưa mở xong. |
| Ảnh màn chính về trễ (`t36_late`, mới) | 440×821 và 1280×800, 4 ca mỗi cỡ (chọn Play, chọn Finished, bấm Continue, đứng yên), máy chủ thử giữ ảnh màn chính 4 giây. Trang đầu vòng 17: 6 trên 8 ca bị kéo về màn chính. Bản cuối: 8 trên 8 đạt, và màn chính được dựng lại cho tranh mới khi quay về. |
| Hộp menu, Restart, Settings, bộ chặn chạm (`t6`, `t9`, `t33`) | 6 cỡ × 2 nền, 0 lỗi hộp. Ba lượt ở 800×1280 (hộp nền sáng và tối, Settings nền tối) lần đầu không in kết quả: trang khởi động chậm, phép thử bắt đầu ở giây thứ 5 trong khung 6 và 4,4 giây; chạy lại với khung 13 và 11 giây: in đủ, 0 lỗi. |
| Bàn nhường chỗ (`t14`) | 3 cỡ: tên nguyên vẹn; bàn nhường 7,3% ở 440×821, 0% ở máy tính bảng. |
| Tên tranh (`t15_names`) | 11 cỡ, 125 tên, 0 tên lệch luật mới (cỡ tính từ cửa sổ). |
| Biển tên phòng (`t31_sign`) | 22 lượt, 0 lỗi. |
| Truyện vừa khung khi cầm ngang (`t32`) | 5 cỡ: 1180×820, 1280×800, 1366×1024 hầu hết truyện không phải cuộn; 1024×768 cuộn 24 đến 184 px; 960×600 cuộn 141 đến 265 px; số cuộn y hệt lần chạy đầu. Lần nhìn đầu ở 960×600 có lúc thấy khung truyện thấp 40 px và tranh còn ô vuông (hiệu ứng mở đứng ở 0 ms), ở cả bản cuối (3 trên 3 lần chạy lại) và trang đầu vòng 17 (2 trên 3); số cuộn không đổi. |
| Mảnh đang bay khi mở menu hay xoay máy (`midmove`), chơi dở rồi xoay (`rotgame`) | 3 cỡ × 2 nền: đều xong ván, giữ ván khi xoay. Lần đầu một lượt dừng ở 15/16 (mở menu giữa lúc mảnh bay, rồi đặt nốt theo giờ cố định, 1280×800 nền tối): trên máy thử một lần bay 340 ms có lúc kéo tới 3 giây và các bước theo giờ dồn lại, nên lần bấm đóng menu rơi vào 300 ms chặn sau khi menu mở (chặn có chủ ý, mục 1.5), rồi các chạm sau rơi vào 300 ms chặn sau khi menu đóng. Chạy riêng ca đó 3 lần mỗi bản: bản cuối dừng ở 14 hay 15 trên 16 cả 3 lần, trang đầu vòng 17 dừng ở 13 hay 14 trên 16 2 lần. Thêm ca `menuwait`, cùng các bước nhưng mỗi bước chờ trang: lúc thử 5 trên 5 lần xong ván (3 lần bản cuối, 2 lần trang đầu vòng 17), và ở lần chạy cuối cả `menuend` lẫn `menuwait` đều xong ván ở 6 cỡ và nền. Chạm ra ngoài menu vừa đóng hộp vừa đặt mảnh: có từ trước, bản soát để sau (mục G; bản soát ngoài repo, không có trên issue #2). |
| Logo mở đầu (`run27_intro`) | Mọi ca có ghi trạng thái đều in kết quả (ba ca mở lần sau chỉ chụp ảnh), giống lần chạy đầu: video lỗi một lần (cả hai thứ tự báo lỗi) phát được; trang cứ báo ẩn thì đi tiếp ở khoảng 15 giây, ghi "slow"; video hỏng hẳn thì ghi "failed" rồi đi tiếp. |
| Điện thoại (`run7`) | 193 trên 193 lượt in kết quả, 0 lỗi script. Một tệp thiếu: ảnh lớn của `landmarks_1_03` khi Next painting mở tranh đó; bản trong PR chỉ giữ ảnh lớn của 19 tranh và trang dùng ảnh tường thay, như đã định (ảnh chụp đúng). Bàn nhường quá 10% (lời trong chat 24/12, 9:50: "Ok cho nhỏ hơn 10% đi"; 8050842069 mục 3 ghi cho PR #205, chưa phải §0): 20,8% ở 360×740, 19,8% ở 375×667, 14,3% ở cỡ A23. So với lần chạy đầu (174 lượt có ở cả hai lần): 153 giống, 21 khác. Phần lớn chỗ khác là tên dài nay ghi thời gian vào màn chơi (1,3 đến 1,5 giây) và vài số đo thời gian. Ba dòng đo theo giờ cố định ra khác: Hint ở 0,6 giây chưa xong tranh, Skip +250 ms chưa hiện phần cuối, 360×740 một tranh chưa vào màn chơi sau 1,8 giây. Chạy lại trên trang đầu vòng 17 ra như thế: Hint 3 trên 3, Skip 2 trên 3; 360×740 chạy lại 3 lần mỗi bản: 6 trên 6 đủ số. Đo lại bằng `t7_wait`, mỗi bước chờ trang: Hint: tranh hoàn thành sau 479 đến 1116 ms (nên lần nhìn ở 0,6 giây có lúc thấy chưa xong), 2,5 giây sau không còn viền Hint. Skip: màn hoàn thành mở sau 1,3 đến 2,2 giây; sau Skip, giờ chơi và các nút vào khung sau 262 đến 265 ms ở 440×821 (lần nhìn ở +250 ms rơi đúng mép đó), ngay lập tức ở 800×1280 và 1280×800. 18 trên 18 lượt Hint và 18 trên 18 lượt Skip đạt, trên bản cuối và trang đầu vòng 17 như nhau. |
| Màn hoàn thành, chờ màn mở (`t15_done`) | Chạy lại mọi lượt màn hoàn thành của danh sách điện thoại và máy tính bảng với phép thử chờ màn mở: 86 trên 86 (56 điện thoại, 30 máy tính bảng), tên và nút trên cùng đều đã ẩn, tên trong khung truyện nguyên vẹn, 0 lỗi. 82 lượt đo ngay ở lần nhìn đầu; 4 lượt phải chờ, lâu nhất 669 ms. |
| Máy tính bảng dọc (`run29`) và ngang (`run30`) | 51 trên 51 và 51 trên 51 in kết quả, 0 lỗi script. Tên dài: 12 trên 12 vào màn chơi, sau 1,4 đến 3,3 giây. Lần chạy đầu có 26 dòng lệch: 22 do máy thử, 4 do lỗi nút đổi tranh (`tscrolllong1024x1366`, và 3 lượt tên dài mà ảnh cho thấy màn chính đã quay lại, ở 1024×1366 sáng và tối và 1366×1024 tối; 4 lượt tên dài còn lại, ở 600×960 và 1280×800, ảnh cho thấy ô chọn màn của trang nháp đã ghi Play mà màn chính còn hiện, tức máy thử chuyển màn chậm); lần này 12, đếm theo ba dấu hiệu (tên và nút trên cùng còn hiện, phần cuối chưa vào khung sau Skip, huy hiệu chưa vào chỗ ở đầu khung), cùng ba loại máy thử: (1) 8 lượt màn hoàn thành còn tên và nút trên cùng: khung truyện thấp đúng 40 px, tức hiệu ứng mở đứng ở 0 ms; chạy riêng lại 8 lượt đó thì ảnh cả 8 đúng, và phép thử chờ màn mở ở dòng trên đạt cả 30 lượt máy tính bảng. (2) 2 lượt sau Skip phần cuối chưa vào khung lúc đo (`tscroll600x960-1`, `tscroll1024x1366-5`); phép thử chờ trang `t34_end` đạt 90 trên 90, phần cuối vào khung sau tới 1448 ms. (3) 2 lượt huy hiệu chưa vào chỗ (`tscroll1366x1024-1`, `-5`): đo khi khung hình đang đứng. Không còn dòng tên dài chưa vào màn chơi, và không còn dòng màn chính đè màn hoàn thành (`tscrolllong1024x1366`). |
| Xoay máy (`rot.sh`) | Bản cuối xếp lại ngay khi hướng máy đổi (B1). Trên máy thử, đo 1,6 giây sau khi xoay, bố cục cũ vẫn còn ở 6 trên 28 lần đo của bản cuối và 5 trên 28 của trang đầu vòng 17 (màn chính, màn chơi, hộp menu đang mở), vì máy thử báo đổi cỡ muộn. Màn hoàn thành xoay rồi quay lại cầm ngang: lúc 1,6 giây còn đang dựng lại ở bản cuối 4 trên 6 lần, ở trang đầu vòng 17 1 trên 6; cầm dọc thì 0 trên 4 ở cả hai. Nhìn lại ở 3 và 5 giây (2 lần mỗi bản): cả hai đã xong, ảnh đúng. Nút con cáo lệch mép phải 5 đến 13 px ở mọi lần đo màn chính, cả hai bản: đó là góc trống của ảnh nghiêng (bản soát để sau, mục G; bản soát ngoài repo, không có trên issue #2). |
| Đo 11 cửa sổ (`t15_names`) | Đúng bảng luật máy lớn ở trên: 768×1024 chữ 20, tên 25; 600×960 chữ 17; 800×1280, 820×1180, 1024×1366 chữ 21, tên 26; 1024×768, 1180×820, 1280×800, 1366×1024 máy lớn ngang, chữ 21; 960×600 chữ 16; 440×821 chữ 17. |
| Ảnh (`tools/tab.sh`) | 272 ảnh (8 cỡ × 2 nền × 17 màn), từ lần chạy đầu. Bên dựng xem từng tờ ảnh. Chín ảnh màn hoàn thành ở lần đó chụp giữa lúc màn còn đang mở (`done0` ở 600×960, 960×600, 768×1024, 1024×768, 1024×1366, 1366×1024 nền tối, 800×1280 sáng và tối; `dlong` 1024×1366 nền tối): đã chụp lại muộn hơn trên bản cuối, cả chín đúng (truyện vừa khung thì hiện giờ chơi và ba nút, chưa vừa thì còn Skip). Lần soát lại chỉ đổi bố cục khi xoay máy lúc ba nút đã hiện (B2), nên các ảnh khác giữ từ lần chạy đầu. |


## 21. Bản soát `4bea8e4` của phòng Game design và vòng sửa thứ mười tám (25/12/2026)

Phòng Game design soát head `4bea8e4` (issue #2, comment 8055265801): CHỈNH, 13 điểm, cả 13 được soát đối kháng xác nhận.
Bên dựng đọc lại từng điểm trên mã và tài liệu trước khi sửa; cả 13 đều đúng. Vòng này sửa đủ 13 điểm, theo thêm quyết mới
trong chat điều phối 8055136060 (25/12, ba câu về PR #205, chưa phải §0), và đối chiếu lại mọi số bản nháp chép từ PR #205
với mã ở head của PR #205 lúc ấy (`4032c41`), không chỉ các điểm phòng nêu, vì C-01 lọt do chép sai một công thức.

### Mười ba điểm

| Điểm | Đã làm |
|---|---|
| C-01 chữ truyện cầm dọc | `sizeFrame()`: cỡ chữ truyện ở cửa sổ rộng từ 600, cầm dọc, là (bề ngang cửa sổ − 47) / 36, làm tròn nửa lên, từ 17 tới 21 (8052304288). Mốc 677, 713, 749, 785. Tên trong khung truyện 21 và 18 nhân cỡ chữ / 17, làm tròn: 22/19, 23/20, 25/21, 26/22. `t15_names.js` nay so với bảng viết sẵn (mốc và cỡ tên), không tính lại bằng công thức của trang. Mục 20 ghi đúng nguồn lỗi: bản nháp chép sai bề ngang bên trong; công thức của PR #205 đúng. |
| C-02 sàn 40% và bước bỏ dòng chủ đề | `geom()` viết lại theo `_portrait` của PR #205: bàn nhường theo cạnh, từng điểm, không nhỏ dưới 40% cạnh gốc (8050884949 mục 2); tới sàn mà tên còn thiếu chỗ thì bỏ dòng chủ đề, khe 12 thành 2 và dòng tên khít 1,0 (8052005632 mục 2). Cạnh không bao giờ âm. |
| C-03 cỡ 17 | Mọi chỗ ghi "17 sp" nay ghi 17 là cỡ nhìn thấy, khoảng 12,6 sp ở chữ máy 1,35 (8050884949 mục 4): `app.js` ba chỗ, `t14_floor.js`, `run7.sh`, tài liệu dòng 722, 1083, 1362. |
| C-04 chia đôi màn hình | Theo 8055136060 mục 3: tên phải hiện đủ ở cả hai nửa A23; chỉ miễn khi bàn nhỏ tới mức không chơi được. Đo trên trình duyệt ở bảng dưới (phép thử mới `t18_split.js`). Bàn âm đã chặn. |
| C-05 dưới 18 | `fitStoryTitle()` theo `titleSizeFor` của PR #205: từ cỡ lớn xuống cỡ nhỏ, lấy cỡ đầu tiên vừa hai dòng mà không chữ nào gãy; không có thì cỡ nhỏ trên bao nhiêu dòng cũng được nếu chữ nguyên; chữ còn rộng hơn dòng thì nhỏ dần tới khi nguyên, không bao giờ dưới cỡ chữ truyện (16 khi cầm ngang ở máy nhỏ). Chữ tách ở khoảng trắng và ở gạch dài, như PR #205 (8055136060 mục 1, 8052005632 mục 4). |
| C-06 D1, D6, D7 | Không có lời nào ngày 24/12 như vòng 17 ghi: D1 có lời trong chat tối 23/12 (7992814437), sau đó 8010993382 đưa về chờ xác nhận lại; D6 phòng build ghi đã duyệt (7978237662, 7980100775); D7 chỉ là đề xuất. Ngày 25/12 người dùng xác nhận cả ba trong chat điều phối (8058699930): D1 cả hai ("No. N" cố định, tranh thay mang số của chỗ cũ; khung bàn nền tối giữ như hiện tại); D6 bốn tranh thay và bốn truyện đã duyệt; D7 giữ nguyên văn, thêm ghi chú đính chính phủ cả panorama §2.11 và các dòng "#205 đã duyệt". Chưa phải §0. Đã ghi ở phần mở đầu, mục 5, 13, 14, 17 và F10 đến F12. Câu "đã có câu trả lời trong chat ngày 24/12" trong mô tả PR đã sửa trên GitHub. |
| C-07 tham chiếu | 7993774362 là bản nháp erratum §2.11 v5, không phải kế hoạch thay tranh; kế hoạch thay tranh mới nhất là v8 (8011886251, nháp). Bản nháp erratum §2.11 mới nhất là v7 (8009719750, soát CHỈNH ở 8010993747; mốc 8011856107 mục B1), chưa phải §0. Đã sửa ở mục 17 và ở bảng đính chính dưới (bản soát 8060605428, PR208D-04). |
| C-08 nhận diện | Tệp của Paul để nguyên văn; ghi chú đính chính ở dưới, theo D7 (8058699930). |
| C-09 tài liệu cũ | Phần mở đầu ghi luật máy tính bảng mới; dòng 221, 767–768 và 1594 ghi 26 và 22 theo 8052005632 mục 3. Mô tả PR đã thay ở 03:59Z, nay cập nhật cho head mới. |
| C-10 852×883 | Hướng xét theo cửa sổ (bề ngang `document.documentElement.clientWidth`, bề cao `innerHeight`), không trừ thanh công cụ 38 của trang nháp: 852×883 là cầm dọc (8052178511 mục 2), chữ 21, tên 26 xuống 22. |
| C-11 chú thích cũ | `app.css` ghi 700 và 1000; chú thích `geomL` và `BIGL` ghi tranh hoàn thành lấy cả phần bên trái. |
| C-12 danh mục | Mục 9 kê đủ 12 tệp công cụ (11 tệp phòng nêu và `t18_split.js`); mục 20 và mục này ghi rõ nhật ký và các bản soát nằm ngoài repo. |
| C-13 tên model | Commit của vòng này không ghi tên model. |

### Đối chiếu lại với PR #205 (head `4032c41`)

118 số bản nháp chép từ PR #205 được đối chiếu với `4032c41` (thông điệp `8ea470e`): 30 chỗ sửa, 11 chỗ để nguyên.

- **30 chỗ sửa theo PR #205.** Bố cục cầm dọc của màn chơi (khối tên và bàn, khe, sàn, bước bỏ dòng chủ đề, dòng tên 1,1,
  hộp menu cách đỉnh 50, khung truyện ít nhất 52% hay 40% làm tròn, tranh hoàn thành sát đỉnh vùng an toàn); cột tên cầm
  ngang (bắt đầu dưới nút menu 12 thay vì 68, bề ngang max(140, cột − 40) khi tên vừa ở 17 với chữ nguyên, bước bỏ dòng chủ
  đề, nút điều khiển rộng 62; tên vẫn thiếu chỗ thì PR #205 nhỏ tiếp tới 12, bản nháp dừng ở 17 nhìn thấy theo 8052005632
  mục 2 và cắt ở dòng cuối vừa, như cửa sổ được miễn: trên máy tính bảng cầm ngang chưa gặp ca nào, `t18_split.js`); tên trong khung truyện (chữ nguyên ở mọi cỡ, gạch dài là chỗ tách, dòng 1,12); thời gian:
  mảnh đặt bằng chạm bay tối đa 120 ms (33 ms và 0,3 ms mỗi px, đường cong (.16, 1, .3, 1); trước 340 ms), gợi ý sáng 1,6 giây
  (trước 1,2), mở cả bức từ 550 tới 1150 ms theo easeInOut, đường cắt mờ trong 30% đầu của lần mở (trước tan trong 0 đến
  500 ms sau mảnh cuối), khung truyện cầm ngang trượt 30 px từ phải, khay cầm ngang trượt 1,25 lần bề ngang, hai nút Back to
  themes và Play again lên 16 px theo đường settle; Time played lấy giây nguyên, không dưới 0, h:mm:ss từ một giờ; bộ chặn:
  chỗ Skip rộng thêm 8 px và mỗi chạm ở đó tính lại 300 ms, ba nút hiện bằng cách khác nhận chạm sau 800 ms, hộp menu tính lại
  300 ms mỗi chạm lúc đang chặn; huy hiệu: quầng sáng đều .38 tới r − 2, tắt ở r + 12, chữ "pieces" Fraunces nghiêng .17 đường
  kính, dòng chân −1 + .19; màu đồng #A97A0F ở cả nền tối.
- **11 chỗ thuộc dáng riêng của bản nháp, để nguyên và ghi cho Paul** (9 dòng ở bảng dưới). Bản nháp là đề xuất giao diện, nên dáng
  khung, nút và chữ ở đây là một phần đề xuất; nếu nhận, PR #205 theo bản nháp, nếu không, bản nháp theo PR #205. Câu trả
  lời trong chat, ghi ở 8065081303: 11 chỗ này để nguyên tới khi dựng #208 vào game; lời trong chat, chưa phải §0.

| Chỗ | Bản nháp | PR #205 |
|---|---|---|
| Dòng trên tên (màn chơi và khung truyện) | "No. N · chủ đề · N pieces", "No. N · 16 pieces · finished", chữ hoa 11,5 | "chủ đề · N pieces", "16 pieces · finished", 13 đậm 700. "No. N" cố định là D1, người dùng xác nhận ngày 25/12 (8058699930) |
| Nút menu ba gạch, cầm dọc | nét 26 | nét 24 dọc, 26 ngang |
| Preview, Hint, nút menu ngang | đĩa vẽ 40 trong ô chạm 48 | đĩa vẽ 48 |
| Khung truyện | viền đôi lồng vào 5, đường trong cách mép 6 | viền 1,5 ở mép |
| Huy hiệu khi nằm trong khung truyện | cách đường trong 10 (cách mép 16) | cách viền 10,5 (cách mép 12) |
| Lề chữ khung truyện | đầu khung 18 trái, 90 phải (dòng tên rộng khung − 108); chữ truyện 18 hai bên | 15,5 trái, 83,5 phải (khung − 99); 15,5 hai bên. Tên có thể xuống dòng ở chỗ khác game |
| Lớp mờ "còn tiếp" ở chân khung | cao 58 | cao 44 (nhịp gật 800 ms mỗi chiều, 4 px, như nhau) |
| Nút Skip | vuông, cao 34, chữ 14, cách phải 14, dưới 9 | viên thuốc, cao ít nhất 30, chữ 13, cách phải 11,5, dưới 2,5 |
| Đường kẻ dày 1,5 | trên Settings trong menu | menu toàn 1 px; 1,5 trên Done trong Settings |

### Theo PR #205 ở head `586b21e`

Trong lúc vòng này chạy, PR #205 có head mới `586b21e` (sửa theo bản soát 8054849581; phòng soát nó ở 8058284695: CHỈNH).
Bên dựng đọc phần đổi từ `4032c41`: ba tệp trong `lib/` (sáu tệp đổi, `git diff --stat 4032c41 586b21e`); ngoài chú thích chỉ một luật đổi bố cục, và bản nháp theo luật đó. Mọi số khác ở
trên là đối chiếu với `4032c41`. PR #205 còn đổi nữa, nên khi đối chiếu lại cần ghi head.

Ba luật bản nháp theo, như người dùng xác nhận trong chat điều phối và ghi ở issue #2, 8058922266: mục 3 (nửa dưới A23
khi chia đôi: tên hiện đủ, hai tranh Hokusai mất chữ Preview và Hint), mục 1 (mốc miễn 72) và mục 4 (cỡ 17 nhìn thấy khi
chữ máy dưới 1). Đó là lời trả lời trong chat, chưa phải §0.

- **Nhãn Preview và Hint nhường chỗ cho tên** (8058922266 mục 3). Cầm dọc, khi bàn đã ở sàn 40%, dòng chủ đề đã bỏ và tên vẫn thiếu chỗ, hai
  nhãn dưới nút Preview và Hint bỏ đi và chỗ của chúng (19) thành chỗ của tên; bàn giữ cỡ (`geom()`, như `_portrait` của
  `586b21e`). Hai nút giữ tên cho trình đọc màn hình. Ở ba cửa sổ thấp nhất của bảng dưới (440×428, 360×440,
  360×400) hai nhãn bỏ đi (`t18_split.js`). Ở hai cửa sổ đầu, bỏ nhãn là đủ chỗ cho tên dài.
  Một ca khác `586b21e`: khi cạnh bàn đã bằng 0 (màn chơi 360×362, tức cửa sổ 360×400), bản nháp vẫn chạy bước nhường chỗ
  (`geom()` coi bàn 0 là thiếu chỗ, nên vẫn gọn và bỏ nhãn), còn PR #205 ở `586b21e` bỏ qua bước này khi bàn bằng 0 (điều
  kiện `boardSide > 0`, `vintage_layout.dart:864`). Bản soát 8058284695 (PR205E-01) đề nghị bỏ điều kiện đó ở lượt đẩy kế
  tiếp của PR #205 (bản soát 8060605428, PR208D-08). PR #205 đã bỏ ở `996fe3b`, và bản nháp theo cách của nó (phần dưới).
- **Mốc miễn: bàn dưới 72** (8058922266 mục 1). Cửa sổ chỉ được miễn hiện đủ tên khi bàn chưa nhường (gốc) dưới 72. Bản nháp chỉ cắt tên khi
  không còn cách nào khác, và `t18_split.js` tính là lỗi mọi cửa sổ cắt tên với gốc từ 72 (OVER-72). Ở mọi cửa sổ đã đo,
  chỗ cắt chỉ có ở gốc dưới 72.
- **Tên giữ cỡ 17 nhìn thấy cả khi chữ máy dưới 1** (8058922266 mục 4). Trang nháp không có cỡ chữ máy (cỡ trên trang là cỡ nhìn thấy), nên
  không có gì để đổi; luật ghi ở đây cho game.

### Theo PR #205 ở head `996fe3b` (vòng 19)

Ở vòng này PR #205 ở head `996fe3b`, ba commit sau `586b21e`: `8fb6793` sửa theo bản soát 8058284695 (PR205E-01 tới 12), `fbabf61`
đưa vào `harness/contracts/` erratum PLAY-1 §2.20 (VINTAGE) và MENU-1 §3 (một nút menu ba gạch, menu bốn dòng Back to Home,
Keep Playing, Restart, Settings; Restart hỏi lại; Settings trong ván có Sound, Theme, Keep screen on; màn hoàn thành không có
menu), `996fe3b` thêm cờ `PAPERFOX_VINTAGE_PLAY` vào tài liệu phát hành và CI. Erratum ở `996fe3b` (`harness/contracts/PLAY-1.md` dòng 3) ghi rõ là còn chờ soát và chờ comment
§0 của chính Paul trên head cuối của PR chứa nó; trang nháp đã dựng menu đó từ `4bea8e4` (mục 18). Một chỗ erratum chưa theo kịp:
nó vẫn ghi hộp Restart có ba dòng "Keep playing" / "Restart" / "Settings" (theo 8008387645), trong khi câu trả lời trong
chat ngày 25/12 cho cả #205 và #208 là hai dòng "Keep Playing" và "Restart" (8065008296 Q1; PR205F-01). Trang nháp dựng hai
dòng. Ở `2558366` erratum vẫn chưa đổi (`harness/contracts/` không đổi từ `996fe3b`). Phòng build sửa ở `fc489c3`: từ head
`0757e7e` erratum ghi đúng hai dòng "Keep Playing" / "Restart" (dẫn 8064528592 câu 1), vẫn chờ soát và §0 của Paul.

Bên dựng đọc phần đổi của ba tệp màn chơi từ `586b21e`. `vintage_story_panel.dart` chỉ đổi chú thích.
`vintage_play_screen.dart` đổi cỡ nhỏ nhất của tên khi chữ máy dưới 1: luôn là 17 nhìn thấy (20 ở 0,85; PR205E-05), tức
8058922266 mục 4 ở trên; trang nháp không có cỡ chữ máy nên không đổi gì. `vintage_layout.dart` thêm ba luật cho cửa sổ thấp
nhất, và bản nháp theo cả ba (`geom()`):

- **Bước nhường chỗ chạy cả khi bàn đã bằng 0** (PR205E-01). Đến `586b21e` PR #205 bỏ qua bước này khi bàn bằng 0, bản nháp
  thì không (PR208D-08). Từ `996fe3b` cả hai cùng chạy, và cùng xét tên có vừa chỗ không trước khi gọn lại, nên chỗ khác đó
  không còn. Trang nháp trước đây coi bàn 0 là luôn thiếu chỗ; nay một tên ngắn ở cửa sổ 360×400 giữ dòng chủ đề, như game.
- **Huy hiệu cách khay 6 khi bỏ nhãn** (PR205E-11). Huy hiệu đếm (64) đứng thấp hơn hai nút, nên khi nhãn Preview và Hint đi,
  phần dành cho hàng nút là 64 − 8 + 6 = 62, không còn 8 + 48 = 56. Trước đây ở ba cửa sổ thấp nhất mép dưới huy hiệu chạm
  khay; nay cách 6 (tính từ `geom()` và `drawBadge()`: 0 ở `8ea470e`, 6 ở `6ac5949`; chưa chạy).
- **Vẫn thiếu chỗ: tên lấy chỗ bên phải, và bàn bằng 0 thì bỏ khung trống** (PR205E-01, 02). Sau khi bỏ nhãn mà tên vẫn
  thiếu chỗ, tên lấy phần 44 giữ trống bên phải (chỗ của nút Restart cũ), chỉ còn cách mép 4, nên không còn nằm giữa. Ở
  `996fe3b`, khi bàn bằng 0 và tên thiếu chỗ, khung giấy trống và hai khe quanh nó nhường chỗ cho tên và không được vẽ; khi
  tên đủ chỗ, khung trống 12×12 vẫn hiện (vòng 19 ghi thiếu điều kiện này, PR208F-05). Từ `2558366`, khung trống không được
  vẽ mỗi khi bàn bằng 0 (phần theo `2558366` ở dưới).

Căn cứ để bản nháp giữ ba luật này: câu trả lời trong chat ghi ở 8066432367 câu 1 (giữ cả ba; căn cứ kích thước màn chơi
theo #205, như mốc 8011856107 mục B9); lời trong chat, chưa phải §0. Câu đó chỉ tả luật khung trống như ở `996fe3b`, và hai
luật theo `2558366` ở dưới chưa có quyết cho #208 (bản soát 8070171911, PR208H-05). Câu trả lời trong
chat điều phối, ghi ở 8075652330 câu 5: theo #205, bỏ khung trống mỗi khi bàn bằng 0, với mọi tên;
vùng tên dừng trên hàng nút; khe 13 còn 6. Tức là cửa sổ nhỏ của #208 làm y như PR #205, gồm cả ba chỗ theo `2558366` ở dưới.
Lời trong chat, chưa phải §0.

Đo lại bằng `t18_split.js` (15 cửa sổ × 5 tên × 2 nền, tranh vuông `landscapes_1_13`): 14 cửa sổ y như bảng dưới. Chỉ 360×400
đổi: hai tên 145 và 139 ký tự nay hiện đủ, 5 dòng ở cỡ 17, nhờ thêm chỗ bên phải và chỗ của khung trống; tên 83 ký tự không
còn phải bỏ nhãn. Không cửa sổ nào trong bảng còn được miễn. Cửa sổ thấp hơn nữa vẫn có thể được miễn: 360×380, 360×360 và
320×400, với hai tên dài nhất.

Bảng 11 chỗ khác ở trên đọc lại ở `996fe3b`: không dòng nào đổi (hai tệp kia chỉ đổi chú thích và cỡ nhỏ nhất của tên).
Hai câu hỏi cho người dùng ở bản soát 8060605428 (cách vẽ tên ở cửa sổ được miễn; 11 chỗ khác) có câu trả lời ở 8065081303
(mục 5 điểm 40, và đoạn 11 chỗ ở trên).

### Theo PR #205 ở head `2558366` (vòng 20)

Ở vòng này PR #205 ở head `2558366`, một commit sau `996fe3b`: sửa theo bản soát 8063777428 (PR205F-04, 05, 06, 08, 09, 10 và lỗi
ở 360×380), với câu trả lời trong chat ghi ở 8064528592 và 8065008296. Bên dựng đọc phần đổi của `vintage_layout.dart` và
`vintage_play_screen.dart`; `harness/contracts/` không đổi. Bản nháp theo ba chỗ (`geom()`, `geomL()` và `nameNeed()` trong
`js/app.js`); căn cứ là 8075652330 câu 5 (làm y như PR #205, đoạn căn cứ ở trên):

- **Bàn bằng 0 thì không vẽ khung trống, dù tên ngắn hay dài.** Ở `996fe3b`, với tên ngắn, khung trống 12 vẫn hiện và chồng
  lên hàng huy hiệu ở 360×380 có thanh dưới 48 (bản soát 8063777428, tính từ mã). Bản nháp ở `6ac5949` vẽ khung 12×12 với tên ngắn ở 360×400, 360×380, 360×375
  và 360×360 (360×400: PR208F-05 của 8066124983; ba cửa sổ kia tính từ `geom()` ở `6ac5949`, chưa chạy); nay không còn. Ghi nhận 8066432367 câu 1 tả luật này như ở `996fe3b` ("khi bàn bằng 0 và tên thiếu chỗ"); câu
  trả lời trong chat điều phối, ghi ở 8075652330 câu 5, là làm như #205, nên bản nháp bỏ khung trống với mọi tên. Chỗ khác chữ này ghi để Paul
  biết khi ghi §0.
- **Tên không chạm hàng nút.** Vùng tên dừng ở mép trên hàng Preview, huy hiệu, Hint; ở cửa sổ thấp tới mức không đủ cho
  thanh trên, hàng nút và khay, vùng tên là phần còn lại phía trên hàng nút (PR205F-06). Ở 360×400 với tên ngắn, khối tên còn thấp xuống 3 px (từ 10 thành 13 tính từ đỉnh khung game): không vẽ khung
  trống thì phần thừa dư thêm 12, và tên được hạ xuống, tối đa 8, như PR #205 (`portraitNameDrop`, cùng phép tính ở
  `2558366`). Vòng 20 ghi thiếu chỗ này (bản soát 8070171911, PR208H-06).
- **Cầm ngang: khe quanh bàn khép từ 13 còn 6.** Khi bàn đã nhường tới sàn mà tên vẫn thiếu chỗ ở cỡ 17 ngay cả khi bỏ các
  dòng dưới tên, khe hai bên tấm nền còn 6 và cột tên chạy từ 4 dưới nút menu tới chân vùng an toàn (rộng thêm 14, cao thêm
  16); bàn không nhỏ thêm (PR205F-04). Tính từ `geomL()` ở `c880864` với một tên rất dài (chưa
  chạy): khe 6, cột rộng thêm 14, và cột, hai khe, tấm nền, khay cộng lại vẫn bằng bề ngang.

Hai chỗ PR #205 đổi mà bản nháp không theo:

- Tên cầm ngang vẫn thiếu chỗ thì nhỏ tiếp tới 14 nhìn thấy (trước là 12). Mã không xét cửa sổ được miễn (vòng 20 ghi sai là
  chỉ ở cửa sổ được miễn, PR208H-03); câu trả lời trong chat điều phối, ghi ở 8075652330 câu 1 và 2
  (PR205G-01): mức 35% không tính thanh của máy (diện tích cửa sổ trừ thanh, chia cho diện tích màn hình trừ thanh); ở cửa sổ cầm ngang trên 35%, khi bàn đã ở sàn 40% và khe đã khép, hai tên Hokusai được nhỏ tới 14 đến 16 nhìn thấy, không dưới 14, vẫn hiện đủ, bàn không nhỏ dưới 40%; cửa sổ dọc trên 35% vẫn giữ luật đủ từ 17 (lời trong chat, chưa phải §0). Bản nháp giữ 17 và dừng ở dòng nguyên cuối
  (8065081303).
- Cửa sổ chiếm một phần ba màn hình trở xuống được miễn luật "tên đủ, từ 17" (8064528592, 8065008296; mã ở `2558366`
  ghi một phần ba, erratum từ `0757e7e` ghi tối đa 35% diện tích). Bản nháp không có luật này. Vòng 20 ghi các cửa sổ như vậy
  đều rộng hơn cao; câu đó sai (bản soát 8070171911, PR208H-04). 412×313 và 428×317 rộng hơn cao, và ở đó trang nháp hiện lời
  nhắc xoay máy vì nó không dựng điện thoại cầm ngang (mục 20). Nhưng 305×412, một phần ba màn 412×915, cao hơn rộng, và ở đó
  trang nháp hiện màn chơi dọc với luật của nó. Đo bằng `t18_split.js` ở `957dd0a` (khung game 305×374, bàn gốc 21): tên ngắn và tên 60
  ký tự hiện đủ, tên 83 ký tự hiện đủ sau khi bỏ nhãn, hai tên 145 và 139 ký tự dừng ở dòng nguyên cuối ở cỡ 17, vì bàn gốc
  dưới 72 (8058922266 mục 1), không vì luật diện tích. Từ `c57fae4`, erratum ghi màn dọc trong cửa sổ được miễn vẫn không
  dưới 17 nhìn thấy và sàn 14 chỉ cho màn chơi ngang, nên ở cửa sổ dọc bản nháp và erratum cùng giữ 17.

Bảng 11 chỗ khác ở trên đọc lại ở `2558366`: không dòng nào đổi.

Sau đó PR #205 lên head `0757e7e` (sáng 26/12): năm commit, chỉ đổi erratum trong
`harness/contracts/PLAY-1.md` và `MENU-1.md` (hộp hai dòng; thêm hai luật tên ở cửa sổ nhỏ: miễn cho cửa sổ tối đa 35% diện
tích màn hình và cho bàn không tên dưới 72 dp, và sàn 14 nhìn thấy cho tên cầm ngang ở cửa sổ được miễn; cách ghi nguồn).
`lib/` và `test/` y như `2558366`, nên bản nháp không phải đổi gì thêm. Hai luật tên đó là hai chỗ bản nháp không theo, đã kê
ở trên.

Rồi PR #205 lên head `c57fae4`: một commit, chỉ đổi erratum PLAY-1 §2.20 (VINTAGE) theo bản soát 8070171643 (PR205H-01 tới
05). Erratum nay ghi: ngưỡng máy tính bảng lớn (cạnh ngắn từ 700 dp, cạnh dài từ 1000 dp) chỉ cho cầm ngang, cầm dọc tính chữ
truyện theo bề ngang màn (8052304288); nửa dưới A23 khi chia đôi dọc không được miễn, tên hiện đủ từ 17 (8058922266 mục 3);
màn dọc trong cửa sổ được miễn vẫn không dưới 17 nhìn thấy, luật miễn và sàn 14 chỉ cho màn chơi ngang; sàn 14 không áp cho
tên trong khung truyện, tên đó giữ luật riêng (21 nếu vừa hai dòng, không thì cỡ lớn nhất trong 20, 19 và 18 vừa hai dòng,
không cỡ nào vừa thì 18 với số dòng không giới hạn).
`lib/` và `test/` vẫn y như `2558366`. Bản nháp đã làm đúng các chỗ đó từ vòng 18 (mục 21: C-01, C-04 và C-10; `sizeFrame()`
và `fitStoryTitle()` trong `js/app.js`), nên không phải đổi gì. Chỗ bản nháp vẫn khác là luật diện tích và sàn 14 ở màn ngang,
đã kê ở trên.

Tiếp đó PR #205 lên head `e0a18d4`: một commit, chỉ đổi erratum PLAY-1 §2.20 (VINTAGE) theo bản soát 8071284481 (PR205J-01
tới 09). Erratum nay ghi: luật miễn áp cho cả màn dọc và màn ngang, sàn 14 chỉ cho màn ngang, và ở màn dọc trong cửa sổ được
miễn tên có thể bị cắt nhưng không hiện dưới 17; ngưỡng máy tính bảng lớn chỉ dùng cho cỡ chữ khi cầm ngang, nhưng khung truyện
cầm dọc của máy tính bảng lớn vẫn dùng ngưỡng đó để chọn 40% chiều cao (8055136060 mục 2); tên ở khung truyện của máy tính bảng
lớn đi từ 26 xuống 22, từng nấc 1, mỗi cỡ phải vừa đúng số dòng và không chữ nào bị gãy. `lib/` và `test/` vẫn y như `2558366`.
Bản nháp đã làm đúng các chỗ đó (`sizeFrame()`: chữ cầm dọc theo bề ngang và cờ `BIGU`; `geom()`: khung truyện 40% khi `BIGU`; `fitStoryTitle()`: 26
xuống 22 ở chữ 21), trừ luật diện tích, nên không phải đổi gì. (Từ vòng 24, theo đợt 21 của PR #205 (`66b9e85`, đối chiếu tới `0a0a3cc`), 40% khi `BIGU` không còn là mức cố định: khung truyện giữ mức đó khi tranh còn chỗ to thêm,
phần dư trả cho tranh, còn tranh đã hết bề ngang thì khung truyện cao hơn; mục 27.)

Rồi PR #205 lên head `1aba519`: `lib/` chỉ đổi chú thích; VLN-17 thêm 11 cửa sổ và tính mức 35% không gồm thanh của máy
(8075652330 câu 1); chú thích nay ghi tên cầm ngang được dưới 17, tới 14, cả ở phần màn lớn hơn một phần ba khi bàn đã ở sàn
40% và khe đã khép (câu 2), và mã vẫn không xét cửa sổ nào, như điểm 40 và đoạn PR208H-03 ở trên ghi; bốn cửa sổ nửa dưới
A23 nay ở bảng giữ luật (câu 4). Bản nháp không dùng mức 35% (giữ 17 và cắt theo dòng nguyên, 8065081303), nên không đổi gì.

Sau đó phòng build lên head `4c83326`: chỉ sửa erratum PLAY-1 §2.20 (VINTAGE) theo bản soát 8072395371 (PR205L-01 tới 04) và
ghi câu 1, 2, 3 của 8075652330. Erratum nay ghi: mức 35% tính không gồm thanh của máy (thanh trên 24, thanh dưới 48); luật
(3), cửa sổ cầm ngang trên 35% có bàn vừa qua 72 dp, khi bàn đã ở sàn 40% và khe đã khép, tên được 14 tới 16 nhìn thấy và
vẫn hiện đủ, cửa sổ dọc trên 35% vẫn đủ từ 17; tên trong khung truyện đi trong bậc 21, 20, 19, 18 và chỉ chọn một cỡ khi tên
vừa hai dòng mà không chữ nào bị gãy, lấy cỡ lớn nhất đạt; không cỡ nào đạt thì 18 với số dòng tuỳ ý nếu mọi chữ còn nguyên,
còn chữ gãy thì nhỏ dần, không nhỏ hơn chữ truyện; máy tính bảng cầm dọc dưới 785 theo bảng 8052304288 mục 2 (từ 677: 22 và
19; từ 713: 23 và 20; từ 749: 25 và 21), cầm dọc từ 785 và cầm ngang máy tính bảng lớn: 26 và 22. Bản nháp đã làm đúng như
vậy: `fitStoryTitle()` theo đúng thứ tự đó, và chữ truyện cầm dọc đổi cỡ ở đúng 677, 713, 749 và 785, nên không phải đổi gì.

Sau bản soát `957dd0a`, phòng build lên head `d86548f`: chỉ sửa erratum PLAY-1 §2.20 (VINTAGE) theo bản soát 8078602274
(PR205M-01 tới 07). Luật (3) nay chỉ cho hai tên Hokusai và bỏ điều kiện bàn vừa qua 72 dp; thanh được trừ đo theo từng máy
như VLN-17 (A23 thanh trên 27, máy 428×926 thanh dưới 16, máy nằm ngang thanh ở cạnh phải 48); câu trả lời trong chat điều
phối ghi ở 8079232870 câu 1 và 2. Bản nháp không dùng mức 35% và giữ tên từ 17, nên không phải đổi gì. Lúc ấy PR #205 còn chờ một lần
đẩy mã và phép thử (PR205M-08 tới 15 của 8078602274); lần đó là `64563a8` (mục 27).

### Cửa sổ chia đôi và cửa sổ thấp (C-04)

Đo bằng `t18_split.js` trên trình duyệt, nền sáng và tối như nhau, với tên ngắn (12 ký tự), tên 60 ký tự và ba tên dài nhất
của bộ sưu tập (145, 139 và 83 ký tự). "Gốc" là cạnh bàn khi chưa nhường cho tên; "sàn" là 40% của gốc.

Mỗi ô là cạnh bàn (px) và phần bàn nhường cho tên. "Gọn" là bước sau sàn: bỏ dòng chủ đề, khe còn 2, dòng tên giãn 1,0;
"bỏ nhãn" là bước của `586b21e`. Số đo theo bản nháp ở vòng 19 (theo PR #205 ở `996fe3b`); chỉ hàng 360×400 khác vòng 18.
Vòng 20 đo lại: mọi ô y như vậy; ở 360×400 tên ngắn nay không còn khung trống 12×12 (phần theo `2558366`). Từ vòng 23
các số khác: điện thoại thấp bàn to hơn, cột tên cầm ngang 100 (mục 27).

| Cửa sổ (màn chơi) | Gốc | Sàn | Tên ngắn | Tên 60 ký tự | Tên 145 và 139 ký tự | Tên 83 ký tự |
|---|---|---|---|---|---|---|
| 430×932 (384×894) | 356 | 143 | 356 | 356 | 356 | 356 |
| 440×821 (384×783) | 356 | 143 | 356 | 356 | 343 (3,7%) | 356 |
| 440×767 (384×729) | 350 | 140 | 350 | 350 | 289 (17,4%) | 307 (12,3%) |
| 360×740 (360×702) | 331 | 133 | 331 | 306 (7,6%) | 252 (23,9%) | 288 (13%) |
| 375×667 (375×629) | 253 | 102 | 253 | 253 | 192 (24,1%) | 210 (17%) |
| 440×538 (384×500) | 121 | 49 | 121 | 121 | 60 (50,4%) | 78 (35,5%) |
| 360×500 (360×462) | 91 | 37 | 91 | 66 (27,5%) | 37, sàn, gọn | 48 (47,3%) |
| 440×488 (384×450) | 71 | 29 | 71 | 71 | 29, sàn, gọn | 29, sàn, gọn |
| 440×458 (384×420) | 41 | 17 | 41 | 41 | 17, sàn, gọn, bỏ dòng chủ đề | 17, sàn, gọn |
| 440×428 (384×390) | 11 | 5 | 11 | 11 | 5, sàn, gọn, bỏ nhãn | 5, sàn, gọn |
| 360×440 (360×402) | 31 | 13 | 31 | 13, sàn, gọn | 13, sàn, gọn, bỏ nhãn | 13, sàn, gọn |
| 360×400 (360×362) | 0 | 0 | 0 | 0, gọn | 0, gọn, bỏ nhãn, tên lấy chỗ bên phải (vòng 18: **miễn**) | 0, gọn (vòng 18: thêm bỏ nhãn) |

Ở mọi ô, tên hiện đủ ở cỡ 17 (tên ngắn 21), nguyên chữ, không đè bàn (tên 145 ký tự: 5 dòng ở bề ngang 384, 6 dòng ở bề
ngang 360, 5 dòng ở 360×400 nơi tên lấy cả chỗ bên phải). Đến vòng 18, ô 360×400 với hai tên 145 và 139 ký tự được miễn. Không ô nào ra bàn âm: `geom()` chặn cạnh bàn ở 0 và `t18_split.js` ghi lỗi nếu có số âm.

Cầm ngang không có chỗ nhường: cột tên 129×476 ở 960×600, 128×576 ở 1024×700, 169×676 ở 1280×800, bàn 532, 581 và 732;
tên dài nhất vừa cột ở cỡ 17 (10 tới 12 dòng), nguyên chữ, nằm trong cột, bên trái khung bàn. Tên ngắn 25.

**Cửa sổ được miễn** (8055136060 mục 3 và 8058922266: chỉ khi bàn chưa nhường dưới 72, nhỏ tới mức không chơi được): đến
vòng 18, trong các cửa sổ đã đo chỉ có một, 360×400 (màn chơi 360×362, như nửa màn hình của máy 360×740 khi chia đôi), với
hai tên 145 và 139 ký tự; cạnh gốc của bàn ở đó là 0. Từ vòng 19 không cửa sổ nào trong bảng còn được miễn (phần theo
`996fe3b` ở trên); thấp hơn nữa thì có, như 360×380, 360×360 và 320×400 với hai tên dài nhất. Ở cửa sổ được miễn, tên giữ cỡ 17
nhìn thấy và dừng sau dòng nguyên cuối cùng vừa chỗ, không có "…" (8052005632), dòng giãn 1,25 để không chữ nào của dòng
sau lộ ra; trang ghi `data-exempt`. Mọi cửa sổ khác: tên đủ, nguyên chữ, không đè bàn.

Chỗ này còn khác PR #205: khi tên vẫn thiếu chỗ cả sau bước bỏ dòng chủ đề, cột tên cầm ngang của PR #205 (`_LandscapeName`)
cho tên nhỏ tiếp dưới 17 để hiện đủ, tới 12 ở `996fe3b`, tới 14 nhìn thấy từ `2558366` khi bàn đã ở sàn 40% và khe đã khép; mã không xét cửa sổ, và erratum ở
`4c83326` cho phép điều đó ở cửa sổ được miễn (luật 1 và 2) và ở cửa sổ cầm ngang trên 35% (luật 3, 8075652330 câu 2; từ
`d86548f` luật đó chỉ cho hai tên Hokusai; bản soát 8078602530, J-02); bản nháp giữ
17 và cắt theo dòng, cầm dọc cũng vậy. Câu trả lời trong chat ghi ở 8065081303 giữ cách của bản nháp (mục 5, điểm 40); lời
trong chat, chưa phải §0.

Bản soát 8060605428 (ghi chú không chặn) nêu thêm một điều chung cho cả hai PR: ở hai cửa sổ thấp nhất (440×428 và 360×400), màn hoàn thành chỉ còn bức tranh
nhỏ như con tem (vài chục px), vì khung truyện giữ cao ít nhất 300 (`vintage_layout.dart` dòng 1076 ở `996fe3b`; bản nháp
làm y như vậy). Từ vòng 22, khi bàn bằng 0 (như ở 360×360, và ở 360×400 trong vòng 22; từ vòng 23 bàn gốc ở 360×400 là 16, tính từ `geom()` ở `a141e0e`, chưa chạy) màn hoàn thành không vẽ tranh nào, như PR #205 ở
`4c83326` (mục 26, J-05). Chưa có lời nào bàn tới chỗ này; ghi để phòng soát và Paul biết.

### Bản soát `45a31657` (8049281053, 24/12)

Bản soát đó chưa có mục riêng; ghi ở đây cho đủ.

- PR208-01 (sàn 17) và điểm dừng 10%: phòng ghi là đã đạt.
- PR208B-01 (Restart ở màn hoàn thành), PR208B-02 (màn hoàn thành và thanh trên): không còn chỗ áp, vì từ `4bea8e4` màn
  hoàn thành không có tên hay nút ở trên và không mở menu (mục 18, vòng 17).
- PR208B-03 và PR208B-04 (bàn thu quá 10%, cỡ chữ khi máy để chữ to): câu "Ok cho nhỏ hơn 10% đi" (9:50) và "Nếu v thì cho cỡ
  chữ nhỏ đi nhé" (10:23) là lời trong chat ngày 24/12 (mục 16); sau đó người dùng xác nhận trong chat điều phối (8050884949,
  25/12): bàn co tính theo cạnh, không dưới 40%; cỡ 17 của tên màn chơi là cỡ nhìn thấy. Chưa phải §0.
- PR208B-05, PR208B-06 (PR208-02 đến 05 và 07): D1, D6, D7 nay có lời xác nhận trong chat điều phối (8058699930), như ở trên.
- PR208B-07 (chú thích "12 px"): đã bỏ.
- Câu hỏi 1 và 2: trả lời như hai dòng trên. Câu 3 (Restart ở màn hoàn thành): 8050884949 mục 3, bỏ luôn lối mở Settings ở
  màn hoàn thành; bản nháp không có. Câu 4: D1, D6, D7, xác nhận ngày 25/12 (8058699930).

### Ghi chú đính chính cho bộ tài liệu nhận diện (C-08, D7)

Theo D7 (người dùng xác nhận trong chat điều phối ngày 25/12, 8058699930, chưa phải §0): `RA-KHAC-BIET` và bản báo cáo nhận
diện trong `NHAN-DIEN-PAPERFOX/` giữ nguyên văn, và ghi chú đính chính dưới đây phủ cả phần panorama §2.11 và các dòng ghi
"#205 đã duyệt". Hai tệp đó không đổi; ghi chú nằm ở đây. Ai đọc hai tệp đó thì đọc kèm bảng này.

| Tệp, dòng | Nguyên văn nói | Đính chính |
|---|---|---|
| `RA-KHAC-BIET-2026-12-23.md` dòng 111, 140 | áp vào "panorama §2.11", giữ luật "panorama §2.11" | Panorama đã bỏ (lời chọn trong chat 23/12; comment ký tên Paul 7974853417 trên PR #205; bản nháp erratum §2.11 mới nhất là v7, 8009719750, soát CHỈNH ở 8010993747, chưa phải §0). Không còn bàn panorama để áp. |
| `RA-KHAC-BIET-2026-12-23.md` dòng 17, 75, 134, 140 | PR #205 "Paul đã duyệt", "#205 đã duyệt", "Duet đã duyệt" | PR #205 vẫn là nháp, chưa có §0, chưa gộp. Các chỗ đó nên đọc là "bản Duet đang chờ duyệt". |
| `BAO-CAO-GIAO-DIEN-MOI-CHO-DUET.md` dòng 28 | "nghi thức #205 đã duyệt" | Như trên: nghi thức của PR #205, chưa duyệt. |
| `BAO-CAO-GIAO-DIEN-MOI-CHO-DUET.md` dòng 2 | thư mục `nhan-dien-paperfox-2026-12-23/` | Trong PR là `docs/proposals/NHAN-DIEN-PAPERFOX/`. |
| `BAO-CAO-GIAO-DIEN-MOI-CHO-DUET.md` dòng 6 | kế hoạch thay tranh v2 (7984154184) | Kế hoạch mới nhất là v8 (8011886251), còn nháp. |

Hai tệp trong `NHAN-DIEN-PAPERFOX/` là bản ghi có ngày và được giữ nguyên văn. Mọi chữ trong đó ghi một bản là đã duyệt hay
đã chốt (`RA-KHAC-BIET-2026-12-23.md` dòng 17, 75, 140; `BAO-CAO-GIAO-DIEN-MOI-CHO-DUET.md` mục 1) là lời trong chat, chưa phải
§0; trên head của PR này chưa có §0 nào. Sau bản soát `274129b` (8084332988), câu trả lời trong chat ngày 26/12 (ghi ở issue #2, 8084566678)
là giữ nguyên văn cả hai tệp, kể cả dòng 147 của `RA-KHAC-BIET-2026-12-23.md` và dòng 2 cùng mục 1 của bản báo cáo; tên máy ở mục 26 cũng
giữ (vòng 23, mục 27).

### Phép thử đổi ở vòng này

- `t15_names.js`: so cỡ chữ truyện và cỡ tên với bảng viết sẵn (mốc 677, 713, 749, 785 và cỡ tên 21/18 tới 26/22), không
  tính lại bằng công thức của trang; luật tên theo C-05.
- `t18_split.js` (mới): màn chơi ở cửa sổ thấp và chia đôi, cả cầm ngang ở máy tính bảng.
- `t34_d1.js`: bước Play again chờ ba nút nhận chạm (800 ms sau khi phần cuối tự hiện ở truyện vừa khung), vì trên máy thử
  trang có lúc tới đó trước cú bấm Skip.
- `t6_seam.js`: lần nhìn "sau" chờ cả bức hiện (từ khung đó đường cắt đã mất), tối đa 6 giây, ghi thời gian chờ; khung chụp
  các lượt đường cắt trong `run7.sh` dài thêm.
- `t7_full.js`: lần mở không còn là Web Animation, nên phép thử giữ lần mở ở khung đầu (`window.PF_HOLD_OPEN = 0`, móc chỉ cho
  phép thử) để so khung với bàn, rồi thả.
- `t14_floor.js`, `run7.sh`: chú thích "17 nhìn thấy".

Trang có thêm hai móc cho phép thử, trang nháp không dùng: `window.PF_LP` (xếp lại màn chơi) và `window.PF_HOLD_OPEN`.

### Kiểm trên bản cuối

Lượt chạy chính chạy trên một bản sao khoá của trang trước bước bỏ nhãn của `586b21e`; những phép thử dính tới bước đó (cửa sổ chia
đôi, tên, menu, cả bức, Hint, cuộn, màn hoàn thành ở 1366×1024) chạy lại trên bản cuối. Máy thử chậm: phép đo theo giờ cố định có khi nhìn trước khi trang kịp vẽ; các dòng đó được chạy lại khi máy rảnh.

| Phép thử | Kết quả |
|---|---|
| `t34_end`, `t34_d1` (bản soát độc lập), nền sáng và tối | 98 trên 98 lượt, 0 lỗi |
| `run7` (điện thoại) | 193 trên 193 lượt in kết quả, 0 lỗi script. Ảnh `l-landmarks_1_03.webp` không có (404 đã biết từ trước, trang dùng ảnh khác) |
| Cả bức khi hoàn thành (`t7_full` mới), bản cuối | 9 trên 9 (3 tranh × 3 lần): khung đầu trùng khung bàn, cuối hiện đủ bản in đúng tỉ lệ, trên khung truyện |
| Hint (`t6_hint`), bản cuối | 8 lượt; đường cắt không còn ở mọi lượt; 2 lượt nhìn lúc 0,6 giây khi trang chưa vẽ xong (tới 2,5 giây thì đạt). Bản chờ trang (`t7_wait`): 9 trên 9 |
| Skip, chờ trang (`t7_wait`) | 9 trên 9: Time played và ba nút hiện, nhận chạm, Skip mất |
| `run29`, `run30` (máy tính bảng dọc, ngang) | 102 trên 102 lượt in kết quả, 0 lỗi script |
| Cuộn khung truyện (`t19_scroll`), 5 dòng đo theo giờ, bản cuối, chạy 4 lần | Đầu khung, tên và huy hiệu cuộn cùng chữ và không đè chữ khi trang đã vẽ (cầm ngang, dòng "over painting" của phép thử chỉ so theo chiều dọc nên không áp: tranh nằm bên trái khung truyện). Ở 8 trên 20 lần, huy hiệu đang bay hoặc đang đếm chưa đi theo lần cuộn trong 200 ms đo. Bên dựng xếp là do máy thử |
| Màn hoàn thành (`t15_done`) | 86 trên 86 (2 dòng 1366×1024 chạy lại trên bản cuối: 4 trên 4) |
| Menu, Restart, Settings, hộp hỏi (`t6_restart`, `t9_settings`, `t33_box`) | 36 lượt; 9 lượt không in gì khi máy bận, chạy lại trên bản cuối với khung 13 và 11 giây: 9 trên 9 đạt |
| Sàn của bàn (`t14_floor`) | mọi tên nguyên chữ; 440×821 nhường 3,7% |
| Cỡ chữ (`t15_names`) | 20 cửa sổ, so với bảng viết sẵn: 0 lệch |
| Cửa sổ chia đôi và thấp (`t18_split`), bản cuối | 15 cửa sổ × 5 tên × 2 nền: 0 bàn âm, 0 cửa sổ cắt tên với gốc từ 72; miễn chỉ ở 360×400 với hai tên dài nhất; nền sáng và tối như nhau (vòng 18; vòng 19 ở mục 23) |
| Ảnh màn chính về trễ (`t36_late`) | 8 trên 8 |
| Mảnh đang bay khi mở menu hoặc xoay máy (`midmove`) | mọi lượt kết thúc đủ 16 trên 16, menu đóng sau một lần bấm |
| Xoay máy giữa các màn (`rot`, `rotgame`, và riêng màn hoàn thành của `rot.sh`, chạy bằng một script tạm ngoài repo) | ván, gợi ý và giờ chơi giữ nguyên qua mỗi lần xoay; vài lần nhìn ngay sau khi xoay thấy khung cũ còn ngoài màn trước khi xếp lại (đã biết từ mục 20), và nút con cáo lệch mép phải 5 tới 13 px (đã ghi ở mục 20) |
| Khung truyện cầm ngang (`t32_fit`) | 5 cỡ, chữ 16 và 21 đúng luật, tên 21/18 và 26/22 |
| Logo mở đầu (`run27_intro`), biển tên phòng (`t31_sign`) | logo: mọi ca có ghi trạng thái đều in kết quả (ba ca mở lần sau chỉ chụp ảnh); biển tên: 22 lượt, 0 lỗi |
| Cây gộp với `main` (`082434b3`) | không xung đột; `prototype/` trên cây gộp giống từng byte bản trong commit (`git merge-tree --write-tree 082434b3 8ea470e`) |
| CI | xem mô tả PR (chạy sau khi đẩy) |

## 22. Bản soát `8ea470e` của phòng Game design (issue #2, comment 8060605428, 25/12/2026)

Kết luận của bản soát: CHỈNH (nhẹ), 2 điểm trung bình, 7 điểm thấp, một ghi chú không chặn và hai câu hỏi cho người dùng.
Bên dựng kiểm từng điểm trên mã và tài liệu ở `8ea470e`; cả chín điểm đúng và đã sửa. Hai câu hỏi (cách vẽ tên ở cửa sổ được
miễn; 11 chỗ bản nháp khác PR #205) chưa được vòng 19 (`6ac5949`) ghi theo câu trả lời, dù ghi nhận 8065081303 đã đăng vài phút trước commit (PR208F-01 của
8066124983); bản nháp giữ nguyên cách làm ở hai chỗ đó. Câu trả lời trong chat ghi ở 8065081303: giữ cả hai như bản nháp (cỡ 17, dừng ở dòng nguyên cuối, không "…"; 11 chỗ để
nguyên tới khi dựng #208 vào game); lời trong chat, chưa phải §0.

| Điểm | Kiểm ở `8ea470e` | Đã sửa |
|---|---|---|
| PR208D-01 | Đúng: dòng 88–89 còn ghi 17 là sp | Thêm ghi chú: đổi thành cỡ nhìn thấy (8050884949 mục 4, mục 21) |
| PR208D-02 | Đúng: dòng 639 ghi "chờ Paul"; dòng 5 bảng mục 11 ghi "Paul duyệt" ở cột còn mở | Dòng 639 theo D7 (8058699930, ghi chú ở mục 21); dòng bảng theo D6 (7978237662, 7980100775, 8058699930), chưa phải §0, chưa vào game |
| PR208D-03 | Đúng: bảng mục 16 và dòng 1104 là số của commit thứ mười ba; dòng `landscapes_1_01` cũng cũ | Ghi dưới bảng mục 16 rằng số hiện hành ở mục 21 (3,7 / 17,4 / 24,1 / 23,9%); dòng 1104 thành 24,1%; thêm số mới của tên 83 ký tự (12,3% ở A23, 17% ở 375×667, 13% ở 360×740) |
| PR208D-04 | Đúng: bản nháp erratum §2.11 mới nhất là v7 (8009719750, soát CHỈNH 8010993747); không có bản mới hơn trên issue #2 tới lúc sửa | Hai chỗ ở mục 21 (dòng C-07 và bảng đính chính) ghi v7, chưa phải §0 |
| PR208D-05 | Đúng: chú thích dẫn một câu trả lời ngắn trong chat làm nguồn cho ba luật | Từ vòng 23 câu đó không còn được dùng làm nguồn ở đâu trong PR (vòng 23 bỏ hai chỗ còn sót ở phần mở đầu và mục 13, bản soát 8084332988); dẫn 8058922266: mục 3 (nhãn Preview và Hint), mục 1 (mốc 72), mục 4 (cỡ 17 nhìn thấy), trong tài liệu, `js/app.js` và `tools/t18_split.js` |
| PR208D-06 | Đúng: không có nhánh lỗi cho ảnh lớn của màn hoàn thành | Nếu ảnh lớn không tải được, bàn vuông ở lại nhưng đường cắt vẫn mất (`P.seam = 0`, vẽ lại bàn) |
| PR208D-07 | Đúng: đầu `js/app.js` còn tả hướng theo khung game; chú thích Hint ghi 1,2 s (mã 1600 ms); "listener below" (bộ nghe ở trên) | Sửa ba chú thích theo mã; mục 19 thêm "(vòng 18: hướng xét theo cửa sổ, mục 21)" ở hai đoạn |
| PR208D-08 | Đúng: bàn bằng 0 (cửa sổ 360×400) bản nháp vẫn nhường chỗ, PR #205 ở `586b21e` thì không | Thêm một câu ở mục 21. Sau đó PR #205 lên `996fe3b` và chạy bước này cả khi bàn bằng 0; bản nháp theo ba luật mới của nó, nên chỗ khác không còn (mục 21, phần theo `996fe3b`) |
| PR208D-09 | Đúng: bảng chỉ có một ô "miễn" | "trừ ô có chữ "miễn" (360×400, hai tên 145 và 139 ký tự)"; từ vòng 19 bảng không còn ô miễn, câu ghi lại theo đó |

## 23. Phòng tranh "tranh tự sáng" và vòng 19 (25/12/2026)

### Lời trong chat

Các câu dưới đây là câu trả lời trong chat ngày 25/12, chưa phải §0. Ghi nhận ở issue #2: 8066432367 câu 2
(cùng nội dung 8066400643), sau bản soát 8066124983: tranh chưa chơi giữ đủ màu, chỉ tối đi lúc nằm yên; từng bức sáng lên
ngẫu nhiên, giữ 2,6 giây rồi tối lại, bức còn khoá cũng được chọn; lúc sáng tranh hiện đúng màu thật như tranh free; bỏ kiểu
đèn sân khấu tròn. Tường phòng tranh mới lệch SHELF-VIS-1 §0.1, §2.1 và §3, nên chờ §0 của Paul (mục 5, điểm 41).

- 19:03: "e cho stage light hình tròn hiệu ứng soi random các tấm chưa chơi nhé"; 19:05: "Soi cả bức còn khoá".
- 19:30: "vậy cư để nguyên v" (dấu mảnh gỗ của tranh đang dở giữ như cũ) và "stage light soi tới hình thì cho hình rõ sáng
  hơn nữa" (lời trong chat, không có ghi nhận trên issue #2).
- 20:06: "Nếu bỏ stage light đi mà để cho hình tự sáng 2,6s rồi mờ đi và sáng random từng tấm xem".
- 20:09: "Mình k làm trắng đen chỉ la hình tối màu đi thôi".
- 20:30: "Giảm dộ sáng lại sáng quá hình bị loé k thấy ảnh, sáng như mấy bức free là dc".
- 20:49: "Tranh tự sáng", rồi "Ok roiif nhé".
- 22:05: "Gallery wall sáng mượt r nhé" (lời trong chat, không có ghi nhận trên issue #2).

Kiểu đèn sân khấu tròn đã được dựng và thử trên trang nháp từ 19:03 tới 20:49, rồi không được chọn (8066432367, ghi chú của điều phối); nó không có trong PR này.
Vòng 20 kiểm lại `js/app.js` và `css/app.css`: không còn mã nào của đèn tròn, không vòng sáng nào di chuyển hay lần theo tranh.
Trên tường vẫn có một quầng sáng ấm đứng yên sau mỗi tranh đã mở (lớp `.pool`), có từ bản nháp đầu tiên ngày 23/12 và không
đổi theo lượt sáng. Bản
soát 8070171911 hỏi giữ hay bỏ quầng này; câu trả lời trong chat điều phối, ghi ở 8075652330 câu 6,
là giữ (lời trong chat, chưa phải §0). Câu 6 thêm: nếu tài liệu ghi quầng này là lệch SHELF-VIS-1 thì phải nêu trong danh sách
chờ §0 của Paul. SHELF-VIS-1 không nói tới lớp nào sau hay quanh tranh: §2.1 tả lớp trên tranh khoá, ma trận §3 tả cách hiện
và dấu hiệu của từng loại ô, và không chỗ nào cấm hay tả một lớp sáng ở nền. Quầng nằm sau tranh và sau khung giấy của nó, nên
không đổi điểm ảnh nào của tranh: quầng không làm sai phép đo "mở được là rõ thật" ở §4 mục 3 (lớp .42 trên tranh mở chưa
chơi thì có, điểm 41), và nó là một nền `radial-gradient` hình bầu dục (`css/app.css`, lớp `.pool`), không phải
filter, blur hay shader mà §2.1 và UI-4 §8 cấm. Vì vậy tài liệu không ghi nó là lệch SHELF-VIS-1. Nó là một thứ mới của tường
phòng tranh, tường này thay kệ (mục 5, điểm 13), nên điểm 41 ghi nó cạnh danh sách để Paul duyệt cùng §0.

### Cách tường sáng

- **Lúc nằm yên.** Tranh chưa chơi (chưa giải và không phải bức đang dở) có thêm một lớp `#0C0804`: độ đục .42 nếu đã mở,
  .22 nếu còn khoá (trên lớp 40% của game). Tranh vẫn đủ màu, chỉ tối đi, không trắng đen. Tranh đã giải, bức đang dở và
  Masterpiece không tối thêm.
- **Mỗi lượt.** Chọn ngẫu nhiên một bức chưa chơi có tâm nằm trong màn, không bao giờ trùng bức vừa sáng. Lớp tối tan trong
  1,8 giây, tranh giữ sáng 2,6 giây, rồi tối lại trong 1,1 giây; bức kế bắt đầu sáng 1,3 giây sau khi bức trước bắt đầu tối lại.
  Lượt đầu chờ 2,5 giây sau khi vào tường (mở phòng tranh hoặc đổi phòng). Mỗi lúc chỉ một bức sáng.
- **Màu thật.** Lúc sáng, tranh hiện đúng ảnh của nó: không tăng sáng, không filter, không lớp nào đè lên.
- **Tranh còn khoá** cũng được chọn ("Soi cả bức còn khoá"). Trong lượt sáng, lớp 40% tan và đĩa khoá kem viền mực hiện ở tâm
  (cạnh bằng .36 cạnh ngắn của tranh, từ 18 tới 34); hết lượt, lớp 40% trở lại và đĩa khoá ẩn. Chạm vào vẫn mở Store như cũ.
- **Masterpiece** chưa giải không bao giờ được chọn và chỉ hiện dấu "?" như game, vì tranh thật của nó không được lộ trước khi
  giải (SHELF-VIS-1 §2.2). Đây là bên dựng chọn; ghi chú của điều phối ở 8066432367 đọc "Bức còn khoá cũng được chọn" là tranh
  khoá thường, Masterpiece vẫn không được chọn trừ khi người dùng nói khác.
- **Reduce Motion.** Một bức sáng ngay khi tường hiện, không chờ 2,5 giây (không có cảnh vào tường), rồi đứng yên: không
  chuyển, không đổi lượt. Đến vòng 19 bức đó vẫn chờ 2,5 giây (PR208F-07).
- **Còn một bức chưa chơi:** bức đó sáng và đứng yên. **Không còn bức nào:** không bức nào tối thêm.
- Trang bị ẩn thì chờ; rời tường thì dừng. Lượt sáng không vẽ gì ra ngoài khung tranh (quầng sáng ấm đứng yên ở trên là lớp
  có từ trước, không đổi theo lượt). Mã ở `js/app.js` (`glowStart`,
  `glowTargets`, `glowMark`) và `css/app.css` (lớp `.shade`, `.glowing`).

### Phép thử mới `t37_glow.js`

Chạy trên tường trong khoảng 17 giây (vòng 19: 21 giây; 9 giây với Reduce Motion hoặc khi chỉ còn một bức hay không còn bức
nào). 2,4 giây sau mỗi lần chọn, nó kiểm: bức được chọn chưa chơi, không phải Masterpiece, không trùng bức trước (từ vòng 20
phép thử đếm số lần chọn do trang ghi, `data-glow-n`, nên hai lần chọn liền cùng một bức cũng thấy; trước đó phép này không
thể báo lỗi, PR208F-06); bức đó có lớp tối 0, ảnh không bị filter, không gì đè
lên; tranh khoá thì lớp 40% bằng 0 và đĩa khoá hiện, tranh mở thì không có đĩa khoá; các bức khác đúng độ tối lúc nằm yên
(.42, .22 cùng lớp 40%, 0 với tranh đã giải, Masterpiece không có lớp tối); chạm vào tâm bức sáng tới đúng ô đó. Lần nhìn rơi
vào lúc đang chuyển thì nhìn lại sau 0,9 giây. Với Reduce Motion, phép thử dựng lại tường sau khi giả lập Reduce Motion: một bức phải sáng trong 0,6 giây và không được đổi;
khi không còn bức chưa chơi thì không bức nào sáng và không bức nào tối. Cuối lượt nó chạm một tranh mở, chờ 6,5 giây (hơn một
lượt, khoảng 5,8 giây; vòng 19 chỉ chờ 2,5 giây) và kiểm rằng không bức nào được chọn thêm, và ngoài Reduce Motion hay khi còn
một bức, không bức nào còn sáng.

### Kiểm trên bản cuối

Chạy trên bản sẽ đẩy, bằng WebKitGTK trên máy tính của bên dựng (không phải iPhone hay máy Android thật), hai luồng song song.
Máy thử chậm khi hai luồng cùng chạy, nên vài lượt nhìn lúc trang chưa kịp vẽ hoặc chưa in kết quả; mỗi lượt như vậy được
chạy lại một mình, ghi ở cột kết quả. Nhật ký nằm ngoài repo.

| Phép thử | Kết quả |
|---|---|
| Tranh tự sáng (`t37_glow`), 13 cỡ và trường hợp (440×821, 800×1280, 1280×800 sáng và tối, có và không có gói; 960×600, 375×667, 360×400, 1366×1024), Reduce Motion ở hai cỡ, còn một bức, không còn bức nào | 17 lượt, 0 lỗi script: 16 đạt ngay; mỗi lượt chọn 4 bức (Reduce Motion và còn một bức: 1; không còn bức nào: 0), không bức nào trùng bức trước. Lượt ở 800×1280 tối nhìn lúc máy chưa kịp vẽ phép chuyển (lớp đã đổi, phép chuyển đã chạy nhưng chưa vẽ trong 3,3 giây); chạy lại một mình hai lần: 0 lỗi |
| Cửa sổ chia đôi và thấp (`t18_split`) | 15 cửa sổ × 5 tên × 2 nền: 0 bàn âm, 0 cửa sổ cắt tên; so với vòng 18 chỉ khác ở 360×400 như mục 21 ghi |
| Phép thử của bản soát độc lập (`t34_end`, `t34_d1`), sáng và tối | 98 lượt, 0 lỗi script; 2 lượt (440×821 sáng, 440×767 tối) nhìn lúc lớp mờ ở chân khung còn đang tan sau Skip; chạy lại một mình hai lần mỗi lượt: 0 lỗi |
| `run7` (điện thoại) | 193 lượt (số lượt `run7.sh` gọi), 0 lỗi script; một lượt Settings không in gì khi máy bận, chạy lại một mình: đạt |
| `run29`, `run30` (máy tính bảng dọc, ngang) | 102 trên 102 lượt in kết quả, 0 lỗi script |
| Màn hoàn thành (`t15_done`) | 86 trên 86 |
| Menu, Restart, Settings, hộp hỏi (`t6_restart`, `t9_settings`, `t33_box`) | 36 lượt; 4 lượt không in gì khi máy bận, chạy lại một mình với khung dài hơn: đạt cả 4 |
| Sàn của bàn (`t14_floor`), cỡ chữ (`t15_names`), biển tên phòng (`t31_sign`), khung truyện cầm ngang (`t32_fit`) | 15, 20, 22 và 8 lượt; mọi tên nguyên chữ; kết quả `t15_names` và `t31_sign` y như vòng 18 |
| Mảnh đang bay khi mở menu hoặc xoay máy (`midmove`), xoay máy (`rot`, `rotgame`, và riêng màn hoàn thành của `rot.sh`, chạy bằng một script tạm ngoài repo) | 18 trên 18 trường hợp ghép đủ 16 mảnh; ván, gợi ý và giờ chơi giữ qua mỗi lần xoay; một lần nhìn ngay sau khi xoay thấy khung cũ còn ngoài màn trước khi xếp lại, như vòng 18 |
| Hint và Skip chờ trang (`t7_wait`), ảnh màn chính về trễ (`t36_late`), logo mở đầu (`run27_intro`) | 18 trên 18, 8 trên 8, logo: mọi ca có ghi trạng thái đều in kết quả (ba ca mở lần sau chỉ chụp ảnh) |
| Cây gộp với `main` (`082434b3`) | không xung đột; trên cây gộp, `docs/proposals/` giống từng byte với commit, và ngoài `docs/proposals/` không tệp nào khác `main` |
| CI | xem mô tả PR (chạy sau khi đẩy) |

## 24. Bản soát `6ac5949` của phòng Game design và vòng 20 (issue #2, comment 8066124983, 25/12/2026)

Kết luận của bản soát: CHỈNH, không điểm cao; 2 điểm trung bình (PR208F-03, 04), 7 điểm thấp, và hai câu hỏi cho người dùng.
Bản soát chỉ đọc, không chạy. Hai câu hỏi có câu trả lời trong chat, ghi ở 8066432367 (cùng nội dung 8066400643): (1) giữ cả ba
luật cửa sổ nhỏ của PR #205 trong bản nháp, căn cứ kích thước màn chơi theo #205; (2) xác nhận "Tranh tự sáng" với bốn ý đã
dựng, bỏ kiểu đèn sân khấu tròn; các chỗ lệch SHELF-VIS-1 chờ §0 của Paul, bản nháp giữ như hiện tại. Lời trong chat, chưa phải
§0 và chưa phải lời cho gộp. Bên dựng kiểm từng điểm trên mã và tài liệu ở `6ac5949`; cả chín điểm đúng và đã sửa trong một lần
đẩy.

| Điểm | Kiểm ở `6ac5949` | Đã sửa |
|---|---|---|
| PR208F-01 | Đúng: mục 5 điểm 40, mục 21 (ba chỗ) và mục 22 còn ghi hai câu của 8060605428 là chưa có quyết | Ghi câu trả lời ở 8065081303 ở cả năm chỗ: giữ cỡ 17; dừng ở dòng nguyên cuối, không "…"; 11 chỗ để nguyên tới khi dựng #208 vào game; lời trong chat, chưa phải §0 |
| PR208F-02 | Đúng: đầu tài liệu ghi "lời trong chat" cho ba luật mà mục 21 không dẫn lời nào | Dẫn 8066432367 câu 1 (căn cứ kích thước màn chơi theo #205, như mốc 8011856107 mục B9) ở đầu tài liệu và mục 21 |
| PR208F-03 | Đúng: tranh khoá nằm yên có hai lớp .4 và .22, tối khoảng 53%; đĩa khoá 18–34 so với 36 dp; dòng ở mục 4 ghi 40% | Kê đủ các chỗ lệch SHELF-VIS-1 ở điểm 41 và mô tả PR; dòng ở mục 4 ghi thêm lớp đó. Tường không đổi: 8066432367 ghi chờ §0 của Paul, bản nháp giữ như hiện tại |
| PR208F-04 | Đúng: lúc soát, "Tranh tự sáng" chưa có ghi nhận trên GitHub | Dẫn 8066432367 câu 2 ở điểm 41 và mục 23, và ở chú thích `js/app.js` và đầu `tools/t37_glow.js` |
| PR208F-05 | Đúng: ở 360×400 với tên ngắn, khung trống 12×12 vẫn hiện khi bàn bằng 0 | Theo PR #205 ở `2558366`: bàn bằng 0 thì không vẽ khung trống, dù tên ngắn hay dài (mục 21, phần theo `2558366`); chú thích `geom()` và mục 21 ghi đúng điều kiện ở `996fe3b` |
| PR208F-06 | Đúng: hai lần chọn liền cùng một bức không đổi `data-glow`, nên phép "không trùng bức trước" không thể báo lỗi; phép "rời tường" chờ 2,5 giây, ngắn hơn một lượt (khoảng 5,8 giây) | Trang ghi thêm `data-glow-n`, số lần chọn; phép thử đếm theo số đó, và chờ 6,5 giây sau khi rời tường. Lượt chạy rút từ 21 còn 17 giây để cả lượt vẫn trong 30 giây của công cụ chụp |
| PR208F-07 | Đúng: `glowStart(enter \|\| dir ? 2500 : 0)` không xét Reduce Motion | Với Reduce Motion độ trễ là 0, vì không có cảnh vào tường; phép thử dựng lại tường sau khi giả lập Reduce Motion và kiểm một bức sáng trong 0,6 giây |
| PR208F-08 | Đúng: điểm 13 nói tranh khoá không có đĩa khoá ở tâm, điểm 41 nói có trong lượt sáng | Điểm 13: đĩa ở tâm chỉ hiện trong lượt sáng, nhỏ hơn 36 dp |
| PR208F-09 | Đúng: mục 21 chưa nêu hộp hai dòng; câu 9 ở mục 11 còn ghi "giữ ba dòng, có hỏi lại" | Mục 21 thêm câu về hộp hai dòng (8065008296 Q1) và ghi erratum PLAY-1 ở `996fe3b` và `2558366` vẫn ghi ba dòng (PR205F-01); từ head `0757e7e` của PR #205 erratum đã ghi hai dòng. Câu 9 ở mục 11 ghi đã thay |

Bản soát còn ghi: nếu PR #205 đổi head thì #208 phải theo lại. PR #205 lên `2558366`; bản nháp theo ở vòng này
(mục 21, phần theo `2558366`). Sau đó PR #205 lên `0757e7e`, chỉ đổi erratum; mã màn chơi không đổi.

### Kiểm trên bản cuối (vòng 20)

Chạy trên bản sẽ đẩy, bằng WebKitGTK trên máy tính của bên dựng (không phải iPhone hay máy Android thật), hai luồng song song.
Mỗi lượt máy bận làm hỏng được chạy lại một mình, ghi ở cột kết quả. Nhật ký nằm ngoài repo.

| Phép thử | Kết quả |
|---|---|
| Tranh tự sáng (`t37_glow`, sửa ở vòng này), 13 cỡ và trường hợp như vòng 19, Reduce Motion ở hai cỡ, còn một bức, không còn bức nào | 17 trên 17 đạt ngay, 0 lỗi script. Mỗi lượt chọn 3 bức trong 17 giây, không bức nào trùng bức trước; Reduce Motion: bức đầu sáng 92 và 96 ms sau khi tường dựng lại, rồi không đổi; còn một bức: 1 bức; không còn bức nào: 0; sau khi chạm một tranh mở, 6,5 giây không bức nào được chọn thêm |
| Cửa sổ chia đôi và thấp (`t18_split`), 15 cửa sổ × 5 tên × 2 nền | mọi ô y như vòng 19; 0 bàn âm, 0 cửa sổ cắt tên |
| Sáu cửa sổ dọc thấp nhất (360×400, 360×380, 360×375, 360×360, 320×400, 440×428), 5 tên: khung trống, vùng tên và hàng nút, so với `6ac5949` (tính từ `geom()` ở `6ac5949` và `c880864`) | khung trống 12×12 với tên ngắn không còn ở bốn cửa sổ rộng 360; ở 360×360, tên ngắn cùng dòng chủ đề và tên 60 ký tự không còn đè hàng nút (ở `6ac5949` đè 6 và 14 px); ở 360×400 với tên ngắn, khối tên thấp xuống 3 px (10 thành 13 tính từ đỉnh khung game), vì phần của khung trống nay để trống và tên được hạ như PR #205 (vòng 20 ghi thiếu, PR208H-06); mọi số khác y như `6ac5949` |
| Cầm ngang với tên dài (640×600, 700×600, 800×600, 960×600, 1024×700, 1280×800), và gọi thẳng `geomL()` (tính từ mã ở `c880864`) | khe 13 với mọi tên của bộ sưu tập; khi ép một tên rất dài: khe 6, cột rộng thêm 14, cột, hai khe, tấm nền và khay cộng lại bằng bề ngang |
| Phép thử của bản soát độc lập (`t34_end`, `t34_d1`), sáng và tối | 98 lượt, 0 lỗi script; 3 lượt (440×767 sáng, 430×932 sáng, 440×821 tối) nhìn lúc lớp mờ ở chân khung còn đang tan sau Skip; chạy lại một mình hai lần mỗi lượt: đạt |
| `run7` (điện thoại) | 193 lượt (số lượt `run7.sh` gọi), 0 lỗi script |
| `run29`, `run30` (máy tính bảng dọc, ngang) | 102 trên 102 lượt in kết quả, 0 lỗi script |
| Màn hoàn thành (`t15_done`) | 86 trên 86 |
| Menu, Restart, Settings, hộp hỏi (`t6_restart`, `t9_settings`, `t33_box`) | 36 lượt; 6 lượt không in gì khi máy bận, chạy lại một mình với khung dài hơn: in đủ và đạt cả 6 |
| Sàn của bàn (`t14_floor`), cỡ chữ (`t15_names`), biển tên phòng (`t31_sign`), khung truyện cầm ngang (`t32_fit`) | 15, 20, 22 và 8 lượt; `t15_names` y như vòng 19; `t31_sign` y như vòng 19 trừ vị trí ngang của chữ khi phòng còn đang trượt vào |
| Mảnh đang bay khi mở menu hoặc xoay máy (`midmove`), xoay máy (`rot`, `rotgame`, và riêng màn hoàn thành của `rot.sh`, chạy bằng một script tạm ngoài repo) | 6 lượt × 3 trường hợp (chờ trang rồi đặt hết; xoay rồi đặt hết; xoay lúc mảnh cuối đang bay): 18 trên 18 ghép đủ 16 mảnh. 2 lượt đặt theo đồng hồ cố định sau khi đóng menu (nền tối, 1280×800 và 800×1280) dừng ở 11 và 14 mảnh khi máy bận, như chú thích của `midmove.sh` đã ghi; chạy lại một mình hai lần mỗi lượt: đủ 16. Ván, gợi ý và giờ chơi giữ qua mỗi lần xoay; riêng màn hoàn thành của `rot.sh` 6 trên 6 sạch |
| Hint và Skip chờ trang (`t7_wait`), ảnh màn chính về trễ (`t36_late`), logo mở đầu (`run27_intro`) | 18 trên 18, 8 trên 8 (y như vòng 19), logo: mọi trường hợp in kết quả như vòng 19 |
| Cây gộp với `main` (`082434b3`) | không xung đột; trên cây gộp, `docs/proposals/` giống từng byte với commit, và ngoài `docs/proposals/` không tệp nào khác `main` |
| CI | xem mô tả PR (chạy sau khi đẩy) |

## 25. Bản soát `c880864` của phòng Game design và vòng 21 (issue #2, comment 8070171911, 25/12/2026)

Phòng Game design soát head `c880864`, chỉ đọc: CHỈNH (nhẹ), 8 điểm, PR208H-01 tới 08. Bản soát ghi chín điểm PR208F đều đã
sửa (PR208F-03 mới sửa phần chữ; các chỗ lệch SHELF-VIS-1 vẫn chờ §0 của Paul), tranh tự sáng và Reduce Motion đạt, bố cục
theo PR #205 ở `2558366` đạt cho ba ý. Không phải §0, không phải lời cho gộp. Bên dựng kiểm từng điểm trên mã và tài liệu ở
`c880864`; cả tám điểm đúng.

| Điểm | Kiểm ở `c880864` | Đã sửa |
|---|---|---|
| PR208H-01 | Đúng: điểm 41 ghi T5 vào hai chỗ lệch của lượt sáng (bỏ lớp 40%, đĩa chỉ trong lượt sáng), nhưng T5 không bao giờ sáng; chỗ lệch thật của T5 (đĩa không bao giờ hiện, dấu cáo vẫn được vẽ trong `buildWall`) chưa ghi; danh sách không nói lớp .42 trên tranh mở chưa giải đi ngược §0.1 mục 1, phần đã chốt | Điểm 41 viết lại: T1 lớp .42 trái §0.1 mục 1; T4 tối 53% trái §0.1 mục 4; hai chỗ của lượt sáng chỉ ở T4; T5 riêng một dòng; ghi rõ Paul phải mở lại §0.1 (vòng 22: cả năm chỗ đều trái §0.1, J-01, mục 26). Điểm 13, đoạn vòng 19 ở đầu tài liệu và mục 23 ghi theo. Tường không đổi |
| PR208H-02 | Đúng: `doneMat()` chia cho bề rộng và bề cao khung giấy; khi bàn bằng 0, ở 360×360 và 360×400, tỉ lệ thành Infinity hoặc NaN và tranh hoàn thành 0×0 | `doneMat()` cho tỉ lệ 0 khi khung giấy bằng 0, không chia cho 0 (vòng 22 sửa chữ: PR #205 không vẽ gì khi khung bằng 0, nay bản nháp cũng vậy, mục 26, J-05); tranh hoàn thành mở từ giữa ra cả bức: 44×30 ở 360×400 (đúng chỗ dành cho tranh), 0×0 ở 360×360 vì khung truyện lấy hết chỗ; mọi số hữu hạn; 440×821 y như trước (tính từ `geom()` và `doneMat()` ở `957dd0a`, tranh Great Wave) |
| PR208H-03 | Đúng: mã ở `2558366` cho tên cầm ngang nhỏ tới 14 khi vẫn thiếu chỗ, không xét cửa sổ được miễn | Điểm 40 và mục 21 ghi: mã của PR #205 cho tên cầm ngang tới 14 khi vẫn thiếu chỗ, không xét cửa sổ; câu trả lời trong chat ghi ở 8075652330 câu 1 và 2 (PR205G-01): mức 35% không tính thanh của máy; ở cửa sổ cầm ngang trên 35%, bàn ở sàn 40% và khe đã khép, hai tên Hokusai được 14 tới 16, vẫn hiện đủ; cửa sổ dọc trên 35% vẫn đủ từ 17. Bản nháp giữ 17 |
| PR208H-04 | Đúng: 305×412, một phần ba màn 412×915, cao hơn rộng | Mục 21 sửa câu đó và ghi bản nháp làm gì ở 305×412 |
| PR208H-05 | Đúng: 8066432367 câu 1 tả luật khung trống như ở `996fe3b` (bàn bằng 0 và tên thiếu chỗ); hai luật lấy từ `2558366` (vùng tên dừng trên hàng nút; khe 13 còn 6) chưa có quyết cho #208 | Mục 21 ghi căn cứ: câu trả lời trong chat ghi ở 8075652330 câu 5, làm như #205, gồm cả hai luật theo `2558366`. Bản nháp đã làm như vậy từ vòng 20, mã không đổi |
| PR208H-06 | Đúng: ở 360×400 với tên ngắn, khối tên từ 10 thành 13 tính từ đỉnh khung game | Mục 21 và bảng kiểm vòng 20 ghi thêm, kèm lý do (phép tính `portraitNameDrop` của PR #205) |
| PR208H-07 | Đúng: chú thích ở `fitNameL()` còn ghi 12 | Ghi 14 nhìn thấy (12 tới `996fe3b`) |
| PR208H-08 | Đúng: mục 5 điểm 4 và cột bản dựng của câu 9 ở mục 11 còn ghi Settings trong hộp Restart | Ghi Settings là dòng thứ tư của menu ba gạch ở hai chỗ đó, ở mục 8 và ở điểm 14 |

Bản soát ghi thêm: thông điệp commit `c880864` có dòng đồng tác giả chung; người gộp bỏ dòng đó khi viết thông điệp squash.

Hai câu hỏi của bản soát và quyết về PR205G-01 mà PR208H-03 chờ có câu trả lời trong chat điều phối, ghi ở issue
#2, 8075652330: quầng sáng ấm đứng yên sau mỗi tranh đã mở (lớp `.pool`) giữ nguyên (câu 6; SHELF-VIS-1
không nói tới lớp này, mục 23); cửa sổ nhỏ của #208 làm theo #205 (câu 5, PR208H-05); mức 35% của PR #205 không tính thanh của
máy, và ở cửa sổ cầm ngang trên 35% hai tên Hokusai được 14 tới 16 nhìn thấy khi bàn ở sàn 40% và khe đã khép (câu 1 và 2,
PR205G-01, PR208H-03; bản nháp vẫn giữ 17). Lời trong chat, chưa phải §0 và chưa phải lời cho gộp. Các chỗ lệch SHELF-VIS-1
(điểm 41) vẫn chờ §0 của Paul; mười một chỗ khác giữa #208 và #205 quyết khi dựng #208 vào game.

Sau bản soát, PR #205 lên head `c57fae4`, `e0a18d4`, `1aba519` và `4c83326`; cách xếp màn vẫn y như `2558366`, các head đó chỉ đổi
erratum, chú thích, phép thử và tài liệu (mục 21). Bản ở vòng này dẫn PR #205 ở head `4c83326`.

### Kiểm trên bản cuối (vòng 21)

Chạy trên bản sẽ đẩy, bằng WebKitGTK trên máy tính của bên dựng (không phải iPhone hay máy Android thật), hai luồng song song.
Mỗi lượt máy bận làm hỏng được chạy lại một mình, ghi ở cột kết quả. Nhật ký nằm ngoài repo.

| Phép thử | Kết quả |
|---|---|
| Màn hoàn thành khi bàn bằng 0 (PR208H-02), gọi `doneMat()` và mở màn hoàn thành ở 360×400, 360×360 và 440×821, so với `c880864` (tính từ `geom()` và `doneMat()` ở `c880864` và `957dd0a`, tranh Great Wave) | ở `c880864`: tỉ lệ Infinity ở 360×400 và NaN ở 360×360; bản này: mọi số hữu hạn; 360×400 tranh hoàn thành 44×30, đúng chỗ 44×30 dành cho tranh; 360×360 0×0 vì chỗ dành cho tranh bằng 0 (khung truyện lấy hết chỗ); 440×821 y như `c880864` |
| Tranh tự sáng (`t37_glow`), 13 cỡ và trường hợp, Reduce Motion ở hai cỡ, còn một bức, không còn bức nào | 17 trên 17 đạt ngay, 0 lỗi script. Mỗi lượt thường chọn 3 bức, không bức nào trùng bức trước; Reduce Motion: bức đầu sáng 97 và 88 ms sau khi tường dựng lại; còn một bức: 1 bức; không còn bức nào: 0; sau khi chạm một tranh mở, 6,5 giây không bức nào được chọn thêm |
| Cửa sổ chia đôi và thấp (`t18_split`), 15 cửa sổ × 5 tên × 2 nền | mọi ô y như vòng 20 |
| Phép thử của bản soát độc lập (`t34_end`, `t34_d1`), sáng và tối | 98 lượt, 0 lỗi script; 3 lượt (430×932 sáng, 440×767 tối, 375×667 tối) nhìn lúc lớp mờ ở chân khung còn đang tan sau Skip; chạy lại một mình hai lần mỗi lượt: đạt |
| `run7` (điện thoại) | 193 lượt (số lượt `run7.sh` gọi), 0 lỗi script; chỗ khác vòng 20 chỉ là số đo theo thời gian (gợi ý ở 0,6 giây, cuộn và huy hiệu khi đang chạy) |
| `run29`, `run30` (máy tính bảng dọc, ngang) | 102 trên 102 lượt in kết quả, 0 lỗi script |
| Màn hoàn thành (`t15_done`) | 86 trên 86; điện thoại y như vòng 20; máy tính bảng: một lượt tên dài nền tối 1280×800 nhìn lúc tranh còn đang lớn (639×447), chạy lại một mình hai lần: 639×437 như vòng 20 |
| Menu, Restart, Settings, hộp hỏi (`t6_restart`, `t9_settings`, `t33_box`) | 36 lượt; 2 lượt (Settings 800×1280 sáng, Restart 800×1280 tối) không in gì khi máy bận, chạy lại một mình: in đủ và đạt |
| Sàn của bàn (`t14_floor`), cỡ chữ (`t15_names`), biển tên phòng (`t31_sign`), khung truyện cầm ngang (`t32_fit`) | 15, 20, 22 và 5 lượt, 0 lỗi script; `t15_names` y như vòng 20; `t31_sign` y như vòng 20 trừ vị trí ngang của chữ khi phòng còn đang trượt vào; `t32_fit`: chữ, tên và độ cuộn y như vòng 20; cỡ tranh ở 960×600 đổi giữa 544 và 489 tuỳ lúc nhìn, ở vòng 20 cũng vậy, và 1024×768 chạy lại một mình hai lần: 593 như vòng 20 |
| Mảnh đang bay khi mở menu hoặc xoay máy (`midmove`), xoay máy (`rot`, `rotgame`, và riêng màn hoàn thành của `rot.sh`, chạy bằng một script tạm ngoài repo) | 24 trên 24 lượt ghép đủ 16 mảnh, kể cả 6 lượt đặt theo đồng hồ cố định; xoay máy y như vòng 20; riêng màn hoàn thành của `rot.sh` 6 trên 6 sạch |
| Hint và Skip chờ trang (`t7_wait`), ảnh màn chính về trễ (`t36_late`), logo mở đầu (`run27_intro`) | 18 trên 18 (chỉ thời gian chờ khác), 8 trên 8, logo: mọi trường hợp y như vòng 20 |
| Cây gộp với `main` (`082434b3`) | không xung đột; trên cây gộp, `docs/proposals/` giống từng byte với commit, và ngoài `docs/proposals/` không tệp nào khác `main` |
| CI | xem mô tả PR (chạy sau khi đẩy) |

## 26. Bản soát `957dd0a` của phòng Game design và vòng 22 (issue #2, comment 8078602530, 26/12/2026)

Phòng Game design soát head `957dd0a`, chỉ đọc: CHỈNH (nhẹ), 8 điểm, J-01 tới J-08. Bản soát ghi PR208H-02 và H-04 tới 08
đã sửa, quyết 5 và 6 của 8075652330 ghi đúng. Không phải §0, không phải lời cho gộp. Bên dựng kiểm từng điểm trên tệp ở
`957dd0a`: cả tám điểm đúng, với hai chỗ khác bản soát ghi ở cột kiểm (J-01 về T5, J-08 về `tools/splsrv.py`).

| Điểm | Kiểm ở `957dd0a` | Đã sửa |
|---|---|---|
| J-01 | Đúng: điểm 41 chỉ ghi hai chỗ đầu trái §0.1; ba chỗ sau (T4 bỏ lớp 40% trong lượt sáng, T4 chỉ có đĩa khoá trong lượt sáng, T5 không bao giờ có đĩa) cũng trái §0.1. Khác bản soát một chỗ: T5 trái §0.1 mục 1 và mục 2 (ổ khoá đè trên), không phải mục 4, vì T5 vẫn giữ lớp 40% | Điểm 41 ghi cả năm chỗ trái §0.1 và nêu mục 1, 2, 4 cho từng chỗ; các số của đĩa ghi là §2.1, theo đề xuất ở §0.2 mục 5; đoạn vòng 21 ở đầu tài liệu và dòng PR208H-01 ở mục 25 ghi theo |
| J-02 | Đúng: mục 21 còn ghi PR #205 cho tên xuống 14 chỉ ở cửa sổ được miễn | Ghi: từ `2558366` tên xuống 14 khi bàn đã ở sàn 40% và khe đã khép, mã không xét cửa sổ; erratum ở `4c83326` cho phép điều đó ở cửa sổ được miễn (luật 1 và 2) và ở cửa sổ cầm ngang trên 35% (luật 3, 8075652330 câu 2; từ `d86548f` chỉ cho hai tên Hokusai) |
| J-03 | Đúng: câu về phép đo "mở được là rõ thật" ở mục 23 đọc như đúng cho cả tường, trong khi lớp .42 trên tranh mở chưa chơi làm sai phép đo đó; quầng là `radial-gradient` hình bầu dục (`css/app.css`, lớp `.pool`), không tròn | Mục 23 ghi quầng không làm sai phép đo, còn lớp .42 thì có (điểm 41), và quầng là gradient hình bầu dục |
| J-04 | Đúng: các dòng thêm ở vòng 21 trích câu trả lời và giờ của nó, mà 8075652330 không ghi | Bỏ câu trích và giờ ở tám chỗ của tài liệu và hai chú thích của `js/app.js`; chỉ dẫn 8075652330, câu trả lời trong chat điều phối |
| J-05 | Đúng: PR #205 ở `4c83326` không vẽ gì khi khung bằng 0 (`VintageBoardPainter.paint` thoát ngay khi khung rộng 0); bản nháp vẽ cả bức tranh nhỏ (44×30 ở 360×400) | Theo câu trả lời trong chat điều phối (ghi ở issue #2, 8079232870): bàn bằng 0 thì màn hoàn thành không vẽ tranh nào, chỉ có khung truyện (`finish()`); `doneMat()` vẫn cho tỉ lệ 0, không chia cho 0. Ở 360×400 và 360×360 không còn tranh; 440×821 và 1280×800 như cũ (`t41_zero.js`) |
| J-06 | Đúng: điểm 13 ghi T8 hiện dấu cáo, nhưng bản nháp vẽ mọi Masterpiece là ô đen có "?", kể cả khi đã giải (`buildWall`); T9 không được nhắc | Điểm 13 tách tranh thường đã giải (T3) khỏi Masterpiece đã giải (T8, T9) và ghi đúng cách bản nháp vẽ; dữ liệu nháp không có Masterpiece đã giải |
| J-07 | Đúng, tái hiện được trên trang ở `957dd0a` (`t41_zero.js`): ở 360×360 và 360×400 (ô bằng 0), mỗi lần chạm đặt mảnh ném `TypeError` ở `fly.animate` (thời gian bay không phải số), mảnh không đáp, ván không tới màn hoàn thành | `place()`: ô bằng 0 thì mảnh đáp ngay, không bay. Nay đặt hết mảnh còn lại thì tới màn hoàn thành ở 360×360, 360×400, 440×821 và 1280×800, không lỗi script |
| J-08 | `tools/splsrv.py` dòng 2: chữ bị bắt là tên bộ mã âm thanh của tệp WebM, không phải tên model. `NHAN-DIEN-PAPERFOX/RA-KHAC-BIET-2026-12-23.md` dòng 147: đúng, có tên model | `splsrv.py`: ghi "a WebM copy". `RA-KHAC-BIET-2026-12-23.md` là tài liệu nhận diện của Paul, giữ nguyên văn theo 8058699930; bên dựng không sửa, chờ chủ tài liệu quyết |

Hai câu hỏi của bản soát có câu trả lời trong chat điều phối (ghi ở issue #2, 8079232870): màn hoàn thành khi bàn bằng 0 làm theo #205, không vẽ
tranh (Q4); câu trả lời ghi ở 8075652330 có trong chat, và tài liệu chỉ dẫn 8075652330, không trích câu (Q3). Lời trong chat,
chưa phải §0 và chưa phải lời cho gộp. Các chỗ lệch SHELF-VIS-1 (điểm 41) vẫn chờ §0 của Paul. Ghi nhận 8079232870 còn để
người dùng quyết vài điểm của PR #205; một điểm là có bỏ khung giấy trống 12×12 ở màn chơi cầm ngang khi bàn bằng 0 hay không.
Bản nháp không dựng điện thoại cầm ngang (màn chơi cầm ngang chỉ có ở máy tính bảng, mục 21), nên điểm đó chưa chạm bản nháp.

### Ba lỗi trên máy thử game (26/12)

Chạy `957dd0a` trên máy thử game thấy ba lỗi của bản nháp (thông điệp `274129b`; đầu ba phép thử ở cột cuối; 8084332988). PR #205 ở `4c83326`
không có lỗi 1 và lỗi 3 (khung truyện luôn chừa chỗ cuộn, `vintage_story_panel.dart` dòng 706; đồng hồ dừng khi app chạy nền, `ClockHold.lifecycle` trong `vintage_play_clock.dart`) và không dựng màn xem tranh (tới `4c83326`, `lib/` của PR #205 chỉ có màn chơi: `lib/features/vintage_play/`, bảng màu `lib/theme/vintage_palette.dart` và chỗ mở màn trong `lib/app.dart`).

| Lỗi | Chỗ hỏng | Đã sửa | Phép thử |
|---|---|---|---|
| 1. Màn hoàn thành: kéo truyện tới cuối mà Time played và ba nút không hiện; chỉ Skip mở được, ở 11 trên 41 cỡ (chú thích `storyAgain()` trong `js/app.js`) | `storyOpen()` chừa khoảng cuộn theo `scrollHeight`, mà truyện ngắn hơn khung thì `scrollHeight` vẫn bằng khung: phép đo ra 0, phần chừa thiếu, không còn gì để cuộn nên không có lúc "đọc hết". Đo một lần lúc mở nên phông và cỡ tên về sau cũng làm lệch | Đo chân của chính chữ thay cho `scrollHeight`, nên truyện ngắn cũng được chừa đủ 60 để cuộn, như PR #205 luôn chừa chỗ cuộn; đo lại khi chữ, khung hay phông đổi (`ResizeObserver`, `document.fonts.ready`); lúc khung truyện sẵn sàng mà đã ở cuối thì hiện luôn. Skip vẫn hiện từ đầu | `t40_read.js` |
| 2. Màn xem tranh: ở màn thấp (iPhone SE, Galaxy Z Fold8 và iPhone Duo lúc gập, Galaxy S26 và máy gập mở trong trình duyệt), Jigsaw và Words nằm dưới mép màn, không dấu nào báo phải kéo | tranh cộng thẻ ghi chú (tên, tác giả, truyện, cỡ lưới, hai nút) cao hơn màn | Cỡ lưới, Jigsaw và Words vào chung một dải (`.v-go`). Khi thẻ dài quá màn, dải đứng ở đáy màn (`position: sticky`), sát mép nên không chữ nào lộ dưới hai nút; truyện cuộn dưới dải, mép trên của dải mờ dần để báo chữ còn tiếp. Tranh giữ nguyên cỡ ở mọi màn. Ở màn đủ cao dải đứng đúng chỗ cũ, cùng nền và giấy của thẻ (giấy đặt khớp với giấy của thẻ), nên không gì đổi: 440×821 đo y như `957dd0a` | `t38_keys.js` |
| 3. Time played vẫn đếm khi rời game về Home | đồng hồ chỉ lấy giờ xong trừ giờ bắt đầu | Đồng hồ dừng khi trang chạy nền và khi một màn khác của bản nháp đứng trước, chạy lại sau đó; phần dừng được trừ ra (`visibilitychange`, `clockRun()`). PR #205 dừng đồng hồ cả khi menu mở (`AssemblyClock`, giữ `menu`); bản nháp chưa dừng khi menu mở (vòng 23 dừng cả khi menu mở, mục 27) | `t39_clock.js` |

Ba phép thử mới bắt được cả ba lỗi trên `957dd0a` (lỗi 1: 11 trên 11 bức ở iPad mini ngang trong trình duyệt; lỗi 2: dải
không có, hai nút ngoài màn; lỗi 3: 0:09 cho chừng 4 giây trong màn và 5 giây ở nền) và đạt trên bản này. Thêm
`t41_zero.js` cho J-07 và J-05: ở cửa sổ có bàn bằng 0, đặt hết mảnh thì tới màn hoàn thành, không lỗi script, không vẽ tranh.

### Kiểm trên bản cuối (vòng 22)

Chạy trên bản sẽ đẩy, bằng WebKitGTK trên máy tính của bên dựng (không phải iPhone hay máy Android thật), hai luồng cũ và
một luồng cho bốn phép thử mới, song song; máy chạy thử khởi động lại giữa chừng và phần còn lại được chạy tiếp. Mỗi lượt
máy bận làm hỏng được chạy lại một mình, ghi ở cột kết quả. Nhật ký nằm ngoài repo.

| Phép thử | Kết quả |
|---|---|
| Ba lỗi máy thử và J-07, J-05: `t38_keys` (13 cỡ × 4 bức, sáng và tối, ba lần nhìn mỗi lượt), `t39_clock` (4 cỡ), `t40_read` (14 cỡ của máy thử × 11 bức, sáng và tối), `t41_zero` (4 cỡ) | `t38_keys`: 156 trên 156 lần nhìn có ô cỡ lưới và hai nút trong màn; khi thẻ dài quá màn, dải xuống sát mép; 440×821 y như `957dd0a`. `t39_clock`: 4 trên 4, giờ chơi không tính 5 giây ở nền. `t40_read`: 154 trên 154 lượt ở 14 cỡ của máy thử: 39 lượt chữ cùng phần cuối vừa khung nên phần cuối tự hiện, Skip không có; 115 lượt có Skip từ đầu và hiện Time played cùng ba nút khi đọc hết (chậm nhất 4,6 giây sau cú cuộn cuối, khi máy bận). `t41_zero`: 4 trên 4; ở 360×360 và 360×400 tới màn hoàn thành, không lỗi, không vẽ tranh; 440×821 và 1280×800 vẽ tranh như cũ |
| Tranh tự sáng (`t37_glow`), 17 cỡ và trường hợp | 16 đạt ngay, 0 lỗi script; 1 lượt (800×1280 nền tối, chưa mua gói) báo lỗi khi máy bận, chạy lại một mình: đạt |
| Cửa sổ chia đôi và thấp (`t18_split`), 15 cửa sổ × 2 nền | mọi ô y như vòng 21 |
| Phép thử của bản soát độc lập (`t34_end`, `t34_d1`), sáng và tối | 98 lượt, 0 lỗi script; 3 lượt nền tối lỡ khi máy bận (800×1280 chưa tới màn hoàn thành trong 9 giây, 1280×800 chạm đúp Back to Home, 440×767 lớp mờ sau Skip), chạy lại một mình hai lần mỗi lượt: đạt |
| `run7` (điện thoại) | 193 lượt (số lượt `run7.sh` gọi), 0 lỗi script; chỗ khác vòng 21 là số đo theo lúc nhìn khi máy bận (độ cuộn, huy hiệu đang bay, màn chưa mở xong, lượt không in gì); 7 lượt chạy lại một mình (Restart, Settings sáng và tối, hai lượt tên trên màn chơi, hai lượt cuộn sau Skip): y như vòng 21 |
| `run29`, `run30` (máy tính bảng dọc, ngang) | 102 lượt, 0 lỗi script; chỗ khác vòng 21 là huy hiệu đang bay và độ cuộn lúc nhìn; tên dài cầm ngang 1280×800 chạy lại một mình hai lần: y như vòng 21 |
| Màn hoàn thành (`t15_done`) | điện thoại 56 trên 56 y như vòng 21; máy tính bảng 28, 2 lượt tên dài nhìn lúc tranh còn đang lớn |
| Menu, Restart, Settings, hộp hỏi (`t6_restart`, `t9_settings`, `t33_box`) | 36 lượt; 9 lượt không in gì khi máy bận, chạy lại một mình: y như vòng 21 |
| Sàn của bàn (`t14_floor`), cỡ chữ (`t15_names`), biển tên phòng (`t31_sign`), khung truyện cầm ngang (`t32_fit`) | 15, 20, 22 và 5 lượt, 0 lỗi script; `t15_names` y như vòng 21; `t14_floor`: vài lượt chưa mở được màn chơi trong giờ chờ khi máy bận, chạy cùng lúc trên `957dd0a` cũng vậy; `t31_sign` chỉ khác vị trí ngang của chữ khi phòng còn đang trượt vào; `t32_fit`: chữ, tên và độ cuộn y như vòng 21, cỡ tranh đổi tuỳ lúc nhìn như ở vòng 21 |
| Mảnh đang bay khi mở menu hoặc xoay máy (`midmove`), xoay máy (`rot`, `rotgame`, và riêng màn hoàn thành của `rot.sh`, chạy bằng một script tạm ngoài repo) | 24 lượt; 2 lượt cầm ngang 1280×800 chưa ghép đủ trong giờ chờ khi máy bận, chạy lại một mình 6 trên 6 lượt cầm ngang ghép đủ 16 mảnh; `rot` và `rotgame` chạy lại một mình: sạch, y như vòng 21; riêng màn hoàn thành của `rot.sh` 12 trên 12 sạch |
| Hint và Skip chờ trang (`t7_wait`), ảnh màn chính về trễ (`t36_late`), logo mở đầu (`run27_intro`) | 18 trên 18, 8 trên 8, logo: mọi trường hợp như vòng 21 (chỉ tên lớp của màn lúc nhìn khác) |
| Cây gộp với `main` (`082434b3`) | không xung đột; trên cây gộp, `docs/proposals/` giống từng byte với commit, và ngoài `docs/proposals/` không tệp nào khác `main` |
| CI | xem mô tả PR (chạy sau khi đẩy) |

## 27. Năm chỗ đổi cỡ theo PR #205 (đợt 20 và 21; vòng 23 tới 25, 26/12/2026)

PR #205 lên head `64563a8`: đợt 20 của nó sửa theo bản soát 8078602274 và làm năm chỗ đổi cỡ người dùng chọn, cùng các quyết
sau đó (ghi ở issue #2: 8080221222; sáu trả lời ở 8080860426; A tới E ở 8081170422; mảnh hai bên mốc 600 ở 8081429069;
VINTAGE-PLAY.md mục 17.16). Đợt 21 của nó (`66b9e85`) sửa theo bản soát 8084920012 và hai câu trả lời
8084403456, 8085413655: khung truyện cầm ngang từ 360, cặp tranh và truyện không căn giữa, luật ô khay xếp sát, và mức 52%
(40% ở máy tính bảng lớn) thành mức khung truyện cầm dọc được giữ khi tranh còn chỗ to thêm (F-2; tranh đã hết bề ngang thì
khung truyện cao hơn mức đó, 8087733528 mục 1). Số 1,54 (tỉ lệ ô khay và mảnh) và sàn 52% của khung truyện có từ `ea2f9c0`,
40% của máy tính bảng lớn từ `5608dd4`; đợt 20 bỏ hai mức đó cho lớp máy gập và máy tính bảng, đợt 21 đưa lại thành `storyMost`.
Phần xếp màn của bản nháp theo đợt 21, đối chiếu tới `0a0a3cc`: từ
`66b9e85` tới đó `lib/features/vintage_play/vintage_layout.dart` chỉ đổi chú thích (so bằng diff; `c8eae75`, commit tài
liệu ngay sau đợt 21, không đổi tệp này). Lời trong chat, chưa phải §0 và chưa phải lời cho gộp; các chỗ lệch PLAY-1 ở
điểm 42.

"Máy gập và máy tính bảng" là cửa sổ có cạnh ngắn từ 600 (8081170422 D), cùng lớp bản nháp đã dùng: cầm dọc là `UP` (khung
của bản nháp rộng từ 600), cầm ngang là `LAND` (`sizeFrame()`). Bản nháp chỉ xếp cầm ngang ở lớp này; điện thoại cầm ngang
vẫn dùng bản dọc.

Mọi số trước và sau về bố cục trong mục này là số tính từ mã bố cục của bản nháp (`geom()`, `geomL()`; trên trang đọc qua `PF_G()`, khung game của bản nháp) ở `274129b` (trước vòng 23), `a141e0e` (vòng 23) và `ec3d041` (vòng 24); không số nào đo trên máy thật. Số của
PR #205 trong cột giữa là số của chính PR đó.

| Chỗ | PR #205 (đợt 20 ở `64563a8`, đợt 21 ở `66b9e85`) | Bản nháp |
|---|---|---|
| 1. Cột tên cầm ngang | 100 thay 128; hai bậc 96 và 62 cho cửa sổ hẹp giữ nguyên (8080860426 điểm 7) | `geomL()`: cột 100, hai bậc và các trần 280, 240, 311, 273 như PR #205 (đợt 21 giữ các trần). Bản nháp chỉ xếp cầm ngang khi cạnh ngắn từ 600, nên bậc 62 không bao giờ tới; bậc 96 tới ở cửa sổ ngang rộng 601 tới 644, và trần 280 giữ bàn vuông ở 280 từ 641 tới 645 rộng. Bản soát PR #205 ở `64563a8` (8084920012, mục 1) đề nghị bỏ các trần; người dùng chọn giữ trần như ở `64563a8` (câu trả lời trong chat 26/12, ghi ở 8085413655 mục 4), vì cho bàn lấy hết bề ngang thì nhiều tên tranh nhỏ đi và dòng chủ đề bị cắt ở 640×360 và 667×375 (lý do bên dựng nêu, ghi ở 8085413655 mục 4). Chỗ cần đo cho cả hai PR: nếu chỉ bỏ con số trần mà giữ bậc, bàn vuông của bản nháp là 281, 282, 283 ở cửa sổ rộng 642, 643, 644 rồi 280 ở 645 (cao 600 tới 643), tức nhỏ đi khi cửa sổ rộng ra; giữ trần thì bàn đứng ở 280 và không nhỏ đi ở cỡ nào (quét bằng công thức của `geomL()` ở `a141e0e`, không tên dài: mọi cửa sổ ngang rộng tới 1799, cao 600 tới 1399, bốn tỉ lệ bàn) |
| 2 và 5. Mảnh khay cầm dọc khi chiều cao ghìm bàn | mảnh nhỏ lại vừa đủ cho bàn lấy hết bề ngang (tranh dọc tính như tranh vuông), không dưới `min(80, max(48, làm tròn lên 0,75 × cỡ thường))`; bàn đã rộng hết màn thì mảnh giữ cỡ (8081170422 C, E; 8081429069) | `geom()`: cùng công thức với `_portrait` (`trayRoom`, `slotCore`, `leastCore`, `fitCore`). Áp cho cả điện thoại thấp |
| 3. Cầm ngang, cạnh ngắn từ 600, ghép xong | đợt 20: ô tranh `p` = max(nửa bề ngang trừ 60 và 13, min(khung giấy lúc chơi, bề ngang − 60 − 13 − 360)): tranh không nhỏ hơn khung giấy lúc chơi khi khung truyện còn 360 (8080860426 điểm 4 và 8; 8081170422 D). Đợt 21: `p` = min(max(nửa, khung giấy lúc chơi), bề ngang − 60 − 13 − 360), khung truyện luôn từ 360, cặp không căn giữa (`extra` 0) | `geomL()`: công thức của đợt 21. Vòng 23 làm khung truyện từ 360 (bản soát 8084920012 mục 2): 700×640 khung truyện 300 → 360; 800×640: 350 → 360. Vòng 24 bỏ phần căn giữa còn lại, nên ở cửa sổ ngang rất rộng khung truyện lấy phần còn lại (tính từ `geomL()` ở `a141e0e` và `ec3d041`): 1400×640 khung truyện 585 → 715 và tranh ngang 697 → 632 rộng; 1600×700: 645 → 855. 1280×800, 960×600, 841×673 và 700×640 không đổi |
| 4. Cầm dọc, cạnh ngắn từ 600, ghép xong | đợt 20: khung truyện = max(300, chiều cao − 12 − khung giấy lúc chơi); bỏ 40% của máy tính bảng lớn và 52% cho lớp này; điện thoại giữ 52%, sàn 300 (8081170422 B; 8080860426 điểm 5). Đợt 21 đặt lại 52% và 40% làm mức khung truyện được giữ khi tranh còn chỗ to thêm (dòng F-2) | `geom()`: cùng công thức, với mức ở dòng F-2 |
| Tranh không nhỏ hơn trước (F-2) | ở cửa sổ dọc thấp từ 600, riêng luật khung giấy làm tranh ghép xong nhỏ hơn trước; đợt 21: khung truyện ít nhất max(300, min(chiều cao − 12 − khung giấy lúc chơi, phần chiều cao làm tròn: 52%, hay 40% ở máy tính bảng lớn)): tranh to bằng khung giấy, hoặc bằng phần mức đó để lại, lấy cái to hơn (`_portrait` ở `66b9e85`: `storyMost` ở dòng 1275, mới từ đợt 21, và `storyMin` lấy min với nó; ở `64563a8` chưa có `storyMost`, còn `storyMin` (dòng 1226 tới 1230) là max(300, chiều cao − 12 − khung giấy lúc chơi) khi cạnh ngắn từ 600 và max(300, 52%) ở điện thoại; sàn 52% đó có từ `ea2f9c0` (dòng 556, khi ấy cho mọi máy), 40% của máy tính bảng lớn từ `5608dd4`, và VINTAGE-PLAY ở `64563a8` ghi "Bỏ hẳn 40% và 52% cho lớp này") | `geom()`: cùng công thức (`most`, 40% khi `BIGU`; vòng 23 dùng 52% cho mọi máy, vòng 24 thêm 40% của máy tính bảng lớn như đợt 21; ở 768×1024, 800×1280 và 1024×1366 với sáu bức (tính từ `geom()` ở `a141e0e` và `ec3d041`), tranh và khung truyện không đổi). Ở 640×700, tranh Great Wave: trước vòng này khung truyện 334 (52%); riêng luật khung giấy thì tranh chỉ cao bằng khung giấy 253 và khung truyện 377; nay khung truyện giữ 334, tranh như trước |
| Khay xếp sát (câu trả lời trong chat 26/12, ghi ở 8084403456; câu trả lời thứ hai cùng ngày, ghi ở 8085413655 mục 5; Paul nhận trong chat, 8086189333 điểm 6) | ô xếp sát ở mọi chỗ mảnh nhỏ hơn một phần ba khay: `thirds = floor((inner − 12) / 3)`, `thirdCore = floor(thirds / 1,54)` không trần, ô = `core < thirdCore ? min(thirds, ceil(core × 1,54)) : thirds`. Vậy ô xếp sát cả khi mảnh nhỏ lại vì chiều cao ghìm bàn lẫn khi mảnh dừng ở trần 120 trên máy tính bảng cầm dọc; bàn và cỡ mảnh không đổi; chỗ mảnh lấp đủ một phần ba thì giữ ba ô (luật ba phần của đợt 21, `66b9e85` dòng 973 tới 976, không có ở `64563a8`; tỉ lệ 1,54 giữa ô và mảnh có từ `ea2f9c0`, dòng 485 và 486) | `geom()`: cùng luật (`thirdCore`). Máy gập 673×841: ô 204 xuống 124, khay thấy gần 5 mảnh; 768×1024: 235 xuống 124; 800×1280: 246 xuống 185 (mảnh 120, khay thấy hơn bốn mảnh); 1200×1958 (khung 1200×1920): 379 xuống 185; giữ ba ô ở 440×821 (107), 360×838 (99) và 600×1438 (khung 600×1400, 179). Lệch số với PR #205 ở máy 412×915 (trang nháp mở ở cửa sổ 412×953, vì trang trừ 38 cho thanh của nó): PR #205 cho 117 (`vintage_layout.dart` dòng 938 và 939 ở `66b9e85`), bản nháp 107, vì khung điện thoại của bản nháp rộng tối đa 384 (khung 384×915; dưới 600 px game là cột 384, `js/app.js` dòng 1311); luật giống nhau |
| Bàn không vuông cầm ngang (H-01) | lấy hết chiều cao, bề ngang không nhỏ lại khi cửa sổ rộng ra: `max(room − 100, max(min(room − 96, 311), min(room − 62, 273)))` | `geomL()`: cùng công thức |
| Tên ở sàn cầm ngang (H-02) | khe quanh khung giấy đã khép thì tên giữ cỡ nhỏ nhất, không vẽ to hơn vào chỗ khe để lại (`atFloor`) | `fitNameL()`: khe đã khép thì tên bắt đầu ở 17 thay 25 |
| Bàn bằng 0 cầm ngang (8079404084 câu 4) | không vẽ khung giấy | không áp: bản nháp không xếp cầm ngang ở cửa sổ đủ nhỏ để bàn bằng 0 |

**1280×800 và các máy tính bảng lớn cầm ngang.** Khung truyện hẹp lại, nên truyện chữ 21 phải cuộn ở nhiều tranh ngang (`t32_fit.js`); Skip
có từ đầu, mũi tên báo còn chữ, đọc hết thì giờ chơi và ba nút hiện (lỗi 1 của mục 26 đã sửa cách đo). Người dùng chọn giữ
tranh to cho PR #205 (8080860426 điểm 8: giữ tranh to hay hiện hết truyện, người dùng chọn tranh to, truyện dài thì cuộn).
Đưa lựa chọn đó vào bản nháp là một cách đọc, chưa phải lời người dùng cho #208.

**Đồng hồ giờ chơi.** Như `AssemblyClock` của PR #205 ở `0a0a3cc` (`ClockHold.menu`), đồng hồ nay dừng khi hộp menu của màn chơi mở, ở cả
ba danh sách của hộp (menu, câu hỏi Restart, Settings), và chạy lại khi hộp đóng; phần dừng được trừ ra (`clockRun()`, gọi
từ `playBox()` và `closeMenus()`). Phép thử mới `t42_menuclock.js`: mở hộp, sang Settings, đóng bằng Done sau chừng 4 giây,
rồi đặt hết mảnh; giờ chơi phải bằng thời gian hộp đóng. Trên `274129b` phép thử báo lỗi (0:08 và 0:09 cho chừng 4 giây hộp
đóng), trên bản này đạt (0:04 và 0:05).

**Số trước và sau** (khung game của bản nháp: cửa sổ trừ 38 px thanh của trang nháp, không thanh của máy; trước là
`274129b`, sau là vòng 23 (`a141e0e`); Great Wave là `landscapes_1_13`, bàn vuông, cả bức rộng 1,46; Zodiac là bản đồ chiêm tinh của
Hans Baldung, bàn dọc 0,77; "tranh ghép xong" tính theo cả bức trong khung giấy):

| Cửa sổ | Tranh | Bàn | Mảnh khay | Tranh ghép xong | Khung truyện |
|---|---|---|---|---|---|
| 673×841 (máy gập mở, dọc) | Great Wave | 321 → 382 | 120 → 80 | 513×351 → 559×382 | 657×407 → 657×377 |
| 673×841 | Zodiac | 267×346 → 314×407 | 120 → 80 | 269×348 → 312×404 | 657×407 → 657×352 |
| 841×673 (máy gập mở, ngang) | Great Wave | 436 → 460 | 56 | 418×286 → 429×293 | 370×370 → 360×380 |
| 841×673 | Zodiac | 436×563 → 464×600 | 56 | 418×541 → 429×555 | 370×370 → 360×380 |
| 768×1024 (dọc) | Great Wave | 529 → 590 | 120 → 80 | 735×503 → 737×504 | 752×440 |
| 768×1024 | Zodiac | 408×529 → 456×590 | 120 → 80 | 427×552 → 453×587 | 752×386 → 752×352 |
| 800×1280 (dọc) | Great Wave | 772 | 120 | 772×528 | 784×674 |
| 800×1280 | Zodiac | 600×777 | 120 | 546×707 → 598×774 | 784×489 → 784×421 |
| 1024×768 (ngang) | Great Wave | 581 → 605 | 69 | 510×349 → 611×418 | 462×712 → 360×712 |
| 1024×768 | Zodiac | 541×700 | 69 | 510×659 → 541×700 | 462×712 → 370×712 |
| 1280×800 (ngang) | Great Wave | 732 | 90 | 639×437 → 792×542 | 590×744 → 435×744 |
| 1280×800 | Zodiac | 565×732 | 90 | 566×732 | 590×744 |

Ở 800×1280 bàn đã rộng hết màn nên mảnh giữ 120, còn ô khay xếp sát 246 → 185 theo câu trả lời thứ hai; tranh ngang
bị bề ngang giữ nên ghép xong không to hơn, chỉ tranh dọc to lên. Ở 1280×800 tranh dọc hẹp hơn nửa màn nên không đổi. Điện thoại (màn chơi, Great Wave): 440×821 (khung
384×783) không đổi; 360×838 không đổi; 375×667 bàn 192 → 217, mảnh 67 → 51; 360×678 bàn 190 → 215, mảnh 64 → 48; 440×767
(khung 384×729 của A23) bàn 289 → 295, mảnh 69 → 65; 320×606 bàn 132 → 143, mảnh 55 → 48.

**Bản soát `274129b` (issue #2, 8084332988): CHỈNH, chỉ phần tài liệu.** J-01, J-02, J-03, J-05, J-06 và J-07 đạt. Vòng này
sửa ba điểm trong tệp của bản nháp: hai chỗ ở phần mở đầu và mục 13 còn dẫn một câu trả lời ngắn trong chat làm nguồn, nay dẫn bản
ghi 7992814437, và dòng PR208D-05 ở mục 21 ghi rõ câu đó không còn được dùng làm nguồn (J-04); bỏ múi giờ của người dùng ở ba
chỗ (mục 11, mục 21, mục 23); chú thích của `t39_clock.js` (và `t42_menuclock.js`) nay ghi rõ phép thử không lưu gì, còn trang
vẫn ghi khoá `pf-home-turn` như mọi lần mở. Hai điểm trong hai tệp nhận diện (`RA-KHAC-BIET-2026-12-23.md` dòng 17, 75, 140 và
147; `BAO-CAO-GIAO-DIEN-MOI-CHO-DUET.md` dòng 2 và mục 1) không sửa: câu trả lời trong chat ngày 26/12 (ghi ở 8084566678) là giữ
nguyên văn cả hai tệp, như từ trước (8058699930), và giữ cả tên máy ở mục 26. Ghi chú ở mục 21 (bộ tài liệu nhận diện) nay ghi rõ: hai tệp là
bản ghi có ngày, các chữ đã duyệt hay đã chốt trong đó là lời trong chat, chưa phải §0, và trên head của PR này chưa có §0 nào.

**Màn xem tranh ở máy thấp.** Một chỗ nhỏ trên `274129b`: ở iPhone SE, máy gập lúc gập và cửa sổ thấp, màn xem tranh mở ra với một dòng
truyện mờ nằm sát chữ GRID SIZE. Lớp mờ ở đỉnh dải nay hết sau 8 px thay vì 18 (nền và giấy của dải), nên 10 px trên chữ GRID
SIZE luôn là giấy trống và chữ mờ không bao giờ chạm nhãn (`css/app.css`, `.v-go`). Cỡ dải, chỗ của hai nút và cỡ tranh không
đổi. Đã chụp lại bằng `tools/shot.py` ở 375×650 (dòng mờ chạm
nhãn trên `274129b`, nay nằm dưới phần giấy trống), 375×630 (tiêu đề THE STORY), 375×647, 360×676 và 412×640.

Ảnh trước và sau (máy gập dọc và ngang, máy tính bảng dọc và ngang; màn chơi và màn hoàn thành; màn xem tranh ở 375×650) nằm
trong thư mục dự án, không trong repo.

### Kiểm trên bản cuối (vòng 23)

Chạy trên bản sẽ đẩy, bằng WebKitGTK trên máy tính của bên dựng (không phải iPhone hay máy Android thật), ba luồng song song. Mã đổi hai lần trong lúc chạy (khay xếp sát theo câu trả lời thứ hai, và một bản thử bỏ trần bàn cầm ngang trong chừng 4 phút rồi trả lại); mọi lượt chạm phần đổi đã chạy lại trên mã cuối, và trong 4 phút đó không lượt cầm ngang nào chạy. Mỗi lượt máy bận làm hỏng được chạy lại một mình, ghi ở cột kết quả. Nhật ký nằm ngoài repo.

| Phép thử | Kết quả |
|---|---|
| Phép thử mới và của vòng trước: `t42_menuclock` (6 cỡ), `t39_clock` (4 cỡ), `t41_zero` (4 cỡ), `t38_keys` (13 cỡ × 4 bức), `t40_read` (14 cỡ × 11 bức) | 0 lỗi script; `t42_menuclock`: giờ chơi không tính lúc hộp menu mở, cả 6 cỡ (và 673×841, 800×1280 chạy lại trên khay mới); `t39_clock` 4 trên 4; `t41_zero` 4 trên 4 tới màn hoàn thành, không lỗi; `t38_keys` không lỗi nào; `t40_read` 154 trên 154 hiện giờ chơi và ba nút khi đọc xong |
| Tranh tự sáng (`t37_glow`), 17 cỡ và trường hợp | 16 đạt ngay; 800×1280 nền tối báo lỗi khi máy bận, chạy lại một mình: đạt |
| Cửa sổ chia đôi và thấp (`t18_split`), 15 cửa sổ × 2 nền | khác vòng 22 đúng chỗ đã đổi: điện thoại thấp bàn to hơn (440×538: 121 → 147), 1024×700 cột tên 100 (bàn 581 → 609); tên vẫn nguyên, không chạm |
| Phép thử của bản soát độc lập (`t34_end`, `t34_d1`), sáng và tối | 98 lượt, 0 lỗi script; 2 lượt lỡ khi máy bận (1280×800 chạm đúp Back to Home, 430×932 nền tối lớp mờ sau Skip), giống vòng 22, chạy lại một mình: đạt; `t34_d1` ở 800×1280 chạy lại trên khay mới: đạt |
| `run7` (điện thoại) | 193 lượt (số lượt `run7.sh` gọi), 0 lỗi script; 3 lượt không in gì khi máy bận (Skip, tên trên màn chơi nền tối, Settings nền tối), chạy lại một mình: đạt |
| `run29`, `run30` (máy tính bảng dọc, ngang) | 102 lượt, 0 lỗi script; khác vòng 22 đúng chỗ màn hoàn thành đổi theo PR #205 và huy hiệu đang bay lúc nhìn |
| Màn hoàn thành (`t15_done`) | điện thoại 56, chỉ khác 1 đến 2 px tranh đang lớn lúc nhìn; máy tính bảng 30, khác đúng chỗ đã đổi (khung truyện, tranh không nhỏ hơn khung giấy) |
| Menu, Restart, Settings, hộp hỏi (`t6_restart`, `t9_settings`, `t33_box`) | 36 lượt; 7 lượt không in gì khi máy bận, chạy lại một mình: đạt |
| Sàn của bàn (`t14_floor`), cỡ chữ (`t15_names`), biển tên phòng (`t31_sign`), khung truyện cầm ngang (`t32_fit`) | 15, 20, 22 và 5 lượt, 0 lỗi script; mọi lượt `t14_floor` mở được màn chơi; `t15_names` và `t32_fit` khác đúng chỗ khung truyện cầm ngang hẹp lại (960×600 khung 360); `t31_sign` chỉ khác vị trí ngang của chữ khi phòng đang cuộn |
| Mảnh đang bay (`midmove`), xoay máy (`rot`, `rotgame`, và riêng màn hoàn thành của `rot.sh`, chạy bằng một script tạm ngoài repo) | 1 lượt cầm ngang 1280×800 chưa ghép đủ trong giờ chờ khi máy bận, chạy lại một mình sáng và tối: ghép đủ 16 mảnh; `rot` và `rotgame` chạy lại một mình: y như vòng 22; riêng màn hoàn thành của `rot.sh` 11 trên 12 sạch, lượt còn lại nhìn lúc màn chưa xếp xong, chạy lại một mình hai lần: sạch |
| Hint và Skip chờ trang (`t7_wait`), ảnh màn chính về trễ (`t36_late`), logo mở đầu (`run27_intro`) | 18 trên 18, 8 trên 8, logo như vòng 22 |
| Cỡ bàn cầm ngang có trần (quét bằng công thức của `geomL()` ở `a141e0e`) | không cỡ nào bàn nhỏ đi khi cửa sổ rộng ra |
| Cây gộp với `main` (`082434b3`) | không xung đột |
| CI | xem mô tả PR (chạy sau khi đẩy) |

## 28. Bản soát `a141e0e` của phòng Game design và vòng 24 (issue #2, comment 8087134452, 26/12/2026)

Phòng Game design soát head `a141e0e`: CHỈNH, chỉ phần tài liệu, bốn điểm phải sửa và bốn chỗ nhẹ. Vòng này đọc lại từng ý trên
tệp; cả bốn điểm đúng.

| Điểm của bản soát | Vòng này |
|---|---|
| 1. Các dòng ghim PR #205 ở `64563a8` | đoạn vòng 23 ở đầu tài liệu, điểm 42, chú thích ở mục 21 (40% khi `BIGU`) và mục 27 (tiêu đề, phần mở, đầu bảng, các dòng 1, 3, 4, F-2 và Khay xếp sát) nay ghi đợt 20 (`64563a8`) hay đợt 21 (`66b9e85`) tuỳ chỗ; phần xếp màn theo đợt 21 (đối chiếu tới `0a0a3cc`, mục 29) |
| 2. Quy tắc ô khay 1,54 ghi sai nguồn | dòng Khay xếp sát và điểm 42 (5): luật ô ba phần (`thirdCore`) là của đợt 21 (`66b9e85`), không có ở `64563a8`; tỉ lệ 1,54 thì có từ `ea2f9c0` (vòng 25 sửa câu này, mục 29) |
| 3. Mức 52% ghi sai nguồn | dòng F-2, dòng 4 và điểm 42 (4): mức 52% và 40% cho cạnh ngắn từ 600 là `storyMost` của đợt 21 (`66b9e85` dòng 1275), `storyMin` lấy min với nó; `storyMin` và sàn 52% có từ `ea2f9c0` (dòng 556), còn ở `64563a8` cho điện thoại (dòng 1226 tới 1230), 40% của máy tính bảng lớn từ `5608dd4`; ở cạnh ngắn từ 600, `64563a8` không có mức đó, VINTAGE-PLAY ở đó ghi bỏ hẳn 40% và 52% cho lớp này (vòng 25 sửa câu này, mục 29) |
| 4. "Paul xác nhận trên PR." ở điểm 25 không có nguồn | nay ghi: người dùng xác nhận trong chat đó là quyết của Paul (7982760827 mục 12); lời trong chat, chưa phải §0 |
| 412×953 | đúng là máy 412×915 của hợp đồng; trang nháp mở ở cửa sổ 412×953, trừ 38 cho thanh của trang thì khung cao 915; khung rộng 384 vì dưới 600 px game là cột 384 của bản nháp (`js/app.js` dòng 1311; vòng 25 sửa câu này), như dòng Khay xếp sát ghi |
| `t42_menuclock.js` không có trong runner | thêm `tools/run38_rig.sh`: chạy `t41_zero`, `t39_clock`, `t42_menuclock`, `t38_keys` và `t40_read` ở đúng các cỡ của vòng 22 và 23; lượt không in kết quả tính là FAILED |
| `BIGU` và lớp `big-up` không còn dùng | lớp `big-up` bỏ (không có CSS nào đọc nó); `BIGU` dùng lại cho mức 40% của đợt 21 (dưới đây) |
| Một từ trùng họ tên model (bản soát ghi dòng 144 và 1633 ở `a141e0e`) | đó là tên ứng dụng Claude Duet, ở đoạn "Màn khởi động" ở mục 18; không phải tên model; giữ nguyên |

**Phần xếp màn theo đợt 21 của PR #205.** Vòng 24 đối chiếu ở `aa7205a`: `aa7205a` là `f47cdf6` (đợt 22: số gợi ý đi theo ván dở) cộng ba commit chỉ đổi chữ (hai commit sửa PLAY-1, rồi một commit sửa VINTAGE-PLAY.md, chú thích và `tests.lock`; mã chạy giống `f47cdf6`); `vintage_layout.dart` của nó giống đợt 21 (`66b9e85`) trừ chú thích, nên luật ô khay xếp sát và mức `storyMost` của đợt
21 vẫn ở commit này. Vòng 25 đối chiếu tới `0a0a3cc`: từ `66b9e85` tới đó `vintage_layout.dart` chỉ đổi chú thích (mục 29).
Bản soát của `aa7205a` là CHỈNH (8089070763); PR #205 sửa ca số gợi ý khi chưa đặt mảnh nào ở đợt 23 (`88e9a7f`), gồm cả ca
đặt mảnh rồi gỡ hết về khay (quyết ghi ở issue #2, 8089185606 và 8089495633; lời trong chat, chưa phải §0); việc đó không thuộc
phần xếp màn. So với đợt 21, bản nháp ở `a141e0e` còn lệch hai chỗ, nay đã theo:

- Màn hoàn thành cầm dọc, máy tính bảng lớn (`BIGU`): khi tranh còn chỗ to thêm, khung truyện không giữ quá 40% chiều cao,
  phần dư trả cho tranh, như `storyMost` của đợt 21 (vòng 23 dùng 52% cho mọi máy). Đó không phải trần của khung truyện: tranh
  đã hết bề ngang thì khung truyện cao hơn mức đó, ở bản nháp cũng như ở PR #205 (8087733528 mục 1). Tính từ `geom()` ở `a141e0e` và `ec3d041` (trên trang đọc qua `PF_G()`, không phải máy thật): ở 768×1024, 800×1280 và 1024×1366 với sáu
  bức (Great Wave, Zodiac và bốn bức khác) tranh và khung truyện không đổi, vì ở các cỡ đó khung giấy lúc chơi đã giữ tranh to hơn phần 40% để lại.
- Màn hoàn thành cầm ngang, cạnh ngắn từ 600: ô tranh `p` = min(max(nửa, khung giấy lúc chơi), bề ngang − 60 − 13 − 360) và cặp
  tranh, truyện không căn giữa (`extra` 0), như đợt 21. Ở `a141e0e` phần dư của cửa sổ rất rộng được chia đều hai bên cặp; nay
  khung truyện lấy phần dư. Tính từ `geomL()` ở `a141e0e` và `ec3d041`: 1400×640 khung truyện 585 → 715, tranh ngang 697×477 → 632×432; 1600×700: khung truyện 645 → 855.
  1280×800, 960×600, 841×673 và 700×640 không đổi.

**Điểm 43** (ba câu trả lời 12 tới 14 của Paul cho PR này, ghi ở 8086189333) và dòng trỏ ở cuối ý Masterpiece đã giải (T8, T9) của
điểm 13: soạn từ vòng 23, nay vào cùng commit.

**Hai chỗ rà thêm theo ghi chú của bên điều phối.** Các câu ghi 52% hay 40% như trần của khung truyện nay ghi đúng: đó là mức
khung truyện được giữ khi tranh còn chỗ to thêm, phần dư trả cho tranh; tranh đã hết bề ngang thì khung truyện cao hơn mức đó
(8087733528 mục 1; cách viết của PR #205 ở VINTAGE-PLAY.md mục 17.17, chỗ lệch 2, đối chiếu tới `0a0a3cc`). Bản nháp vẽ giống PR #205 ở chỗ này (`storyMin` là mức dưới của khung truyện, tranh còn bị bề ngang giữ),
nên không đổi cách vẽ. Về số gợi ý, tài liệu không còn câu nào nói gợi ý chưa lưu hay chờ PR #192 và #196; điểm 39 nay ghi game
mở ván dở cùng số gợi ý đã dùng, theo đợt 22 của PR #205 (quyết mới, 8086893429), còn trang nháp vẫn về ván mẫu.

### Kiểm trên bản cuối (vòng 24)

Chạy trên bản sẽ đẩy, bằng WebKitGTK trên máy tính của bên dựng (không phải iPhone hay máy Android thật), ba luồng song song, 874 lượt, 0 lỗi script. Trong lúc chạy, `js/app.js` chỉ đổi một chú thích, không đổi mã chạy. Lượt nào lỡ khi máy bận (không in kết quả, hay nhìn lúc màn chưa xong) đều đã chạy lại một mình và đạt.

| Phép thử | Kết quả |
|---|---|
| Runner mới `run38_rig.sh`: `t41_zero` (4 cỡ), `t39_clock` (4), `t42_menuclock` (6), `t38_keys` (13 cỡ × 4 bức), `t40_read` (14 cỡ × 11 bức) | 220 lượt (lúc đó `t40_read` chờ 16 giây; từ PR tài liệu này là 21 giây, chưa chạy lại), mọi lượt in kết quả; giờ chơi không tính lúc trang chạy nền (4 trên 4) hay lúc hộp menu mở (6 trên 6); `t41_zero` 4 trên 4 tới màn hoàn thành; `t40_read` 154 trên 154, đọc hết thì giờ chơi và ba nút hiện; `t38_keys`: dải nút và hai nút luôn trong màn; 11 lượt chỉ kịp một hay hai lần nhìn khi máy bận, chạy lại một mình: đủ ba lần, đạt |
| Màn hoàn thành, bản `a141e0e` so với bản này (số bố cục của trang, `PF_G()`, tính từ mã ở `a141e0e` và `ec3d041`, không lấy từ ảnh đang chạy hiệu ứng) | 15 cỡ máy tính bảng × 10 bức, 150 cặp, giống hệt nhau: 744×1133, 820×1180, 876×1290, 876×1400, 924×1224, 924×1370, 768×1024, 1133×634, 1133×744, 1180×710, 1024×768, 1280×800, 1366×1024, 960×600, 841×673; 760×1500 cũng giống. Chỉ cửa sổ ngang rất rộng khác: 1400×640 khung truyện 585 → 715, 1600×700 645 → 855 (mục 28) |
| Tranh tự sáng (`t37_glow`), 17 cỡ và trường hợp | 9 đạt ngay; 8 lượt nhìn lúc tranh chưa sáng xong khi máy bận (chạy đầu, ba luồng cùng mở), chạy lại một mình: 8 trên 8 đạt; vòng này không đổi mã của phòng tranh |
| Phép thử của bản soát độc lập (`t34_end`, `t34_d1`), sáng và tối | 98 lượt; `t34_end` 1280×800 nền tối 2 lượt nhìn lớp mờ ngay sau Skip, chạy lại một mình cả 5 lượt của cỡ đó: đạt; `t34_d1` 3 lượt chưa tới màn hoàn thành trong giờ chờ hay không in gì, chạy lại một mình: đạt |
| `run7` (điện thoại) | 193 lượt (số lượt `run7.sh` gọi); 7 lượt không in gì khi máy bận (Restart, Hint, Skip, cả bức, nhãn), chạy lại một mình: đạt; chỗ khác vòng 23 chỉ là lúc nhìn (huy hiệu đang bay hay đã đậu, mảnh đầu khay ngẫu nhiên) |
| `run29`, `run30` (máy tính bảng dọc, ngang), màn hoàn thành (`t15_done`) | 102 và 86 lượt; chỗ khác vòng 23 chỉ là lúc nhìn; số bố cục giống bản `a141e0e` (dòng trên) |
| Menu, Restart, Settings, hộp hỏi (`t6_restart`, `t9_settings`, `t33_box`) | 36 lượt; 11 lượt không in gì khi máy bận, chạy lại một mình: đạt |
| Sàn của bàn (`t14_floor`), cỡ chữ (`t15_names`), biển tên phòng (`t31_sign`), khung truyện cầm ngang (`t32_fit`) | 15, 20, 22 và 5 lượt; `t14_floor` 4 lượt bức đầu chưa mở màn chơi khi máy bận (bản `a141e0e` cũng vậy khi chạy cùng lúc), chạy lại một mình: mở được, như vòng 23; `t31_sign` chỉ khác vị trí ngang của chữ khi phòng đang trượt |
| Mảnh đang bay (`midmove`), xoay máy (`rot`, `rotgame`, và riêng màn hoàn thành của `rot.sh`, chạy bằng một script tạm ngoài repo) | `midmove` 3 lượt chưa ghép đủ trong giờ chờ khi máy bận (800×1280 sáng và tối, 1280×800 tối), chạy lại một mình: ghép đủ 16 mảnh; `rot` và `rotgame`: vài lần nhìn ngay sau khi xoay còn thấy khung cũ, bản `a141e0e` chạy cùng cách cũng vậy, ở lần nhìn khác; ván, gợi ý và giờ chơi giữ qua mỗi lần xoay |
| Hint và Skip chờ trang (`t7_wait`), ảnh màn chính về trễ (`t36_late`), logo mở đầu (`run27_intro`) | 18 trên 18, 8 trên 8, logo như vòng 23 |
| Cây gộp với `main` (`082434b`) | không xung đột |
| Commit sửa chữ sau `ec3d041` | chỉ đổi tệp này (dẫn chỗ "Claude Duet" bằng tên đoạn thay số dòng; câu về ca chưa đặt mảnh ở điểm 39 và mục này); mã trang nháp giống `ec3d041` từng byte, nên các phép thử trên không chạy lại |
| CI | xem mô tả PR (chạy sau khi đẩy) |

## 29. Bản soát `e595b50` của phòng Game design và vòng 25 (issue #2, comment 8090996730, 26/12/2026)

Phòng Game design soát head `e595b50`: CHỈNH, chỉ phần tài liệu, bốn điểm phải sửa và vài chỗ nhẹ. Vòng này mở từng commit
được dẫn (`ea2f9c0`, `5608dd4`, `64563a8`, `66b9e85`, `c8eae75`, `aa7205a`, `88e9a7f`) mà kiểm trước khi viết; cả bốn điểm đúng.
Vòng này cũng sửa các chỗ cùng loại mà bản soát chưa nêu, trong tài liệu và trong chú
thích của `js/app.js`.

| Điểm của bản soát | Vòng này |
|---|---|
| 1. Câu "xác nhận trên PR" ở điểm 20 không có nguồn | nay ghi như điểm 25: người dùng xác nhận trong chat đó là quyết của Paul (7982760827 mục 11: tường phòng tranh nâu đậm được chấp nhận, cả khi giao diện Sáng); lời trong chat, chưa phải §0. Rà cả tệp: không còn câu nào nói Paul quyết mà thiếu nguồn; câu nhờ Paul xác nhận ở mục 3 giữ nguyên |
| 2. Đợt 21 ghi là `c8eae75` | đợt 21 là `66b9e85` (commit đầu có `thirdCore` và `storyMost`); `c8eae75` là commit tài liệu ngay sau đó, `vintage_layout.dart` của hai commit giống hệt. Nay mọi chỗ ghi `66b9e85`: đoạn vòng 23 và 24 ở đầu tài liệu, điểm 42, mục 27 (phần mở, đầu bảng, dòng F-2 và Khay xếp sát), mục 28, chú thích `js/app.js` |
| 3. Nguồn sàn 52% và số 1,54 | sàn 52% của khung truyện có từ `ea2f9c0` (`vintage_layout.dart` dòng 556, khi ấy cho mọi máy) và còn ở `64563a8` cho điện thoại (dòng 1226 tới 1230); 40% của máy tính bảng lớn có từ `5608dd4`; đợt 20 bỏ hai mức đó cho cạnh ngắn từ 600, đợt 21 đưa lại thành `storyMost` (dòng 1275); đợt 21 cũng đổi màn hoàn thành cầm ngang (dòng 3 của bảng mục 27). Tỉ lệ 1,54 giữa ô khay và mảnh có từ `ea2f9c0` (dòng 485 và 486); luật ba phần (`thirdCore`, dòng 973 tới 976 ở `66b9e85`) là của đợt 21. Sửa ở đoạn vòng 23 và 24, điểm 42 (4) và (5), dòng F-2 và Khay xếp sát ở mục 27, chỗ 2 và 3 ở mục 28 |
| 4. Head của PR #205 | các câu về phần xếp màn nay ghi "theo đợt 21 (`66b9e85`), đối chiếu tới `0a0a3cc`; từ `66b9e85` tới đó `vintage_layout.dart` chỉ đổi chú thích" (tới `0a0a3cc` đổi ba chú thích: hai về mốc 35% diện tích ở `88e9a7f`, một về mức của khung truyện ở `aa7205a`; `0a0a3cc` không chạm tệp này); bỏ "chưa phải head cuối" và các câu sẽ cũ đi khi PR #205 có thêm commit; chú thích ở mục 21 (40% khi `BIGU`) nay nêu đợt và head; điểm 39 nêu `88e9a7f` cho ca chưa đặt mảnh. Ba câu "nay ở head", "head hiện tại" ở mục 21 nay ghi "ở vòng này" hay "lúc ấy" |
| Dòng 412×953 ở mục 28 | khung 384 đến từ quy tắc dưới 600 px của bản nháp (`js/app.js` dòng 1311), không phải từ 38 của thanh; 38 chỉ giải thích chiều cao 915 |
| Chú thích `js/app.js` ở màn hoàn thành cầm dọc | viết lại cho khớp mã: điện thoại 52%; máy gập và máy tính bảng dọc lấy phần còn lại dưới tranh cao bằng khung giấy, nhưng mức dưới không quá 52% (40% khi `BIGU`), là mức được giữ khi tranh còn chỗ to thêm, không phải trần. Mã chạy không đổi: so với `e595b50`, `git diff` của `app.js` chỉ đổi dòng chú thích |
| `tools/run38_rig.sh` | thiếu tham số thì in cách dùng và thoát 2; thư mục đầu ra thành đường dẫn tuyệt đối trước `cd`; `t38_keys` đợi 4500 ms và cần đủ ba dòng KEYS; lượt có lỗi script hay dòng FAULT tính là FAILED, cuối in số lượt hỏng và thoát 1 nếu có; mọi tham số trong nháy; mỗi lượt một hồ sơ trình duyệt mới trong thư mục đầu ra. Thêm `tools/README.md` kê các runner; mục 7 nêu tệp này |

### Kiểm (vòng 25)

| Phép thử | Kết quả |
|---|---|
| `tools/run38_rig.sh` sau khi sửa, một lần, trên bản này | 220 lượt, 0 hỏng, script thoát 0: `t41_zero` 4 trên 4 tới màn hoàn thành; `t39_clock` 4 trên 4 không tính lúc trang chạy nền, `t42_menuclock` 6 trên 6 không tính lúc hộp menu mở; `t38_keys` 52 lượt in đủ 156 dòng KEYS; `t40_read` 154 trên 154 hiện phần cuối khi đọc hết |
| `js/app.js` so với `e595b50` | `git diff` chỉ đổi dòng chú thích |
| Các cổng đọc tài liệu | cây gộp với `main` không xung đột; hai tệp NHAN-DIEN-PAPERFOX giữ nguyên |
| Các phép thử khác của trang nháp | không chạy lại: mã chạy không đổi từ `ec3d041` |
| CI | xem mô tả PR (chạy sau khi đẩy) |

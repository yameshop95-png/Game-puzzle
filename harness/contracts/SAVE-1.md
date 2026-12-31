# Contract SAVE-1 — Lưu và khôi phục ván Jigsaw đang dở (BẢN NHÁP — chờ James chính soát, chưa mở PR)

> **ERRATUM 31/12/2026 — BA KIỂM TRA CỦA POPUP OP-3(a) CẬP NHẬT THEO HÀNH VI HỘP MỚI CỦA PR #219: SAV1-T1-10(a), SAV1-G-01, SAV1-G-02. LUẬT SAVE-1 KHÔNG ĐỔI CHỮ NÀO Ở GÓI ERRATUM NÀY; GÓI ERRATUM ĐÃ KHÉP — PR #220 ĐÃ GỘP VÀO NHÁNH CỦA PR #219, PR #219 ĐÃ GỘP VÀO MAIN.** PR #219 (nhánh `fix/continue-dialog-fit`, head `23834d3`) đổi bề mặt popup OP-3(a): số % không còn vẽ thành chữ nhìn thấy; thay bằng một mảnh ghép màu cam ở góc dưới bên phải của tranh, đầy dần từ chân lên theo % của §2.6 (từ 1% đến 99%, phần đầy và phần trống mỗi phần giữ ít nhất 3,4 dp), và trình đọc màn hình đọc số % đúng một lần qua nhãn semantics. Gói erratum này không đổi luật của popup: lúc đó OP-3(a) ghi popup tại mode select, hiện tranh + % tiến độ + hai nút Continue/New game; định nghĩa % ở §2.6 không đổi; mutant ở §4 "popup thiếu % → đỏ ở (a)" vẫn giữ nguyên sức — % nay được kiểm ở dạng mảnh ghép + nhãn semantics thay vì dạng chữ. Trước gói erratum này, ba kiểm tra đã khóa dưới đây ghim dạng trình bày cũ nên đỏ trên code của #219 (nay đã cập nhật và xanh); chủ dự án đã bác commit 2 `3e926c9` của #219 — commit 2 `3e926c9` giữ phần dòng khóa còn lại và gắn với đề xuất đổi chữ SAVE-1 trình bày trong mô tả PR #219 (commit không tự đổi chữ contract); chủ dự án bác commit 2 để phần chữ SAVE-1 được quyết riêng (phần đổi chữ này nay ĐÃ CÓ QUYẾT của chủ dự án, qua chat ngày 31/12/2026: ĐÃ CHỐT sửa chữ luật SAVE-1 cho khớp hành vi hiện tại (hướng này là quyết của chủ dự án, ghi nhận ở issue #2 comment `8244043858`), làm ở một PR tài liệu riêng sau khi PR #219 gộp vào main (ghi nhận ở issue #2 comment `8242201927`), đã làm ở PR #221 (§0.2 OP-3(a) và §4 SAV1-T1-10(a)) — không nằm trong gói erratum này; nội dung đề xuất kê ở gạch "Còn treo" ở mục "2026-12-31 — Erratum SAVE-1 cho PR #219" của `harness/progress.md`), chỉ gộp phần sửa hộp thoại — rồi quyết mở mục erratum riêng chỉ để cập nhật ba kiểm tra này (cả hai quyết qua chat ngày 31/12/2026; lý do bác commit 2 ở mục A của ghi nhận issue #2 comment `8237468793`, và việc bác commit 2 cũng đã được ghi nhận trước ở comment `8235201036`; quyết mở erratum ở ghi nhận issue #2 comment `8240040950`). Cũ → Mới từng ca: **(1) SAV1-T1-10(a)** (`test/features/jigsaw_play/jigsaw_restore_test.dart`): Cũ — popup phải chứa chữ nhìn thấy "33%" (`expect(inDialog('33%'), findsOneWidget)`); Mới — popup chứa một `ProgressPiece` với `percent` = 33 và đúng một node semantics mang nhãn "33%". **(2) SAV1-G-01** (`test/goldens/mode_select_continue.png`, dữ kiện cố định của §5.1 giữ nguyên: puzzle đầu tiên, grid 3, bản lưu 3 mảnh đúng ô = 33%, textScale 1.0, giao diện sáng): Cũ — sha256 `918f7ad788482e24438ef4ddd4c81820b71c270b61e1804db9fb6007d2132b75` (hộp cũ, % vẽ thành chữ); Mới — sha256 `f49fcccb15bc6a57e6556f829a6e9a45fdb9c59fe0b42c720b52d8103e26791a` (hộp theo #219, mảnh ghép tiến độ ở góc tranh). **(3) SAV1-G-02** (`test/goldens/mode_select_continue_dark.png`, cùng dữ kiện, giao diện tối): Cũ — sha256 `7fe42ad3157154daba126898936918ad02ce9fbd4b9351c627706a035f7f5f7d`; Mới — sha256 `5c47791599523bc388c5d03c32a67349691a8e0c16161165dfa77705d390fddc`. Hệ quả khóa theo §5.2: `harness/tests.lock` đổi đúng ba dòng tương ứng (`jigsaw_restore_test.dart` `244c71094df99fcfa7375fd510ffb0e4adfc3143e224cccb58bf2bdb4e16cfd4` → `680b0c47806876db142ba4a3c6881e4790879f6f77b2f2af4e7cf85236157a7e`; hai golden như trên), tổng số mục giữ 197, không sửa mục nào khác. Phạm vi gói erratum: chỉ khối erratum này trong contract, một tệp test, hai golden, ba dòng khóa và mục ghi chép trong `harness/progress.md`; không đổi `lib/` (hành vi hộp là của PR #219), không đổi chữ luật nào của SAVE-1 ngoài khối này. Gói đi trên nhánh riêng xếp chồng lên head `23834d3` của #219 và gộp vào nhánh của #219 sau khi đủ cổng, không gộp thẳng vào main. Môi trường sinh golden (theo lệ "Môi trường sinh golden" của `harness/MUSE_STEPS.md`): hai golden sinh tại worktree Linux của phòng build, Flutter 3.50.1 (framework revision `ae9b586f34`, engine hash `51379e6df48ea8ee7205623b90fe66491cad8df3`, Dart 3.14.0), sinh lại hai lần cho byte giống hệt nhau; bổ sung ngày 31/12/2026 theo quyết chạy bù của chủ dự án (qua chat cùng ngày; mục B của ghi nhận issue #2 comment `8237468793`): bước chạy toàn bộ ca golden hiện có trong môi trường sinh lúc sinh lại chưa làm (khi đó chỉ hai ca golden này được chạy trong môi trường đó) — đã chạy bù trong cùng môi trường sinh golden đó, tại worktree Linux `gp-220-r2` của phòng build (Flutter 3.50.1, framework revision `ae9b586f34`, engine hash `51379e6df48ea8ee7205623b90fe66491cad8df3`, Dart 3.14.0): 18 tệp test có golden, 197 ca, tất cả xanh, byte của cả 43 golden không đổi sau lượt chạy; kết quả ghi ở mục ghi chép ngày 31/12/2026 trong `harness/progress.md`.

Bước **SAVE-1** là bước riêng được tách ra TRƯỚC UI-4 theo quyết
định của Paul ngày 12/12/2026: OP-1 của UI-4 chốt **phương án B —
khôi phục ván dở thật (lưu vị trí từng mảnh)** — thay cho đề xuất
A ban đầu của phòng (thẻ Continue suy từ tiến độ đã solved). Căn
cứ Paul dựa vào: cả 3 đối thủ được chơi thử thật trên A23 của
Paul (Magic Jigsaw Puzzles, Jigsaw Puzzles Crown, Jigsawscapes)
đều **giữ trạng thái ván dở thật và khôi phục đúng 100% vị trí
mảnh đã đặt** — không game nào chỉ nhớ "puzzle đã mở" (hồ sơ
`~/workspace/puzze-game/ui4-competitor-research/hands-on/HANDS-ON.md`,
mục "Vòng A23 thật"; tổng hợp ở `RESEARCH.md` cùng thư mục).
UI-4 (Shelf skin + thẻ Continue) **phụ thuộc SAVE-1 hoàn thành
trước**: thẻ Continue và badge % của UI-4 đọc dữ kiện ván dở do
bước này tạo ra.

Mọi số/code trong bản nháp này audit tại main `e75516e` (worktree
land1-step9). Sự kiện và nguồn liệt kê ở mục "Sự kiện đã kiểm
chứng" cuối file; những gì chưa có nguồn nằm ở mục "Chưa có
nguồn — cấm tự điền" và **không** được viết thành đặc tả trong
§2. Tên bước "SAVE-1", tiền tố test `SAV1-` là **tên chính
thức** — Paul chốt giữ nguyên ở OP-0 (quyết định §0 ngày
12/12/2026, ghi ở §0.2).

## §0 — Quyết định

### 0.1 Đã chốt từ trước (không mở lại ở PR này)

1. **Làm khôi phục ván dở thật, làm trước UI-4** — quyết định
   của Paul 12/12/2026 (OP-1 UI-4 = B). SAVE-1 không mở lại
   câu hỏi "có làm hay không"; §0.2 chỉ chốt "làm thế nào".
2. **Phạm vi là mode Jigsaw.** Trạng thái dở của Words là tiến
   độ câu chữ (word_play_screen.dart:93–95: `Sentence` +
   `AnswerValidator`), không phải bàn mảnh; khôi phục Words
   không có bằng chứng đối thủ trong hồ sơ hands-on (cả 3 game
   chơi thử đều là jigsaw) và không thuộc quyết định của Paul.
   Words để ngoài phạm vi (§3).
3. **Engine đã có sẵn cơ chế vòng tròn lưu/khôi phục** và
   contract không được chế cơ chế song song: `Board.toMap()` /
   `Board.fromMap()` (board.dart:251 / :53 — fromMap kiểm chứng
   chặt: khóa id dạng canonical, không hai mảnh một ô, lưới
   2..64) và `TrayOrder.toList()` / `TrayOrder.fromList()`
   (tray_order.dart:70 / :33 — fromList chỉ nhận hoán vị thật).
   Lệ E3 đã chốt: **bản lưu giữ hoán vị khay nguyên văn, không
   giữ seed** (tray_order.dart, doc của `fromList`).
4. **Hình dạng mảnh không phải dữ kiện lưu:** `PieceShapeMap`
   suy xác định từ (asset id, gridSize) tại
   `piece_shape.dart:81` (`forPuzzle`) — khôi phục dựng lại
   được, cấm lưu trùng.
5. **Rubric §5 áp như mọi bước:** token duy nhất, bất biến hai
   theme, vùng chạm 56 dp, nhãn TalkBack đầy đủ, máy chuẩn
   Galaxy A23 của Paul; nghiệm thu máy thật là cổng phát hành,
   không chặn merge.
6. **Dữ kiện solved không đổi ngữ nghĩa:** `markSolved` giữ
   nguyên (giữ `solved_at` lần đầu, `best_time` = min —
   progress_dao.dart:30–56); SAVE-1 không sửa bảng `progress`,
   chỉ cộng thêm tầng lưu ván dở và xóa bản lưu khi solved
   (§2.4).

### 0.2 Quyết định của Paul trên PR contract này (mỗi điểm: lựa chọn + đề xuất của phòng + quyết định)

**GHI QUYẾT ĐỊNH:** Paul duyệt **toàn bộ 7 đề xuất
OP-1..OP-7 nguyên như đề xuất của phòng** (tin nhắn "Ok
nhé", 16:56 AEDT 12/12/2026, tại phòng Game Puzzle
build); OP-0 giữ tên **SAVE-1** làm tên chính thức. Từng
điểm dưới đây đã đánh dấu ĐÃ CHỐT theo lựa chọn được
duyệt. **Lời duyệt chính thức sẽ là comment của chính
Paul trên PR contract này** theo §12 mục 6 — ghi quyết
định ở đây là để soạn PR, không thay comment duyệt đó.

0. **OP-0 — Tên/đánh số bước.** Phòng đặt tên làm việc SAVE-1,
   tiền tố test `SAV1-`, nhánh cổng `check_e_step.sh SAVE-1`,
   một dòng ci.yml SAVE-1 (Paul áp qua web UI như lệ).
   **→ ĐÃ CHỐT: giữ SAVE-1 làm tên chính thức** (không đổi
   sang dãy S5-/khác) — Paul duyệt 16:56 AEDT 12/12/2026;
   ID test đã khóa thì không đổi tên nữa (lệ các bước
   trước).
1. **OP-1 — Lưu tại thời điểm nào.** Lựa chọn:
   - (a) Mỗi lần bàn thay đổi (mỗi `PlacePiece`/`UnplacePiece`
     thành công — đúng hai điểm đổi bàn duy nhất trong code,
     §1.1) **và** khi app bị tạm dừng/thoát khỏi màn chơi
     (lifecycle `paused` + rời màn) để bắt cả đồng hồ.
   - (b) Chỉ khi thoát màn / app pause.
   - (c) Chỉ mỗi lần đặt mảnh, không bắt lifecycle.
   **Phòng đề xuất (a).** Lý do: (b) mất ván khi app bị hệ điều
   hành giết đột ngột hoặc crash giữa ván — đúng kịch bản
   "khôi phục" phải chịu được, và cả 3 đối thủ đều khôi phục
   đúng sau force-stop trong hands-on (HANDS-ON.md: Magic
   `magic_15`, Crown `crown_12`, Jigsawscapes `scape_11`).
   (c) sót thời gian đã chơi và sót nước đi cuối nếu điểm ghi
   duy nhất nằm sau animation. Chi phí của (a): một lần ghi DB
   nhỏ sau mỗi nước đi — bản ghi tối đa 36 mảnh (lưới 6), ghi
   bất đồng bộ không chặn gesture (ghim ở §2.2).
   **→ ĐÃ CHỐT (a)** — Paul duyệt 16:56 AEDT 12/12/2026.
2. **OP-2 — Đồng hồ Time khi khôi phục.** Hiện tại ván có một
   `Stopwatch` chạy từ lúc ảnh decode xong tới khi hoàn thành
   (jigsaw_play_screen.dart:107, :194, :432) và giá trị đó ghi
   vào `best_time` qua `markSolved`. Khi khôi phục:
   - (a) **Cộng dồn:** thời gian đã chơi của các phiên trước
     cộng vào phiên khôi phục; Time hiển thị và `best_time`
     tính tổng thời gian chơi thật.
   - (b) **Tính lại từ đầu:** phiên khôi phục đếm từ 0;
     `best_time` của lần solved khôi phục chỉ tính phiên cuối.
   **Phòng đề xuất (a).** Hệ quả phải ghi rõ khi duyệt: với
   (b), `best_time` mất nghĩa — một ván chơi 3 phiên × 10 phút
   có thể ghi "best" 10 phút, sai sự thật và phá tính so sánh
   của cột `best_time` đã khóa ngữ nghĩa ở S1-02. Với (a),
   đồng hồ cần một giá trị "đã trôi qua trước phiên này" lưu
   cùng bản lưu (§2.1) và cộng vào lúc đọc — Stopwatch tự nó
   không gieo được số, feat giữ offset riêng (chi tiết cài đặt
   ở PR feat, contract chỉ ghim ngữ nghĩa).
   **→ ĐÃ CHỐT (a) cộng dồn** — Paul duyệt 16:56 AEDT
   12/12/2026.
3. **OP-3 — Vào lại puzzle có ván dở: thẳng vào ván hay hỏi
   trước.** Lựa chọn:
   - (a) **Popup lựa chọn** tại điểm vào ván: hiện tranh +
     tiến độ (mảnh ghép đầy dần theo % §2.6, trình đọc màn hình đọc số %) + hai nút **Continue** (vào ván dở) / **New game**
     (xóa bản lưu, ván mới) — đúng mẫu cả hai đối thủ có popup:
     Magic bấm thẻ Continue → popup giữ nguyên cấu hình, nút
     "Continue" (HANDS-ON.md dòng 76); Crown thẻ ván dở → popup
     độ khó, nút "CONTINUE" kèm vòng % và nút thùng rác xóa
     ván (dòng 89).
   - (b) **Vào thẳng ván dở**, không hỏi; muốn chơi mới thì
     tự xóa trong ván (cần thêm nút xóa — bề mặt mới khác).
   - (c) Vào mode select như thường; chỉ khi bấm Jigsaw đúng
     grid của ván dở mới khôi phục, grid khác thì ván mới
     (không bề mặt mới nào — nhưng người chơi không hề biết
     có ván dở đang chờ, trái mẫu đối thủ ở điểm "bề mặt
     Continue luôn nằm ngay trên màn chính/không bắt người
     chơi tự nhớ", HANDS-ON.md kết luận 2).
   **Phòng đề xuất (a)**, đặt popup tại mode select (điểm vào
   chung duy nhất trước khi grid được chốt — §1.3): chọn
   Continue thì grid bị khóa theo grid của bản lưu (ván dở
   chỉ tồn tại ở đúng grid đã chơi); chọn New game thì xóa
   bản lưu của (puzzle, grid đó) và đi tiếp như hiện tại.
   Hình dạng/nhãn chính xác của popup ghim ở PR test theo
   OP-6 golden; contract không bịa chữ.
   **→ ĐÃ CHỐT (a) popup tại mode select** — Paul duyệt
   16:56 AEDT 12/12/2026.
4. **OP-4 — Số ván dở tối đa / khóa của bản lưu.** Lựa chọn:
   - (a) **Một bản lưu cho mỗi (puzzle, grid)** — người chơi
     có thể dở dang nhiều puzzle và nhiều mức lưới song song;
     thẻ Continue của UI-4 trỏ bản lưu có `updated_at` mới
     nhất.
   - (b) Một bản lưu cho mỗi puzzle (đổi grid = ghi đè/xóa
     bản lưu grid cũ).
   - (c) Chỉ một ván dở toàn app (bắt đầu ván mới ở puzzle
     khác = bỏ ván dở cũ).
   **Phòng đề xuất (a).** Lý do: (c) phá dữ kiện người chơi
   không một lời báo — cả 3 đối thủ đều giữ danh sách ván dở
   (Magic có hẳn mục "Started puzzles", HANDS-ON.md dòng 76;
   Crown có "Puzzle History", dòng 90); (b) là thỏa hiệp
   không có căn cứ đối thủ. (a) cũng là khóa tự nhiên của
   bảng mới (§2.1). Hệ quả ghi rõ: UI-4 phải hiển thị được
   nhiều ván dở (badge % trên từng tile — mẫu đã đề xuất ở
   PATTERNS.md), thẻ Continue chỉ trỏ ván mới nhất.
   **→ ĐÃ CHỐT (a) một bản lưu mỗi (puzzle, grid)** —
   Paul duyệt 16:56 AEDT 12/12/2026.
5. **OP-5 — % tiến độ trên thẻ Continue / badge (định nghĩa
   cho UI-4 dùng).** Hai tử số khả dĩ trên code thật: mảnh đã
   đặt (bất kỳ ô nào) hoặc mảnh đã đặt **đúng ô nhà**
   (`Board.isHome`). Bằng chứng đối thủ nghiêng về "đúng ô":
   Crown hiện **1%** sau khi người chơi đặt 3 mảnh mà chỉ 1
   mảnh khớp ô (HANDS-ON.md dòng 93) — 3/35 mảnh đặt-bất-kỳ
   sẽ là ~9%, còn 1/35 đúng-ô ≈ 3%… cả hai đều không tròn
   1%, nhưng tử số "đúng ô" gần với con số trưng bày hơn và
   là tử số duy nhất không thưởng cho đặt sai. **Phòng đề
   xuất: % = số mảnh `isHome` / tổng số mảnh, làm tròn xuống
   số nguyên** — và ghi nhận trung thực: cách làm tròn của
   Crown không suy ra được từ một quan sát 1% (xem mục "Chưa
   có nguồn" #3); mẫu số là tổng mảnh của grid ván dở
   (9/16/36). Định nghĩa này do SAVE-1 ghim vì hàm tính %
   nằm ở tầng dữ kiện ván dở; UI-4 chỉ trình bày.
   **→ ĐÃ CHỐT theo đề xuất: % = số mảnh `isHome` / tổng
   số mảnh, làm tròn xuống** — Paul duyệt 16:56 AEDT
   12/12/2026.
6. **OP-6 — Dạng lưu trữ.** Lựa chọn:
   - (a) **Bảng mới `in_progress`** trong cùng DB drift +
     `schemaVersion` 1 → 2 với migration cộng thêm (chỉ
     CREATE TABLE, không đụng bảng cũ) + DAO cộng hàm.
   - (b) Nhét JSON vào bảng `settings` key–value sẵn có
     (không migration, không đổi schema) — mỗi ván dở là
     một value JSON dưới khóa suy từ (image_id, grid).
   **Phòng đề xuất (a).** Lý do: (b) né được migration nhưng
   biến settings thành kho dữ liệu cấu trúc không truy vấn
   được (liệt kê mọi ván dở = quét khóa; UI-4 cần "ván mới
   nhất" và "mọi ván dở của một theme" — bảng thật làm được
   bằng ORDER BY, settings thì phải đọc hết về tự lọc), và
   khóa settings hiện chỉ mang cấu hình thật (theme_mode,
   fake store). Migration của (a) là dạng an toàn nhất của
   drift: thêm bảng, không sửa cột; ca test migration
   SAV1-T1-07 gác nó. Cái giá của (a) phải ghi rõ: chạy lại
   drift codegen (build_runner) trong chồng feat và sửa có
   kiểm soát test đã khóa `UNIT-DB-15` ("schemaVersion is
   1", app_database_test.dart:317–320) thành 2.
   **→ ĐÃ CHỐT (a) bảng mới `in_progress` +
   schemaVersion 2 + migration cộng thêm** — Paul duyệt
   16:56 AEDT 12/12/2026.
7. **OP-7 — Ván "dở" rỗng có được lưu không.** Khi người chơi
   mở ván rồi rời đi mà **chưa đặt mảnh nào**, hoặc đặt rồi
   đưa hết về khay: (a) không tạo/giữ bản lưu — Continue chỉ
   xuất hiện khi có ít nhất 1 mảnh đã đặt; (b) vẫn lưu (khay
   đã xáo khác ván mới, khôi phục giữ đúng thứ tự khay đó).
   **Phòng đề xuất (a).** Lý do: thẻ Continue hứa "việc đang
   dở" (P6); một ván 0 mảnh chưa có công sức nào để mất, và
   (b) làm Continue bật lên sau mỗi lần mở nhầm puzzle. Hệ
   quả của (a): đưa hết mảnh về khay = xóa bản lưu (điểm xóa
   thứ hai ngoài solved — §2.4).
   **→ ĐÃ CHỐT (a) không lưu ván rỗng** — Paul duyệt
   16:56 AEDT 12/12/2026.

**Lời duyệt thống nhất của Paul trên PR contract này (dùng
nguyên câu này ở mọi chỗ dẫn chiếu): "Paul duyệt §0.1 và §0.2
của SAVE-1"** — khi duyệt, Paul ghi rõ lựa chọn OP-0..OP-7
trong comment duyệt; lựa chọn được ghi là bản thi hành của §2.

## §1 — Hiện trạng đo được (main `e75516e`)

### 1.1 Trạng thái ván Jigsaw: sống trọn trong State của màn chơi, mất khi màn đóng

- Hai field giữ toàn bộ trạng thái ván:
  `late final Board _board` và `late final TrayOrder _trayOrder`
  (jigsaw_play_screen.dart:92–93), khởi tạo trong `initState`
  (:174–179): `Board.square(widget.gridSize)` +
  `TrayOrder.shuffled(pieceCount: _board.totalPieces, rng:
  widget.rng ?? Random())`. **Không có đường khởi tạo thứ hai**
  — muốn khôi phục, feat phải cộng đường dựng từ bản lưu tại
  đúng điểm này (§2.3).
- Bàn chỉ thay đổi qua đúng hai điểm: `_resolvePlacement`
  (:450–452, áp `PlacePiece`, dùng chung cho kéo-thả và
  tap-to-place) và nhánh `UnplacePiece` trong `_onPointerEnd`
  (:412–413, thả mảnh từ bàn về khay). Đây là hai điểm ghi lưu
  tự nhiên cho OP-1(a) — ngoài chúng, không nước đi nào đổi
  được vị trí mảnh.
- Trạng thái phụ **không** thuộc ván, không lưu: `_trayScroll`
  (vị trí cuộn khay — trạng thái nhìn), `_selectedPieceId`
  (chọn để tap-to-place), `_hintCell`, `_dragPieceId`/
  `_dragCenter` (đang kéo), `_showPreview`. Khôi phục dựng
  các giá trị này về mặc định đầu ván.
- Hình dạng mảnh: `PieceShapeMap.forPuzzle(widget.asset.id,
  widget.gridSize)` (jigsaw_play_screen.dart, initState;
  piece_shape.dart:81) — suy xác định, không lưu (§0.1.4).

### 1.2 Đồng hồ và best_time

- `_stopwatch` (jigsaw_play_screen.dart:107) khởi động khi ảnh
  decode xong lần đầu (listener ở didChangeDependencies,
  :194: `if (_uiImage == null) _stopwatch.start();`), dừng ở
  `_fireCompleted` (:429–432) **trước** khi callback đọc nó.
  Màn chơi **không hiển thị** đồng hồ — Time chỉ xuất hiện ở
  màn hoàn thành (UI-3) từ `elapsed` mà `onCompleted` mang
  theo.
- Chuỗi ghi best: `onCompleted(elapsed)` → `_onPuzzleCompleted`
  (app.dart:606–614, :620+) → `dao.markSolved(asset.id,
  ProgressModes.jigsaw, solvedAt: DateTime.now(), timeSeconds:
  elapsed.inSeconds)` (app.dart:644–648). `best_time` = min
  các lần solved (progress_dao.dart:30–56). Hệ quả cho OP-2:
  con số `elapsed` của lần solved khôi phục là toàn bộ sự
  thật mà `best_time` biết — tính lại từ đầu (OP-2(b)) làm
  nó sai lệch vĩnh viễn trong DB.

### 1.3 Đường vào ván hiện tại — điểm chèn khôi phục

- Chuỗi điều hướng (app.dart): thẻ theme → puzzle select →
  mode select (`ModeSelectScreen`: thumb + chip grid
  [3, 4, 6] từ `GameConfig.gridSizes`, game_config.dart:24;
  masterpiece khóa chip ở lưới lớn nhất) → `_startJigsaw`
  (app.dart:543–575; log analytics tại điểm điều hướng) →
  `_playScreen` (:592–614) dựng `JigsawPlayScreen(asset,
  image, rng, snapToleranceRatio, gridSize, onCompleted)`.
- Grid được chốt **tại mode select**, trước khi màn chơi tồn
  tại — nên kiểm tra "puzzle này có ván dở không" phải xảy
  ra ở/qua mode select (điểm OP-3), không phải trong màn
  chơi. Mode select hiện **không** được báo gì về tiến độ
  của puzzle (chỉ asset + gridSizes + isMasterpiece).
- "Play again" ở màn hoàn thành: pop màn hoàn thành, push
  màn chơi **mới** cùng asset + cùng grid (app.dart, doc của
  `_playScreen` :588–591) — đường này phải luôn là ván mới
  (vừa solved xong, bản lưu đã bị xóa theo §2.4 — nhất quán
  tự nhiên, không cần xử lý riêng).

### 1.4 Tầng lưu hiện tại

- DB drift (`lib/data/app_database.dart`): 2 bảng —
  `Progress` (:13–30: khóa chính (image_id, mode), cột
  `solved_at`, `best_time` nullable) và `Settings` (:32–39:
  key–value, khóa chính key). `schemaVersion => 1` (:54).
  **Chưa từng có migration** (grep `MigrationStrategy`/
  `onUpgrade` trong `lib/` = rỗng) — SAVE-1 là bước đầu tiên
  nâng schema (OP-6 đã chốt (a): schemaVersion 1 → 2).
- DAO duy nhất `ProgressDao` (progress_dao.dart:20): các hàm
  `markSolved` (:30), `isSolved` (:58), `solvedIds` (:69),
  `getSetting` (:79), `setSetting` (:87). Không hàm nào đọc
  hay ghi trạng thái ván dở.
- Test DB đã khóa: `test/data/app_database_test.dart`
  (tests.lock dòng 52; UNIT-DB-01..16, mở DB bằng
  NativeDatabase trên file thật, đóng–mở lại để kiểm bền —
  app_database_test.dart:1–8). Trong đó `UNIT-DB-15`
  (:317–320) ghim `schemaVersion == 1` — OP-6(a) làm ca này
  đỏ theo danh sách, sửa có kiểm soát ở PR test (§5.2).
- Codegen: drift_dev + build_runner trong dev_dependencies
  (pubspec.yaml:62–73); file `.g.dart` commit cùng repo
  (app_database.g.dart, progress_dao.g.dart) — feat đổi
  schema/DAO phải chạy codegen và commit kết quả, như lệ
  S1-02.

### 1.5 Điều khoản/test đã khóa bị chạm

| Điều khoản gốc | Thay bằng ở bước này | Giữ nguyên |
|---|---|---|
| `UNIT-DB-15` schemaVersion == 1 (app_database_test.dart:317–320) | OP-6(a) đã chốt: sửa có kiểm soát thành 2 ở PR test, ghi trong danh sách đỏ kỳ vọng | UNIT-DB-01..14, 16 và mọi assert bền-dữ-liệu khác |
| Test khóa màn jigsaw (`test/features/jigsaw_play/jigsaw_play_test.dart` + `jigsaw_landscape_test.dart` của LAND-1) | Không sửa — feat cộng đường khôi phục phải giữ mọi hành vi ván-mới khi không có bản lưu | Toàn bộ assert hiện có |
| Golden jigsaw hiện có (`jigsaw_play_dark.png` v.v.) | Không đổi byte — khôi phục không đổi hình ván mới | Mọi golden ngoài §5 |
| Nhãn semantics overlay ("Piece N, in tray, not placed" / "placed correctly"…) | Không đổi — khôi phục xong, nhãn suy từ Board như thường | Toàn bộ khuôn S2-04/LAND-1 |
| `markSolved` + gate E5 + `solvedIds` | Không đổi một dòng ngữ nghĩa | Toàn bộ |

## §2 — Đặc tả

Chỉ viết những gì nguồn đã chốt hoặc suy thẳng từ code §1.
Mọi OP ở §0.2 đã chốt (Paul duyệt 12/12/2026) — các mục
dưới đây viết theo lựa chọn đã chốt, là đặc tả thi hành.

### 2.1 Bản lưu ván dở — nội dung tối thiểu để khôi phục đúng 100%

Một bản lưu cho một (puzzle, grid) — khóa theo OP-4(a):

| Dữ kiện | Nguồn trong code thật | Vì sao bắt buộc |
|---|---|---|
| `image_id` | `widget.asset.id` | Định danh puzzle |
| `grid_size` | `widget.gridSize` (3/4/6) | Bàn và khay đều suy theo grid; thiếu là khôi phục sai kích thước |
| `placed` | `Board.toMap()` (board.dart:251) — map {id: [row, col]} chỉ gồm mảnh đã đặt | Vị trí từng mảnh đã đặt; mảnh không có trong map = đang ở khay (ngữ nghĩa sẵn của engine) |
| `tray_order` | `TrayOrder.toList()` (tray_order.dart:70) — hoán vị đầy đủ | Số thứ tự semantics của mảnh là vị trí trong khay (E3 quyết định 3.4); xáo lại khay khi khôi phục = mọi số "Piece N" đổi — khôi phục **không** đúng 100% |
| `elapsed_ms` | `offset đã khôi phục (0 nếu ván mới) + _stopwatch.elapsed` tại thời điểm ghi, lưu số nguyên mili-giây (`Duration.inMilliseconds`), ≥ 0 | Bắt buộc — OP-2 đã chốt (a) cộng dồn. Lưu nguyên giây sẽ cắt tối đa 1 s mỗi vòng ghi–khôi phục và cộng dồn qua nhiều phiên → vi phạm I2 và làm lệch `best_time`; chỉ điểm gọi `markSolved` mới làm tròn (`.inSeconds` của tổng) như hiện tại (app.dart:644–648) |
| `updated_at` | thời điểm ghi | Để UI-4 chọn "ván dở mới nhất" cho thẻ Continue (OP-4(a)) và sắp xếp danh sách ván dở |

Không lưu: hình dạng mảnh (§0.1.4), trayScroll/selection/
hint/drag (§1.1), ảnh (suy từ asset). Dạng vật lý của
`placed`/`tray_order` trong bảng (cột JSON text hay bảng con)
là chi tiết cài đặt ghim ở PR feat theo OP-6, với một ràng
buộc cứng: **mỗi lần ghi (upsert hoặc xóa) của một bản lưu
là một thao tác nguyên tử** — một câu lệnh trên một hàng, hoặc
mọi câu lệnh bọc trong một `transaction` của drift — để app bị
kill giữa chừng chỉ để lại bản lưu cũ trọn vẹn hoặc bản mới
trọn vẹn, không bao giờ trộn. Contract ghim nội dung logic và
vòng tròn qua `Board.fromMap` / `TrayOrder.fromList` (hai hàm
này kiểm chứng dữ kiện **của riêng chúng** khi đọc; kiểm chéo
giữa các trường do §2.5 bổ sung — hai hàm này không tự làm).

### 2.2 Điểm ghi (OP-1 đã chốt (a))

- Ghi sau mỗi lần bàn đổi — đúng hai điểm
  ở §1.1 (`_resolvePlacement` sau khi áp lệnh; nhánh
  `UnplacePiece` trong `_onPointerEnd`) — **và** khi
  lifecycle chuyển `paused`, **và** khi rời màn chơi
  (dispose/pop) để `elapsed_ms` không bị cũ. Ghi là
  upsert theo khóa (image_id, grid_size), bất đồng bộ,
  lỗi ghi chỉ debug-log như lệ `markSolved` ở app.dart
  (:650–652: lỗi ghi không bao giờ crash ván đang chơi).
- **Chặn ghi sau hoàn thành:** khi `_board.isComplete`
  (board.dart, `isComplete`) màn chơi **không** phát lệnh
  ghi lưu nào, kể cả ở `_resolvePlacement` của mảnh cuối;
  từ lúc `_fireCompleted` chạy, màn chơi đặt cờ đã-hoàn-thành
  và mọi điểm ghi còn lại (`paused`, dispose/pop) bỏ qua. Xóa
  bản lưu khi solved chỉ do app làm (§2.4.1). Không có cờ này,
  lần ghi ở dispose khi rời màn chơi sang màn hoàn thành sẽ
  tạo lại bản lưu vừa xóa — phá I3.
- **Thứ tự ghi:** mọi lệnh ghi/xóa bản lưu của một màn chơi
  đi qua một chuỗi tuần tự duy nhất (mỗi lệnh nối vào Future
  của lệnh trước, lỗi của lệnh trước không chặn lệnh sau), để
  thứ tự tới DB đúng thứ tự phát ra và bản lưu cuối luôn là
  trạng thái cuối. Gesture handler chỉ nối lệnh vào chuỗi,
  không await (I4).
- Lựa chọn (b)/(c) đã bị loại khi OP-1 chốt (a) — ca
  test §4 chỉ viết cho (a).
- **Bất biến ghi:** bản lưu chỉ tồn tại khi có ≥ 1 mảnh đã
  đặt (OP-7(a)); một lần ghi mà `placed` rỗng = xóa bản
  lưu thay vì ghi.

### 2.3 Điểm khôi phục

- Tầng app (app.dart): OP-3 đã chốt (a) — popup hiện ở mode
  select. Vì khóa bản lưu là (image_id, grid_size) (OP-4(a)),
  một puzzle có thể có tới một bản lưu cho mỗi grid trong
  `GameConfig.gridSizes`. Quy tắc: khi người chơi xác nhận
  bắt đầu với grid G ở mode select, app hỏi DAO bản lưu của
  đúng (asset.id, G); có → popup Continue/New game cho đúng
  bản đó; không → đi `_startJigsaw` như hiện tại, không popup.
  Continue → đi tiếp `_startJigsaw` với grid G (chính là grid
  của bản lưu — không có đường nào mở bản lưu với grid khác);
  New game → xóa đúng bản (asset.id, G), các bản của grid khác
  giữ nguyên, rồi đi như hiện tại. Masterpiece chỉ có chip lưới
  lớn nhất nên chỉ có thể có bản lưu ở grid đó.
- Tầng màn chơi: `JigsawPlayScreen` nhận thêm một đầu vào
  tùy chọn mang bản lưu (dạng map của engine hoặc đối
  tượng bản lưu của DAO — chi tiết ở PR feat). Có bản lưu
  thì `initState` dựng `_board = Board.fromMap(...)` và
  `_trayOrder = TrayOrder.fromList(...)` thay cho
  `Board.square`/`TrayOrder.shuffled` (:174–179); không
  có thì hành vi ván mới **giữ nguyên từng dòng** (đây là
  bất biến để toàn bộ test khóa jigsaw xanh nguyên — §1.5).
  Đồng hồ: OP-2 đã chốt (a) — offset đã-lưu được cộng vào
  mọi lần
  đọc elapsed (kể cả giá trị `onCompleted` mang đi);
  `_stopwatch` vẫn chạy từ lúc ảnh decode như hiện tại.

### 2.4 Điểm xóa

1. **Khi solved:** `_onPuzzleCompleted` (app.dart) xóa bản
   lưu của (asset.id, gridSize của màn vừa chơi — app phải
   truyền grid này vào đường completed) — cùng nhịp với
   `markSolved` nhưng trong **khối try riêng**, độc lập với
   kết quả `markSolved` (lỗi `markSolved` không được làm bỏ
   qua lệnh xóa và ngược lại; lỗi xóa chỉ debug-log, không
   chặn màn hoàn thành). Đây là điểm xóa bắt buộc: puzzle đã
   solved mà Continue còn trỏ vào là hứa sai (P6).
2. **Khi đưa hết mảnh về khay** (OP-7(a)): lần ghi với
   `placed` rỗng tự nó là lệnh xóa (§2.2).
3. **Khi người chơi chọn New game** ở popup OP-3(a), hoặc
   bấm xóa ván ở bề mặt Continue (hành vi xóa của đối thủ:
   Magic và Crown đều có icon thùng rác trên thẻ ván dở —
   HANDS-ON.md dòng 76, 89): xóa đúng bản lưu đó. Bề mặt
   xóa thuộc UI-4 nếu nằm trên Shelf; ở SAVE-1 chỉ ghim
   hàm xóa của DAO tồn tại và đúng khóa.

### 2.5 Dữ kiện lưu hỏng — không được crash, không được kẹt

Bản lưu bị coi là hỏng khi **bất kỳ** bước giải mã/dựng nào
ném lỗi (mọi loại exception — `FormatException` của JSON,
`TypeError` khi ép kiểu, `ArgumentError`/`StateError` của
`Board.fromMap`/`TrayOrder.fromList`), **hoặc** khi một kiểm
chéo sau đây sai: (i) `gridSize` trong `placed` đã giải mã ==
cột `grid_size` == grid người chơi chọn; (ii) `grid_size` thuộc
`GameConfig.gridSizes`; (iii) độ dài `tray_order` ==
`grid_size²` == `board.totalPieces`; (iv) `board.placedCount
≥ 1` (OP-7(a)) và `!board.isComplete` (I3); (v) `elapsed_ms`
là số nguyên ≥ 0. Gặp bản lưu hỏng (dữ kiện từ phiên bản app
cũ hơn, ghi dở dang, sửa tay): app **xóa bản lưu đó và mở ván
mới như không có bản lưu**. Không hiện lỗi cho người chơi (không có hành động
nào của họ gây ra nó), không giữ lại để lần sau hỏng tiếp.
Ca SAV1-T1-08 gác bất biến này.

### 2.6 Hàm % tiến độ (cho UI-4)

Theo OP-5: `% = floor(100 × số mảnh isHome / tổng mảnh)`
của bản lưu. Hàm tính nằm ở tầng dữ kiện (cùng chỗ với hàm
đọc bản lưu — chi tiết file ở PR feat), nhận Board đã khôi
phục hoặc `placed` đã giải mã; UI-4 không tự tính lại từ
dữ kiện thô (một định nghĩa, hai nơi dùng: thẻ Continue +
badge tile).

### 2.7 Bất biến chung (mọi lựa chọn OP)

- **I1 — Ván mới không đổi:** không có bản lưu ⇒ đường đi,
  hành vi, hình ảnh, nhãn của ván mới giống hệt main
  `e75516e` (bằng chứng: suite khóa jigsaw + golden xanh
  nguyên, §1.5).
- **I2 — Khôi phục đúng 100%:** sau khôi phục, vị trí từng
  mảnh, thứ tự khay (và do đó số "Piece N"), grid, và thời
  gian đã chơi (OP-2(a) đã chốt) bằng đúng trạng thái lúc
  ghi cuối. Sai một mảnh là FAIL.
- **I3 — Solved là kết thúc:** solved ⇒ không còn bản lưu
  của (puzzle, grid) đó, ở mọi đường solved (kéo-thả và
  tap-to-place đều qua `_fireCompleted` chung —
  jigsaw_play_screen.dart:429).
- **I4 — Ghi lưu không bao giờ chặn chơi:** ghi/xóa là bất
  đồng bộ, lỗi chỉ debug-log; không await trong gesture
  handler (lệ markSolved ở app.dart).
- **I5 — Không hứa quá (P6):** % và Continue chỉ nói về
  ván dở thật đã lưu; không bề mặt nào của SAVE-1 hiện ván
  dở không tồn tại.

### 2.8 Blast radius

- Tầng data: bảng mới + migration đầu tiên của app (OP-6(a)
  đã chốt) — mọi người dùng hiện có nâng cấp từ schema 1;
  ca migration SAV1-T1-07 là cổng cứng. Ghim cơ chế:
  `schemaVersion => 2`; `AppDatabase` override `migration`
  trả `MigrationStrategy(onCreate: (m) => m.createAll(),
  onUpgrade: (m, from, to) async { if (from < 2) { await
  m.createTable(<bảng bản lưu>); } })` — onUpgrade chỉ **tạo
  thêm** bảng, không đụng `progress`/`settings`. Bằng chứng
  ở SAV1-T1-07: file DB v1 dựng bằng SQL thô (schema
  `progress`/`settings` như app_database.dart:13–39, có
  hàng dữ liệu, `PRAGMA user_version = 1`), mở bằng
  `AppDatabase(NativeDatabase(file))` → mọi hàng `progress`/
  `settings` còn nguyên giá trị (gồm `best_time`), bảng bản
  lưu tồn tại và rỗng, ghi–đọc được. UNIT-DB-15 sửa đúng một
  literal 1 → 2; không ca UNIT-DB nào khác đổi.
- Analytics: Continue đi qua `_startJigsaw` (app.dart:543–
  575) nên log analytics hiện có cũng bắn cho ván khôi phục;
  SAVE-1 không đổi tên/tham số sự kiện — chấp nhận và ghi
  nhận, không thêm sự kiện mới.
- app.dart: điểm hỏi bản lưu + popup (OP-3) + xóa khi
  solved — chạm đường vào ván của **mọi** puzzle, kể cả
  puzzle không có ván dở (phải đi qua như cũ — ca
  SAV1-T1-10). "Play again" (`_playScreen`, :588–591) không
  đi qua mode select nên không hỏi bản lưu và luôn mở ván
  mới; nhờ chặn ghi sau hoàn thành (§2.2) và xóa độc lập
  (§2.4.1) không còn bản lưu nào của ván vừa solved để nó
  vô tình trùng khóa.
- Màn chơi: thêm đường dựng từ bản lưu ở initState — điểm
  nhạy nhất; I1 là lưới an toàn.
- UI-4 phụ thuộc: định nghĩa % (§2.6), `updated_at` (OP-4),
  hàm đọc "mọi bản lưu" — UI-4 không bắt đầu trước khi
  SAVE-1 merge (quyết định thứ tự của Paul).

## §3 — Ngoài phạm vi

- Thẻ Continue + badge % trên Shelf, skin Shelf, tuyến
  đường sáng dần của theme — **UI-4** (dùng dữ kiện của
  bước này, không cài ở đây). Popup OP-3(a) là bề mặt duy
  nhất của SAVE-1, vì nó nằm trên đường vào ván.
- Khôi phục ván Words (§0.1.2).
- Đồng bộ đám mây / đa thiết bị — app không có tài khoản,
  không có nguồn nào đòi.
- Lưu trạng thái đang kéo dở, đang mở Preview, vị trí
  cuộn khay (§1.1 — trạng thái nhìn, không phải ván).
- Build phát hành / publish; đổi `best_time`/`markSolved`;
  đổi lưới/engine; sửa rubric/thresholds.

## §4 — Test mới (viết trước, ID tiền tố SAV1- — theo OP-0)

File mới (ghim): **`test/data/in_progress_dao_test.dart`**
(SAV1-T1-01, 05, 06, 07, 11) và
**`test/features/jigsaw_play/jigsaw_restore_test.dart`**
(SAV1-T1-02, 03, 04, 08, 09, 10, 12, 13); golden popup §5.1
nằm trong **`test/features/mode_select/mode_select_continue_golden_test.dart`**.
**Mỗi test ghi mutant nó phải bắt.** Mỗi ID SAV1 là đúng
một `test`/`testWidgets` và phải chứa ít nhất một assert
dương trên hành vi mới (bản lưu tồn tại / khôi phục ra
trạng thái khác ván mới) — không ID nào được xanh trên
code main hiện tại.

**Vệ sinh trạng thái:** DB test mở bằng NativeDatabase trên
file thật theo khuôn app_database_test.dart (đóng–mở lại
trước assert bền); màn chơi dùng rng gieo hạt cố định như
suite hiện có; mọi ca đổi bề mặt/textScale phải
`addTearDown` trả lại (lệ WORDS-1/LAND-1).

- SAV1-T1-01 — **Vòng tròn DAO:** ghi bản lưu (puzzle P,
  grid 3; placed có ≥ 1 mảnh ở ô đúng và ≥ 1 mảnh ở ô sai
  với row ≠ column; tray_order là hoán vị không tăng dần
  và không giảm dần; elapsed_ms = 437000; updated_at là
  một mốc cố định khác 0) → đóng DB → mở lại → đọc lên
  bằng đúng từng trường (so sánh bằng, không so "≥"); đọc
  (P, grid 4) và (P khác, grid 3) trả rỗng. *Mutant:* đọc
  bỏ qua grid (đọc grid 4 vẫn ra bản grid 3) → đỏ;
  tray_order bị sắp lại tăng dần khi ghi → đỏ;
  elapsed_ms không ghi/ghi 0 → đỏ.
- SAV1-T1-02 — **Khôi phục đúng vị trí trên màn chơi:** dựng
  màn chơi với bản lưu có sẵn (mảnh ở ô nhà, mảnh ở ô sai
  tại ô row ≠ column, mảnh còn ở khay). `tray_order` của bản
  lưu là **hoán vị đầy đủ 0..n²−1, chứa cả id các mảnh đã
  đặt** (đúng §2: đặt mảnh không đổi tray_order). Dãy khay
  hiển thị kỳ vọng = tray_order đã lưu lọc bỏ id có trong
  placed (`visible`). Dãy này được chọn **khác** dãy khay
  hiển thị mà rng gieo hạt của test sinh cho ván mới cùng
  puzzle/grid, sau khi lọc cùng tập placed. Ca assert điều
  kiện tiền đề này trước, so trên dãy đã lọc, không so trên
  hoán vị thô. Assert qua overlay semantics: mảnh đã đặt
  mang nhãn "row … column …" đúng ô đã lưu; dãy "Piece N"
  ở khay, theo thứ tự hiển thị, bằng đúng dãy khay hiển thị
  kỳ vọng (so bằng cả dãy); không mảnh đã đặt nào xuất hiện
  trong khay; tổng số mảnh đã đặt + số mảnh ở khay hiển
  thị = n². *Mutant:* khôi phục bằng tray xáo mới thay vì
  tray_order đã lưu → dãy Piece N lệch → đỏ; placed bị đảo
  row/col → đỏ; khay hiển thị hoán vị đầy đủ không lọc
  `visible` → mảnh đã đặt lộ ở khay, tổng > n² → đỏ.
- SAV1-T1-03 — **Chơi tiếp trên ván khôi phục:** từ trạng
  thái SAV1-T1-02, đặt thêm một mảnh qua tap-to-place →
  bản lưu đọc lại chứa cả mảnh cũ lẫn mảnh mới, tray_order
  giữ nguyên hoán vị đầy đủ như bản gốc (tray_order không
  đổi khi đặt mảnh — cái thay đổi là khay hiển thị theo
  `visible`, mất đúng mảnh vừa đặt). Trước nước đi đó, sau
  `pumpAndSettle` và một lần gửi
  `AppLifecycleState.paused`, bản lưu đọc lại phải y nguyên
  bản gốc (placed, tray_order) — elapsed được phép tăng.
  *Mutant:* lần ghi sau khôi phục ghi đè bằng trạng thái
  ván-mới (mất mảnh cũ) → đỏ; điểm ghi chạy trước khi áp
  bản lưu (bàn rỗng ghi đè/xóa bản lưu) → đỏ ở nửa đầu.
- SAV1-T1-04 — **Xóa khi solved (I3):** ván khôi phục còn
  thiếu đúng 1 mảnh → đặt mảnh cuối → solved → bản lưu
  của (puzzle, grid) không còn — kiểm sau `pumpAndSettle`,
  sau một lần `AppLifecycleState.paused`, và sau khi đóng–
  mở lại DB; `progress` có dòng solved như thường.
  *Mutant:* điểm ghi theo nước đi của mảnh cuối hạ cánh
  sau lệnh xóa (bản lưu sống lại) → đỏ; ghi khi pause sau
  solved tạo lại bản lưu → đỏ; `_onPuzzleCompleted` quên xóa →
  đỏ; xóa nhầm bản lưu của grid khác → đỏ ở nửa sau của ca
  (có sẵn bản lưu grid khác trước khi solved).
- SAV1-T1-05 — **Ghi đè cùng khóa:** ghi bản lưu lần 1 (1
  mảnh), ghi lần 2 (3 mảnh, updated_at mới hơn) → đọc lên
  là lần 2, DB chỉ có 1 dòng cho khóa đó. *Mutant:* ghi
  thành 2 dòng (insert thay vì upsert) → đỏ.
- SAV1-T1-06 — **Nhiều ván dở song song (OP-4(a)):** bản
  lưu cho (puzzle A, grid 3), (puzzle A, grid 6),
  (puzzle B, grid 3) cùng tồn tại; hàm "ván mới nhất" trả
  đúng bản có updated_at lớn nhất; hàm liệt kê trả đủ 3.
  *Mutant:* khóa chỉ theo image_id (grid 6 đè grid 3) →
  đỏ; "mới nhất" tính theo image_id thay vì updated_at →
  đỏ.
- SAV1-T1-07 — **Migration 1→2 giữ nguyên dữ liệu cũ
  (OP-6(a) đã chốt).** Dựng file schema 1 THẬT bằng SQL
  thô, không qua AppDatabase (khi feat tồn tại,
  AppDatabase đã là version 2, không còn tạo được file
  v1): mở `NativeDatabase(file)` với một
  `QueryExecutorUser` có `schemaVersion == 1` và
  `beforeOpen` rỗng; chạy DDL của hai bảng `progress`,
  `settings` chép nguyên từ `lib/data/app_database.g.dart`
  tại main commit `3ac621159c8aad0236585d398ed5436dba559d2f`
  (sha256 file đó ghi trong comment test); chèn 2 hàng
  `progress` (một hàng `best_time` = 95, một hàng
  `best_time` NULL, mode khác nhau) và 2 hàng `settings`.
  Tiền đề bắt buộc assert trước khi đóng: `PRAGMA
  user_version` của file = 1. Đóng executor thô.
  Mở `AppDatabase(NativeDatabase(file))`, rồi assert:
  (1) mọi hàng `progress`/`settings` cũ đọc lại đúng
  từng trường (`solved_at` so theo epoch, `best_time`
  NULL giữ NULL);
  (2) bảng `in_progress` tồn tại, rỗng, nhận một insert
  và đọc lại được;
  (3) `PRAGMA user_version` đọc qua `customSelect` của
  chính AppDatabase = 2 (KHÔNG dùng getter
  `schemaVersion` làm bằng chứng — getter là hằng);
  (4) đóng, mở lại cùng file bằng AppDatabase:
  `user_version` vẫn = 2, hàng `in_progress` vừa ghi còn
  nguyên, hàng cũ còn nguyên.
  *Mutant phải đỏ:* migration drop-and-recreate (mất
  hàng cũ); migration không tạo `in_progress` (insert
  lỗi); migration chạy lại/xóa `in_progress` ở mỗi lần
  mở (bước 4); không nâng version file (bước 3/4).
- SAV1-T1-08 — **Dữ kiện lưu hỏng (§2.5):** một `testWidgets`
  duy nhất, lặp qua sáu biến thể. Mỗi vòng lặp dùng DB file
  mới và `addTearDown` đóng DB. Các biến thể:
  (a) `placed` có hai mảnh cùng một ô;
  (b) `placed` có ô ngoài lưới (row hoặc column ∉ 0..n−1);
  (c) `placed` chứa id ngoài 0..n²−1;
  (d) `tray_order` thiếu một id của 0..n²−1;
  (e) `tray_order` dài đúng n², trong đó một id bị thay bằng
  bản sao của một id khác (trùng một id, thiếu một id);
  (f) `tray_order` dài đúng n², trong đó một id bị thay bằng
  id ngoài 0..n²−1 (ví dụ n²).
  Mọi trường khác của bản lưu đều hợp lệ; riêng `tray_order`
  là hoán vị đầy đủ ở (a)–(c). Ca assert tiền đề
  `tray_order.length == n²` ở (e) và (f) trước khi ghi bản
  lưu. Với mỗi biến thể: vào puzzle
  theo đường OP-3(a) với chip đặt đúng grid đã lưu →
  Continue → app mở ván mới bình
  thường của grid đã lưu (mọi mảnh ở khay, số mảnh khay =
  n²); DAO đọc (P, grid) trả rỗng, tức bản lưu hỏng đã bị
  xóa; không exception lọt ra (`tester.takeException()` là
  null). Sau đó thoát và vào lại puzzle đó lần hai, chip
  vẫn đặt đúng grid đã lưu (theo §2.3, chip grid khác thì
  không có popup dù bản lưu còn — ca sẽ xanh rỗng): không
  có popup Continue, không exception. *Mutant:* lỗi fromMap
  bị nuốt nhưng bản lưu giữ lại → lần mở thứ hai vẫn có
  bản lưu hỏng → đỏ; lỗi làm crash → đỏ; validator chỉ
  kiểm độ dài `tray_order` (bỏ sót trùng/ngoài khoảng) →
  (e) hoặc (f) đỏ.
- SAV1-T1-09 — **Đồng hồ cộng dồn (OP-2(a) đã chốt):** bản
  lưu có elapsed_ms = 600000 → khôi phục → hoàn thành
  ván → giá trị elapsed mà `onCompleted` mang đi, quy ra
  mili-giây, nằm trong khoảng
  [600000 + Δ, 600000 + Δ + 2000] mili-giây với Δ là thời
  gian phiên (tính bằng mili-giây) đo bằng cơ chế điều
  khiển đồng hồ của suite hiện có (ghim ở PR test), và
  `best_time` ghi đúng floor(giá trị mili-giây đó / 1000)
  giây (`.inSeconds` của tổng, app.dart:644–648); một nước
  đi giữa phiên ghi bản lưu với elapsed_ms trong cùng dạng
  khoảng.
  *Mutant:* offset bị bỏ khi đọc (elapsed chỉ tính phiên
  khôi phục) → đỏ; offset cộng hai lần (≥ 1200000) → đỏ;
  bản lưu giữa phiên chỉ ghi thời gian phiên → đỏ.
- SAV1-T1-10 — **Đường vào có/không có ván dở (OP-3, quy
  tắc §2.3):** widget test ở tầng app/mode select, một
  `testWidgets` duy nhất gồm bốn phần, mỗi phần dùng DB file
  mới; G1, G2 là hai phần tử khác nhau của
  `GameConfig.gridSizes`, P và Q là puzzle không phải
  Masterpiece. (a) P có bản lưu (P, G1), chip đặt G1, bấm
  Jigsaw → popup OP-3(a) xuất hiện: có Continue + New game,
  hiện tên puzzle và mảnh ghép tiến độ mang % theo §2.6, trình đọc màn hình đọc đúng số đó một lần; đóng popup bằng back →
  bản lưu (P, G1) còn nguyên từng trường và không vào ván;
  mở lại popup, chạm ngoài → như back; mở lại, Continue →
  vào ván khôi phục grid G1 (mảnh đã đặt mang nhãn
  "row … column …" đúng ô đã lưu). (b) P có bản lưu (P, G1)
  và (P, G2), chip đặt G1, bấm Jigsaw → popup → New game →
  (P, G1) bị xóa, (P, G2) còn nguyên từng trường, vào ván
  mới grid G1 (không mảnh nào mang nhãn "row … column …").
  (c) P chỉ có bản lưu (P, G1), chip đặt G2, bấm Jigsaw →
  không popup, vào thẳng ván mới grid G2 (không mảnh nào
  mang nhãn "row … column …"), bản lưu (P, G1) còn nguyên
  từng trường. (d) Q không có bản lưu nào → đường vào
  **y hệt hiện tại**, không popup, không bước thêm.
  *Mutant:* đóng popup xóa bản lưu → đỏ ở (a); popup thiếu
  % → đỏ ở (a); Continue mở ván mới thay vì khôi phục → đỏ
  ở (a); New game xóa mọi bản lưu của puzzle (bỏ qua grid)
  → đỏ ở (b); popup tra bản lưu theo image_id bỏ qua grid
  (hiện popup cho bản G1 khi chip đặt G2) → đỏ ở (c); popup
  hiện cả khi không có bản lưu → đỏ ở (d).
- SAV1-T1-11 — **% tiến độ (§2.6, OP-5):** unit test hàm
  %: lưới 3 (9 mảnh) với 1 mảnh isHome + 2 mảnh đặt sai ô
  → % = 11 (floor(100/9)); 0 mảnh home → 0; đủ 9 home
  không xảy ra trên bản lưu thật (đã solved = đã xóa)
  nhưng hàm vẫn trả 100 cho đầu vào tổng quát. *Mutant:*
  tử số đếm mọi mảnh đã đặt (ra 33) → đỏ; làm tròn lên
  thay vì xuống (ra 12) → đỏ; làm tròn gần nhất → 56
  (ở fixture 5/9 của PR test) → đỏ.
- SAV1-T1-12 — **Không lưu ván rỗng (OP-7(a)):** mở ván,
  không đặt mảnh nào, rời màn (và một lần
  `AppLifecycleState.paused` trước đó) → không có bản lưu;
  đặt 1 mảnh → bản lưu **có** (neo dương) → đưa mảnh về
  khay → bản lưu không còn (kiểm ngay, trước khi rời màn)
  → rời màn → vẫn không có bản lưu.
  *Mutant:* ghi bản lưu ngay khi mở ván (trước nước đi
  đầu) → đỏ ở nửa đầu; ghi với placed rỗng thay vì xóa →
  đỏ ở nửa sau.
- SAV1-T1-13 — **Điểm ghi theo nước đi (OP-1(a) đã chốt):**
  đặt 1 mảnh bằng kéo-thả và 1 mảnh bằng tap-to-place,
  **không rời màn** → bản lưu đã có đủ 2 mảnh (ghi xảy ra
  tại điểm đổi bàn, không chờ thoát). *Mutant:* chỉ ghi
  ở dispose → đỏ. Nửa sau: không đổi bàn, bơm thêm thời
  gian rồi gửi `AppLifecycleState.paused` → elapsed_ms
  của bản lưu tăng tương ứng, placed/tray_order không đổi.
  *Mutant:* không ghi khi pause (elapsed đứng ở nước đi
  cuối) → đỏ ở nửa sau.

**Danh sách đỏ kỳ vọng ở PR test:** toàn bộ SAV1-T1 đỏ vì
hành vi chưa có (chưa bảng/hàm lưu, chưa đường khôi phục,
chưa popup); cộng `UNIT-DB-15` (OP-6(a) đã chốt — mục §1.4).
Suite cũ ngoài danh sách đó phải xanh nguyên — đỏ ngoài
danh sách là DỪNG và báo issue #2 (lệ các bước trước).

## §5 — Golden và tests.lock (sửa có kiểm soát, phạm vi ghim)

### 5.1 Golden

- **OP-3 đã chốt (a) (popup):** cộng golden cho popup
  Continue/New game tại mode select — một Sáng + một Tối
  (tiền lệ UI-2: bề mặt mới khóa cả hai theme; UI-3: thêm
  golden trạng thái mới cạnh golden cũ), bề mặt/khuôn chụp
  theo khuôn golden mode_select hiện có, trong file
  `test/features/mode_select/mode_select_continue_golden_test.dart`;
  dữ kiện cố định: puzzle đầu tiên của bộ nội dung test,
  grid 3, bản lưu 3 mảnh đúng ô (% = 33), textScale 1.0.
  Tên file: `mode_select_continue.png` +
  `mode_select_continue_dark.png`.
- Golden hiện có **không** tạo lại ở bước này: ván mới
  không đổi hình (I1). Golden ngoài danh sách này đổi byte
  = DỪNG và báo issue #2 (lệ WORDS-1/LAND-1).

### 5.2 Quy tắc khóa

- `harness/tests.lock`: cộng mục cho các file test mới §4
  và golden mới §5.1; cập nhật hash của
  `test/data/app_database_test.dart` do OP-6(a) làm sửa
  `UNIT-DB-15` có kiểm soát. Không sửa mục nào khác.
- Golden sinh từ feat thật bằng `--update-goldens` (chạy
  cả file — bài học LAND-1), đẩy qua tree-sync PC như lệ;
  hash đọc ngược đối chiếu sau khi đẩy.

## §6 — Giả lập và máy thật

### 6.1 Ma trận giả lập (khuôn LAND-1 §6.1)

- 5 AVD như các lượt trước; APK profile +
  `--dart-define=GAME_SEED=42` build từ main chứa SAVE-1;
  Maestro theo nhãn semantics + `adb screencap`.
- **Kịch bản riêng của bước này (chuẩn PASS):** trên ít
  nhất 2 thiết bị (1 điện thoại + 1 tablet), hai lượt:
  (A) mở một puzzle → đặt 2 mảnh đúng ô + 1 mảnh sai ô
  (row ≠ column), ghi lại nhãn semantics của **mọi** mảnh
  đã đặt và chuỗi "Piece N" của toàn khay (Maestro đọc
  nhãn, không chỉ ảnh) → thoát về Shelf → **force-stop**
  → mở lại → vào puzzle theo OP-3(a) → Continue → nhãn
  của cả 3 mảnh đúng ô đã ghi, chuỗi Piece N khay khớp
  từng phần tử; (B) như (A) nhưng sau nước đi cuối bấm
  Home (không thoát màn) rồi **force-stop** → khôi phục
  đúng như (A). Thêm: hoàn thành nốt ván → vào lại puzzle
  đó → **không còn popup** Continue/New (Shelf Continue là
  UI-4). Ghi chú: với GAME_SEED cố định, so khay chỉ là
  kiểm hồi quy; mutant xáo lại khay do SAV1-T1-02 bắt.
- Các màn còn lại **không hồi quy** so với bảng RESULTS.md
  của LAND-1. Giới hạn giả lập ghi như LAND-1 §6.1.

### 6.2 Máy thật (A23 của Paul) — cổng phát hành, không chặn merge

- Kịch bản tay: chơi dở một ván thật (đặt vài mảnh, có
  mảnh đúng có mảnh sai) → gạt app khỏi recent / khóa máy
  → mở lại → khôi phục đúng từng mảnh (đối chiếu ảnh chụp
  hai thời điểm — đúng phương pháp hands-on đối thủ đã
  dùng để kiểm Crown/Magic).
- Kiểm thêm: đồng hồ ở màn hoàn thành sau khi chơi nốt
  ván khôi phục (khớp ngữ nghĩa OP-2 đã chốt — cộng dồn
  thì tổng lớn hơn thời gian phiên cuối, đọc bằng mắt và
  ghi số vào hồ sơ).
- TalkBack thủ công: popup OP-3(a) đọc được tên
  puzzle + % + hai nút theo đúng nhãn.

## §7 — Phạm vi file theo PR + CODEOWNERS

Paul là code owner duy nhất (như lệ); lời duyệt tính cho
đúng head lúc đăng. Đường dẫn dưới đây là **phạm vi
ghim**; feat chạm file ngoài bảng này thì dừng và báo.

| PR | Đường chạm chính | Paul duyệt gì trên PR đó |
|---|---|---|
| Contract | `harness/contracts/SAVE-1.md` (tên theo OP-0) | Lời duyệt thống nhất §0, ghi rõ OP-0..OP-7 |
| Test | file test mới §4, golden §5.1 (tree-sync PC), `harness/tests.lock`, sửa khóa `UNIT-DB-15` (OP-6(a) đã chốt) | Danh sách đỏ kỳ vọng §4 + các ca §4 + phạm vi golden §5 |
| Feat | `lib/data/app_database.dart` + `.g.dart` (bảng mới + schemaVersion 2 + migration (OP-6(a) đã chốt); chạy drift codegen), `lib/data/progress_dao.dart` + `.g.dart` (hàm lưu/đọc/liệt kê/xóa ván dở + hàm %), `lib/features/jigsaw_play/jigsaw_play_screen.dart` (đường dựng từ bản lưu ở initState + điểm ghi §2.2 + offset đồng hồ (OP-2(a) đã chốt)), `lib/app.dart` (hỏi bản lưu + popup OP-3 + xóa khi solved); bề mặt popup (OP-3(a) đã chốt) tại `lib/features/mode_select/mode_select_screen.dart` hoặc widget mới cùng thư mục; `tool/check_e_step.sh` nhánh SAVE-1 (§8) + `tool/evaluate.sh` một dòng, `harness/MUSE_STEPS.md`, `harness/progress.md` | Nội dung feat đúng contract + §0 đã chốt; một dòng ci.yml SAVE-1 áp qua web UI trên nhánh feat (phòng gửi file hoàn chỉnh + link edit như lệ) |

Không PR nào của bước này sửa `.github/CODEOWNERS`,
`harness/ux_rubric.md`, `harness/thresholds.yaml`,
`lib/engine/**` (cơ chế toMap/fromMap đã đủ — cần sửa
engine là dừng và báo), `content/`, `config/`, `.maestro/`.

## §8 — Nhánh cổng `check_e_step.sh SAVE-1` (ghim)

(Cùng khuôn nhánh LAND-1; feat cài đúng định nghĩa này,
không tự nới.)

- File phải tồn tại: `lib/data/app_database.dart`,
  `lib/data/progress_dao.dart`, các file test mới §4, các
  golden §5.1.
- Không test bị skip trong các file test mới (grep
  `skip:`/`@Skip(`/`markTestSkipped(` như lệ).
- Mọi ID `SAV1-T1-01`..`SAV1-T1-13` có mặt trong đúng file
  test ghim ở §4 (mỗi ID đúng một lần).
- `schemaVersion` trong app_database.dart bằng 2, có
  `MigrationStrategy`, có `onUpgrade` và trong đó có
  `createTable` (grep bốn dấu hiệu); không có `deleteTable`
  /`DROP TABLE` trong app_database.dart; tests.lock có mục
  cho mọi file test và golden mới.
- `git diff --name-only origin/main...HEAD` không chứa
  đường nào thuộc `lib/engine/`, `content/`, `config/`,
  `.maestro/`, `.github/CODEOWNERS`, `harness/ux_rubric.md`,
  `harness/thresholds.yaml`.
- Cấm `Color(0x`/`Colors.` trong `lib/features/` (cổng
  UI-1 giữ nguyên); cấm filter/shader trong thư mục bề
  mặt mới (lệ UI-3 C4).
- Không giá cứng trong `lib/` (cổng đứng yên).
- Xanh thì in đúng `check_e_step: OK for SAVE-1`.

## §9 — Điều kiện xong bước này

CI 5/5 trên PR feat và trên main sau merge;
`check_e_step.sh SAVE-1` OK; `verify_tests_lock` OK;
**diff `test/` + `tests.lock` giữa nhánh test và nhánh
feat rỗng** (lệ chồng các bước trước); golden ngoài §5.1
đổi byte thì DỪNG và báo issue #2; trên nhánh feat và
main toàn bộ suite xanh (gồm mọi SAV1-T1 và UNIT-DB-15 đã
sửa) — danh sách đỏ §4/§1.4 chỉ áp cho PR test; ma trận giả lập
§6.1 đạt chuẩn PASS (khôi phục đúng 100% sau force-stop
là điều kiện cứng); bước 9 trên main PASS. Hàng đợi
trong `harness/MUSE_STEPS.md` cập nhật: SAVE-1 xong →
**UI-4** (nay đã có dữ kiện ván dở để dựng thẻ Continue);
mode select §0.5(b) và trần cache §0.5(c) của WORDS-1 giữ
nguyên vị trí; UI-3.1 sau UI-4. Nghiệm thu máy thật §6.2
là cổng phát hành, không chặn merge.

## §10 — Bảng duyệt (tóm tắt cổng người)

| Cổng | Ai | Ở đâu | Điều kiện qua |
|---|---|---|---|
| Contract | Paul (code owner) | PR contract | Comment duyệt nguyên câu §0, ghi rõ OP-0..OP-7 |
| Test | Opus soát → Paul duyệt | PR test | Opus OK trên đúng head; Paul duyệt danh sách đỏ kỳ vọng + sửa khóa §1.4/§5 |
| Feat | Opus soát → Paul duyệt + áp ci.yml | PR feat | Opus OK trên đúng head; Paul duyệt; CI 5/5 |
| Merge | Theo luồng game đã chốt (Claude merge / ủy quyền khi còn hiệu lực) | — | Ba khóa đủ: Opus OK + Paul duyệt đúng head + CI 5/5 |
| Phát hành | Paul | A23 + build kế tiếp | Nghiệm thu §6.2; không tự publish |

## §11 — Hồ sơ lý do (5 trường, rubric §5.2(c))

- **Quyết định:** xây tầng lưu ván Jigsaw đang dở (bản
  lưu theo (puzzle, grid) gồm placed + thứ tự khay +
  thời gian đã chơi), ghi theo nước đi, khôi phục đúng
  100% khi vào lại, xóa khi solved — làm thành bước
  riêng SAVE-1 trước UI-4.
- **Lý do:** Paul chốt OP-1 của UI-4 = B ngày 12/12/2026
  sau bằng chứng hands-on: cả 3 đối thủ lớn đều giữ ván
  dở thật và khôi phục đúng từng mảnh; PaperFox hiện vào
  lại giữa chừng là mất ván (quan sát ma trận 11/12).
  Không có tầng dữ kiện này, thẻ Continue của UI-4 chỉ
  trỏ được "puzzle chưa solved" — hứa ít hơn chuẩn thị
  trường đã đo.
- **Nguyên tắc tâm lý theo số** (rubric §5.2): **P2 —
  Flow bất biến** (công sức đã bỏ vào ván không bao giờ
  mất; người chơi quay lại đúng mạch đang dở); **P6 —
  khớp kỳ vọng** (Continue nghĩa là ván dở thật, % tính
  trên mảnh đúng ô — không thưởng đặt sai, không hiện
  ván không tồn tại); **P1 — nơi trú ẩn** (không đếm
  ngược, không phạt bỏ dở — ván dở nằm yên chờ, xóa là
  quyền của người chơi). Không chạm P3/P4/P5.
- **Nhịp phiên:** nhịp 1 (quay lại ≤ 1 chạm — hoàn tất
  ở UI-4 bằng dữ kiện của bước này) và nhịp 2 (vào ván
  không ma sát: khôi phục trong suốt, không bước xác
  nhận thừa ngoài lựa chọn OP-3 đã chốt).
- **Phương án đã loại:** Continue suy từ solved (OP-1
  phương án A của UI-4 — Paul đã bác bằng quyết định
  12/12 sau bằng chứng đối thủ); lưu seed thay vì hoán
  vị khay (E3 đã loại từ trước — số Piece N sẽ nhảy);
  lưu trạng thái Words trong cùng bước (ngoài bằng
  chứng, ngoài quyết định); nhét JSON vào settings
  (OP-6(b) — đã loại khi OP-6 chốt (a) bảng thật,
  12/12/2026).

## Sự kiện đã kiểm chứng (sự kiện → nguồn)

1. Paul chốt OP-1 UI-4 = B (khôi phục ván dở thật) và
   làm thành bước riêng trước UI-4, 12/12/2026 → chỉ
   đạo của Paul trong phòng build ngày 12/12/2026;
   cập nhật tương ứng đã ghi vào nháp UI-4 §0.2 OP-1.
2. Cả 3 đối thủ chơi thử (Magic, Crown, Jigsawscapes)
   giữ ván dở thật, khôi phục đúng 100% vị trí mảnh;
   Magic + Crown hiện popup có nút Continue khi vào
   lại; Crown hiện % trên thẻ ván dở →
   `~/workspace/puzze-game/ui4-competitor-research/hands-on/HANDS-ON.md`
   dòng 76–77 (Magic), 88–94 (Crown), 104–107
   (Jigsawscapes); tổng hợp `RESEARCH.md` cùng thư mục.
3. Mẫu Continue đề xuất cho UI-4: thẻ riêng số % chữ
   lớn + badge % trên tile →
   `~/workspace/puzze-game/ui4-progress-patterns/PATTERNS.md`
   (Mẫu 2 + Mẫu 3; bảng Top 3 ván dở, dòng 120–124).
4. Trạng thái ván nằm ở `_board`/`_trayOrder` trong
   State màn chơi, khởi tạo ván mới ở initState, không
   đường khôi phục → `lib/features/jigsaw_play/jigsaw_play_screen.dart:92–93, 174–179`
   tại main `e75516e`.
5. Bàn chỉ đổi qua `_resolvePlacement` (:450) và nhánh
   `UnplacePiece` (:412) → cùng file.
6. Engine có sẵn vòng tròn lưu/khôi phục đã kiểm chứng:
   `Board.toMap/fromMap` (board.dart:251/53),
   `TrayOrder.toList/fromList` (tray_order.dart:70/33);
   lệ "lưu hoán vị, không lưu seed" → doc của
   `TrayOrder.fromList`.
7. Hình dạng mảnh suy xác định từ (asset id, grid),
   không cần lưu → `piece_shape.dart:81`;
   jigsaw_play_screen.dart initState.
8. Đồng hồ: Stopwatch chạy từ decode ảnh (:194), dừng
   ở `_fireCompleted` (:429–432); màn chơi không hiển
   thị Time → jigsaw_play_screen.dart:107, 194, 429.
9. `best_time` ghi từ `elapsed.inSeconds` qua
   `_onPuzzleCompleted` → markSolved →
   `lib/app.dart:606–614, 644–648`;
   `lib/data/progress_dao.dart:30–56`.
10. Đường vào ván: puzzle select → mode select (grid
    chốt tại đây, [3,4,6]) → `_startJigsaw` → màn chơi
    → `lib/app.dart:543–614`;
    `lib/features/mode_select/mode_select_screen.dart`
    (doc đầu file); `lib/services/game_config.dart:24`.
11. DB hiện tại: 2 bảng (progress, settings),
    schemaVersion 1, chưa từng có migration; DAO có 5
    hàm, không hàm nào về ván dở →
    `lib/data/app_database.dart:13–54`;
    `lib/data/progress_dao.dart:20–93`; grep
    MigrationStrategy trong `lib/` = rỗng.
12. `UNIT-DB-15` ghim schemaVersion == 1; test DB mở
    bằng file thật, đóng–mở lại →
    `test/data/app_database_test.dart:1–8, 317–320`;
    tests.lock dòng 52.
13. Vào lại Jigsaw giữa chừng mở ván mới hoàn toàn;
    persistence chỉ giữ số puzzle đã solved → hồ sơ ma
    trận 11/12/2026 (RESULTS.md, trích ở UI-4 §1.3);
    LAND-1 §3 xếp khôi phục ván dở là tính năng riêng.
14. Hàng đợi: LAND-1 → UI-4; SAVE-1 chen vào trước UI-4
    theo quyết định #1 → `harness/MUSE_STEPS.md:247`
    (hàng đợi LAND-1) + quyết định của Paul 12/12/2026.

## Chưa có nguồn — cấm tự điền

1. **Tên/đánh số của bước — đã giải quyết bởi OP-0:**
   giữ SAVE-1 / tiền tố `SAV1-` làm chính thức (Paul
   duyệt 16:56 AEDT 12/12/2026; xem §0.2). Giữ mục này
   để ghi vết: trước quyết định đó, "SAVE-1" chỉ là tên
   làm việc của phòng — không contract nào trước đây
   đặt tên cho bước này.
2. **Chữ và hình dạng chính xác của popup OP-3** (tiêu
   đề, nhãn nút ngoài hai động từ Continue/New đã có ở
   đối thủ, có thumbnail hay không): hands-on ghi hành
   vi và nút của đối thủ, không phải đặc tả chữ cho
   PaperFox — ghim ở PR test khi OP-3 chốt, theo khuôn
   nhãn hiện có của app.
3. **Cách làm tròn % của đối thủ:** Crown trưng 1% ở
   trạng thái 3 mảnh đặt/1 mảnh đúng-ô — một quan sát
   không đủ suy ra công thức của họ; OP-5 đề xuất công
   thức của PaperFox từ định nghĩa tử số, không khẳng
   định đó là công thức của Crown.
4. **Đối thủ lưu tại thời điểm nào** (mỗi nước đi hay
   khi thoát): hands-on chỉ chứng minh kết quả khôi
   phục sau force-stop, không quan sát được thời điểm
   ghi — OP-1 đề xuất từ yêu cầu chịu-được-force-stop
   của chính kịch bản kiểm, không gán cho đối thủ.
5. **Thời gian đã chơi của đối thủ khi khôi phục** có
   cộng dồn hay không: không quan sát được trong
   hands-on (không game nào trưng đồng hồ ván dở ở bề
   mặt đã đi qua) — OP-2 đề xuất thuần từ ngữ nghĩa
   `best_time` của PaperFox.
6. **Giới hạn tuổi thọ bản lưu** (ván dở để bao lâu thì
   tự xóa): không nguồn nào nói — nháp không đặt hạn;
   nếu Paul muốn hạn, ghi vào comment duyệt OP-4.
7. **Ván dở của puzzle đã bị khóa lại** (ví dụ hoàn
   tiền gói): app không có luồng hoàn tiền đã cài;
   không đặc tả — ngoài phạm vi cho tới khi có nguồn.

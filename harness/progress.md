# Progress — nhật ký harness

Định dạng: ngày, giai đoạn, ai làm, đã xong gì, kiểm chứng bằng gì, còn treo gì.

## 2027-01-01 — ALBUM-1 feat: vòng cập nhật main `9f92b81` sau khi PR #222 gộp (phòng build)

- Gộp main `9f92b81e0de0882a1aafbf993a41bbfda5332949` (đã gồm #221 ở `fd77528` và #222 ở `9f92b81`) vào nhánh `feat/album-1` từ head đóng băng `be9cfbc` đúng một lần (merge commit `c0e0fb7`). Xung đột và cách giải giữ hai phía: (1) `harness/tests.lock` — dựng lại khóa từ cây đã gộp, giữ 194 mục, verify trên cây đã gộp OK: trong 175 mục chung, 8 mục lấy hash phía #222 (`completion_dark`, `completion_landscape`, `completion_light`, `completion_masterpiece`, `completion_masterpiece_dark`, `completion_masterpiece_landscape`, `menu`, `menu_dark`), 26 mục giữ hash của nhánh, 0 mục cả hai phía cùng đổi; 22 mục của main thuộc các tệp bề mặt đã gỡ không quay lại; 19 mục ALBUM-1 của nhánh giữ nguyên. (2) `lib/theme/font_licenses.dart` — giữ cả hai khối: ghi chú bản Atkinson đã sửa cùng dòng "Modified version notice…" của #222 và mục giấy phép Berkshire Swash của nhánh; câu mở doc "the bundled" giữ nguyên. (3) 9 ảnh golden của bề mặt đã gỡ mà #222 sinh lại (`puzzle_select_masterpiece_dark`, `puzzle_select_owned_dark`, `puzzle_select_unowned_dark`, `theme_select_continue`, `theme_select_continue_dark`, `theme_select_dark`, `theme_select_drawer`, `theme_select_drawer_dark`, `theme_select_landscape`) — giữ phía xóa. (4) `harness/progress.md` tự gộp sạch; 3 dòng phía nhánh về gói erratum SAVE-1 được thay bằng trạng thái mới hơn của PR #221 trên main (cùng một mục, bản trên main là bản sửa sau).
- Full suite tại máy trên cây đã gộp (VM Linux, Flutter 3.50.1): lượt 1 bị môi trường VM giết ở +1.797 ca (tiến trình con của `vintage_long_name_test.dart` nhận SIGTERM — không kết luận); lượt 2 trọn vẹn: 2.857 ca, 2.855 đạt, 2 ca golden đỏ UI2-T5-03/UI2-T5-04 (`gallery_wall_unowned_dark`, `gallery_wall_masterpiece_dark` — mỗi ảnh lệch đúng 23 px = 0,01%, đúng vùng chữ số 0 của dòng đếm có số 0: hệ quả của font số 0 trơn từ #222 trên bề mặt tường chỉ có ở nhánh này; UI2-T5-02 `gallery_wall_owned_dark` đạt vì dòng đếm của nó không có chữ số 0). Sinh lại đúng 2 golden đó trên VM: hai lượt chụp liên tiếp trùng sha256 (`gallery_wall_unowned_dark` `54693532…`, `gallery_wall_masterpiece_dark` `25e5fc26…`), mọi golden còn lại của tệp `ui2_dark_goldens_test.dart` không đổi byte; sau sinh lại tệp đạt 13/13; `harness/tests.lock` khóa lại đúng 2 dòng, verify OK. `flutter analyze` sạch.
- Số đo lại bố cục tường trên cây đã gộp (ALB-T1-14, theo định nghĩa "khe chết" đã chốt ở gói quyết khe chết ngày 31/12/2026): đo ở đủ 11 cỡ §4, cả ở tầng widget (ô fixture) và bằng hàm layout với tỉ lệ thật của chủ đề Space — chồng lấn 0 ở mọi cỡ; khoảng cách giữa các ô trong một hàng đúng 10,00 dp (gapX) và giữa các hàng đúng 12,00 dp (gapY) ở mọi cỡ; phần thừa cuối hàng 0,00 dp ở mọi cỡ (hàng justified trọn bề ngang lưới); phần trống dưới hàng cuối 6,84–296,11 dp ở tầng widget và 3,37–261,33 dp với tỉ lệ thật Space — theo ý (b) của quyết khe chết, phần dưới hàng cuối KHÔNG tính là khe chết. Kết luận: không có khe chết theo định nghĩa đã chốt.
- Điểm "đường từ tranh ở Home tới tường" — ĐÃ CHỐT theo hướng (b) (quyết của chủ dự án ngày 31/12/2026, ghi nhận ở comment `8239332376` trên issue #2): tường chỉ mở từ dòng Collection Archive ở Home; chạm tranh ở Home vào màn chọn chế độ; hiệu ứng tranh bay về tường để bước sau, KHÔNG thuộc PR này. Code ở head này khớp quyết (đã kiểm trên cây đã gộp: lối mở tường duy nhất từ Home là `_openWall` trong `lib/app.dart`, nối với dòng Collection Archive qua `onOpenWall`; `onPaintingSelected` của Home đi qua `_openPuzzleFromWall` và mở `ModeSelectScreen`; đường thoát của ván mở từ tranh ở Home theo contract §1 — đích theo tên nút, không theo đường đã vào: "Back to Home" ở menu màn chơi về Home cho mọi ván; "Back to themes" ở màn hoàn thành về tường của chủ đề của tranh cho mọi ván, kể cả ván mở từ Home; đường về không gọi tên mới theo bề mặt đã vào (ván mở từ tường về tường cùng chủ đề, ván mở từ Home về Home)). Mô tả PR đã sửa câu "CÒN CHỜ QUYẾT" của điểm này thành đã chốt theo (b).
- CI: chạy trên head cuối của vòng này (số run ghi ở mô tả PR). Còn chờ: §5.3 (buổi thử người thật theo gói 1b) và §0 của chủ dự án trên head cuối.

## 2026-12-31 — Sửa số 0 trong game: glyph zero oval trơn cho Atkinson Hyperlegible (phòng build)

- Bối cảnh: quy định của chủ dự án — mọi bề mặt chữ PaperFox kiểm soát phải dùng số 0 oval trơn (ghi nhận issue #2 comment `8248679460`; AGENT-BRIEF §3). Cách sửa do chủ dự án chốt ở ghi nhận issue #2 comment `8249676609` (lời chat ngày 31/12/2026, chưa phải §0): cách (a) trong ba cách của comment `8248827495` — thay glyph zero ngay trong hai tệp TTF Atkinson, giữ nguyên bề rộng, giữ tên tệp và tên họ font, ghi bản đã sửa ở `lib/theme/font_licenses.dart`; PR riêng, gộp trước PR #212; phòng Game design soát, phòng build làm.
- Đã làm: glyph `zero` của Atkinson được dựng dạng gạch bằng contour ngoài + counter bị thanh gạch chéo cắt thành HAI contour; script fontTools gộp hai mảnh counter thành một contour oval duy nhất bằng chính các điểm gốc của font (mỗi mảnh có đúng một đoạn thẳng on-curve→on-curve là cạnh của thanh gạch; hai cung oval nối tiếp nhau tại hai điểm đó), contour ngoài giữ nguyên từng điểm. Áp cho cả Regular và Bold. `lib/theme/font_licenses.dart`: thêm đoạn ghi chú bản đã sửa trong tài liệu hàm và nối dòng "Modified version notice…" vào cuối entry giấy phép Atkinson (hiện trên trang giấy phép của app). Tên tệp, tên họ font, tệp OFL giữ nguyên. Trước khi sửa ở PR này, hai tệp TTF và tệp OFL trong repo trùng bản Google Fonts; sau khi sửa, chỉ hai tệp TTF là bản đã sửa (glyph `zero` như trên), tệp OFL giữ nguyên như bản Google Fonts, và bản OFL đóng gói không khai Reserved Font Name nào sau dòng bản quyền.
- Kiểm chứng glyph (đối chiếu chương trình giữa bản gốc và bản sửa, cả hai tệp): glyph duy nhất đổi là `zero`: số contour 3 → 2, thứ tự điểm đổi ở chỉ số 20–28 (Regular) và 22–30 (Bold), cờ của hai điểm cũng đổi; tổng số điểm giữ nguyên (Regular 29 = 12 ngoài + 17 counter gộp; Bold 31 = 14 + 17); bề rộng tiến giữ nguyên (Regular 648, Bold 652); bbox của `zero` giữ nguyên từng số (Regular (60,−12)–(588,680); Bold (45,−12)–(618,680)); bảng hmtx khác 0 glyph; cmap và bảng name không đổi; `zero.tf` là composite trỏ vào `zero` (offset −4 Regular, −15 Bold — không đổi), hình khai triển của nó nay là 2 contour và bề rộng riêng của nó giữ nguyên (639/632). sha256 font: Regular `7fb917c89019896d0b52ee84b7cbb3304c18cb90b19a62f5e32712bd23e97669` → `02ffcbb34de3d9f30df5d9154a363b375e78d6692054b6b0b006be95945c0db8`; Bold `5a3b0c8cc8ca545155150b4512a1fa248298df121c50d6557e651e61fbdab92f` → `3ea70d03c0a6c703dd0b6efa01c435126f01ae1ed8e9a0c549f384531aa773f8`. Đổ hình bằng FreeType (PIL) trước/sau: "0 10 2026 100" — số 0 hết gạch, vị trí các chữ số còn lại không xê dịch.
- Vòng sửa theo verdict `8252658130` (điểm chặn: hinting của `zero`): 53 byte lệnh hinting (bytecode) của glyph `zero` không còn khớp hình sau khi gộp counter — khi font được hinting bằng bytecode, nửa dưới của số 0 bị tô đặc (đo bằng FreeType với hinting mặc định (bytecode): tỉ lệ mực nửa dưới/nửa trên 1,66–1,83 ở Regular). Đã bỏ toàn bộ lệnh hinting của riêng `zero` ở cả hai tệp (53 → 0 byte); hình glyph, thứ tự điểm, cờ và số contour giữ nguyên từng điểm. Kiểm chứng bằng chương trình: so với head `f2ee036`, glyph duy nhất khác là `zero` và chỉ khác ở program; bảng hmtx giống hệt; bề rộng tiến của `zero` giữ nguyên (Regular 648, Bold 652), `zero.tf` vẫn là composite trỏ vào `zero` và bề rộng riêng giữ nguyên (639/632). sha256 font sau vòng sửa: Regular `58d9438a521b4f2d9e647f31438a620e78a6925d177cee6e4e6fae5e56288863`, Bold `de03dadfe257ce111bdbbd226221fe501035d3b21f9a5a9bd6a5a658df7427f3`. Đổ hình bằng Pillow (PIL) sau khi bỏ hinting, đếm pixel có mực, hàng pixel giữa tính vào nửa dưới: tỉ lệ mực nửa dưới/nửa trên của "0" về 0,91–1,01 ở các cỡ 16/42/200 ở cả hai tệp (trước khi bỏ, đo cùng bằng Pillow (PIL) theo cùng cách đếm đó ở cùng các cỡ 16/42/200: 1,15–1,67). Kiểm tại máy: `flutter analyze` No issues found; 18 tệp test có golden đạt 197/197 và 43/43 ảnh golden không đổi byte — vòng này không sinh lại golden nào và `harness/tests.lock` không đổi. Nit 5 của verdict: chủ dự án chốt sửa ngay trong PR này (ghi nhận issue #2 comment `8254547414`) — dòng D3 của `harness/contracts/UI-1.md` đã sửa cho đúng sự thật: hai file Atkinson Hyperlegible trong repo nay là bản đã sửa glyph `zero` theo PR này, không còn là bản tĩnh Google Fonts nguyên bản; ba file Fraunces giữ nguyên mô tả.
- Golden: môi trường sinh golden của phòng build (VM Linux, Flutter 3.50.1, framework revision `ae9b586f34`, engine hash `51379e6df48ea8ee7205623b90fe66491cad8df3`, Dart 3.14.0). Chạy trước 18 tệp test có golden: 197 đạt, 18 golden khác pixel — 17 tệp khác nhỏ (21–203 px, ≤ 0,06%, đúng vùng chữ số 0) và `word_play_wide.png` khác 40,58% vì sự cố nạp ảnh trễ trong lượt chạy song song (master là khối xanh chờ ảnh, bản chạy là khung trống); ảnh này thuộc `word_play_artwork_test.dart` — bằng chứng nó đạt với font mới là lượt Unit tests 2.789 ca đạt trên CI của PR này (run `52946080506`), nên golden đó KHÔNG sinh lại. Sinh lại đúng 7 tệp test sở hữu 17 golden khác thật, hai lượt liên tiếp byte giống hệt nhau (đối chiếu sha256 cả 43 ảnh: tập đổi đúng 17 tệp, không hơn). 17 golden mới (sha256): completion_dark `065b5491f5bc73774697d9d5968e82503eb6c5e1abc35709a3245510e85185d3`, completion_landscape `e5b8541d211d995363191e3d4c2eef779f4a0cb3df96c362c79ec2a1807bb5b1`, completion_light `020912d38922bba0afa1d6a0743e12ec0f808cf427689b27f5e51f9228629ba7`, completion_masterpiece `5561264d1d57935e42d39ba39d353e2951948c57b2906d52d2c7558d2299d469`, completion_masterpiece_dark `8aec9c2480fc0d68e0e45f06f5b18efb6f3e4a156e15f2a67880dfc5169f0dc4`, completion_masterpiece_landscape `e187c38fe5d2ec273f06e5a9c369b640c4b7bce6d4853d3f0bb6e6985c01a41b`, menu `ef7196b7033e1a8cd8c67577c3d034b7b5dc7ce6207aecf7ac64b8392a5d8af4`, menu_dark `5082123d44d116c34ca35291a0ea6bb411236b1e108769fce347da089c828f1b`, puzzle_select_masterpiece_dark `c4a7d1f241ddf4b5129cab912a2bc6639b91cc44cfcb877e3effce8cbccd6087`, puzzle_select_owned_dark `9b9c63da3489ea345df1091df5e4fddc869e8364ae04f752743f5e8422a4ead6`, puzzle_select_unowned_dark `5c602eab385f5d91d652ee00890f537af5b3d7c3e6b070c40d77252422ca16da`, theme_select_continue `3c9807dba0c81baa5565de19621abcc25a82378247410abf8d3a3acc4737fd9f`, theme_select_continue_dark `5a3be7452641463b2ae98ec1d78159c1c57870cbfe146616cc65f7e0c64ce2ed`, theme_select_dark `b223abcb6fa5bdaca5c47ed62ea38081e42cfd37f5f8ea1379040104aceffded`, theme_select_drawer `fb943bc94ed21346d297d993e1d73a6a63d906593f9828a3706bd5f1db4211c7`, theme_select_drawer_dark `0c79211082e27f1f04c69c868591b5c59a5bd325002761451baa909059088154`, theme_select_landscape `12fe0906764f4dfd833d580d4027fc5914d2f5da73c8dc0d2d6f6bb71fe7febc`. `harness/tests.lock` đổi đúng 17 dòng tương ứng, giữ 197 mục, `verify_tests_lock: OK`.
- Kiểm chứng tại máy (cây base `b4e2135`, trước khi cập nhật theo main `fd77528` — lượt cập nhật chỉ gồm tài liệu của PR #221): `flutter analyze` No issues found; toàn bộ cổng tĩnh `tool/check_e_step.sh` đạt (UI-5 và WORDS-2 đạt khi chạy với pytest như CI: 61 passed mỗi cổng); full suite trọn vẹn một lượt `flutter test -j 1`: 2.789/2.789 đạt ("All tests passed!", 30 phút 17 giây).
- Máy thật (A23): APK release dựng trên PC từ cây của nhánh này (chỉ riêng cây dựng trên PC nâng version thành 1.0.0+9 để cài đè bản build 8, không vào PR), cài đè giữ nguyên dữ liệu. Ảnh chụp: màn chọn tranh Animals có thẻ "10. Pheasant and S…" và các ngày "…Dec 2026" (sáng + tối); màn chọn chế độ của maps_1_01 với câu mở truyện "Two great discs hold the whole world, exactly as Amsterdam saw it in 1670." (sáng + tối); thêm Home "Edward Hicks, 1830", Menu và Settings "1.0.0", màn Maps "0 of 25" — mọi số 0 đều trơn. Sau khi chụp, theme máy đã trả về Light như ban đầu. Lưu ý: đợt ảnh này chụp khi font còn lệnh hinting của `zero` (bản dựng versionCode 9 lấy từ cây trước vòng sửa hinting). Chụp lại theo nit 5 của verdict `8254513679`: APK release dựng trên PC từ head `3cc57b5` — bản font cuối của PR này (glyph `zero` oval trơn, đã bỏ hinting của `zero`; vòng sửa nit 2/4/5 này chỉ đổi chữ của tệp này, font không đổi) — chỉ riêng cây dựng trên PC nâng version thành 1.0.0+11 để cài đè bản versionCode 10 đang trên máy, không vào PR; cài đè giữ nguyên dữ liệu (firstInstallTime giữ nguyên). Bốn ảnh chụp lại: màn chọn tranh Animals có thẻ "10. Pheasant and S…" và các ngày "…Dec 2026" (sáng + tối); màn chọn chế độ của maps_1_01 với câu mở truyện "Two great discs hold the whole world, exactly as Amsterdam saw it in 1670." (sáng + tối) — mọi số 0 đều trơn trên bản font cuối. Sau khi chụp lại, theme máy đã trả về Light như ban đầu.
- Còn treo: phía soát (phòng Game design) soát trên head cuối + §0 của chủ dự án trên head cuối; đạt đủ cổng mới gộp, và PR này gộp TRƯỚC PR #212 (sau đó #212 cập nhật theo main một lần). Lưu ý cho quyết đường AAB ngày 1/1: bản AAB đường A (build 27/12) đang mang số 0 gạch ở chữ thường — muốn số 0 trơn trong bản phát hành thì phải dựng lại AAB sau khi PR này gộp.
## 2026-12-31 — PR tài liệu SAVE-1: sửa chữ luật hộp Continue cho khớp hành vi hiện tại (phòng build)

- Bối cảnh: phần đổi chữ luật SAVE-1 đã chốt làm ở một PR tài liệu riêng sau khi PR #219 gộp vào main (quyết của chủ dự án qua chat ngày 31/12/2026, ghi nhận ở issue #2 comment `8242201927`; hướng sửa "cho khớp hành vi hiện tại" là quyết của chủ dự án, ghi nhận ở issue #2 comment `8244043858`). PR #219 đã gộp vào main ở `b4e2135` nên điều kiện mở PR này đã đủ. PR này là tài liệu — đổi `harness/contracts/SAVE-1.md` và hai chỗ trong `harness/progress.md` (mục ghi chép này và các gạch của mục erratum ngay dưới đây, kê ở các mục Đã làm (2) và (3)), không đổi code, không đổi kiểm tra đã khóa, không đổi `harness/tests.lock`.
- Đã làm (1) — sửa chữ luật theo đúng toàn văn đề xuất đã kê ở gạch "Còn treo" của mục erratum ngay dưới đây: §0.2 OP-3(a) "hiện tranh + % tiến độ + hai nút" → "hiện tranh + tiến độ (mảnh ghép đầy dần theo % §2.6, trình đọc màn hình đọc số %) + hai nút"; §4 SAV1-T1-10(a) "hiện tên puzzle và % theo §2.6" → "hiện tên puzzle và mảnh ghép tiến độ mang % theo §2.6, trình đọc màn hình đọc đúng số đó một lần". Mutant "popup thiếu %" ở §4 giữ nguyên. Đếm chuỗi theo từng tệp: trong SAVE-1.md, mỗi chuỗi cũ còn 0 lần ở phần luật đang sống (chuỗi cũ của §0.2 chỉ còn 1 lần trong phần kể của khối erratum có nhãn ở đầu tệp, là lịch sử của gói erratum, giữ nguyên; chuỗi cũ của §4 còn 0 lần), mỗi chuỗi mới đúng 1 lần; trong progress.md này, mỗi chuỗi cũ và mỗi chuỗi mới có 2 lần (gạch Đã làm (1) này và gạch "Còn treo" của mục erratum ngay dưới đây).
- Đã làm (2) — khép nit 2 của verdict `8246771044` và `8247848236`: gạch "Còn treo" của mục erratum ngay dưới đây và câu đầu khối erratum trong `harness/contracts/SAVE-1.md` hết ghi chờ soát/§0, sửa thành trạng thái đã khép (PR #220 đã gộp vào nhánh của PR #219; PR #219 đã gộp vào main ở `b4e2135`).
- Đã làm (3) — dẫn nguồn của hướng "cho khớp hành vi hiện tại" trong hai tệp đổi từ `8242201927` sang `8244043858` (khối erratum của SAVE-1.md; gạch Nit 3 và gạch Vòng sửa ngắn của mục erratum dưới đây; câu trạng thái cuối của gạch "Còn treo"); các dẫn `8242201927` thuộc quyết làm PR tài liệu riêng giữ nguyên.
- Kiểm chứng: đếm chuỗi trên hai tệp sau sửa, theo từng tệp như kê ở mục Đã làm (1) (SAVE-1.md: mỗi chuỗi mới đúng 1 lần, mỗi chuỗi cũ còn 0 lần ở phần luật đang sống; progress.md này: mỗi chuỗi cũ và mỗi chuỗi mới 2 lần); CI của PR này theo kết luận check-runs (kê trong tổng kết mở PR trên issue #2).
- Vòng sửa nit theo verdict `8249370486` (31/12/2026): verdict đạt, 0 điểm chặn, 7 nit — sửa trọn cả 7 nit trong PR này trước khi xin §0. Nit 1–3 (khối erratum ở đầu `harness/contracts/SAVE-1.md`): câu về ba kiểm tra ghim dạng trình bày cũ sửa thành lời kể trước gói erratum, kèm trạng thái nay đã cập nhật và xanh; câu về luật của popup sửa thành lời kể lúc đó theo đúng đề xuất của verdict; bổ sung ghi nhận phần đổi chữ luật đã làm ở PR #221 (§0.2 OP-3(a) và §4 SAV1-T1-10(a)). Nit 4: gạch "Còn treo" của mục erratum ngay dưới đây bỏ chữ "đang ghi" trước hai chuỗi cũ và ghi rõ hai đề xuất đổi chữ đã làm ở PR #221. Nit 5: câu phạm vi ở gạch Bối cảnh trên sửa đúng hai chỗ đổi trong tệp này. Nit 6: số đếm bốn chuỗi sửa lại theo từng tệp ở gạch Đã làm (1) và gạch Kiểm chứng trên; khẳng định đếm chưa đúng phạm vi tệp trong tổng kết mở PR `8249084931` được đính chính bằng comment riêng trên issue #2. Nit 7 (chỉ mô tả PR, không đổi head): nội dung 3 của mô tả PR bổ sung dẫn ghi nhận `8244977012`.
- Còn treo: phía soát soát PR tài liệu này; gộp sau khi đạt cổng và §0 của chủ dự án trên head cuối.

## 2026-12-31 — Erratum SAVE-1 cho PR #219: cập nhật 3 kiểm tra đã khóa của popup OP-3(a) (phòng build)

- Bối cảnh: chủ dự án bác commit 2 `3e926c9` của PR #219 (lý do bác ở mục A của ghi nhận issue #2 comment `8237468793`; việc bác cũng đã ghi nhận trước ở comment `8235201036`) rồi quyết mở mục erratum riêng (quyết qua chat ngày 31/12/2026, ghi nhận ở issue #2 comment `8240040950`) để cập nhật đúng ba kiểm tra đã khóa đỏ trên head `23834d3` của #219: SAV1-T1-10(a), SAV1-G-01, SAV1-G-02. Luật SAVE-1 không đổi chữ nào; khối erratum ở đầu `harness/contracts/SAVE-1.md` là thay đổi duy nhất trong contract.
- Đã làm: nhánh erratum riêng xếp chồng lên head `23834d3` của #219 — khối erratum trong `harness/contracts/SAVE-1.md` (Cũ → Mới từng ca); `test/features/jigsaw_play/jigsaw_restore_test.dart` đổi khẳng định % của SAV1-T1-10(a) từ chữ nhìn thấy "33%" sang `ProgressPiece` có `percent` = 33 + đúng một node semantics mang nhãn "33%"; hai golden `test/goldens/mode_select_continue.png` (SAV1-G-01) và `test/goldens/mode_select_continue_dark.png` (SAV1-G-02) là byte đã sinh cho hộp mới; `harness/tests.lock` đổi đúng ba dòng tương ứng, giữ 197 mục.
- Môi trường sinh golden: worktree Linux của phòng build, Flutter 3.50.1 (framework revision `ae9b586f34`, engine hash `51379e6df48ea8ee7205623b90fe66491cad8df3`, Dart 3.14.0, DevTools 2.61.0); sinh lại hai lần bằng `flutter test --update-goldens` riêng tệp, cả hai lần byte giống hệt. sha256 file proto `test/features/mode_select/mode_select_continue_golden_test.dart`: `439f6af634e55d9370a03c586c3df0b904e9065f9823fcad5c70cc830f384a7a`. sha256: `mode_select_continue.png` `f49fcccb15bc6a57e6556f829a6e9a45fdb9c59fe0b42c720b52d8103e26791a`, `mode_select_continue_dark.png` `5c47791599523bc388c5d03c32a67349691a8e0c16161165dfa77705d390fddc`. Bước chạy toàn bộ ca golden hiện có trước khi sinh lại: lúc sinh lại chưa làm (khi đó chỉ hai ca golden này được chạy trong môi trường đó); đã chạy bù ngày 31/12/2026 theo quyết (b) của chủ dự án (qua chat cùng ngày) — xem mục chạy bù ngay dưới đây.
- Chạy bù golden (31/12/2026, theo quyết (b) của chủ dự án qua chat cùng ngày, cho điểm chặn 2 của verdict 8236886960): head của cây lúc chạy bù là `da40348`; lệnh chạy là `flutter test` trên toàn bộ 18 tệp test có golden, bằng Flutter 3.50.1; tại worktree Linux `gp-220-r2` của phòng build — cùng môi trường sinh golden (Flutter 3.50.1, framework revision `ae9b586f34`, engine hash `51379e6df48ea8ee7205623b90fe66491cad8df3`, Dart 3.14.0) — chạy toàn bộ ca golden hiện có: 18 tệp test có golden, 197 ca, tất cả xanh ("All tests passed!"), byte của cả 43 ảnh trong `test/goldens/` không đổi sau lượt chạy (đối chiếu sha256 trước/sau: 43/43 khớp). Bước bắt buộc của lệ "Môi trường sinh golden" trong `harness/MUSE_STEPS.md` vì vậy đã khép.
- Kiểm chứng: CI run `52845409875` trên head `da40348` đạt 5/5 job, trong đó job Unit tests + coverage chạy cả ba ca; lượt chạy trên máy (SAV1-T1-10(a) đạt, SAV1-G-01 và SAV1-G-02 đỏ) và mutant ghi ở comment `8235494501`.
- Vòng khép (31/12/2026): hai điểm cuối của verdict `8236886960` đã xử lý — điểm chặn 1: câu lý do bác commit 2 trong khối erratum của `harness/contracts/SAVE-1.md`, mục Bối cảnh này và mô tả PR sửa theo mục A của ghi nhận `8237468793`, kèm mã `3e926c9`; nit 4: khối erratum dẫn comment `8237468793` làm ghi nhận quyết mở erratum của chủ dự án (dẫn này về sau bị verdict `8239484205` bắt là sai nguồn — comment `8237468793` không chứa quyết mở erratum — và đã đính chính sang comment `8240040950` ở vòng theo verdict đó). Ghi nhận A–E đã đăng ở `8237468793` (phòng build đăng theo lệnh của chủ dự án); tổng kết vòng trước `8238125273` kê ghi nhận này còn chờ đăng là chưa đúng, vì ghi nhận đã đăng trước tổng kết đó.
- Vòng theo verdict `8239484205` (31/12/2026): điểm chặn — mọi chỗ dẫn nguồn của quyết mở erratum (khối erratum của `harness/contracts/SAVE-1.md`, mục Bối cảnh này, mô tả PR) đổi từ `8237468793` sang ghi nhận quyết mở erratum `8240040950`; lý do bác commit 2 giữ nguyên nguồn mục A của `8237468793` (hai quyết, hai nguồn riêng, không gộp). Nit 1: khối erratum ghi nơi chạy bù là worktree Linux `gp-220-r2` trong cùng môi trường sinh golden. Nit 3: khối erratum ghi rõ quyết chạy bù (mục B của ghi nhận `8237468793`) và mô tả PR #219. Nit 4: đính chính câu trích tổng kết `8238125273` ở mục Vòng khép trên. Nit 2: chủ dự án quyết giữ nguyên lịch sử hai commit `0463c48` và `fe6537c` (e-mail tác giả không phải dạng noreply), không viết lại head — áp dụng tương tự quyết giữ lịch sử ở mục E của ghi nhận `8237468793`. Nit 5: chủ dự án quyết phần đổi chữ SAVE-1 còn mở — kê ở mục Còn treo ngay dưới đây.
- Vòng theo verdict `8240954723` (31/12/2026): verdict OK, 0 điểm chặn, 4 nit. Nit 2: con trỏ tới "Còn treo" trong khối erratum của `harness/contracts/SAVE-1.md` và trong mô tả PR đổi theo đúng chuỗi thay thế của verdict — chỉ rõ gạch "Còn treo" ở mục "2026-12-31 — Erratum SAVE-1 cho PR #219" của tệp này. Nit 3: bổ sung head `da40348` và lệnh chạy vào gạch Chạy bù golden ở trên. Nit 1: chủ dự án quyết (qua chat ngày 31/12/2026) giữ nguyên lịch sử của PR này gồm cả commit `0b1b83e` — e-mail tác giả của ba commit `0463c48`, `fe6537c`, `0b1b83e` không phải dạng noreply, giữ nguyên, không viết lại; các commit kế tiếp của PR #220 đẩy bằng git qua PC theo cách ở mục E của ghi nhận `8237468793` để commit mang e-mail dạng noreply — commit của vòng này là commit đầu tiên đi theo cách đó. Nit 4: chủ dự án quyết (qua chat ngày 31/12/2026) phần đổi chữ SAVE-1 VẪN CÒN MỞ, chủ dự án quyết riêng sau — giữ nguyên gạch Còn treo tương ứng ngay dưới đây.
- Vòng theo verdict `8241995431` (31/12/2026): verdict trên head `8190ffb` — không điểm chặn, 3 nit. Nit 1: bỏ đường dẫn cá nhân kiểu thư mục nhà ở gạch Chạy bù golden ở trên (cụm dẫn phiên bản Flutter kèm đường dẫn ngay sau nó), giữ lại head lúc chạy bù, lệnh chạy và phiên bản Flutter. Nit 2 (chỉ mô tả PR, không đổi head): dẫn ghi nhận `8241994947` cho quyết nit 1 của verdict trước và ghi nhận `8242201927` cho quyết phần đổi chữ SAVE-1. Nit 3: trạng thái phần đổi chữ SAVE-1 đã có quyết mới của chủ dự án (qua chat ngày 31/12/2026, chưa phải §0) — ĐÃ CHỐT: sửa chữ luật SAVE-1 cho khớp hành vi hiện tại (hướng này là quyết của chủ dự án, ghi nhận ở issue #2 comment `8244043858`), làm ở một PR tài liệu riêng sau khi PR #219 gộp vào main (ghi nhận ở issue #2 comment `8242201927`); quyết này thay trạng thái "còn mở, quyết riêng sau" ghi ở vòng trước; theo yêu cầu kèm theo của phía soát, nội dung đề xuất đã kê vào gạch Còn treo ngay dưới đây làm căn cứ cho PR tài liệu đó. Phần sửa chữ luật KHÔNG nằm trong gói erratum này.
- Vòng sửa ngắn theo quyết của chủ dự án (qua chat ngày 31/12/2026, chưa phải §0): chủ dự án xác nhận hướng sửa chữ luật SAVE-1 "cho khớp hành vi hiện tại" và việc kê nội dung đề xuất làm căn cứ cho PR tài liệu riêng LÀ quyết của chủ dự án (ghi nhận ở issue #2 comment `8244043858`) — giữ nguyên cả hai; chỉ bỏ khỏi hồ sơ của PR này cụm chữ vốn thuộc lệnh chung ở thông báo issue #2 comment `8241813160`, không thuộc quyết SAVE-1. Cùng vòng này, sửa thêm câu trạng thái ở dòng 3 của khối erratum trong `harness/contracts/SAVE-1.md` cho khớp quyết đã chốt ở `8242201927` — trước đó câu đó còn ghi phần đổi chữ là việc còn mở chưa khép; chữ luật SAVE-1 còn lại giữ nguyên. Sau vòng này, cụm chữ đó còn 0 lần trong tệp này và 0 lần trong mô tả PR.
- Còn treo: ĐÃ KHÉP — gói erratum đã qua soát xác nhận và §0 của chủ dự án trên head cuối; PR #220 đã gộp vào nhánh của PR #219, PR #219 đã gộp vào main (squash ở `b4e2135`) và job Unit tests của #219 đã xanh trên đường gộp đó. Phần đổi chữ SAVE-1 (các đề xuất ở §0.2 OP-3(a) và §4 SAV1-T1-10(a) từng gắn với commit 2 đã bác của #219) đã chốt làm ở một PR tài liệu riêng sau khi PR #219 gộp vào main (quyết của chủ dự án qua chat ngày 31/12/2026, ghi nhận ở issue #2 comment `8242201927`); không nằm trong gói erratum này. Nội dung đề xuất, chép nguyên văn từ văn bản gốc của PR #219 đi cùng commit 2 `3e926c9` (bản `harness/contracts/SAVE-1.md` ở chính commit đó không đổi chữ nào — thông điệp commit ghi đề xuất nằm trong văn bản PR): (1) SAVE-1 §0.2, OP-3(a): trước đây ghi "hiện tranh + % tiến độ + hai nút"; đề xuất: "hiện tranh + tiến độ (mảnh ghép đầy dần theo % §2.6, trình đọc màn hình đọc số %) + hai nút". (2) SAVE-1 §4, SAV1-T1-10 (a): trước đây ghi "hiện tên puzzle và % theo §2.6"; đề xuất: "hiện tên puzzle và mảnh ghép tiến độ mang % theo §2.6, trình đọc màn hình đọc đúng số đó một lần"; mutant "popup thiếu %" giữ nguyên và vẫn đỏ. Hai đề xuất đổi chữ này đã làm ở PR #221. SAVE-1 §6.2 (TalkBack đọc tên, %, hai nút) vẫn đúng như đang ghi, không thuộc phần đề xuất. Trạng thái của phần đề xuất này: ĐÃ CHỐT theo quyết của chủ dự án (qua chat ngày 31/12/2026, chưa phải §0) — sửa chữ luật SAVE-1 cho khớp hành vi hiện tại (hướng này là quyết của chủ dự án, ghi nhận ở issue #2 comment `8244043858`), làm ở một PR tài liệu riêng SAU KHI PR #219 gộp vào main (ghi nhận ở issue #2 comment `8242201927`): sửa chữ luật mô tả hộp Continue theo hành vi hiện tại (mảnh ghép đầy dần theo % và nhãn semantics đọc số %) thay cho mô tả số % hiện bằng chữ; nội dung đề xuất ở trên là căn cứ cho PR tài liệu đó. Quyết này thay trạng thái "còn mở, quyết riêng sau" đã ghi trước đó.

## 2026-12-18 — MENU-TITLE-1: PR feat (James)

- Nền: head test `b4bd5a3f501c6b78ab48aae08ea735c2fc869b40` (Opus OK issue #2 comment `7830376606`; test `menu_title_test.dart` sha256 `57183980e8952dbf9ed07fd8e4391d33250f93c019316deca1d356cfe016287a` không đụng), main `118761602a0b8530fb74799704b7ecc3ca9e4a06` (erratum #168). Chỉ `lib/features/menu/menu_screen.dart`: `s = Theme.of(context).textTheme.titleLarge!.copyWith(fontSize: 30, fontWeight: FontWeight.w600)` cho đúng `Text('Menu')`, và `toolbarHeight = max(kToolbarHeight, (MediaQuery.textScalerOf(context).scale(s.fontSize!) * s.height!).ceilToDouble())` — 56dp ở scale 1,0/1,3, 77dp ở scale 2,0. Màu ink/Fraunces/letterSpacing/height là của chính titleLarge đã resolve; không đổi TextTheme/AppBarTheme, nhãn, tóm tắt, footer, hàng 76dp hay bất kỳ mục nào khác (Paul 17/12/2026 21:28 AEDT).
- Golden theo lệ môi trường + điều kiện Opus: trước khi sửa lib/, toàn bộ 18 file test có golden xanh 197/197 trên máy sinh golden; sau feat đúng hai MENU-GLD đỏ (195 xanh, 2 đỏ), sinh lại chỉ hai file đó bằng `flutter test --update-goldens --name MENU-GLD`. Môi trường: Flutter 3.50.1, Framework revision ae9b586f34 (2026-11-18), Engine hash 51379e6df48ea8ee7205623b90fe66491cad8df3, Dart 3.14.0, DevTools 2.61.0. sha256 mới: `test/goldens/menu.png` `2f9f332673893658d402bc58e1326d5b35cc2c393b5dcdb38fad8e9e1384902d`, `test/goldens/menu_dark.png` `3ef092b71cb4f18de348ff3e7e46a4c6c49b009b9cea07acdc3d23dd618f807f`; `harness/tests.lock` đổi đúng hai dòng kê khai đó, `verify_tests_lock: OK`.
- Chứng minh pixel (script so PNG cũ/mới từng pixel RGBA, cả hai 400×800): mỗi file đúng 939 pixel khác, hộp bao x 72..152, y 17..38 — nằm trọn trong AppBar (y<56) và đúng vùng chữ "Menu"; thân trang y≥56 khác 0 pixel, trùng từng pixel ở cả light và dark. Back disc cũng không đổi pixel.
- Kiểm chứng: 16/16 MENU-TITLE-T1-01..03 (light/dark, bốn bề mặt 384×856/856×384/834×1112/1280×800 × scale 1,0/1,3/2,0, tương phản pixel ≥4.5:1 hai mode); suite toàn bộ `flutter test` 811/811; `flutter analyze` No issues found; engine purity OK; mọi cổng `check_e_step.sh` của CI xanh (S3-01..S3-09, S4-01/02/03/05, UI-1..UI-5, WORDS-1/2, LAND-1, SAVE-1, UI-3.1, RAMP-1, SOUND-1, SPLASH, MENU-1, SNAP-1, E1..E6; WORDS-2/UI-5 cần pytest như CI, 47 passed). Coverage engine không chạy cục bộ (engine không đụng) — CI unit chạy.
- Mutant §12, mỗi mutant đỏ đúng ca rồi hoàn nguyên y hệt: w600→w400 đỏ T1-01 ×2 mode; 30sp→22sp đỏ T1-01 ×2 + T1-02 scale 2,0 ×4 bề mặt; nhãn hàng 20sp đỏ T1-01 ×2; toolbar cố định 56dp đỏ T1-02 scale 2,0 ×4.
- Còn treo: Opus soát PR feat, CI, duyệt code-owner đủ 3 khoá, Claude merge; nghiệm thu A23 dọc/ngang light/dark, mắt Paul là phán cuối (§5). Chưa sideload.

## 2026-12-18 — MENU-TITLE-1: PR test (James)

- Test mới `test/features/menu/menu_title_test.dart` (MENU-TITLE-T1-01..03, 16 ca), khóa hash vào `harness/tests.lock` (+1 dòng); không sửa code/test khóa cũ, không stub lib/ (bề mặt đã có trên main). T1-01 light/dark: tiêu đề hiệu dụng Fraunces 30sp/w600 + màu `tokens.ink` (yêu cầu Opus 7819412670), nhãn 16/w500, tóm tắt/footer 12, hàng 76dp ghim số; T1-02 bốn bề mặt × scale 1,0/1,3/2,0 với công thức toolbarHeight Opus ghim; T1-03 tương phản pixel render thật ≥4.5:1 hai mode.
- **Đính chính tiền đề đo được (Flutter 3.50.1):** `AppBarTheme.titleTextStyle` như đã lưu KHÔNG có fontSize/weight/height (slot M3 chỉ resolve trong `Theme.of`), nên tiêu đề render hôm nay hiệu dụng là mặc định 14sp — đúng cảm nhận "nhỏ quá" của Paul — và `s.height!` trên style AppBarTheme đã lưu sẽ ném lỗi. `titleLarge` đã resolve trong context là Fraunces 22/w400/height 1.27 (khớp contract). Feat vì vậy suy style từ titleLarge đã resolve + `tokens.ink`, đổi đúng 30/w600; AppBar scale 2,0 = 77dp. Xin Opus xác nhận đính chính này khi soát.
- Đỏ theo thiết kế 6/16: T1-01 ×2 mode, T1-02 scale 2,0 ×4 bề mặt; 10 ca còn lại xanh. Cơ chế tạm cục bộ (không đẩy) xanh 16/16 và làm đúng hai MENU-GLD đỏ; mutant w400 → T1-01 đỏ, nhãn 20sp → T1-01 đỏ. Hoàn nguyên lib/ về main.
- Golden `menu.png`/`menu_dark.png` sinh lại ở PR feat theo lệ môi trường golden (tiền lệ LAND-1: PNG cần feat thật), kèm flutter --version + sha256; hai dòng lock golden đổi ở feat là phần kê khai duy nhất ngoài lib/progress.
- Còn treo: Opus soát PR test → feat → nghiệm thu A23, mắt Paul.

## 2026-12-17 — SNAP-1: PR test (James)

- Probe §5 trên A23 đạt: bản ghi rung đã lọc của uid app 22:30:43–22:30:53 AEDT có 29 nhịp TOUCH đã phát (30 ms ×2, 45 ms ×3, 60 ms ×24); Paul chọn trực tiếp 22:31 AEDT 17/12/2026: "60ms nhé". Số khóa vào test là 60 ms.
- Test mới `test/services/snap1_feedback_test.dart` (SNAP-T1-01..07), khóa hash vào `harness/tests.lock`; không stub (hai bề mặt đã có trên main, đỏ chỉ vì hành vi), không sửa test khóa cũ, không seam mới trong lib/ — ca Chime ghi ở `AudioplayersPlatformInterface` (dev dependency ghim đúng 7.2.0, vốn đã resolve dưới audioplayers 6.8.1; pubspec.lock chỉ đổi "transitive" → "direct dev").
- Đỏ theo thiết kế đúng §4.3: SNAP-T1-01 (`snapHaptic` + 60 ms) và SNAP-T1-04 (`ReleaseMode.stop` lúc preload + chu trình stop→play tuần tự, 5 đặt nhanh + 5 sau stopAllSfx); 5 ca còn lại xanh. Fake không chứng minh motor rung hay loa kêu (§4.4) — §6.2 máy thật quyết.
- Mutant §12 trên feat tạm cục bộ (không đẩy; feat tạm xanh 7/7): 45 ms → 01 đỏ; bỏ nuốt lỗi kênh → 03 đỏ; chỉ ReleaseMode.stop + play trần → 04 đỏ; seek(0) thay stop → 04+05 đỏ; bỏ chuỗi Future (chu trình chồng) → 04 đỏ; Haptic sau cổng Effects → 01 đỏ. Hoàn nguyên lib/ về main trước khi đẩy.
- Cổng `check_e_step.sh` nhánh SNAP-1 + S4-02 thêm VIBRATE và dòng ci.yml thuộc PR feat theo lệ (ci.yml qua Chrome của Paul trên nhánh feat), không nằm trong PR test này.
- Còn treo: Opus soát PR test qua Claude (issue #2) → PR feat → §6.2 A23 cả hai đường.

## 2026-12-17 — SNAP-1: mở PR contract (James)

- Contract `harness/contracts/SNAP-1.md` (PR #163): erratum rung thật (Haptic qua Vibrator, +VIBRATE) + P1 phát lặp (Chime), theo phán Paul "Làm erratum rung thật trước production"; chẩn đoán issue #2 `7802164848` (Haptic) + `7802924902` (Chime).
- Còn treo: Opus soát contract → Paul duyệt §0 (gồm VIBRATE và bảng quyền 6 → 7) → probe §5 → PR test.

## 2026-12-17 — MENU-1: PR feat — áp erratum §4.4 (James)

- Căn cứ: phân xử Opus `7794061471` + diff đầy đủ `7796842956` (issue #2); anh Paul duyệt khoản 11 và chọn ghi erratum trong PR #162 (`7796860868`); khoản 12 a–e (gồm 12a+) do Opus phân xử, anh Paul duyệt cùng lúc duyệt code-owner trên head cuối.
- Commit `0f9b0c8b`: `harness/contracts/MENU-1.md` thêm §4.4 nguyên văn `7796842956` và đổi tham chiếu §5 thành "§4.3 và §4.4" (lệch có chủ đích so với danh sách file §7.3, kê khai ở body PR).
- Commit `cb37a684`: áp khoản 11 (8 điểm `tester.pageBack()` → `tester.binding.handlePopRoute()` trong `nav_guard_test.dart` và `unlock_flow_test.dart`) và khoản 12 a–e (`settings_menu_test.dart`, `app_shell/menu_shell_test.dart`, `snap_feedback_test.dart`); khoá lại tại chỗ 5 dòng `tests.lock` (L39/L45/L100/L116/L145), vẫn 150 mục; không đụng `lib/`.
- Kiểm chứng: sha256 5/5 file khớp bảng Opus; diff `test/` + `tests.lock` so với test head `65b047c2` đúng 5 file + 5 dòng lock; `flutter analyze` sạch; suite +788 −0; `verify_tests_lock` OK; 28/28 bước check_e_step OK; mutant PopScope no-op bị bắt (INT-NG-03/06). CI run `49990115421` trên `cb37a684`: 5/5 xanh.
- Còn treo: Opus OK + CI 5/5 trên head chứa mục này → duyệt code-owner trên đúng head đó → Claude merge → bước 9 → §6.1 + §6.2. Mục 7 (Support điền sẵn chẩn đoán, `7793686150`) không thuộc PR này: Opus phân xử tách sang bước riêng sau khi MENU-1 merge.

## 2026-12-17 — MENU-1: PR feat (James)

- Cài đủ §2/§7.3 trên nền bộ test + `tests.lock` của nhánh test head `65b047c2` (diff `test/` + `tests.lock` giữa test/feat RỖNG — đối chiếu bằng git diff 0 dòng; tests.lock 150 mục, `verify_tests_lock` OK): Menu/Sound/MenuStore screens thật; settings store lưu bền (key `snap_feedback`/`keep_screen_on`); haptics có capability `hasVibrator` (máy không rung → mặc định Chime + khoá Haptic); MethodChannel trong `MainActivity.kt` (`hasVibrator`, `setKeepScreenOn`, `appVersion` — không thêm quyền, manifest không đổi); AppInfoService + ExternalLinkService (url_launcher 6.3.3, chỉ `lib/services/` import); Snap Feedback ghim trong `AudioplayersSoundService.playPlace()` (Haptic gọi `lightImpact()` TRƯỚC cổng Sound Effects đúng 1 lần; Chime đi đường P1 sau cổng; Off im lặng; interface không đổi); bỏ 3 tham số cũ của ThemeSelectScreen + bỏ 2 hàng Music/SFX khỏi SettingsScreen (§2.7.1); action "Sound" trên AppBar hai màn chơi + overlay Sound trong ván (đồng hồ vẫn chạy); Show Intro Again theo §2.7.5 (không đụng `splash_seen`); URL Rate the App trong `lib/services/store_config.dart`; erratum SAVE-1 cho `.maestro/store_fake_purchase.yaml` theo phân xử P1 (sửa nhánh SAVE-1 trong check_e_step.sh) + nhánh MENU-1 mới và nhánh S4-02 sửa theo erratum trong check_e_step.sh.
- Kiểm chứng tại máy: `flutter analyze` sạch; toàn suite **+776 −12** (788 ca, chạy hai nửa độc lập). 12 ca đỏ còn lại đều đã chẩn đoán là **tiền đề trong test đã khoá xung đột với đặc tả đã khoá khác** — KHÔNG sửa test, xin Opus phân xử erratum: MENU-T1-31 (test không chờ nạp asset splash thật; probe có chờ thì PASS, implementation đúng), MENU-T1-38 (helper tính slot khay bằng `visible.indexOf` trái đặc tả S3-08 §5.3 slot ổn định theo `trayOrder.indexOf`), MENU-T1-39 pha 2 (giả định ngăn đang đóng, trái hành vi E5 đã khoá + chính MENU-T1-52), MENU-T1-44 (giả định thả sai thì mảnh về khay, trái engine S3-07/SOUND-T1-04 — mảnh nằm lại trên bàn), MENU-T1-52 (tiền điều kiện "a1p2 is locked" không thể thỏa: `freePuzzlesPerTheme = 2` bị khoá bởi UNIT-CFG-04 nên a1p2 accessible theo SA-ENT-2), INT-NG-03/05/06 + INT-UL-01/02/06/08 (dùng `pageBack()` trên Home để đóng ngăn — MENU-1 §0.1.5/MENU-T1-03 đã chủ động bỏ BackButton trên Home; system back qua PopScope vẫn đóng ngăn, UI5-T1-17 xanh). Cổng check_e_step: **mọi nhánh hiện có OK** (25 nhánh trong ci.yml + MENU-1 mới tại máy; S4-02 OK sau erratum, SAVE-1 OK sau erratum P1; UI-5 chạy bằng venv tạm pytest + jsonschema). Mutant §12.2: đổi nhánh Haptic trong playPlace thành phát P1 sau cổng Effects → snap_feedback_test thêm 1 ca đỏ (bị bắt), hoàn nguyên khớp sha256. UI2-T5-07 (word_play_dark) đỏ giả khi chạy dưới tải song song (decode-timing, tiền sử WAF-T1-10) — chạy file riêng xanh 13/13.
- Còn treo: dòng `bash tool/check_e_step.sh MENU-1` trong ci.yml (cài qua Chrome của Paul theo lệ 13/12 — chờ thực hiện, sau commit đọc lại hash khớp byte); Opus soát PR feat + phân xử erratum 12 ca trên → duyệt code-owner (uỷ quyền ba khoá) → Claude merge → bước 9 → §6.1 giả lập + §6.2 A23. Điều kiện chặn ship policy v3 (§2.8.3) giữ nguyên, không chặn merge.

## 2026-12-16 — MENU-1: PR contract (James)

- Cổng thiết kế MENU (PR draft #159) đã đủ phán: Paul duyệt các điểm chính (18:14), phán áp soát Carbon (19:11), duyệt cả gói 6 câu cuối Q1/Q2/Q3/Q4/Q7/Q9 (19:29) — tài liệu cổng trên nhánh `proposal/menu-gate` head `9db7aaa` đã cộng §0B đóng cả 6 câu (đối chiếu remote: sha256 tài liệu cổng khớp bản master workspace `c2be7dc9…`).
- Viết contract `harness/contracts/MENU-1.md` gộp erratum SOUND-1 (Piece Snap Feedback Chime|Haptic|Off): hamburger đĩa vị trí A + semantics "Menu"; trang Menu + tóm tắt sống khoá nguyên văn chuỗi; Store trong Menu (Level 1 qua `priceString`, Level 2–5 "Coming Soon", Owned đồng bộ hai đường mua); màn Sound đầy đủ + overlay trong ván (chung một settings store); Settings bỏ hai hàng Music/SFX (Q2), Appearance giữ Default (Q3), Keep-screen-on, Restore thêm ở màn Store mới + Settings (Q7), Show Intro Again theo cờ `splash_seen`; Privacy mở URL chính thức + điều kiện chặn ship policy v3. Mục kiểm chứng §5 của cổng đưa nguyên trạng thành test MENU-T1-01…52 (persist 4 kịch bản + capability rung + đồng bộ tóm tắt đọc chuỗi thật + tràn chữ 384 dp × 1.3 + ngưỡng pixel đo từ ảnh render + vùng chạm 48 dp + semantics), test light VÀ dark đo kết quả nhìn thấy.
- Kê khai §0.4 chờ Opus/Paul phán, nổi bật: (a) Privacy link ngoài (phán của Paul) xung đột màn policy trong app của S4-02 + test WID-PP-01/02 — contract đi theo phán của Paul, ghim `url_launcher` 6.3.3 (tra pub.dev 16/12/2026, archive sha256 `e8cc955c…`); (b) key splash thật trên main là `splash_seen`, không phải `has_seen_intro` như cổng §0A.10 dặn — contract dùng key đang chạy; (c) main chưa có menu Pause — lối tắt trong ván cụ thể hoá thành action "Sound" trên AppBar hai màn chơi; (d) Keep-screen-on qua seam MethodChannel, không thêm gói wakelock.
- Áp 8 CHỈNH của Opus (verdict `7764812716` trên head `aacbeb1e`): (1) §7.3 + §8 — sửa nhánh S4-02 trong check_e_step.sh theo erratum SA-PP-2/SA-PP-4 (thay hai assert `onPrivacySelected` bằng assert URL §2.8.1 đúng 1 lần trong `lib/`), assert url_launcher nới theo mẫu SOUND-1; (2) §4.3 thêm mục 6–10 (WID-ST-01/02/03, UI2-T3-07/08/09, helpers sound_startup/theme_mode, SOUND-T1-17, unlock_flow + maestro, golden word_play*) giữ ID chỉ viết lại thân + luật chung không xoá ID, §2.4.2 giữ key SOUND-1 cho hai công tắc, §2.2.1 luật `onMenuSelected == null`; (3) Store qua `_openStore` (SA-AN-5), nhãn `Buy for {priceString}`, `_reloadThemes` khi pop Menu (SA-PS-5), thêm MENU-T1-52 — tổng ca 01…52; (4) cơ chế Snap Feedback ghim trong `AudioplayersSoundService.playPlace()`, interface SoundService/SoundPlayerBackend không đổi; (5) `MainActivity.kt` vào phạm vi sửa (MethodChannel §2.9), không thêm quyền, manifest không đổi, nợ iOS hasVibrator ghi §9.2; (6) Show Intro Again theo SPLASH §1.1 — bản dài không chạm bỏ qua, tạm dừng nhạc bằng setMusicEnabled(false) rồi trả lại, không ghi lại `splash_seen`, MENU-T1-31 thêm assert; (7) sửa chữ/tham chiếu T1-33/50 (Sound thay Settings; T1-50 bơm MyApp chuyển menu_shell_test; bảng §4.1 phân bổ lại), T1-17 thêm assert loader, §2.1.3 → T1-50/T1-37, T1-20 → T1-37, §2.4.1 overlay cả jigsaw + words, T1-03 bỏ BackButton đóng ngăn; (8) thêm §2.11 khoá nguyên văn chuỗi mock v4 + sửa câu nguồn mock Settings ở §0.3 (bộ 24 PNG của PR #159 không có mock Settings). Kèm phân xử §2.7.1: bỏ hẳn hai tham số + hai hàng công tắc khỏi SettingsScreen, §7.3 mục 4 viết lại theo đó. Đã kiểm chứng từng khối bằng diff thực tế + đối chiếu các khẳng định kỹ thuật với code main (nhánh S4-02 trong check_e_step.sh, MainActivity.kt rỗng, BackButton dòng 464, file audioplayers_sound_service.dart). Hai điểm verdict không cho nguyên văn nên KHÔNG tự chế, chờ phân xử: ghi §9.2 cho PrivacyPolicyScreen mồ côi (phân xử (a) — §3 đã ghi không xoá ở bước này) và câu "cờ tĩnh §0A.10 hết lý do" (phân xử (b) — thuộc tài liệu cổng PR #159, không nằm trong 2 file của PR này).
- Áp 7 CHỈNH nhỏ R1–R7 của Opus (verdict `7766561491` soát lại head `5508a46c` — cả 8 CHỈNH trước xác nhận áp đúng nguyên văn): (R1) §2.11 ghim chú thích Keep screen on "Only while you're playing a puzzle."; (R2) ghi kết quả phân xử (a) vào §0.4(a)/§9.1 + dòng Privacy trong app vào §9.2; (R3) §0.4(b) cộng câu cờ tĩnh §0A.10 hết lý do (điểm treo vòng trước — nay đã vào contract); (R4) §0.3/§0.4(f) trỏ thêm §2.11; (R5) thêm §2.9.3 AppInfoService (kênh native §2.9.1, không package_info_plus) + `app_info_service.dart` vào §7.3 + bullet MainActivity thêm appVersion; (R6) thêm §0.5 "Điểm Paul quyết khi duyệt §0" nguyên văn 4 điểm (đồng hồ ván, chuỗi "125 prints" Level 2–5, Show Intro Again, Haptic mặc định cho người chơi cũ); (R7) §4.3 mục 8 nói rõ assert kiểu màn trong helper. Đã kiểm chứng từng khối bằng grep sau áp (12/12 khối mới có mặt đúng 1 lần, chữ cũ hết) + khẳng định kỹ thuật của verdict đối chiếu code main ở vòng trước.
- PR contract chỉ gồm contract + mục progress này. Còn treo: Paul soát nhanh diff + duyệt §0 trên đúng head cuối (verdict `7766561491`: áp xong R1–R7 không cần vòng Opus nữa) → PR test → PR feat → bước 9 → §6.

## 2026-12-15 — SOUND-1: PR feat (James)

- Cài đủ §2 trên nền bộ test + `tests.lock` của nhánh test head `a3b66440` (diff `test/` + `tests.lock` giữa test/feat RỖNG — đối chiếu từng file bằng sha256; tests.lock 134 mục, `verify_tests_lock` OK): `AudioplayersSoundService` + `AudioplayersSoundBackend` (audioplayers **6.8.1** ghim chính xác; ba player — P1 `lowLatency` nạp sẵn, chime `mediaPlayer` là nguồn duy nhất của sự kiện gỡ duck, nhạc `mediaPlayer`); P1 đúng một lần mỗi lần thả kể cả swap về nhà (Q7) tại `_resolvePlacement`; chime tại `CompletionScreen.initState` t=0 (Q5) + duck ×0,3 → 0,21, gỡ đúng một lần ở sự kiện hoàn thành của player chime (Q8); Words không P1; nhạc mọi màn trừ xuống nền, luân phiên cố định `(i+1) mod 10` + lưu `music_track_index`; lifecycle pause/resume phân biệt stop≠pause; hai công tắc `music_enabled`/`sound_enabled` qua settings drift, loader đọc trước runApp ở cả `main.dart` và `main_fake_store.dart`, mặc định BẬT; hai hàng công tắc ở Settings chỉ hiện khi shell truyền đủ value + callback (golden Settings giữ nguyên byte).
- **Ánh xạ seam (điều kiện của verdict test `7732960695`):** giữ nguyên tên + chữ ký các tham số stub; `applyAudioContexts(sfxFocus: none, musicFocus: gain)` ánh xạ 1-1 sang §2.5 — `none` → `AndroidAudioFocus.none` cho CẢ player P1 và player chime (usageType game, contentType sonification), `gain` → `AndroidAudioFocus.gain` cho player nhạc (contentType music), `stayAwake: false`.
- **Kê khai lệch §2.2.4 (có lý do, chờ Opus phán):** service thật được dựng ở hai entry point (`main.dart`, `main_fake_store.dart`) và truyền vào shell qua tham số `soundService`; shell không tự dựng khi thiếu tham số mà rơi về `NoOpSoundService`. Lý do đo được: `AudioPlayer` của audioplayers 6.8.1 khi được tạo trong môi trường flutter_test (không có plugin) làm EventChannel `xyz.luan/audioplayers.global/events` gọi `FlutterError.reportError` lúc kích hoạt stream (platform_channel.dart) — 13 ca shell đã khóa bơm `MyApp` trần (WID-AN-01, INT-CS-01, INT-MP-01, UI2-T4-07…) đỏ vì lỗi này ở lượt chạy đầu. Hành vi ở bản phát hành không đổi: cả hai entry point đều truyền service thật dựng từ đúng các giá trị khởi tạo + callback lưu chỉ số.
- Asset §2.7: đối chiếu sha256 cả 13 file gốc với Phụ lục A — khớp 13/13 trước khi chuyển mã. 10 bản nhạc → OGG Vorbis q4 (~96 kbps), chuẩn hoá −20 LUFS (Op. 55 No. 1 từ −18,43 đo lại → −20,00); LUFS sau chuyển mã đo lại từng bản đều trong [−21, −19] (xem `assets/audio/lufs_report.txt`: −19,97…−20,03). P1 chép nguyên byte (sha256 phát hành = gốc `183eebee…`); C2/M1 WAV → OGG q5 không đổi gain, thời lượng 3,785 s. Tổng `assets/audio/` (trừ lufs_report.txt) = 27.957.838 byte ≤ trần 35 MB (`audio_assets_max_mb: 35` + nhánh `check_e_step.sh SOUND-1` đủ 7 nhóm assert §7.3).
- Hash sha256 file phát hành (§2.7.2): music — bach-goldberg-aria `dc37d7f1…`, bach-prelude-bwv846 `999c4ce1…`, beethoven-pathetique-2 `c0ece93d…`, chopin-nocturne-em-op72 `3330a9e0…`, chopin-op37-no1 `76e0128f…`, chopin-op55-no1 `81840dd6…`, chopin-op9-no2 `ab54a201…`, liszt-consolation-3 `1cf2e9ec…`, satie-gymnopedie-1 `0c37b375…`, schumann-traumerei `580c2d88…`; sfx — p1_place `183eebee…` (nguyên byte gốc), c2_complete `5965788b…`, m1_masterpiece `ddcc343b…`. (Phụ lục A cập nhật bằng PR docs sau nếu cần — §9.2.)
- Kiểm chứng tại máy: suite **+723 −0 hai lượt độc lập** (695 + 28 ca đỏ thiết kế của PR test chuyển xanh hết); `dart analyze` sạch; cổng `check_e_step.sh SOUND-1` + UI-5 + UI-3.1 + RAMP-1 + S3-09 đều OK (pytest cổng 47/47 qua venv tạm). Mutant §12.2 — 4/4 bị bắt: bỏ duck → SOUND-T1-34/36 đỏ; P1 hai tiếng một lần thả → SOUND-T1-02/05/06/07 đỏ; công tắc không ghi DAO → SOUND-T1-18/19 đỏ; bước luân phiên +3 thay vì +1 → SOUND-T1-30/31 đỏ.
- Còn treo: dòng ci.yml cho cổng SOUND-1 (cài qua Chrome của Paul theo lệ 13/12 — làm ngay sau khi PR mở, đọc lại hash khớp byte); Opus soát PR feat + Paul duyệt đúng head → Claude merge → bước 9 → §6.2 nghe thật trên A23 (tai Paul là chuẩn cuối). Ghi chú không chặn của verdict test: `_trackCount = 10` khai riêng trong `sound_settings_store.dart` — giữ nguyên ở PR này (file thuộc bộ stub đã khóa bề mặt; gộp là việc dọn sau).

## 2026-12-15 — SOUND-1: áp 4 CHỈNH của Opus cho contract PR #154 (James)

- Verdict Opus soát contract trên head `1ae75266`: CHỈNH 4 mục. Trước khi áp, phòng **kiểm chứng độc lập 2 claim nền** từ archive pub.dev chính thức của `audioplayers_platform_interface` 7.2.0: (a) `audio_event.dart` — `enum AudioEventType { log, duration, seekComplete, complete, prepared }`, đúng 5 giá trị, không có sự kiện focus; (b) `player_mode.dart` — tài liệu `lowLatency` ghi "the backend won't fire any duration, position or playback completion events". Cả hai khớp verdict.
- Đã áp nguyên văn: **CHỈNH-1** tách player chime `mediaPlayer` (nguồn duy nhất của `onSfxComplete`) khỏi player P1 `lowLatency`; service sở hữu ba `AudioPlayer` (§2.1.4/§2.2.2/§2.2.3). **CHỈNH-2** focus do plugin xử lý phía native — xoá `SoundFocusEvent`/`onFocusChange` khỏi seam, viết lại §2.5 theo hành vi thật (mất tạm thời: plugin tự pause/phát lại; mất hẳn: pause, phát lại qua `resumed` + công tắc), sửa §2.6.2/§2.6.4, viết lại SOUND-T1-27/28 thành ca lifecycle/công tắc, xoá điểm treo §9.3, cộng dòng nguồn §9.5, sửa §9.6. **CHỈNH-3** bảng §4.1 phân bổ lại "một ID, một file" (service 25..32, 34..36; loader 22, 33; UI chỉ T1-17; shell 18..21, 23, 24). **CHỈNH-4** sửa lỗi chữ Hán lẫn trong §2.1.1 và giấy phép audioplayers MIT (không phải BSD-3-Clause).
- Kiểm chứng sau áp (grep): `onFocusChange` = 0, `SoundFocusEvent` = 0, `BSD-3-Clause` = 0, `focusPaused` = 0; đủ 12 khối Mới có mặt đúng một lần. Contract mới: 1.251 dòng, sha256 `5f2d3179…`.
- Còn treo: Opus soát lại head mới + **Paul duyệt lại §0 trên head mới** (lời duyệt cũ gắn với head `1ae75266`) → PR test → PR feat → bước 9 → §6.

## 2026-12-15 — SOUND-1: mở PR contract (James)

- Cổng thiết kế: verdict Opus `7729463294` CHỈNH-1/CHỈNH-2 (đã áp vào gói thiết kế + kiểm chứng nguồn thật: SA-RL-6 get-size total MAX trần 150 MB tại `tool/check_release_aab.sh`); verdict soát lại cổng đặt 3 điều kiện chốt — contract này thi hành cả ba: (1) bảng nguồn gốc 13 dòng là Phụ lục A `harness/contracts/SOUND-1-provenance.md` đi cùng PR; (2) nguyên văn §2.2/§2.4c đã sửa đăng tại §0.3.1 của contract; (3) nguyên văn phán Q2–Q8 + bitrate 96 kbps của Paul tại §0.2 — lời duyệt §0 của Paul trên đúng head là xác nhận của chính Paul.
- Contract `harness/contracts/SOUND-1.md` (1.246 dòng, sha256 `c84af54f…`): audioplayers ghim **6.8.1** (pub.dev API tra 15/12/2026 — stable mới nhất, phát hành 2026-06-27; env Dart ^3.6.0/Flutter >=3.44.0, dự án 3.50.1/minSdk 24 đạt; bằng chứng build xanh AGP 9.3.1/Kotlin 2.4.20 là điều kiện merge của PR feat); SoundService hai seam (SoundService + SoundPlayerBackend, fake hai tầng); P1 một lần mỗi lần thả kể cả swap (Q7) tại `_resolvePlacement`; chime tại `CompletionScreen.initState` t=0 (Q5) + duck 0,3 (Q8); Words không P1 theo token (Q6); nhạc mọi màn (Q2), luân phiên cố định + lưu `music_track_index` (Q3); công tắc `music_enabled`/`sound_enabled` qua settings drift đọc trước runApp, mặc định BẬT (Q4); audio focus ghim AudioContext (SFX `none`, nhạc `gain` + pause/resume theo focus); asset OGG Vorbis 96 kbps, Op. 55 No. 1 chuẩn hoá lại −20 LUFS, cổng LUFS ±1 LU cả 10 bản, trần asset **35 MB** (`audio_assets_max_mb` + nhánh `check_e_step.sh SOUND-1` ở PR feat), giữ nguyên SA-RL-6 150 MB (ước tải về ~102 MB).
- Kiểm chứng: SOUND-T1-01..36 phân bổ 7 file test mới + fake; không golden mới (Settings goldens giữ nguyên byte theo §2.6.3); §6 A23 tai Paul là chuẩn cuối.
- Còn treo: Opus soát contract + Paul duyệt §0 trên đúng head → PR test → PR feat → bước 9 → §6. Điểm chưa có nguồn ghi tại §9.3 (tên enum sự kiện focus của platform-interface 7.2.0 — xác nhận bằng biên dịch ở PR feat, luật dừng nếu không có).

## 2026-12-06 — S3-06b ĐÓNG + S3-06 đóng hồ sơ + S3-05 kết quả test mua sandbox (James)

- S3-06 (đóng 05/12/2026): chồng #88/#89/#90
  merge xong — #88 squash `5c5d6d7`, #90 squash
  pin head `880cdae` → main `c12de37`, #89 đóng
  không merge (tiền lệ #92). Bước 9 PASS
  (`7438008166`): 385/385 tại máy trên main
  sạch, khóa 57 mục. AAB CI main: get-size
  total MAX 62.720.136 byte (59,8 MB), trong
  giới hạn 150 MB (`7444173220`, bổ sung hồ sơ
  ở `7444257668`). Mục "còn treo" trong entry
  S3-06 ngày 04/12 bên dưới đã xong hết.
- S3-06b (đóng 06/12/2026): contract
  `harness/contracts/S3-06b.md` — bản thảo
  `7446327022`, verdict SỬA `7446594930`, bản
  sửa `7446802320`, **verdict OK `7446899178`**;
  mốc SHA256SUMS Landmarks `7446332039`.
  Chồng PR: **#94 contract** → **#95 test**
  (VAL-MP-08, chỉ dữ liệu tổng hợp) → **#96
  feat** (harness đi trước: thu phạm vi block
  S3-06 về 4 theme + block S3-06b; Paul tải
  50 webp — commit đầu rơi nhầm nhánh
  feat/s3-06 ở `54ee1f3`, nội dung khớp mốc
  50/50, Paul chuyển sang feat bằng git
  `71204b5`; James commit dữ liệu `96c4c50`;
  Paul áp ci.yml `bc06a6f`). Verdict head
  cuối **OK `7454405604`** (8/8, CI 5/5, xác
  nhận code owner `7454328920`). Merge:
  #94 squash `84f692d`, #95 squash `3c3002c`,
  #96 squash `396f592` — main tại thời điểm đó.
  Bước 9 PASS (`7455025048`; CI main xanh
  xác nhận thêm tại `7455409703`): trên cây sạch
  main `396f592` — verify_tests_lock OK
  (57 mục, không bị chạm), block S3-06b OK,
  block S3-06 OK, block S3-07 OK, evaluate
  S3 385/385 PASS, coverage 92,4%, validator
  PASS trên manifest 125 bản ghi. **Level 1
  đủ 125 puzzle (5 theme × 25) trên main.**
  Số get-size AAB của main `396f592` bổ sung
  vào issue #2 khi Claude đọc log CI main
  (tới 08/12/2026 vẫn chưa có — còn chờ).
- S3-05 Lượt 2 — kết quả test mua sandbox:
  ca mua ĐẠT. Paul mua trên bản Internal
  ngày 04/12/2026 22:34 (giờ Melbourne) bằng
  license tester: biên lai Google Play số
  đơn **GPA.3382-1468-8838-30810**, mặt hàng
  Level 1 Pack, **A$5,99**, thẻ thử nghiệm
  luôn phê duyệt, không trừ tiền thật. Store
  hiện **Owned**, nút Restore hiện đúng
  (báo cáo `7437422874` + `7437428588`).
  Còn lại: ca mở khóa đủ 125 puzzle + ca
  Restore + test swap S3-07 trên bản
  Internal build lại từ main `396f592`
  (việc PC của Paul).

## 2026-12-04 — S3-06: Tích hợp nội dung L1 (4 theme × 25) ở mức chồng PR, chờ Opus soát + mốc SHA256SUMS (James)

- Nguồn chốt: cổng thiết kế `7361954915`,
  verdict SỬA `7363290297`, cách tải "cách 4"
  `7364794356`, chốt của chủ repo `7377706353`,
  verdict contract SỬA `7400334346`, bản sửa
  `7402450819`, **verdict OK `7402591140`**
  (5 việc sửa trực tiếp đã áp vào contract).
- Chồng PR: **#88 contract** (base main) →
  **#89 test** (base contract/s3-06) → **feat**
  (base test/s3-06). Contract:
  `harness/contracts/S3-06.md` (SA-CI-1..7).
- Tầng test (#89): Python VAL-SS-01..05 +
  VAL-MP-07 (37 test: trên validator cũ 33
  pass + 4 đỏ đúng thiết kế; trên validator
  mới 37/37 PASS); UNIT-AL-12 viết lại theo
  bất biến SA-CI-4, tests.lock khóa lại
  (56 mục, verify OK), asset_loader 12/12.
- Feat commit 1 (validator + harness đi
  TRƯỚC dữ liệu, theo verdict 7402591140
  mục 1): `SHORT_SIDE_EXCEPTIONS` 4 mục
  ghim cứng + `check_masterpiece_complete`
  gọi trong `main()` + hằng số
  `MASTERPIECE_POSITION`; CONTENT_PIPELINE.md
  thêm dòng ngoại lệ đích danh; block S3-06
  trong check_e_step.sh; evaluate.sh sửa lỗi
  mã thoát tích lũy ở precheck_s1/s2/s3/s4 +
  gọi S3-06 — kiểm đủ 18 block cũ: tất cả
  xanh, KHÔNG lộ block đỏ bị che (luật DỪNG
  không kích hoạt).
- Dữ liệu đã chuẩn bị + kiểm chứng tại máy:
  manifest hợp nhất 100 bản ghi (Landscapes
  hoán đổi 1_06 ↔ 1_24, cờ ở 1_06; thứ tự
  thêm vào cuối Landscapes → Space → Maps →
  Animals), 198 file webp chép từ staging,
  pubspec +99 dòng; validator PASS kèm đúng
  4 cảnh báo EXCEPTION; block S3-06 tại máy:
  OK toàn bộ.
- Còn treo: (1) mốc SHA256SUMS nguyên văn
  của phòng Hình ảnh đăng issue #2 — tiền
  điều kiện đẩy các commit dữ liệu; file
  trong repo phải khớp mốc (diff trước khi
  chốt); (2) tải webp qua web UI theo theme
  (Paul thao tác, 4 lượt); (3) Paul áp dòng
  ci.yml S3-06 trên nhánh feat SAU commit
  Animals; (4) comment của chính Paul khẳng
  định duyệt contact sheet Space 03/12/2026
  (§8); (5) Opus soát head cuối → Claude
  merge.
## 2026-12-04 — S3-07: Swap hai mảnh đã đặt + đường bàn → khay xong ở mức chồng 3 PR, chờ Opus soát (James)

- Nguồn chốt: Paul phát hiện khi chơi bản
  Internal 04/12 (bàn đầy + mảnh sai chỗ =
  kẹt cứng không thắng được); cổng thiết
  kế `7403000141`; **verdict Opus
  `7408870900`** (lỗi thiết kế trong
  contract E3 QĐ1); Paul gật đầu (a)
  unplace + (b) chỉ Ghép tranh ở
  `7409239678`; contract OK vòng 2 ở
  `7410343180`; PR test OK ở `7410828646`.
- Contract `harness/contracts/S3-07.md`
  (PR #91): swap trong PlacePiece (outcome
  `swapped` + `displacedId`, bỏ
  `rejectedOccupied`/`occupantId`), lệnh
  mới `UnplacePiece`, đường chạm giữ
  SA-J2-4, bảng announce bổ sung S2-04 §4.
- Test (PR #92): sửa có kiểm soát ENG-J-
  30/31/32/33/34/53, WID-JP-05, IT-J-04;
  mới ENG-J-55..63, WID-JP-37..41,
  IT-J-09..10; tests.lock 57 mục. Đỏ đúng
  thiết kế trước feat (engine thiếu API;
  widget +35/−6 đúng 6 test S3-07).
- Feat (PR này): `commands.dart` viết lại
  theo §3–§4 (trình tự gỡ/đặt ghim cứng,
  StateError không thoát apply);
  `jigsaw_play_screen.dart` — thả xuống
  khay = unplace qua `_inTray`, announce
  mảnh bị chiếm rơi đúng nhà trong
  `_resolvePlacement`, `lib/` sạch
  `rejectedOccupied`/`occupantId` kể cả
  comment; block `S3-07` trong
  `tool/check_e_step.sh` + nối
  `tool/evaluate.sh` precheck_s3.
- Còn treo: Paul áp dòng
  `bash tool/check_e_step.sh S3-07` vào
  ci.yml trên nhánh feat + xác nhận code
  owner trên issue #2 (điều kiện merge
  §10); Opus soát head feat; cổng
  integration chạy ở CI.

## 2026-12-02 — S3-04a: Masterpiece (phía app) xong ở mức chồng 3 PR, chờ Opus soát (James)

- Nguồn chốt: **verdict Opus cổng Masterpiece
  `7327625621`** (SỬA, Đ1–Đ6) — phần app là
  bước S3-04a đi cổng contract riêng; phần nội
  dung (gắn cờ trên dữ liệu thật, dời Bierstadt
  tới vị trí 24) thuộc bước tích hợp nội dung.
  Paul chốt 4 điểm phụ ở `7329738392`.
- Contract `harness/contracts/S3-04a.md`
  (SA-MP-1..7) ghim 4 điểm triển khai: P1
  validator nới (không bắt cấp đủ 25 phải có
  cờ — luật "mỗi cấp đúng một" thực thi ở
  tích hợp nội dung); P2 hậu tố Semantics
  `, masterpiece` trước hậu tố trạng thái; P3
  pill góc trên-trái + viền 2px màu chính;
  P4 khóa chip ở ModeSelect (chỉ chip lớn
  nhất bấm được).
- Đã làm: schema thêm property `masterpiece`;
  validator — luật từng bản ghi (cờ → bắt
  buộc `text.en_word`) + luật xuyên bản ghi
  `check_masterpiece` (tối đa một cờ mỗi
  (theme, level), chỉ ở vị trí 24 theo thứ
  tự manifest); `AssetLoader` đọc cờ
  fail-closed → `PuzzleAsset.masterpiece`;
  thẻ PuzzleSelect thêm pill + viền + hậu
  tố; `ModeSelectScreen.isMasterpiece`
  (mặc định false) khóa Jigsaw ở cỡ lớn
  nhất, Words giữ luật cũ; shell truyền
  `asset.masterpiece` ở điểm dựng duy nhất.
- Kiểm chứng: test mới tại máy 10/10 PASS
  (UNIT-MP-01..03, WID-MP-01..05, GLD-MP-01
  có precache ảnh trước khi chụp, INT-MP-01);
  test Python validator 31/31 PASS (thêm
  VAL-MP-01..06); **evaluate S3 tại máy:
  371/371 test PASS** (361 cũ + 10 mới),
  coverage engine 92,4%, tests.lock 52 mục
  — chỉ fail cổng integration (VM không có
  device, cổng CI như mọi bước). Evaluate
  lượt 1 dừng ở pre-check vì lỗi grep trong
  block S3-04a (kiểm WID-MP chưa ghép dòng
  test() bị ngắt) — đã sửa block, tree-sync
  cả 3 nhánh, lượt 2 xanh.
- Chồng: PR #84 contract → PR #85 test →
  PR feat (base = nhánh test). Golden
  GLD-MP-01 tải lên qua web UI như lệ.
  Điều kiện merge: Paul áp dòng
  `bash tool/check_e_step.sh S3-04a` vào
  ci.yml trên nhánh feat + CI xanh + Paul
  xác nhận code owner (SA-MP-7).

## 2026-12-02 — S3-04: Luồng chọn puzzle + gắn cổng 75% xong ở mức chồng 3 PR, chờ Opus soát (James)

- Nguồn chốt: **verdict Opus cổng S3-04
  `7336324883`** (SỬA) trên bản cổng
  `7327961451`; **Paul chốt 2 điểm phụ
  `7336900698`** (Random không có ở soft
  launch — bước riêng sau, cờ mặc định
  tắt; không câu báo trước cấp sau
  trong app). Contract
  `harness/contracts/S3-04.md`
  (SA-PS-1..10).
- Chồng 3 PR: **#81 contract** (head
  `bbc8a6c0` — contract + block S3-04
  trong `tool/check_e_step.sh` +
  `tool/evaluate.sh` gọi thêm ở
  `precheck_s3`; amendment: tỉ lệ ô
  1.0 + phụ lục SA-PS-9), **#82 test**
  (head `633bbf0` — 4 file test mới:
  game_config, puzzle_view_model,
  puzzle_select, unlock_flow; sửa cơ
  học 6 file khóa + Maestro; 2 golden
  GLD-PS qua web UI vì connector không
  đẩy được file nhị phân; tests.lock
  51 mục), **#83 feat** (head
  `18b8a5fd`, base = nhánh test; diff
  `test/` + `harness/tests.lock` giữa
  nhánh test và feat RỖNG — đã kiểm
  bằng tree diff + hash từng file).
- Nhánh feat: `PuzzleSelectScreen` +
  provider (chỉ hình level 1 theo thứ
  tự manifest, thẻ khóa hiện thumbnail
  thật + badge lock, dòng tiến độ
  `{solved} of {total} solved`, nhãn
  Semantics theo Đ6); guard duy nhất
  `_openPuzzle` trong shell (hỏi
  entitlement tại lúc mở, fail-closed);
  `GameConfig` loader MỚI đọc
  `gridSizes`/`gateThreshold`/
  `freePuzzlesPerTheme` từ config,
  fail-closed từng khóa; `ModeSelect`
  nhận `gridSizes` là tham số bắt
  buộc; `theme_progress` tính
  `totalOwned` theo cấp + ngưỡng từ
  config (xóa cả hai literal `0.75`).
- **Điểm dừng + verdict sửa:** evaluate
  lộ INT-UL-06/INT-CS-01 timeout —
  phòng DỪNG đúng luật, báo cáo
  `7339283606` + đính chính
  `7339446438` (một dòng báo xanh
  WID-PS do đọc đầu ra bị cắt là sai;
  lỗi thật ở file test mới: chờ
  `_testImage()` trần trong fake zone,
  đã sửa bằng `tester.runAsync` theo
  mẫu word_play_test + unmount xen
  giữa ở WID-PS-03). **Verdict
  `7339520404` (SỬA):** bác helper chờ
  vòng lặp; gốc là test chạy
  RevenueCat THẬT trái SA-ENT-6 — chốt
  tiêm `FakeEntitlementService(const {})`
  vào completion_flow/word_completion_
  flow (_pumpApp) + WID-JP-11, INT-UL-06
  chuyển sang `pumpFakeApp`/
  DebugFakeStore. Riêng WID-JP-11 còn
  phải tiêm DAO trên DB file như mọi
  shell test khác (không tiêm thì
  shell rơi về `AppDatabase.production()`
  qua drift_flutter — kênh path +
  isolate nền không trả lời được trong
  fake zone; đã chứng minh bằng test
  đối chứng) — đã ghi vào phụ lục
  SA-PS-9 của contract chờ Opus xác
  nhận khi soát chồng.
- Kiểm chứng tại máy: **suite 361/361
  PASS** (334 cũ + 27 test S3-04 mới;
  đã đọc đầu ra đầy đủ, 0 lỗi);
  evaluate S3 xanh toàn bộ (pre-checks
  S3-01..S3-04, validator, engine
  purity, tests lock, analyze sạch,
  coverage engine 92,4%) — chỉ trừ
  cổng integration "No supported
  devices" là cổng CI như mọi bước.
- Còn treo: Paul áp dòng
  `bash tool/check_e_step.sh S3-04`
  vào ci.yml trên NHÁNH FEAT + duyệt
  code owner trên issue #2 (điều kiện
  merge SA-PS-10) → Claude merge
  #81 → #82 → #83 → bước 9 kiểm main.

## 2026-12-01 — S4-03: Build phát hành .aab xong ở mức chồng 3 PR, chờ Opus soát (James)

- Nguồn chốt: **verdict Opus cổng S4-03
  `7309358934`** (CHỈNH) trên bản cổng
  `7309029373`; **Paul duyệt lệch Đ1
  `7309426719`** — S4-03 làm dây ký +
  cổng kiểm + CI build thử bằng keystore
  tạm; ký thật bằng keystore của Paul
  dời sang publish (S4-04). Contract
  `harness/contracts/S4-03.md`
  (SA-RL-1..10).
- Nhánh contract: chỉ contract. Nhánh
  test: block `S4-03` trong
  `tool/check_e_step.sh` (SA-RL-10) +
  `tool/check_release_aab.sh` MỚI (kiểm
  `.aab` bằng bundletool: đúng 6 quyền +
  3 meta-data false + package/
  versionCode/minSdk 24/targetSdk ≥ 36;
  căn lề PT_LOAD ≥ 16 KB cho `.so`
  64-bit bằng python nhúng; get-size
  total ≤ 150 MB; chuỗi `libapp.so` cả
  3 ABI + proguard.map) +
  `tool/evaluate.sh` gọi thêm S4-03
  trong `precheck_s4`. **tests.lock
  KHÔNG đổi** (bước này không đổi file
  test Dart nào).
- Nhánh feat: `build.gradle.kts` — đọc
  `key.properties` chỉ khi file tồn tại
  (build debug không gãy), tạo signing
  config release có điều kiện, xóa hẳn
  dòng ký debug của template, guard
  `taskGraph` ném lỗi khi
  `bundleRelease`/`assembleRelease`
  chạy mà thiếu key.properties;
  `.gitignore` gốc thêm `*.keystore`
  (`*.jks` đã có sẵn);
  `docs/release/build_release.md` —
  hướng dẫn Paul tạo upload keystore
  (keytool RSA 2048, validity 10000,
  ngoài repo, sao lưu 2 nơi 1 offline),
  mẫu key.properties đường tuyệt đối,
  build + cất symbols theo versionCode
  + chạy lại check_release_aab.sh, ghi
  chú Play App Signing (keystore của
  Paul là upload key, reset được).
- Kiểm chứng tại máy: evaluate S4 trên
  cây feat — pre-check **OK cho S4-01,
  S4-02, S4-03**; **334/334 test**;
  coverage engine **92,4%**; cổng
  integration fail tại máy chỉ vì VM
  không có thiết bị (cổng CI). Tự kiểm
  đột biến cổng S4-03 trên bản sao tạm:
  thêm lại `getByName("debug")` → đỏ
  đúng điểm; bỏ `*.keystore` khỏi
  `.gitignore` gốc → đỏ; thêm
  `allowBackup="false"` → đỏ; cây đúng
  → xanh. Logic của
  `check_release_aab.sh` kiểm bằng
  `.aab` tổng hợp tự tạo: bản đạt →
  exit 0; p_align 4096 → đỏ; lẫn
  "FAKE STORE" → đỏ; thiếu proguard.map
  → đỏ (phần manifest cần bundletool +
  `.aab` thật — CI kiểm). Diff
  test↔feat cho `test/` + `config/` +
  `harness/tests.lock` **RỖNG**; diff
  đầy đủ chỉ 4 đường contract cho phép.
- versionCode–SHA (SA-RL-8): bản thử CI
  của bước này là **versionCode 1**
  (1.0.0+1); SHA của head feat và kích
  thước `.aab` bản thử ghi bổ sung sau
  khi CI chạy (số đo hiện tại chưa đại
  diện — main mới có 1 hình puzzle).
- Điều kiện merge còn lại (của Paul):
  áp ci.yml đã soạn sẵn (thêm job
  `release-aab`, CI thành **5/5**; bản
  soạn ở ngoài repo, James gửi link +
  file kèm tổng kết) lên feat qua web
  UI; duyệt code owner. Lệch nhỏ so với
  phác thảo job: ca âm dùng
  `flutter build appbundle` thay
  `./gradlew :app:bundleRelease` vì
  gradlew + gradle-wrapper.jar **không
  được track** trong repo này
  (gitignored — kiểm chứng: cây sạch +
  `flutter pub get` vẫn không sinh
  gradlew); lệnh qua flutter vẫn chạy
  đúng task `:app:bundleRelease` và ca
  âm kiểm thêm thông điệp guard
  "key.properties is missing" trong log.
- Ngoài chồng — chặn bản THẬT, không
  chặn S4-03: Firebase thật chưa cấu
  hình (analytics NoOp), store chưa có
  key RevenueCat, S3-04/S3-05 chưa xong,
  nội dung soft launch chưa duyệt; icon
  launcher còn mặc định Flutter + nhãn
  app "Game Puzzle" lệch tên listing —
  tất cả vào checklist publish (S4-04).

## 2026-12-01 — S4-02 ĐIỀN GIÁ TRỊ §8 (vòng cuối): điền placeholder + 3 điểm tùy chọn của Opus (James)

- Đã điền đủ giá trị Paul chốt vào
  `docs/privacy/privacy_policy.md` +
  `docs/privacy/data_safety.md`
  (grep "PAUL" = 0 ở cả 3 file docs):
  ngày hiệu lực **1 December 2026**;
  thời hạn lưu giữ GA **14 tháng**;
  Target audience **13+** (mục
  Children: app hướng tới người dùng
  từ 13 tuổi trở lên, không hướng tới
  trẻ dưới 13); email liên hệ
  **paperfoxtail.support@gmail.com**;
  URL policy
  **https://paperfox-jigsaw-puzzles-67b64.web.app/privacy-policy**.
- Cài đặt GA phía Paul đã kiểm chứng
  bằng ảnh chụp màn hình (01/12/2026):
  retention dữ liệu sự kiện + người
  dùng đều **14 tháng** và đã lưu;
  Google signals **tắt**; cả 4 ô chia
  sẻ dữ liệu **bỏ chọn hết**; liên kết
  Google Ads **trống (0)**. Dự án
  Firebase `paperfox-jigsaw-puzzles-67b64`,
  app Android `com.paperfox.game_puzzle`
  đã đăng ký; google-services.json đã
  nhận, cất ngoài repo chờ bước cấu
  hình analytics.
- Áp luôn 3 điểm nhỏ TÙY CHỌN của
  verdict `7304636613`: (1) câu
  "private storage" ở mục Security bổ
  sung nhắc bản sao do dịch vụ sao lưu
  của thiết bị tạo — hết mâu thuẫn với
  đoạn sao lưu phía trên; (2) câu "it
  cannot be traced back to you
  personally" → "we do not use it to
  identify you personally"; (3)
  data_safety, mục xóa dữ liệu: ghi rõ
  người dùng gửi email kèm **mã đơn
  Google Play (GPA.…)** để định vị hồ
  sơ mua, và đổi giọng "your identity"
  → "the user's identity".
- Bản `assets/privacy/privacy_policy.md`
  trên feat đồng bộ từng byte với bản
  docs (cổng cmp giữ). progress.md từ
  vòng này giống hệt nhau trên cả hai
  nhánh contract và feat (bản feat là
  bản đầy đủ hơn, nay áp cho cả hai).
- Còn lại để merge: Paul duyệt code
  owner trên issue #2 → Claude đổi
  base #77 sang main, squash-merge,
  đóng #75/#76 → James bước 9.

## 2026-12-01 — S4-02 VÒNG SỬA theo verdict Opus `7304111819`: sửa văn bản policy (James)

- Verdict: code/test/cổng đạt, policy còn 3
  khẳng định sai — đã sửa cả 3 (chỉ văn
  bản): (1) vị trí GA4 "country and
  region" → **"city, region and
  country"** ở `privacy_policy.md` +
  `data_safety.md` (Paul chưa tắt
  Granular location); (2) "never
  transmitted anywhere" → **"not sent
  to us or any third party"** + thêm
  câu nhắc sao lưu thiết bị
  (allowBackup mặc định true); (3) mục
  xóa dữ liệu: policy yêu cầu người
  dùng **gửi mã đơn Google Play
  (GPA.…)** khi yêu cầu xóa, vì app
  không hiển thị ID RevenueCat — câu
  "Yes" ở data_safety mới thực hiện
  được.
- Sửa cùng lượt theo verdict:
  "anonymous" → "not linked to your
  identity" (policy 4 chỗ + data_safety
  2 chỗ cùng khẳng định); bỏ nhắc
  `setUserId` khỏi policy (diễn đạt
  lại, không liệt kê API nội bộ); đoạn
  liệt kê sự kiện sửa đúng: `restore`
  KHÔNG mang product ID; sửa comment
  sai ở `theme_select_screen.dart`
  (AppBar mang một nút cho mỗi
  callback, không phải toàn nút Store);
  cổng S4-02 kiểm thêm **7 tên sự
  kiện** (đối chiếu cả
  `analytics_events.dart`) + chuỗi
  **"Advertising ID"** trong
  data_safety — tự kiểm đột biến: bỏ
  `restore` / bỏ "Advertising ID" /
  đổi tên `app_open` → cổng đỏ đúng
  điểm, cây đúng → xanh.
- **Golden GLD-PP-01 đã upload qua
  GitHub web UI** (ghi lại theo
  verdict): commit `f08347e` trên
  test/S4-02 và `8a3f176` trên
  feat/S4-02, sha256 `e0674af1…` —
  mục "chờ upload" ở entry S4-02 dưới
  đây đã hết hiệu lực. Vòng sửa này đã
  kiểm lại: golden **KHÔNG đổi** sau
  khi sửa văn bản (GLD-PP-01 dựng bằng
  văn bản mẫu trong test, không phải
  policy đóng gói), sha256 vẫn
  `e0674af1…`, tests.lock không đổi,
  nhánh test không đổi nội dung.
- Điều kiện merge còn lại (của Paul,
  không đổi): điền giá trị §8 (Target
  audience — khuyến nghị 13+, email,
  ngày hiệu lực, thời hạn lưu giữ GA,
  URL host policy; tắt Google signals
  + data sharing, không liên kết Ads),
  áp dòng ci.yml `check_e_step.sh
  S4-02` lên feat, duyệt code owner.

## 2026-12-01 — S4-02: Quyền riêng tư + Data Safety xong ở mức chồng 3 PR, chờ Opus soát (James)

- Nguồn chốt: **verdict Opus cổng S4-02
  `7303244669`** (CHỈNH — bản cổng của
  James `7303035756` là cơ sở). Contract
  `harness/contracts/S4-02.md`
  (SA-PP-1..8), PR #75 (contract/S4-02),
  PR #76 (test/S4-02), PR feat/S4-02.
- Đ1 chốt tại contract (SA-PP-1): hiển
  thị **VĂN BẢN ĐÓNG GÓI** trong app —
  `assets/privacy/privacy_policy.md`
  giống hệt từng byte với file chuẩn
  `docs/privacy/privacy_policy.md` (cổng
  `cmp`), vì URL host là việc của Paul
  chưa làm; văn bản chạy offline và
  thỏa yêu cầu "link hoặc văn bản".
- Code: `ThemeSelectScreen` thêm
  `onPrivacySelected` (AppBar hiện khi
  một trong hai callback khác null;
  golden theme_select không đổi);
  màn mới `lib/features/privacy/privacy_policy_screen.dart`
  (loader tiêm được, 3 trạng thái,
  chuẩn hóa hiển thị bỏ ký hiệu
  markdown); `app.dart` nối qua
  `_openPrivacyPolicy`, không sự kiện
  analytics mới.
- Tài liệu `docs/privacy/`: policy đủ
  mục Đ8 (có **Approximate location**
  suy từ IP — bỏ câu "không thu vị
  trí"); bảng Data Safety đủ 6 khóa
  tham số + 4 loại dữ liệu + 5 sự kiện
  SDK tự thu + bảng 9 quyền merged;
  **kết luận FID: có mặt ở runtime**
  (SDK firebase-analytics Android phụ
  thuộc firebase-installations; khai
  cả App Instance ID + FID); dự thảo
  iOS xcprivacy (Coarse Location,
  Purchase History 2 mục đích, không
  tracking).
- Test: WID-PP-01..06 + GLD-PP-01
  trong `test/features/privacy/privacy_policy_test.dart`,
  khóa hash vào tests.lock. Một sửa cơ
  học sau khóa lần đầu: WID-PP-04 bơm
  màn thứ hai phải có `UniqueKey` (màn
  không key giữ State cũ — đúng tồn
  đọng đã ghi ở contract S3-03 §8);
  ý nghĩa ca không đổi, khóa lại hash.
- **Golden `test/goldens/privacy_policy.png`
  đã sinh tại máy** (18.712 byte,
  sha256 `e0674af1…`) — file nhị phân
  KHÔNG đi qua connector được; chờ
  upload qua GitHub web UI lên cả hai
  nhánh test/S4-02 và feat/S4-02 (bản
  copy ở `~/workspace/puzze-game/golden-upload/privacy_policy.png`).
  Trước khi upload, cổng tests-lock
  trên CI của hai PR sẽ đỏ ở đúng file
  này — đã biết trước, không phải lỗi
  code.
- **Placeholder của Paul còn nguyên**
  trong policy/bảng khai (điều kiện
  merge, không phải điều kiện của
  chồng): Target audience, email liên
  hệ, thời hạn lưu giữ GA, URL host
  policy, ngày hiệu lực — dạng
  `[PAUL: ...]`, liệt kê ở §8 contract.
- Điều kiện merge còn lại (của Paul):
  áp diff ci.yml (thêm dòng S4-02 vào
  bước S4 pre-checks) lên feat; cấp đủ
  giá trị §8 để policy hết placeholder;
  duyệt code owner trên issue #2.

## 2026-12-01 — S4-01 VÒNG SỬA NHỎ: gỡ 2 quyền ACCESS_ADSERVICES_* (James)

- Căn cứ: merged manifest THẬT từ CI
  run 46585300000 (báo cáo comment
  `7302261053`) — quyền gms AD_ID đã
  sạch, nhưng SDK vẫn kéo vào
  `ACCESS_ADSERVICES_AD_ID` và
  `ACCESS_ADSERVICES_ATTRIBUTION`.
  Verdict Opus `7301554651` để Paul
  quyết; **Paul chốt 01/12/2026: GỠ
  cả hai** (giữ stance
  không-Advertising-ID sạch cho lời
  khai Play; game không quảng cáo
  nên không cần attribution).
- Đổi đúng 3 file (xếp trên head
  `55d36de`, KHÔNG đụng ci.yml,
  không rebase):
  1. `android/app/src/main/AndroidManifest.xml`:
     thêm 2 dòng `uses-permission`
     với `tools:node="remove"` cho 2
     quyền AdServices, ngay dưới dòng
     remove gms AD_ID — manifest nay
     có 3 dòng remove + 3 meta-data
     false.
  2. `harness/contracts/S4-01.md`
     (§9 + §12, sửa trên nhánh
     contract head `5208ef4` rồi đồng
     bộ sang feat): ghi 2 quyền bị
     remove + căn cứ quyết định của
     Paul; số dòng manifest khớp
     thực tế mới (6 dòng).
  3. `tool/check_e_step.sh` (cổng
     S4-01): kiểm đủ cả 3 dòng remove
     đúng tên quyền kèm
     `tools:node="remove"`, giữ
     nguyên kiểm 3 meta-data
     `android:value="false"`. Tự kiểm
     đột biến: bỏ 1 dòng remove
     trong bản sao tạm → cổng ĐỎ;
     cây đúng → cổng XANH.
- Không đổi test: diff `test/` +
  `config/` + `harness/tests.lock`
  giữa test và feat vẫn RỖNG.
- Kiểm chứng tại máy: evaluate S4
  trên cây feat sau sửa XANH mọi
  cổng local (327/327 test, engine
  coverage 92,4%); cổng integration
  là cổng CI như thường lệ.
- Còn treo: CI trên head feat mới
  phải xanh 4/4 và log bước "Print
  merged manifest" KHÔNG còn 2 dòng
  ACCESS_ADSERVICES_* (James phòng
  chính kiểm khi CI xong) → Paul
  duyệt manifest + minSdk 24 + code
  owner → Claude squash-merge #74,
  đóng #72/#73.

## 2026-12-01 — S4-01 VÒNG SỬA theo verdict Opus `7301123172` (SỬA — chưa merge) (James)

- **Thừa nhận sai ở tổng kết cũ
  (`7300884016`):** câu "diff RỖNG" là
  SAI. Nhánh feat dựng trên `a5695f5`,
  chậm 1 commit so với nhánh test
  `525eb00` (commit sửa cơ học
  WID-AN-08/09 + khóa lại hash):
  `test/features/app_shell/analytics_flow_test.dart`
  ở feat là bản cũ và dòng 43 của
  `harness/tests.lock` khác nhánh test.
- Sửa 1 — restack: git local KHÔNG có
  quyền push (connector không
  force-push được) nên dùng tree-sync:
  cây của feat nay chứa đúng bản test +
  lock của nhánh test — diff CÂY của
  `test/` + `config/` + `tests.lock`
  giữa test và feat RỖNG (sha256:
  analytics_flow_test.dart `f721142b…`,
  tests.lock `0c530505…`, khớp cả hai
  nhánh). Behind_by theo ĐỒ THỊ commit
  chưa về 0 (feat vẫn dựa trên
  `a5695f5`) — chờ Opus xác nhận chấp
  nhận theo tiền lệ S3-02.
- Sửa 2 — tên quyền AD_ID: quyền Firebase
  gộp vào là
  `com.google.android.gms.permission.AD_ID`.
  Đã sửa cả 3 chỗ: AndroidManifest.xml
  (dòng uses-permission remove),
  contract §9, và cổng trong
  check_e_step.sh — cổng nay kiểm đúng
  dòng remove với tên quyền mới VÀ giá
  trị `false` của cả 3 meta-data. Tự
  kiểm cổng: đổi ngược về tên quyền cũ
  trong bản sao tạm → cổng ĐỎ (đúng kỳ
  vọng); cây đúng → cổng xanh.
- Sửa 3 — bật lại collection ở release:
  `FirebaseAnalyticsSink.enableCollection()`
  gọi `setAnalyticsCollectionEnabled(true)`
  — không await, có catchError + try/catch
  nuốt lỗi; provider gọi khi chọn bản
  Firebase (release + đã init). Contract
  §9 đã sửa câu ghi sai cũ ("SDK tự bật
  lại") thành cơ chế tường minh này.
- Kiểm chứng tại máy: evaluate S4 trên
  cây feat sau sửa XANH mọi cổng local
  (precheck S4-01 với cổng mới OK,
  validator, engine purity, tests lock,
  analyze sạch, **327/327 test**, engine
  coverage **92,4%**); cổng integration
  fail tại máy chỉ vì VM không có
  device — đúng bản chất cổng CI.
  Merged manifest thật: VM không build
  được APK bằng Gradle (giới hạn đã
  biết) — merged manifest phải lấy từ
  artifact CI của PR #74, nhờ Claude
  trích để Paul duyệt; KHÔNG có số liệu
  manifest nào được chế tại máy này.
- Còn treo: Opus soát vòng sửa; điều
  kiện merge phía Paul giữ nguyên
  (ci.yml sau khi push xong, CI 4/4 có
  OK for S4-01, duyệt manifest + minSdk
  24 + code owner).

## 2026-12-01 — S4-01: AnalyticsService (Firebase Analytics) xong ở mức chồng 3 PR, chờ Opus soát (James)

- Nguồn chốt: **verdict Opus cổng S4-01
  `7300259656`** (CHỈNH — bản cổng của James
  `7300005114` là cơ sở). Contract:
  `harness/contracts/S4-01.md` (SA-AN-1..9),
  PR #72 (nhánh contract/S4-01): bảng sự
  kiện/tham số ghim (7 sự kiện); interface
  typed + sink; fire-and-forget, lỗi sink
  nuốt trong service; decorator bọc
  StoreService cho purchase/restore; pin
  firebase_core 5.2.0 + firebase_analytics
  13.1.0; minSdk 24; 4 dòng manifest riêng
  tư; mục ghi cho S4-02 (App Instance ID
  vẫn bị SDK thu thập — khai Data safety)
  và cho S3-04 (điểm vào store mới phải
  qua `_openStore`); block `S4-01` trong
  `tool/check_e_step.sh` + `precheck_s4`
  trong `tool/evaluate.sh`.
- Test (PR #73, nhánh test/S4-01):
  `test/services/analytics_service_test.dart`
  (UNIT-AN-01..07 — ánh xạ từng sự kiện →
  tên + đúng tập tham số, word bỏ hẳn
  grid_size, sink ném lỗi không lan, NoOp
  im lặng) + `test/features/app_shell/analytics_flow_test.dart`
  (WID-AN-01..09 — chuỗi nối dây qua shell
  thật: app_open đúng 1 lần khi cold start,
  theme_selected, puzzle_start/complete
  đúng tham số với duration_seconds đối
  chiếu timeSeconds trong DAO, Play again
  bắn start mới, paywall_view chỉ qua
  _openStore, purchase/restore qua
  decorator chỉ khi outcome thành công,
  sink lỗi vẫn chơi + mua bình thường) +
  helper `test/helpers/fake_analytics.dart`.
  Khóa lại `harness/tests.lock`: 43 file,
  verify OK. Một sửa cơ học SAU khi khóa
  lần đầu (đã khai): WID-AN-08/09 bơm lại
  MyApp nhiều lần trong một ca — State của
  shell được Flutter dùng lại (late final +
  stack điều hướng giữ nguyên) nên phải
  unmount trước mỗi lần bơm lại theo mẫu
  INT-WP-03; ý nghĩa các ca giữ nguyên,
  khóa lại hash của đúng file đó.
- Feat (PR #74, nhánh feat/S4-01-analytics):
  4 file lib mới ở `lib/services/`
  (analytics_events — file DUY NHẤT chứa
  literal tên sự kiện/khóa tham số;
  analytics_service — interface + bản cài
  theo sink + NoOp; firebase_analytics_service
  — sink FlutterFire + provider mặc định
  chỉ release + đã init mới dùng bản
  Firebase; analytics_store_decorator) +
  nối dây `lib/app.dart` (mọi điểm bắn ở
  shell, không màn nào nhận analytics) +
  `lib/main.dart` init Firebase bọc
  try/catch và truyền `analytics:` +
  pubspec pin (pub get resolve sạch:
  firebase_core 5.2.0, firebase_analytics
  13.1.0) + `minSdk = 24` +
  AndroidManifest thêm xmlns:tools, gỡ
  AD_ID bằng tools:node="remove" và 3
  meta-data false. KHÔNG thêm
  google-services.json / plugin Gradle —
  cấu hình Firebase thật là bước riêng
  chờ Paul tạo dự án Firebase; trước bước
  đó bản Firebase không được chọn ở bản
  build nào (init lỗi → NoOp).
  Verify diff `test/` + `config/` +
  `harness/tests.lock` giữa nhánh test và
  feat: RỖNG; toàn bộ diff test→feat chỉ
  gồm lib/ + pubspec + android +
  progress.md này.
- Kiểm chứng tại máy: evaluate S4 XANH
  mọi cổng local (precheck S4-01 OK,
  validator, engine purity, tests lock,
  analyze sạch, **327/327 test** — 311 cũ
  + 16 mới, engine coverage **92,4%**);
  precheck E1–E6 + S1-01..06 + S2-01..04 +
  S3-01..03 đều OK, không regress. Cổng
  integration là cổng CI (VM không có
  device). Ghi nhận: ở lần chạy evaluate
  đầu tiên, 2 golden GLD-RS của S3-03 đỏ
  lẻ tẻ trong khi chạy riêng và chạy lại
  toàn bộ đều đạt — dao động render khi
  máy tải nặng, không liên quan chồng này
  (ca golden bơm StoreScreen độc lập).
- Còn treo (ĐIỀU KIỆN MERGE — cả 3 của
  Paul, contract §12): (1) áp bước ci.yml
  "S4 pre-checks" gọi
  `bash tool/check_e_step.sh S4-01` lên
  nhánh feat qua web UI; (2) duyệt thay
  đổi nền Android — quyền merged manifest
  dự kiến ACCESS_NETWORK_STATE +
  WAKE_LOCK (KHÔNG có AD_ID) và minSdk
  24; (3) xác nhận duyệt code owner trên
  issue #2. Sau merge: bước cấu hình
  Firebase thật riêng (dự án Firebase +
  google-services.json của Paul).

## 2026-12-01 — S3-03: Khôi phục giao dịch xong ở mức chồng 3 PR, chờ Opus soát (James)

- Nguồn chốt: **verdict Opus cổng S3-03
  `7297272608`** (CHỈNH — bản cổng của James
  `7297117840` là cơ sở). Contract:
  `harness/contracts/S3-03.md` (SA-SR-1..8),
  PR #69 (nhánh contract/S3-03): nút Restore
  nhãn đúng "Restore" dưới thẻ, cột cuộn
  được; chữ ghim 3 outcome; cờ bận chung;
  tồn đọng lỗ hổng WID-ST-13/14 ghi nhận
  không sửa; mục BẮT BUỘC cho contract
  S3-04 (test "Restore hoặc mua → quay về →
  thẻ chủ đề mở"); block `S3-03` trong
  `tool/check_e_step.sh` + thêm vào
  `precheck_s3` của `tool/evaluate.sh`.
- Test (PR #70, nhánh test/S3-03): file MỚI
  `test/features/store/store_restore_test.dart`
  — WID-RS-01..13 (3 outcome + chữ/SnackBar,
  đã-Owned, vắng mặt khi loading, hiện ở 3
  trạng thái, cờ bận khóa Buy/Restore/Retry,
  bấm hai lần gọi restore một lần,
  loadCalls không tăng sau restored, restart
  bằng DebugFakeStore trên DB file thật,
  guideline + 200%/320×568 đủ 3 trạng thái
  bằng UniqueKey) + GLD-RS-01/02; helper
  `test/helpers/fake_store.dart` chỉ thêm
  `restoreGate` (SA-SR-4, khóa lại hash).
  Một sửa cơ học trong lúc làm: WID-RS-05
  ẩn SnackBar đầu trước lần bấm thứ hai
  (SnackBar phủ nút Restore, nuốt cú bấm —
  chỉ cơ học test, ý nghĩa ca giữ nguyên).
  Khóa lại `harness/tests.lock`: 40 file,
  verify OK.
- Feat (PR #71, nhánh feat/S3-03-restore):
  chỉ sửa `lib/features/store/store_screen.dart`
  — thêm nút Restore + cột cuộn
  (SingleChildScrollView + ConstrainedBox
  giữ căn giữa) + cờ bận chung `_busy` thay
  `_buying` + `_restore()` theo SA-SR-2/3.
  Verify diff `test/` + `config/` +
  `harness/tests.lock` giữa nhánh test và
  feat: RỖNG; toàn bộ diff test→feat chỉ
  gồm file lib trên + progress.md này.
- Golden: `store.png` (17.038 byte, sha256
  58d37786…) + `store_owned.png` (14.553
  byte, sha256 236239c4…) đã sinh tại máy
  bằng `--update-goldens`, bản sao ở
  `~/workspace/puzze-game/golden-upload/`,
  hash đã khóa vào tests.lock — **ĐÃ upload
  qua GitHub web UI** lên cả hai nhánh
  (test head `7cd19ed`, feat head
  `7b6a643`; James đọc trả đối chiếu sha256
  khớp tests.lock trên cả hai nhánh —
  comment issue `7297650939`).
- Kiểm chứng tại máy: evaluate S3 XANH mọi
  cổng local (precheck S3-01 + S3-02 +
  S3-03 OK, validator, engine purity, tests
  lock, analyze sạch, **311/311 test** —
  296 cũ + 15 mới, engine coverage
  **92,4%**); evaluate S2 cùng kết quả,
  không regress; precheck E1–E6 +
  S1-01..06 + S2-01..04 OK. Cổng
  integration là cổng CI (VM không có
  device).
- Opus đã soát: **verdict OK, merge CÓ
  ĐIỀU KIỆN** (comment `7297992133`) —
  nội dung đạt, CI #71 xanh 4/4 (chưa chạy
  pre-check S3-03 vì ci.yml chưa áp). Còn
  treo đúng 3 điều kiện: Paul áp diff
  ci.yml (thêm 1 dòng
  `bash tool/check_e_step.sh S3-03` vào
  bước S3 pre-checks) lên nhánh feat qua
  web UI → CI head feat xanh 4/4 có dòng
  `OK for S3-03` → Paul xác nhận duyệt
  code owner → Claude merge. Tồn đọng mới
  Opus ghi nhận: `_showMessage`
  (store_screen.dart) không ẩn SnackBar cũ
  trước khi hiện SnackBar mới. Flow
  Maestro giữ nguyên, CHƯA chạy (chờ Paul
  chốt máy/người chạy) — Phase S3 chưa
  đóng.

## 2026-12-01 — S3-02 vòng sửa theo verdict Opus `7293024766`: SỬA, chưa merge (James)

- Contract (PR #66, nhánh contract/S3-02):
  thêm WID-ST-13 (3 guideline truy cập —
  textContrast, labeledTapTarget,
  androidTapTarget — cho StoreScreen ở 3
  trạng thái có gói / Owned / unavailable và
  ThemeSelectScreen khi có onStoreSelected)
  và WID-ST-14 (cỡ chữ 200% trên viewport
  320×568, takeException null) vào §13; §5
  chốt nút Store là `TextButton.icon` với
  `Icons.storefront` + nhãn Store; §13 sửa
  UNIT-DFS-04 "(đóng DB)" → "DAO ném lỗi";
  §12 mở rộng cổng cấm secret key thành mẫu
  `["']sk_` (sửa cả block S3-02 trong
  `tool/check_e_step.sh`); sửa câu điều kiện
  merge ở §1/§14 (diff ci.yml chỉ thêm bước
  S3 pre-checks vào job Static gates, KHÔNG
  có job Maestro; job Maestro chỉ chặn đóng
  Phase S3); bỏ câu nhắc "flow Restore thứ
  hai" ở §11 và §14.
- Test (PR #67, nhánh test/S3-02): viết
  WID-ST-13/14 vào
  `test/features/store/store_screen_test.dart`,
  khóa lại hash trong `harness/tests.lock`
  (verify OK, 37 file). Chạy riêng file này
  trên cây chưa có icon: 14/14 XANH — hai ca
  mới không đỏ vì guideline đạt ngay cả với
  TextButton trơn; icon vẫn được thêm ở feat
  vì contract §5/verdict chốt TextButton.icon.
- Feat (PR #68, nhánh feat/S3-02-store): nút
  Store → `TextButton.icon(Icons.storefront)`;
  đồng bộ contract/test/lock/check_e_step từ
  hai nhánh dưới để diff PR #68 so với nhánh
  test chỉ còn `lib/` + `harness/progress.md`.
- Kiểm chứng tại máy: evaluate S3 XANH mọi
  cổng local (precheck S3-01 + S3-02 OK,
  validator, engine purity, tests lock,
  analyze sạch, **296/296 test** — 294 cũ + 2
  mới, engine coverage **92,4%**); evaluate
  S2 cùng kết quả, không regress; precheck
  E1–E6 + S1-01..06 OK. Cổng integration là
  cổng CI (VM không có device). Chưa merge:
  chờ Paul áp diff ci.yml (comment
  `7293092547`) lên nhánh feat qua web UI →
  CI head feat xanh 4/4 + 1 lượt duyệt code
  owner → Claude merge theo thứ tự verdict
  đã chốt.

## 2026-12-01 — S3-02: Màn store xong ở mức chồng 3 PR, chờ Opus soát (James)

- Nguồn chốt: **verdict Opus S3-02
  `7291581694`** (Đ-API, Đ-entry, Đ-price,
  Đ-state, Đ-restore, Đ-scope, Phụ 1–4) +
  **verdict Đ6 `7291228133`**. Contract:
  `harness/contracts/S3-02.md` (SA-ST-1..11),
  PR #66 (nhánh contract/S3-02).
- Test viết trước (PR #67, nhánh test/S3-02):
  WID-ST-01..12 (entry Store có/không callback
  — golden theme_select không đổi; shell mở
  store; shell lazy; 4 kết quả mua theo chữ
  ghim), UNIT-ST-01..11 (RevenueCat qua
  provider/executor giả: chỉ current, khớp
  storeProduct.identifier, purchased chỉ khi
  entitlement active, cancelled/pending theo
  mã lỗi; StoreConfig.load), UNIT-DFS-01..06
  (DebugFakeStore trên DB file thật) +
  `test/helpers/fake_store.dart`; config thêm
  3 key (key rỗng, level1_pack, level1) trên
  nhánh test; flow `.maestro/
  store_fake_purchase.yaml` khóa hash cùng
  nhánh test (tiền lệ persistence_restart).
  Hai sửa cơ học có kiểm soát trên nhánh test
  sau khi khóa: UNIT-ST đổi biến closure thành
  khai báo hàm (lint analyze, khóa lại hash);
  UNIT-DFS-04 đổi cơ chế tiêm lỗi từ đóng DB
  sang DAO ném lỗi (drift tự mở lại DB khi có
  query mới — cơ chế cũ không tin cậy, đã ghi
  lý do trong file test).
- Code (nhánh feat/S3-02-store):
  `lib/services/store_service.dart` (interface
  + kiểu app, không import SDK, không ném lỗi),
  `lib/services/revenuecat_store_service.dart`
  (provider/executor tiêm được theo SA-ENT-3;
  mua bằng Purchases.purchase — bản deprecated
  bị cấm và có cổng tĩnh chặn),
  `lib/services/store_config.dart` (nơi duy
  nhất đọc 3 key), `lib/features/store/
  store_screen.dart` (chữ ghim nguyên văn;
  unavailable + Retry; mua xong ở lại màn,
  thẻ → Owned + "Purchase complete."; hủy →
  im lặng; nút khóa khi đang mua),
  `lib/services/debug_fake_store.dart` +
  `lib/main_fake_store.dart` (Đ6: guard
  kDebugMode, sentinel FAKE STORE, trạng thái
  qua settings tiền tố debug_fake_store.),
  wiring app.dart (late final, lazy — WID-ST-12)
  + main.dart (chỉ configure khi key khác
  rỗng, bọc try/catch) + ThemeSelectScreen
  thêm onStoreSelected (AppBar chỉ khi có
  callback).
- Kiểm chứng tại máy: evaluate S3 XANH mọi
  cổng local (precheck S3-01 + S3-02, validator,
  engine purity, tests lock, analyze sạch,
  **294/294 test**, engine coverage **92,4%**);
  evaluate S2 cùng kết quả (không regress);
  precheck E1–E6 OK. Cổng integration là cổng
  CI (máy này không có device). Diff `test/` +
  `config/` + `harness/tests.lock` giữa nhánh
  test và feat: RỖNG.
- CHƯA chạy: flow Maestro
  store_fake_purchase.yaml (không có
  emulator/Maestro trên VM; nút Restore là
  S3-03 nên flow chạy trọn sau S3-03) — KHÔNG
  ghi IAP đã kiểm chứng. Điều kiện merge ngoài
  chồng: job CI Maestro cần sửa
  `.github/workflows/**` (Paul/Claude qua web
  UI). Restore UI + WID Restore + golden store
  → S3-03; gắn cổng vào UI → S3-04 (contract
  S3-01 §9). Không tự merge — chờ Opus
  soát/Claude merge.

## 2026-12-01 — S3-01: EntitlementService xong ở mức hàm/service, chờ Opus soát (James)

- Nguồn chốt: cổng thiết kế `7248463212`, bản
  soát `7289735351`, James xác nhận `7289764037`,
  **verdict chính thức của Opus `7289957091`**
  (Đ1–Đ7, cả 7 điểm chốt). Contract:
  `harness/contracts/S3-01.md` (SA-ENT-1..8),
  PR #63 (nhánh contract/S3-01, head `f5b0e4b`).
- Test viết trước (PR #64, nhánh test/S3-01,
  head `dd63a7a`): `test/services/
  entitlement_service_test.dart` — UNIT-ENT-01..15
  (Fake trả true/false/lỗi; RevenueCat qua
  provider giả: chưa configure → false, active →
  true, không có → false, provider lỗi → false;
  `accessiblePuzzleIds` đủ các biên: owns/
  không owns, freeCount 0, freeCount âm →
  ArgumentError, chủ đề ít hình hơn freeCount,
  chủ đề rỗng, hình level 2 xen kẽ không chiếm
  suất và không bao giờ xuất hiện kể cả khi đã
  mua, thứ tự manifest) + `test/helpers/
  fake_entitlement.dart`; hash cả hai file đã
  khóa vào `harness/tests.lock`.
- Code (nhánh feat/S3-01-entitlement):
  `lib/services/entitlement_service.dart` —
  interface `EntitlementService`
  (`Future<bool> hasEntitlement(String id)`,
  không bao giờ ném lỗi, fail-closed) +
  `RevenueCatEntitlementService` (entitlement ID
  qua constructor, provider tiêm được
  `CustomerInfoProvider`; provider mặc định
  kiểm `Purchases.isConfigured` trước, chưa
  cấu hình trả null → false; không tự cache;
  KHÔNG nối vào app.dart ở bước này) và
  `lib/services/accessible_puzzles.dart` — hàm
  thuần `accessiblePuzzleIds` nhận bool
  `ownsBasePack` đã giải sẵn + `freeCount` từ
  tầng gọi (không viết cứng số 2 trong lib,
  không key config mới). API purchases_flutter
  11.0.6 đã đối chiếu từ source package:
  `isConfigured` là `Future<bool>` getter,
  `getCustomerInfo()` → `CustomerInfo`,
  `entitlements.active` là Map theo ID.
- Kiểm chứng tại máy: `evaluate.sh S3` xanh mọi
  cổng local (precheck S3-01, validator, engine
  purity, tests lock, analyze, unit test +
  coverage, engine coverage 92,4% — 367/397,
  giữ nguyên mốc đóng S2); tổng **265/265 test
  pass** (250 cũ + 15 UNIT-ENT); `evaluate.sh
  S2` không regress, precheck E1–E6 OK; cổng
  integration là cổng CI (máy local không có
  device — như các bước trước). Coverage của
  hai file mới: `accessible_puzzles.dart` 9/9
  dòng; `entitlement_service.dart` 4/8 — 4 dòng
  chưa phủ là provider mặc định (3 dòng, không
  gọi SDK thật trong unit test — verdict Đ3 đã
  liệu trước, giữ thật ít dòng) và getter
  `entitlementId`. Diff `test/` +
  `harness/tests.lock` giữa nhánh test và feat
  RỖNG; feat chỉ thêm đúng 2 file lib.
- Còn treo: chờ Opus soát/Claude merge chồng
  #63/#64/PR feat. Việc bắt buộc của S3-04 đã
  ghi ở contract S3-01 §9 (nối
  `accessiblePuzzleIds` vào `_openPuzzle`, đổi
  `totalOwned` — người chưa mua không chạy cổng
  75% trên tập free, chuyển `threshold` sang
  đọc `gateThreshold` từ config). Trước
  contract S3-02 phải chốt cách đưa bản giả vào
  build debug cho Maestro (contract §10). S3-02
  và S3-05 chờ entitlement ID, product ID và
  public SDK key của Paul (Đ7 — không chặn
  S3-01).

## 2026-11-29 — S2-04a: hoàn tất theo Hướng B, chờ merge (James)

- Opus chốt **Hướng B** ở comment `7242884665`:
  số đo 3.35 trên chip `its` là artifact lấy mẫu
  histogram của `textContrastGuideline` (màu khử
  răng cưa #8D7BBB của glyph 14px trong Wrap);
  tỉ lệ thật #6750A4/#F7F2FA = 6.2 ≥ 4.5, đạt
  WCAG AA — không phải vi phạm thật. Hướng A
  (chip filled) bị bác vì đổi thiết kế để né
  giới hạn công cụ đo. Bằng chứng đầy đủ đã ghi
  vào contract S2-04a §6.
- Đã thực hiện: **rút WID-WP-19** khỏi
  `test/features/word_play/word_play_test.dart`
  (còn lại comment trỏ về contract §6), cập nhật
  `harness/tests.lock` (file test sha256 mới
  `13e3c5be…`; golden giữ `c7a2fabb…`); thiết kế
  chip giữ nguyên ElevatedButton M3 mặc định;
  phần sửa placeholder `grey.shade700` giữ
  nguyên (vi phạm thật ≈ 2.7 đã hết).
- Kiểm chứng: `evaluate.sh S2` xanh toàn bộ tại
  máy trên bản feat (250/250 test), `evaluate.sh
  S1` không regress; diff `test/` +
  `harness/tests.lock` giữa nhánh test và nhánh
  feat rỗng; golden không đổi. Chồng chờ Claude
  re-check CI + merge như thường lệ.

## 2026-11-29 — S2-04a: mở contract chồng nhỏ textContrast màn word (James)

- `harness/contracts/S2-04a.md`: thực hiện việc
  Opus đã duyệt hướng ở comment merge S2-04
  (`7242430579`, Point 2) — placeholder màn word
  `Colors.grey` → `Colors.grey.shade700`, thêm
  WID-WP-19 (textContrastGuideline cho màn word),
  sinh lại golden `word_play.png` có chủ đích.
  Nguồn điểm lệch: contract S2-04 §8.
- Phase S2 đã đăng tổng kết đóng (comment
  `7242578106`), xin Opus chấm UX theo
  ux_rubric.md; chồng này không chặn việc đóng S2.

## 2026-11-29 — S2-04a: CI re-trigger sau Hướng B (James)

- CI không tự chạy cho head `d675ca8` của PR #61
  (sau ~20 phút không có run mới; Claude báo ở
  comment `7243321329`). `update_pull_request_branch`
  qua API thất bại vì conflict ở đúng file này
  (`harness/progress.md`) giữa hai nhánh — các commit
  tree-sync song song ở vòng Hướng B làm hai bản
  progress.md lệch nhau; phần còn lại của chồng
  nhất quán (diff `test/` + `harness/tests.lock`
  giữa test ↔ feat rỗng, merge khô feat ↔ main sạch).
- Commit này (chỉ thêm mục này vào progress.md)
  khơi sự kiện synchronize để CI chạy lại trên
  nhánh feat. Nội dung code/test của chồng không đổi.

## 2026-11-29 — S2-04a: code xong phần đã duyệt, DỪNG ở node chip chờ Opus (James)

- Placeholder màn word đã đổi `Colors.grey` →
  `Colors.grey.shade700` (bỏ `const` ở Align vì
  `shade700` không phải hằng biên dịch); golden
  `word_play.png` sinh lại (sha256 `c7a2fabb…`),
  WID-WP-09 pass với golden mới.
- **WID-WP-19 vẫn FAIL ở node chip `its`** (đo
  3.35 < 4.5) — KHÔNG phải placeholder: màu tối
  phổ biến nhất mà guideline lấy mẫu là màu khử
  răng cưa #8D7BBB (primary pha ≈ 73,6% với nền);
  tỉ lệ theo màu đúng #6750A4/#F7F2FA ≈ 6,2.
  Chi tiết probe + các hướng đã thử (filled PASS,
  16px PASS, bold PASS, tối màu chữ vẫn FAIL
  4.00) ở contract S2-04a §6 và comment tổng kết
  chồng trên issue #2. Theo quy tắc dừng, chờ
  Opus chốt hướng; chồng không tự nới test,
  không tự đổi thiết kế chip.
## 2026-11-29 — S2-04: code xong, evaluate xanh (James)

- PR `feat/S2-04-semantics`: chỉ sửa 2 file lib
  theo SA-J4. `jigsaw_play_screen.dart`: lớp
  overlay Semantics trong suốt trên Stack — một
  node cho mỗi mảnh (rect board/khay đúng như
  painter vẽ, lấy theo trạng thái chứ không theo
  vị trí kéo thoáng qua) và mỗi ô trống; nhãn
  theo vị trí HIỆN TẠI + số khay (E3 3.4) + hậu
  tố `, selected`; `_handleTap` tách thành
  `_handleTapAt(Offset)` để `onTap` của node
  dùng lại đúng rẽ nhánh chạm (SA-J2-1..4) —
  TalkBack double-tap chọn/bỏ chọn/đặt được;
  `_resolvePlacement` phát `sendAnnouncement`:
  `Piece N placed correctly` khi `isCorrect`,
  thêm `Puzzle completed` khi `justCompleted`,
  ngoài ra không announce. Painter/engine không
  đổi. `word_play_screen.dart`: nhãn chip
  `<token>, in word bank` /
  `<token>, in your sentence, position k of n`
  (chip Semantics thêm `container: true` để node
  không bị gộp vào container zone ở trạng thái
  hàng đáp án còn một chip — đã kiểm bằng probe);
  hai zone bọc `Semantics(container: true)` đúng
  nhãn nhóm, tiêu đề zone `ExcludeSemantics` theo
  mẫu SA-S5-3; notice bọc `liveRegion: true`;
  hoàn thành câu phát `Puzzle completed`.
- **Đính chính cơ chế SA-J4-1 (ghi cả trong
  contract §2 ở PR này):** KHÔNG bọc
  `IgnorePointer` như câu chữ verdict — trên SDK
  3.50.1 `RenderIgnorePointer` đặt
  `isBlockingUserActions` cho subtree, làm
  action `tap` của node bị chặn, phá đúng
  SA-J4-5. Overlay không bọc gì vẫn không nhận
  hit (render object là annotation thuần trên
  box không con, hit test rơi qua) — toàn bộ bộ
  gesture cũ xanh là bằng chứng hit-test không
  đổi. Mục tiêu SA-J4-1 giữ nguyên, chờ Opus xác
  nhận đính chính.
- **Cổng còn CHỜ (không chặn merge S2-04, không
  chặn đóng S2 — SA-J4-8):** (1) TalkBack thủ
  công trên máy thật của Paul — vuốt qua từng
  mảnh nghe nhãn, double-tap chọn/đặt, nghe
  announce khi đặt đúng; Paul ghi model máy +
  bản Android + ngày khi làm xong. (2) Perf máy
  thật cấu hình thấp (SA-S6-1/SA-J3-4) — vẫn CHỜ
  máy của Paul như các bước trước.
- **Điểm chờ Opus quyết (contract §8):**
  textContrast của màn word — placeholder
  `Colors.grey` có từ S2-01 làm guideline fail
  (≈ 2.7 < 4.5); chồng này không tự sửa màu vì
  sửa là đổi golden `word_play.png` (đụng
  SA-J4-7). Khuyến nghị chồng nhỏ riêng:
  `grey.shade700` + sinh lại golden + ca
  textContrast cho màn word.
- Kiểm chứng tại máy: `evaluate.sh S2` PASS mọi
  cổng local (pre-check S2-01..04 OK, content
  validator PASS, purity PASS, tests lock PASS,
  analyze PASS, **250/250 test** = 234 cũ + 16
  ca mới, engine coverage **92,4%**);
  `evaluate.sh S1` cũng PASS tương tự — không
  regress. Cổng integration fail tại máy chỉ vì
  không có device (cổng CI). Golden KHÔNG đổi:
  `theme_select.png` `4f435443…` +
  `word_play.png` `150c61ba…` khớp tests.lock và
  cả hai ca golden pass tại máy. Diff `test/` +
  `integration_test/` + `tests.lock` giữa nhánh
  test và feat: rỗng (hash 4 file test khớp bản
  đã khóa trên nhánh test).

## 2026-11-29 — S2-04: test đã khóa (James)

- PR `test/S2-04` (xếp chồng trên contract):
  `jigsaw_play_test.dart` thêm nhóm S2-04
  (WID-JP-29..36: nhãn khay/ô trống ban đầu, nhãn
  theo vị trí hiện tại + hậu tố selected, kỷ luật
  announce ở cả hai đường kéo/chạm, announce
  hoàn thành, semantics-tap chọn/bỏ chọn/đặt +
  semantics-tap occupant, guideline
  textContrast + labeledTapTarget cho màn chơi)
  — hash mới `1c53c62c…`;
  `word_play_test.dart` thêm WID-WP-13..18 (nhãn
  chip theo zone/vị trí, container hai zone,
  notice liveRegion, announce `Puzzle completed`,
  guideline mode select + labeledTapTarget word)
  — hash mới `5dd48807…`;
  `theme_select_test.dart` thêm WID-TS-11
  (textContrast) — hash mới `014d61d8…`;
  `completion_screen_test.dart` thêm WID-CP-07
  (textContrast) — hash mới `5dd786da…`. Cả bốn
  khóa lại vào `harness/tests.lock` (cập nhật có
  kiểm soát, verify OK); pre-check `S2-04` OK ở
  giai đoạn test; analyze sạch.
- Kiểm chứng đỏ-đúng-lý-do: chạy 4 file test trên
  code main hiện tại — đỏ đúng 11 ca mới phụ
  thuộc feat (WID-JP-29..35, WID-WP-13..16); 5 ca
  guideline (WID-JP-36, WID-WP-17/18, WID-TS-11,
  WID-CP-07) đã pass ngay theo đúng bằng chứng
  probe; không ca cũ nào gãy. Golden không đụng.

## 2026-11-29 — S2-04: mở contract (James)

- `harness/contracts/S2-04.md`: ghi 8 chốt của
  Opus (comment `7241495251`, SA-J4-1..SA-J4-8,
  chốt theo khuyến nghị ở cổng `7241211352`) —
  Semantics + trình đọc màn hình: overlay
  Semantics trong suốt (IgnorePointer) theo rect
  hiện tại của từng mảnh, painter/engine không
  đổi (SA-J4-1); nhãn theo vị trí HIỆN TẠI + số
  khay E3 3.4, không lộ ô nhà, hậu tố
  `, selected` (SA-J4-2); announce khi đặt đúng +
  khi hoàn thành qua `sendAnnouncement` từ
  `_resolvePlacement`, không announce khi
  chọn/đặt sai (SA-J4-3); word mode làm đủ
  SA-WP-9 — nhãn chip theo zone/vị trí, 2 zone là
  Semantics container, notice liveRegion,
  announce khi câu đúng (SA-J4-4); node mảnh/ô
  trống có `onTap` dùng lại rẽ nhánh `_handleTap`
  để TalkBack thao tác được (SA-J4-5); guideline
  theo SA-J4-6; bộ test WID-JP-29..36 +
  WID-WP-13..18 + WID-TS-11 + WID-CP-07, golden
  KHÔNG đổi (SA-J4-7); TalkBack thủ công của Paul
  ghi CHỜ, không chặn merge/đóng S2 (SA-J4-8).
- **Ngôn ngữ nhãn (ghi rõ trong contract §0):**
  comment chốt viết mẫu nhãn bằng tiếng Việt vì
  thảo luận trên issue bằng tiếng Việt; game là
  English only nên contract lấy mẫu tiếng Anh
  của cổng `7241211352` làm chuẩn, ánh xạ 1-1
  (vd `Piece N, in tray, not placed`,
  `Piece 5 placed correctly`, `Puzzle completed`)
  — chờ Opus xác nhận khi soát chồng. Mẫu nhãn ô
  trống `Empty cell, row R column C` và mẫu
  announce hoàn thành của word `Puzzle completed`
  cũng là điểm contract tự chốt, ghi rõ.
- **Điểm lệch SA-J4-6 có bằng chứng (contract
  §8):** probe thật trên main `a3e1e6da` trước
  khi viết contract — 4/5 màn pass cả
  textContrast + labeledTapTarget; **màn word
  FAIL textContrast** vì placeholder
  `Tap the words below to build your sentence`
  màu `Colors.grey` (≈ 2.7 < 4.5), vi phạm có từ
  S2-01. Sửa màu sẽ đổi golden `word_play.png` —
  đụng chốt SA-J4-7 — nên chồng này KHÔNG tự sửa
  màu, WID-WP-18 chỉ khóa labeledTapTarget cho
  màn word, và điểm này chờ Opus quyết (khuyến
  nghị: chồng nhỏ riêng — `grey.shade700` + sinh
  lại golden + thêm ca textContrast word).
- Khối pre-check `S2-04` trong
  `tool/check_e_step.sh` + thêm `S2-04` vào
  `precheck_s2` trong `tool/evaluate.sh`. Ở giai
  đoạn contract, pre-check S2-04 fail đúng lý do
  đầu tiên (WID-JP-29 chưa khai báo — test viết ở
  nhánh test xếp chồng tiếp theo); các pre-check
  S2-01..03 vẫn OK.

## 2026-11-28 — S2-03: code xong, evaluate xanh (James)

- PR `feat/S2-03-grid-sizes`: chỉ sửa 2 file lib
  theo SA-J3-1. `mode_select_screen.dart`:
  ModeSelect thành StatefulWidget giữ
  `int _gridSize = 3`; dưới title là nhãn "Grid
  size" + hàng chip ChoiceChip "3×3 / 4×4 / 6×6"
  (Wrap căn giữa — một hàng khi đủ chỗ, tự xuống
  dòng ở cỡ chữ 200% thay vì tràn); nút Jigsaw
  gọi `onJigsawSelected(_gridSize)` với chữ ký
  mới `void Function(int gridSize)`, Words giữ
  `VoidCallback` và bỏ qua cỡ lưới. `app.dart`:
  hàm `_startJigsaw(context, dao, asset,
  tolerance, gs)` đẩy màn chơi với
  `gridSize: gs`; `_playScreen` /
  `_onPuzzleCompleted` mang theo `gridSize` nên
  Play again dựng lại đúng cỡ đã chọn, không
  reset về 3. Engine/schema/hình học không đổi
  (SA-J3-2/3/5).
- **Ghi chú SA-J3-2 (tiến độ theo cỡ lưới):**
  khóa DB `(image_id, mode)` giữ nguyên — giải
  một hình ở bất kỳ cỡ nào cũng là MỘT dòng,
  `best_time` là min chung mọi cỡ; S3-04 đếm sự
  tồn tại của dòng cho cổng 75%, không đếm theo
  cỡ. Nếu S3+ cần leaderboard theo cỡ thì làm
  migration riêng lúc đó.
- **Cổng còn CHỜ:** perf máy thật cấu hình thấp
  của Paul (SA-J3-4 + SA-S6-1) — số emulator của
  PERF-03 là indicative, S2-03 không tự đóng
  cổng máy thật; mục meminfo/PSS của §6 cũng là
  việc máy thật, còn treo.
- Kiểm chứng tại máy: `evaluate.sh S2` PASS mọi
  cổng local (pre-check S2-01 + S2-02 + S2-03 OK,
  content validator PASS, purity PASS, tests
  lock PASS, analyze PASS, **234/234 test** =
  227 cũ + WID-JP-23..28 + WID-WP-12, engine
  coverage **92,4%**); `evaluate.sh S1` cũng PASS
  tương tự — không regress. Cổng integration
  fail tại máy chỉ vì "No devices are connected"
  (cổng CI — PERF-03 chạy ở android-it trên CI).
  Diff `test/` + `integration_test/` +
  `tests.lock` giữa nhánh test và feat: rỗng.
  (Nhánh feat remote được tạo trước commit sửa
  analyze trên nhánh test nên bản push feat mang
  kèm đúng hai file đó — jigsaw_play_test.dart +
  tests.lock — với nội dung khớp từng byte nhánh
  test đã cập nhật; cây của hai nhánh không lệch.)

## 2026-11-28 — S2-03: sửa analyze trên nhánh test (James)

- Commit bổ sung trên `test/S2-03` (sau khi khóa
  lần đầu): bỏ hai delegate 3×3 không còn được
  dùng (`_cell`, `_scrollForSlot` — bản tổng quát
  đã thay thế, analyze báo unused_element) và
  thêm `!` cho lời gọi precache trong WID-JP-28.
  Không ca test nào đổi khẳng định; hash của
  `jigsaw_play_test.dart` khóa lại thành
  `d01d6f95…`, pre-check S2-03 + verify tests
  lock vẫn OK.

## 2026-11-28 — S2-03: test đã khóa (James)

- PR `test/S2-03`: `test/features/jigsaw_play/jigsaw_play_test.dart`
  tổng quát hoá helper theo gridSize (mặc định 3,
  ca cũ không đổi hành vi) + thêm nhóm S2-03
  (WID-JP-23..28: số mảnh/khay ở 4×4 và 6×6, kéo
  1 mảnh về home ở 6×6, chạm-chọn-chạm-đặt ở
  6×6, hoàn thành trọn 4×4, cỡ chữ 200% ở 6×6)
  — hash mới `48856354…`;
  `integration_test/perf_test.dart` tổng quát hoá
  helper theo `(gridSize, pieceCount)` + PERF-03
  (6×6, trace kéo 20 mảnh đầu về home, cùng
  reportKey `timeline`) — hash mới `907d956f…`;
  `test/features/word_play/word_play_test.dart`
  thêm WID-WP-12 (wiring chọn cỡ ở ModeSelect:
  mặc định 3, chip 6×6 → 6, chip 4×4 → 4) và sửa
  cơ học hai closure của WID-WP-10/11 cho chữ ký
  callback mới (khẳng định không đổi) — hash mới
  `669b7b2f…`. Cả ba khóa vào `harness/tests.lock`;
  pre-check `S2-03` OK ở giai đoạn test (verify
  tests lock OK). Bộ test tham chiếu chữ ký
  ModeSelect mới chưa tồn tại — đỏ biên dịch cho
  tới nhánh feat (đúng quy trình test-viết-trước).

## 2026-11-28 — S2-03: mở contract (James)

- `harness/contracts/S2-03.md`: ghi 6 chốt của
  Opus (comment `7240249925`, SA-J3-1..SA-J3-6,
  chốt theo khuyến nghị ở cổng `7240142808`) —
  lưới 4×4 và 6×6: ModeSelect thành Stateful giữ
  `_gridSize = 3`, hàng chip "3×3 | 4×4 | 6×6"
  nhãn "Grid size" phía trên 2 nút mode, callback
  mới `onJigsawSelected(int gridSize)` +
  `app.dart` nối `_startJigsaw(gs)` và Play again
  giữ nguyên cỡ đã chọn; KHÔNG đổi schema DB
  (khóa `(image_id, mode)`, best_time min chung —
  leaderboard theo cỡ cần thì migration riêng ở
  S3+, SA-J3-2); không lưu lựa chọn cỡ
  (SA-J3-3); PERF-03 kéo 20 mảnh đầu ở 6×6 trong
  profile mode, ngưỡng p90 build + rasterizer
  < 16 ms (`perf_03_p90_ms: 16` thêm vào
  thresholds.yaml ở PR này), số emulator vẫn
  indicative và cổng máy thật vẫn CHỜ máy của
  Paul (SA-J3-4); không đổi hình học, trayHeight
  112 mọi cỡ (SA-J3-5); bộ test WID-JP-23..28 +
  PERF-03, không IT giải trọn 6×6, không golden
  mới (SA-J3-6). Contract tự chốt thêm WID-WP-12
  cho wiring ModeSelect (verdict không kê ID
  riêng) và ghi rõ cập nhật cơ học ép buộc ở
  WID-WP-10/11 do đổi chữ ký callback — chờ Opus
  xác nhận khi soát chồng.
- Khối pre-check `S2-03` trong
  `tool/check_e_step.sh` + thêm `S2-03` vào
  `precheck_s2` trong `tool/evaluate.sh`. Ở giai
  đoạn contract, pre-check S2-03 fail đúng lý do
  đầu tiên (WID-JP-23 chưa khai báo — test viết ở
  nhánh test xếp chồng tiếp theo); các pre-check
  S2-01/S2-02 vẫn OK.

## 2026-11-28 — S2-02: code xong, evaluate xanh (James)

- PR `feat/S2-02-tap-place`: chỉ sửa 2 file
  theo SA-J2-8. `jigsaw_board_painter.dart` thêm
  field `selectedPieceId` (cửa sổ test như
  `hintCell`) + viền chọn 3 px `0xFF1565C0` ở ô
  board hoặc ô khay theo vị trí hiện tại của
  mảnh + `shouldRepaint`.
  `jigsaw_play_screen.dart`: trạng thái
  `int? _selectedPieceId`; máy trạng thái pointer
  thêm nhánh chạm — up với độ lệch lớn nhất
  ≤ 18 dp và chưa thành nhấc kéo long-press thì
  là chạm (chạm xuống ô board trống giờ cũng
  được theo dõi để nhận chạm đặt); chạm luôn
  tác động lên vật bị chạm (chọn/toggle/đổi
  chọn — đường chạm không sinh
  `rejectedOccupied`), ô đích của chạm là ô
  chứa điểm chạm (floor, không `snapTarget`);
  thả-kéo và chạm dùng chung một hàm resolve
  qua `PlacePiece` + một đường hoàn thành gọi
  `onCompleted` đúng 1 lần; chọn bị dọn khi
  drag thật di chuyển > 18 dp, khi đặt thành
  công qua chạm, hoặc khi chạm lại vật đang
  chọn; cuộn khay giữ chọn (nhánh cuộn không đi
  qua drag). Engine/constructor/`app.dart`
  không đổi; Semantics để S2-04 (SA-J2-10).
- Kiểm chứng tại máy: `evaluate.sh S2` PASS mọi
  cổng local (pre-check S2-01 + S2-02 OK, content
  validator PASS, purity PASS, tests lock PASS,
  analyze PASS, **227/227 test** = 217 cũ + 10
  WID-JP mới, engine coverage **92,4%**);
  `evaluate.sh S1` cũng PASS tương tự — không
  regress. Cổng integration fail tại máy chỉ vì
  "No devices are connected" (cổng CI — IT-J-07/08
  chạy ở android-it trên CI).

## 2026-11-28 — S2-02: test đã khóa (James)

- PR `test/S2-02`: `test/features/jigsaw_play/jigsaw_play_test.dart`
  thêm nhóm S2-02 (WID-JP-13..22: chọn ở khay,
  chạm lại bỏ chọn, đổi chọn, chạm ô trống đặt
  đúng/đặt sai, chạm occupant đổi chọn, chọn
  mảnh board + di chuyển bằng chạm, cuộn giữ
  chọn, kéo thật dọn chọn, giải trọn bằng chạm
  → `onCompleted` 1 lần) — hash mới của file
  `aee373ba…`; file mới
  `integration_test/jigsaw_tap_place_test.dart`
  (IT-J-07 giải trọn 3×3 chỉ bằng chạm, IT-J-08
  chọn → đặt sai → di chuyển lại bằng chạm —
  `737af033…`). Cả hai khóa vào
  `harness/tests.lock`; pre-check `S2-02` OK ở
  giai đoạn test (verify tests lock OK). Bộ test
  tham chiếu field `selectedPieceId` của painter
  chưa tồn tại — đỏ biên dịch cho tới nhánh feat
  (đúng quy trình test-viết-trước).

## 2026-11-28 — S2-02: mở contract (James)

- `harness/contracts/S2-02.md`: ghi 10 chốt của
  Opus (comment `7239396699`, SA-J2-1..SA-J2-10,
  chốt theo khuyến nghị ở cổng `7239258618`, một
  làm rõ: ca IT-J-08 bắt buộc) — chạm-chọn-chạm-đặt
  cho màn chơi: toggle chọn ở khay + trạng thái
  `selectedPieceId` qua painter, mảnh board cũng
  chọn/di chuyển bằng chạm (ngưỡng 18 dp), ô đích
  là ô chứa điểm chạm (không dùng `snapTarget`),
  không đường về khay, chạm luôn tác động lên vật
  bị chạm (đường chạm không sinh
  `rejectedOccupied`), cuộn giữ chọn + long-press
  giữ nguyên, hai đường cùng tồn tại với hàm
  resolve chung và 3 điểm dọn chọn, viền chọn
  3 px `0xFF1565C0`, chỉ sửa 2 file jigsaw_play
  (không constructor/engine/`app.dart` mới), bộ
  test WID-JP-13..22 + IT-J-07/08 với định nghĩa
  "không kéo" = không cử chỉ kéo nào áp lên mảnh,
  Semantics để S2-04.
- Khối pre-check `S2-02` trong
  `tool/check_e_step.sh` + thêm `S2-02` vào
  `precheck_s2` trong `tool/evaluate.sh`. Ở giai
  đoạn contract, pre-check S2-02 fail đúng lý do
  đầu tiên (file integration
  `jigsaw_tap_place_test.dart` chưa tồn tại) —
  test viết ở nhánh test xếp chồng tiếp theo.

## 2026-11-28 — S2-01: code xong, evaluate xanh (James)

- PR `feat/S2-01-word-play`: loader + model thêm
  `textEnWord`/`textEnAlt` (SA-WP-2/3); schema
  pipeline thêm `en_word`/`en_alt` vào whitelist
  của `text`; manifest a1p1 thêm `en_word` (không
  thêm `en_alt`); `ModeSelectScreen` mới (thumb +
  title, nút Words disable khi không có en_word);
  `WordPlayScreen` mới (một cột cuộn, chip nút
  thật key theo index+vùng, tự kiểm khi hàng đầy,
  notice `Not quite — try rearranging`, Stopwatch
  từ initState); shell nối đường vào qua mode
  select và handler hoàn thành mode `word`
  (markSolved trước CompletionScreen, Play again
  dựng màn word mới). Header hai màn mới có
  `errorBuilder` cho ảnh thumb (contract §14).
- Kiểm chứng tại máy: `evaluate.sh S2` PASS mọi
  cổng tất định (pre-check S2-01 OK, content
  validator PASS, purity PASS, tests lock PASS,
  analyze PASS, **217/217 test** = 199 cũ + 18
  mới, engine coverage **92,4%**); `evaluate.sh
  S1` cũng PASS tương tự — không regress. Cổng
  integration fail tại máy chỉ vì "No devices
  are connected" (Đ11 — cổng CI).
- Golden `word_play.png` sha256 `150c61ba…`
  (25.783 bytes) đã khóa trong tests.lock; PNG
  chờ phòng upload qua GitHub web UI lên nhánh
  test + feat (CI đỏ ở pre-check S2-01 tới khi
  PNG lên đủ hai nhánh — tiền lệ S1-03).

## 2026-11-28 — S2-01: test đã khóa (James)

- PR `test/S2-01`: `test/features/word_play/word_play_test.dart`
  (WID-WP-01..11, `5cfa9da6…`),
  `test/features/app_shell/word_completion_flow_test.dart`
  (INT-WP-01..03, `1c5a3744…`),
  `test/data/asset_loader_word_test.dart`
  (UNIT-AW-01..04, `2a0989c4…`) — khóa vào
  `harness/tests.lock`.
- Cập nhật cơ học theo SA-WP-1 (contract §14):
  INT-CS thêm một chạm "Jigsaw" sau thẻ Animals
  (`completion_flow_test.dart`, hash mới
  `20f8cfe8…`) và Maestro
  `persistence_restart.yaml` thêm `tapOn: "Jigsaw"`
  (hash mới `31d78ef2…`) — ID/kịch bản/assert khác
  không đổi, khóa hash lại.
- Golden `test/goldens/word_play.png`: sinh tại
  máy khi nhánh feat có màn hình, hash khóa bổ
  sung vào tests.lock trên nhánh test ngay sau
  đó; PNG đi đường GitHub web UI (không qua
  connector) như tiền lệ S1-03.

## 2026-11-28 — S2-01: mở contract (James)

- `harness/contracts/S2-01.md`: ghi 9 chốt của
  Opus (comment `7238524214`, SA-WP-1..SA-WP-9,
  chốt theo khuyến nghị ở cổng `7238401523`) —
  ModeSelectScreen sau khi chạm chủ đề (nút Words
  disable khi không có `text.en_word`), field
  `text.en_word` + `text.en_alt` vào
  schema/model/loader, tự kiểm tra khi hàng đáp
  án đầy (notice `Not quite — try rearranging`,
  không highlight từng token, không nút reset),
  chip hiện `WordToken.text` nguyên văn, một cột
  cuộn dọc (header thumb gọn → "Your sentence" →
  dòng trạng thái → "Word bank"), Stopwatch từ
  initState + CompletionScreen dùng lại +
  markSolved mode `word`, test WID-WP/INT-WP/
  UNIT-AW + golden `word_play.png`, Semantics
  chi tiết để S2-04.
- Khối pre-check `S2-01` trong
  `tool/check_e_step.sh` + `precheck_s2`/nhánh
  `S2` trong `tool/evaluate.sh`. Ở giai đoạn
  contract, pre-check S2-01 fail đúng lý do đầu
  tiên (màn word chưa tồn tại) — test viết ở
  nhánh test xếp chồng tiếp theo.
- Phụ lục contract ghi hai cập nhật cơ học ép
  buộc bởi SA-WP-1 (INT-CS + Maestro thêm một
  chạm "Jigsaw", làm ở nhánh test, khóa hash
  lại) và cách hiểu SA-WP-8 về file INT-CS.

## 2026-11-28 — S1-06: test đã khóa, sửa tràn chữ đã xong (James)

- PR `test/S1-06`: `integration_test/perf_test.dart`
  (PERF-01 `98afac35…`, PERF-02),
  `test_driver/perf_driver.dart` (`bfdb6a3a…`),
  `test/features/text_scale/text_scale_test.dart`
  (WID-FS-01..03, `7ece90bc…`) — tất cả khóa vào
  `harness/tests.lock`; `pubspec.yaml`/`pubspec.lock`
  khai báo trực tiếp `flutter_driver` (sdk) vào
  dev_dependencies (contract §3).
- Nhánh `feat/S1-06-perf-text-scale`: một sửa UI
  duy nhất, ép buộc bởi WID-FS-01 — thẻ chủ đề
  tràn đáy 16 px ở TextScaler 2.0 khi có dòng
  `<n> solved` (chiều cao cố định 72). Sửa:
  `ConstrainedBox(minHeight: 72)` + padding dọc 8
  + Stack căn giữa (contract S1-06 §11). WID-FS-02/03
  pass ngay trên code cũ — màn chơi và màn kết
  thúc không sửa gì. Golden `theme_select.png`
  PASS với PNG hiện có (hash giữ nguyên
  `4f435443…`, không sinh lại): ở tỉ lệ 1.0 thẻ
  vẫn cao 72 và chữ giữ nguyên vị trí.
- Kiểm chứng tại máy: `evaluate.sh S1` PASS mọi
  cổng trừ integration — pre-check S1-01..06 OK,
  content validator PASS, purity PASS, tests
  lock PASS, analyze PASS, **199/199 test** (196
  cũ + WID-FS-01..03), engine coverage **92,4%**.
  Cổng integration fail tại máy chỉ vì "No
  devices are connected" (Đ11 — cổng CI
  `android-it`); perf test thuộc cổng đó, tại máy
  đã kiểm analyze sạch + pre-check khai báo đủ
  PERF-01/02. Diff `test/` + `integration_test/` +
  `test_driver/` + tests.lock giữa nhánh test và
  feat: rỗng.
- **Perf (SA-S6-1)**: cổng emulator = indicative
  — chờ step CI của SA-S6-3 (diff trong contract
  §5) được áp qua web UI lên nhánh feat rồi CI
  chạy; số đầu tiên (gồm `touch_to_image_ms`,
  SA-S6-4 — chỉ ghi, không cổng) sẽ bổ sung vào
  progress sau. **Cổng máy thật: vẫn CHỜ máy của
  Paul** (mục mở contract bên dưới) — S1-06
  không đóng cổng này.
- **Đóng Phase S1 (SA-S6-7)**: chấm UX ≥ 8/10
  KHÔNG nằm trong chồng này. Sau khi chồng merge
  và các cổng tất định của S1 xanh, James đăng
  tổng kết đóng S1 kèm bằng chứng (golden + số
  perf indicative + kết quả WID-FS) để
  Claude/Opus chấm trên issue #2.

## 2026-11-28 — S1-06: mở contract (James)

- `harness/contracts/S1-06.md`: ghi 8 chốt của
  Opus (comment `7236919665`, SA-S6-1..SA-S6-8,
  chốt theo khuyến nghị ở cổng `7236776816`) —
  cổng emulator perf ghi nhãn **indicative**,
  cổng máy thật p90 < 16 ms giữ trạng thái **CHỜ
  (máy của Paul)** trong progress (xem mục dưới);
  kịch bản perf 3×3 trên puzzle thật `a1p1`
  (traceAction bao dãy kéo–đặt 9 mảnh + cuộn
  khay, helper IT-J; 6×6 để S2-03); mẫu driver
  duy nhất `traceAction(reportKey: 'timeline')`
  + `integrationDriver` xuất
  `build/*timeline_summary.json`; chỉ số phụ
  chạm → ảnh chỉ ghi, không cổng; test cỡ chữ
  WID-FS-01..03 cho cả 3 màn ở 320×568 dp +
  TextScaler 2.0; prefix PERF + pre-check S1-06;
  chấm UX đóng S1 không nằm trong chồng này
  (SA-S6-7, việc sau merge).
- Diff `ci.yml` của SA-S6-3 (step `flutter drive
  --profile` riêng sau bước integration test,
  `continue-on-error`, artifact timeline) ghi
  nguyên văn trong contract §5 — connector không
  đẩy được workflows nên phòng áp qua GitHub web
  UI lên nhánh feat sau khi đăng chồng (tiền lệ
  fix KVM của S1-04).
- Cùng PR: khối pre-check `S1-06` trong
  `tool/check_e_step.sh` + thêm vào `precheck_s1`
  của `tool/evaluate.sh`.
- Kiểm chứng tại máy: pre-check S1-06 fail đúng
  lý do đầu tiên (`integration_test/perf_test.dart`
  chưa có); S1-01..05 vẫn OK.
- **Cổng perf máy thật (SA-S6-1): CHỜ** — chờ
  Paul cung cấp máy Android cấu hình thấp chuẩn
  (model sẽ ghi vào `harness/thresholds.yaml`).
  S1-06 không tự đóng cổng này; số emulator là
  indicative, không thay thế.

## 2026-11-28 — S1-05: test đã khóa, completion đã code (James)

- PR `test/S1-05`: `completion_screen_test.dart`
  (WID-CP-01..06, `b8dc4c37…`),
  `completion_flow_test.dart` (INT-CS-01..03,
  `4614c7cd…`), WID-JP-10 cập nhật chữ ký
  `onCompleted(Duration)` theo SA-S5-4
  (`e55d6229…`), WID-TS-03 cập nhật nhãn SA-S5-6 +
  WID-TS-01b (`73c9b1c4…`),
  `.maestro/persistence_restart.yaml` (`7867448e…`)
  — tất cả khóa vào `harness/tests.lock`. Ba cập
  nhật ép buộc (contract S1-05 §12, khóa lại hash):
  hai integration test của S1-04 sửa cơ học theo
  chữ ký mới (`b6ae974a…`, `ad307c17…`) và
  UNIT-AL-12 cập nhật sang trạng thái content thật
  (`1339896e…`).
- Nhánh `feat/S1-05-completion`:
  `lib/features/completion/completion_screen.dart`
  (Semantics `Completed`, Time/Best `m:ss`, Play
  again qua callback của shell, Back to themes
  popUntil); Stopwatch + chữ ký `onCompleted` trong
  màn chơi; `lib/app.dart` thành StatefulWidget giữ
  MỘT `ProgressDao` dùng chung (SA-S5-5), seed
  `GAME_SEED` (SA-S5-2), handler hoàn thành:
  markSolved → pushReplacement CompletionScreen kể
  cả khi ghi lỗi, khóa asset `content/` + playPath;
  thẻ chủ đề hiện `<n> solved` + nhãn mới (SA-S5-6);
  `content/manifest.json` với puzzle thật `a1p1`
  ("Weaning the Calves", Rosa Bonheur 1879, The Met
  object 435703, CC0) + pubspec `- content/` và
  dòng pack riêng (thư mục asset không đệ quy — đã
  kiểm chứng bằng `flutter build bundle`); hai fix
  pipeline tồn đọng của S1-01 (validator nhận
  manifest dạng danh sách + pattern image_id nới
  ba dạng đã chốt) — validator PASS trên manifest
  thật, 25/25 test pipeline OK.
- Golden `theme_select.png`: kịch bản WID-TS-10
  mọi solvedCount = 0 nên render không đổi — test
  golden PASS với PNG hiện có, hash giữ nguyên
  `4f435443…`, không cần upload đợt này.
- Kiểm chứng tại máy: `evaluate.sh S1` PASS mọi
  cổng trừ integration — pre-check S1-01..05 OK,
  content validator PASS, purity PASS, tests lock
  PASS, analyze PASS, **196/196 test** (186 cũ +
  WID-CP-01..06 + INT-CS-01..03 + WID-TS-01b),
  engine coverage **92,4%**. Cổng integration fail
  tại máy chỉ vì "No devices are connected" (Đ11 —
  cổng CI `android-it`). Diff `test/` +
  `integration_test/` + `.maestro/` + tests.lock
  giữa nhánh test và feat: rỗng.
- **Maestro (§0.5 + SA-S5-7)**: flow
  `persistence_restart.yaml` đã viết xong (seed 42,
  thứ tự khay [3, 4, 8, 0, 2, 1, 5, 6, 7], hình học
  Đ7 1080×2340, long-press = swipe tại chỗ 600ms
  rồi drag) và bàn giao — **chưa chạy kiểm chứng
  tại máy James** (VM không có emulator/APK build);
  lần chạy thật đầu tiên là việc local/schedule của
  Paul/Claude, CI Maestro là việc hạ tầng riêng.
- **Binary chờ upload web UI** (connector không đẩy
  được): `content/packs/animals/1/a1p1/play.webp`
  (sha256 `3348d0a0…`) và `thumb.webp` (`72e97b36…`)
  lên nhánh `feat/S1-05-completion` — bản copy +
  nguồn CC0 ở `~/workspace/puzze-game/content-upload/`
  (SOURCE.md). Chỉ nhánh feat cần; CI job content
  chỉ cần manifest.json (text, đã đẩy qua connector).

## 2026-11-28 — S1-05: mở contract (James)

- `harness/contracts/S1-05.md`: ghi 8 chốt của
  Opus (comment `7235735330`, SA-S5-1..SA-S5-8,
  chốt theo khuyến nghị ở cổng `7235640949`) —
  content thật tối thiểu `a1p1` (The Met 435703,
  "Weaning the Calves", Rosa Bonheur 1879, CC0) +
  pubspec `- content/`; seed `GAME_SEED` cho
  Maestro; `CompletionScreen` push sau
  `markSolved`; `onCompleted(Duration)` +
  Stopwatch + cập nhật WID-JP-10; một `ProgressDao`
  dùng chung trong app shell; nhãn `<n> solved` +
  WID-TS-01b; Maestro chỉ bàn giao flow; test
  WID-CP-01..06 + INT-CS-01..03. Ba điều chỉnh chữ
  ghi rõ trong contract: `asset.title` thay
  `asset.name` trong phác SA-S5-5, khóa asset
  `'content/' + playPath` (S1-01 §4), nhãn thẻ giữ
  hậu tố `, locked` của SA-UI-7 sau phần solved.
- Cùng PR: khối pre-check `S1-05` trong
  `tool/check_e_step.sh` + thêm vào `precheck_s1`
  của `tool/evaluate.sh`.
- Kiểm chứng tại máy: pre-check S1-05 fail đúng lý
  do đầu tiên (`test/features/completion/` chưa
  có); S1-01..04 vẫn OK.

## 2026-11-28 — S1-04: test đã khóa, màn chơi đã code (James)

- PR `test/S1-04`: `jigsaw_play_test.dart`
  (WID-JP-01..12, hash `4928558f…`),
  `integration_test/jigsaw_snap_test.dart`
  (IT-J-01..04, `33bf0cd4…`) +
  `completion_event_test.dart` (IT-J-05..06,
  `59601599…`), `board_test.dart` thêm ENG-J-54
  (`d5c216aa…`) — tất cả khóa vào
  `harness/tests.lock`. Ảnh test sinh tất định bằng
  PictureRecorder + MemoryImage, không PNG fixture.
- Nhánh `feat/S1-04-jigsaw-play`:
  `lib/features/jigsaw_play/` (một `Listener` toàn
  bảng + máy trạng thái kéo: long-press từ khay,
  kéo trực tiếp trong bảng, pointer thứ hai bị bỏ
  qua; `JigsawBoardPainter` vẽ từ MỘT `ui.Image`
  bằng drawImageRect; Preview overlay 0.7 bằng
  Listener thô — GestureDetector.onTapDown chỉ bắn
  sau khi arena phân xử nên không dùng; Hint viền
  vàng 1,2 giây bằng Timer; `onCompleted` đúng một
  lần qua `PlaceResult.justCompleted` rồi khóa
  kéo), `lib/app.dart` (MaterialApp + ThemeSelect
  nối dây: asset (theme, level 1) đầu tiên →
  JigsawPlayScreen với ResizeImage, không có →
  JigsawEmptyScreen; tolerance đọc từ
  config/game_config.json với `cache: false` —
  future cache của rootBundle treo khi sang test
  khác, đã kiểm chứng) + `lib/main.dart` chỉ còn
  runApp, trần gridSize 64 trong `Board.square`,
  pubspec khai báo asset config.
- **Khay cuộn ngang** (làm rõ §8 của contract,
  commit bổ sung trên PR contract): 9 ô × cạnh ô
  ≈ 1080dp > màn hình nên khay là dải cuộn ngang
  đúng §6; kéo ngang trong khay trước long-press
  thì thành cuộn. Test cuộn ô đích vào giữa khay
  trước mỗi lần kéo.
- Kiểm chứng tại máy: `evaluate.sh S1` PASS mọi
  cổng trừ integration — pre-check S1-01..04 OK,
  purity PASS, tests lock PASS, analyze PASS,
  **186/186 test** (173 cũ + WID-JP-01..12 +
  ENG-J-54), engine coverage **92,4%**. Cổng
  integration fail tại máy chỉ vì môi trường
  ("No supported devices connected" — VM không có
  emulator, project không có platform desktop);
  theo Đ11 integration là cổng CI `android-it`,
  kết quả chờ CI của chồng. Diff `test/` +
  `integration_test/` + tests.lock giữa nhánh test
  và feat: rỗng.

## 2026-11-28 — S1-04: mở contract (James)

- `harness/contracts/S1-04.md`: ghi 11 chốt của
  Opus (comment `7233002927`, chốt 11/11 theo
  khuyến nghị ở cổng `7232943144`) — ảnh tiêm qua
  constructor + fixture sinh bằng PictureRecorder,
  Preview overlay 0.7 + Hint viền vàng 1,2 giây,
  `onCompleted` đúng một lần rồi khóa kéo (không
  DB/màn kết thúc — S1-05), app shell `lib/app.dart`
  + `main.dart` rút gọn, constructor chốt nguyên,
  ba phản ứng theo PlaceResult, công thức hình học
  (boardTop 56, trayHeight 112), long-press từ khay,
  trần gridSize 64 + ENG-J-54, Test ID WID-JP/IT-J
  và integration là cổng CI android-it (không phải
  cổng local).
- Hai điểm suy ra ghi rõ trong contract chờ Opus
  xác nhận: overlay Preview dùng `Image` với
  provider đã tiêm (constructor không giữ bytes nên
  không dùng `Image.memory` như câu chữ Đ2) và
  `AssetLoader` chưa có `firstAsset` nên `app.dart`
  tự chọn bản ghi (theme, level 1) đầu tiên từ
  `load()`; ô khay giữ vị trí theo toàn bộ hoán vị
  TrayOrder (luật E3).
- Cùng PR: khối pre-check `S1-04` trong
  `tool/check_e_step.sh` (ba họ ID WID-JP / IT-J /
  ENG-J) + `tool/evaluate.sh` chạy thêm khối này
  trong `precheck_s1`.
- Kiểm chứng tại máy: pre-check S1-04 fail đúng lý
  do đầu tiên ở giai đoạn contract
  (`lib/features/jigsaw_play/` chưa có); S1-01 +
  S1-02 + S1-03 vẫn OK.

## 2026-11-28 — S1-03: test đã khóa, ThemeSelect đã code (James)

- PR `test/S1-03`: `theme_select_test.dart` +
  `theme_view_model_test.dart` (WID-TS-01..15), khóa
  hash vào `harness/tests.lock` (test `b4d99a71…`,
  unit `0062190e…`, golden PNG `4f435443…` — PNG
  sinh tại máy local bằng `--update-goldens`, chờ
  Paul/Claude bổ sung vào nhánh test qua web UI vì
  connector không đẩy được binary, SA-UI-5).
- Nhánh `feat/S1-03-theme-select`:
  `lib/features/theme_select/theme_progress.dart`
  (catalog cố định SA-UI-2, `ThemeViewModel`,
  `ThemeProgressProvider`, `computeThemeViewModel`
  — solvedCount là hợp hai mode theo luật E5,
  totalOwned = puzzleCount tới S3,
  `AssetThemeProgressProvider`) +
  `theme_select_screen.dart` (5 thẻ, badge khóa
  overlay, Semantics theo SA-UI-7, callback
  `onThemeSelected`, không đụng main.dart). Thẻ dùng
  một node Semantics duy nhất mang cả nhãn + hành
  động chạm (GestureDetector loại khỏi semantics) —
  InkWell tự tạo node chạm không nhãn khiến
  labeledTapTargetGuideline fail, đã kiểm chứng.
- Kiểm chứng tại máy: `evaluate.sh S1` XANH TOÀN
  BỘ — pre-check S1-01/S1-02/S1-03 OK, purity PASS,
  tests lock PASS, analyze PASS, **173/173 test**
  (158 cũ + WID-TS-01..15, gồm golden pass trên
  Linux), engine coverage 92,4%.
- Ghi chú chồng: PR contract #35 có thêm 1 commit
  fix (doc-comment chứa dấu `<>` làm analyze fail
  `unintended_html_in_doc_comment` trong
  `test/flutter_test_config.dart` + refresh hash
  trong tests.lock) — sửa trên PR contract còn
  draft, theo tiền lệ S1-02.

## 2026-11-28 — S1-03: mở contract (James)

- `harness/contracts/S1-03.md`: ghi nguyên 7 chốt
  SA-UI-1..7 của Opus (comment `7231445982`) — 5 thẻ
  chủ đề, khóa = cổng cấp tiếp theo qua gate.dart,
  catalog cố định theo schema enum, provider tiêm
  interface + `computeThemeViewModel`, không đụng
  main.dart, golden phương án (a) với font Roboto từ
  SDK, Test ID `WID-TS-01..15`.
- Cùng PR: khối pre-check `S1-03` trong
  `tool/check_e_step.sh` + `tool/evaluate.sh` chạy
  thêm khối này; `test/flutter_test_config.dart` nạp
  Roboto từ Flutter SDK cho golden (SA-UI-5); thư
  mục `test/goldens/` với file giữ chỗ `.gitkeep`
  (PNG sinh ở bước test, lên nhánh test qua web UI
  vì connector không đẩy được binary). Hai file hỗ
  trợ test tạo ở bước này đã khóa hash vào
  `harness/tests.lock`.
- Kiểm chứng tại máy: pre-check S1-03 fail đúng lý
  do đầu tiên ở giai đoạn contract
  (`lib/features/theme_select/` chưa có); S1-01 +
  S1-02 vẫn OK.

## 2026-11-28 — S1-02: PR #31 đã merge — chồng đã rebase lên main mới, feat đã push + mở PR (James)

- PR `test/S1-02`: `app_database_test.dart`
  (UNIT-DB-01..16), khóa hash vào `harness/tests.lock`
  (hash cuối `7390897e…` sau khi gõ
  `Map<String, dynamic>` ở UNIT-DB-16 cho
  strict_raw_types).
- Nhánh `feat/S1-02-drift-dao`: `lib/data/app_database.dart` (bảng Progress
  PK (image_id, mode) + Settings key–value,
  schemaVersion 1, `AppDatabase.production()` qua
  drift_flutter) + `lib/data/progress_dao.dart`
  (ProgressModes + ProgressDao: markSolved upsert,
  isSolved, solvedIds, get/setSetting) + file `.g.dart`
  sinh bằng build_runner --force-jit +
  `drift_schemas/drift_schema_v1.json`. Gói nâng nền:
  `.fvmrc` 3.50.1, `drift_dev: ^2.35.3` trong pubspec,
  lock sinh lại trên SDK 3.50.1, analysis_options nhận
  bản exclude tool tự nâng cấp + dòng suppress
  `deprecated_member_use: ignore`.
- Điều chỉnh SA-DB-7 theo verdict CI của PR #31
  (comment 7229591289): BỎ mục đổi import
  `lib/main.dart` — material_ui không có trong
  pubspec nên import đó làm analyzer nổ; giữ
  material.dart + suppress deprecation trong
  analysis_options (Hướng B của phòng).
- PR #31 đã merge vào main (commit `8bb45251`,
  comment 7231057960, CI 4/4 xanh): ci.yml 3.50.1,
  suppress có sẵn trên main, Gradle 9.5.0 / AGP
  9.3.1 / Kotlin 2.4.20. Cả chồng S1-02 đã rebase
  lên main mới (xung đột duy nhất ở
  analysis_options.yaml — bản feat thắng vì là
  superset: giữ nguyên suppress của main + comment
  giải thích + exclude của tool; feat không đụng
  android/, lib/main.dart, .github/).
- Kiểm chứng tại máy SAU rebase:
  `bash tool/evaluate.sh S1` XANH TOÀN BỘ —
  pre-check S1-01 + S1-02 OK, purity PASS, tests
  lock PASS, analyze PASS, **158/158 test pass**
  (142 test cũ + UNIT-DB-01..16), engine coverage
  92,4% (365/395). `bash tool/evaluate.sh E6` cũng
  XANH TOÀN BỘ — không hồi quy cổng cũ. Hash
  app_database_test.dart sau rebase không đổi:
  `7390897e…`.
- Diff `test/` + `harness/tests.lock` giữa
  `test/S1-02` và nhánh feat sau rebase: rỗng.
- Còn treo: chờ Opus duyệt cả chồng S1-02 (gồm 2
  điểm suy ra trong contract: luật null best_time
  §5.1; solvedIds tăng dần + settings trong
  ProgressDao §5.2) → Claude merge.

## 2026-11-28 — S1-02: mở contract lưu tiến độ drift (James)

- S1-02 (lưu tiến độ bằng drift): James dừng ở cổng
  contract (comment 7228829524); Paul chốt Hướng B —
  nâng Flutter lên 3.50.1 thay vì hạ drift (comment
  7228865069); James kiểm chứng Hướng B đầu-cuối tại
  máy (comment 7229079307: drift_dev 2.35.3 resolve
  sạch trên SDK mới, 142/142 test pass, analyze chỉ đỏ
  1 dòng deprecation ở lib/main.dart). Opus chốt
  SA-DB-1..7 (comment 7229335986): PK (image_id, mode)
  + best_time nullable int giây; mode hằng chuỗi
  'jigsaw'/'word' trong file DAO; settings key–value;
  markSolved upsert giữ solved_at lần đầu + best_time
  = min; production mở qua drift_flutter
  (game_puzzle.sqlite), test qua NativeDatabase file;
  schemaVersion = 1 + dump schema tại S1-02 + Test ID
  UNIT-DB-01..; đổi import material.dart →
  material_ui trong feat PR.
- PR docs/s1-02-contract (PR này): contract S1-02 +
  mở rộng pre-check S1-02 trong tool/check_e_step.sh +
  khối S1 trong tool/evaluate.sh chạy thêm S1-02, và
  dòng progress này.
- Cổng cứng: 3 chỗ flutter-version trong
  .github/workflows/ci.yml phải sửa qua GitHub web UI
  (3.38.1 → 3.50.1) TRƯỚC khi push nhánh feat của
  chồng S1-02; contract + test PR mở bình thường ngay.
- Còn treo: chờ Opus duyệt contract → James viết test
  UNIT-DB-01..16 (PR test/S1-02) → code feat; hai điểm
  suy ra chờ Opus xác nhận khi soát (luật null của
  best_time §5.1, thứ tự solvedIds + settings nằm
  trong ProgressDao §5.2).

## 2026-11-28 — S1-01: test đã khóa, AssetLoader đã code (James)

- PR `test/S1-01`: `asset_loader_test.dart` (UNIT-AL-01..12)
  + fixture `test/fixtures/manifest_valid.json` (3 bản ghi
  giả), khóa hash vào `harness/tests.lock` (test
  `4f94d139…`, fixture `f90b8fe2…`).
- PR `feat/S1-01-asset-loader` (PR này):
  `lib/services/asset_loader.dart` — `PuzzleAsset` bất biến
  9 trường + `AssetLoader` (hàm đọc tiêm qua constructor,
  mặc định `rootBundle.loadString`), kiểm cấu trúc theo
  contract §5, `FormatException` ở bản ghi hỏng đầu tiên,
  đường play/thumb suy ra theo quy ước cây §1.
- Kiểm chứng tại máy: `bash tool/evaluate.sh S1` XANH TOÀN
  BỘ — pre-check S1-01 OK, purity PASS, tests lock PASS,
  analyze PASS, **142/142 test pass** (130 test cũ +
  UNIT-AL-01..12), engine coverage 92,4% (365/395).
  `bash tool/evaluate.sh E6` cũng XANH TOÀN BỘ — cổng mở
  rộng không làm hồi quy các nhánh E.
- Diff `test/` + `harness/tests.lock` giữa `test/S1-01` và
  nhánh feat: rỗng (local + remote).
- Còn treo: chờ Opus duyệt cả chồng S1-01 → Claude merge;
  hai việc pipeline ở contract §8 (validator nới nhận danh
  sách, sửa mẫu image_id trong schema) làm bằng PR riêng.

## 2026-11-28 — S1-01: mở contract nạp nội dung (James)

- S1-01 (AssetLoader): James dừng ở cổng contract, Opus chốt
  6/6 điểm SA-1..SA-6 theo khuyến nghị của James (comment
  7227884824) — một file `content/manifest.json` chứa danh
  sách bản ghi, image_id `<theme>_<level>_<nn>`, loader chỉ
  kiểm cấu trúc trong Dart + `FormatException` ở bản ghi
  hỏng đầu tiên, class `AssetLoader` với hàm đọc tiêm qua
  constructor (mặc định `rootBundle.loadString`) trả
  `List<PuzzleAsset>`, chưa đưa `en_alt` (điểm hẹn chuyển
  sang contract S2-01), Test ID `UNIT-AL-01..12`.
- PR docs/s1-01-contract (PR này): contract S1-01 + mở rộng
  pre-check S1-01 trong `tool/check_e_step.sh` + nhánh `S1`
  trong `tool/evaluate.sh` (SA-6) + việc phụ Opus giao: nhãn
  Android `game_puzzle` → `Game Puzzle` trong
  AndroidManifest.
- Chưa có hình duyệt nào (`content/` chưa tồn tại) nên
  S1-01 dùng manifest giả trong `test/fixtures/` theo đúng
  chữ MUSE_STEPS. Hai việc pipeline (validator nới nhận
  danh sách; sửa mẫu image_id trong schema) ghi trong
  contract §8 — việc riêng, không chặn S1-01.
- Còn treo: chờ Opus duyệt contract → viết test UNIT-AL
  khóa hash → code `lib/services/asset_loader.dart`.

## 2026-11-28 — E6: test đã khóa, engine random picker đã code (James)

- PR `test/E6`: `random_picker_test.dart` (ENG-R-01..15), khóa
  hash vào tests.lock (404b728e… — đã gồm dart format trước khi
  khóa). PR `feat/E6-random` xếp chồng:
  `lib/engine/content_mode/random_picker.dart` — hàm thuần
  top-level `pick(pool, recentlySolved, k, rng)`, K_eff =
  min(K, pool.length − 1), cửa sổ đếm trên các phần tử gần nhất
  thuộc pool (ngoài pool / trùng không chiếm suất), một lần
  `nextInt` trên eligible giữ thứ tự pool, pool rỗng → null,
  k < 0 / pool trùng → ArgumentError. Chỉ import dart:math.
- Kiểm chứng tại máy: `bash tool/evaluate.sh E6` XANH TOÀN BỘ —
  pre-checks, purity, tests lock, analyze PASS; 130/130 test
  (ENG-J-01..53 + ENG-W-01..35 + ENG-P-01..27 + ENG-R-01..15);
  engine coverage 92,4%.
- Theo cách merge của E1–E5: không merge PR #24/#25 riêng; cả
  chồng #24 + #25 + feat/E6-random squash một lần vào main khi
  Opus OK.

## 2026-11-28 — E5 đã merge; mở contract E6 (James)

- PR #23 (feat/E5-progress) đã squash merge vào main (commit
  f746bbe), CI 4/4 xanh, Opus OK toàn chồng #21/#22/#23; PR
  #21/#22 đã đóng "bao hàm trong #23". Engine cổng 75%
  (ENG-P-01..27) chính thức ở trên main — 115/115 test, engine
  coverage 92,0%.
- E6 (Random): James dừng ở cổng contract, Opus chốt 7/7 điểm
  theo khuyến nghị của James (comment 7226957118) — hàm thuần
  top-level `pick(pool, recentlySolved, k, rng)`, pool là
  `List<String>` image_id, K = 10 chính thức với
  K_eff = min(K, pool.length − 1), pool rỗng → null, một lần
  `nextInt` trên eligible giữ thứ tự pool, chỉ
  `random_picker.dart` (không curated.dart), test ENG-R-01..15.
- PR docs/e6-contract (PR này): contract E6 + mapping `E6)`
  subdir="content_mode" trong tool/check_e_step.sh + việc phụ
  Claude giao ở comment merge E5: sửa cây §1 trong
  harness/MUSE_STEPS.md (progression/unlock_rule.dart →
  progress/gate.dart).

## 2026-11-27 — E5: test đã khóa, engine cổng 75% đã code (James)

- PR `test/E5`: `gate_test.dart` (ENG-P-01..27), khóa hash vào
  tests.lock (42187255… — đã gồm dart format trước khi khóa).
  PR `feat/E5-progress` xếp chồng: `lib/engine/progress/gate.dart`
  — hai hàm top-level thuần `isUnlocked` / `requiredSolved`,
  ngữ nghĩa normative `requiredSolved(n, t) = floor(t × n) + 1`,
  validation đúng mẫu Opus (threshold thuộc (0, 1] và hữu hạn;
  totalOwned = 0 → khóa / required 1; đầu vào âm, solved > total
  → ArgumentError). Không import, không trạng thái.
- Kiểm chứng tại máy: `bash tool/evaluate.sh E5` XANH TOÀN BỘ —
  pre-checks, purity, tests lock, analyze PASS; 115/115 test
  (ENG-J-01..53 + ENG-W-01..35 + ENG-P-01..27); engine coverage
  92,0%.
- Theo cách merge của E1–E4: không merge PR #21/#22 riêng; cả
  chồng #21 + #22 + feat/E5-progress squash một lần vào main khi
  Opus OK. Điểm lệch đường dẫn (progress/gate.dart thay vì
  progression/unlock_rule.dart ở cây §1) chờ Opus xác nhận khi
  soát.

## 2026-11-27 — E4 đã merge; mở contract E5 (James)

- PR #20 (feat/E4-word) đã squash merge vào main (commit
  ab1e933), CI 4/4 xanh, Opus OK toàn chồng #18/#19/#20; PR
  #18/#19 đã đóng "bao hàm trong #20". Engine ghép chữ
  (ENG-W-01..35) chính thức ở trên main.
- James dừng một nhịp ở cổng contract E5 (comment 7217927650):
  luật cổng 75% đã chốt hết, còn năm điểm kiến trúc chưa chốt.
  Opus đã chốt cả năm, theo James cả năm (comment 7218341139):
  (1) hai hàm top-level thuần `isUnlocked` / `requiredSolved`
  trong `lib/engine/progress/gate.dart`; (2) ngữ nghĩa normative
  `requiredSolved(n, t) = floor(t × n) + 1`, `isUnlocked` định
  nghĩa qua nó, test chỉ ghim threshold nhị phân chính xác;
  (3) ca biên: totalOwned = 0 → khóa (false) / required = 1,
  đầu vào âm, solved > total, threshold ngoài (0, 1] hoặc
  NaN/∞ → ArgumentError; (4) Test ID ENG-P-01..; (5) engine chỉ
  nhận ba con số đã tổng hợp, lọc mode/owned/free-tier là việc
  tầng gọi.
- Điểm lệch đường dẫn ghi rõ trong contract E5: cây MUSE_STEPS
  §1 ghi `lib/engine/progression/unlock_rule.dart`, Opus chốt
  `lib/engine/progress/gate.dart` — theo Opus, chờ Opus xác
  nhận khi soát (James không tự sửa MUSE_STEPS).
- Mở PR `docs/e5-contract`: contract E5 (test ENG-P-01..27) kèm
  mapping `E5)` trong `tool/check_e_step.sh`.

## 2026-11-27 — E4: test đã khóa, engine ghép chữ đã code (James)

- PR `test/E4`: `sentence_test.dart` (ENG-W-01..11 + ENG-W-29..35)
  và `validator_test.dart` (ENG-W-12..28), khóa hash vào tests.lock
  (5d2ef2d5… / 6a837212… — đã gồm dart format trước khi khóa). Giá
  trị ghim shuffle/scramble (ENG-W-09/10/26) là đầu ra Fisher–Yates
  theo contract chạy với Random(seed) của Dart VM. PR
  `feat/E4-word` xếp chồng: `lib/engine/word/sentence.dart`
  (WordToken/Sentence token = từ, mảnh chỉ-dấu-câu gộp trước/sau,
  WordBoard bất biến + lệnh PickToken/ReturnToken, lỗi chia
  ArgumentError/StateError như PlacePiece) và
  `lib/engine/word/validator.dart` (AnswerValidator so theo khóa
  chuẩn hóa, kiểm multiset khi tạo, scramble không trùng đáp án,
  canScramble theo đếm dãy khóa phân biệt).
- Kiểm chứng tại máy: `bash tool/evaluate.sh E4` XANH TOÀN BỘ —
  pre-checks, purity, tests lock, analyze PASS; 88/88 test
  (ENG-J-01..53 + ENG-W-01..35); engine coverage 91,6%.
- Theo cách merge của E1–E3: không merge PR #18/#19 riêng; cả
  chồng #18 + #19 + feat/E4-word squash một lần vào main khi Opus
  OK.

## 2026-11-27 — E3 đã merge; mở contract E4 (James)

- PR #17 (feat/E3-place-piece) đã squash merge vào main (commit
  aca0e21), CI 4/4 xanh, Opus APPROVED toàn chồng #15/#16/#17 và
  chấp nhận hai điểm lệch đã ghi trong contract E3 §6; PR #15/#16
  đã đóng "bao hàm trong #17". Engine PlacePiece + TrayOrder
  (ENG-J-30..53) chính thức ở trên main.
- James dừng một nhịp ở cổng contract E4 (comment 7217272660):
  MUSE_STEPS §E4 chỉ có hai dòng, năm quyết định kiến trúc chưa
  chốt. Opus đã chốt cả năm (comment 7217451924): (1) token = TỪ,
  dấu câu dính, mảnh chỉ-dấu-câu gộp vào token trước/sau, giữ
  Sentence.fromTokens cho cụm; (2) đáp án do caller cấp dạng
  List<String>, câu gốc là đáp án số 0, schema en_alt để S1;
  (3) so sánh theo khóa chuẩn hóa (bỏ dấu hai đầu + toLowerCase,
  giữ dấu giữa từ), validator kiểm multiset ngay khi tạo;
  (4) scramble Fisher–Yates bắt buộc không trùng đáp án, tối đa
  maxAttempts trên cùng Random, canScramble == false thì trả lần
  xáo cuối; (5) Test ID ENG-W-01.. — James đã kiểm regex hai cổng
  trước khi viết: check_e_step trích ID bằng mẫu tổng quát,
  verify_tests_lock không có regex ID, nên không cần mở regex.
- Mở PR `docs/e4-contract`: contract E4 (test ENG-W-01..35) kèm
  mapping `E4)` trong `tool/check_e_step.sh`.

## 2026-11-27 — E3: test đã khóa, engine PlacePiece + TrayOrder đã code (James)

- PR `test/E3`: `place_piece_test.dart` (ENG-J-30..43 + ENG-J-53)
  và `tray_order_test.dart` (ENG-J-44..52), khóa hash vào tests.lock
  (d7ba3df3… / c7d2f4f4… — đã gồm dart format trước khi khóa). PR `feat/E3-place-piece` xếp chồng:
  `lib/engine/jigsaw/commands.dart` (PlacePiece/PlaceResult đồng bộ,
  ô bận → rejectedOccupied không đổi bàn, moved kiểm ô đích trước)
  và `lib/engine/jigsaw/tray_order.dart` (hoán vị cố định, fromList
  kiểm hoán vị, visible lọc qua hàm isPlaced của tầng trên).
- Theo cách merge của E1/E2: không merge PR #15/#16 riêng; cả chồng
  #15 + #16 + feat/E3-place-piece squash một lần vào main khi
  evaluate E3 xanh và Opus OK.

## 2026-11-27 — E2 đã merge; mở contract E3 (James)

- PR #14 (feat/E2-snap) đã squash merge vào main (commit a7b1ec),
  CI 4/4 xanh, Opus OK toàn chồng #12/#13/#14; PR #12/#13 đã đóng
  "bao hàm trong #14". Engine snapTarget (ENG-J-18..29) chính thức
  ở trên main.
- James dừng một nhịp ở cổng contract E3 (comment 7216515521):
  MUSE_STEPS §E3 chỉ có hai dòng, ba quyết định kiến trúc chưa chốt.
  Opus đã chốt cả ba (comment 7216649316): (1) ô bận → từ chối
  `rejectedOccupied` kèm occupantId, luật phụ moved/noop; (2)
  PlacePiece là class lệnh bất biến trong commands.dart, đồng bộ,
  justCompleted tính trong apply, fromMap không phát sự kiện;
  (3) TrayOrder giữ hoán vị cố định của mọi id, lưu ghi hoán vị
  không ghi seed, số Semantics = indexOf + 1.
- Mở PR `docs/e3-contract`: contract E3 (test ENG-J-30..53, ghi kèm
  ID Opus E3-P/C/T — dãy ENG-J giữ nguyên vì cổng check_e_step trích
  ID theo mẫu ENG-J), kèm mapping `E3)` trong `tool/check_e_step.sh`.
  Hai điểm lệch có ghi rõ trong contract §6 chờ Opus xác nhận:
  E3-C06 "bàn 1×1" không dựng được vì E1 chốt gridSize ≥ 2, nên
  ENG-J-42 kiểm ca biên tương đương 2×2; và E3-C03 "moved hoàn
  thành bàn" bất khả về mặt toán học theo luật mỗi ô một mảnh của
  E1, nên ENG-J-39 kiểm biên gần nhất tới được.

## 2026-11-27 — E2: test đã khóa, engine snap đã code (James)

- Contract E2 (PR #12) được Opus OK có điều kiện; James đã sửa cả ba
  mục trong PR #12 (dung sai phải hữu hạn + ENG-J-24 thêm NaN/±∞;
  điểm thả là tâm mảnh + luồng E3 và snap vẫn trả ô bận trong
  ENG-J-27; hòa ở dung sai ≥ 0.5 và dòng cấm import flutter/dart:ui).
- PR `test/E2`: `snap_test.dart` ENG-J-18..29, khóa hash vào
  tests.lock (eb9d5b5f…). PR `feat/E2-snap` xếp chồng: thêm
  `Board.snapTarget` (Euclid tới tâm gần nhất, biên bao gồm, hòa chọn
  row/col nhỏ hơn, thuần túy không đổi trạng thái).
- Theo cách merge Opus khuyến nghị: không merge PR #12 riêng (CI sẽ
  đỏ vì contract chưa có test); cả chồng #12 + test/E2 + feat/E2-snap
  squash một lần vào main khi evaluate E2 xanh.

## 2026-11-27 — E1 đã merge; mở contract E2 (James)

- PR #11 (feat/E1-board) đã squash merge vào main (commit f0850ae),
  CI 4/4 xanh, Opus OK. **PR #10 (test/E1) đã đóng — nội dung đã bao
  hàm trong PR #11** (theo yêu cầu ghi chép của Claude sau merge).
  Engine Board/piece (ENG-J-01..17) chính thức ở trên main.
- Mở PR `docs/e2-contract`: contract E2 (hút mảnh + dung sai, test
  ENG-J-18..29), kèm mapping `E2)` trong `tool/check_e_step.sh` và
  ghi chú `placed: null` trong quyết định 10 của contract E1.
- Các mục không chặn còn gom lại cho bước sau: trần trên cho
  `gridSize` (làm khi viết contract S1), các ca purity còn lọt đã ghi
  ở PR #9.

## 2026-11-27 — Phase E1: engine Board đã code (James, nhánh feat/E1-board)

- PR #9 đã squash merge vào main (commit 7a149ae) sau khi Opus OK và
  CI 4/4 xanh. Chồng PR #10/#11 đã đồng bộ lên main mới 7a149ae: phía
  James rebase thật tại máy; hai nhánh remote được cập nhật bằng một
  commit đồng bộ cây (connector GitHub không force-push được) — cây
  của hai nhánh khớp bản rebase, đã đối chiếu từng file. (Đính chính
  câu cũ "PR #10 đã rebase lên main mới": bản rebase lúc đó mới có ở
  máy James, chưa lên remote — Opus bắt lỗi này khi soát PR #11.)
- `lib/engine/jigsaw/board.dart`: Board/piece thuần Dart theo contract
  E1 — gồm cả `toMap()`/`fromMap()` (quyết định 10) và hai test mới
  ENG-J-16 (bất biến, seed cố định) và ENG-J-17 (vòng đi-về) được thêm
  theo rà kiến trúc của Claude; tests.lock khóa lại (hash 60c7de3a… —
  ENG-J-17 được bổ sung theo Opus: ghim dạng xuất của toMap(), vòng
  đi-về qua JSON thật, các ca sai kiểu dữ liệu và khóa không chuẩn).
- **Ghi chú cho E2 (theo Opus):** khi mở contract E2 phải thêm mapping
  `E2)` vào `tool/check_e_step.sh` trong cùng PR, nếu không CI đỏ.
- Các lọt purity nhỏ còn lại (Random tách dòng với ngoặc, `DateTime . now`)
  để PR sau theo Opus.

## 2026-11-27 — PR #8 vòng sửa 2 theo Opus review (James)

Opus: OK có điều kiện, chưa merge (C1/C3/C4/T4 đạt; C2/T1/T2/T3 đạt một
phần). Đã sửa trong PR #8:

- **Chặn merge — quy trình test-trước-code:** §4 mục 5 chốt cách (a) PR
  xếp chồng: test/E1 được duyệt + khóa hash nhưng không merge vào main
  một mình (main chưa có lib/engine sẽ đỏ); feat/E1-board dựng chồng
  trên test/E1, cả hai xanh mới merge vào main. Cách (b) khung API ném
  UnimplementedError đã cân nhắc, không chọn.
- **ENG-J-10 viết chi tiết:** B ở Y đặt vào X đang có A → StateError;
  khẳng định pieceAt/positionOf/cả hai count không đổi sau lỗi; thêm ca
  B đang ở khay thì sau lỗi vẫn ở khay.
- **Ghi chú thiết kế mới (T3):** xáo khay chỉ đổi thứ tự hiển thị, không
  đổi id/ô nhà; khóa lưu trữ là (image_id, gridSize, pieceId); nhãn
  Semantics dùng số thứ tự trong khay, không dùng id (id lộ ô nhà).
- **ci.yml:** bước coverage thêm nhánh elif — có test/engine mà thiếu
  lib/engine thì FAIL.
- **Việc rẻ làm luôn:** ENG-J-14 liệt kê (−1,0), (0,3), (3,0) + khẳng
  định trạng thái không đổi; ENG-J-08/09/12 dùng số cụ thể trên bàn 3×3;
  gateThreshold — thresholds.yaml là nguồn duy nhất, config là bản sao,
  CI thêm bước kiểm hai giá trị bằng nhau (đã tự kiểm: 0.75 == 0.75);
  game_config.json format nhiều dòng, có newline cuối file.
- **Rủi ro ghi thêm vào E1.md:** deny list chỉ chặn Edit/Write —
  Generator vẫn sửa được tool/ qua Bash; người viết test và Generator
  đều là James, nên lớp chặn thật là tests.lock + người duyệt độc lập.
- Sau vòng này PR #8 chuyển từ draft sang ready theo yêu cầu của Opus.

## 2026-11-27 — PR #9 vòng sửa 5 theo Opus soát lại (James)

- **Bắt buộc:** nội suy chuỗi `${...}` là code thật — strip_comments.awk
  nay chuyển sang trạng thái code trong `${...}` (đếm độ sâu ngoặc, hỗ
  trợ chuỗi lồng nhau) nên `'${DateTime.now()}'` không còn lọt cổng
  purity. Viết lại strip_comments.awk thành máy trạng thái có ngăn xếp
  ngữ cảnh.
- Raw string (`r'...'`) được nhận diện đúng: không escape, không nội
  suy — hết ca `r'C:\'` nuốt mất dấu đóng chuỗi.
- check_e_step: mirror làm trắng nội dung chuỗi ba nháy (khai báo test
  nằm trong `'''...'''` không còn được tính); regex skip nhận cả
  `skip : true` có dấu cách.
- CI: bước E-step pre-checks FAIL khi test/engine tồn tại mà không có
  contract `E*.md` nào.

## 2026-11-27 — PR #9 vòng sửa 4 theo code-review của Claude (James)

- **Chặn merge (mục 1):** cổng pre-check tách thành script riêng
  `tool/check_e_step.sh`; evaluate.sh gọi script này; CI thêm bước
  "E-step pre-checks" vào job Static gates (chạy cho mọi contract E*
  khi test/engine tồn tại). Hết cảnh PR tự xóa test + tự cập nhật
  tests.lock mà CI vẫn xanh.
- **Mục 2:** strip comment nay có ý thức chuỗi (tool/strip_comments.awk
  dùng chung): chuỗi chứa `//` hay tên API cấm không còn làm sai cổng;
  nội dung chuỗi được làm trắng khi quét API cấm.
- **Mục 3:** directive nằm giữa dòng sau dấu `;` (ví dụ
  `library engine; import 'dart:io';`) nay cũng bị kiểm.
- **Mục 4:** khai báo test xuống dòng (`test(` cuối dòng, tên ở dòng
  kế) được nối dòng trước khi so khớp ID — hết FAIL oan.
- **Mục 5:** mô tả PR #9 đã cập nhật đúng số file; các mục vòng sửa
  trong file này giữ nguyên thứ tự thời gian, câu chữ đã rà lại.

## 2026-11-27 — PR #9 vòng sửa 3 theo Opus review (James)

- **Pre-check ID (lỗ chặn merge):** strip comment khỏi các file test
  trước khi tìm; khai báo test phải bắt đầu dòng; ID phải kết thúc ở
  ranh giới không-phải-số — `// test('ENG-J-15'…`, `/* test(… */`, chuỗi
  ký tự chứa test('… và `test('ENG-J-150'` đều không còn tính cho
  ENG-J-15.
- **Purity:** gom directive import/export/part qua nhiều dòng tới dấu
  `;` rồi mới lấy URI; `part '…'` nay được kiểm như import; cấm thêm
  `Random.new`.
- **evaluate.sh:** nhánh ánh xạ gói đổi thành `*)` để bước lạ (ví dụ Ex)
  cũng FAIL "chưa ánh xạ gói" thay vì lọt.
- **spec.md:** ghi đúng tên hiển thị của hai required check là
  "Static gates" và "Unit tests + coverage" (không phải static/unit).

## 2026-11-27 — PR #9 vòng sửa theo Opus review (James)

Opus tái hiện được 5 lỗ trong các cổng của PR #9; đã sửa hết trong PR này:

- **Purity 1 — import có điều kiện:** nay kiểm MỌI URI trong ngoặc kép trên
  dòng import/export (trước chỉ lấy chuỗi cuối).
- **Purity 2 — package URI chứa `..`:** `package:game_puzzle/engine/../…`
  bị chặn (kiểm từng đoạn đường dẫn).
- **Purity 3 — import tương đối trần:** `import 'piece.dart';` (không ./)
  được coi là tương đối và kiểm resolve như thường (trước bị chặn oan).
- **Purity 4 — API cấm:** khớp theo token trọn vẹn, có hay không có ()
  cũng tính (tear-off `DateTime.now`, `Random.secure`, `Stopwatch` đều
  bắt); strip comment trước khi quét nên comment nhắc tên API không bị
  chặn oan; `SeededRandom()` và `Random(seed)` hợp lệ vẫn qua.
- **Pre-check 5 — ID test:** chỉ tính khi ID xuất hiện dạng `test('<ID>`
  hoặc `testWidgets('<ID>` trong file `*_test.dart` (comment/.txt không
  tính). Bổ sung bắt skip dạng `@Skip(`, `markTestSkipped(`, `skip:` kèm
  lý do (trừ `skip: false`). Bước E* chưa có ánh xạ gói → FAIL rõ ràng
  thay vì bỏ qua thầm lặng. Ghi chú trong evaluate.sh: CI không chạy
  script này — cổng pre-check chỉ chạy khi Evaluator chạy tay.

Kiểm chứng: 14 ca probe purity + 9 ca probe pre-check của James đều
đúng kỳ vọng. (Đính chính 27/11: câu này trước đây ghi "kể cả các ca
Opus đã tái hiện" — chưa chính xác: Opus soát vòng sau vẫn tìm được ca
ID nằm trong comment còn lọt; đã sửa ở vòng sửa tiếp theo bên trên.)

## 2026-11-27 — T5+T6: siết evaluate.sh và check_engine_pure.sh (James)

Theo yêu cầu của Opus ở PR #8 (PR riêng, xong trước feat/E1-board):

- **T5 — evaluate.sh:** thêm cổng "E-step pre-checks" cho các bước E*:
  contract phải tồn tại; lib/engine/<gói của bước> phải tồn tại (E1 →
  jigsaw); test/engine phải tồn tại; cấm test bị skip; mọi test ID nêu
  trong contract phải xuất hiện dưới test/engine. Kiểm chứng trên cây
  stub: đủ ID → qua hết các cổng; xóa ENG-J-15 → FAIL nêu đúng ID.
- **T6 — check_engine_pure.sh:** import tương đối phải resolve vào bên
  trong lib/engine (chặn ../ thoát ra ngoài); cấm thêm
  DateTime.timestamp(), Random.secure(), Stopwatch(). Kiểm chứng: import
  nội bộ OK; import thoát ra ngoài FAIL; 3 API cấm đều bắt được.

## 2026-11-27 — PR #8 vòng sửa 1 theo Opus review (James)

Opus: OK có điều kiện, chưa merge. Đã sửa trong PR #8:

- **C1:** ENG-J-07 viết lại — ca "N²−1 đúng + 1 sai" là không thể (chỉ còn
  một ô trống, chính là ô nhà của mảnh cuối). Ca mới: N²−2 đúng + 2 mảnh
  cuối đổi chỗ → isComplete false; gỡ ra đặt lại đúng → true; cộng ca
  N²−1 đúng + mảnh cuối chưa đặt → false.
- **C2:** CI và evaluate.sh thống nhất luật từ Giai đoạn E: có
  lib/engine/** hoặc test/engine/** mà thiếu harness/tests.lock hoặc
  thiếu coverage thì FAIL (sửa .github/workflows/ci.yml).
- **C3:** CODEOWNERS thêm /tool/, /.github/, /harness/contracts/;
  deny list của Generator thêm tool/** (contracts/** và .github/** đã có).
  Ghi rõ trong E1.md §4 mục 7.
- **C4:** E1.md ghi rõ vai trò: James viết contract + test (vai Contract),
  Claude/Opus duyệt PR test/E1 (khác Generator), Generator code sau khi
  test khóa. **Rủi ro ghi nhận: CODEOWNERS chỉ có một tài khoản
  (@yameshop95-png), tác giả không tự duyệt được PR của mình nên merge đi
  qua bypass của chủ repo; lớp chặn thật là tests.lock + CI + Opus review.**
- **T1:** thêm `int? pieceAt(CellPos)` vào API + ENG-J-15 (gồm ca đặt lại
  vào ô mình đang chiếm = no-op; chính sách thả vào ô bận ở tầng UI chốt
  ở E3). **T2:** ENG-J-14 ô ngoài lưới → ArgumentError. **T3:** ENG-J-02
  và ENG-J-13 khẳng định homeOf(id) == CellPos(id ~/ N, id % N).
  **T4:** K = 10 chỉ tạm thời; chốt ở E6 với K_eff = min(K, pool − 1).
- **T5+T6 để PR riêng, xong trước feat/E1-board:** evaluate.sh kiểm file
  test tồn tại/nằm trong lock/đủ ID/không skip + lib/engine/jigsaw/ tồn
  tại; check_engine_pure.sh bịt lỗ import tương đối ./ ../ thoát khỏi
  lib/engine và cấm thêm Random.secure(), DateTime.timestamp(), Stopwatch.

## 2026-11-27 — Giai đoạn E bắt đầu: contract E1 (James) — nhánh docs/e1-contract

- Viết `harness/contracts/E1.md` theo MUSE_STEPS §E1: mô hình Board/piece
  thuần Dart (lưới N×N từ config, id mảnh = chỉ số ô nhà, trạng thái
  đặt/chưa đặt), 13 test ENG-J-01..13, cổng nghiệm thu qua evaluate.sh.
  Chưa viết code engine, chưa viết test (test khóa hash qua PR test/E1 sau).
- Đề xuất `config/game_config.json`: gridSizes [3,4,6],
  snapToleranceRatio 0.2, gateThreshold 0.75, freePuzzlesPerTheme 2, và
  randomNoRepeatWindow 10 (K chưa chốt ở MUSE_STEPS — chờ Opus/Paul duyệt).
- Siết `tool/check_engine_pure.sh` theo yêu cầu review của Opus: danh sách
  import cho phép (chặn dart:ui, dart:io, package:flutter*, import ngoài
  lib/engine) + cấm DateTime.now() và Random() không seed. Đã kiểm chứng
  3 trường hợp: chưa có lib/engine → bỏ qua; file xấu → FAIL đúng dòng;
  file sạch → OK.
- Sửa câu về README ở mục 0.2 theo ghi nhận của Claude khi merge PR #7.
- Theo quy trình Paul chốt 27/11: PR này đăng lên issue #2, Claude/Opus
  kiểm tra, OK thì Claude tự merge.

## 2026-11-27 — Đổi tên puzze → puzzle (Paul chốt sau review PR #7)

"puzze" là lỗi chính tả — đổi toàn bộ sang **puzzle**: project `game_puzzle`,
applicationId `com.paperfox.game_puzzle`, bundle iOS `com.paperfox.gamePuzzle`,
nhãn hiển thị "Game Puzzle". Đổi được vì chưa publish; sau publish
applicationId khóa vĩnh viễn. Tên repo GitHub đổi sau (Settings → Rename,
link cũ tự chuyển hướng). flutter analyze sạch sau khi đổi.

## 2026-11-27 — Giai đoạn 0 (James, trong Muse) — nhánh chore/phase-0-repo-ci

- **0.1 XONG.** `git mv` toàn bộ pipeline vào `content_pipeline/`
  (validate_manifest.py, manifest.schema.json, CONTENT_PIPELINE.md, tests/).
  Kiểm chứng: `python3 -m pytest tests -q` trong content_pipeline → **25 passed**.
- **0.2 XONG (trừ build APK tại máy James — xem mục Treo).**
  `flutter create --org com.paperfox --platforms android,ios --project-name game_puzzle`
  trên Flutter 3.38.1 (ghim trong .fvmrc). applicationId `com.paperfox.game_puzzle`
  (org do Paul chốt: Paperfox — tên studio trung tính, vì org là công khai trên
  trang Play và không đổi được sau phát hành). README.md không bị flutter create đụng vào (diff rỗng tại thời điểm 0.2); tiêu đề của nó được đổi thành "Game-puzzle" ở commit đổi tên ngày 27/11/2026.
  Kiểm chứng: `flutter analyze` → **No issues found**; `flutter test` → **passed**.
- **0.3 XONG.** analysis_options.yaml: flutter_lints + strict-casts/inference/raw-types.
  Package: drift ^2.35.4, drift_flutter ^0.3.1, purchases_flutter ^11.0.6;
  dev: build_runner ^2.15.1, integration_test (SDK).
  **drift_dev hoãn có ghi lý do:** mọi bản drift_dev đi cặp với drift ≥ 2.34 đều đòi
  analyzer ^13, mà Flutter SDK 3.38.1 đã ghim không giải quyết được (solver fail cả
  ở cặp 2.34.5). Xét lại ở S1-02 khi cần sinh code lần đầu.
  Kiểm chứng sau khi thêm package: pub get OK, analyze sạch, test pass.
- **0.4 XONG.** tool/check_engine_pure.sh, tool/verify_tests_lock.sh,
  tool/check_coverage.dart, tool/evaluate.sh. evaluate.sh --dry-run in đúng thứ tự
  cổng: validator nội dung → engine purity → tests lock → analyze → test+coverage →
  coverage engine → integration test → (chỉ khi tất định pass) LLM chấm UX.
  verify_tests_lock và check_coverage **fail đúng mong đợi** ở giai đoạn này
  (chưa có tests.lock, chưa có lib/engine) — khóa test bắt đầu từ Giai đoạn E.
- **0.5 XONG.** .github/workflows/ci.yml: 4 job content / static / unit / android-it
  (emulator API 30 x86_64). Job static có bước **build APK debug** — chính là cổng
  kiểm chứng của 0.2 chạy trên CI. Các bước phụ thuộc Flutter/engine/tests.lock được
  bỏ qua có điều kiện cho tới khi phần tương ứng tồn tại. Maestro chạy local/theo lịch.
- **0.6 XONG.** harness/spec.md, thresholds.yaml (pass 8, tối đa 3 vòng FAIL,
  cùng lỗi 2 lần thì dừng, trần chi phí $300, cảnh báo ở $240), ux_rubric.md
  (4 mục, mô tả 4/6/8/10), progress.md, cost_ledger.csv.
- **0.7 PHẦN NGƯỜI.** .github/CODEOWNERS và .claude/settings.json lên main qua
  PR #3 (nhánh claude/eloquent-keller-gow6de); PR #4 và #5 là PR thử
  CODEOWNERS/ruleset (đã merge), PR #6 dọn các file thử đó. James đã review
  bản nháp ở issue #2: CODEOWNERS chỉ để @yameshop95-png (James không có login
  GitHub riêng). Ruleset "Protect main" ĐÃ bật sẵn, có bypass cho chủ repo
  (ghi nhận theo review của Claude trên issue #2 ngày 27/11, khớp lịch sử
  main). Cấu trúc cần nhớ: CODEOWNERS chỉ có một tài khoản và GitHub không
  cho tác giả tự duyệt PR của mình, nên merge thực tế đi qua bypass của chủ
  repo — lớp chặn thật là tests.lock chạy trong CI (đã ghi vào spec).
  drift_dev hoãn là CÓ CHỦ ĐÍCH (xem 0.3); **James chốt hướng xử lý trước
  S1-02**: nâng Flutter lên bản mới hơn, hoặc hạ drift về cặp phiên bản giải
  được cùng analyzer.

### Treo / giới hạn môi trường (minh bạch)

- **`flutter build apk --debug` chưa chạy được trên VM của James.** Đã truy tận gốc:
  (1) Java không qua được proxy egress của sandbox ở bước CONNECT (sdkmanager và
  Gradle wrapper cùng lỗi) — đã vòng bằng cách tải tay SDK/Gradle bằng curl và
  nạp chứng thư CA của proxy vào JDK; (2) sau đó Gradle vẫn fail "Could not receive
  a message from the daemon" — lớp giao tiếp tiến trình con (daemon) của Gradle/
  Kotlin không hoạt động trên VM này (gradle --version chạy, mọi build đều fail
  trong vài giây, kể cả --no-daemon vì Gradle 8 vẫn fork tiến trình con).
  Đây là giới hạn của môi trường James, **không phải lỗi của project**: bộ khung là
  template chuẩn của Flutter 3.38.1. Cổng này được kiểm chứng thay bằng bước
  build APK trong CI của chính PR này; Paul/Claude cũng build được trên máy thật.
- Vì proxy trên: hook native-assets của package sqlite3 (theo drift_flutter) không
  tự tải được libsqlite3 cho máy host — James đã nạp tay file .so chính hãng vào
  cache của hook để `flutter test` chạy. Trên máy thường và CI không cần bước này.
- iOS: chưa kiểm chứng build iOS (cần macOS — máy của Paul/Claude ở các mốc sau).

### Phụ lục CI (27/11/2026, sau khi viết mục trên)

- Lần chạy CI đầy đủ đầu tiên (run #8) fail ở `flutter analyze`: ci.yml chưa ghim
  phiên bản Flutter nên máy CI cài bản mới hơn nhiều (hậu 3.47), analyzer của nó
  báo lỗi deprecated trên chính file template của Flutter. Đã ghim
  flutter-version 3.38.1 khớp .fvmrc (commit 8357250).
- Run #9: analyze đạt, nhưng **build APK debug fail trong 17 giây** với thông
  điệp trần là "25.0.5.1" — log cho thấy cảnh báo restricted-method của JDK, chỉ
  xuất hiện trên JDK 24+, và 25.0.5.1 chính là phiên bản JVM mặc định của máy CI:
  Gradle 8.14 chỉ hỗ trợ chạy trên Java tới 24 nên chết ngay ở JDK 25. Đã ghim
  Temurin JDK 17 cho job static. Cùng run đó, job android-it fail vì khởi động
  emulator ~11 phút rồi timeout dù chưa có integration_test/ — đã sửa: chỉ cài
  Flutter và bật emulator khi thư mục integration_test/ tồn tại.
- **Run #10 (commit 9b23543): XANH TOÀN BỘ** — content 15s, static 4m53s (build
  APK debug đạt, 3m56s), unit 53s, android-it 10s (bỏ qua emulator đúng thiết
  kế). Cổng 0.2 như vậy đã được kiểm chứng trên CI. Cảnh báo Node 20 deprecated
  trên các action là nhiễu, không ảnh hưởng kết quả.

- S2-04a: CI re-trigger qua web UI (synchronize) sau Hướng B — chờ CI xanh để Claude merge chồng #59/#60/#61.

- Vòng sửa 1 (sau CI run 46637667145, head b066d8a): job release-aab đỏ ở bước build release thử — task :firebase_core:lintVitalAnalyzeRelease, Android Lint sập với NoSuchMethodError List.removeLast() (API Java 21) trên JDK 17; ca âm SA-RL-2 đạt, keystore tạm đúng, không liên quan dây ký. Sửa: job release-aab + bản build thật dùng JDK 21 (contract S4-03 §15); chờ Paul áp lại ci.yml và CI chạy lại.

- CI bản ci.yml v3 (run 46666846944, head feat 3393271): 5/5 xanh; log Static gates có đủ "check_e_step: OK for S4-01", "OK for S4-02", "OK for S4-03"; job release-aab kết thúc bằng "check_release_aab: OK". Số đo bản thử theo SA-RL-8: versionCode 1 (version 1.0.0+1) — build thử từ feat head 3393271 (trước merge); kích thước tải về get-size total MAX = 10.385.725 byte (9,9 MB), trần 150 MB. Cặp versionCode–SHA của bản THẬT sẽ ghi tại đây lúc publish (build từ SHA của main sau merge).

- S3-05 (03/12/2026): Lượt 1 xong trên web (tài khoản Play PaperFoxtail, app Play đã tạo, SA RevenueCat đã cấp quyền và thu hẹp còn đúng 3 quyền cần thiết, entitlement `level1` đã tạo). Public key RevenueCat đã nhận từ Paul (02/12/2026) nay được điền vào `config/game_config.json` (đúng một dòng `revenueCatApiKeyAndroid`, tiền tố `goog_` — khóa công khai, được phép nằm trong repo theo MUSE_STEPS S3 rủi ro). Không sửa code Dart: wiring đã có sẵn từ S3-02 (StoreConfig.load đọc config; main.dart chỉ configure khi khóa khác rỗng). Upload keystore của Paul: tạo ngoài repo theo docs/release/build_release.md §2, đã sao lưu; bộ công cụ build trên PC Paul đã kiểm chứng: Flutter 3.50.1 (ae9b586f34) + JDK 21 + Android SDK 36, `flutter doctor` xanh mọi mục liên quan Android. Còn lại của Lượt 2: build .aab ký thật từ SHA main sau merge, upload Internal testing, tạo sản phẩm `level1_pack` (giá Mỹ US$3.99), gắn entitlement/offering trên RevenueCat, chạy kịch bản test mua sandbox 7 ca — kết quả test ghi tiếp vào mục này.
- S3-05 (03/12/2026, tiếp): điền khóa làm đỏ đúng một test khóa — UNIT-ST-11 (test/services/store_service_test.dart) ghim `revenueCatApiKeyAndroid == ''`. Sửa CÓ KIỂM SOÁT theo tiền lệ UNIT-AL-12 của S3-06: viết lại theo bất biến an toàn của cổng S3-02 (khóa bắt đầu bằng `goog_`), giữ nguyên hai khẳng định ID, khóa lại tests.lock trong cùng PR; Opus đã xác nhận tại comment 7375976446 (verdict soát PR #87).
- S3-08 (07/12/2026): Dáng mảnh jigsaw (chỉ lớp vẽ, engine không đổi) — contract v3 được Opus duyệt tại comment 7462690935; chồng PR #98 (contract) → #99 (test: UNIT-JS-01..13 + WID-JP-42..44, tests.lock 57 → 60) → feat. Kiểm chứng tại máy trước khi mở chồng: 401/401 test PASS (385 cũ + 16 mới), block check_e_step S3-08 OK. Điều kiện xong: CI 5/5 (gồm PERF-03, không sửa perf_test.dart), Paul áp dòng ci.yml S3-08 sau dòng S3-07, Paul chơi thử bản Internal.
- Icon launcher chính thức (07/12/2026): thay icon Flutter mặc định bằng cáo giấy Paul chốt 04/12/2026 — verdict Opus 7473384434 (PR đơn, không roundIcon). 5 PNG legacy + foreground adaptive 432 (bản đã chêm lề: đầu + tai cáo trọn trong vòng an toàn 264px, xem 7473473007); nền adaptive `#be8f68`. Kiểm chứng: CI trên head cuối + APK chứa `res/mipmap-anydpi-v26/ic_launcher.xml` + máy thật API 26+.
- S3-09b (08/12/2026): Cờ điều hướng chống chạm kép / back giữa guard (gói khép Phase S3, nhánh con b; S3-09a là PR riêng) — contract qua các verdict Opus 7474496445, 7474692194, 7482653817 (CHỈNH 5 điểm), 7483149053 (OK kèm điều kiện A/B); chồng PR #102 (contract, Paul duyệt code owner tại 7494260161) → #103 (test: INT-NG-01..06, tests.lock 60 → 61) → feat. Kiểm chứng tại máy trước khi mở chồng: INT-NG 6/6 PASS với bản cài đặt, toàn suite 407/407 PASS, block check_e_step S3-09 OK; trên main chưa sửa INT-NG-01/02/03/05 đỏ vì đúng lỗi guard (bằng chứng đỏ ghi trong PR #103). Điều kiện xong: CI 5/5 trên head feat, Paul áp dòng ci.yml S3-09 sau dòng S3-08, bước 9 trên main sau merge.
- S3-09a (08/12/2026): Hai flow Maestro của gói khép Phase S3 chạy XANH TRỌN trên AVD paperfox_api30 (API 30, 1080×2340, density 160), Maestro 2.13.0, APK debug build từ main 5f78fa2 (flutter build apk --debug --dart-define=GAME_SEED=42; bản fake-store thêm -t lib/main_fake_store.dart --dart-define=FAKE_STORE_OWNED=true). Flow store: finder regex (?s) theo verdict 7483235151 (thẻ Store gộp hai dòng text vào một node Semantics) — 14/14 bước COMPLETED. Flow persistence: đoạn chơi viết lại thành bước tap-đặt theo nhãn Semantics, đúng bảng Opus duyệt tại 7495613401 (9 mảnh, 3 vuốt cuộn khay, scroll tối đa 2096) — xanh trọn một lượt trên đúng byte được khóa. tests.lock cập nhật hai dòng .maestro (store cd8d561c…, persistence 52f0020d…). Điều kiện xong: CI của PR S3-09a + Paul duyệt code owner.
- S4-05 (08/12/2026): Truyện hoàn thành + câu hook trước khi chơi — contract v2 được Opus OK tại comment 7511148455 (sau verdict CHỈNH 7510145562 với 6 việc sửa); chồng PR #106 (test: ENG-H-01..08, WID-CP-08..11, WID-MS-01..04, tests.lock 61 → 64; Paul duyệt code owner tại 7511459351) → feat. Cài đặt: hàm thuần `storyHook` (lib/engine/content_mode/story_hook.dart, quy tắc §5 — 119 hook hiện / 6 ẩn trên 125 truyện thật), CompletionScreen cộng tham số optional `image`/`story` (thân cuộn tranh → tên → Time/Best → truyện, hai nút ghim đáy, truyện Semantics container riêng, ảnh excludeFromSemantics), ModeSelect hiện hook bodyLarge dưới title, app.dart nối dây hai call site (jigsaw = ảnh play 1080, word = _thumbImage). Điều kiện xong: CI 5/5 trên head feat (Paul áp dòng ci.yml S4-05), Maestro persistence_restart.yaml xanh không sửa kèm bằng chứng dòng 63/64 với hook a1p1, bước 9 trên main sau merge, Paul chơi thử bản Internal build 6.
- UI-1 (09/12/2026): Token + bảng màu Sáng bản A + font (chỉ diện mạo) — contract v3 được Opus OK qua PR #109 (verdict 7536565878, 7540509214, 7540638832; Paul chốt Atkinson + golden cách (a) ngày 09/12/2026, duyệt code owner PR #109 tại 7540722299/7540783801); chồng PR #110 (test: UI1-T1-01..23, UI1-LIC-01, UI1-OVF-01..06, tests.lock 64 → 67) → feat. Cài đặt: `PaperFoxTokens` (17 token Sáng + 6 hằng số bàn giữ nguyên văn), `buildPaperFoxTheme`, `registerFontLicenses()` dùng chung cho hai entrypoint, painter nhận field `tokens` (mặc định bộ Sáng), quét literal: 3 mã xám của painter → card/slotBorder/tray, placeholder word play → onSurfaceVariant. Điều kiện xong: CI 5/5 trên head feat (Paul áp dòng ci.yml UI-1), golden tạo lại theo cách (a) + tests.lock mới commit vào nhánh test (thực tế chỉ 1/8 đổi byte: word_play.png; Paul duyệt PR test ở head đó), PERF-03 chạy lại, Maestro persistence xanh không sửa, bước 9 trên main sau merge.
- UI-2 (09/12/2026): Theme Tối + công tắc Sáng/Tối/Theo máy + màn Cài đặt — contract v3.1 được Opus OK qua PR #112 (verdict 7546916781 CHỈNH lỗi C, 7547001797 OK; Paul chốt §0 đủ sáu mục ngày 09/12/2026, duyệt code owner tại 7546974599); chồng PR #113 (test: UI2-T1-01..27, T2-01..12, T3-01..09, T4-01..12, T5-01..13, tests.lock 67 → 72; verdict 7547552405 CHỈNH 3 điểm, 7551483510 CHỈNH T4-12, 7551623561 OK) → feat. Cài đặt: `PaperFoxTokens.dark` (20 trường), nhánh Tối của `buildPaperFoxTheme` theo §3b, `loadInitialThemeMode` + khóa `theme_mode` (không migration), SettingsScreen + bánh răng (nhãn Semantics "Settings" trên icon), painter đọc `selectInnerThemed`, `AnnotatedRegion` bọc toàn app, res Android màu giấy hai chế độ, nút AppBar chèn padding ngang 2dp để vừa 320dp × 200% với đủ 3 callback. Điều kiện xong: CI 5/5 trên head feat (Paul áp dòng ci.yml UI-2), 13 golden mới + tests.lock commit vào nhánh test (golden Sáng không đổi byte), PERF-03 chạy lại, Maestro persistence xanh không sửa, số khởi động nguội báo trong PR feat, bước 9 trên main sau merge.
- UI-3 (10/12/2026): Màn hoàn thành — đảo F2 + bỏ "Best" + nghi thức 3 lớp + PERF-04 — contract được Opus OK qua PR #115 (verdict 7578647264 CHỈNH C1–C13, 7580244423 CHỈNH nhẹ N1/WID-CP-03/§0.7, 7580567462 OK; Paul duyệt code owner tại 7580852662, merge main 5ef59db); chồng PR #116 (test: UI3-T1-01..12, PERF-04 ở integration_test/perf_ritual_test.dart, ba sửa khóa §5, thresholds dòng 25 + reference_device Galaxy A23, tests.lock 85 → 87; verdict 7582323586 CHỈNH 4 điểm sức mạnh test, 7583258503 CHỈNH vòng 2, 7583959547 OK) → feat. Cài đặt: CompletionScreen thành StatefulWidget, một AnimationController 1.800 ms (ép phẳng 0–600 → dấu mộc 600–1.100 → lật trang affine 2D + opacity 1.100–1.800 trên khối truyện có RepaintBoundary; trần ritual_max_ms 2.500 là bất biến), thứ tự tranh → tên → truyện → Time, bestSeconds giữ tham số không render (hai call site app.dart bỏ dòng truyền), Listener bọc vùng nội dung để chạm bỏ qua (nút ghim đáy nằm ngoài), disableAnimations/TalkBack ra trạng thái cuối từ khung đầu, dấu mộc token (disc + vòng tertiaryFox + monogram PF, ValueKey('completion-seal'), ExcludeSemantics, góc dưới-phải hộp ảnh 240dp, mất khi thiếu ảnh/ảnh lỗi), ba nấc CompletionRitualTier qua debugRitualTierOverride. Điều kiện xong: CI 5/5 trên head feat (Paul áp dòng ci.yml UI-3), golden completion_dark.png tạo lại + completion_light.png mới tree-sync vào nhánh test (tests.lock 87 → 88), PERF-03 chạy lại + PERF-04 indicative AVD ghi trong PR feat, Maestro persistence xanh không sửa, bước 9 trên main sau merge; PERF-04 máy chuẩn + nghiệm thu máy thật là cổng phát hành.
- UI-3 PERF-04 hạ nấc (11/12/2026): PERF-04 trên máy chuẩn Galaxy A23 (SM-A235F, Android 14 / One UI 6.1, main 0b02228, một lượt flutter drive --profile mỗi chế độ, target `integration_test/perf_ritual_test.dart`, 66 khung; người đo: James phòng build, chạy qua SSH trên PC của Paul nối cáp A23; nguồn số đo: comment 7608120388 / PR #119) — build p90 ĐẠT cả hai (Impeller bật 7,903 ms / tắt 6,555 ms) nhưng rasterizer p90 TRƯỢT cả hai (bật 17,727 ms / tắt 18,2 ms so với cổng 16 ms trong harness/thresholds.yaml) nên cổng phát hành trượt. Theo đúng thang hạ cấp của contract UI-3 §2.3, hạ một nấc nghi thức: hằng `CompletionScreen.configuredTier` đổi pageTurn → crossFade (lớp 3 chỉ cross-fade opacity, bỏ biến đổi affine; lớp 1–2, tổng 1.800 ms và trạng thái cuối giữ nguyên) — đổi hằng + ghi sổ này, không contract mới. Còn lại: đo lại PERF-04 trên A23 sau merge để xác nhận cổng, bước 9 trên main.
- UI-3 PERF-04 đo xác nhận theo luật cổng phương án A (11/12/2026): đo trên máy chuẩn Galaxy A23 của Paul (SM-A235F, Android 14, serial R58T32YKR0E) tại main 742d8612 (đã gồm PR #120 khóa luật A ở contract UI-3 §6 + §0.8), qua SSH trên PC của Paul (cây C:\tools\gp-matrix). Giao thức đúng luật: 5 lượt Impeller BẬT rồi 1 lượt Impeller TẮT (chẩn đoán), mỗi lượt `flutter drive --profile --no-dds -d R58T32YKR0E --driver=test_driver/perf_driver.dart --target=integration_test/perf_ritual_test.dart`, nghỉ ≥ 3 phút giữa mọi lượt (thực tế 3 phút 27 giây – 3 phút 34 giây), nhiệt độ pin từng lượt 30,7–31,2 °C, test All tests passed cả 6 lượt, 65–66 khung/lượt. build p90 năm lượt BẬT: 8,145 / 15,721 / 14,301 / 12,609 / 11,928 ms → trung vị 12,609 ms ≤ 16 ms ĐẠT; rasterizer p90: 16,219 / 15,701 / 14,213 / 14,954 / 13,493 ms → trung vị 14,954 ms ≤ 16 ms ĐẠT. Lượt TẮT: build p90 13,901 ms, rasterizer p90 20,070 ms (chỉ chẩn đoán, không chặn cổng); phân pha trên timeline đầy đủ của lượt tắt: khung raster nặng nhất (68,57 ms) nằm ở khung chuyển màn chơi → màn hoàn thành ở đầu đoạn hoàn thành, thân nghi thức giảm đều (trung bình bucket 500 ms: 21,65 → 2,80 ms) — khớp phân pha của Opus. Kết luận: PERF-04 ĐẠT theo luật A (nguồn số đo: comment 7618243424), cổng phát hành UI-3 về PERF-04 khép. Cổng phát hành UI-3 chưa khép hết — còn lại: Paul xem lại màn hoàn thành crossFade trên máy thật, TalkBack thủ công, meminfo PSS. Hồ sơ: ~/workspace/puzze-game/a23-sideload-2026-12-11/PERF-04-CONFIRM.md + 6 file perf04_confirm_*.timeline_summary.json (sha256 khớp PC↔VM từng file) + timeline đầy đủ của lượt tắt.
- WORDS-1 feat (11/12/2026): Màn Words artwork-first — contract merge main 4d3e55d (PR #118, 8 vòng Opus, verdict cuối OK 7612908446; Paul duyệt §0.1–§0.6 + §0.8 tại 7613006544); PR test #121 (WAF-T1-01..11, 19 ID / 20 ca, tests.lock 88 → 89; verdict Claude 7617762715 CHỈNH C1–C14 + toàn văn 7618364656, rồi verdict Opus-qua-API 7619772113 CHỈNH A1/A2/C-B1-1 và soát lại OK 7619906987; head test cuối 567d5d4, Paul duyệt code owner tại đó). Cài đặt trên nhánh feat/words-1 từ main 5ef719e: word_play_screen.dart viết lại (khung giấy ghim trên cao đúng trần 40% thân màn, tên dưới khung maxLines 2 + ellipsis và ExcludeSemantics để tên đọc đúng một lần, vùng chữ SingleChildScrollView riêng trong Expanded, notice bỏ SizedBox 20dp, điểm tiêm `WordPlayScreen.debugStopwatchOverride`, cờ chặn zoom riêng của màn Words chặn cả _pick/_return khi đang mở, ảnh lỗi → khung rỗng không mở zoom, chạm khung qua Listener + Semantics để khung là MỘT tap target có nhãn duy nhất — sửa lỗi WID-WP-18 đỏ vòng đầu vì GestureDetector sinh node tap thứ hai không nhãn); word_play_layout.dart mới (hàm điểm gãy dùng chung `wordPlayUsesTwoColumns(Size)` đúng bảng biên §2.3); word_zoom_screen.dart mới (route PageRouteBuilder opaque không chuyển cảnh — trạng thái cuối ngay cả khi không có cờ trợ năng, InteractiveViewer minScale 1/maxScale 4 + TransformationController, ba quy tắc scale riêng của §2.2, ảnh zoom `AssetImage('content/<playPath>')` tự dựng, thanh nút đục token surface với 3 nút Semantics ≥56dp cách ≥12dp); app.dart đúng hai dòng §2.4 + §0.5(a) (Words và completion đường Words cùng `ResizeImage(play, width: 1080)`, _thumbImage chỉ còn mode select dùng); completion_screen.dart chỉ sửa comment doc của trường `image` theo ngoại lệ §7. **Tỉ lệ cột feat chọn: 57,5% (flex 575/425) trong khoảng [55%, 60%] của §2.3 — Paul duyệt qua golden word_play_wide.png**; nhánh h<480 chia 50/50. Bốn golden sinh từ feat thật trên VM: word_play.png 86a8db4d…, word_play_dark.png f07c67c5… (tạo lại), word_zoom.png 1cde6c34…, word_play_wide.png d8b96593… (mới; bản sinh lần đầu chưa kịp vẽ ảnh 1×1 nên phải sinh lại trong ngữ cảnh chạy cả file — pixel mẫu tại khung là (125,250,117) = ảnh 1×1 bán trong suốt (0,255,0,127) phủ lên giấy, khớp render của các lượt kiểm chứng). tests.lock trên nhánh feat = bản nhánh test + đúng 4 mục golden của §5.5 (2 hash tạo lại + 2 mục mới; file test WAF giữ nguyên byte a84f70c5…). Kiểm chứng tại máy: WAF 20/20 PASS, toàn suite 558/558 PASS (538 cũ + 20 WAF), dart analyze toàn repo "No issues found!", verify_tests_lock OK; tự kiểm mutant cả 3 điểm verdict API đều đỏ đúng ca (i: zoom dùng lại provider màn chính → WAF-T1-05a đỏ "Expected AssetImage, Actual MemoryImage"; ii: hộp ảnh cao 900dp trong ClipRect/OverflowBox → WAF-T1-06 đỏ ở assert cạnh trên; iii: khung 0.4×B + 0,6dp → WAF-T1-07 đỏ "205.4 > 204.81"), khôi phục xong WAF lại 20/20. Chưa làm (ngoài phạm vi vòng này, ghi rõ để không rơi): nhánh check_e_step.sh WORDS-1 + dòng evaluate.sh, ba mục hàng đợi MUSE_STEPS §8 (LAND-1 + trần bề rộng PC, mode select, trần cache + evict kèm 10 số PSS), một dòng ci.yml WORDS-1 (Paul áp qua web UI), đo PERF/PSS §6 trên A23 (cổng phát hành, cần bản profile có quyền level1), tree-sync 4 golden qua PC Paul vào nhánh test để diff test/ + tests.lock giữa hai nhánh rỗng theo §8. Điều kiện xong còn lại: CI 5/5 trên head feat, Paul duyệt code owner PR feat (gồm duyệt tỉ lệ cột 57,5% qua golden wide), Claude merge, bước 9 trên main.
- WORDS-1 feat vòng sửa theo verdict Opus-qua-API 7620801281 (11/12/2026): verdict PR #123 head cbd83c7 CHỈNH 2 mục, áp NGUYÊN VĂN cả hai và kiểm chứng từng khối theo §12 (khối "Cũ" khớp đúng một vị trí trước khi thay; sau sửa trích lại: "Mới" có nguyên văn trong file, "Cũ" không còn). A-1 (word_zoom_screen.dart, `_applyScale`): về scale ≤ 1 gán thẳng `Matrix4.identity()` — hết cảnh "scale 1 còn dư pan" khi phóng lệch tâm rồi thu bằng nút Zoom out (InteractiveViewer không kẹp lại transform đặt từ ngoài). B-1 (word_play_screen.dart, `_textRegion`): ô notice luôn layout — `Text(notice ?? '')`, `liveRegion: notice != null` — giữ chiều cao tối thiểu một dòng theo §1, word bank không nhảy khi notice hiện. Hệ quả B-1: tạo lại 3 golden từ feat mới — word_play.png 8558c663…, word_play_dark.png 8314c50c…, word_play_wide.png 8db45c1f…; word_zoom.png giữ nguyên 1cde6c34… (đúng như verdict dự tính); tests.lock cập nhật đúng 3 mục golden, verify_tests_lock OK, file test khóa giữ nguyên byte a84f70c5…. Kiểm chứng tại máy: toàn suite 558/558 PASS (gồm WAF-T1-09, WID-WP-13, WID-WP-18, R3 ở WAF-T1-01 — Text('') KHÔNG sinh nút semantics rỗng làm đỏ test khóa, luật dừng không kích hoạt), dart analyze "No issues found!", dart format trên 2 file sửa: 0 changed. Tự kiểm mutant theo §12 mục 2: (A-1) kiểm tạm tự viết (không commit, đã xóa sau khi chạy) — chạm đúp lệch tâm (−80,−60) 1→2 rồi Zoom out về 1: bản sửa PASS (ma trận = identity từng phần tử), gỡ guard identity thì ĐỎ (ma trận còn tịnh tiến dư); (B-1) quay ô notice về dạng chỉ-hiện-khi-có-notice: suite ĐỎ đúng 3 ca golden (WID-WP-09, UI2-T5-07, WAF-T1-10 wide), khôi phục xong xanh lại toàn bộ. Text Opus kiểm lại theo §12 mục 4 trước khi áp: `Matrix4.identity()`/`Semantics(liveRegion:)` đều là API có thật ở Flutter 3.50.1 và đã dùng sẵn trong chính hai file này — không có điểm nào sai phải báo lại.

- 2026-12-12 LAND-1 contract drafted (PR contract pending): landscape Jigsaw layout — board + tray both visible; options A (board by height, tray below) / B (board left, side tray column right, proposed) / C (scroll, proposed reject) in §0.2 for Paul/Opus to settle.
- LAND-1 contract vòng sửa theo verdict Opus-qua-API 7632412330 (12/12/2026): verdict PR #124 head 85d3320 CHỈNH C1–C8, áp NGUYÊN VĂN cả 8 mục theo §12 (mỗi khối "Cũ" khớp đúng một vị trí trong LAND-1.md trước khi thay). C1: trigger điểm gãy đổi W > H → H < W + 88 (bố cục dọc cần W + 88) ở §2.3/§2.1-I3/§2.6 + khối ký hiệu đầu §2 định nghĩa "ngang/dọc" theo hàm + bảng biên LAN-T1-02 viết lại (834×922 dọc / 834×921 ngang; khối §4 ghép từ hai phần verdict bị cắt); sửa lan duy nhất: §0.2.2 ghi thêm trigger H < W + 88. C2: §2.5 ghim một cách cài SafeArea+LayoutBuilder (constraints là nguồn W,H; bỏ MediaQuery.sizeOf) + LAN-T1-07 viết lại (inset bất đối xứng trái 44/phải 0/dưới 24, thân an toàn 800×310, 4 assert). C3: I4 ghim API JigsawLayout/jigsawLayoutFor + trường layout tùy chọn của painter + LAN-T1-01 viết lại theo cửa sổ painter.layout + §8 cấm size.width - 32/_screenWidth/MediaQuery.sizeOf trong jigsaw_play. C4: §2.4 ghim điều kiện cuộn theo distance > 18 + công thức offset theo dy. C5: LAN-T1-04 bắt buộc assert node khay nằm trọn khung trước mỗi lần kích hoạt (cuộn bằng dragFrom thật). C6: LAN-T1-06 thay mutant (trần H − 120 không còn quan sát được sau C1). C7: LAN-T1-08 ghim số offset 716 (dọc) → 668 (ngang, kẹp trong build). C8: §6.1 ghim tiêu chí PASS 5/5 bằng assertVisible đồng thời hai node + ảnh chụp trên mỗi thiết bị. Rà nhất quán sau sửa: "W > H" chỉ còn trong định nghĩa mới §2.3 và mutant của LAN-T1-02; bảng biên §2.3 khớp §4; số 716/668/922/921 đúng chỗ. Contract mới: 709 dòng, sha256 d0414f50…. Chờ Opus soát lại head mới của PR #124.
- LAND-1 contract vòng sửa theo verdict Opus-qua-API soát lại 7632503926 (12/12/2026): verdict soát lại PR #124 head 57e08d0 xác nhận C1–C8 áp đúng nguyên văn, CHỈNH thêm 2 mục R1–R2, áp NGUYÊN VĂN cả hai theo §12 (mỗi khối "Cũ" khớp đúng một vị trí trước khi thay). R1: §2.6 ghim nhánh "ngang-A" của I4 (trước đó I4 chỉ định nghĩa dọc + ngang-B, §2.6 lại nói §2.1 không đổi — mâu thuẫn lan từ C3): boardSide/boardRect/trayRect/maxTrayScroll/slotRect theo S = min(W − 32, H − 120), công thức dọc với S thay W − 32. R2: LAN-T1-03 thêm bề mặt 834×890 (thân 834×834) vì ở 844×390 mutant "maxScroll theo công thức dọc" tương đương ngữ nghĩa (nhánh H thắng, cạnh bàn = H) — ở thân 834×834: max đúng 988,5 vs mutant 1215 → đỏ thật. Contract mới: 720 dòng, sha256 5e5de493…. Chờ Opus soát lại head mới của PR #124.
- LAND-1 contract vòng sửa theo verdict Opus-qua-API xác nhận 7632548822 (12/12/2026): verdict xác nhận PR #124 — R1/R2 khớp nguyên văn, CHỈNH thêm 2 mục R3–R4 (đều chỉ ở nhánh dự phòng A), áp NGUYÊN VĂN cả hai theo §12 (mỗi khối "Cũ" khớp đúng một vị trí trước khi thay). R3: §2.6 slotRect nhánh A kẹp chiều cao slot h = min(cell, 112), tâm slot giữ S + 64 (lỗi do chính khối "Mới" của R1 tạo ra: ở A khi nhánh H thắng, đáy khay = H, slot cao cell vượt H một đoạn cell/2 − 56 khi cell > 112 — ví dụ thân 655 lưới 3 đáy slot 688,2 > 655, node khay không bao giờ nằm trọn thân màn, LAN-T1-04 không thể xanh; hình bóng vẫn thu kTrayShapeScale quanh tâm nên hình vẽ không đổi). R4: LAN-T1-08 số offset theo phương án đã chốt thay vì ghim cứng 668 của B (A: 428 = (214/3)·9 − 214; B: 668; đều ≤ 716 nên giữ nguyên khi đổi lại dọc). Contract mới: 727 dòng, sha256 552c6dfb…. Chờ Opus xác nhận lại head mới của PR #124.
- LAND-1 contract vòng sửa theo verdict Opus-qua-API xác nhận chót 7632603555 (12/12/2026): verdict xác nhận chót PR #124 — kẹp slot R3 đúng ở cả 3 bề mặt tablet, CHỈNH thêm 3 lỗi (vẫn chỉ ở nhánh dự phòng A), áp NGUYÊN VĂN cả 5 khối theo §12 (mỗi khối "Cũ" khớp đúng một vị trí trước khi thay; khối Cũ trong verdict trích dạng blockquote rút gọn nên đối chiếu theo nội dung chữ, chỉ bọc lại dòng theo style file). Lỗi 1 (2 khối): maxTrayScroll nhánh A trừ S thay vì bề rộng nhìn thấy của dải — ở dọc hai giá trị trùng (S = W − 32) nhưng ở ngang W − 32 > S, cuộn tới max đẩy slot ra x < 0 trong khi dải còn trống (844×334 lưới 3: max cũ 428 trong khi cell·N = 642 vừa trọn 812, lẽ ra không cần cuộn) → cả câu §2.4 trong §2.6 và dòng I4-nhánh-A đổi thành `maxTrayScroll = max(0, cell·N − (W − 32))`. Lỗi 2 (1 khối): kích thước hình bóng mơ hồ ("thu kTrayShapeScale quanh tâm" không nói thu theo cell hay slot rect; vẽ theo cell có thể tràn đáy thân màn, CustomPaint không clip) → ghim hình bóng đồng dạng cạnh `kTrayShapeScale · h` với h = min(cell, 112), tâm tại tâm slot. Lỗi 3 (2 khối): số offset nhánh A trong LAN-T1-08 theo công thức mới: 844×334 lưới 3 cho max = 0 (642 ≤ 812) thay vì 428; vế B ghi rõ 668 = (334/3)·9 − 334; mutant "giữ giá trị vượt max" vẫn đỏ ở cả hai nhánh (716 > 668 và 716 > 0). Kiểm chứng sau áp: `max(0, cell·N − (W − 32))` đúng 2 chỗ, `kTrayShapeScale · h` có mặt, số A trong LAN-T1-08 là 0, `maxTrayScroll = cell·N − S` không còn. Contract mới: 734 dòng, sha256 b61d7fb5…. Chờ Opus xác nhận lại head mới của PR #124.
- LAND-1 contract vòng sửa theo verdict Opus-qua-API xác nhận lần cuối 7632683949 (12/12/2026): verdict xác nhận lần cuối PR #124 — hình học nhánh A xác nhận KÍN ở mọi bề mặt ghim (trigger H < W + 88 kéo theo S = H − 120, đáy khay = H; tính tay ô nghi ngờ nhất 800×360 lưới 6 và tablet thân 1280×744 lưới 3 đều không vượt thân màn; số A = 0 của LAN-T1-08 khớp công thức; mutant "giữ 716" và "State dựng lại" vẫn đỏ cả hai nhánh), CHỈNH đúng 1 mục, áp NGUYÊN VĂN khối Cũ → Mới theo §12 (khối "Cũ" khớp đúng một vị trí, exact match cả ngắt dòng, trước khi thay). Mục CHỈNH: LAN-T1-08 có mutant sống ở nhánh A — max ngang-A lưới 3 bằng 0 nên mutant "đặt trayScrollOffset = 0 khi layout đổi (reset thay vì kẹp)" xanh rỗng đối với yêu cầu kẹp của I5 (mutant "kẹp theo S" vẫn bị bắt vì cho 428 ≠ 0) → bổ sung bước CHỈ-khi-chốt-A ở lưới 6: dọc 390×844 cuộn tới max assert 1790 = (358/6)·36 − 358, đổi sang 844×390 assert 472 = (214/6)·36 − (844 − 32); dòng Mutant mở rộng thêm "offset đặt về 0 thay vì kẹp → đỏ (B: 0 ≠ 668; A: 0 ≠ 472)" và "kẹp theo S ở nhánh A → đỏ (1284 − 214 = 1070 ≠ 472)". Số 1790/472/1070 phòng chính đã tự kiểm đúng công thức trước khi áp. Kiểm chứng sau áp: 1790 và 472 có mặt trong LAN-T1-08 (dòng 540/542/546/547). Ghi chú không chặn của verdict: giá trị kTrayShapeScale và bbox hình mảnh có tab không xác minh được từ gói — cùng rủi ro đã có ở dọc hiện tại, không phải lỗi mới của nhánh A. Contract mới: 742 dòng, sha256 1959e990…. Chờ Opus xác nhận lại head mới của PR #124.
- LAND-1 PR test (12/12/2026): file test mới `test/features/jigsaw_play/jigsaw_landscape_test.dart` viết trước theo contract §4, đủ LAN-T1-01..10 cho phương án B đã chốt (bước lưới 6 "chỉ khi chốt A" của LAN-T1-08 không viết, đúng chữ contract). Kèm stub feat tối thiểu (§12 mục 3): `lib/features/jigsaw_play/jigsaw_layout.dart` MỚI — cài ĐÚNG công thức §2 (trigger `jigsawUsesSideTray` = H < W + 88; `jigsawLayoutFor`/`JigsawLayout` đủ trường I4 + slotRect + ==/hashCode) và trường tùy chọn `layout` trên JigsawBoardPainter (chỉ nhận và lưu, paint() chưa đọc); screen KHÔNG sửa. Kết quả tại máy: file mới 22 ca — XANH 5 (LAN-T1-01 unit, LAN-T1-02 unit với bảng biên 7 ô, LAN-T1-06 ×3 dọc không đổi), ĐỎ-thiếu-feat 15 (mọi ca widget ngang dừng đúng assert thiết kế: painter.layout null ở LAN-T1-01/02/07/08, slot 0 ngoài khung ở LAN-T1-03, node khay không vào nổi khung ở LAN-T1-04, isPlaced sai ở LAN-T1-05, bề rộng Preview 812 ≠ 334 ở LAN-T1-09), ĐỎ-thiếu-golden 2 (LAN-T1-10 — PNG chưa tồn tại, sinh ở PR feat theo §5.2); KHÔNG ca nào đỏ vì lỗi file test. Suite toàn bộ: +575 −17, cả 17 đỏ đều là ca LAN-T1 của file mới — suite cũ 570 ca xanh nguyên, gồm hai file test khóa jigsaw và golden `jigsaw_play_dark.png` không đổi byte. flutter analyze trên file test + stub + painter: sạch. Mutant tại chỗ (§12): trigger → `W > H` làm LAN-T1-02 (unit) ĐỎ (LAN-T1-01 unit vẫn xanh vì 5 bề mặt ghim đều W>H — mutant chỉ lộ ở bảng biên, đúng ca gác nó); trayRect ngang-B → dạng dọc làm LAN-T1-01 (unit) ĐỎ; cả hai mutant đã trả nguyên văn, jigsaw_layout.dart về đúng sha256 04a04e3d…. tests.lock cộng 1 dòng cho file test mới (dòng 29, sha256 4bd7604c…), verify_tests_lock OK; 2 dòng golden của §5.2 CHƯA cộng — PNG chưa tồn tại trên nhánh test, cộng ở PR feat khi sinh PNG (cổng §8 kiểm ở feat).
- LAND-1 PR test vòng sửa theo verdict Opus-qua-API 7635988324 (12/12/2026): verdict PR #125 (test LAND-1) head e2ecdf4 — phần đạt xác nhận stub jigsaw_layout.dart khớp §2.3/I4, các ca 01–07/09/10 cài đúng số của §4, hồ sơ đỏ/xanh 22 = 5 + 15 + 2 + 0 khớp, mutant §4 bị bắt ở mọi ca trừ một; CHỈNH đúng 1 mục C1, áp NGUYÊN VĂN khối Cũ → Mới theo §12 (khối "Cũ" khớp đúng một vị trí trước khi thay). C1: LAN-T1-08 thiếu assert "hình học dọc" sau khi xoay về 390×844 — test cũ chỉ assert ván + offset 668, nhưng 668 cũng là max hợp lệ của layout ngang 844×334 nên mutant "feat kẹt ở hình học ngang sau lần xoay thứ hai" sống sót → bổ sung assert `painter.layout == jigsawLayoutFor(Size(390, 788), 3)` và `layout.sideTray isFalse` ngay sau khi xoay về. Chạy lại tại máy: LAN-T1-08 vẫn ĐỎ-đúng-phân-loại (dừng ở assert layout ngang dòng 807, trước khối mới — đỏ vì thiếu feat như trước), 5 ca xanh (LAN-T1-01 unit, LAN-T1-02 unit, LAN-T1-06 ×3) giữ xanh (+5 −1), hồ sơ tổng không đổi 5/15/2/0; flutter analyze file test sạch. Khóa lại hash: tests.lock dòng 29 đổi thành sha256 1bb74a24… của file test mới, verify_tests_lock OK. Verdict cũng chấp nhận dời 2 dòng golden §5.2 sang PR feat (PR feat cộng đúng 2 dòng đó, hash đọc ngược đối chiếu sau tree-sync; ghi rõ "3 mục §5.2 = 1 ở #125 + 2 ở PR feat").
- LAND-1 PR feat (12/12/2026): cài đầy đủ phương án B trên nền head PR test bf4312f. Screen: body đổi thành `SafeArea(child: LayoutBuilder(...))` đúng §2.5 — mỗi build tính MỘT `JigsawLayout` từ `constraints.biggest`, lưu vào State cho pointer machine/tap branch đọc chung, truyền vào painter; hit-test/`_inTray`/`_inBoard`/`_slotCentre` (= slotRect.center)/overlay semantics/Preview chỉ đọc layout (I4); cuộn khay ngang theo §2.4 (điều kiện chuyển giữ nguyên code — distance > 18 hoặc bắt đầu trên nền khay trống; công thức offset theo dy `downTrayScroll + downPos.dy − pos.dy` kẹp [0, layout.maxTrayScroll], dx bỏ qua; dọc giữ công thức dx cũ); offset khay kẹp ngay trong build khi layout đổi (LAN-T1-08); dọc giữ đúng hành vi đã khóa. Painter: paint() đọc layout (trường `layout` do screen truyền; null thì suy `jigsawLayoutFor(size, gridSize)` cho painter dựng trực tiếp), tray bed/slot theo trayRect/slotRect, shouldRepaint thêm layout; stub `jigsaw_layout.dart` KHÔNG đổi một byte (sha256 04a04e3d… — công thức §2 đã đủ từ PR test). Golden: sinh 2 PNG từ feat thật — lưu ý quy trình: chạy `--update-goldens` RIÊNG 2 ca LAN-T1-10 cho ảnh ở trạng thái ảnh-chưa-decode (màu phẳng từng mảnh) trong khi chạy cả file thì cache ảnh đã ấm, ảnh 1px decode kịp → mọi mảnh xanh lá, lệch 5,65% ở ca 844×390; sinh lại bằng `--update-goldens` trên CẢ file (đúng điều kiện CI chạy) cho golden khớp trạng thái decode: `jigsaw_play_landscape.png` 844×390 sha256 6b2bcdd7…, `jigsaw_play_landscape_tablet.png` 1191×711 sha256 3528524a… (bản tablet không đổi giữa hai cách chạy); git status xác nhận chỉ 2 PNG mới trong test/goldens, `jigsaw_play_dark.png` không đổi byte (4cb53791…). tests.lock cộng đúng 2 dòng golden (nhóm golden jigsaw, thứ tự hash địa phương 3528524a…/4cb53791…/6b2bcdd7…) → đủ 3 mục LAND-1, verify_tests_lock OK. Harness: nhánh LAND-1 vào `tool/check_e_step.sh` đúng §8 (file tồn tại, skip, đủ ID LAN-T1-01..10, cấm scroll-view/filter/shader trong jigsaw_play, cấm màu thô trong lib/features, cấm `size.width - 32`/`_screenWidth`/`MediaQuery.sizeOf` trong jigsaw_play, tests.lock đủ 3 mục, cấm giá cứng) → `check_e_step: OK for LAND-1`; `tool/evaluate.sh` cộng dòng LAND-1 vào precheck_s4 sau WORDS-1; MUSE_STEPS.md thêm mục LAND-1 (hàng đợi: LAND-1 → UI-4, mode select + trần cache giữ nguyên vị trí). Kiểm chứng: file LAN-T1 22/22 XANH; suite toàn bộ 580/580 XANH (558 cũ + 22 mới, gồm 2 file test khóa jigsaw và golden dọc); flutter analyze toàn repo sạch. Mutant §12 trên feat: (i) đảo dấu công thức offset §2.4 → LAN-T1-03 ×2 + LAN-T1-04 ×2 ĐỎ cả 4; (ii) bỏ kẹp offset trong build → LAN-T1-08 ĐỎ đúng chữ ký (offset 716 thay vì 668); (iii) painter tự tính lại công thức cũ `size.width - 32` bỏ qua layout → LAN-T1-01 widget VẪN XANH (assert của ca đọc đối tượng layout + rect node overlay, không đọc pixel đã vẽ — ghi nhận trung thực: lớp lỗi fork-hình-học-trong-paint do golden gác) và LAN-T1-10 ĐỎ cả 2 golden; cả ba mutant đã hoàn nguyên, screen về sha256 7a99fd52…, painter về sha256 c373d77b…, chạy lại sau hoàn nguyên 79/79 xanh (LAN-T1 + 2 file khóa jigsaw + golden Tối). File đã sửa: screen sha256 7a99fd52…, painter sha256 c373d77b…. Còn lại của bước: Paul áp dòng ci.yml LAND-1 trên nhánh feat; ma trận giả lập §6.1 + nghiệm thu A23 §6.2 + bước 9 sau merge.
- LAND-1 PR feat vòng sửa theo verdict Opus-qua-API 7638351858 (12/12/2026): verdict PR #126 (feat LAND-1) head 5a321b0 — phần đạt xác nhận §2.5 (SafeArea+LayoutBuilder, constraints.biggest, không còn MediaQuery.sizeOf/_screenWidth/size.width - 32), §2.4 (điều kiện chuyển cuộn giữ nguyên code, offset ngang theo dy, dx bỏ qua), kẹp offset trong build (LAN-T1-08), nhánh dọc không đổi (golden dọc không đổi byte), shouldRepaint có layout; CHỈNH đúng 1 mục gồm 5 khối (1a–1e), áp NGUYÊN VĂN cả 5 theo §12 (mỗi khối "Cũ" khớp đúng một vị trí trong jigsaw_board_painter.dart trước khi thay). Mục CHỈNH 1 (I4): painter còn gốc tọa độ bàn riêng — lưới/mảnh đã đặt/viền hint/viền chọn tính bằng hằng tĩnh boardLeft và top ngầm định 0, trong khi screen đọc layout.boardRect; hiện trùng số vì boardRect luôn (16, 0) nhưng là "hai bản số học" I4 cấm. Sửa: 1a bỏ biến cục bộ boardSide ở đầu paint() (sau 1b không còn chỗ dùng); 1b lưới, 1c mảnh đã đặt, 1d viền hint, 1e viền chọn đều đổi sang đọc boardRect (left/top/right/bottom). Dạng chữ: verdict viết boardRect trần — trong file thật paint() đã có sẵn `final boardRect = layout.boardRect;` ngay dưới dòng layout nên dạng trần biên dịch được và chính là layout.boardRect (cùng đối tượng), không cần đổi thành layout.boardRect; nội dung hình học đúng nguyên văn verdict. Giữ nguyên các hằng tĩnh công khai boardLeft/trayGap/trayHeight như verdict dặn. Kiểm chứng sau sửa: flutter analyze (file painter + toàn repo) sạch, không unused; file test LAND-1 22/22 XANH; suite toàn bộ 580/580 XANH; cả 3 golden jigsaw GIỮ NGUYÊN hash (jigsaw_play_dark.png 4cb53791…, jigsaw_play_landscape.png 6b2bcdd7…, jigsaw_play_landscape_tablet.png 3528524a… — khớp tests.lock, không đổi một byte như verdict dự đoán vì giá trị hình học trùng hệ); verify_tests_lock OK; check_e_step.sh LAND-1 OK. Painter mới sha256 6c241455…. Chờ Opus soát lại head mới của PR #126.
- SAVE-1 PR test (12/12/2026): 3 file test mới theo contract §4/§5.1 — `test/data/in_progress_dao_test.dart` (SAV1-T1-01, 05, 06, 07, 11), `test/features/jigsaw_play/jigsaw_restore_test.dart` (SAV1-T1-02, 03, 04, 08, 09, 10, 12, 13), `test/features/mode_select/mode_select_continue_golden_test.dart` (SAV1-G-01/02, golden popup §5.1 — dữ kiện ghim: a1p1, grid 3, 3 mảnh đúng ô, % = 33, textScale 1.0, bề mặt 390×844). Kèm stub feat tối thiểu (§12 mục 3): bảng drift `in_progress` + `schemaVersion` 2 + MigrationStrategy đúng cơ chế §2.8 trong app_database.dart (+ .g.dart chạy lại build_runner), `InProgressSave` + 5 chữ ký DAO + hàm `inProgressPercent` trong progress_dao.dart (chỉ chữ ký, thân ném UnimplementedError), hai tham số tùy chọn `initialSave`/`progressDao` trên JigsawPlayScreen (nhận và lưu, chưa đọc), widget stub `ContinueGameDialog` ở mode_select (build ném UnimplementedError). Sửa khóa có kiểm soát: UNIT-DB-15 schemaVersion 1 → 2 (đúng một literal + tên ca, §2.8) — hash app_database_test.dart khóa lại. Kết quả tại máy: 15 ca mới — XANH 1 (SAV1-T1-07 migration: file v1 dựng bằng SQL thô qua QueryExecutorUser schemaVersion 1 + DDL hằng chép từ app_database.g.dart của main trước SAVE-1, sha nguồn 2ef23f16…, PRAGMA user_version = 1 kiểm ở tiền đề; xanh vì cơ chế §2.8 được ghim nguyên văn và stub đã mang — tiền lệ stub LAND-1), ĐỎ-thiếu-feat 12 (mọi ca hành vi dừng ở UnimplementedError của stub DAO/dialog hoặc assert khôi phục: T1-02 đỏ ở assert trayOrder — bàn tươi Random(42) thay vì thứ tự đã lưu), ĐỎ-thiếu-golden 2 (SAV1-G-01/02 — PNG chưa tồn tại, sinh ở PR feat theo §5.2 như tiền lệ LAND-1; tests.lock CHƯA cộng 2 dòng golden, cộng ở PR feat); lỗi file test 0 sau khi sửa một bẫy thật: tạo thư mục tạm bằng dart:io await trong thân testWidgets làm treo ca (vùng FakeAsync) — đã đổi mọi DB phụ sang file trong thư mục setUp. Toàn suite: +581 −14, cả 14 đỏ đều thuộc danh sách trên — suite cũ 580 ca xanh nguyên (gồm UNIT-DB-15 đã sửa). flutter analyze toàn repo sạch; verify_tests_lock OK (94 → 97 dòng: +3 file test, 1 hash cập nhật). Mutant tại chỗ (§12 mục 2) bằng bản cài DAO tạm (không commit, đã hoàn nguyên byte — progress_dao.dart về đúng bản stub đã format, sha256 5af3c705…): bản cài đúng cho 5/5 ca tầng DAO XANH (chứng minh test không đỏ-vì-lỗi); mutant đọc-bỏ-qua-grid → SAV1-T1-01 ĐỎ đúng assert đọc (P, 4) phải rỗng; mutant %-đếm-mọi-mảnh-đã-đặt → SAV1-T1-11 ĐỎ 33 ≠ 11 đúng chữ ký contract. Hai cách đọc contract đã ghim trong header file restore và báo ở PR: (1) SAV1-T1-10 viết theo chữ §4 — popup hiện cho bản lưu của puzzle kể cả khi chip đang chọn grid khác, Continue vào grid CỦA BẢN LƯU (mutant §4 chỉ có nghĩa ở kịch bản này; §2.3 đọc hẹp hơn theo grid đã xác nhận — chờ Opus/Paul phân xử trước feat); (2) Δ của SAV1-T1-09 đo bằng Stopwatch phía test bắt đầu ngay sau pump khôi phục (điểm decode), đọc ngay trước nước đi kích hoạt. Chờ Opus soát + Paul duyệt PR test; PR feat cộng 2 dòng golden §5.1 + nhánh check_e_step.sh SAVE-1 + dòng ci.yml (Paul áp qua web UI như lệ).
- SAVE-1 PR test vòng sửa theo verdict Opus-qua-API 7647646299 + 7647704446 (12/12/2026): verdict PR #128 (test SAVE-1) CHỈNH phần 1 (phân xử + DAO) và phần 2 (restore + golden), áp theo §12 (mỗi khối "Cũ" khớp đúng một vị trí trước khi thay; hai lượt verdict bị cắt nên phần 1 có verdict-1b và phần 2 có verdict-2b nối tiếp). PHẦN 1: Mục 1 — phân xử §2.3 THẮNG §4: contract §4 viết lại SAV1-T1-10 theo quy tắc (asset.id, G) bốn phần (a)–(d) và test T1-10 viết lại khớp (mỗi phần DB file mới; P=a1p1, Q=a1p2, G1=3, G2=6; header file đổi sang cách đọc §2.3); Mục 2 — §4 T1-08 ghim chip đúng grid ở lần vào thứ hai + test giữ nguyên hành vi (chip mặc định 3 = grid đã lưu); Mục 3 — T1-06 viết lại fixture (bản mới nhất animals_1_01@3/_t3 KHÔNG trùng image_id lớn nhất, KHÔNG phải dòng chèn cuối, KHÔNG grid lớn nhất + đóng–mở lại DB trước assert); Mục 4 — §4 T1-07 thay toàn bộ theo verdict-1b (đọc PRAGMA user_version qua customSelect sau ít nhất một query, thêm lượt mở lại, điền commit 3ac621159c8aad0236585d398ed5436dba559d2f + sha256 nguồn DDL 2ef23f16… đã đối chiếu bằng git show) và test T1-07 sửa 4a/4b/4c (bỏ expect(db.schemaVersion) xanh rỗng, KHÔNG dùng raw.ensureOpen sau khi app đã mở); Mục 5 — T1-11 thêm fixture fiveHome 5/9 (floor 55) + §4 thêm mutant "làm tròn gần nhất → 56". PHẦN 2: Mục 2 T1-04 (unmount toàn cây trước khi đóng DB + assert điểm ghi dispose), Mục 3 T1-08 (unmount trước khi đóng vDb mỗi vòng), Mục 4 T1-02 (đếm nút khay thật bằng find.semantics.byLabel + findsExactly(7), bỏ biến đếm vòng lặp), Mục 5 T1-10 (khoanh tên/%/nút vào trong ContinueGameDialog bằng find.descendant + thêm đóng bằng handlePopRoute — đã gộp vào bản T1-10 mới), Mục 6 T1-09 (pump() → _pumpReal trước khi đọc captured), Mục 7 golden A→D theo verdict-2b (chọn asset theo id a1p1 bằng firstWhere, một MemoryImage dùng chung + precacheImage trong runAsync + pumpAndSettle, RepaintBoundary key sav1-golden-root chụp cả bề mặt 390×844, ghim textScaleFactorTestValue 1.0). **Mục 1 phần 2 (T1-13 kéo ô 0) KHÔNG áp nguyên văn — dừng và báo:** tiền đề của verdict ("đặt mảnh xong khay lọc visible, pieceB về ô 0") ngược với code thật đã khóa: painter + overlay + hit-test đều dùng ô ỔN ĐỊNH theo indexOf của hoán vị đầy đủ (painter ghi rõ "stable tray slots", E3 quyết định 3.4; visible() chỉ dùng cho hint) — kiểm chứng thực nghiệm: bản cũ (ô 1) kéo đặt được pieceB rồi đỏ ở UnimplementedError của stub DAO như baseline, bản ô 0 đỏ SAI ở assert isPlaced. Phòng giữ ô 1, chỉ nhận phần assert isHome(pieceB) thêm của verdict (không phụ thuộc tiền đề sai) và ghi chú trong test — chờ James chính/Opus phân xử lại. Điều kiện UNIT-DB-15: diff app_database_test.dart chỉ gồm các dòng chứa số phiên bản (2 dòng comment ghi 1 → 2, tên ca, đúng một expect đổi literal 1 → 2; không thêm/bớt expect) — đạt. Kiểm chứng §12 phụ của verdict phần 1: Board.toMap() thật có dạng {'gridSize':…, 'placed': {'<id>': [row, col]}} — giả định của _placedMap khớp. Kiểm chứng tại máy: dart format 3 file (1 changed), flutter analyze toàn repo sạch; 3 file test mới +1 −14 (XANH 1: T1-07 với cách kiểm mới; ĐỎ-thiếu-feat 12 dừng ở UnimplementedError stub/assert khôi phục đúng chữ ký baseline — T1-09 StateError "No element" và T1-02 assert trayOrder đã đối chiếu baseline giữ nguyên; ĐỎ-thiếu-golden 2: stub dialog ném trong pumpWidget + PNG chưa có); toàn suite +581 −14 — cả 14 đỏ thuộc danh sách SAV1, suite cũ 580 xanh nguyên. Mutant §12 bằng bản cài DAO tạm (không commit, hoàn nguyên byte — progress_dao.dart về sha256 5af3c705…): bản cài đúng → 5/5 ca DAO XANH (gồm T1-06 fixture mới, T1-07 kiểm mới, T1-11 fixture mới); mutant latest-theo-image_id → T1-06 ĐỎ (Expected animals_1_01, Actual animals_1_02); mutant làm-tròn-gần-nhất → T1-11 ĐỎ (Expected 55, Actual 56). Khóa lại hash: tests.lock cập nhật 3 dòng (in_progress_dao_test.dart 13207733…, jigsaw_restore_test.dart a2ac51f8…, mode_select_continue_golden_test.dart 439f6af6…), verify_tests_lock OK; contract KHÔNG nằm trong tests.lock nên không khóa ở đó — SAVE-1.md mới sha256 a70b73f5…, 1000 dòng. Chờ Opus soát lại head mới của PR #128 (kèm phân xử lại Mục 1 phần 2) + Paul duyệt.
- SAVE-1 PR test vòng sửa 2 theo verdict soát lại (12/12/2026): Opus RÚT Mục 1 phần 2 (T1-13) — bằng chứng painter ô khay ổn định theo indexOf (E3/3.4) đúng như phòng nêu; giữ ô 1 + assert isHome(pieceB). T1-06 sửa tiếp theo verdict soát lại: bản mới nhất đổi thành animals_1_02@3/_t3 đặt ở hàng chèn GIỮA (không đầu/cuối, không cực image_id/grid) để bắt cả mutant quên ORDER BY. Kiểm thực nghiệm theo đúng đơn Opus: bản cài DAO tạm đúng → 5/5 ca DAO xanh (gồm T1-06 mới); mutant bỏ orderBy ở latestInProgress → T1-06 ĐỎ đúng assert (Expected animals_1_02, Actual animals_1_01); stub hoàn nguyên byte (progress_dao.dart sha256 5af3c705…). tests.lock cập nhật dòng in_progress_dao_test.dart → d05bf1b7…, verify_tests_lock OK. Chờ Opus xác nhận chót + Paul duyệt PR #128.
- SAVE-1 PR feat (12/12/2026): cài feat thật trên nền PR test #128 — DAO ván dở thật trong progress_dao.dart (upsert nguyên tử một hàng, đọc theo (image_id, grid_size), latestInProgress theo updated_at giảm dần, xóa đúng khóa, inProgressPercent theo §2.6); màn chơi khôi phục từ initialSave ở initState, điểm ghi §2.2 qua chuỗi tuần tự duy nhất (theo nước đi + pause + dispose, cờ chặn ghi sau hoàn thành từ _fireCompleted, ván rỗng thành lệnh xóa OP-7(a)), offset đồng hồ cộng dồn OP-2(a); app.dart hỏi bản lưu theo (asset.id, grid đã xác nhận) §2.3 + popup ContinueGameDialog (lib/features/mode_select/continue_game_dialog.dart) + xóa bản lưu khi solved ở khối try riêng; golden §5.1 sinh từ feat thật (mode_select_continue.png + mode_select_continue_dark.png, tests.lock cộng 2 dòng golden). Vòng sửa test đã khóa theo verdict Opus-qua-API 7648733897 (sửa cơ học có kiểm soát trong cùng chồng, khóa lại hash): (1) T1-02 đếm node khay bằng find.bySemanticsLabel (đếm cả ô ngoài khung) + assert canh cây semantics có node trong khung; (2) _placeViaSemantics cuộn node khay vào trọn khung bằng cử chỉ kéo thật trên vùng khay trước khi tap (luật LAND-1) + assert canh (cuộn không đặt nhầm mảnh, selectedPieceId/isPlaced sau tap, cuộn về đầu + _trayScroll = 0 sau nước đi); (3) _pumpApp bọc MyApp trong KeyedSubtree(UniqueKey) để mỗi phần của T1-10 là cold start thật trên cùng DB + assert JigsawPlayScreen vắng mặt sau bơm. NGOÀI verdict, một sửa cơ học nữa đã kiểm chứng thực nghiệm: T1-12 nửa sau chèn sự kiện AppLifecycleState.resumed trước khi đặt mảnh — binding còn ở trạng thái paused do nửa đầu ca gửi, màn chơi (đúng thiết kế) không nhận tap khi app nền; thiếu sự kiện này ca đỏ SAI ở assert selectedPieceId (Expected 3, Actual null), chèn vào thì xanh và mọi assert hành vi giữ nguyên. Kiểm chứng tại máy: 3 file SAVE-1 15/15 xanh; toàn suite 595/595; flutter analyze sạch; verify_tests_lock OK; cổng check_e_step.sh SAVE-1 OK (nhánh mới cùng khuôn LAND-1 + dòng trong evaluate.sh + mục MUSE_STEPS). Mutant §12 trên feat thật (hoàn nguyên byte sau mỗi mutant, sha256 khớp trước/sau): (a) latestInProgress bỏ orderBy → T1-06 ĐỎ (Expected animals_1_02, Actual animals_1_01); (b) vô hiệu điểm ghi khi pause → T1-13 ĐỎ ở nửa sau (elapsed_ms đứng ở 515, không qua 715); (c) bỏ cờ chặn ghi sau hoàn thành trong _enqueueSavePoint → T1-04 ĐỎ (bản lưu sống lại: Expected null, Actual InProgressSave). Đối chiếu §9 bằng hash: mọi file test .dart + 2 golden khớp dòng tests.lock hiện tại; file duy nhất khác khóa của nhánh test là jigsaw_restore_test.dart (a2ac51f8… → 244c7109…) do verdict 7648733897 + sửa resumed ở T1-12 nêu trên; tests.lock khác ở đúng dòng restore đó + 2 dòng golden mới cộng. Chờ Opus soát PR feat + Paul duyệt + áp dòng ci.yml SAVE-1; ma trận §6.1 + nghiệm thu A23 §6.2 sau merge.
- SAVE-1 PR feat vòng sửa theo verdict Opus-qua-API phần 1 (CHỈNH C1–C4) + phần 2 comment 7648951912 (OK kèm phân xử ràng buộc) (12/12/2026): PHÂN XỬ C1 — phần ROUTING của C1 phần 1 BỊ RÚT theo phần 2 §C.1 (test đã khóa thắng: T1-08 giữ routing popup hiện với bản lưu hỏng, Continue trao tầng khôi phục §2.5 loại bỏ) — app.dart KHÔNG chèn kiểm chéo tryDecodeInProgressSave trước popup, luồng đọc → popup giữ nguyên từng dòng, khối try/catch đọc lỗi giữ nguyên. Đã áp: (C2) cờ `_jigsawStartInFlight` mức file + bọc toàn bộ thân `_startJigsaw` bằng try/finally đúng nguyên văn verdict phần 1 (chặn mở trùng qua khe async của truy vấn DB + showDialog); (C3) tiêu đề popup đổi thành `asset.title.isNotEmpty ? asset.title : asset.theme` đúng quy tắc CompletionScreen. (C4, có điều kiện §C.4) progress_dao.dart: thêm `_validSaveFromRow` + viết lại `allInProgress`/`latestInProgress` theo nguyên văn Mục 2 phần 1 (bỏ qua hàng hỏng ở hai bề mặt TỔNG HỢP, khóa phụ tất định (imageId, gridSize) khi hòa updatedAt) — CHỈ hai hàm này; `inProgressFor` (lối tra cứu từng puzzle dẫn popup) giữ nguyên byte (vẫn `_saveFromRow` trần, ném khi JSON hỏng như trước). Một lệch dạng chữ duy nhất, giữ nguyên ngữ nghĩa: thân allInProgress dùng phần tử null-aware `?_validSaveFromRow(row)` thay cho `if (... case final save?) save` của verdict vì dạng verdict dính lint info use_null_aware_elements của SDK tại máy — analyze phải sạch theo điều kiện soát. (Phần 2 §C.2) `inProgressPercent` thành hàm TOÀN TRỊ: gridSize thiếu/không phải int/≤ 0 → 0; placed không phải Map → 0; khóa không parse được bằng int.tryParse → 0; giá trị ô không phải List/độ dài ≠ 2/phần tử không phải int → coi như không ở nhà (bỏ qua, không ném); kết quả kẹp [0, 100]; map hợp lệ giữ đúng công thức §2.6 (floor, isHome theo id ~/ g, id % g). Kiểm chứng tại máy: flutter analyze toàn repo sạch; 3 file SAVE-1 15/15 xanh; toàn suite 595/595 xanh (C4 đổi hành vi latest/all chỉ với hàng hỏng — fixture khóa đều hợp lệ nên kết quả giữ nguyên như verdict phần 2 dự đoán). Mutant §12 bổ sung theo điều kiện phần 2 §A (hoàn nguyên byte sau mỗi mutant — jigsaw_play_screen.dart về đúng sha256 f5c93659… trước/sau, chạy lại file restore 8/8 xanh sau hoàn nguyên), cộng với 3 mutant vòng feat trước (latest bỏ orderBy → T1-06 ĐỎ; vô hiệu điểm ghi pause → T1-13 ĐỎ; bỏ cờ chặn ghi sau hoàn thành → T1-04 ĐỎ) thành 5: (iv) vô hiệu điểm gọi enqueue ở nhánh ĐẶT mảnh trong `_resolvePlacement` → 4 ca ĐỎ: SAV1-T1-03 (assert "the save holds the restored pieces AND the new one": placed thiếu mảnh '2' vừa đặt — Expected {0,1,2}, Actual {0,1}), T1-09, T1-12, T1-13; (v) vô hiệu điểm gọi enqueue ở nhánh GỠ mảnh (UnplacePiece trong `_onPointerEnd`) → đúng 1 ca ĐỎ: SAV1-T1-12 ở assert đọc lại bản lưu sau khi gỡ mảnh duy nhất (jigsaw_restore_test.dart:1049 — Expected null, Actual InProgressSave còn nguyên). Hash mới: app.dart 3643b8e9…, progress_dao.dart 3cc0df06…; tests.lock KHÔNG đổi (41ffe544… — vòng này không file test nào đổi, diff test/ vẫn rỗng). NỢ GHI SỔ (không chặn PR, theo verdict phần 2 §A + §C.5): (1) khe đua lý thuyết giữa chuỗi ghi của màn chơi và lệnh xóa-khi-giải của app.dart — một lần ghi của nước N−1 còn tồn trong _saveChain khi lệnh xóa của app đã phát có thể làm bản lưu sống lại; hướng xử lý sau: nối lệnh xóa-khi-giải vào cùng _saveChain (để bước sau vì có thể đụng các ca đếm lời gọi deleteInProgress); (2) nợ test tính toàn trị của inProgressPercent (gridSize = 0 / sai kiểu / khóa hỏng / ô sai hình chưa có ca khóa) — muốn thêm phải đi qua nhánh test và tái khóa theo §9, không chèn ở feat. Chờ Opus soát lại head mới của PR #129 + Paul duyệt.
- UI-4 PR test (12/12/2026): 2 file test mới theo contract §4 — `test/features/theme_select/shelf_continue_test.dart` (UI4-T1-01..12; T1-06/08/10 mỗi ID có phần unit + widget nên file có 15 mục chạy) + `test/data/solved_at_dao_test.dart` (UI4-T1-13). Kèm stub feat tối thiểu (§12 mục 3): `ProgressDao.solvedAts()` (thân ném UnimplementedError), `PuzzleCardViewModel` + 2 trường tùy chọn `inProgressPercent`/`solvedAt` + `computePuzzleCards` + 2 tham số tùy chọn mặc định rỗng + `formatSolvedDate` (puzzle_progress.dart), `ContinueCardViewModel`/`ContinueProgressProvider`/`computeContinueCard`/`AssetContinueProgressProvider` (theme_progress.dart — provider RIÊNG, ThemeProgressProvider không thêm method theo §1.2), 2 tham số tùy chọn trên ThemeSelectScreen (nhận, chưa đọc — màn render y hệt hiện tại), `MyApp.continueProvider` nối dây production mặc định + onContinueSelected stub ném (app.dart, theo tiền lệ themeProvider). Sửa khóa có kiểm soát theo §1.4/§2.2: WID-TS-01b trong theme_select_test.dart — assert mặt thẻ `find.text('1 solved')` → `find.text('1 of 10')` (D4 thay dòng solved trên mặt thẻ; nhãn semantics "Animals theme, 1 solved" giữ nguyên, không sửa) — ca này ĐỎ-đúng-danh-sách ở PR test, xanh ở feat (§9). Golden §5.1: T1-12 chỉ khai báo + khóa TÊN file (theme_select_continue.png + _dark) — PNG sinh ở PR feat từ code thật theo §5.2; tests.lock CHƯA cộng 2 dòng golden (cộng ở feat như tiền lệ SAVE-1/LAND-1, vì verify_tests_lock yêu cầu file tồn tại). Kết quả tại máy: 16 mục mới — XANH 1 (nửa unit của T1-06: computeThemeViewModel là code thật không đổi, ca ghim đầu vào D4 solvedCount 19/puzzleCount 25 trên fixture 13 L1 + 12 L2), ĐỎ-đúng-thiết-kế 15 (stub ném UnimplementedError: T1-01, T1-02, T1-13, nửa unit T1-03, assert đầu T1-11; thẻ/nhãn/badge/mộc/D4 chưa render: T1-03 widget, T1-04, T1-05, T1-06 widget, T1-07, T1-08a/b, T1-09, T1-10 unit — Expected 6/Actual null vì stub bỏ qua saves — và T1-10 widget; T1-12 đỏ vì PNG chưa tồn tại "Could not be compared against non-existent file"). Toàn suite: 611 mục, 595 xanh, 16 đỏ — đúng 15 ca UI-4 trên + WID-TS-01b; suite cũ 594/595 xanh (ca còn lại là WID-TS-01b đỏ theo danh sách §1.4). flutter analyze toàn repo sạch; verify_tests_lock OK (99 → 101 dòng: +2 file test, 1 hash cập nhật của theme_select_test.dart). Kiểm §12 mục 2 bằng bản cài tạm (KHÔNG commit, đã hoàn nguyên): cài đúng computeContinueCard/formatSolvedDate/solvedAts/nối badge → 4 ca unit T1-01, T1-02, T1-10-unit, T1-13 XANH cả 4 (test không đỏ-vì-lỗi); mutant %-đếm-mảnh-đã-đặt → T1-01 ĐỎ đúng chữ ký (Expected 12, Actual 18). BA ĐIỂM PHẢI BÁO (không tự chế biến): (1) LỆCH §4↔§2 — T1-06 nói "tìm fill/track bằng Key ghim ở §2" nhưng §2 không ghim Key nào (grep toàn contract: chữ "Key" chỉ ở chính dòng T1-06); ca định vị fill/track bằng MÀU TOKEN progressFill/progressTrack (§0.1.4 đã ghim) — đã ghi trong header file test. (2) HAI LỖ HỔNG §1.4 lộ bằng code thật: completion_flow_test.dart:324 (INT-CS-03) + word_completion_flow_test.dart:269 (INT-WP-03) cùng assert `find.text('1 solved')` trên thẻ theme sau restart — cùng dòng chữ D4 thay; puzzle_select_test.dart:176 assert `find.byIcon(Icons.check_circle)` cho tile solved — §2.3 thay bằng dấu mộc. Cả ba XANH ở PR test (code cũ), sẽ ĐỎ ở feat nếu §1.4 không mở rộng phạm vi sửa có kiểm soát trước feat — phòng KHÔNG tự sửa (ngoài danh sách §1.4 đã chốt). (3) T1-04 dùng DB file theo lệ S1-02 (header file test đã ghi) thay chữ "in-memory" lỏng của §4. Grep §1.4 đã chạy và ghi ở header file shelf: saveInProgress|InProgressSave|initialSave trên mọi file khóa chỉ trúng in_progress_dao_test + jigsaw_restore_test (không file nào dựng puzzle select) — khẳng định §1.4 đúng; fake PuzzleProgressProvider ở puzzle_select_test + masterpiece_card_test không bị đụng vì thiết kế không thêm method vào interface. Chờ Opus soát + Paul duyệt PR test; PR feat cộng 2 dòng golden §5.1 + nhánh check_e_step.sh UI-4 + dòng ci.yml (Paul áp qua web UI như lệ).
- UI-4 PR test — vòng sửa theo verdict Opus API (12/12/2026, comment 7651843528): áp đủ 4 verdict (phần 1, phần 2 + phân xử §1.4, gói bổ sung 2b, gói bổ sung 3), mọi khối Cũ → Mới exact-match đúng 1 vị trí và kiểm chứng bằng diff. PHÂN XỬ §1.4: grep điều kiện `solved')|Icons.check_circle` trên test/ + integration_test/ đối chiếu từng hit — đúng 3 ca trong nghĩa §1.4 (completion_flow:324 INT-CS-03, word_completion_flow:269 INT-WP-03, puzzle_select:176 trong WID-PS-03); các hit còn lại KHÔNG phải ca §1.4: nhãn semantics "… solved" (D4/§2.3 giữ nguyên — gồm cả các hit trong chính file shelf mới), chữ header puzzle select "N of M solved" (không đổi), dòng puzzle_select:189 findsNothing nằm trong CÙNG ca WID-PS-03 (tile solved+locked, lock thắng — assert vắng check_circle vẫn đúng sau feat), nên đi tiếp phần A. Đã áp: verdict-1 C1 (hòa T1-01 chạy cả hai thứ tự danh sách + bản thắng imageId ở grid LỚN hơn 4 — bắt mutant last-wins và mutant đảo khóa), C2 (T1-04 assert khay nguyên văn [8..0] + n0=9/n1=8), C3 (T1-04 handle.dispose qua addTearDown), C4 (T1-03a regex ^Continue\b); verdict-2 A1 (contract §1.4 cộng đoạn Mở rộng — sửa ở worktree ui4-contract, contract KHÔNG vào tests.lock; sha256 contract sau vòng này dc8abd40…), A2/A3 (INT-CS-03/INT-WP-03: assert nhãn semantics "… theme, 1 solved" + textContaining ^1 of \d+$), A4 (WID-PS-03: find.text('PF') findsOneWidget + check_circle findsNothing; dòng gốc đúng findsOneWidget như Cũ của verdict), C1-contract (§4 T1-06 ghim Key track/fill theme-progress-track/fill-<themeId>), C2 (T1-06 widget dùng Key thay định vị bằng màu + sửa comment header file shelf), C3-contract (§4 T1-04/T1-11 sửa chữ in-memory → DB thật NativeDatabase file tạm khuôn S1-02), C4 (T1-05 cộng walk cây semantics đếm node chứa 'Red Fox' == 1); verdict-2b C5 (T1-11 DateTime.utc → local noon DateTime(2025,3,5,12)/(2025,9,20,12) — các DateTime.utc còn lại trong file thuộc T1-06-unit/T1-08b/T1-09/T1-10-widget, verdict-3 xác nhận không đổi; T1-13 KHÔNG sửa theo quy tắc C6 — so millisecondsSinceEpoch); verdict-3 C7 (T1-09 isSealDisc chấp nhận Container|DecoratedBox; plainShape đọc qua descendant Card matchRoot), C8 (fixture T1-10 unit đảo thứ tự + grid: bản MỚI hơn grid 3 liệt kê TRƯỚC, bản cũ grid 4 liệt kê SAU — kỳ vọng 11; đã kiểm hai giả định của verdict trong file thật: _t2=1764320400000 > _t1=1764316800000 ✓, làm tròn 1/9→11 theo cả floor lẫn round ✓). Sau áp: dart format 4 file test đã sửa (chỉ chuẩn hóa vùng vừa sửa, gồm căn lề khối A4), khóa lại hash 4 file vào tests.lock (shelf_continue c2bc096e…, completion_flow aaa942d7…, word_completion_flow 37effd71…, puzzle_select 4d641e1b…), verify_tests_lock OK, flutter analyze sạch. Chạy lại 6 file liên quan (machine reporter): 42 ca, 23 xanh, 19 ĐỎ — khớp đúng danh sách đỏ kỳ vọng mới: 15 ca UI-4 thiết kế (T1-01..05, T1-06-widget, T1-07, T1-08a/b, T1-09, T1-10-unit, T1-10-widget, T1-11, T1-12, T1-13 — riêng T1-06-unit XANH vì computeThemeViewModel là code thật có sẵn, đầu vào D4 đã đúng) + WID-TS-01b + 3 ca mở rộng §1.4 (INT-CS-03, INT-WP-03, WID-PS-03). Lý do đỏ đã kiểm mẫu: T1-01 đỏ UnimplementedError của stub computeContinueCard; T1-10-unit đỏ Expected 11 / Actual null (fixture C8 chạy thật, stub chưa trả badge). Không ca nào lệch danh sách. Chờ Opus soát lại + Paul duyệt PR test #131.
- UI-4 feat (13/12/2026): cài đặt trên nhánh feat/ui-4 từ trạng thái test PR #131 (head 6f1e90f). progress_dao.dart: thêm `solvedAts()` thật (quét bảng progress một lượt, ngày sớm nhất trong hai mode cho từng image, đọc thuần không migration). theme_progress.dart: `computeContinueCard` thật (lọc bản lưu hợp lệ → lọc `accessiblePuzzleIds` → lọc còn trong manifest → updatedAt lớn nhất, hòa (imageId, gridSize) tăng dần; % bằng `inProgressPercent`; KHÔNG lọc theo solved) + `AssetContinueProgressProvider` thật (tập truy cập = hợp `accessiblePuzzleIds` theo từng theme trong catalog, cùng đầu vào entitlement/config như puzzle select). puzzle_progress.dart: `computePuzzleCards` điền `inProgressPercent` (bản lưu mới nhất của chính puzzle, hòa gridSize tăng dần) + `solvedAt` từ tham số `solvedAts`; provider production nạp thêm `allInProgress()` + `solvedAts()` (không thêm method vào interface nào); `formatSolvedDate` thuần "d MMM yyyy" bảng tháng cố định, không thêm intl. theme_select_screen.dart: skin folio cho thẻ theme (viền token `edge`) + widget D4 (track/fill token progressTrack/progressFill, Key ghim `theme-progress-track-<themeId>`/`theme-progress-fill-<themeId>`, số "<solved> of <count>" ngoài fill, thay dòng "<n> solved" trên mặt thẻ, nhãn semantics giữ nguyên) + thẻ Continue đầu Shelf (thumbnail 600 + tên + % chữ lớn, đúng một node semantics "Continue, {title}, {percent} percent"; provider/callback null → màn y hệt hiện tại trừ skin/D4). puzzle_select_screen.dart: tuyến sáng dần — tile solved sáng đầy đủ + dấu mộc PF (DecoratedBox đĩa `disc` + vòng `tertiaryFox` + monogram, thay `Icons.check_circle`; dùng DecoratedBox trần vì Container có decoration sinh hai element khớp predicate của UI4-T1-09) + ngày solved ở dải dưới tile; tile chưa solved mờ dưới lớp phủ token surface 0,45 + khung viền `edge` (masterpiece giữ viền primary 2px mọi trạng thái); badge % trên tile có ván dở (không locked, chưa solved) + hậu tố nhãn ", in progress, <percent> percent". app.dart: `onContinueSelected` thật qua `_openContinue` (tra asset theo imageId từ cùng loader, ĐỌC LẠI `inProgressFor` lúc chạm — null thì ván mới cùng (asset, grid), hỏng-đọc thì xóa theo lệ §2.5 của `_startJigsaw` — đẩy thẳng `_playScreen` với initialSave, logPuzzleStart tại điểm điều hướng, pop về thì `_reloadThemes()`). Cổng: nhánh UI-4 trong tool/check_e_step.sh theo §8 (đếm khai báo: ID 06/08/10 có hai nửa ca theo đúng §4 nên khai báo 2 lần, các ID còn lại 1 lần) + một dòng trong tool/evaluate.sh + mục UI-4 trong harness/MUSE_STEPS.md (hàng đợi: UI-4 xong → cổng UI/UX đóng, kế tiếp UI-3.1); `check_e_step: OK for UI-4`, verify_tests_lock OK. Golden §5.1 sinh từ feat thật bằng `--update-goldens` chạy CẢ FILE cho 5 file golden liên quan: đúng 10 PNG đổi/mới (theme_select 51b7b7b7…, theme_select_dark e1cfa42c…, theme_select_continue 68955166…, theme_select_continue_dark 68955166…, puzzle_select_owned fb61d687…, puzzle_select_owned_dark 493b382a…, puzzle_select_unowned 8a12031f…, puzzle_select_unowned_dark 3ad8efb1…, puzzle_select_masterpiece 7e2baafc…, puzzle_select_masterpiece_dark 804dec1b…), MỌI golden ngoài §5.1 byte y hệt (đã đối chiếu sha256 trước/sau toàn bộ thư mục goldens); tests.lock 101 → 103 dòng (cộng 2 golden mới, cập nhật 8 hash golden). Kiểm §12: flutter analyze sạch (sau khi bọc backtick các doc comment có dấu < >); toàn suite (machine reporter): 688 ca chạy, 685 xanh, 0 skip, 3 ĐỎ — cả 3 đều là khuyết tật của FILE TEST ĐÃ KHÓA đã chứng minh bằng thực nghiệm, không phải lỗi feat: (1) UI4-T1-04 có ba assert không thể thỏa: nhãn 'Animals theme' (fixture entitlement rỗng của chính ca → cổng chạy (0,0) → nhãn thật 'Animals theme, locked' theo SA-PS-9 mà INT-CS-03 cũng ghim); `expect(painter.trayOrder, const [...])` so TrayOrder với List (không == , không Iterable — tiền lệ SAVE-1 ở jigsaw_restore_test.dart:433 dùng `.order`); `addTearDown(handle.dispose)` để SemanticsHandle còn active ở cuối ca (mọi ca khác trong suite đều dispose tường minh — bản sao T1-04 sửa đúng ba điểm này chạy XANH 100% trên feat hiện tại); (2)+(3) INT-CS-03 và INT-WP-03 (sửa §1.4 ở PR #131) chứa assert `RegExp(r' theme, 1 solved$')` không bao giờ khớp nhãn 'Animals theme, 1 solved, locked' mà chính assert thứ ba của INT-CS-03 ghim (đã kiểm bằng Dart thuần: hasMatch = false). Ngoài ra UI4-T1-12 XANH nhưng golden `theme_select_continue_dark.png` trùng byte với bản Sáng: trình tự bơm của ca (pumpWidget → pump → runAsync 30ms → pump) không tiến đồng hồ giả qua chuyển động AnimatedTheme (~200ms) khi đổi theme trong cùng một ca test — đã tái hiện tối thiểu và xác nhận pump(300ms) thì bề mặt chuyển đúng #241C14; feat không can thiệp được (ca tự dựng MaterialApp riêng). Bốn điểm này cần verdict Opus + sửa có kiểm soát + khóa lại hash theo đúng tiền lệ SAVE-1 trước khi PR feat xanh toàn bộ; phòng feat KHÔNG tự sửa file test đã khóa. Mutant §12 (tự làm, hoàn nguyên byte sau mỗi điểm, đối chiếu sha256): (a) bỏ lọc accessible trong computeContinueCard → UI4-T1-02 đỏ; (b) fill D4 tính theo phần chưa solved → UI4-T1-06 widget đỏ; (c) solvedAts lấy ngày muộn nhất → UI4-T1-13 đỏ. Diff test/ + tests.lock giữa feat và test: chỉ khác 10 dòng golden trong tests.lock + chính các PNG (mọi file test .dart byte y hệt baseline). Chưa push; chờ James chính tree-sync PNG qua PC + gửi Opus soát.
- Đính chính cho mục UI-4 feat ở trên (13/12/2026): ở mutant (a), lệnh sao lưu và lệnh sửa mutant được phát trong cùng một khối gọi nên bản sao lưu của theme_progress.dart đã chụp trạng thái ĐÃ sửa mutant; lần "hoàn nguyên" sau đó chép lại đúng bản mutant (hash khớp bản sao lưu nên không lộ ngay) — lượt chạy xác nhận cuối phát hiện UI4-T1-02 đỏ lại, truy ra dòng lọc accessible bị thiếu và đã khôi phục đúng dòng đó vào theme_progress.dart (sha cuối f8cee82b…). Kết quả mutant (a) vẫn nguyên giá trị (bỏ lọc → T1-02 đỏ, quan sát hai lần); mutant (b)/(c) không dính lỗi này (sao lưu tạo trước lượt sửa của chúng, hash hoàn nguyên khớp và UI4-T1-06/T1-13 xanh ở lượt xác nhận cuối). Trạng thái cuối đã kiểm lại: analyze sạch, hai file test mới +15/−1 (ca đỏ duy nhất còn lại là UI4-T1-04 — khuyết tật file khóa đã nêu), check_e_step UI-4 OK, verify_tests_lock OK. Bài học: không phát lệnh sao lưu và lệnh sửa cùng một khối; sao lưu phải hoàn tất và đối chiếu hash TRƯỚC khi sửa.
- Khuyết do verdict — sửa khóa có kiểm soát 4/4 (13/12/2026, theo verdict phân xử `api-review-ui4-feat/verdict-adjudicate.md`; hai trong bốn khuyết do chính verdict trước gây ra: C3 phần 1 → K1(iii), khối §1.4 A2/A3 → K2/K3): (1) UI4-T1-04 ba điểm — (i) nhãn `'Animals theme'` → `'Animals theme, locked'` đúng một chỗ (chỗ trong vòng for 5 theme không đụng); (ii) `expect(painter.trayOrder, …)` → `painter.trayOrder.order` (giữ literal đầy đủ [8..0]); (iii) bỏ `addTearDown(handle.dispose);` ở đầu ca, chèn `handle.dispose();` làm câu lệnh cuối của thân T1-04 ngay trước `});` đóng ca (diff đúng một dòng cộng tại vị trí đó). (2) INT-CS-03: regex `r' theme, 1 solved$'` → `r' theme, 1 solved(, locked)?$'` nguyên văn verdict. (3) INT-WP-03: TRƯỚC khi sửa đã grep — dòng 272 xuất hiện đúng nguyên văn như khối Cũ của verdict (`expect(find.bySemanticsLabel(RegExp(r' theme, 1 solved$')), findsOneWidget);`) nên thay cùng khuôn như INT-CS-03. (4) UI4-T1-12: cộng `await tester.pump(const Duration(milliseconds: 300));` + comment nguyên văn verdict sau pump cuối trong `shot()` (không pumpAndSettle), sinh lại golden bằng `--update-goldens` chạy CẢ FILE shelf_continue_test.dart. Kiểm bắt buộc: (b) hai PNG Continue KHÁC byte — Sáng `68955166…` (không đổi), Tối `022327de…` (trước sửa cả hai trùng `68955166…`); (c) pixel nền PNG Tối lấy bằng Python PIL: cả 4 góc + điểm giữa cạnh trên + màu phổ biến nhất của ảnh đều `#241C14` ✓; (d) PNG Sáng KHÔNG đổi byte (hash trước = sau = `68955166bda1…`) — ghi "không đổi", không cần Paul xem lại; (e) chạy lại ca UI4-T1-12 ba lần liên tiếp không --update-goldens: XANH ổn định 3/3. Sau áp: `dart format` 3 file đã sửa — 0 thay đổi (khối đã đúng format, format không đổi token); khóa lại hash vào tests.lock (shelf_continue `96023993…`, completion_flow `e410dc5b…`, word_completion_flow `1b769abb…`, golden Tối `022327de…`; PNG Sáng giữ nguyên dòng khóa) — verify_tests_lock OK (103 dòng). Chạy lại 3 file liên quan (shelf_continue + completion_flow + word_completion_flow): 21/21 XANH — 3 ca đỏ cũ (UI4-T1-04, INT-CS-03, INT-WP-03) đã hết đỏ. Toàn suite sau sửa: **611/611 XANH** (exit 0, 0 lỗi). Không push; chờ soát feat đầy đủ + Paul duyệt hash mới theo điều kiện verdict.
- UI-4 feat — áp mục CHỈNH duy nhất của verdict soát feat phần 2 (13/12/2026, `api-review-ui4-feat/verdict-2.md`): `_openContinue` trong lib/app.dart thiếu chốt điều hướng `_navInFlight` mà `_openTheme`/`_openPuzzle` đều có (S3-09/S3-09b) — ba khoảng await trước push khiến chạm đúp thẻ Continue push hai bàn + hai logPuzzleStart, hoặc chạm theme ngay sau Continue push chồng. Áp nguyên văn khối Cũ → Mới của verdict (§12: thân hiện tại khớp khối Cũ 100%, exact-match đúng 1 vị trí): cộng comment S3-09 + `if (_navInFlight) return; _navInFlight = true;` ở đầu hàm, nhả cờ ở cả hai lối thoát sớm (`!mounted || found == null` và `!mounted` sau tolerance), và tách `final route = Navigator…push(…)` → nhả cờ → `await route` → `_reloadThemes()`. Sau áp: `dart format lib/app.dart` — 0 thay đổi (sha256 trước = sau = `20b9bdc8…`); flutter analyze sạch; 3 file liên quan (shelf_continue + completion_flow + word_completion_flow) 26/26 XANH; toàn suite **672/672 XANH**. Mutant §12 (gỡ toàn bộ chốt khỏi `_openContinue`, thân về đúng dạng khối Cũ — đã kiểm 0 tham chiếu `_navInFlight` trong hàm): 26/26 ca của 3 file vẫn XANH — **mutant SỐNG SÓT: không ca khóa nào bắt được lỗi chạm đúp**; đúng như verdict phần 2 đã lường trước (ghi nhận 4: test chạm đúp — một JigsawPlayScreen + một logPuzzleStart — đề nghị thêm ở bước sau). KHÔNG tự thêm test ở vòng này; nợ test đã ghi nhận tại đây. Hoàn nguyên byte từ bản sao lưu tạo TRƯỚC khi sửa mutant (theo bài học đính chính ở trên): sha256 app.dart sau hoàn nguyên = `20b9bdc8246b030504a10ca66839c61dfe5cd69fcb681888d60c07eea98d3043`, khớp bản đã sửa; `_openContinue` lại có đủ 5 điểm chốt. Không push.
- WORDS-2 PR test (13/12/2026): viết test trước theo contract §4 trên nhánh test/words-2 (từ main e224e7a). File tham chiếu `content_pipeline/words_final_125.json` sao chép NGUYÊN BYTE từ final-125.json đã duyệt (cp thường + cmp + sha256 = a8891162836e0708c92a86a31c6d60d26b37063b1816d10cba0aba750628503f — khớp tuyệt đối). Test Dart mới `test/data/words_final_content_test.dart` (W2-T1-01..05, đọc manifest thật + file tham chiếu bằng dart:io theo tiền lệ test/data): T1-01 khóa sha256 file tham chiếu + khớp tuyệt đối 125 câu theo image_id; T1-02 trần 22 token + đúng một dấu kết câu (assert số bản ghi L1 == 125, đếm token hai cách split/Sentence.parse + đối chiếu trường final_tokens theo §2.3); T1-03 trần 20 cho danh sách ghim đúng 45 ID Phụ lục A (assert dài 45, không trùng, thiếu ID là đỏ); T1-04 a1p10 (creator "School of Katsushika Hokusai", creation_year == chuỗi "18th–19th century" EN DASH U+2013 theo đường (A), story chứa nguyên văn ba câu mới §0.4 — dấu trong câu 1 là EM DASH U+2014 — và không còn ba câu cũ, story 40–150 từ); T1-05 không bản ghi L1 nào có khóa `en_alt` (tên khóa manifest thật đã xác nhận: loader đọc `text.en_alt` → textEnAlt, SA-WP-3). Hash sha256 trong test Dart tính bằng cài đặt SHA-256 thuần Dart ngay trong file test (package:crypto chỉ là transitive dependency; PR test không đụng pubspec theo §7) — đã kiểm chứng đúng bằng mutant bên dưới. Test Python cộng class Words2Tests (W2-T2-01..05) vào `content_pipeline/tests/test_validate_manifest.py`: mọi ca "→ lỗi Vn" assert đúng mã "V1".."V4" trong thông báo, fixture manifest tối thiểu đi kèm file tham chiếu tạm khớp từng bản ghi (luật chống xanh rỗng §4). CƠ CHẾ GHIM cho PR feat (ghi rõ trong docstring của class): V1/V2 là check từng bản ghi trong validate() mang mã V1/V2; V3 liên bản ghi qua validate_data() cạnh check_duplicates mang mã V3; V4 chỉ chạy trong validate_data() khi caller truyền `reference=<list đã parse của words_final_125>` (main() nạp file trong repo và truyền vào; reference=None thì V4 im lặng để các suite fixture tổng hợp giữ nguyên ngữ nghĩa), V4 tiêu thụ cặp image_id/final của file tham chiếu. Helper _vd() của test fallback về validate_data() trần khi validator chưa nhận tham số reference, để các ca đỏ trước feat là đỏ ở assert nêu đúng check thiếu thay vì TypeError. Kết quả tại máy: flutter analyze toàn repo sạch; file Dart mới 5 ca — ĐỎ 4 đúng thiết kế (T1-01 đỏ ở assert khớp câu landscapes_1_03 — assert hash TRƯỚC đó ĐẠT, chứng minh bản sao nguyên byte + hàm hash đúng; T1-02 đỏ ở landscapes_1_03 23 token; T1-03 đỏ ở landscapes_1_03 23 > 20; T1-04 đỏ ở creator.name), T1-05 XANH theo thiết kế. Toàn suite (machine reporter): 678 ca, 674 xanh, đúng 4 đỏ là W2-T1-01..04, không đỏ lạ. Pytest/unittest file validator: 43 test — 38 ca cũ XANH nguyên, đúng 5 ca W2-T2-* ĐỎ (T2-01..04 đỏ ở assert thiếu mã V*; T2-05 đỏ ở schema bác chuỗi creation_year "is not of type 'integer'"). Mutant §12 (tự làm, đã hoàn nguyên): sửa 1 ký tự trong file tham chiếu ("Every" → "EvXry") → T1-01 ĐỎ ở assert hash với hash tính được 55c1a1e22967… khớp sha256sum độc lập (chứng minh hàm hash thuần Dart đúng); hoàn nguyên bằng cp lại từ bản gốc, cmp + sha256 về đúng a8891162…. tests.lock 103 → 106 dòng (cộng file test Dart mới 50b9f933…, file test Python c1425837…, và file tham chiếu a8891162…; quyết định §5 chốt tại PR test: khóa cả ba — vòng kiểm hash của verify_tests_lock bao phủ mọi đường dẫn đã liệt kê, các bước S3-06/S4 từng khóa file Python pipeline); verify_tests_lock OK. Không stub Dart nào cần (test đọc file trực tiếp, Sentence là code engine thật); không sửa manifest/validator/loader/schema ở PR test theo §7. **ĐIỂM DỪNG PHÁT HIỆN — cần phân xử trước/giữa PR feat:** assert "hai cách đếm bằng nhau" của §4 T1-02 KHÔNG THỂ thỏa cho maps_1_07 (câu KEEP, bị T1-01/V4 khóa nguyên văn): câu chứa hai dấu "—" đứng riêng — đếm split = 18, Sentence.parse gộp mảnh dấu câu vào token trước → 16. Chính file tham chiếu cũng không nhất quán cho mục này (old_tokens = 16 theo kiểu engine, final_tokens = 18 theo kiểu split; §1.4 chỉ kiểm final_tokens). maps_1_21 hiện cũng lệch (split 29 / engine 28) nhưng câu REPLACE cuối bỏ dấu "—" nên sau feat chỉ còn maps_1_07. Hệ quả: sau feat, W2-T1-02 vẫn đỏ ở assert engine == split cho maps_1_07 dù dữ liệu đúng toàn bộ — feat không sửa được bằng dữ liệu (T1-01 khóa câu). Cần điều phối/Opus phân xử: sửa contract (bỏ assert Sentence.parse, giữ đối chiếu final_tokens của §2.3 — vốn thỏa ở 18) hoặc ghim ngoại lệ maps_1_07. Test đã viết nguyên văn theo §4, không tự nới. Chờ Opus soát + Paul duyệt PR test.
- WORDS-2 PR test — phân xử điểm dừng maps_1_07 + áp verdict soát test (13/12/2026): Opus API (verdict tại `~/workspace/puzze-game/api-review-words2-test/verdict-1.md`) chọn hướng (iii): luật `1 ≤ token engine ≤ token split`, không ngoại lệ theo ID. Đã áp nguyên văn: C1 — contract §4 W2-T1-02 sửa theo khối Mới (số token Q3 = tách khoảng trắng, phải bằng `final_tokens` của file tham chiếu; đối chiếu engine chỉ assert nằm trong khoảng 1..split; trường `old_tokens` của file tham chiếu không dùng vì đếm không đồng nhất, file khóa hash không sửa; cộng mutant tokenizer tách dấu câu thành token riêng → đỏ); sửa contract này đi cùng chồng PR test như tiền lệ (contract đã merge). C2 — khối assert engine trong W2-T1-02 (test/data/words_final_content_test.dart) đổi sang `inInclusiveRange(1, splitCount)`. C3 — chú thích đầu file test sửa theo khối Mới. C4 — W2-T1-05 chặn mọi khóa chứa 'alt' (không chỉ 'en_alt'); loader ánh xạ `textEnAlt` tại `lib/services/asset_loader.dart` dòng 146–165 (kiểm khóa `text.en_alt` ở dòng 149; trường model `textEnAlt` dòng 40); hai mutant của C4: thêm `en_alt` → đỏ; thêm khóa thật của loader → đỏ. **Chạy khô T1-02/T1-03 trên trường `final` của file tham chiếu** (theo ghi chú verdict): phương pháp — script Python (regex `^[^.!?]*[.!?]$` + đếm token tách khoảng trắng tương đương `str.split()`/`trim().split(RegExp(r'\s+'))`) cho trần/dấu câu/final_tokens, cộng script Dart tạm dùng `Sentence.parse` thật của engine cho đối chiếu khoảng engine (script tạm đã xóa sau khi chạy). Kết quả: 125/125 câu final qua trần 22 + regex dấu câu + khớp `final_tokens`; 45/45 câu REPLACE qua trần 20; đối chiếu engine: 125/125 thỏa `1 ≤ engine ≤ split`, chỉ maps_1_07 gộp (split 18, engine 16) đúng như phân xử. Không câu final nào trượt. **Điều kiện PR feat (nguyên văn verdict):** "Điều kiện ở PR feat: xóa nhánh fallback, hoặc cho nó `raise`/`pytest.fail` thay vì gọi trần. Kèm mutant chứng minh: đổi tên tham số tham chiếu → đỏ." (áp cho helper Python của test validator — rủi ro fallback lặng lẽ khiến luật (2) bị vô hiệu).
- WORDS-2 PR test — áp verdict Opus phần Python (13/12/2026, verdict tại `~/workspace/puzze-game/api-review-words2-test/verdict-2.md`, CHỈNH): điều kiện PR feat về helper ở mục trên ĐÃ ĐƯỢC GIẢI QUYẾT NGAY TẠI PR TEST (mạnh hơn điều kiện gốc): Mục 1 — helper `_vd()` trong class Words2Tests (`content_pipeline/tests/test_validate_manifest.py`) bỏ hẳn nhánh `except TypeError` fallback; thân mới dùng `inspect.signature(validate_data).parameters`, thiếu tham số `reference` thì `self.fail("validate_data() has no 'reference' parameter (contract WORDS-2 §4: V4 reference lock missing)")`, và TypeError phát sinh bên trong validator từ nay nổi lên thành test error thay vì bị nuốt (lỗ cũ: sau feat, TypeError trong nhánh V4 bị fallback nuốt → T2-01..03/05 xanh giả trong khi đường main() crash; mutant đổi tên tham số trước đây chỉ bị T2-04 bắt). Mục 2 — đoạn cuối docstring class sửa khớp helper mới ("_vd() never falls back…"). Áp nguyên văn §12: cả hai khối Cũ exact-match đúng 1 vị trí, kiểm chứng bằng diff. Câu chữ mô tả fallback trong mục WORDS-2 PR test ở trên nay đã lỗi thời — helper hiện hành là bản ở mục này. **Ba quan sát không chặn của verdict — đã kiểm chứng bằng code thật + chạy thật:** (a) T2-04 (e) `bare = make()` ĐÚNG nghĩa "en_word deleted": BASE (dòng 53 của file test) có `"text": {"en": TEXT_60_WORDS}` — mặc định KHÔNG có `text.en_word` (chạy kiểm: khóa text của make() = ['en'] duy nhất), nên (e) phủ đúng V4(c). Dạng tường minh verdict gợi ý `make(text__en_word=_DELETE)` KHÔNG dùng được: make() (dòng 65–66) `del` trên khóa vắng mặt → KeyError 'en_word' (đã chạy kiểm chứng) — `bare = make()` chính là trạng thái đã-xóa duy nhất biểu diễn được, giữ nguyên không sửa test. (b) T2-03 nửa ok (b2) KHÔNG trùng: `check_duplicates` (validate_manifest.py dòng 214–233) CHỈ soát hai trường `image.phash` và `image.sha256` — không soát URL nguồn/record_id; b2 ghi đè cả hai khác hẳn a (sha256 "1"×64 / phash "f"×16 so với "0"×64 / "0"×16), chạy thật `check_duplicates([a, b2]) == []`. a và b2 có dùng chung `source.object_url`/`record_id` của BASE nhưng check_duplicates không soát hai trường đó nên không phát lỗi. (c) T2-04 (b): mặc định make() LÀ Level 1 — BASE dòng 22 `"level": 1`, chạy kiểm make()["level"] == 1. **Hai mutant PR feat phải chứng minh (nguyên văn verdict-2, ghi vào mô tả PR feat):** "1. Đổi `reference` → `ref` trong chữ ký: 5/5 đỏ. 2. Chèn `raise TypeError` đầu nhánh V4: 5/5 error, vì mọi ca đều truyền `reference` khác `None`." Kết quả chạy lại pytest file validator sau áp: **đúng 5 đỏ W2-T2-01..05, 38 ca cũ xanh nguyên** — cơ chế đỏ đã đổi: cả 5 ca đỏ bằng `self.fail` tại `_vd()` với message thật (đã kiểm riêng T2-01): `AssertionError: validate_data() has no 'reference' parameter (contract WORDS-2 §4: V4 reference lock missing)` — thay cho cơ chế cũ (đỏ ở assert thiếu mã V*/schema). Hash mới của file test Python: `e167be746b118fb0271bf4b02059a9d243f037f86d5b9cd35fb51fba708577c2`; tests.lock dòng 85 đã khóa lại hash này; `verify_tests_lock: OK`. Không push.
- WORDS-2 PR feat (13/12/2026): cài feat theo contract §2 trên nhánh feat/words-2 (từ test/words-2 head 97ef66f; Paul đã xác nhận tiếp tục bằng lời 10:46 AEDT 13/12/2026 sau cảnh báo rủi ro thực thi ở lượt trước). **Manifest:** script thay có assert — đúng 45 bản ghi REPLACE đổi `text.en_word` bằng nguyên văn trường `final` của `content_pipeline/words_final_125.json` (assert trước thay: en_word hiện tại == vế `old` ở 125/125; sau thay: == `final` ở 125/125; tập REPLACE của script khớp tuyệt đối tập action REPLACE trong file tham chiếu); 80 KEEP không đổi bất kỳ trường nào (đối chiếu deep-copy toàn bản ghi); diff 48 dòng (45 en_word + 3 dòng a1p10). **a1p10:** creator.name "Katsushika Hokusai" → "School of Katsushika Hokusai"; creation_year 1700 → "18th–19th century" (EN DASH U+2013); story thay đúng ba câu §0.4 (mỗi câu cũ xuất hiện đúng 1 lần trước thay; story 106 → 122 từ); death_year 1849 + anonymous false giữ nguyên (assert). **Schema:** `creation_year` → `{"type": ["integer", "string"]}` (chỉ khóa này). **Validator:** dict đóng `CENTURY_END_YEARS = {"18th–19th century": 1900}` (khớp tuyệt đối theo codepoint; chuỗi lạ → lỗi "not a recognized century string"; năm kết thúc so bằng chính code `>= CUTOFF_YEAR` hiện có); V1 (trần 22 token split, mã [V1]) + V2 (đúng một dấu kết câu ở cuối, mã [V2] hai dạng lỗi riêng) trong `validate()` mục 10; V3 `check_duplicate_sentences` (mã [V3]) qua `validate_data()` cạnh `check_duplicates`; V4 `check_reference_lock` (mã [V4], đủ bốn dạng (a)–(d) của §2.3) chỉ chạy khi `validate_data()` được truyền `reference=` — `main()` nạp qua `_reference_for()`: file tham chiếu suy từ vị trí manifest (`<repo>/content_pipeline/words_final_125.json` cạnh `content/manifest.json`); file ad-hoc ngoài cây repo (fixture temp của VAL-MP-07/08) không thấy file tham chiếu → V4 im lặng, giữ nguyên ngữ nghĩa các suite tổng hợp. **Loader:** `_intField(raw, 'creation_year')` → `_creationYearField(raw)` mới: int qua, String khác rỗng qua, còn lại FormatException; mọi trường int khác giữ `_intField` ép int. **Hạ tầng:** nhánh WORDS-2 trong `tool/check_e_step.sh` đúng §7 (file tồn tại; W2-T1-01..04 + def test_w2_t2_01..05 có mặt; không skip ở hai file test mới; validator 0 error; pytest pipeline xanh; tests.lock có file test Dart) + một dòng `check_e_step.sh WORDS-2` trong `precheck_s4` của `tool/evaluate.sh` (đường thật trong repo là tool/evaluate.sh và harness/MUSE_STEPS.md — brief ghi harness/evaluate.sh + docs/MUSE_STEPS.md là lệch, đã theo contract §7) + mục WORDS-2 trong `harness/MUSE_STEPS.md`. **Kiểm tại máy:** validator trên manifest thật PASS 0 error (chỉ còn 4 warning EXCEPTION short_side đã ghim từ S3-06); pytest content_pipeline **43/43 xanh** (38 cũ + 5 W2-T2-*); `flutter analyze` sạch; W2-T1-01..05 **5/5 xanh**; `check_e_step.sh WORDS-2` **OK**; §9: diff `test/` + `harness/tests.lock` + `content_pipeline/tests/` giữa origin/test/words-2 và feat = **0 dòng**. **Ba mutant bắt buộc (đã chạy, đã hoàn nguyên):** (i) đổi tên tham số `reference` → `ref` → **5/5 ca W2-T2-* đỏ**; (ii) chèn `raise TypeError` đầu `check_reference_lock` → **5/5 error** (đã kiểm traceback: TypeError nổi thẳng qua `_vd()`, không bị nuốt); (iii) sửa 1 ký tự en_word của a1p10 trong manifest thật ("slope." → "slopx.") → validator FAIL với lỗi `[V4] a1p10: en_word differs from the locked final sentence` (hoàn nguyên bằng cách chạy lại script thay từ trạng thái gốc — lưu ý: lần hoàn nguyên đầu dùng nhầm `git checkout` làm manifest quay về bản trước feat, đã tái tạo lại toàn bộ bằng chính script có assert và validator PASS lại). **⚠️ ĐIỂM DỪNG — toàn suite flutter: 610 xanh / 6 đỏ, cả 6 là test KHÓA của bước cũ bị dữ kiện đích làm lệch, feat KHÔNG tự sửa (chờ điều phối/Opus phân xử theo tiền lệ sửa khóa có kiểm soát):** (1) `ENG-H-08` (story_hook_test, S4-05): kỳ vọng 119 hook hiện / 6 ẩn — thực tế **112 hiện / 13 ẩn**. Cơ chế đã đo bằng script đối chiếu old/new: luật hook S4-05 rule 3 ẩn hook khi câu đầu story == en_word; 8 bản ghi (a1p3, a1p4, a1p5, a1p20, landscapes_1_03, landscapes_1_04, landscapes_1_07, landscapes_1_23) lật shown → hidden vì câu REPLACE cuối bằng đúng câu đầu story của chúng; space_1_09 lật ngược hidden → shown. Đây là hệ quả cơ học đúng của dữ kiện đã duyệt + luật S4-05 (ẩn hook chính là để không lộ đáp án Words), không phải lỗi code. (2) `WAF-T1-01/03/04/07/08c` (word_play_artwork_test, WORDS-1): cả 5 ca ghim fixture `_realAsset('space_1_09')` với tiền đề "câu 31 token dài nhất" — câu cuối của space_1_09 còn **20 token** nên vùng chữ không còn cuộn ở các cỡ ghim (WAF-T1-03: kỳ vọng offset cuộn > 0, thực tế 0.0) và hình học hàng chip đổi. Câu dài nhất hiện tại là 22 token (maps_1_01, space_1_24, landmarks_1_10 — §1.4). Ngoài 6 ca này, toàn bộ test còn lại xanh, kể cả toàn bộ test loader và W2-T1-*. Không push.
- WORDS-2 PR feat — **Sửa khóa có kiểm soát** (13/12/2026, theo verdict phân xử Opus API tại `~/workspace/puzze-game/api-review-words2-feat/verdict-adj.md`: CHO SỬA CÓ KIỂM SOÁT, commit riêng khi push `test-lock: rebase ENG-H-08 + WAF fixture onto WORDS-2 data`; Paul đã xác nhận tiến hành với worktree 10:46 AEDT 13/12/2026): **ENG-H-08: 119/6 → 112/13** — 9 bản ghi lật: 8 shown → hidden (a1p3, a1p4, a1p5, a1p20, landscapes_1_03, landscapes_1_04, landscapes_1_07, landscapes_1_23) + space_1_09 hidden → shown (ghim bằng tập `unhiddenIds` + assert giao rỗng); cộng assert chéo `shown + hiddenSeen.length == 125`. Kiểm trước theo verdict: (a) cả 4 id a1p3/a1p4/a1p5/a1p20 có thật trong `content/manifest.json` (125 bản ghi); (b) lỗi đỏ gốc nằm đúng ở `expect(shown, 119)` (Expected 119 / Actual 112, dòng 122) — assert dải độ dài 22–185 trong vòng lặp không vỡ. Áp nguyên văn hai khối Mới của verdict. **WAF ×5: fixture `space_1_09` sống → câu 31 token đóng băng** — hằng `_kLongWordSentence31` chép nguyên văn từng ký tự en_word CŨ của space_1_09 từ `git show e224e7a:content/manifest.json` ("Tycho Brahe was the greatest sky-watcher of his age, … for the rest of his life." — đúng 31 token theo cả split lẫn `Sentence.parse` của engine); helper `_longSentenceAsset()` nguyên văn verdict (metadata thật của space_1_09, chỉ thay textEnWord, `textEnAlt: const []`) đặt ngay sau `_realAsset`; assert tiền đề cộng vào WAF-T1-01 trước lần pump đầu tiên dùng hàm engine thật: `Sentence.parse(_kLongWordSentence31).length == 31`. Đã thay `_realAsset('space_1_09')` → `_longSentenceAsset()` ở **4 ca đo bố cục/cuộn/zoom: WAF-T1-01, WAF-T1-03, WAF-T1-07, WAF-T1-08c** — cả 4 XANH. **⚠️ WAF-T1-04 ĐỔI BẢN CHẤT — KHÔNG thay, chờ phân xử riêng:** thân ca GIẢI CÂU thật — đặt đủ 31 token (hàng sai cố ý với hai token cuối tráo nhau để nổi notice, rồi đặt lại đúng thứ tự) và assert `completions == [e0 + delta]` đúng một lần hoàn thành; theo tiêu chí của verdict (ca giải câu / so đáp án / kiểm alternates = đổi bản chất, vì textEnAlt bị xóa rỗng và câu không còn khớp nội dung phát hành) ca này không dùng `_longSentenceAsset()`. Hệ quả: WAF-T1-04 vẫn ĐỎ (suite **615/616**, đỏ duy nhất ca này; trước sửa 610/616) và chờ verdict phân xử riêng — KHÔNG tự nới. `grep _realAsset('space_1_09')` sau sửa còn đúng 2 chỗ, cả hai có lý do: dòng 102 nằm trong chính thân `_longSentenceAsset()` ( dựng từ bản ghi thật) và dòng 692 là WAF-T1-04 chưa thay theo điểm dừng trên. **Hệ quả phải ghi rõ (nguyên ý verdict): không còn test nào chứng minh nội dung thật có câu cuộn được — câu dài nhất trong manifest hiện tại là 22 token và có thể không cuộn ở các cỡ ghim; đây là sự thật sản phẩm, không phải hồi quy.** Băm lại khóa 2 file: story_hook_test.dart `0a934539…` → `a00dc0f10629ec3a469d53b4333e68d9ad99a44201d120e5ece5634a32898ba7`; word_play_artwork_test.dart `a84f70c5…` → `6cad98be2efea04544cc76294b228b9f8ec69a60e2d5a7a311f940ff8655b9d2`; `verify_tests_lock: OK`. `flutter analyze` sạch. **§9 cập nhật:** diff `test/` + `harness/tests.lock` + `content_pipeline/tests/` giữa origin/test/words-2 ↔ feat nay CHỈ gồm đúng 2 file sửa-khóa này + tests.lock (2 dòng hash) — thay cho khẳng định "0 dòng" ở mục PR feat phía trên; sửa khóa này KHÔNG đổi gì trong `lib/` (diff lib/ duy nhất của feat vẫn là thay đổi loader của chính feat). Lưu ý quy trình: `dart format` bản Flutter hiện tại có style khác bản đã format hai file này (tự gộp 2 chỗ không liên quan) — đã hoàn nguyên tay đúng 2 chỗ đó để diff chỉ chứa thay đổi của phân xử. Không push.
- WORDS-2 PR feat — **Phân xử WAF-T1-04 + sửa khóa có kiểm soát** (13/12/2026, theo verdict Opus API tại `~/workspace/puzze-game/api-review-words2-feat/verdict-t104.md`: chọn hướng (i) CÓ ĐIỀU KIỆN — viết lại thân ca theo câu thật 20 token của space_1_09): áp nguyên văn 4 sửa của verdict (§12: từng khối Cũ exact-match đúng 1 vị trí trong thân WAF-T1-04, kiểm chứng bằng diff; sửa 3 `answerRects 31→20` neo thêm dòng `Map<int, Rect> answerRects()` vì mẫu `i < 31` xuất hiện 3 chỗ trong file): (1) comment chọn asset viết lại (câu thật 20 token, alternates thật, luật không bao giờ bỏ assert cuộn); (2) vòng tap hàng sai đổi thành 0..17 rồi 19,18 + chốt số token `answer_19` có / `answer_20` không có + `completions` rỗng ngay sau notice; (3) `answerRects` 31 → 20; (4) đặt lại đúng thứ tự 18/19. **Điều kiện 1 của verdict — ĐỎ với space_1_09, chuyển hướng (ii) theo đúng phán quyết (không xóa assert):** chạy riêng ca: đỏ tại `expect(offsetBefore, greaterThan(0))` với Actual 0.0 — câu 20 token không cuộn ở 390x844 (maxScrollExtent = 0). Chuyển sang bản ghi thật dài nhất còn cuộn được, thử theo thứ tự maps_1_01 → space_1_24 → landmarks_1_10 (đều 22 token): **maps_1_01 đạt ngay lượt đầu, không cần thử hai bản ghi còn lại** — thân ca đổi asset sang `_realAsset('maps_1_01')`, số token khớp cơ chế verdict ở n=22 (vòng tap 0..19 rồi 21,20; chốt `answer_21` có / `answer_22` không có; `answerRects` 0..21; đặt lại 20/21); comment ca ghi rõ lý do chuyển (space_1_09 đo offset 0) + luật chuyển bản ghi thật khác, không bỏ assert cuộn. **Bằng chứng offset thật (đo bằng chính ca test, dòng in probe tạm đã gỡ sau khi đo, grep PROBE = 0):** maps_1_01 ở 390x844: `maxScrollExtent = 11.2px`, `offsetBefore = 5.6 > 0` — cuộn thật dù ngắn; assert `greaterThan(0)` XANH nguyên vẹn. **Điều kiện 2 — ĐẠT với cặp mặc định của cơ chế:** sau tráo hai token cuối 20/21 ("hundred" / "years." — khác chữ nhau; bản ghi không có en_alt nên không alternates nào chấp nhận thứ tự tráo) notice hiện (`findsOneWidget`) và `completions` rỗng; đặt lại đúng thứ tự cho đúng một completion `[e0 + 5s]`. (Ghi thêm: với space_1_09 trước khi chuyển, tráo 18/19 cũng đã qua notice + completions rỗng — ca chỉ đỏ ở assert offset.) **Kết quả cuối:** toàn suite flutter **616/616 XANH** (đúng điều kiện 3 của verdict); `flutter analyze` sạch. Băm lại khóa `test/features/word_play/word_play_artwork_test.dart`: `6cad98be…` → `6ba911aee2469f3119c15dbf434a42e6c26726ae6c10e2ec3cd02c98578ccdb9`; `verify_tests_lock: OK`. Sửa khóa này chỉ đụng thân WAF-T1-04 trong file test + 1 dòng tests.lock, không đổi `lib/`. Không push.
- WORDS-2 PR feat — **Áp CHỈNH phần 1 (lỗ V4)** (13/12/2026, theo verdict Opus API tại `~/workspace/puzze-game/api-review-words2-feat/verdict-f1.md`: CHỈNH — V4 có hai lỗ): **Lỗ 1 "rời Level 1":** `manifest_ids` cũ gom từ MỌI level, nên bản ghi L1 bị đổi `level` sang 2 thoát khóa V4 im lặng (vòng đầu bỏ qua vì không phải L1, vòng (b) thấy id vẫn có trong manifest nên không báo — số câu L1 giảm mà không lỗi nào). **Lỗ 2 "reference trùng id":** dict comprehension để entry sau đè entry trước im lặng; entry thiếu khóa `final` gây KeyError (crash) thay vì lỗi `[V4]`. Đã áp nguyên văn 3 khối Cũ → Mới của verdict vào `check_reference_lock` trong `content_pipeline/validate_manifest.py` (§12: từng khối exact-match đúng 1 vị trí, kiểm chứng bằng cách đọc lại toàn hàm sau sửa): (1) docstring Errors ghi rõ "no LEVEL 1 manifest record (a record moved out of Level 1 does not escape the lock)" + "a duplicate or malformed reference entry"; (2) khối dựng `ref_by_id` đổi thành vòng lặp tường minh — entry không phải dict / thiếu `image_id`/`final` dạng chuỗi → lỗi `[V4] reference entry is missing a string image_id or final`, trùng id → lỗi `[V4] <id>: duplicate image_id in the reference file`, không còn KeyError; `manifest_ids` chỉ gồm bản ghi `level == 1`; (3) thông báo dạng (b) đổi thành "reference image_id has no Level 1 manifest record". **Cộng 2 ca test mới nguyên văn verdict** vào cuối `content_pipeline/tests/test_validate_manifest.py` (chèn ngay trước khối `if __name__` cuối file để cả pytest lẫn chạy trực tiếp đều nhận): `test_w2_t2_moved_out_of_level1_is_error` + `test_w2_t2_duplicate_reference_id_is_error` — cả hai gọi trực tiếp `check_reference_lock` với dict tối thiểu. **Điều chỉnh import tối thiểu (báo rõ):** file test TRƯỚC giờ KHÔNG import `check_reference_lock` ở tầng module — các ca W2-T2-* hiện tại truy cập validator qua `validate_data()` (helper `_vd()`); đã cộng `check_reference_lock` vào đúng dòng import sẵn có `from validate_manifest import check_duplicates, check_reference_lock, main, validate, validate_data`. **Hai mutant bắt buộc của verdict (đã chạy, đã hoàn nguyên byte-identical, kiểm bằng cmp):** (i) bỏ `if m.get("level") == 1` trong `manifest_ids` → ca moved-out ĐỎ (duplicate vẫn xanh); (ii) đổi vòng lặp reference về dict comprehension → ca duplicate ĐỎ (moved-out vẫn xanh). **Kết quả:** pytest file validator **45/45 xanh** (43 cũ + 2 mới); validator trên manifest thật vẫn PASS 0 error (chỉ 4 warning EXCEPTION short_side đã ghim); hash mới: `validate_manifest.py` `0d8aab1b13392f01c3113e5c8a52026a227a1445eb5c3c37d6aea289dec49eb5`, file test Python `0f1789de666d2075b5fb298d9aaaf3a3d18b11b46edaa9929cebbe274c3e87f3` — đã băm lại vào `harness/tests.lock` dòng 85; `verify_tests_lock: OK`. Không sửa test Dart. Không push.
- UI-3.1 PR test (13/12/2026): 3 file test mới theo contract §4.1 — `test/features/completion/completion_layout_test.dart` (UI31-T1-01..04), `test/features/puzzle_select/masterpiece_gold_test.dart` (UI31-T1-05..07), `test/features/completion/completion_masterpiece_test.dart` (UI31-T1-08..14) + `integration_test/perf_masterpiece_test.dart` (PERF-05, khuôn PERF-04: giải a1p24 3×3 thật, 8 mảnh ngoài trace, `traceAction` chỉ bọc mảnh cuối → mount màn hoàn thành → trạng thái cuối; đường vào = cơ chế tiêm của PERF-04, ghi rõ trong file, không sửa lib/) + UI31-T1-15/16 cộng vào 2 file token test (§4.3 mục 5). **Lựa chọn §0 đã ghi:** Paul duyệt `7666195522` đúng nguyên văn lời duyệt thống nhất, không hậu tố → áp ba mặc định ghim: mộc vàng (a) chữ vòng kép, KHÔNG sàn hộp, masterpiece cả hai đường; §2 của contract đã khớp sẵn cả ba (§2.4 ghi (a) là mặc định khi duyệt §0, §2.1 không sàn, §2.5 cả hai call site) nên không phải sửa §2. **Stub feat tối thiểu (§12 mục 3):** `PaperFoxTokens.masterpieceGold` (trường 21: constructor/copyWith/lerp + Sáng `0xFFA97A0F` / Tối `0xFFE3B341` đúng §0.4), tham số `isMasterpiece = false` trên `CompletionScreen` (nhận và lưu, CHƯA cài hành vi) + 2 dòng `isMasterpiece: asset.masterpiece` ở `lib/app.dart:874,974`; `flutter analyze` sạch. **Sửa khóa §4.3:** mục 1 — `completion_ritual_test.dart` chỉ sửa ĐÚNG một khối chú thích ở UI3-T1-02 (chữ "240dp box" → dẫn luật hộp UI-3.1 §2.1; không assert nào trong file đo kích thước/neo mộc hay hộp nên không assert nào phải sửa — đã rà từng assert); mục 2 — `ui2_dark_goldens_test.dart` không sửa mã (golden tạo lại ở PR feat); mục 3 — `masterpiece_card_test.dart` KHÔNG đụng một byte, chạy xanh nguyên (không đỏ ngoài golden); mục 4 — grep `240` trong `completion_screen_test.dart` + `completion_story_test.dart`: 0 kết quả → không sửa; mục 6 — `harness/thresholds.yaml` cộng `ritual_masterpiece_max_ms: 3000` kèm chú thích dẫn §0.5 + comment duyệt `7666195522`. **Kết quả tại máy:** suite toàn bộ **621 xanh / 10 đỏ đúng thiết kế** — đỏ: T1-01 (hộp 240 thay vì 326 = 50% vùng cuộn), T1-02 (mộc 56 thay vì 36), T1-03 (hộp lỗi 240 thay vì 326), T1-05 (viền tile vẫn primary `0xFF2E4C54`), T1-07 (chưa có Key mộc vàng tile), T1-08 (đỏ ở (a): chưa có Key lớp sáng), T1-09/T1-10/T1-14 (chưa có Key mộc vàng hoàn thành), T1-11 (2 golden mới chưa tồn tại — sinh ở PR feat theo §4.3.7); xanh theo thiết kế: T1-04 + T1-06 + T1-13 (ca gác hồi quy/hình học — xanh ở stub, mutant của chúng đặt ở feat), T1-12 (gác tràn chữ/pill — xanh ở stub), T1-15/16 (cổng tĩnh: stub đã mang trường + giá trị đã duyệt). Một ca đỏ NGOÀI danh sách ở lượt chạy đầu: WAF-T1-10 (golden `word_play_wide`) — chạy lại riêng thì XANH (lệch ảnh nhất thời, đúng chữ ký flake đã ghi nhận 12/12/2026, không liên quan bước này; thư mục `failures/` sinh ra đã xóa). **Mutant §12 tự làm trên stub-proto tạm (đã hoàn nguyên byte-identical, hash stub `1b2ba387…` khớp trước/sau):** dựng proto đúng hình dạng contract (controller masterpiece 2.800 ms + mộc vàng có Key + Transform lớp sáng) → T1-08 XANH trọn (a)/(b)/(c); (i) kéo controller lên 3.200 ms → ĐỎ đúng assert (b) "must finish inside its own cap"; (ii) gỡ Transform lớp sáng → ĐỎ đúng assert (a) (Key `completion-seal-glow` vắng); (iii) tô tên tranh bằng `masterpieceGold` → ĐỎ đúng assert (c). Lượt proto còn bắt được 2 lỗi thiết kế test và đã sửa trước khi khóa: (c) bản đầu quét cả RichText của monogram "PF" trong mộc — mà §0.4(a) BẮT BUỘC monogram vàng — nên (c) nay loại trừ cây con của mộc (luật §2.6 áp cho chữ thật của màn); và `TextSpan.visitChildren` tự đi hết cây (gọi visitor trên mọi span) nên vòng lặp phải phẳng, không đệ quy tay (bản đầu tràn stack). Mutant T1-15 (đổi vàng Sáng thành `0xFFB8860B`) → ĐỎ ở assert giá trị (khóa thứ nhất); assert contrast là khóa thứ hai sau nó (không tới được khi assert giá trị còn nguyên — ghi nhận trung thực, ca vẫn bắt đúng mutant §5). **Điểm contract mơ hồ đã ghim ở PR test (ghi trong header file test):** contract §4.2(a) yêu cầu "Key vòng sáng" nhưng không cho tên — PR test ghim `ValueKey('completion-seal-glow')` trên Transform lớp sáng, là hậu duệ của mộc đã khóa Key, có mặt ở mốc 50%; hiệu số lớp Transform/Opacity ghim = đúng 1; mốc 50% suy từ tổng 2.800/1.800 ms. **tests.lock:** 106 → **110 mục** (cộng 4 file mới, băm lại 3 file sửa có kiểm soát), `verify_tests_lock: OK`; 2 golden mới CHƯA vào lock vì file chưa tồn tại (vào lock sẽ bị cổng báo MISSING — mục lock của chúng cộng ở PR feat cùng lúc sinh PNG theo §4.3.7). **ci.yml:** theo luật mới của Paul (16:11 13/12/2026) phòng tự dán qua Chrome — file hoàn chỉnh đã sinh tại `~/workspace/puzze-game/ci-ui31-for-paul.yml` (chèn đúng 1 dòng `bash tool/check_e_step.sh UI-3.1` sau dòng WORDS-2 trong khối S4 pre-checks, thụt 10 khoảng trắng + tiền tố `bash tool/` đúng mẫu, YAML parse OK), sha256 `93a4a543b035ef16970a4de85b05ed679bf960e2ce09b2323d7dd2b67bb6bc51` — chờ parent dán + commit lên nhánh test rồi đọc ngược đối chiếu. Không push (parent phụ trách).
- UI-3.1 PR test — **Áp verdict soát test Opus API** (13/12/2026, verdict tại `~/workspace/puzze-game/api-review-ui31-test/verdict-1.md` + `verdict-1b.md` + `verdict-t104.md`; Paul đã xác nhận tiếp tục worktree 16:01 AEDT 13/12/2026): **Mục 1 (T1-02):** dung sai oracle 1 → 0,5 dp ở 4 chỗ (đúng §0.3/§4.2). **Mục 2 (T1-08(b)):** bỏ assert `hasScheduledFrame` sau settle (xanh rỗng); nay kiểm mộc vàng TẠI mốc trần + bất động sau trần 2 giây (so transform của monogram — bắt pha muộn chạy bằng Timer không ticker). **Mục 3 (T1-14):** kiểm mộc vàng tại mốc trần trước settle, sau settle kiểm lại. **Mục 4 (T1-12):** cộng assert chiều cao nội tại của chữ pill (`paragraph.size.height >= getMinIntrinsicHeight(width) - 0.5`) — assert rect-chứa-rect cũ xanh rỗng trước mutant pill cố định chiều cao vì RenderParagraph tự kẹp theo constraints; tên finder trong file thật đúng là `pillText` như verdict giả định, không phải đổi tên. **Mục 5 (T1-04, verdict-t104 thay toàn ca):** cộng assert thứ tự tranh→tên→story→Time, vắng "Best" cả text lẫn semantics (cả ở vòng tier), regex trần neo `^\s*ritual_max_ms:` multiLine, reset `debugRitualTierOverride` đầu ca + `addTearDown`, pump `SizedBox.shrink()` giữa các tier, assert snapshot semantics không rỗng. Kiểm tại máy: `ritual_max_ms` trong `harness/thresholds.yaml` = **2500** đúng như verdict yêu cầu. **⚠️ Một chỗ KHÔNG áp nguyên văn theo §12 mục 4 (kiểm text Opus bằng code thật):** verdict-t104 ghim assert snapshot semantics chứa nhãn 'Niagara' — đo thật trên màn hiện tại (test chẩn đoán tạm, đã xóa): nhãn semantics chỉ có `[Completed, <story>, Play again, Back to themes]`; tên tranh và Time đều nằm trong `ExcludeSemantics` (chủ đích trong code, comment tại chỗ) nên KHÔNG nhãn nào chứa 'Niagara' — áp nguyên văn sẽ làm T1-04 đỏ vĩnh viễn kể cả với feat đúng (contract không yêu cầu nhãn tên tranh). Đã sửa assert thành chứa 'Completed' (giữ nguyên ý "không rỗng vô ích" + nguyên văn reason), ghi chú lý do ngay trong thân ca — chờ Opus phê chuẩn khi soát lại head mới. **Mutant T1-04 tự làm (hoàn nguyên byte-identical sau mỗi điểm, kiểm bằng cmp):** (i) đảo name/story trong layout → ĐỎ đúng assert 'name above story'; (ii) chèn `Text('Best: 4:58')` → ĐỎ đúng assert 'an ordinary picture never shows Best'; (iii) `ritualTotalMs` 1800 → 2800 → ĐỎ đúng assert 'must finish inside ritual_max_ms' (animation còn chạy sau pump trần). **Kết quả suite sau áp:** **622 xanh / 10 đỏ — đúng 10 ca đỏ thiết kế** (T1-01, 02, 03, 05, 07, 08, 09, 10, 11, 14; T1-08 vẫn đỏ tại (a) Key lớp sáng như thiết kế), T1-04 XANH, T1-12/13 giữ xanh; tổng 632 ca (hơn lượt trước 1 ca xanh: WAF-T1-10 lượt này xanh thẳng, không flake). **Mục 6 của verdict (ghi Key `completion-seal-glow` + hiệu số lớp = 1 ngược vào contract): KHÔNG làm ở PR test này** — phòng xử lý bằng PR docs riêng, phải merge trước PR feat. **tests.lock:** băm lại 2 file đã sửa — `completion_layout_test.dart` → `13000d2ac49e968e459ee408f4ddcd377c13535376fa27ddcba84459b9b9c340`, `completion_masterpiece_test.dart` → `f164636157cc2c44340c3b4c09a0d9643d34278acb2793a62c736fe1e52608d1`; vẫn 110 mục, `verify_tests_lock: OK`. Không push.
- UI-3.1 PR test — **Áp verdict soát test Opus API phần 2** (13/12/2026, verdict tại `~/workspace/puzze-game/api-review-ui31-test/verdict-2b.md`; Paul đã xác nhận tiếp tục worktree 16:01 AEDT 13/12/2026): **Xác minh app.dart theo yêu cầu của Opus:** `grep -n "isMasterpiece" lib/app.dart` cho ĐÚNG 3 dòng — 603, 874, 974. Phân loại: dòng 874 và 974 nằm trong hai call site `CompletionScreen(` duy nhất của file (khai báo tại dòng 860 và 961, đường jigsaw và đường words), cả hai truyền `isMasterpiece: asset.masterpiece`; dòng 603 KHÔNG phải call site CompletionScreen — nó truyền cờ cho `ModeSelectScreen` (màn chọn mode). Vậy contract ghim đúng 2 call site CompletionScreen và stub không lố phạm vi; header PERF-05 ghi "the two … lines" là đúng cho CompletionScreen. **CHỈNH-1 (T1-15, `paper_fox_tokens_test.dart`):** đảo thứ tự — hai assert contrast chạy trước, assert ghim giá trị chạy cuối, comment viết lại đúng cơ chế. Chạy CẢ HAI mutant tại máy (đổi `masterpieceGold` Sáng trong `lib/theme/paper_fox_tokens.dart`, hoàn nguyên byte sau mỗi điểm): (i) `0xFFB8860B` → ĐỎ đúng ở assert contrast (Actual 2.993 < 3.0, reason "gold on disc must clear the UI class"); (ii) `0xFFA97A10` (qua contrast) → ĐỎ đúng ở assert giá trị (Color lệch kênh blue 0.0588 vs 0.0627); hoàn nguyên `0xFFA97A0F` → T1-15 XANH. **CHỈNH-2 (T1-16, `paper_fox_tokens_dark_test.dart`):** đảo thứ tự tương tự ở bộ Tối (contrast trước, ghim `0xFFE3B341` cuối) + comment đồng dạng. **CHỈNH-3 (PERF-05, `integration_test/perf_masterpiece_test.dart`):** viết lại cửa sổ trace theo nguyên văn verdict — header mới; `onCompleted` chỉ ghi nhận (`completions++`, lưu `completedElapsed`), không push; cả 9 lần đặt mảnh chạy ngoài trace, bơm tới khi `completions == 1` rồi mới `traceAction` bọc đúng `nav.push` (mount + route transition) + `pumpAndSettle`; hậu kiểm sau trace giữ nguyên. **Đối chiếu framePolicy:** `grep framePolicy` trên `integration_test/perf_ritual_test.dart` (PERF-04) và toàn bộ `integration_test/` — 0 kết quả: PERF-04 KHÔNG đặt `binding.framePolicy` nên PERF-05 không phải đặt. File perf không chạy được tại máy này (cần thiết bị) — `dart analyze integration_test/perf_masterpiece_test.dart`: No issues found. **Kiểm sau áp:** 2 file token test chạy lại XANH (52 ca, gồm T1-15/16). **tests.lock:** băm lại 3 file — `perf_masterpiece_test.dart` → `a2200004cfc1b2dc6a6e9c4d804e4128afe6619c97d2da572bdbe048b9d50ce6`, `paper_fox_tokens_dark_test.dart` → `0f49bf7f4f8790f1fef0806b3849b6e1e0a7600a00f3d76afa94499adc3fcba7`, `paper_fox_tokens_test.dart` → `fdfafcbd6914e262373204a68b810fecbd65529bf8fcb5bd24623ba8f3bc9b11`; vẫn 110 mục, `verify_tests_lock: OK`; sha256 của chính `harness/tests.lock` = `08f2137d280e196787385a1d3fcb754e6be8a19f0753c9a3fbb81dbd3ab76f23`. Không push.
- UI-3.1 PR feat (13/12/2026): cài đầy đủ contract UI-3.1 §2 trên nhánh `feat/ui-3-1` (rẽ từ head test `0507800d`, chồng lệ; base PR = main). **completion_screen.dart:** hộp tranh = bề ngang nội dung × 50% chiều cao vùng cuộn khả dụng (LayoutBuilder đặt đúng vùng Expanded, `boxHeight = constraints.maxHeight * 0.5`, không làm tròn); hàm thuần `completionRenderRect` (contain) + `_trackImage` giữ tỉ lệ ảnh từ ImageStream (trước đây dispose ngay), `didUpdateWidget` reset aspect khi đổi ảnh; mộc 56 → 36dp neo theo rect tranh render thật (`Positioned(left: render.right - 44, top: render.bottom - 44)` = oracle §0.3), monogram `titleMedium` noScaling; nghi thức masterpiece riêng một controller 2.800ms (`masterpieceRitualTotalMs`; pha: ép phẳng 0–600 → mộc vàng 600–1200 → truyện 1200–1900 → vòng sáng 1900–2500 → lắng 300), bức thường giữ nguyên 1.800ms/UI-3; mộc vàng vòng kép (ngoài 3, khe giấy 2, trong 1,5) — cả hai vòng nằm TRONG lớp Transform mang Key `completion-seal-glow` (con trực tiếp của mộc mang Key `completion-seal-masterpiece` theo erratum PR #138; glow có mặt từ frame đầu ở pageTurn/crossFade, BỎ hẳn ở sealOnly → trang trí tĩnh; mộc thường 0 lớp Transform/Opacity bên trong, masterpiece đúng +1). **puzzle_select_screen.dart:** viền tile masterpiece 2px `masterpieceGold` (thay colorScheme.primary), pill nền `disc` + viền vàng 1,5px + chữ `ink`; tile solved masterpiece dùng mộc vàng `_TileSealMasterpiece` (Key `tile-seal-masterpiece`, vòng kép ngoài 2/khe 2/trong 1, khuôn DecoratedBox trần như mộc thường) thay `_TileSeal`, nhánh locked vẫn thắng trước. **Golden §4.3.7:** sinh bằng `--update-goldens` chạy CẢ FILE trên 4 file test — tạo lại `completion_light.png` `d8f9ed5c…`, `completion_dark.png` `9adcf6ad…`, `puzzle_select_masterpiece.png` `d504582f…`, `puzzle_select_masterpiece_dark.png` `81ce485e…`; MỚI `completion_masterpiece.png` `8e9337ae…`, `completion_masterpiece_dark.png` `dc90c11c…`; đối chiếu sha256 toàn thư mục goldens trước/sau: ngoài 6 file này mọi golden byte-identical. **tests.lock:** 110 → 112 mục (cộng 2 golden mới, cập nhật 4 hash), `verify_tests_lock: OK`, sha256 của chính tests.lock = `d898d5cf…`. **Cổng:** nhánh `UI-3.1` mới trong `tool/check_e_step.sh` (tồn tại file + không skip + UI31-T1-01..16 đúng 1 lần ở file ghim và không lạc file khác + PERF-05 + awk 2 call site truyền `.masterpiece` trước `onPlayAgain` + 0 hằng `isMasterpiece:` + TextStyle masterpieceGold = 0 ở 2 thư mục + cấm màu thô/filter + khóa thresholds + tests.lock đủ mục) → `check_e_step: OK for UI-3.1`; cộng 1 dòng vào `precheck_s4` trong `tool/evaluate.sh`; cộng mục UI-3.1 vào `harness/MUSE_STEPS.md`. **Kiểm chứng tại máy:** `flutter analyze` 2 file lib sạch; toàn suite **632/632 XANH** (đúng tổng dự kiến sau PR test); evaluate: PASS validator + engine purity + tests lock + analyze + unit tests & coverage + engine coverage ≥80%, DỪNG ở cổng integration tests vì máy này không có thiết bị ("No supported devices connected" — lỗi môi trường có từ trước, cổng precheck nằm sau cổng integration nên evaluate không chạy tới; cổng UI-3.1 đã chạy riêng OK). **Mutant §12 (hoàn nguyên byte-identical sau mỗi mutant, hash completion_screen.dart về `685047fb…`):** (i) controller masterpiece 2.800 → 3.200ms → T1-08 + T1-14 ĐỎ; (ii) gỡ lớp glow → T1-08 ĐỎ; (iii) tô vàng tên tranh → T1-08(c) + T1-11 ĐỎ; (iv) masterpiece dùng mộc thường → T1-08/09/10/11/14 ĐỎ. **§7 tự kiểm:** awk call site = 2; grep `isMasterpiece: (true|false)` trong `lib/` = 0; grep TextStyle chứa masterpieceGold ở `lib/features/completion/` + `lib/features/puzzle_select/` = 0; `Color(0x`/`Colors.` trong `lib/features/` = 0; filter/shader trong `lib/features/completion/` = 0. **Điểm lệch contract phát hiện: KHÔNG.** Hai quyết định cài đặt ghi rõ để soát: (1) vòng kép của mộc vàng màn hoàn thành nằm trọn trong lớp glow (luật "trang trí vàng sáng lên" §0.4/§2.5 + hiệu số lớp +1 của erratum buộc cách này — vòng là phần tử của cây con glow, monogram nằm ngoài); (2) `dart format` chạy trên 2 file lib đã sửa (không đụng file test đã khóa). PNG golden chỉ sinh tại worktree — connector không đẩy được PNG, phòng đẩy qua git trên PC Paul. Không push.
- UI-3.1 §6.2 — phiên cổng chính thức (14/12/2026): sau merge feat PR #139 (main `75b8d07f`) + bước 9 PASS, phiên đo đầu 13/12/2026 trượt ở cả hai nấc (PERF-04 rasterizer ~62–66 ms) nhưng phép phân định mã cũ cho thấy chính mã đối chứng `742d8612` (từng đạt 14,954 ms ngày 11/12) cũng trượt cùng chữ ký stall trên cùng A23, và erratum PR #140 (main `64006a26`) đã cộng §0.5(6) + phân loại phiên 13/12 là KHÔNG HỢP LỆ DO MÔI TRƯỜNG. Paul tự khởi động lại A23 + đổi cáp USB sáng 14/12; khối đối chứng độc lập 05:25 ĐẠT (12,705 / 13,496 ms). Phiên cổng chính thức 07:07–08:31 AEDT trên main `64006a26`, A23 thật R58T32YKR0E, 22/22 lượt exit 0: đối chứng đầu phiên ĐẠT (build 14,579 / rasterizer 11,784), PERF-05 ở `crossFade` ĐẠT (10,108 / 9,689), PERF-04 đo lại ở `crossFade` ĐẠT (13,514 / 12,342), đối chứng cuối phiên ĐẠT (13,850 / 13,082) — phiên HỢP LỆ theo §0.5(6), không kích hoạt hạ nấc, `configuredTier` khóa = crossFade (không đổi code). **Cổng phát hành §6.2 của UI-3.1 ĐẠT — UI-3.1 khép toàn bộ phần cổng.** Hồ sơ: `~/workspace/puzze-game/ui31-gatesession-2026-12-14/GATE-SESSION-REPORT.md`. Còn lại ngoài cổng: nghiệm thu trải nghiệm của Paul trên A23 (bức thường + masterpiece, hai theme, TalkBack thủ công §6.2) — chốt cuối thuộc về Paul.
- UI-5 PR contract (14/12/2026): contract `harness/contracts/UI-5.md` — màn hình chính thành "Bàn đọc & Tủ lưu trữ" (Hướng 3 của Carbon + 3 tinh chỉnh; Paul chốt hướng 18:23 AEDT 14/12/2026, chốt OP thay hẳn màn chọn tranh 18:29) qua cổng thiết kế Opus (verdict tại `~/workspace/puzze-game/api-review-shelf-gate/verdict-1.md`: X1–X5 + Q1–Q8 + 14 ràng buộc — thi hành đủ trong contract). §0 trình Paul duyệt gồm: bảng nguyên văn chữ mới C1–C9 (tiếng Anh, theo mô hình mua thật — một gói toàn cục `level1_pack`/`level1` tại store_config.dart:17–23, predicate `accessiblePuzzleIds` accessible_puzzles.dart:25; cấm "Full Edition" và chữ mua-theo-theme theo X1), bảng nhãn semantics ghim lại (hậu tố `, expanded|, collapsed` cộng cuối nhãn UI-4 §1.4 + thuộc tính `expanded` — đã kiểm SDK có `SemanticsProperties.expanded` tại semantics.dart:1868; nhãn cũ là tiền tố nhãn mới để hai flow Maestro khóa chạy không sửa), và 9 điểm phòng tự quyết kê khai (lớn nhất: XÓA lớp `PuzzleSelectScreen` ở feat sau khi trích `PuzzleTile` — 16 file test khóa đụng nó, phân loại nhóm A assert-điều-hướng/nhóm B pump-độc-lập tại §1.5; ứng viên Suggested KHÔNG lọc bằng cổng Level 2 vì người chưa mua bị gate (0,0) khóa ở mọi theme — gate.dart:24 — đọc nguyên văn Q1.4 thì tập ứng viên luôn rỗng; giữ nấc D4 của UI-4 trên folio; diễn giải Q4.4). Đặc tả: Bàn đọc hai trạng thái (đích Continue dùng lại `computeContinueCard` nguyên luật; gợi ý bằng hàm thuần mới `computeSuggestedPrint` — thứ tự catalog, predicate truy cập ∧ chưa giải; ẩn khi tập ứng viên rỗng), folio triptych (ô 3 phủ 75% + đĩa khóa theo predicate, focal từ trường manifest mới `focal: [x, y]` kẹp [-1, 1], mặc định tâm; dữ kiện 15 tranh mặt tiền do phòng nội dung giao trong cùng bước, nghiệm thu bằng ảnh A23 §6.2), accordion một ngăn (mặc định đóng hết khi mở app, ensureVisible neo đầu ngăn, Back đóng ngăn, ruột ngăn trích widget tile + `computePuzzleCards` cấm sao chép, vạch mực "The Level 1 Pack unlocks all remaining prints" đặt theo dữ kiện freeCount, rớt 2→1 cột ở tỉ lệ chữ ≥ 1.4 đo bằng `scale(14)/14`), ngang hai cột gọi chung `completionUsesTwoColumns` của erratum UI-3.1 (điều kiện tiên quyết: hàm phải đã lên main — tại main `12944b8a` chưa có trong code; cấm sao chép biểu thức, cổng §7 grep gác), ngoài điều kiện thì nội dung tối đa 640 dp căn giữa, decode một chiều theo công thức Q7 (hàm `shelfDecodeWidth`, trần 600; ví dụ kiểm 123×132 @4:3 @dpr 2.81 → 495) + dựng lười sliver. Test viết trước: UI5-T1-01..31 ở 4 file mới (shelf_desk/shelf_folio/shelf_layout/focal_asset) + UI5-T2-01..02 cộng vào pipeline đã khóa; sửa khóa có kiểm soát ghim ở §4.3 (16 file §1.5 + pipeline + tối đa 3 ca ở 2 file theme_select); golden §5: tạo lại 4 theme_select + 6 puzzle_select (đổi bề mặt sang kệ-ngăn-mở, ghi rõ) + 3 golden mới (drawer ×2, landscape); tests.lock 112 → 119 mục dự kiến. Cổng §6: giả lập 5 AVD + hai flow Maestro khóa xanh nguyên byte (đỏ là DỪNG báo Paul, không sửa flow); A23 cổng phát hành (cold start, cuộn, mở/đóng 5 ngăn, PSS ở 3 điểm ghi số không đặt cổng số, ảnh 15 tranh + Bàn đọc hai hướng). Chờ: Opus soát contract → Paul duyệt §0 trên đúng head → PR test.
- UI-5 contract vòng sửa theo soát Opus-qua-API vòng 1 (14/12/2026): chuỗi soát 4 lượt (phần A §0+§1: verdict-2a + hoàn tất 2a2; phần B1 §2+§3: verdict-3a; phần B2 §4–§9: verdict-3b; phán quyết settle verdict-4) — tổng chi phí soát $2.09, sổ `~/workspace/puzze-game/api-cost-ledger.md`. Áp NGUYÊN VĂN theo §12 (mỗi khối "Cũ" đối chiếu khớp đúng một vị trí trong contract trước khi thay): Phần A đủ 10 mục (bất biến nhãn đổi thành giữ nguyên từng byte + đoạn `, masterpiece` là chèn giữa chuỗi; §0.3.1 bỏ hậu tố trạng thái — tín hiệu ngăn duy nhất là thuộc tính `expanded`; §1.4/§1.5/§1.6 siết theo; §0.5.8 ghim decode hai lượt; ca (d) viết lại nguyên văn ở §0.5.2; header + §0.1.1 ghi phụ thuộc cứng feat erratum UI-3.1; số phận `JigsawEmptyScreen` ở §0.5.1; tên 10 file golden giữ nguyên ở §1.4). B1 đủ 10 mục (điều kiện tiên quyết erratum ở §3; ô 3 khóa theo `ThemeCoverPrint.locked` + test đối chiếu `computePuzzleCards`; tương phản đĩa khóa tính trên hai nền cực trị; schema `focal` ghim nguyên văn; §2.4.1 cuộn neo bằng `addPostFrameCallback` + test ±1 dp và ngoại lệ đường quay về; §2.7.3 mở theo `openThemeId` không bắn callback + test đếm 0; vạch mực thành ba sliver + alpha 0.4; luật dòng đĩa 4 trường hợp ở §2.2). B2 đủ 11 mục (điều kiện tiên quyết ở §7; T1-20 cộng fixture TextScaler phi tuyến; T1-05 đếm folio bằng cuộn; T1-14 alpha đọc từ hằng `shelfLockVeilAlpha`; T2-02 gác tập focal 15 bản ghi + danh sách đỏ §4.2 thành T2-01..02; §7 ghim dòng ci.yml nguyên văn `bash tool/check_e_step.sh UI-5` chép từ dòng UI-4 tại main `12944b8a` dòng 116; grep cổng đổi mẫu `\b(125|25)\b` + cộng `shelf_layout.dart`; grep skip cộng pytest; T1-17 assert back lần hai bằng bản chụp đối chứng; §8 diff test rỗng tuyệt đối + tách điều kiện merge khỏi điều kiện xong bước). PHÁN QUYẾT SETTLE (verdict-4): chọn ĐƯỜNG THUỘC TÍNH — bác phần chữ nối nhãn của B1 mục 5 và phần đọc nhãn trong B2 mục 10; §2.4.5 áp theo nguyên văn (ii) của verdict-4 (giữ câu dẫn "nhãn tile theo §0.3.6"), §6.1 thay câu kiểm bằng nguyên văn (iii) (kiểm bằng thuộc tính `hasExpandedState`/`isExpanded`, nhãn khẳng định nguyên byte UI-4), §0.3.1 giữ bản Mới của Phần A mục 2. DỪNG chưa áp (thiếu văn bản duyệt, chờ phán bổ sung): thân ca UI5-T1-21 ở §4 vẫn assert hậu tố `, collapsed`/`, expanded` và tiền tố — trái §0.3.1 đã settle; chú thích "(nhãn mang `, collapsed`)" trong UI5-T1-23; dòng bất biến I4 ở §2 ("Nhãn cũ là tiền tố nhãn mới") đã stale theo §0.3 mới; hai chỗ diễn đạt lỏng về TalkBack ở §6.2/§9 ("trạng thái expanded/collapsed" — theo đường thuộc tính là trạng thái đọc qua thuộc tính, không phải chữ trong nhãn). Contract mới: 1903 dòng, sha256 eb4f662a…. Chờ Opus soát lại head mới của PR #145.
- UI-5 contract vòng bổ sung theo soát Opus-qua-API vòng 5 (14/12/2026): áp NGUYÊN VĂN 5 điểm của verdict-5 (mỗi khối "Cũ" đối chiếu khớp đúng một vị trí trên head `8e04d10b` trước khi thay): I4 viết lại thành "Nhãn folio giữ nguyên từng byte UI-4" (trạng thái ngăn chỉ qua thuộc tính `expanded`); thân ca UI5-T1-21 viết lại — assert nhãn bằng đúng chuỗi UI-4 (so sánh bằng, không `startsWith`), trạng thái qua `expanded` đổi theo chạm, mutant cộng chữ trạng thái → đỏ; UI5-T1-23 bỏ chú thích "(nhãn mang `, collapsed`)" — assert bằng `expanded == false` + không tile nào của ngăn được dựng; §6.2 TalkBack đọc nhãn nguyên dạng UI-4 + trạng thái từ thuộc tính `expanded`; §9 P7 diễn đạt lại theo đường thuộc tính. Grep dọn dẹp toàn contract sau khi áp: `, collapsed`/`, expanded` chỉ còn ở mutant cộng-chữ của T1-21 (loại được phép), tham số `expanded:` trong đoạn mã SemanticsProperties §2.4.5 (cú pháp code, không phải nhãn), khẳng định cấm ở §6.1 và §0.3.1; `tiền tố` chỉ còn ở ngữ cảnh tiền tố test `UI5-` — không chỗ sót ngoài phạm vi. Contract mới: 1918 dòng, sha256 110137e4…. Chờ Opus soát lại head mới của PR #145.
- UI-5 contract vòng XÁC NHẬN CUỐI theo soát Opus-qua-API vòng 6 (14/12/2026): áp NGUYÊN VĂN 7 mục CHỈNH của chuỗi verdict-6 (verdict-6-confirm + verdict-6b + verdict-6c) — tổng chi phí vòng xác nhận $0.78, sổ `~/workspace/puzze-game/api-cost-ledger.md`. Mỗi khối "Cũ" đối chiếu khớp đúng một vị trí trên head `f05b92a9` trước khi thay (14 khối, áp sạch cả 14, không mục nào phải dừng): (1) §2.4.5 cộng câu phạm vi — "không bao giờ null" chỉ áp khi kệ nối dây ngăn (có `puzzleProvider`), chế độ không nối dây thì node folio không mang `expanded`; (2) §7 sửa tiên quyết erratum — erratum merge trước PR **feat** (không phải PR test), PR test không phụ thuộc (ca dùng hàm nằm trong danh sách đỏ §4.2); (3) §1.5 nhóm C trỏ đúng §2.4.1 và gộp ca cuộn-tile-đầu vào UI5-T1-15 (i) kèm mutant bỏ cuộn; (4) đếm `theme_selected` gán ID UI5-T1-22 (i)+(ii) — sửa hàng E1, đoạn §2.7.2 và thân ca T1-22 (đếm chuỗi chạm mở A → mở B → đóng B → quay về; dựng `openThemeId` = theme 2 thì cả hai callback = 0); (5) UI5-T1-14 viết lại theo §2.3 — nền hợp = token `surface` ở alpha `shelfLockVeilAlpha` phủ lên #000000 và #FFFFFF lấy tương phản nhỏ hơn, ở cả Light và Dark; hai chỗ §2.3 đổi `0.75` cứng thành hằng `shelfLockVeilAlpha`; dòng Feat §7 cộng hằng `shelfLockVeilAlpha` = 0.75 vào `shelf_layout.dart`; (6) §6.1 đọc nhãn folio bằng `adb shell uiautomator dump` (đóng + sau chạm mở, nguyên byte UI-4), thuộc tính `expanded` chứng minh ở UI5-T1-21 (widget) và TalkBack §6.2 — đoạn "Cách đọc cờ" chuyển nguyên văn về thân T1-21 kèm điều kiện PR test ghi file:dòng SDK; (7) dòng Feat §7 cộng file khai báo lớp `JigsawEmptyScreen` (chỉ xóa theo điều kiện grep §0.5.1, ghi đường dẫn + kết quả grep trong mô tả PR feat). Contract mới: 1936 dòng, sha256 91da556c…. Chờ Opus soát lại head mới của PR #145.
- UI-3.1 erratum feat (14/12/2026): Nhánh ngang hai cột cho màn hoàn thành — PR test #146 đã đóng không merge (Paul duyệt code owner 7693255226 trên head `e7e07832`; bộ ca UI31-T1-17..20 + `harness/tests.lock` 115 mục mang nguyên văn sang nhánh feat, diff `test/` + `tests.lock` giữa hai nhánh rỗng). Cài đặt trong `lib/features/completion/completion_screen.dart` đúng erratum §2.1 khoản (1)–(7): hàm thuần `completionUsesTwoColumns(Size)` đọc `MediaQuery.sizeOf` (`width > height && height < 480`; hai khóa `completion-landscape-row` / `completion-landscape-text-scroll`); nhánh ngang là `Row` trong cùng vùng cuộn — cột trái hộp `max(0, (regionWidth − 48) × 0.5)` × `max(0, regionHeight − 40)` không cuộn, cột phải `Expanded` với `SingleChildScrollView` riêng cao bằng hộp chứa tên → truyện → Time; mộc neo rect render, nghi thức, hộp lỗi/thiếu ảnh dùng chung cơ chế nhánh cột đơn (khoản (4)–(6)); hành vi dọc giữ nguyên từng byte (mọi golden dọc đã khóa không đổi byte và xanh trong suite). Cổng §7: nhánh `check_e_step.sh UI-3.1` mở rộng đúng §4.4 (file test ngang + 2 golden ngang vào danh sách tồn tại và danh sách tests.lock; UI31-T1-17..20 đúng một lần trong `completion_landscape_test.dart`; file ngang vào tập ghim của kiểm nowhere-else — nay sáu file; không nới hay đổi assert cũ nào); `harness/MUSE_STEPS.md` cộng lệ môi trường sinh golden nguyên văn (chép từ progress của PR #146). ci.yml: KHÔNG cần dòng mới — dòng `bash tool/check_e_step.sh UI-3.1` đã có trên main (`.github/workflows/ci.yml:118`), nhánh cổng mở rộng tại chỗ nên cùng một dòng gác cả phần erratum. Kiểm chứng tại máy (Flutter 3.50.1, VM worktree): `flutter analyze` sạch toàn dự án; toàn suite **636/636 PASS**; `verify_tests_lock` OK (115 mục); `check_e_step.sh UI-3.1` OK; **12/12 mutant** của erratum §5 đỏ đúng ca (T1-17 ×4: giữ cột đơn / boxWidth 428 / boxHeight 96 / cuộn chung; T1-18 ×4: bỏ vế height<480 / bỏ vế width>height / ngưỡng <=480 / bỏ sàn max(0,…); T1-19 ×2: mộc thường cho masterpiece ngang / hộp theo luật cũ; T1-20 ×2: bỏ nghi thức ở ngang / lớp truyện kẹt opacity 0.5), lib hoàn nguyên byte-identical sau mỗi mutant (sha256 `completion_screen.dart` sau hoàn nguyên `faff658e…`). §6.2 bổ sung của erratum (nghiệm thu ngang trên A23) là cổng phát hành sau merge, không chặn merge; cổng PERF không mở lại, không đo lại theo erratum.
- RAMP-1 PR test (14/12/2026): 3 file test mới theo contract §4.1 — `test/features/puzzle_select/ramp_position_test.dart` (unit: các ca vị trí/dải/fallback + hồi quy computePuzzleCards), `test/features/mode_select/ramp_mode_select_test.dart` (widget: cờ masterpiece thắng mặc định ramp; bức thường vị trí 18 mở ở 6 chip vẫn tự do; mở lại không nhớ lựa chọn SA-J3-3), `test/features/app_shell/ramp_shell_test.dart` (shell: mỗi lần mở mang mặc định theo vị trí của chính bức đó; bức vị trí 10 có save dở cỡ 3 vẫn mở ở 4, save không bị đụng, chọn lại 3 gặp popup Continue/New game như hôm nay). **Nguồn `defaultGridSize` của ca widget vị trí 18 (điều kiện mutant M-06a/b ở §5):** ca KHÔNG hardcode giá trị shell truyền — ca tự gọi hàm thuần tra dải ở vị trí 18 rồi truyền kết quả vào màn, đúng cách shell §2.5 sẽ làm; ghi rõ ở header file test và thân PR. **Stub tối thiểu (§4.1/S13, chỉ chèn thêm, không sửa thân hàm nào):** `puzzle_progress.dart` cộng `positionInLevel` → null, `rampDefaultGridSize` → `gridSizes.isEmpty ? null : gridSizes.first`, `RAMP_LEVELS = {1}` (tên hằng do §2.4 ghim nên kèm `// ignore: constant_identifier_names` đích danh — analyze toàn repo sạch, 0 issue); `mode_select_screen.dart` cộng tham số `defaultGridSize` (initState cố ý chưa đọc); KHÔNG chạm `lib/app.dart`, KHÔNG sửa thân `computePuzzleCards`. **Kết quả tại máy:** toàn suite **646 ca — 637 xanh / 9 đỏ, đúng danh sách đỏ thiết kế §4.1** (số tái hiện được: hai lần chạy độc lập sau khi áp verdict soát test vòng 1, head `32a0d93a`, 66 file test, `verify_tests_lock: OK`; khớp 632 ca của UI-3.1 feat + 14 ca RAMP-T1-01..14; con số 668 ca / 659 xanh ghi lúc mở PR không tái hiện được, không rõ nguồn, giữ lại để truy vết nhưng không phải số hồ sơ; cột đỏ không đổi): đỏ 01 (chỉ ở tổ hợp gridSizes [6, 4, 3]: stub trả 6 thay vì 3), 02, 03, 04, 06, 10, 11, 13 (đỏ tại assert chip mặc định), 12; xanh trên stub 05, 07, 08, 09, 14. Mọi ca đỏ đều là TestFailure tại đúng assert thiết kế (đã đọc thông điệp từng ca), không ca nào đỏ vì crash/finder. **Kiểm §12 bằng proto-feat tạm (worktree vứt đi, không thuộc PR):** cài feat đúng §2 (đếm vị trí thật, tra dải thật, computePuzzleCards gọi hàm dùng chung, initState đọc defaultGridSize, shell tính + truyền) → **cả 14 ca XANH** (bộ test thỏa được, không ca nào đỏ vĩnh viễn; chạy lại T1-08 và T1-13 trên proto-feat sau khi áp verdict soát test vòng 1 — gồm 3 assert mới của T1-13 về elapsedMs, trayOrder và không có save cỡ 4 — vẫn XANH); 5 mutant điểm chết đúng ca §5 giao: M-B1 (biên 8→7) → ca 01 đỏ; M-07 (bỏ kiểm RAMP_LEVELS) → ca 07 đỏ; M-06a (nhánh ≥18 trả first) → ca 03 VÀ ca widget vị trí 18 cùng đỏ (nhờ cách lấy defaultGridSize nêu trên); M-14b (gán position − 1) → ca hồi quy đỏ; M-05 (đảo ưu tiên initState) → ca cờ-masterpiece đỏ; file proto hoàn nguyên byte-identical sau mỗi mutant. **§4.3 — KHÔNG sửa khóa mục nào, căn cứ đo thật:** WID-MP-05 bơm ModeSelectScreen trực tiếp, không truyền defaultGridSize → hành vi SA-PS-7 nguyên vẹn, giữ nguyên không sửa; chạy 7 suite kề trên proto-feat (masterpiece_flow, unlock_flow, analytics_flow, word_play, masterpiece_mode_select, mode_select_hook, puzzle_view_model — 50 ca) XANH toàn bộ → không dòng assert shell nào bị hành vi mới làm đỏ thật, nên không có sửa khóa shell; golden `mode_select_dark.png` trên proto-feat giữ nguyên byte (sha256 `65ef5808…` trước/sau, suite golden 15/15 xanh). **tests.lock:** 112 → **115 mục** (cộng 3 file mới: ramp_position `b0c6524d…`, ramp_mode_select `32344282…`, ramp_shell `4636395b…`), `verify_tests_lock: OK`. **ci.yml:** KHÔNG đổi ở PR test — theo §7 contract RAMP-1, dòng `bash tool/check_e_step.sh RAMP-1` thuộc PR feat, cùng nhánh cổng check_e_step RAMP-1 do PR feat cài. File soạn sẵn `~/workspace/puzze-game/ci-ramp1-for-paul.yml` (chèn đúng 1 dòng sau dòng UI-3.1 trong khối S4 pre-checks, YAML parse OK, sha256 `5856a4b2…`) được giữ lại để dán + commit qua Chrome lên nhánh feat/ramp-1 sau khi nhánh cổng đã có trên nhánh đó.
- RAMP-1 PR feat (14/12/2026): PR test #144 đã ĐÓNG không merge sau khi Paul duyệt trên đúng head `fc185539` (comment `7691032599` của chính Paul trên PR #144: "Paul duyệt PR test RAMP-1 (head fc185539)"); nhánh feat `feat/ramp-1` rẽ từ main `12944b8a`, mang nguyên văn bộ test của PR test (3 file RAMP-T1 + tests.lock 115 mục — diff `test/` + `harness/tests.lock` giữa nhánh test `fc185539` và nhánh feat RỖNG). **Cài đặt đúng contract §2:** `puzzle_progress.dart` — `positionInLevel` cài thật (đếm theo thứ tự truyền vào, chỉ đếm asset đúng level, 1-based, null khi không thấy); `computePuzzleCards` tách ra gọi chính hàm này cho trường `position` (bỏ đếm `cards.length + 1`; output không đổi — RAMP-T1-14 ghim); `rampDefaultGridSize` cài thật đúng chữ ký đặt tên đã ghim (rỗng → null; level ∉ `RAMP_LEVELS = {1}` hoặc position null → `gridSizes.first`; đích theo dải 1–8 → 3 / 9–17 → 4 / ≥ 18 → 6, đích ∉ config → first). `mode_select_screen.dart` — `initState` đọc `defaultGridSize` theo thứ tự ưu tiên §2.2: SA-MP-4 (cờ) → ramp → SA-PS-7; giá trị không nằm trong `gridSizes` thì giữ SA-PS-7. `lib/app.dart` — `_openPuzzle` hoist `themeAssets` ra khỏi khối try, tính `positionInLevel(themeAssets, asset.id, asset.level)` + `rampDefaultGridSize(...)` tươi mỗi lần mở và truyền `defaultGridSize: resolved` (kể cả asset có cờ — màn tự bỏ qua ở nhánh masterpiece). **Cổng §7:** nhánh `RAMP-1` mới trong `tool/check_e_step.sh` đúng định nghĩa contract (tồn tại 3 file lib + 3 file test; không skip; RAMP-T1-01..14 đúng 1 lần ở đúng file §4.1 — khai báo test trong các file này xuống dòng nên phép đếm chạy trên bản nối dòng, cùng mẹo với nhánh engine ở cuối script; `positionInLevel` định nghĩa đúng 1 lần trong `lib/` ở puzzle_progress.dart; thân `computePuzzleCards` có lời gọi + hết `length + 1` + trường `position:` gán từ lời gọi; `rampDefaultGridSize`/`RAMP_LEVELS` có mặt; `defaultGridSize` có mặt ở mode_select_screen và cả ba định danh ramp vắng ở đó; tests.lock đủ 3 file) → `check_e_step: OK for RAMP-1`; cộng 1 dòng `check_e_step.sh RAMP-1` vào `precheck_s4` trong `tool/evaluate.sh`; cộng mục RAMP-1 vào `harness/MUSE_STEPS.md`. **Ghi rõ cách trích thân hàm theo §7:** awk trích từ dòng khai báo `computePuzzleCards(` tới dòng đầu tiên khớp `^}` — đọc `^}` là TRỌN DÒNG (`^}$`) vì chữ ký nhiều dòng của chính hàm chứa dòng `}) async {` bắt đầu bằng `}` (đọc nguyên văn sẽ cắt ngay trong chữ ký, thân trích rỗng và cổng không bao giờ qua được); cách trích đã ghi vào chú thích của nhánh cổng. **Kiểm chứng tại máy:** `flutter analyze` sạch (No issues found); toàn suite **646/646 XANH** (632 ca cũ + 14 ca RAMP-T1); `verify_tests_lock: OK` (115 mục); validator manifest PASS (0 error, chỉ 4 warning ngoại lệ đã duyệt từ trước); golden `mode_select_dark.png` không đổi byte (không file golden nào trong diff). **Mutant §5 — chạy TỪNG mutant riêng lẻ trên head feat, hoàn nguyên byte-identical sau mỗi mutant (sha256 3 file lib khớp trước/sau: puzzle_progress `862a6c18…`, mode_select_screen `1cddc258…`, app.dart `5aa4c6fa…`): 20/20 CHẾT** — M-B1 (biên ≤8→≤7) → T1-01 đỏ; M-B2 (≤8→≤9) → T1-02; M-B3 (≤17→≤16) → T1-02; M-B4 (≤17→≤18) → T1-03; M-04a (nhánh ≥18 trả first) → T1-04; M-04b (nhánh ≥18 trả cỡ kề 4) → T1-04; M-06a (nhánh ≥18 trả first) → T1-03 + T1-06 (ca 06 lấy defaultGridSize bằng lời gọi `rampDefaultGridSize` thật nên chết cùng); M-06b (nhánh ≥18 trả 4) → T1-03; M-07 (bỏ kiểm RAMP_LEVELS) → T1-07; M-09a (thiếu đích trả cỡ lớn nhất) → T1-09; M-09b (thiếu đích trả hằng 3) → T1-09; M-09c (thiếu đích trả cỡ gần nhất) → T1-09; M-10 (màn nhớ lựa chọn lần trước bằng biến static) → T1-10; M-12 (bỏ lọc level trong positionInLevel) → T1-12; M-05 (đảo ưu tiên initState, default trước masterpiece) → T1-05; M-11a (shell truyền first) → T1-11 + T1-13; M-11b (shell tính một lần dùng lại) → T1-11; M-13 (shell truyền cỡ của save dở) → T1-13; M-14a (computePuzzleCards tự đếm lại) → cổng tĩnh §7 FAIL đúng thiết kế trong khi T1-14 vẫn xanh; M-14b (gán position − 1) → T1-14. **ci.yml:** KHÔNG nằm trong lượt push này — file soạn sẵn `~/workspace/puzze-game/ci-ramp1-for-paul.yml` đã đối chiếu: sha256 `5856a4b2…`, diff so với ci.yml hiện tại đúng +1 dòng `bash tool/check_e_step.sh RAMP-1` sau dòng UI-3.1, YAML parse OK; chờ phòng chính dán + commit qua Chrome của Paul lên nhánh `feat/ramp-1` rồi đọc ngược hash khớp byte (theo §7). §6.1 giả lập + §6.2 nghiệm thu A23 của Paul chạy sau merge như lệ.
- RAMP-1 PR feat — áp CHỈNH-1 của verdict Opus soát PR #147 (14/12/2026): dòng grep `r1_defs` trong nhánh RAMP-1 của `tool/check_e_step.sh` thay bằng regex rộng của verdict (bắt mọi dạng định nghĩa `positionInLevel` — gồm dạng không-nullable, thụt lề, `static` — và loại lời gọi `return`/`await`/`yield`), vì regex cũ `^int\? positionInLevel\(` để lọt định nghĩa thứ hai che hàm import. Sau khi áp: (1) `check_e_step.sh RAMP-1` vẫn **OK**; (2) mutant cổng phụ: chèn dòng định nghĩa giả `int positionInLevel(List<PuzzleAsset> a, String b, int c) => null ?? 0;` vào cuối `lib/app.dart` → cổng **FAIL đúng thiết kế** (báo 2 định nghĩa), hoàn nguyên byte-identical (sha256 `lib/app.dart` về `5aa4c6fa…`), cổng chạy lại OK; (3) chờ CI 5/5 trên head mới của PR #147; **ci.yml không đổi** ở lượt này.
- UI-3.1 ERRATUM-2 mở (14/12/2026): Paul nghiệm thu §6.2 bổ sung của erratum-1 trên A23 thật (main `e5961161`, hồ sơ `ui31-landfix-accept-2026-12-14/RESULT.md`) — nhánh ngang ĐẠT luật erratum-1 nhưng tranh vẫn chưa đủ lớn; **Paul quyết 21:35 AEDT 14/12/2026: ở ngang, tranh phải "to hơn nữa, gần bằng nửa màn hình"**. Chẩn đoán: 856×384 bị chrome ăn 192 dp (AppBar 56 + cụm nút ghim đáy toàn bề ngang 136) → hộp erratum-1 chỉ 404×152, render 200×152 (23% bề ngang, 40% chiều cao màn). Erratum-2 dời cụm nút vào đáy cột phải: regionHeight 192 → 328, hộp 404×288, render ≈379×288 (44,3% bề ngang, 75% chiều cao). Cổng thiết kế Opus-qua-API soát bản thảo: verdict CHỈNH 9 mục C1–C9 + phán 4 điểm mở (a) giữ bất biến nút ngoài Listener + rào chạm hộp tranh/tầng chữ ở T1-21; (b) không luật sàn — tầng chữ Expanded co tới 0, ghim không-tràn ở đúng 3 tổ hợp (856×384 textScale 1,0 / 2,0; 800×220 textScale 1,0); (c) loại hướng bề mặt 800×90, mutant sàn chuyển sang hàm thuần `completionLandscapeBoxSize` + UI31-T1-24 ở file test riêng; (d) cổng PERF không mở lại, cộng 1 lượt spot-check PERF ở ngang vào §6.2. Đã áp toàn bộ vào contract (cộng khối erratum-2 ở §2.1, §4.5, hàng mutant §5, bổ sung §6.2, phạm vi §7, ghi nhận §9.7) và kiểm chứng §12: diff từng khối so với verdict khớp nguyên văn (C1–C9 + các khối của bản thảo), rà nhất quán nội tại (định nghĩa regionHeight mới, mốc neo đáy nút theo vùng nội dung sau padding 16 dp, `image == null` thống nhất, lý do đỏ của T1-19 đã sửa, bảng mutant T1-23 đã sửa). Contract mới: 2.123 dòng, sha256 e4b1f239…. Hồ sơ cổng: `~/workspace/puzze-game/api-review-ui31-landfix2-gate/`. Chờ Opus soát PR contract erratum-2.
- UI-3.1 ERRATUM-2 PR #149 vòng sửa theo verdict soát của Opus (14/12/2026): đã áp nguyên văn 3 mục CHỈNH C10–C12 — C10 sửa thân ca + bảng mutant UI31-T1-23 ở §4.5-C và dòng §5 (fixture 1:1: hộp 404×288, render 288×288; mutant kéo giãn lấp hộp thay cho số 378,9 của tranh 1600×1216 do T1-17/T1-22 ghim); C11 sửa câu về việc gọi hàm `completionLandscapeBoxSize` ở §4.5-C/T1-24 (test widget chỉ khóa số, việc gọi do assert grep khóa) + cộng assert grep vào §4.5-B và §7 (completion_screen.dart chứa `completionLandscapeBoxSize(` ít nhất 2 lần); C12 sửa cấu trúc danh sách đỏ ở §4.5 (gạch đầu dòng riêng cho T1-17..23, T1-19, T1-24). Đã diff kiểm chứng từng khối so với verdict + rà nhất quán dẫn chiếu T1-23/T1-24/grep ở §2.1/§4.5/§5/§7/§9.7. Chờ Opus xác nhận lại + Paul duyệt PR #149.
- UI-5 PR feat (15/12/2026): cài feat thật trên nền PR test #150 (head c662ffb) + hai erratum của phán quyết phân xử Opus (api-review-ui5-feat-adjudication verdict-1 + verdict-2-continuation) áp vào contract ngay trong PR này (§4.3-E1, §4.3-E2, Q2.4 đảo vai, thân UI5-T1-14 viết lại, §7 cộng 2 dòng checklist). Nội dung: theme_progress điền thật coverPrints (tối đa 3 bản level-1 đầu, locked từ accessiblePuzzleIds) / masterpieceTitle / masterpieceSolved / freeCount từ config + computeSuggestedPrint (ứng viên level 1 ∧ accessible ∧ chưa solved, thứ tự catalog, KHÔNG lọc cổng Level 2 theo §0.5.2 được Opus chấp nhận) + AssetSuggestedProgressProvider (hỏi entitlement mỗi lần nạp); trích PuzzleTile + AdaptiveThumbImage ra lib/features/puzzle_select/puzzle_tile.dart và XÓA hẳn lớp PuzzleSelectScreen; theme_select_screen viết lại (masthead C1, Bàn đọc Continue→Suggested, folio accordion một ngăn, ngăn tile, ngang hai cột dùng chung completionUsesTwoColumns import từ completion_screen, cap 640, ngưỡng chữ 1.4 qua shelfTextScaleRatio); app.dart nối lại mọi đường về kệ + openThemeId (E1–E7) + _DrawerPuzzleProvider (short-circuit theme không asset level-1 — cam kết của _openTheme cũ, WID-JP-12 phụ thuộc: bản pump trần không fake store/DB, DAO production không trả lời ở môi trường đó, đo thực nghiệm ENT OK / DAO TIMEOUT); JigsawEmptyScreen GIỮ NGUYÊN theo điều kiện grep §0.5.1 (ca WID-JP-12 còn tham chiếu lớp ở jigsaw_play_test.dart — điều kiện xóa không thỏa; kết quả grep ghi ở mô tả PR). §4.3-E1 thi hành (bảng Cũ → Mới rút gọn theo luật; nguyên văn đầy đủ ở diff PR): Nhóm A — nav_guard_test INT-NG-05 (2 assert) + INT-NG-06 (1 assert) và ramp_shell_test dòng 116 + 196: Cũ `expect(find.byType(PuzzleSelectScreen), findsOneWidget);` (và biến thể skipOffstage ở INT-NG-05) → Mới: comment `// SỬA-KHÓA UI-5 E1 (§4.3): tap theme mở ngăn tại chỗ, không đẩy route.` + `expect(find.bySemanticsLabel('Puzzle 1, Title <id>', skipOffstage: false), findsOneWidget);` chép nguyên văn biểu thức thân ca INT-NG-02 đã khóa, id lần lượt animals_1_01 / landscapes_1_01 (INT-NG-05), animals_1_01 (INT-NG-06), ramp_1_01 (ramp_shell ×2). B1 — xóa dòng import puzzle_select_screen.dart ở đúng 10 file test (analytics_flow, completion_flow, masterpiece_flow, nav_guard, ramp_shell, unlock_flow, word_completion_flow, jigsaw_play, word_play_artwork, shelf_folio) + lib/app.dart. B2-xóa — dòng `expect(find.byType(PuzzleSelectScreen), findsNothing);` (và biến thể skipOffstage:false ở nav_guard INT-NG-02) tại: analytics_flow 1, completion_flow 1, masterpiece_flow 1, word_completion_flow 1, word_play_artwork 1, unlock_flow 2, nav_guard 7 (helper openAnimals, INT-NG-01/02/03×2/06), jigsaw_play 1, shelf_folio 4 (T1-17, T1-22(i), T1-22(iii), T1-24 — các expect nhiều dòng). B2-thay — jigsaw_play WID-JP-12: assert vắng mặt cũ → `expect(find.text('0 of 0 solved'), findsOneWidget);` (dòng đầu ngăn rỗng đã ghim ở WID-PS-06). shelf_folio comment header bỏ định danh lớp cũ (comment-only, bắt buộc bởi điều kiện grep = 0). Hash cũ → mới (tests.lock): analytics_flow 6e1ed246650c→36b73789b510; completion_flow d89f4a01926e→e3aeb83da5bc; masterpiece_flow 8be552f5bf34→ef74eebb641f; nav_guard 053059ca1033→4959fc88811c; ramp_shell 4636395bc9bb→203556a377c2; unlock_flow a854d68ff77d→f5e35c4848e6; word_completion_flow ad8c32d23f58→8b101cb7453f; jigsaw_play 17ef3cbe20ec→caa99967e782; word_play_artwork 925efe70921f→c83b3ef2fb56; shelf_folio (E1+E2 cùng file) 3176d8fec296→7af5176d8541. Điều kiện E1: grep PuzzleSelectScreen trong lib/ + test/ = 0 dòng ✓. Mutant M-E1 (handler tap theme đẩy route Placeholder thay vì mở ngăn): 29 ca ĐỎ gồm toàn bộ assert Nhóm A/B2/B3 (INT-NG-01..06, RAMP-T1-11/13, INT-UL-01/02/05/06/07/08, INT-MP-01, INT-CS-01..03, INT-WP-01..03, WID-AN-02..06/09, WID-JP-11/12) ✓ hoàn nguyên byte sau mutant. §4.3-E2 thi hành: kiểm thẩm quyền — §0 (dòng 27–305) KHÔNG ghim màu đĩa khóa (chữ disc ở §0 chỉ là pill C8, phần tử khác) → thuộc thẩm quyền phân xử, áp ngay; kiểm tiền đề — lib/theme/paper_fox_tokens.dart: Light surface 0xFFFAF5EA = disc 0xFFFAF5EA, Dark surface 0xFF241C14 = disc 0xFF241C14 → disc ≡ surface ở cả hai bộ ✓; code: ô khóa triptych đĩa tokens.ink, icon tokens.surface, shelfLockVeilAlpha giữ 0.75; T1-14 XANH với 8 số tương phản đo tại máy (script Dart độc lập, cùng công thức _contrast/_luminance của file test): Light (i) surface-trên-ink = 13.66; (ii) ink trên nền hợp qua đen = 7.48, qua trắng = 13.95, min = 7.48; Dark (i) = 13.55; (ii) qua đen = 14.61, qua trắng = 5.96, min = 5.96 — cả 8 ≥ 3.0 ✓. Mutant E2 bắt buộc đỏ: alpha 0.35 ĐỎ; alpha cứng 0.5 thay hằng ĐỎ; đĩa dùng disc ĐỎ; icon dùng ink ĐỎ. Mutant tương đương (icon dùng disc thay surface — trùng giá trị cả hai bộ token): XANH, ghi "tương đương, loại", không tính. Mutant bề mặt chính (§12): predicate khóa đảo dấu trong computePuzzleCards → ĐỎ ở puzzle_view_model (5 ca) + INT-UL-01; bỏ kẹp focal [-1,1] ở loader → UI5-T1-31 ĐỎ; bỏ trần 600 ở shelfDecodeWidth → UI5-T1-28 ĐỎ; computeSuggestedPrint chọn ứng viên CUỐI thay vì đầu → UI5-T1-02 ĐỎ. Golden §5.1: lệ môi trường golden — trước khi sinh, toàn bộ golden đã khóa ngoài danh sách đều xanh (lượt suite run7: +670 −11, đỏ chỉ gồm đúng 10 ca golden §5.1 + WID-PS-05); sinh bằng --update-goldens chạy CẢ FILE tại VM worktree (Flutter 3.50.1, framework rev ae9b586f34, engine 4d35714800), đúng 13 file §5.1 đổi/tạo, không golden nào ngoài danh sách đổi byte; sha256 theme_select.png sau sinh 3b41c2f3a7522ca7…; tests.lock giữ đúng 125 mục, verify_tests_lock OK. Cổng: nhánh check_e_step.sh UI-5 mới theo §7 + một dòng trong evaluate.sh; chạy tại máy in `check_e_step: OK for UI-5` (pytest pipeline 47/47 qua venv tạm — python hệ thống VM thiếu pytest, CI có). ci.yml: file đầy đủ đã chuẩn bị tại ~/workspace/puzze-game/ui5-ci-prep/ci.yml (chỉ cộng dòng `          bash tool/check_e_step.sh UI-5` sau dòng RAMP-1, YAML parse OK, sha256 d5749cc9001bbdb52e02312522d58d8085d79c0a05436aeb5d97862f9afe199a) — chờ áp qua Chrome của Paul theo lệ 13/12, phòng không tự sửa ci.yml trên remote. Kiểm cuối hai lượt độc lập: lượt A +680 −1 (đỏ duy nhất WID-PS-05 — điểm treo dưới đây); lượt B +679 −2 (thêm WAF-T1-10 golden word_play_wide lệch nhất thời đã ghi sổ từ trước — chạy lại theo file 20/20 xanh, và xanh ở lượt A); flutter analyze sạch. DIỄN GIẢI / LỆCH CÓ KÊ KHAI (chờ Opus soát feat phân xử): (1) file puzzle_select_screen.dart giữ làm shim (doc comment + export puzzle_tile.dart, không chứa tên lớp) vì 4 cổng cũ S3-04/S3-04a/UI-4/UI-3.1 đòi FILE tồn tại — xóa lớp, giữ file; grep §7 trong lib/ = 0 vẫn thỏa. (2) Thân ngăn là MỘT SliverToBoxAdapter eager chứa cả ba section thay vì ba sliver lười theo chữ §2.4.3 — viewport chỉ inflate sliver có mép đầu trong vùng sơn, UI5-T1-19/20 đọc vạch mực + tile dưới tại chỗ ngay khi mở. (3) Neo §2.4.1 bằng jumpTo, không animation: animation bị pointer-hold của tap kế tiếp hủy (INT-NG-02) và chưa kịp chạy khi finder của tap thứ hai đọc cây (INT-NG-05); undershoot 1 dp giữ folio phía trên còn đọc được (UI5-T1-15(ii)/T1-22(ii)), riêng tap mở folio ĐẦU đáp chính xác (INT-MP-01 đếm pill trên bề mặt) trong khi mở khởi tạo giữ hairline (UI5-T1-25 cần Bàn đọc còn trên bề mặt) — guard chống trôi 1.5 dp giữ hai đường không kéo nhau. (4) Đầu folio: khối nhãn TRƯỚC dải triptych (chữ §2.3 liệt kê dải trước) — hình học đo thật: ở 800×600 có Bàn đọc, title-first là cấu hình duy nhất thỏa đồng thời INT-NG-02 (title chạm được) + T1-13 (ô triptych hit-test được). (5) Triptych + badge khóa Level 2 chỉ dựng ở folio ĐÓNG — tiêu đề §2.3 tự giới hạn ở trạng thái đóng; INT-UL-01/02/05/08 đếm icon khóa đúng bằng số tile khóa khi ngăn mở. (6) Sliver đệm cuối danh sách folio = 0.5 × chiều cao viewport để MỌI folio neo được tới đỉnh theo §2.4.1 trên kệ ngắn. (7) cacheExtent 0 ở cả hai CustomScrollView của kệ — UI4-T1-07 đối chiếu walk semantics với finder, cache làm hai tập lệch nhau; UI5-T1-29 vẫn đạt (7 ảnh < 16). (8) Bàn đọc: cửa sổ tranh cap 288 dp (contract chỉ ghim crop 16:10 + passepartout) và dạng GỌN NGANG khi chiều cao viewport < 700 ở bản một cột (INT-NG-05: folio thứ hai phải còn chạm được ở 800×600 khi có Bàn đọc). (9) Dải free trong ngăn là GridView chỉ khi có dải khóa đi cùng, ngược lại là Wrap cùng hình học ô — INT-NG-03 kéo find.byType(GridView) trong khi RAMP-T1-11/13 + UI31-T1-12 gọi scrollUntilVisible mặc định (đòi đúng một Scrollable trong cây); hai họ ca khóa ép chung kết cấu này. (10) AppBar mang BackButton khi ngăn mở (đóng ngăn — bản nhìn thấy của PopScope §2.4.1; INT-NG-03/05/06 dùng tester.pageBack()). (11) asset_loader: focal.$1/$2 đổi sang destructure (focalX, focalY) vì cổng giá cứng đứng yên khớp nhầm mẫu $1/$2. ĐIỂM TREO: WID-PS-05 vẫn đỏ theo thiết kế — helper _pumpScreen của puzzle_select_test fail() khi caller truyền refreshSignal và contract §2.7 bỏ refreshSignal khỏi bề mặt mới; ca này chờ phán quyết trên issue #2, ngoài phạm vi E1/E2, KHÔNG tự sửa. Còn lại sau merge: §6.1 ma trận giả lập + §6.2 nghiệm thu A23 (gồm ảnh 15 tranh focal + đo PSS) + áp dòng ci.yml UI-5 qua Chrome.
- UI-5 PR feat #151 vòng áp soát Opus-qua-API (15/12/2026): áp NGUYÊN VĂN theo §12 các mục CHỈNH của 3 verdict phần A lên head `845788e4` (mỗi khối "Cũ" khớp đúng một vị trí trước khi thay, diff sau áp chỉ gồm đúng các khối đó). A2 CH-1: `freeCount` của `computeThemeViewModel` và `AssetThemeProgressProvider` đổi sang nullable, bỏ literal `2` trong lib (§0.4, SA-ENT-7) — null (fixture khóa §0.5.9) thì không tính triptych; shell production vẫn truyền `freePuzzlesPerTheme` từ config. A2 CH-2: dòng kiệt tác của folio lọc thêm `level == 1` (một cờ/(theme, level) §0.2 C7 — theme nhiều level có nhiều record mang cờ, vòng cũ lấy record đầu bất kỳ level nào). A1a C-1: `_onFolioTap` thả cache của ngăn lỗi trước khi chuyển folio (trước đây chỉ `_closeDrawer` mới thả, nên mở A lỗi → chạm thẳng B → mở lại A thì A rỗng vĩnh viễn vì `_drawerCards.containsKey` chặn tải lại). A1a C-2: thước tiến độ masthead `progressTrack` → `edge` đúng §2.1.2 (hai token cùng giá trị ở cả hai bộ — Sáng 0xFFD8C7A8, Tối 0xFF57493A — nên không đổi pixel; `_ProgressStep` của UI-1 D4 giữ nguyên `progressTrack` theo contract của nó). A1a C-3: sửa đúng 3 điểm format verdict chỉ ra (đã kiểm: repo KHÔNG có cổng `dart format --set-exit-if-changed` trong evaluate.sh/ci.yml/check_e_step.sh, nên không chạy format toàn file — bản nháp format toàn cục đã hoàn nguyên). A1b Mục 1: bỏ guard `if (freeTiles.isNotEmpty)` quanh vạch C9 (§2.4.3: điều kiện là còn tile khóa, không phải còn tile free). KHÔNG áp: A1b Mục 2 (ruột ngăn eager ↔ §2.6.3), A1b Mục 3 (icon khóa cổng khi ngăn mở), A1a X-1 (neo cuộn) và X-2 (ruột ngăn sliver) — cả bốn chờ phân xử Claude trên issue #2 theo cách cũ Paul chốt 15/12/2026. SỬA-KHÓA CÓ KIỂM SOÁT (ghi rõ theo yêu cầu của các verdict): cộng ca `UI5-FIX-A1a-C1` vào shelf_folio_test.dart (provider `_FlakyPuzzleProvider` lỗi lần đầu cho Animals → mở Animals → chuyển thẳng Landscapes → mở lại Animals, kỳ vọng loadPuzzles('animals') được gọi 2 lần — ca verdict A1a C-1 đề xuất); cộng phần (iv) freeCount 0 vào UI5-T1-19 (mọi tile đều khóa: vạch vẫn hiện, nằm trước tile khóa đầu) và nối tên ca cho khớp; cộng ca `UI5-FIX-A2-CH2` vào theme_view_model_test.dart (record masterpiece level 2 đặt TRƯỚC record level 1 trong manifest — dòng kiệt tác phải là bản level 1). Tự làm mutant theo §12, cả 4 đều ĐỎ đúng ca: bỏ lọc level ở vòng kiệt tác → CH-2 đỏ (Actual 'Title animals_2_24'); bỏ khối thả cache ở _onFolioTap → C-1 đỏ (loadPuzzles gọi 1 lần thay vì 2); khôi phục guard freeTiles → T1-19 đỏ ở phần (iv); shell bỏ truyền freeCount cho AssetThemeProgressProvider → UI2-T5-03 đỏ (triptych biến mất khỏi golden — trả lời điểm "kèm theo" của CH-1: mutant shell đã có test bắt). GOLDEN: UI2-T5-03 `puzzle_select_unowned_dark` đỏ 28,54% sau Mục 1 — phân định bằng phép thử hoàn nguyên (nội dung nguyên bản 845788e4 thì xanh): fixture của ca này mở ngăn với 2 tile ĐỀU khóa (freeTiles rỗng) nên vạch C9 hiện ra là hành vi ĐÚNG đặc tả mới, golden cũ chụp hành vi lỗi; sinh lại tại VM theo lệ môi trường golden (chạy --update-goldens trên TOÀN FILE ui2_dark_goldens_test.dart: chỉ đúng 1 file đổi byte, c5ff7ee8… → 185eb893…, 19 golden còn lại khớp byte tuyệt đối; kiểm bằng mắt: vạch + dòng C9 nằm trước hai tile khóa); bản mới đã chép vào bundle chờ đẩy PC (~/workspace/puzze-game/ui5-pc-push/goldens/) và khóa lại hash. Kiểm chứng sau áp: flutter analyze sạch; verify_tests_lock OK (125 mục; hash mới: shelf_folio_test.dart 8d8546b0…, theme_view_model_test.dart ddf70e11…, golden unowned_dark 185eb893…); check_e_step UI-5 OK tại máy (pytest pipeline 47/47 qua venv tạm); toàn suite hai lượt độc lập cuối: +682 −1 cả hai lượt — đỏ duy nhất WID-PS-05 theo thiết kế, chờ phân xử (hai lượt trước khi sinh golden: +683 −1 và +681 −2, lượt −2 cộng UI2-T5-03 đã xử lý ở trên). File đổi vòng này: theme_progress.dart (c6c4d8b5…), theme_select_screen.dart (809798ba…), shelf_folio_test.dart, theme_view_model_test.dart, tests.lock, golden puzzle_select_unowned_dark.png (chỉ ở worktree + bundle, chờ đẩy qua PC cùng manifest). Chờ Claude soát các phần còn lại (B1/B2/C + WID-PS-05 + 4 điểm phân xử) trên issue #2 theo cách cũ.
- Áp verdict Opus của Claude (comment issue #2 `7712660668`, soát trên head `845788e4`) vào head hiện tại `ddc070e` — đối chiếu từng mục với code hiện tại, chỉ áp phần chưa có: CHỈNH-1 (chưa có → áp đủ): đổi tên lớp `_ShelfSession` → `_PuzzleSelectSession` ở 5 điểm trong `lib/app.dart` (L54, L249, L253, L257, L574) + câu contract §2.7 (vùng L997–1000): bỏ `_PuzzleSelectSession` khỏi danh sách bỏ theo route, cộng "lớp phiên giữ tên `_PuzzleSelectSession` (cổng S3-09) nhưng sống theo kệ (erratum §4.3-E3(b))" — cổng `check_e_step.sh S3-09` tại máy OK trở lại. CHỈNH-2 = SỬA-KHÓA UI-5 E3 (§4.3-E3) cho `puzzle_select_test.dart`: ca WID-PS-05 đưa về đúng dạng "Mới" của verdict (bỏ `ValueNotifier`/`refreshSignal`, reload bằng unmount `SizedBox` rồi pump lại Shelf — mẫu WID-PS-03; phần assert sau giữ nguyên: calls 2, hết ổ khóa, nhãn 'Puzzle 3, Dogs'); helper `_pumpScreen` bỏ tham số `refreshSignal` + khối `fail()` (kiểm mọi caller: chỉ WID-PS-05 từng truyền, nay không còn caller nào dùng) và sửa comment helper + comment `_FakeProvider` cho nhất quán; hash khóa `puzzle_select_test.dart` e7bc05f1… → 267a9ebc…; WID-PS-05 XANH. CHỈNH-4: màu thước masthead đã là `edge` từ vòng áp Opus API trước; vòng này cộng nốt `width: double.infinity` + comment "The rule spans the masthead (§2.1.2)…" theo verdict. CHỈNH-5: áp nguyên văn khối Mới (luôn `_anchorFolio` sau `_jumpToFolioHead`, drift guard giữ no-op). KHÔNG áp CHỈNH-6 (chưa có nguyên văn đầy đủ — chờ Opus đăng riêng) và KHÔNG đụng E4 (chờ Paul phán). GOLDEN sau CHỈNH-4: kiểm môi trường trước khi sinh — toàn bộ golden khóa xanh, chỉ đúng 4 ca golden lệch pixel nhỏ (0,32–0,38%) vì thước nay căng hết bề ngang masthead; sinh lại bằng `--update-goldens` trên TOÀN FILE của 3 file test chứa ca (shelf_continue_test, theme_select_test, ui2_dark_goldens_test): chỉ đúng 4 PNG được phép đổi byte — theme_select.png 3b41c2f3… → e0b2d3b3…, theme_select_dark.png 5b69d2a6… → bf13b952…, theme_select_continue.png 22f93d5f… → 34d66a56…, theme_select_continue_dark.png 0280983f… → 4ed0ed84… — mọi golden còn lại khớp byte tuyệt đối; 4 PNG mới đã chép đè vào bundle chờ đẩy PC (`~/workspace/puzze-game/ui5-pc-push/goldens/`), khóa lại hash trong tests.lock. KÊ KHAI "Ngoài ra" theo verdict: (1) các sửa đổi E1/E2 nằm ngoài phạm vi kê khai gốc — đổi comment `nav_guard_test`, đổi tên ca UI5-T1-14, WID-JP-12 cộng assert `0 of 0 solved`, lặp hai theme ở `shelf_folio_test` — ghi nhận là có thật và đã nằm trong các vòng áp trước; (2) `ContinueCardViewModel` cộng trường tùy chọn `masterpiece`/`focalX`/`focalY` — cần thiết và hợp §0.5.9 (trường tùy chọn có mặc định); (3) `JigsawEmptyScreen` GIỮ lớp: xóa làm vỡ biên dịch ca khóa nên giữ nguyên theo điều kiện grep §0.5.1 đã ghim; (4) diff `test/` + `tests.lock` giữa nhánh feat này và nhánh test #150 KHÔNG rỗng — ghi nhận theo §8 (gồm sửa-khóa E1/E2/E3 và các ca cộng thêm đã kê ở các mục progress trước). Kiểm chứng sau áp: flutter analyze sạch; verify_tests_lock OK (125 mục); check_e_step UI-5 OK tại máy (pytest 47/47 qua venv tạm) và S3-09 OK; toàn suite HAI lượt độc lập: +683 XANH TOÀN BỘ cả hai lượt (683 = 682 + WID-PS-05 vừa xanh), không ca nào đỏ, ca golden `word_play_wide` không tái xuất lệch nhất thời ở cả hai lượt.
- UI-5 PR feat #151 — phán quyết E4 của Paul (07:25 AEDT 15/12/2026, theo khuyến nghị Opus ở verdict `7712660668`): E4(a) GIỮ dòng đếm "N of M solved" ở đầu ngăn + E4(b) ĐỔI chuỗi canh AAB. Thi hành E4(a): code KHÔNG đổi (dòng "`<solved>` of `<total>` solved" của theme đang mở ở đầu ngăn đã cài giữ từ trước; năm assert WID-PS-01/06, INT-UL-01/06, WID-JP-12 ghim); ghi nhận phán quyết vào contract UI-5 §0.5.5 — điểm tự quyết 5 ("không mang sang") được thay bằng phán quyết E4(a) (verdict không có nguyên văn CHỈNH-7 nên ghi câu ghi nhận theo mẫu erratum E3(b)). Thi hành E4(b): `tool/check_release_aab.sh` đổi chuỗi canh trong khối kiểm `libapp.so` (cả 3 ABI) từ `No puzzles yet` sang `The Level 1 Pack unlocks all remaining prints` (hằng bytes + thông điệp FAIL/OK + comment đầu file; `bash -n` OK, hai khối Python nhúng biên dịch OK; script không có chế độ kiểm nguồn — chỉ nhận đường dẫn .aab — nên lượt này không chạy thử script và không build AAB); contract `harness/contracts/S4-03.md` §8 (SA-RL-7) sửa tương ứng, ghi rõ chuỗi gốc theo verdict S3-02 Đ6 và lý do đổi (UI-5 bỏ lối vào duy nhất của `JigsawEmptyScreen`, chuỗi cũ không còn trong `libapp.so` — đo AOT release: main ×1, head ×0; dòng `"No puzzles yet"` ở §0 của S4-03 là trích nguyên văn verdict S3-02 nên giữ làm truy vết lịch sử). Kiểm chứng chuỗi mới có mặt trong `lib/` ở dạng Text tĩnh: dòng C9 `Text('The Level 1 Pack unlocks all remaining prints', …)` trong `theme_select_screen.dart` (kèm nhãn semantics cùng chuỗi) — literal hằng trong Text nên AOT giữ lại trong `libapp.so`. Kiểm sau sửa: `flutter test` riêng hai thư mục theme_select + puzzle_select: 93/93 xanh; `flutter analyze` sạch; `verify_tests_lock` OK (125 mục).
- UI-5 PR feat #151 — áp CHỈNH-6 (verdict Opus qua Claude, nguyên văn tại comment issue #2 `7714789885`): `AdaptiveThumbImage` (`lib/features/puzzle_select/puzzle_tile.dart`) thay toàn khối `didChangeDependencies`/`dispose` bằng cơ chế `_resolved` + `didUpdateWidget` (đổi `thumbPath` thì dừng nghe, reset aspect, resolve lại) + `_resolveSource()` (dispose `ImageInfo` ngay khi biết tỉ lệ, bỏ listener ngay khi có aspect, gán thẳng khi `synchronousCall`, `setState` khi bất đồng bộ và còn mounted) + `_stopListening()` dùng chung cho `dispose`. Áp nguyên văn §12: khối Cũ exact-match đúng khối L46–74 của file; khối Mới diff-kiểm chứng từng dòng khớp nguyên văn verdict (kiểm bằng script trích khối từ comment đối chiếu khối đã áp — MATCH). Paul xác nhận đích danh worktree `ui5-feat` cho lượt áp này (08:43 AEDT 15/12/2026) sau khi lượt trước bị gắn cờ execution-risk ở bước fetch đối chiếu. Kiểm sau áp: `flutter analyze` sạch; toàn suite hai lượt độc lập **+683 −0 cả hai lượt** (không ca đỏ, không lệch nhất thời); **golden KHÔNG đổi pixel** (mọi ca golden xanh ở cả hai lượt không cần `--update-goldens` — cơ chế dispose frame ngay không đổi thời điểm/kết quả aspect trên bề mặt golden hiện có); `puzzle_tile.dart` KHÔNG nằm trong `harness/tests.lock` (lock chỉ khóa file test + golden) nên không tính lại hash; `verify_tests_lock` OK (125 mục). Còn chờ trước merge: Opus soát lại head mới + duyệt code-owner của Paul trên đúng head (quyền merge ở Claude).
- UI-3.1 erratum-2 PR test (15/12/2026, nhánh `test/ui31-landfix2` từ main `516f8148`; Paul xác nhận đích danh worktree `ui31-landfix2-test` 14:22 AEDT 15/12/2026): theo §4.5 — sửa khóa UI31-T1-17 (box.height 152→288, render 200×152→379×288; comment mutant cập nhật "288 → 152 theo luật erratum-1") và UI31-T1-18 (đúng một assert 800×220: `box.height closeTo(0, 0.5)` → `closeTo(124, 1)`; mutant bỏ sàn `max(0, …)` chuyển sang UI31-T1-24 theo §4.5-A, comment đầu ca đã ghi rõ); cộng mới UI31-T1-21 (cụm nút ở đáy cột phải: cả hai nút là hậu duệ của `completion-landscape-row` và không là hậu duệ của `completion-landscape-text-scroll`; quan hệ hai cột không số tuyệt đối; cạnh dưới Back to themes = cạnh dưới vùng nội dung sau padding dưới 16 (±1) ở cả `image != null` và `image == null`; kéo cột chữ 100 dp rect nút/hộp không đổi; chạm nút không bỏ qua nghi thức có đối chứng — đọc opacity tầng truyện theo khuôn UI31-T1-20 (nút → < 1,0, callback Play again đúng 1 lần; rào: chạm hộp tranh/tầng chữ → = 1,0; bản `image == null` đọc trạng thái chạy của controller vì truyện không mang lớp opacity khi thiếu ảnh — verdict 7585734969 C3); không tràn ở 3 tổ hợp (856×384 ×1,0; 856×384 ×2,0; 800×220 ×1,0) × cả hai nhánh ảnh, nút nằm trọn trong nửa phải của Row, cụm nút không giao tầng chữ), UI31-T1-22 (hình học masterpiece ở ngang: hộp 404×288, render ≈379×288, rect mộc vàng theo oracle §0.3 — assert số đầu tiên cho mộc vàng ở ngang), UI31-T1-23 (tranh vuông 1:1: render 288×288, lệch trái trong hộp 58±1, cạnh dưới render = cạnh dưới hộp, mộc neo theo oracle) và UI31-T1-24 ở file riêng `test/ui/completion_landscape_box_size_test.dart` (bảng chân trị của hàm thuần `completionLandscapeBoxSize`, ±0,01). Stub tối thiểu theo §12: hàm thuần khai báo trong `lib/features/completion/completion_screen.dart` trả `Size.zero` giữ chỗ; nhánh ngang chưa đổi hành vi. Proto-feat (tạm tại worktree, KHÔNG vào PR) chứng minh số trước khi khóa golden theo §4.5-A: áp bản feat erratum-2 đầy đủ → hai file test xanh hết trừ T1-19 (golden cũ), toàn suite chỉ đỏ đúng T1-19; 15 lượt mutant theo bảng §5 erratum-2 đều bị ca đích bắt đỏ (T1-17: giữ cột đơn/predicate luôn false, boxWidth 428, boxHeight 152, cột trái cuộn chung; T1-18: bỏ vế height<480, bỏ vế width>height, ngưỡng <=480; T1-19: hộp luật cũ, masterpiece vẽ mộc thường; T1-21: cụm nút là dải đáy toàn bề ngang — chính là trạng thái stub, nút trong vùng cuộn cột phải, nút trong Listener, Listener thu hẹp khỏi hộp tranh, Listener thu hẹp khỏi tầng chữ; T1-22: hộp 152, mộc thường; T1-23: hộp 152, hộp 328, render căn trái, render lấp hộp; T1-24: bỏ sàn max(0,…), nhân 0,6, trừ 48). Golden: sinh lại đúng hai golden ngang bằng `--update-goldens` chạy CẢ FILE trong môi trường VM worktree (Flutter 3.50.1 rev ae9b586f34; trước khi sinh, toàn bộ golden đã khóa khác đều xanh — suite trên proto-feat chỉ đỏ T1-19); kiểm trực quan golden mới: tranh cao 288, mộc neo đúng góc render, cụm nút ở đáy cột phải, khối chữ giữ vị trí như golden cũ; golden dọc và mọi golden khác nguyên byte (git status chỉ hai PNG ngang đổi). Hoàn nguyên lib về stub: toàn suite hai lượt độc lập **+680 −7 cả hai lượt** — đỏ đúng danh sách §4.5 (UI31-T1-17, T1-18, T1-19, T1-21, T1-22, T1-23, T1-24), UI31-T1-20 và mọi ca khóa khác xanh nguyên; `flutter analyze` sạch. tests.lock 125 → **126 mục** (cộng dòng file T1-24; hash mới: `completion_landscape_test.dart` `f6435688…`, `completion_landscape_box_size_test.dart` `70b9e33f…`, `completion_landscape.png` `bd534bde…`, `completion_masterpiece_landscape.png` `59fcee52…`); `verify_tests_lock` OK tại máy. Hai điểm kê khai: (1) `check_e_step.sh UI-3.1` trên nhánh test FAIL đúng một assert — "UI31-T1-* declared outside the six pinned files: test/ui/completion_landscape_box_size_test.dart" — hệ quả đã biết của §4.5-B (cập nhật cổng thuộc PR feat: cộng file T1-24 vào tập ghim + assert hiện diện T1-21..24 + assert grep lời gọi `completionLandscapeBoxSize(`); PR test không đụng cổng theo phạm vi §7. (2) Hai golden PNG không đẩy được bằng connector — chờ chuyến đẩy git qua PC; `verify_tests_lock` trên cây remote chỉ OK sau chuyến đẩy đó.
- UI-3.1 erratum-2 PR test #152 — áp CHỈNH-1 của verdict Opus `7725815353` (soát trên head `d888007f`): cộng assert thứ hai trong UI31-T1-21 (`test/features/completion/completion_landscape_test.dart`, ngay sau assert `back.bottom` hiện có trong vòng lặp không-tràn): `row.bottom closeTo(height - 16, 1)`, reason 'the content region ends 16dp above the screen edge at …' — ghim mốc neo đáy của chính Row ở cả 6 tổ hợp (3 bề mặt × 2 nhánh ảnh); assert cũ chỉ ghim quan hệ nút↔Row nên Row co theo nội dung ở nhánh không ảnh vẫn lọt. Kiểm chứng theo đúng verdict: (1) proto-feat tạm tại worktree (KHÔNG vào PR; hoàn nguyên byte-identical về stub — sha256 `lib/features/completion/completion_screen.dart` `d8a095b6…` khớp trước/sau): UI31-T1-21 XANH trọn, cả 6 tổ hợp qua assert mới. (2) Mutant "Row co theo nội dung ở nhánh image == null" (chỉ nhánh null: cột phải `mainAxisSize.min`, tầng chữ rời Expanded, Row bọc Align nới ràng buộc chiều cao): ĐỎ đúng tại assert mới — Expected 368,0 / Actual 336,0, reason 'the content region ends 16dp above the screen edge at 856.0x384.0 scale 1.0 artwork false' — trong khi assert cũ `back.bottom == row.bottom` ở cùng tổ hợp vẫn xanh (nút vẫn neo đáy Row), đúng tính phân biệt verdict yêu cầu. (3) Trạng thái stub sau hoàn nguyên: toàn suite **+680 −7**, đỏ đúng danh sách cũ §4.5 (UI31-T1-17, T1-18, T1-19, T1-21, T1-22, T1-23, T1-24 — liệt kê đủ bằng expanded reporter trên hai file landscape). tests.lock: chỉ đúng MỘT dòng đổi — `completion_landscape_test.dart` `f6435688…` → `23a605e2…`; golden nguyên byte, không sinh lại; `verify_tests_lock` OK (126 mục). Ghi chú môi trường: ca golden WAF-T1-10 (`word_play_wide`) lệch nhất thời ở vài lượt chạy riêng trong phiên (ảnh chính 1×1 chưa kịp giải mã khi chụp — chữ ký flake đã ghi nhận từ 12/12; chạy lại thì xanh và lượt suite đầy đủ ở trạng thái stub xanh ca này).
- UI-3.1 erratum-2 PR feat (15/12/2026): nhánh feat/ui31-landfix2 từ main 516f8148; mang nguyên văn bộ test từ PR test #152 (head 08b47034 — Opus OK 7727157407, Paul duyệt 7726424764): completion_landscape_test.dart (sha256 23a605e2…), completion_landscape_box_size_test.dart (70b9e33f…), 2 golden ngang (bd534bde…, 59fcee52…), tests.lock 126 mục — đối chiếu sha256 từng file khớp blob nhánh test; baseline tại worktree feat tái hiện đúng +680 −7, đỏ đúng danh sách §4.5 {UI31-T1-17, T1-18, T1-19, T1-21, T1-22, T1-23, T1-24}. Feat chỉ trong lib/features/completion/completion_screen.dart (nhánh ngang + điều kiện dựng dải nút theo nhánh + hàm thuần, đúng phạm vi §7 erratum-2): completionLandscapeBoxSize có thân thật — rộng = body.width × 0,5, cao = max(0, body.height − 40) — và nhánh ngang gọi hàm này với body = (constraints.maxWidth − 48) × constraints.maxHeight của vùng Expanded (regionHeight ngang nay là toàn bộ chiều cao thân dưới AppBar vì dải nút không còn trừ vào vùng: hộp 404×152 → 404×288 ở 856×384); cụm nút trích thành _buttonCluster dùng chung hai nhánh — nhánh cột đơn giữ dải ghim đáy nguyên byte, nhánh ngang ghim cụm nút ở đáy cột phải (tầng dưới của cột phải hai tầng, ngoài vùng cuộn completion-landscape-text-scroll, ngoài mọi Listener bỏ qua nghi thức; hộp tranh và tầng chữ mang Listener riêng); khi image == null cột trái giữ bề rộng hộp (50% bề ngang nội dung) nhưng không vẽ hộp, nút vẫn neo mốc đáy vùng nội dung sau padding dưới 16 dp. tool/check_e_step.sh nhánh UI-3.1 cộng theo §4.5-B: assert hiện diện T1-21..23 (đúng một lần trong completion_landscape_test.dart) + T1-24 (đúng một lần trong file riêng) + assert grep completionLandscapeBoxSize( ít nhất 2 lần trong completion_screen.dart + file T1-24 vào danh sách tồn tại, danh sách tests.lock và tập ghim của assert nowhere-else (sáu → bảy file ghim); không nới hay đổi assert cũ nào khác. Kiểm chứng: toàn suite HAI lượt độc lập +687 −0 XANH TOÀN BỘ cả hai lượt; flutter analyze sạch; verify_tests_lock OK (126 mục); cổng check_e_step.sh UI-3.1 OK, RAMP-1 OK, UI-5 OK (điểm bổ sung của verdict 7727157407 — trên nhánh test static gates dừng ở UI-3.1 nên hai cổng này chưa chạy trên chồng này; UI-5 chạy bằng venv tạm pytest + jsonschema, pytest 47/47). Diff test/ + tests.lock giữa nhánh test (08b47034) và nhánh feat: RỖNG (git diff rỗng, sha256 khớp 5/5 file mang sang, không file test nào khác bị đụng). Mutant §12 đặt trên feat, mọi mutant đều bị bắt: (A1) nội tuyến phép tính thay lời gọi completionLandscapeBoxSize → cổng grep FAIL "found 1 times" trong khi UI31-T1-24 vẫn xanh (đúng thiết kế §4.5-C — test widget không phân biệt được, grep là khóa phân biệt); (A2) bỏ sàn max(0, …) khỏi thân hàm → UI31-T1-24 ĐỎ (bề mặt 752×34 ra −6); (B) cụm nút quay về dải toàn bề ngang dưới vùng → UI31-T1-21 ĐỎ (kèm T1-17/18/19/22/23 vì hình học erratum-1 quay lại); (C) cụm nút nằm trong Listener bỏ qua nghi thức → chỉ UI31-T1-21 ĐỎ (assert chạm nút đọc opacity); (D) cụm nút nằm trong vùng cuộn cột phải → UI31-T1-21 ĐỎ (kèm T1-19). Sau mỗi mutant hoàn nguyên từ bản sao lưu tạo trước khi đặt mutant; sha256 completion_screen.dart bản feat = 19087a0f… (khớp sau hoàn nguyên cuối), chạy lại 2 file ngang +8 xanh. §6.2 bổ sung của erratum-2 (nghiệm thu A23 ngang thường + masterpiece + spot-check PERF ngang) chạy sau merge theo contract, không chặn PR này.
- Nợ từ verdict Opus 7727157407 (ghi chú không chặn — KHÔNG xử lý ở PR feat erratum-2, không sửa test đã khóa): UI31-T1-23 còn một khe — một mutant chỉ đổi alignment/fit của Image mà không đổi completionRenderRect có thể lọt qua ca này. Ghi sổ để bước sau cân nhắc.
- SNAP-1 PR feat (18/12/2026): native `snapHaptic` 60 ms (Paul chọn ở probe §5 17/12, duyệt PR test #165 comment 7816542375; Opus OK test 7816394635) — API 33+ USAGE_TOUCH, 26–32 kiểm HAPTIC_FEEDBACK_ENABLED + USAGE_ASSISTANCE_SONIFICATION, 24–25 overload cũ; VIBRATE, bảng quyền 6 → 7 (check_release_aab/data_safety/build_release + cổng S4-02); P1 ReleaseMode.stop một lần ở preload + chuỗi Future stop→play mỗi lần đặt; cổng SNAP-1 trong check_e_step.sh gồm assert snapHaptic trong lib/ chỉ ở haptics_service.dart (khuyến nghị Opus). Suite cục bộ 795 xanh, analyze sạch, verify_tests_lock OK, cổng S4-01/02/03 + MENU-1 + SOUND-1 + SNAP-1 OK; mutant 45 ms và bỏ stop() đều đỏ. Diff test/ + tests.lock so với head test 44ca8396: rỗng. Dòng ci.yml SNAP-1 qua Chrome Paul theo lệ; §6.2 A23 (≥5 rung TOUCH 60 ms + ≥5 Chime, tay/tai Paul) là cổng kết quả, fake không chứng minh motor/loa.
- CROP-1 PR test phần KHÔNG phụ thuộc bảng (18/12/2026, contract PR #169 head `4ac5b59c` Opus API OK comment 7833295170; §7 mục 2-3 + ghi chú 3 của verdict): 2 file test mới — `test/features/jigsaw_play/jigsaw_crop_test.dart` (CROP-T1-01…05, 07 trên ảnh fixture kiểm soát, phần bác `jigsaw_framing` lạ/`"original_ratio"` của T1-06 ở loader; pixel render thật: bàn vẽ trực tiếp 300dp 1:1, preview qua màn thật với cử chỉ giữ Preview; eps ghim bằng số — bàn 4/255, preview 5/255 mỗi kênh, marker vuông 40px ±3px; tranh vuông focal bất kỳ = toàn ảnh; T1-07 render thật 5 bề mặt phone/tablet/desktop × dọc/ngang × light/dark, không bề mặt nào chỉ audit, không golden mới — golden tranh thật/kệ thuộc feat/bảng) và `content_pipeline/tests/test_crop1_framing.py` (nửa schema/validator của T1-06). KHÔNG khóa bảng focal, KHÔNG manifest, KHÔNG phần đối chiếu bảng T1-06, không golden kệ focal mới — chờ câu (2) của chính Paul trên PR mang bảng. **Stub tối thiểu (§12.3, chỉ chèn thêm):** enum `JigsawFraming {full, focalCrop}` + `PuzzleAsset.jigsawFraming` mặc định full (loader chưa đọc trường), painter cộng `framing/focalX/focalY` mặc định full/(0,0) (chưa đọc, `shouldRepaint` chưa gồm); KHÔNG chạm screen/schema/manifest/ci.yml (contract §6: không cần dòng ci.yml/cổng e-step riêng). **Đỏ thiết kế đo thật:** toàn suite 802 ca — 795 xanh / 7 đỏ, đúng 7 ca CROP-1 mới (795 ca cũ nguyên vẹn), mọi ca đỏ là TestFailure tại assert thiết kế; Python 4 ca — 2 đỏ (full/focal_crop chưa có trong schema) / 2 xanh bác (đúng kết quả, lý do tạm là additionalProperties — mutant chấp nhận original_ratio bắt feat giữ bác bằng enum). Analyze toàn repo sạch, `verify_tests_lock: OK` (151→153 mục). **Proto-feat tạm (worktree vứt đi, không thuộc PR):** cài đúng §2.2/§2.6 → 7/7 Dart + 4/4 Python XANH. **Mutant §4.8:** bỏ crop ĐỎ T1-01; center thay focal ĐỎ T1-03; preview `fill` ĐỎ T1-02; quên trừ offset S ở dst ĐỎ T1-04; crop cả `full` ĐỎ T1-03; schema/loader chấp nhận `"original_ratio"` ĐỎ cả Dart lẫn Python. **Mutant (4) "clamp vào toàn ảnh thay vì S": tương đương — Opus phán PR #171, tiền đề khoá ở group premise** (vòng CHỈNH 3 dưới đây; nguyên trạng lúc nộp: xanh vì tương đương đo được): `PieceShapeMap` cho mọi mảnh biên cạnh phẳng (0) và tab trong chỉ nở 0,20 ô, nên src trước clamp luôn nằm trọn trong S với mọi mảnh/mọi focal — clamp S và clamp toàn ảnh là cùng một hàm trên mọi đầu vào tới được; test vẫn quét toàn bàn đòi 0 pixel ngoài S (bắt mọi cài đặt thật sự lộ vùng cắt), nhưng không test đen-hộp nào phân biệt được hai clamp. Hai mutant lệch bảng thuộc phần phụ thuộc bảng. File proto hoàn nguyên byte-identical sau mỗi mutant.
- CROP-1 PR test #171 vòng CHỈNH 3 (18/12/2026, verdict Opus API comment 7834416324 trên head `05f1ec51`): **CHỈNH 1** — group `CROP-1 clamp-mutant premise (Opus verdict on PR #171)` sau group board pixels: `0 < kTabDepth < 1` (public ở `piece_path.dart:12`, =0,20) + mọi cạnh ngoài phẳng cho mọi lưới trong `const GameConfig().gridSizes` ([3,4,6], import thật, không literal) × 64 seed; đoạn header nguyên văn verdict (tương đương, premise đỏ thì tương đương hết hiệu lực, clamp-into-S soát bằng đọc code feat — mục này vào checklist §12 của PR feat). Bảng mutant: **(4) tương đương — Opus phán PR #171, tiền đề khoá ở group premise**. **CHỈNH 2** — `check()` khẳng định thêm `painter.focalY == asset.focalY`; ca portrait qua screen trong CROP-T1-02 (300×600, focalY=−1 → dải 0..2, focalY=1 → dải 3..5, pixel preview tại board y 50/150/250, unmount giữa vòng bằng helper `_unmount` sẵn có; `eps: _previewEps` theo số ghim header 5/255 — đo trên proto eps 4 cũng xanh, chọn 5 để nhất quán header/§4.2, kê khai trong gói soát lại). **Đo thật:** premise xanh trên stub, T1-02 đỏ ở assert wiring (`focalX=-1 wiring`, không lỗi dựng); proto-feat tạm **8/8 Dart** (7 cũ + premise) + 4/4 Python xanh; mutant (a) screen truyền `focalY: 0` → T1-02 ĐỎ ở `portrait focalY=-1.0 wiring` (Expected −1.0, Actual 0.0); mutant (b) preview `Alignment(focalX, 0)` → T1-02 ĐỎ ở `portrait focalY=-1.0 band 0` (pixel 166,106 sai dải); proto hoàn nguyên byte-identical sau mutant (sha256 screen `b09627a8…` khớp trước/sau). `tests.lock` khoá lại (153 mục, hash file Dart mới `29310438…`). CHỈNH 3 (bằng chứng CI thô trên head mới) nộp trong gói soát lại/comment issue #2, không ghi số CI vào đây trước khi có run thật.
- CROP-1 PR feat phần CODE, không dữ liệu (18/12/2026): nhánh `feat/crop-1-code` từ main `0d47681a` (contract #169 + MENU-TITLE-1 #170 đã merge), mang nguyên văn 2 file test đã khoá từ PR test #171 head `59165d10` (Opus API OK có giới hạn bằng chứng, comment 7835427952; sha256 `29310438…` + `569e6176…`, diff test so với #171 rỗng; `tests.lock` = main 152 mục + 2 mục CROP-1). Paul 19:52 18/12/2026 AEDT: "Xanh đủ thì báo a" — lệnh làm feat và báo khi CI xanh đủ, KHÔNG phải câu (2) duyệt bảng. **KHÔNG bảng focal, KHÔNG `content/manifest.json`, KHÔNG golden mới, KHÔNG ci.yml** (contract §6 không cần dòng riêng; manifest hiện không có `jigsaw_framing` nên mọi tranh vẫn `full`, hành vi app không đổi cho tới PR dữ liệu sau câu (2) của chính Paul trên PR mang bảng trỏ path + sha256 — §7 mục 4 "feat + dữ liệu" vì vậy chưa khép, PR này draft, không merge như bước hoàn chỉnh). Thi công đúng §2.2/§2.6: painter tính trên nguồn S (toàn ảnh nếu `full`; hình vuông crop cạnh min(w,h), `(1+focal)/2 × (cạnh−c)` nếu `focal_crop`), cell/tab trên S, **clamp vào S** (`src.left.clamp(source.left, source.right)` v.v. — mục clamp-into-S của checklist §12 feat, soát bằng đọc code theo verdict #171 vì mutant clamp-toàn-ảnh tương đương trên đầu vào tới được, tiền đề khoá ở group premise), dst trừ offset S trước khi chia cell; `shouldRepaint` gồm framing/focalX/focalY; screen truyền framing/focal của asset, preview `focal_crop` = `BoxFit.cover` + `Alignment(focalX, focalY)`, `full` giữ `BoxFit.fill` + center; loader đọc `jigsaw_framing` vắng = `full`, chỉ `"full"|"focal_crop"`, `"original_ratio"`/lạ/sai kiểu ném `FormatException`; schema enum đúng hai giá trị. **Đo thật local (nền 4ac5b59c, trước khi chồng main):** analyze sạch, toàn suite **803/803 xanh** (795 cũ + 8 CROP-1 gồm premise), pytest content_pipeline **51/51**, `validate_manifest.py content/manifest.json` PASS. **Mutant trên feat cuối:** preview `fill` ĐỎ T1-02+T1-07; quên trừ offset S ở dst ĐỎ T1-01/03/04; loader chấp nhận `"original_ratio"` ĐỎ T1-06 Dart; schema chấp nhận `"original_ratio"` ĐỎ `test_crop_t1_06_original_ratio_is_reserved_and_rejected`. Light/dark + dọc/ngang + phone/tablet/desktop render thật trong T1-07 đã khoá. Điều kiện CI feat của Opus (cùng một run: Unit N≥803 0 failed, coverage chạy thật, Content success, Static bước 15 + bước 16 E-step success không skipped, Release+Android success, kèm yaml bước 15/16 + job Android trong gói soát) báo trên PR/issue #2 theo run thật, không ghi số CI vào đây trước khi có run.
- CROP-1 PR test bổ sung phần phụ thuộc bảng (18/12/2026, sau câu (2) của chính Paul comment 7836316136 trên PR #174, bảng `content_pipeline/crop1_framing_table.json` sha256 `eef62e71…`, main `d6852df0`): file mới `content_pipeline/tests/test_crop1_table.py` (CROP-T1-06 phần bảng §4.6: toàn vẹn bảng 125/71/54 + w/h đối chiếu header `play.webp` thật, tập `focal_crop` manifest đúng 71, 54 giữ absent/`full`, focal manifest khớp bảng từng tranh kể cả `[0,0]`, bbox chứa 100% theo focal manifest ≤1px/cạnh — tràn lớn nhất 0,21px landscapes_1_13, tập focal 79 = 71 + 8 thumbnail ghim nguyên giá trị main); sửa-khoá kê khai §4: `test_ui5_t2_02` so tập 79 suy từ bảng + FRONT_15∩54, comment `test_crop1_framing.py` 91→71/34→54; khoá bảng + 3 file test vào `harness/tests.lock` (156 mục). Đỏ thiết kế: 5/55 ca pipeline đỏ (4 ca manifest mới + UI5-T2-02, manifest chưa có `jigsaw_framing`), toàn vẹn bảng + 54-full xanh; stub manifest áp bảng local (không commit) 55/55 xanh; mutant §4.8 A (focal_crop cho a1p2) + B (landscapes_1_13 về full) đỏ đúng ca, thêm C–F (center crop Great Wave, đụng thumbnail a1p3, bỏ focal [0,0], original_ratio sớm) đều đỏ đúng ca. Không manifest/golden/ci.yml trong PR này; dữ liệu ở PR sau.
- CROP-1 PR dữ liệu (18/12/2026, §7 mục 4; PR test bảng #175 head `4a0d6777` Opus API OK có điều kiện với 6 điều kiện PR dữ liệu; Paul chấp nhận thumbnail 21:30 và xác nhận tiếp tục 21:31 18/12/2026): mang nguyên văn test/lock của #175 (bảng `eef62e71…`, `test_crop1_table.py` `17111e65…`, `test_validate_manifest.py` `de3f05c6…`, `test_crop1_framing.py` `d49698d4…`), `content/manifest.json` chỉ 71 tranh `focal_crop` thêm `jigsaw_framing: "focal_crop"` + focal đúng bảng (3 giữ nguyên giá trị cũ a1p1/space_1_01/space_1_03, 4 sửa giá trị landmarks_1_02 + landscapes_1_01/02/03, 64 thêm focal; 34 tranh focal hiệu lực đổi so với trước, khớp §8), 54 tranh original không đổi byte/record (kiểm bằng script phẫu thuật từng record: 54 object y hệt, 71 chỉ khác focal/jigsaw_framing), erratum SAVE-1 §6 trong `tool/check_e_step.sh` lọc cho phép đúng `content/manifest.json` theo mẫu MENU-1, mọi `content/` khác vẫn cấm. **Golden: 0 file đổi, kê khai có bằng chứng** — suite trước manifest 819/819 xanh (môi trường golden xanh trước), sau manifest 819/819 xanh không golden nào đỏ, vì mọi fixture golden dựng `PuzzleAsset`/`ThemeCoverPrint` không đọc `focal`/`jigsaw_framing` từ manifest (kiểm từng file golden: `_realAsset` chỉ lấy title/theme/level/text/creator/masterpiece, focal mặc định 0,0) nên không có PNG nào để sinh lại; diff golden ngoài kê khai = rỗng. Pixel proof dữ liệu thật (test dùng-một-lần, không commit, loader thật + `play.webp` thật + painter thật, bàn 300×300): loader 71 focalCrop/54 full; landscapes_1_13 khác full 65887/90000 pixel và khác center-crop 68172, landmarks_1_20 48183/48433, landmarks_1_06 58428/64082, landscapes_1_18 (dọc) 85166/87238, a1p19 68125/67445; đối chứng space_1_02 và landmarks_1_24 khác full đúng 0 pixel. Tràn bbox lớn nhất trên manifest thật 0,21px (landscapes_1_13, phải; 0,19 trái), 70 còn lại ≤0. Pipeline 55/55, `validate_manifest` PASS, mutant A–F đỏ đúng ca. Nhóm 54 vẫn `full` tới PLAY-1 theo cách (i); Step 9/nghiệm thu A23 §5 chưa làm trong PR này.
- NO-ANALYTICS-1 feat (cập nhật 22/12/2026, PR #181 head 67b47359 + lượt CHỈNH Fable 7932731782): gỡ toàn bộ firebase_core+firebase_analytics (lock rụng 7 gói gồm _flutterfire_internals, 0 gói khác đổi phiên bản), 4 file lib + 10 điểm gọi + seam xóa hẳn, manifest giữ 3 remove-node bỏ 3 meta-data, URL privacy https://paperfoxtail.com/privacy/, policy Part A + Data Safety 2 loại + iOS draft, cổng S4-01 thay thế/S4-02 viết lại/NO-ANALYTICS-1 mới/AAB §6.1. ĐÃ CHỐT: ngày hiệu lực policy 22 December 2026 (Paul chốt, NA1-T1-05 xanh); tập quyền merged đúng 5 quyền ghim exact trong expected_perms — INTERNET, ACCESS_NETWORK_STATE, VIBRATE, BILLING, DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION; 3 quyền AD_ID/ACCESS_ADSERVICES_AD_ID/ACCESS_ADSERVICES_ATTRIBUTION gỡ tường minh; WAKE_LOCK + BIND_GET_INSTALL_REFERRER_SERVICE rụng theo SDK đã gỡ. Nguồn từng quyền theo manifest-merger report (bảng đầy đủ ở docs/privacy/data_safety.md): INTERNET + ACCESS_NETWORK_STATE từ com.revenuecat.purchases:purchases:11.4.3 (datatransport transport-backend-cct/transport-runtime:3.1.8 bắc cầu qua Play Billing cũng khai INTERNET/ACCESS_NETWORK_STATE), VIBRATE từ manifest của chính app (haptic đặt mảnh), BILLING từ com.android.billingclient:billing:9.1.0 qua RevenueCat, DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION từ androidx.core:core:1.17.0 (quyền tự định nghĩa mức signature). Số CI head cuối (job Release AAB attempt 2, 7932731782): ALLOWED NA1-E-ENC 21 lớp / 3 entry, INFO datatransport 126 lớp, tập quyền 5. Kích thước: AAB nền trước gỡ (main 0d47681a, build PC) 153.824.517 byte; AAB bản feat PC 152.481.862 byte (1f6d6e63); get-size total MAX của bản feat 106.769.142 byte ở 1f6d6e63 (PC); số CI head 3b75a222 là 106.763.969 byte (101,8 MB, run 50946264475, cùng cổng AAB; bản PC trước đó 106.768.225 byte). Đối chứng dương AAB nền 0d47681a: NON-EXEMPT map 246 (firebase 117, measurement 129), entry 2 — cổng không rỗng. Lượt CHỈNH 7932731782: C3 build_release.md đúng 5 quyền + NA1-E-ENC/ALLOWED/INFO/NON-EXEMPT; C5 chính mục này; C6 S4-02 thêm vòng kiểm 5 quyền còn lại + SNAP-1 cấm cả "exactly 6"; C1 ci.yml khôi phục SHELF-VIS-1 + INSET-1 giữ NO-ANALYTICS-1 (commit 7eaadb8); C2 chạy lại mutant M0–M11 trên head cuối, log dán ở PR #181; C4 câu pháp lý "no diagnostics SDK" KHÔNG tự sửa — chờ Paul/pháp lý chốt chữ hoặc Paul ghi hoãn trong §0 head cuối. Đã merge vào main (commit fab44ad5, squash từ head 3b75a222, 22/12 02:24 UTC): Fable OK 7934044711, CI 5/5 run 50946264475, code-owner James 7934107025, §0 Paul 7934201414 (hoãn C4, hướng B chọn trong chat). §6.2 A23 và publish policy/Data Safety vẫn ngoài lượt này; C4 chữ pháp lý vẫn mở.

- SHELF-VIS-1 feat (19/12/2026, PR draft, chưa merge): kệ chưa mua dim 40% đen ấm #140F0A giống hệt light/dark + đĩa khoá kem 36dp viền mực dùng chung tile/triptych (ShelfLockDisc trong puzzle_tile.dart, 0 file lib mới); mở được rõ 100% (bỏ dim !solved UI-4 và veil surface UI-5, xoá shelfLockVeilAlpha); masterpiece chưa giải đen #050505 + "?" 0.52×hộp noScaling, không decode thumb, giấu tên thật cả nhãn in lẫn semantics; Suggested không bao giờ chọn masterpiece, Continue giữ nguyên; nhãn app PaperFox đúng 3 chỗ. Test khoá #186 e1021fbb giữ nguyên byte trừ đúng 1 sửa-khoá kê khai sau verdict (commit 16a4fdc2, comment 7877333311): tên SHV-T1-12 ở shelf_vis_test.dart:1148 đổi "UI5-T1-14" → "UI-5 veil" để qua gate stray-ID UI-5, thân test và mọi assert giữ nguyên byte; tests.lock đổi 11 mục so #186 = 10 hash golden + shelf_vis_test.dart bf17b395… → d4d80b2f…, vẫn 158 mục. VM Flutter 3.50.1: SHV 13/13, suite đầy đủ 832/832, analyze sạch, verify_tests_lock OK, check_e_step SHELF-VIS-1 OK. Mutant 16/16 đỏ đúng ca (14 contract §4 + noScaling §4.4 + M09b Opacity(0) đỏ pixel mặt kem SHV-05 [8,6,4] theo Opus feat; đĩa ô bìa bọc ExcludeSemantics theo CHỈNH 1). Golden 13 đọc ngược từng ảnh: 10 đổi, 3 không đổi (theme_select_dark không hiện triptych; continue/continue_dark Desk mở, không trạng thái khoá). Chưa: ci.yml qua Chrome Paul, CI xanh đúng head, Opus feat OK, A23/fixture chưa mua + mắt Paul (§6), TalkBack thật. Không production trước các cổng này.
- INSET-1 feat (19/12/2026, PR test #187, Opus CHỈNH C1–C2 đã áp nguyên văn, tuyên trước OK): một `SafeArea` bọc body Completion + ModeSelect (mặc định bốn phía, không đối số khác), cổng tĩnh INSET-1 trong `check_e_step.sh`. Test 52/52 light+dark; 6 mutant đỏ đúng ca; suite PC 842 xanh, 29 đỏ trùng hệt nền trước feat (golden/font Windows — CI Ubuntu quyết 0 golden đổi, chưa tuyên đạt). Còn cổng: ci.yml +1 dòng qua Chrome Paul, CI xanh đúng head, Opus feat, ảnh render §6.1, A23 §6.2 (nav 3 nút + cử chỉ), duyệt code-owner 3 khóa; #187 không merge (đóng sau khi #188 merge, theo lệ PR test không vào main), #188 base main, đồng bộ main sau #189 rồi CI lại trên merge ref. Cổng SystemChrome chỉ quét 2 file đích để không chặn PLAY-1. Settings không sửa: 12a xanh, 12b control không bị che.
- ALBUM-1 contract (27/12/2026, PR contract draft): dựng phòng tranh ALBUM-UI của PR #208 (head `72d9664`, verdict OK 8093262525, §0 Paul 8101697022) vào game thật. Contract `harness/contracts/ALBUM-1.md`: tường phòng tranh theo chủ đề thay bề mặt chọn tranh; erratum SHELF-VIS-1 kê khai E1–E5 chỉ áp trên tường (tranh mở chưa chơi thêm lớp `#0C0804` .42; tranh khóa chưa chơi 40% + .22 ≈ tối 53% theo §0 điểm 2; đĩa khóa .36 cạnh ngắn kẹp 18–34dp chỉ hiện trong lượt sáng); "tranh tự sáng" theo ALBUM-UI mục 23 (tan 1,8s, giữ 2,6s, tối lại 1,1s, tranh khóa thường được chọn, Masterpiece chưa giải không bao giờ, Reduce Motion sáng đứng yên); tường không ghi tên/ngày/phần trăm/"Masterpiece", khóa đã giải chỉ dấu cáo, Masterpiece đã giải hiện tranh + tên, quầng ấm giữ; tên luôn đủ sàn 17, số catalogue "No. N" cố định. Cổng cứng §5.3 theo điều kiện của Paul: kiểm thử nhầm lẫn khóa/mở với vài người thật trước khi coi feat xong. Điểm mở X1–X6 ghi rõ chờ phía soát/Paul phán (phạm vi erratum, tường thay bề mặt nào, chi tiết viền/hình khóa của đĩa, nhãn tên trên tường, số thời gian lượt sáng, phông Berkshire Swash ngoài phạm vi). Chưa viết test/feat; chờ soát contract.
- ALBUM-1 contract vòng sửa 1 theo verdict soát CHỈNH 8114969167 (27/12/2026; Paul "Ok sửa đi" trong chat cùng ngày): sửa cả 8 mục chặn trong `harness/contracts/ALBUM-1.md`. (1) Ghi nguồn ba nhãn khắp contract: số .42 và bốn mốc thời gian lượt sáng (1,8/1,1/1,3/2,5s) là số của bản nháp ALBUM-UI mục 23, chờ Paul duyệt chính ALBUM-1 mới có hiệu lực; §0 8101697022 chỉ nói rõ việc làm tối tranh chưa chơi, số 2,6s, ~53% và cạnh đĩa 18–34dp; quầng ấm ghi đúng nguồn lời chat 8075652330 câu 6; dấu cáo ghi là phần tử bản nháp. (2) Hết mâu thuẫn tên Masterpiece đã giải: tường không in tên trên ô (kể cả T8), tên trở lại ở màn chọn chế độ (§2.5). (3) Ma trận tường đầy đủ T1–T10 (bổ sung T2/T3/T6/T7/T9 và dòng khóa + đang dở T10), erratum viết lại E1–E8: E5 không còn "giữ nguyên toàn bộ §2.2" hay "khớp T8". (4) X2 chốt: tường chỉ thay puzzle_select, giữ theme_select; định nghĩa "đổi phòng"; thống nhất 25 bức vừa một màn hình, không cuộn ở các bề mặt §4. (5) §2.5 chỉ đích danh màn chọn chế độ mở từ tường, thêm ngoại lệ giấu tên Masterpiece chưa giải, ghi nguồn "No. N" là bản nháp. (6) Sanity §4 đổi mốc sang ô mở đã giải. (7) Thêm ALB-T1-11 (nhịp thời gian), T1-12 (tranh khóa bắt buộc được chọn), T1-13 (semantics), T1-14 (bố cục 25 bức đúng tỉ lệ); chống xanh rỗng cho T1-02/05/06/07/08; mutant đủ 22 (thêm 13 của verdict); kê khai sửa-khoá liệt kê cả puzzle_select_test, masterpiece_card_test, masterpiece_gold_test, unlock_flow_test, theme_select_test, shelf_folio_test. (8) §5.3 đổi thành "trước khi gộp PR feat", thêm điểm mở X7 kèm bộ số ĐỀ XUẤT chờ Paul chốt (≥5 người, ≥10 ô/người gồm 3 trường hợp dễ nhầm bắt buộc, đếm riêng hai chiều, ngưỡng không ai nhầm quá 1/10 và không ô nào bị ≥2 người nhầm cùng chiều). Phán X: X1 chốt chỉ áp trên tường; X2 chốt; X3 ghi số bản nháp (viền 1dp, hình khóa 56%) chờ Paul chốt khi duyệt ALBUM-1; X4 đã xử lý trong contract chờ xác nhận; X5 giữ bộ số bản nháp chờ duyệt; X6 để sau. Chưa viết test/feat; chờ soát lại head mới.
- ALBUM-1 contract vòng sửa 2 theo verdict soát vòng 2 CHỈNH 8115143553 (27/12/2026; 6 mục chặn C1–C6): (C3) T10 chốt 40% theo quyết của Paul trong chat 27/12/2026 (tranh khóa + đang dở không cộng .22, khớp bản nháp mục 23): sửa §2.1, ma trận T10, ALB-T1-01, câu tập rỗng ở §2.2, thêm mutant ".22 áp lên T10" và ghi chú T10 không cần mục E riêng. (C2) Sửa nhãn nguồn: §3 mở đầu viết lại đúng chữ §0 điểm 2 (chấp nhận ~53% và 18–34dp cho bản nháp #208, chốt lại bằng erratum riêng khi dựng vào game); §2.1 đổi "bản nháp SHELF-VIS-1" thành "bản nháp ALBUM-UI, thay số trong SHELF-VIS-1"; hệ số .36 và cách ghép 40% + .22 ghi là số của bản nháp/suy ra (§0 chỉ có "~53%" và "18–34 dp"); dấu cáo dẫn đúng ALBUM-UI mục 2 + mục 3 điểm 3 (không phải mục 23); bỏ hai chỗ "Ok sửa đi" cạnh con số ở §2.1/X5. (C4) X2 hạ trạng thái thành "ĐỀ XUẤT, chờ Paul xác nhận"; §1 bổ sung đường đi thật trên main `1fdbc2e` có dẫn tệp/hàm: màn puzzle_select cũ đã bị xóa từ UI-5 (`puzzle_select_screen.dart` chỉ còn re-export), home là ThemeSelectScreen/Shelf trong `lib/app.dart`, bấm folio mở ngăn tile tại chỗ (`theme_select_screen.dart` `_drawerSlivers`, `PuzzleTile`), bấm tile qua `_openPuzzleFromShelf` tới ModeSelectScreen, khóa ra Store rồi quay lại ngăn vẫn mở (E7/E5); tường dịch sang code là thay phần ngăn tile, hiện 25 bức Level 1 (ngăn lọc `level != 1` ở `puzzle_progress.dart`), cổng qua cấp là huy hiệu trên folio. (C5) §4 ghi bề mặt rộng × cao đủ cả điện thoại ngang (A23 thật 384×856 / 856×384), cửa sổ nhỏ hơn mức nhỏ nhất ghi ĐỀ XUẤT chờ Paul (giữ đường ngăn cũ); ALB-T1-14 ghi số vùng chạm hiện tại đo từ code (tile ngăn 173×173dp ở phone 390) và ĐỀ XUẤT sàn 48×48dp chờ Paul chốt. (C6) §2.5 viết lại theo hành vi code thật: SHELF-VIS-1 §2.2 chỉ giấu tên Masterpiece chưa giải ở tile; ModeSelectScreen in `asset.title` vô điều kiện + hiện thumb kể cả Masterpiece chưa giải — ALBUM-1 giữ nguyên, bỏ "giấu ở mọi bề mặt", giấu thêm cần Paul quyết riêng; ALB-T1-08 thêm ca Masterpiece ĐÃ giải hiện đủ tên + "No. 24" và ca T6 giữ nguyên hành vi hiện tại. (C1) §8 thêm bước 1b duyệt trung gian theo đề xuất của phía soát (Paul chốt .42/X2/X3/X4/X5/"No. N"/dấu cáo/quầng + sàn vùng chạm trước PR test; X7 chậm nhất ở PR test; §0 cuối chỉ duyệt gộp) — ghi rõ là ĐỀ XUẤT chờ Paul xác nhận hình thức. Còn chờ Paul: xác nhận hình thức duyệt C1 và xác nhận X2. Chưa viết test/feat; chờ soát lại head mới.
- ALBUM-1 contract vòng sửa 3 theo ba quyết mới của Paul trong chat (27/12/2026) trên nền head `766690dd`: (1) Bỏ số .42 — tranh mở chưa chơi trên tường hiện mờ **40%** như tranh chơi dở (nguyên văn Paul: "0.42 thì 40% như tranh chơi dở thôi"); sửa mọi chỗ dùng .42 cho trạng thái này: tóm tắt §0, §2.1 (lớp `#0C0804` độ đục .40), ma trận T1, erratum E1, mốc sanity §4, ALB-T1-01/05/09, mutant (bỏ lớp 40% của tranh mở chưa chơi; lớp 40% đó áp lên tranh đang dở/đã giải), hai ca dễ nhầm ở §5.3, §8 bước 1b (điểm này không còn là điểm mở — bước 1b chỉ ghi nhận). Số .22 và mức ~53% của tranh khóa chưa chơi giữ nguyên (không thuộc quyết này). (2) X7: Paul chốt "nhầm dưới 10 là sửa" — hễ còn nhầm kể cả tỉ lệ nhầm dưới 10% vẫn phải sửa, ngưỡng rất chặt gần như không chấp nhận nhầm; ngưỡng đề xuất cũ của phòng (không ai nhầm quá 1/10, không ô nào bị ≥2 người nhầm cùng chiều) bị thay; cách diễn đạt chính xác của ngưỡng (theo người/ô/tỉ lệ chung) xin Paul xác nhận lại ở bước duyệt ALBUM-1, không tự chế số khác; cập nhật §5.3 (mở đầu + mục ngưỡng), §7 X7, §8 bước 1b. (3) X3 chốt **Mẫu A** (Paul, chat 27/12/2026, chờ ghi vào bước duyệt ALBUM-1): viền đĩa khóa **1dp**, hình khóa rộng **56%** đĩa; ứng viên viền 1,5dp + hình theo tỉ lệ bị loại; cập nhật §2.3 (tiêu đề, mục viền/hình khóa, widget đĩa chung), erratum E4, ALB-T1-04, thêm hai mutant lệch Mẫu A, §7 X3 (đã chốt), §8 bước 1b (bỏ khỏi danh sách điểm mở). Chưa viết test/feat; chưa gọi soát lại.
- ALBUM-1 contract — Paul duyệt hai điểm còn treo (chat 27/12/2026, nguyên văn "Ok duyệt vậy đi"), nối tiếp vòng sửa 3 trên head `63e3593a`: (1) **C1** — hình thức duyệt trung gian ở §8 bước 1b (Paul chốt từng điểm sau contract, trước khóa test; §0 trên head feat cuối chỉ còn là duyệt gộp) chuyển từ "đề xuất chờ Paul xác nhận hình thức" thành **Paul đã xác nhận** (lời chat, chờ ghi vào bước duyệt ALBUM-1); cập nhật dòng lịch duyệt ở đầu contract và §8 bước 1b. (2) **X2** — Paul xác nhận tường chỉ thay phần ngăn tile của chủ đề trong Shelf, theme_select (folio/triptych/Desk) giữ nguyên; cập nhật tóm tắt §0, §1 và §7 X2 từ "ĐỀ XUẤT, chờ Paul xác nhận" thành "Paul đã xác nhận trong chat 27/12/2026". Như vậy các điểm chờ Paul của contract đã chốt xong: T10 40%, bỏ .42 → mở chưa chơi 40%, X3 Mẫu A, X7 "nhầm dưới 10 là sửa", C1, X2. Chưa viết test/feat; chưa gọi soát lại.
- ALBUM-1 contract vòng sửa 4 — ĐÍNH CHÍNH PHẠM VI theo lệnh của Paul (chat 27/12/2026, nguyên văn "Thì từ bữa giờ làm là anh chốt bản 205 208 rồi mà", kèm ảnh Duet Draft 4 "Gallery wall" anh gửi cùng ngày): chuẩn giao diện là bản Duet đã duyệt ở #205/#208 — tường là màn Gallery wall TOÀN MÀN HÌNH theo Duet Draft 4, thay trải nghiệm Shelf/ngăn chọn tranh; xác nhận X2 thu hẹp ở vòng sửa 3 ("chỉ thay ngăn tile, giữ theme_select") bị thay, không còn hiệu lực. Contract `harness/contracts/ALBUM-1.md`: tiêu đề + khối trạng thái thêm đoạn đính chính; §0 viết lại đoạn phạm vi; §1 mục 1 viết lại — kê các thành phần theo Draft 4 đối chiếu ALBUM-UI (mục 2 "Phòng tranh (thay cho kệ)", mục 5 giữ nguyên văn các câu chữ): header (dấu cáo, "COLLECTION ARCHIVE", dòng "N of 125 Prints Restored", nút menu ba gạch), tiêu đề chủ đề (số La Mã + tên chủ đề, dòng "n of 25 solved · Includes 1 Masterpiece" — chữ trên header của bản Duet, phân biệt rõ với luật "trên ô tranh không ghi tên/ngày/phần trăm/Masterpiece" vốn chỉ áp cho từng ô), lưới 25 bức đóng khung đúng tỉ lệ gốc của chủ đề, thanh chủ đề I–V ở chân màn hình (Animals, Landscapes, Space, Maps, Landmarks) chuyển chủ đề ngay trong tường, banner khóa gói "The Level 1 Pack unlocks all remaining prints" khi chủ đề còn tranh khóa; ghi rõ hệ quả lên bề mặt cũ (folio/triptych/ngăn `_drawerSlivers` bị thay; bản dịch sang code thật cập nhật theo tiền lệ E5/E7). Các luật trên từng ô giữ nguyên không đổi: mở chưa chơi mờ 40%, khóa chưa chơi ~53% (40% + .22), T10 khóa-có-dở 40%, đĩa khóa Mẫu A (viền 1dp, khóa 56% đĩa, đĩa .36 cạnh ngắn kẹp 18–34dp, chỉ hiện trong lượt sáng), dấu mảnh gỗ cho tranh đang dở (không %), dấu cáo cho tranh khóa đã giải, ô "?" cho Masterpiece chưa giải, "tranh tự sáng", tên/"No. N" ở màn chọn chế độ. Thêm ba điểm mở: X8 — hai chênh lệch chưa khớp, không tự quyết: (i) viền vàng Masterpiece chưa giải (Draft 4 + ALBUM-UI mục 2 giữ "viền vàng như game", E8 hiện tại bỏ viền vàng/pill — giữ nguyên văn E8 chờ phán), (ii) dạng dòng "Prints Restored" ở header (Draft 4 hai dòng vs ALBUM-UI mục 5 một dòng "Collection Archive · n of m Prints Restored"); X9 — Desk (Continue/Suggested) đi đâu khi tường thay cả Shelf; X10 — huy hiệu cổng qua cấp 19/25 hiện ở đâu + đường vào tường từ màn chính. §7 X2 viết lại kèm lịch sử trạng thái; §8 bước 1 cập nhật vòng hiện tại, bước 1b thay X2 bằng X8/X9/X10 trong danh sách điểm chốt; ALB-T1-13 sửa câu nhãn folio thành nhãn header/thanh chủ đề/banner đúng nguyên văn §1; §3 sửa câu bề mặt ngoài tường cho khớp phạm vi mới. Chưa viết test/feat. Lượt soát qua API vòng 3 trên head `9831367d` đang chạy độc lập — verdict của nó sẽ được đối chiếu ở vòng soát sau trên head mới này.
- ALBUM-1 contract vòng sửa 5 theo verdict soát vòng 4 CHỈNH 8116217723 (27/12/2026) + quyết M1 của Paul trong chat cùng ngày: (M1) Paul chốt **Phương án A** — mở app vào thẳng tường tranh, tường là màn gốc/màn chính của app, chuyển chủ đề bằng thanh I–V (lời chat, chờ ghi vào bước duyệt ALBUM-1); §0/§1/§7/§8 viết lại các chỗ phụ thuộc: `ThemeSelectScreen` không còn là màn chính và không chạy song song trên đường chọn tranh, đường vào tường = mở app, Back từ tường không có đích trong app (Back hệ thống ở màn gốc), vế đường vào tường của X10 đóng. (X9) trên nền A: ĐỀ XUẤT thẻ Continue hiện trên tường dưới tiêu đề chủ đề khi chủ đề đang xem có tranh đang dở, Suggested cùng khu vực nếu giữ — đánh dấu đề xuất chờ Paul chốt ở bước 1b. (X10) ĐỀ XUẤT huy hiệu cổng 19/25 hiện trên ô thanh I–V của chính chủ đề có `nextLevelLocked` — chờ Paul chốt ở 1b. (N1) ALB-T1-05/09 viết lại assert: không ô nào mang lớp `#0C0804` (.40 hay .22), T2/T3/T8 bằng gốc ±2/255, T5/T9/T10 giữ đúng lớp `#140F0A` 40%; fixture ALB-T1-05 thêm T5 và T10. (N2) sửa câu chữ "như tranh chơi dở": 40% là lớp phủ của tranh chưa chơi, tranh đang dở mở được (T2) không có lớp tối nào, mức 40% trùng mức của T10 — con số giữ nguyên, cách hiểu ghi thành điểm N2 chờ Paul xác nhận ở 1b. (N3) giữ nguyên trạng chờ Paul (T10 có thêm dấu hiệu riêng hay không): ma trận T10 và §7 ghi rõ chưa quyết, §5.3 thêm trường hợp (iv) T1 cạnh T10 thành ca bắt buộc, ALB-T1-02/07 gọi tên T10 riêng (không được chọn sáng, không quầng). (N4) mốc cao dọc hạ 740 → 667 để 375×667 nhất quán là bề mặt bắt buộc (ALBUM-UI mục 23 đã thử tường ở 375×667 và 360×400), thêm mốc rộng cho hướng ngang; bỏ đường lui "giữ ngăn tile" (trái M1/§1) — ĐỀ XUẤT cửa sổ nhỏ hơn mức nhỏ nhất vẫn vẽ tường cùng luật bố cục, không cuộn, chờ Paul quyết ở 1b. (N5) §8 bước 1b tách hai danh sách: ghi nhận quyết chat (40% cho T1, T10 40%, X3 Mẫu A, X7, C1, đính chính X2, M1=A) và còn chờ chốt đầy đủ (X4, X5, "No. N", dấu cáo, quầng, hệ số .36, cách ghép 40% + .22, đĩa ẩn lúc nằm yên, sàn vùng chạm, cửa sổ nhỏ, số tổ chức buổi thử §5.3, cách diễn đạt X7, cách hiểu N2, N3, X8, X9, X10, dòng header "Includes 1 Masterpiece" khi đã giải); §2.3 sửa gán nguồn: đĩa ẩn lúc nằm yên là cách của bản nháp (ALBUM-UI mục 4, mục 23), §0 #208 chỉ nêu dải cạnh đĩa 18–34dp. (M2) ALB-T1-06 giới hạn luật cấm chữ vào cây con của từng ô tranh — dòng header "Includes 1 Masterpiece" kiểm ở ALB-T1-13, không còn mâu thuẫn; mutant "in tên hoặc % lên tường" sửa thành "lên ô tranh". (M3) X8 mở rộng thành bốn chênh lệch: thêm (iii) dấu cáo cho mọi tranh đã giải (ALBUM-UI mục 2) vs contract chỉ đặt cho T5/T9, và (iv) màn xem tranh (ALBUM-UI mục 2) chưa kê ở §1; gắn nhãn "chờ X8" vào §2.4 (hai dòng Masterpiece), dòng T6/T7, E5, E8 — bỏ tự quyết ngầm "không viền vàng/pill". (M4) §3 thêm mục kê khai điều khoản và ca test của bề mặt bị bỏ: UI-5 §2.7 ngừng trên đường chọn tranh, SHELF-VIS-1 §2.3 (Desk) treo theo X9; phân loại ca SHV — sống nguyên / chuyển sang tường (SHV-T1-08 → ALB-T1-10/18, SHV-T1-09 → ALB-T1-13/15) / gỡ (SHV-T1-02 triptych) / treo theo X9 (SHV-T1-10 Desk); mutant "rò ra triptych/folio" sửa thành bề mặt còn lại ngoài tường. (M5) thêm ALB-T1-15 (số đếm N/n ở header, cập nhật sau khi giải thêm tranh), T1-16 (chuyển chủ đề I–V đổi đúng 25 bức/tiêu đề/số đếm, nhịp sáng chờ lại 2,5s), T1-17 (banner khóa gói hiện/ẩn theo entitlement, bấm ra Store), T1-18 (mở app vào thẳng tường + quay về đúng chủ đề, nút menu header), T1-19 (header/tiêu đề/lưới/banner/thanh I–V không đè nhau ở mọi bề mặt §4 kể cả chữ lớn) + 5 mutant tương ứng. Kèm sửa dẫn mục: các câu "giữ nguyên văn" của ALBUM-UI là mục 4 (không phải mục 5) ở §1/X8; §1 ghi nút menu ba gạch mở menu hiện tại của game; §6 luật dừng mở rộng tới X10 và N3; §8 bước 4 bỏ chữ "đề xuất" cho lịch duyệt đã xác nhận. Chưa viết test/feat; chưa gọi soát lại.
- ALBUM-1 contract vòng sửa 6 theo verdict soát vòng 5 CHỈNH 8116418382 (27/12/2026; 3 mục CHẶN) + các chốt mới của Paul trong chat cùng ngày sau khi xem artifact Duet "PaperFox Album UI Draft" (Draft 4): (1) **Màn gốc viết lại (CHẶN 1 + sửa M1):** Paul xác nhận theo artifact Draft 4 — mở app vào màn **Home** (sau màn chào): Home có thẻ Continue của tranh đang dở (tên tranh + số mảnh + nút Continue) và dòng "COLLECTION ARCHIVE — N of 125 Prints Restored", từ Home vào Gallery wall; cách ghi M1 = Phương án A của vòng sửa 5 ("mở app vào thẳng tường, tường là màn gốc") **bị thay**, không còn hiệu lực. Luật chủ đề hiện đầu tiên khi vào tường (quyết của Paul): chủ đề của tranh đang dở thắng; không có ván dở thì chủ đề xem gần nhất; lần đầu vào tường thì chủ đề mặc định I Animals — bỏ dẫn tiền lệ E5/E7 cho lúc mở app (hai tiền lệ chỉ còn áp cho đường quay lại). Đích "Back to themes" từ màn hoàn thành ghi về tường của cùng chủ đề, Back từ tường về Home. ALB-T1-18 viết lại (mở app vào Home + thẻ Continue + chủ đề đầu tiên + quay về) + thêm mutant mở app sai màn gốc / sai chủ đề đầu tiên / mất thẻ Continue. (2) **X9 ĐÃ ĐÓNG:** thẻ Continue ở Home, không ở trên tường; Suggested không có trên Home của Draft 4 → gỡ cùng Desk của Shelf; ĐỀ XUẤT vòng sửa 5 (Continue trên tường) bị thay. (3) **Masterpiece (CHẶN 3 — X8 (i) mở sang đã giải và đã đóng):** theo artifact, ô Masterpiece **giữ viền vàng, bỏ nhãn pill** cho cả chưa giải (ô đen "?", T6/T7) và đã giải (T8/T9 — hiện tranh + viền vàng + dấu cáo, tên trở lại ở bề mặt có nhãn); cập nhật §2.4 (hai dòng Masterpiece), ma trận T6–T9, E5, E8, ALB-T1-06 (thêm assert viền vàng/không pill; lệnh cấm chữ "Masterpiece" trên ô không còn phụ thuộc quyết pill). (4) **CHẶN 2 — bảng phân loại đủ SHV-T1-01…13 ở §3** (tên ca theo SHELF-VIS-1 §4, tách vế tile/triptych): 01 chuyển sang tường (ALB-T1-01); 02 gỡ; 03 vế tile chuyển (ALB-T1-01/05/09), vế triptych gỡ; 04 chuyển (ALB-T1-05); 05 vế tile chuyển (ALB-T1-04, số đĩa theo §2.3 — không giữ 36dp), vế triptych gỡ; 06 rà từng hằng số ở PR test; 07 chuyển (ALB-T1-01/05/06/13, ma trận T1–T10); 08 vế bấm tile chuyển (ALB-T1-10/18), vế folio gỡ; 09 vế tile chuyển (ALB-T1-13), vế nhãn folio gỡ; 10 vế Continue chuyển lên Home (ALB-T1-18), vế Suggested gỡ — phân loại cuối đã chốt, hết treo theo X9; 11 vế tile/bề mặt chuyển (ALB-T1-14/19), vế bộ kệ/folio gỡ; 12 giữ vai trò kê khai; 13 sống nguyên. Số phận bề mặt ghi rõ: `ThemeSelectScreen` gỡ hẳn (Home thay vai trò màn chính, tường thay vai trò chọn tranh, không còn đường vào), folio/triptych/ngăn gỡ hẳn, Desk gỡ cùng Shelf. Bỏ dẫn vòng giữa mục kê khai M4 và đoạn sửa-khoá cuối §3 (đoạn sửa-khoá nay trỏ thẳng lên bảng). X1 viết lại cho khớp §1 ("các bề mặt ngoài tường còn lại, nếu có"); §2.3 sửa câu widget đĩa dùng chung (tile/triptych đã gỡ, chỉ còn tường dùng). Danh sách 1b ở §8 cập nhật: bỏ màn gốc, X9 và viền/pill Masterpiece khỏi danh sách chờ chốt (đã ghi nhận quyết chat); X8 còn mở phần (ii) dạng dòng header, (iii) dấu cáo cho T3, (iv) màn xem tranh; N3 và các điểm chưa quyết giữ nguyên. Chưa viết test/feat; chưa gọi soát lại.
- ALBUM-1 feat (27/12/2026, nhánh `feat/album-1`, base main `1fdbc2e`, PR feat draft — lệnh code luôn theo contract head `0d5debdd` + Draft 4, chưa chờ contract qua vòng soát tiếp; soát code là bước riêng sau PR): Home mới là màn gốc (masthead PaperFox + đĩa menu; thẻ Continue khi có ván dở — luật chọn ván = luồng Continue hiện tại trong tập mở được, T10 khóa không tính; dòng "COLLECTION ARCHIVE — N of M Prints Restored"; tải totals lỗi vẫn hiện dòng không số để tường không bị khóa đường vào, INT-NG-06) + Gallery wall toàn màn hình (header cáo tròn + "COLLECTION ARCHIVE" + "N of M Prints Restored" + đĩa Menu; tiêu đề phòng số La Mã + tên + "n of M solved · Includes 1 Masterpiece"; lưới justified-rows đúng tỉ lệ tranh, 25 bức vừa một màn không cuộn; banner "The Level 1 Pack unlocks all remaining prints"; thanh chủ đề I–V ở chân, huy hiệu cổng 19/25 theo ĐỀ XUẤT X10 — khóa nhỏ trên ô thanh của chủ đề có `nextLevelLocked`); chủ đề vào tường: ván dở → `gallery_last_theme` → mặc định I Animals; Back tường → Home; "Back to themes" từ hoàn thành → tường cùng chủ đề. Luật ô theo ma trận T1–T10 của contract §3: mở chưa chơi phủ `#0C0804` 40%; khóa chưa chơi thêm `#0C0804` .22 (~53%); khóa đã giải/T10 đúng 40%; đĩa khóa Mẫu A (đĩa = .36 × cạnh ngắn ô kẹp 18–34dp, viền 1dp, hình khóa 56% đĩa) chỉ hiện trong lượt sáng của tranh khóa chưa chơi; dấu mảnh gỗ cho đang dở mở được, không %; dấu cáo cho đã giải (T5/T9/T8); Masterpiece chưa giải ô đen `#050505` + "?" + viền vàng, không thumb/pill/tên; đã giải hiện tranh + viền vàng + dấu cáo. Tranh tự sáng: chờ đầu 2,5s, tan 1,8s, giữ 2,6s, tối lại 1,1s, bức kế bắt đầu 1,3s sau khi bức trước bắt đầu tối lại; tập chọn = chưa chơi (gồm khóa thường, trừ Masterpiece chưa giải và T10), không trùng bức trước, một bức sáng cùng lúc, một ứng viên → đứng yên, Reduce Motion → một bức sáng ngay đứng yên, trang ẩn → chờ, rời tường → dừng; quầng ấm sau tranh mở được. Tên + "No. N" ở màn chọn chế độ (thu chữ tối đa 3 dòng, sàn 17 visible qua TextScaler, không ellipsis; `catalogueNumber == null` thì màn cũ nguyên vẹn). Gỡ hẳn: `ThemeSelectScreen`, `shelf_layout.dart`, folio/triptych/ngăn/Desk theo §3. Ba chênh lệch kê trong PR, không tự quyết: (1) Home bản nháp có tranh luân phiên + "Swap painting" + logo mở đầu — ngoài phạm vi, không làm; (2) màn View painting = X8(iv) chưa làm, bấm tranh mở được đi thẳng mode select; (3) "Back to Home" khớp bản giao. Số tự chọn đã kê: cỡ dấu cáo .28 kẹp 16–28dp, dấu mảnh gỗ .30 kẹp 18–30dp, quầng `tertiaryFox` alpha .35 blur 12, bo góc ô 6dp, Home có cáo tròn trang trí + wordmark. Lỗi thật bắt được khi port test: `_resolveAspects` setState trong build khi ImageStream hoàn tất đồng bộ (SOUND-T1-11/12 bắt) → hoãn ghi qua post-frame callback. Test: file mới `test/features/gallery_wall/gallery_wall_test.dart` 18 ca (ALB-T1-04/06/08/10/13/15/16/17/18 + layout + glow controller); port theo §3: nav_guard, unlock_flow (INT-UL-03/04 đọc khóa trên tường thay nhãn folio), shelf_vis_navigation (vế tile → tường, vế triptych gỡ), ramp_shell, word_completion_flow, completion_flow, masterpiece_flow, menu_shell, menu_home (viết lại), sound_chime, sound_hook (word), snap_feedback, jigsaw_restore, vintage_shell, word_play_artwork, jigsaw_play (WID-JP-11/12 — JP-12 bơm DAO file thật như JP-11), text_scale, theme_invariance, menu/settings/store/privacy (đổi bề mặt vào); xóa 11 file của bề mặt bị gỡ (puzzle_select, masterpiece_card, masterpiece_gold, shelf_continue, shelf_desk, shelf_folio, shelf_layout, shelf_vis, theme_select, ui1_overflow, ui2_dark_goldens). Suite đầy đủ trên PC (Windows): **+2045 −17** — cả 17 ca còn đỏ thuộc nhóm môi trường Windows, không ca nào thuộc bề mặt feat: 13 golden (MENU-GLD ×6, SAV1-G ×2, UI3-T1-11, UI31-T1-11, UI31-T1-19, LAN-T1-10 ×2 — golden chỉ có hiệu lực Linux CI), W2-T1-01 (working tree CRLF — `git ls-files --eol` cho `i/lf w/crlf`, blob LF khớp khóa; Linux checkout LF sẽ khớp), WID-FS-02 + WID-JP-28 (cùng một tràn RenderFlex 69px trên màn chơi không đụng tới, 200%/320×568 — nghi metric font Windows), WID-MS-04 (đường `catalogueNumber == null` giữ nguyên byte hành vi — nghi metric font Windows). Ba nhóm này chờ CI Linux trên PR phán quyết. `flutter analyze` sạch. tests.lock khóa lại theo byte blob git (đúng tập kê khai §3): 191 → 181 mục (bỏ 11 file đã xóa, thêm gallery_wall_test, 23 file port đổi hash, 0 thay đổi ngoài kê khai); header count/listhash sinh lại. Cổng tĩnh `check_e_step.sh`: đối chiếu nền main trên cùng cây Windows — main tự đỏ S3-06, S3-06b, WORDS-2, UI-5 (môi trường CRLF/dữ liệu); feat đỏ thêm do bề mặt bị gỡ theo §3: S3-04, S3-04a, S4-02, UI-1, UI-2, UI-4, UI-3.1, MENU-1, SHELF-VIS-1 (mỗi cổng dừng ở assert tồn tại của bề mặt cũ — theme_select_screen/shelf_*/puzzle_select_test/masterpiece_gold/ui1_overflow...); lỗi "raw colour literal" do feat gây ra đã sửa (bỏ `Colors.transparent` ở thanh chủ đề). **Việc còn treo, kê rõ trong PR:** sửa các cổng tĩnh trên cho khớp §3 + thêm cổng ALBUM-1 (chờ phán hướng), bước trung gian 1b (N3, X8(ii)/(iii)/(iv), X10, X4, X5, "No. N", quầng, hệ số .36, sàn vùng chạm 48×48dp đề xuất, số tổ chức §5.3, cách diễn đạt X7, dòng header khi Masterpiece đã giải), cổng §5.3 kiểm thử nhầm lẫn người thật (cứng, trước gộp), A23 light+dark dọc+ngang §5.2, soát code.
- ALBUM-1 feat — sửa theo verdict soát code lượt 1 (28/12/2026, comment 8120412121; PR #212, nhánh `feat/album-1`): cả 8 mục CHẶN đã sửa kèm test đỏ-trước/xanh-sau: (1) `layoutWallTiles` chọn phương án cho cạnh ngắn ô LỚN nhất (trước chọn ngược cực trị — bộ tỉ lệ thật của 5 chủ đề từng cho ô ~4,5dp; nay khớp đúng optimum brute-force trong test, cạnh ngắn thật đo 40–46dp ở các bề mặt §4 nhỏ — sàn 48dp trong contract là ĐỀ XUẤT chưa chốt, số đo thật kê chờ chốt ở 1b); (2) nhánh fallback thu cả gapX lẫn gapY theo scale; (3) viền ô + viền vàng vẽ ở foreground trên tranh đã clip (trước bị lớp con đục phủ kín); (4) quầng ấm là một lớp duy nhất dưới mọi ô (không còn quầng riêng từng ô đè tranh kề); (5) đích thoát theo nút người chơi bấm: "Back to themes" → tường đúng chủ đề, "Back to Home" → Home, bất kể đường vào (Continue / tường / tranh Home) — qua `onExitIntent` ở app.dart và `onBackToThemes`/`onBackToHome` ở Completion + Vintage; VintagePlayScreen giữ fallback về `onBackToThemes` khi shell chỉ wire một handler (dạng harness #205, ca VRB-05 giữ nguyên); (6) `gallery_last_theme` ghi khi phòng HIỆN RA, không chỉ khi bấm tab; (7) lượt sáng dừng khi route che (RouteAware + `galleryWallRouteObserver`) và chạy tiếp khi quay lại; (8) `_resolveAspects` xin khung mới khi hoàn tất ngoài build. Home có tranh luân phiên theo quyết đã chốt (chat 27/12/2026): chưa mua gói → pool là 2 tranh free đầu Level 1 của mỗi chủ đề; đã mua → 10 tranh (mỗi chủ đề 2 tranh lấy từ mọi level có trong manifest); đổi tranh mỗi lần mở app + nút "Swap painting" + bấm tranh ở Home chơi thẳng. "No. N" giữ số trong từng chủ đề (chốt, chat 27/12/2026 — mục 19 của verdict đóng ở phần số thứ tự; phần còn lại của mục 19 — thẻ Continue thêm tác giả/năm/số catalogue/dòng Level 1 Pack — chưa có quyết, vẫn chờ). Test bổ sung theo mục 10 của verdict: file pixel mới `gallery_wall_pixel_test.dart` (ALB-T1-01/03/05/07 đo điểm ảnh thật light + dark, viền ở hàng pixel ngoài cùng, quầng ở khe giữa hai ô, đĩa ở pha giữ sáng, route che thì lượt sáng dừng); ca ALB-T1-12 mới (tranh khóa chưa chơi BẮT BUỘC được chọn: hai ứng viên thì các lượt luân phiên nhau, đĩa chỉ đứng ở lượt của tranh khóa); ALB-T1-06 cấm thêm các tên kiểu "Busy Two"/"Shut Four"/"Done Three"/"Shut Five"/"Shut Ten"/"Hidden Gem" ở cả Text lẫn RichText; ALB-T1-08 đo tên thật `landscapes_1_10` = 146 ký tự (contract ghi 145 — số đo thật thắng, đã ghi ở đây); T10 chạy qua đường thật (provider + DB thật + entitlement giả, không fixture dựng tay); bề mặt ALB-T1-14/19 đủ 11 cỡ §4 + chữ 200% — bắt được lỗi thật: chữ chrome của tường tràn 319px ở chữ 200% → chữ header/heading/banner/thanh chủ đề co theo FittedBox scaleDown; khôi phục SHV-T1-13 nguyên ID trong gallery_wall_test; khôi phục `test/features/home/home_continue_test.dart` (UI4-T1-01/02/06/10 unit nguyên chất, 03/04 adapt sang Home), `test/theme/ui1_overflow_test.dart` (OVF-01 adapt sang Home, OVF-02–05 nguyên, OVF-06 chuyển thành ALB-T1-19 của tường), `test/theme/ui2_dark_goldens_test.dart` (T5-01…04 adapt sang Home/tường với 4 golden mới sinh trên Linux, T5-05…13 nguyên); bảng phân loại từng ca cho cả 11 file đã xóa/đổi ở `harness/ALBUM-1-test-case-classification.md` (gồm ca unit Continue và `shelfDecodeWidth` — hàm còn sống ở `puzzle_tile.dart`, ca unit của nó khôi phục trong gallery_wall_test). Helper mở tường trong vintage_shell_test và jigsaw_restore_test adapt: Home cao hơn sau khi có thẻ tranh → cuộn 'COLLECTION ARCHIVE' vào tầm nhìn trước khi bấm. Cổng `tool/check_e_step.sh`: sửa cả 9 cổng theo bảng phán ở mục 20 của verdict (S3-04: bỏ puzzle_select_test + 2 golden + WID-PS/GLD-PS, trỏ ALB-T1-10/13/17, giữ UNIT-CFG/UNIT-PS/INT-UL/ModeSelectScreen chỉ ở app.dart/cấm 0.75/cấm giá cứng/cấm skip; S3-04a: bỏ masterpiece_card_test + golden + GLD-MP, phần thẻ của WID-MP trỏ ALB-T1-05/06, giữ UNIT-MP/INT-MP/WID-MP-03/04/05 của mode select/validator/schema; S4-02: file màn đổi sang home_screen + gallery_wall_screen gồm assert cấm onPrivacySelected, giữ kiểm tài liệu/asset/quyền/URL + WID-PP/GLD-PP; UI-1: phân loại OVF-01…06 trong file test, giữ nguyên cổng; UI-2: đổi file màn, phân loại UI2-T5-01…13, giữ golden tối của màn còn sống + T1–T4/SystemChrome/thứ tự loadInitialThemeMode; UI-4: viết lại quanh Home — bỏ golden kệ + ca bề mặt kệ, giữ UI4-T1-13 + ca unit Continue, cấm màu thô, cấm filter/shader mở rộng sang home/ và gallery_wall/; UI-3.1: bỏ UI31-T1-05…07 + 2 golden puzzle_select, trỏ ALB-T1-05/06, giữ mọi ca completion/landscape + PERF-05 + 2 nơi truyền cờ masterpiece + ngưỡng ritual; MENU-1: mn_ts → home_screen.dart + thêm kiểm Menu ở tường, giữ MENU-T1-01…52; SHELF-VIS-1: ánh xạ ca sang ALB theo bảng §3 của contract, giữ SHV-T1-08 + SHV-T1-13 + hằng số dim + cấm skip + khóa test) và thêm cổng ALBUM-1 (đủ ALB-T1-01…19 — ID tính theo cụm ở đầu tên ca, khóa test, cấm filter/shader ở home/ + gallery_wall/, cấm màu thô, không còn tham chiếu ThemeSelectScreen trong lib/). Kết quả chạy cổng (Git Bash trên cây feat ở PC): cả 9 cổng đều OK — S3-04, S3-04a, S4-02, UI-1, UI-2, UI-4, UI-3.1, MENU-1, SHELF-VIS-1; cổng ALBUM-1 mới: thân cổng chạy OK khi đặt thử file contract vào cây (chạy xong gỡ ra ngay) — trên nhánh feat cổng dừng ở bước kiểm file vì `harness/contracts/ALBUM-1.md` đang nằm ở nhánh của PR #211 (chưa gộp), cổng chạy thật khi file contract vào cây. Cổng thứ mười UI-5: CHƯA chạy được trên Linux cho cả main và feat — bản clone mới trên VM Linux bị cờ execution-risk, cần xác nhận đích danh cây mới mới chạy được; đã báo điều phối, kết luận để ngỏ (không tự kết luận). SAV1-G ×2: CHƯA kết luận — trên Windows cả 2 golden đỏ như mọi golden khác (metric font Windows); feat không đụng đường render của mode select; chờ lượt Linux/CI phán, để ngỏ. Suite đầy đủ trên PC (Windows): hai lượt chạy cuối khi máy bị tải nặng đều +2071 −36, trong đó nhiều ca đỏ là TimeoutException chạm trần 10 phút/ca (pixel, T10 đường thật, SOUND-T1-11/12) — chính các file đó chạy riêng ở tốc độ thường đều xanh (gallery_wall + pixel + vintage_shell xanh hết sau sửa; jigsaw_restore + vintage_rect_board + vintage_shell xanh sau sửa fallback; home_continue + ui1 xanh); phần đỏ còn lại là nhóm môi trường Windows đã kê ở dòng ALBUM-1 trên (13 golden chỉ có hiệu lực Linux, W2-T1-01 CRLF, WID-FS-02/WID-JP-28/WID-MS-04 metric font Windows) cộng 13 ca ui2_dark_goldens (golden là bằng chứng Linux; riêng 4 golden mới chưa sinh được — chờ cây Linux được xác nhận như trên). Con số suite sạch cuối cùng chờ lượt Linux/CI. **Vẫn chờ chốt ở 1b, giữ nguyên code:** View painting X8(iv), huy hiệu X10, phần còn lại của mục 19, sàn vùng chạm (số đo thật 40–46dp so với sàn đề xuất 48dp), N3 và các điểm mở còn lại của contract. Chưa gọi soát lượt 2 ở bước này.
- ALBUM-1 feat — bổ sung Linux sau đợt sửa (28/12/2026, PR #212, nhánh `feat/album-1`, từ head `d9e069e`; xác nhận đích danh cây Linux trên VM — cây tạm bị xóa khi VM khởi động lại, nên cây được dựng lại bền trên cùng VM, clone HTTPS, đúng head `d9e069e`): (1) **Sinh đủ 4 golden mới** trên Linux Flutter 3.50.1: `home_dark.png` sha256 `67472998…`, `gallery_wall_owned_dark.png` `0b24df21…`, `gallery_wall_unowned_dark.png` `5a2717c3…`, `gallery_wall_masterpiece_dark.png` `bd9e4f48…` — mỗi golden chụp 2 lần liên tiếp sha256 trùng. Bắt được lỗi thật khi sinh: golden tường/Home ban đầu không ổn định vì dấu cáo `assets/splash/card_fox.png` giải mã bất đồng bộ — golden chụp lúc cáo chưa hiện (vùng diff duy nhất là đĩa cáo (20,20)–(56,56), 950px/0,29% ở UI2-T5-04, verify đỏ 2/2; UI2-T5-02 đỏ 1/2) → sửa `shot()` trong `ui2_dark_goldens_test.dart` để precache ảnh cáo trong `runAsync` trước khi chụp (mọi capture đều hiện cáo thật đã giải mã), sinh lại cả 4; sau sửa: verify UI2-T5-01…04 xanh 2/2 lượt từng ca và cả file 13/13. (2) **UI-5 — cổng thứ mười, ĐÃ KẾT LUẬN:** trên Linux, main `1fdbc2e` chạy `check_e_step.sh UI-5` = **OK** (mọi kiểm tĩnh + validator đạt, pytest content_pipeline 61 passed — máy cần sẵn pytest + jsonschema, bản VM thiếu nên phải cấp qua venv riêng, không sửa hệ thống); feat chạy UI-5 = **FAIL ngay kiểm đầu tiên** `lib/features/theme_select/theme_select_screen.dart does not exist` — cổng UI-5 còn ghim bề mặt ThemeSelect/Shelf mà contract ALBUM-1 §3 đã lệnh gỡ (feat không đụng `content_pipeline/`/`content/` — diff rỗng). Kết luận: feat LÀM ĐỎ UI-5, nhưng đỏ ở chính điểm cổng chưa được cập nhật theo §3 — UI-5 là cổng thứ mười cần sửa theo §3 như 9 cổng ở mục 20 của verdict 8120412121 (verdict chỉ liệt kê 9 cổng, chưa gồm UI-5); đây là nợ cập nhật cổng, không phải lỗi code feat. Chưa tự sửa cổng UI-5 ở bước này — chờ phán ở soát lượt 2. (3) **SAV1-G ×2 — ĐÃ KẾT LUẬN:** trên Linux tại đúng head feat, `SAV1-G-01/02` **XANH 2/2 lượt**; golden + file test không đổi so với main (không nằm trong diff); thay đổi của feat ở `mode_select_screen.dart` chỉ là tham số tùy chọn mới `catalogueNumber` (mặc định null → đường render cũ nguyên vẹn, SAV1-G không truyền tham số này). Kết luận: 2 ca đỏ trên Windows là metric font Windows như nhóm golden còn lại, KHÔNG phải hồi quy của feat. tests.lock khóa lại: 185 → 189 mục (+4 golden, hash `ui2_dark_goldens_test.dart` đổi do sửa `shot()`), `verify_tests_lock` trên cây Linux: OK. Chưa gọi soát code lượt 2 ở bước này.
- ALBUM-1 feat — đợt sửa 3 theo verdict soát code lượt 2 (28/12/2026, comment 8132397490; PR #212, nhánh `feat/album-1`, từ head `c4f2836`; cây Linux của nhánh, do xác nhận đích danh): (1) **Lưới: quy hoạch động thật** — `layoutWallTiles` nay tối ưu trên MỌI cách ngắt hàng (binary search trên sàn cạnh ngắn + DP dựng partition), bỏ hẳn luật chia đều `_chunk`; test đối chiếu bằng Pareto frontier độc lập + liệt kê toàn bộ composition cho n nhỏ (24 trial ngẫu nhiên): khớp tuyệt đối. Số đo lại từ tỉ lệ THẬT của 125 thumb (PIL, khớp danh sách đã ghim 100%): Space tối ưu thật 53,83dp ở vùng 358×590, 48,75dp ở 328×500, 34,23dp ở 343×324 (vùng này bị chặn bởi chiều cao — ngay cả tối ưu cũng chỉ 34,23dp). Ca Space trên code `_chunk` cũ: ĐỎ; trên code mới: XANH. (2) **Mục 7**: lượt sáng không chạy lại khi app resume lúc route đang che — cờ `_routeCovered` (didPushNext/didPopNext) + `didChangeAppLifecycleState(resumed)` chỉ `start()` khi không bị che; ca pixel mới dò cả offstage (`skipOffstage: false`) + bắn sự kiện paused/resumed lúc đang che: ĐỎ trên code cũ, XANH trên code mới. (3) **Mục 8**: bỏ cờ `_building` tự chế — điểm ghi aspect xét `SchedulerBinding.schedulerPhase == persistentCallbacks` thì hoãn post-frame + `scheduleFrame()`, ngoài build thì setState ngay; ca mới ghim ảnh thật a1p1 vào cache rồi bơm tường (FutureBuilder rebuild gặp stream hoàn tất đồng bộ): ĐỎ trên code cũ, XANH trên code mới; kèm sửa rò `info.dispose()` trong listener và nhánh `start()` ở pha fadingOut gọi `_schedule` hai lần tự hủy nhau (mục 11). (4) **Mục 18 — theo quyết đã chốt (chat 28/12/2026: "Chỉ lấy tranh đã mở được vào Home")**: pool Home người đã mua chỉ gồm tranh mở được (thuộc `accessiblePuzzleIds` — Level 2+ không bao giờ accessible) và không phải Masterpiece chưa giải; nhánh chưa mua lấy tranh free theo thứ tự manifest đã lọc, không backfill bằng tranh khóa. Ca mới: ĐỎ trên code cũ (Masterpiece chưa giải `animals_l1_3` đứng đầu pool), XANH trên code mới; sau khi giải xong Masterpiece thì được vào pool. (5) **Mục 19**: Home nhớ tranh đầu lần trước qua khóa settings `home_rotation_last_id` — trùng thì dời xuống cuối rotation; ca mới với Random cố định (hai lần shuffle giống hệt nhau): ĐỎ trên code cũ (setting null), XANH trên code mới. (6) **Mục 9**: ca T10 qua provider thật viết lại — mọi việc async thật bọc `runAsync` (bản cũ TREO >120s trên Linux vì `createTemp` + NativeDatabase trong fake-async — không thể đã xanh thật; thêm lỗi `threshold: 19` thay vì tỉ lệ 0,75); asserts sửa đúng contract T10 (lúc nằm yên: KHÔNG đĩa, KHÔNG dấu mảnh gỗ); ALB-T1-03 sửa gốc: `pumpWall` unmount trước để lần bơm hai tạo State mới. (7) **Pixel test viết lại (mục 4, 10)**: giá trị kỳ vọng GHIM SỐ tính tay hai lần từ hằng số contract (không đọc token production — đổi .40→.42 sẽ đỏ), dung sai 3→2, đủ trạng thái T1–T10 (thêm T6/T8/T9 thật), ca quầng đổi thành DIFFERENTIAL đo pixel BÊN TRONG mép phải của ô kề (quầng hugging: đo scanline cho thấy quầng chỉ đứng ở pixel đầu tiên ngoài ô, tắt hẳn ở 1,2dp — điểm sanity đặt đúng pixel đó); PNG sọc sinh bằng engine + AssetManifest.bin mã hóa thật như shelf_vis (bản PNG tự cuộn đọc trắng 250/255). (8) **SHV-T1-13 khôi phục cả thân ca gốc từ main** (nhãn "PaperFox" ở đúng 3 file + cấm 'Game Puzzle' + giữ package/file dữ liệu) — trước chỉ khôi phục ID. (9) **ALB-T1-08 sửa cho đúng shell thật**: shell LUÔN truyền `catalogueNumber` kể cả Masterpiece chưa giải (ca cũ tự truyền null rồi khẳng định ngược sự thật) — nay kiểm cả qua shell (Masterpiece ở tường → mode select hiện tên thật + "No. 1"). (10) **Cổng UI-5 viết lại theo bảng mục 12 của verdict**: file đích = home_screen + gallery_wall_screen + wall_layout + wall_glow + theme_progress (giữ); UI5-T1-01…11 → UI4-T1-01/02/03/04/06/10 + ALB-T1-18; folio → ALB-T1-10/13/16/17/18; T1-25 → ALB-T1-14/19; T1-27 → ALB-T1-15; T1-28 ghim `shelfDecodeWidth` trong gallery_wall_test; T1-29/30 bỏ có lý do; T1-31 + T2-01/02 + cấm skip/xfail giữ nguyên; bỏ yêu cầu `completionUsesTwoColumns` cho tường/Home; cấm `height < 480` + filter/shader mở rộng sang home/ + gallery_wall/; cấm 125/25 trỏ 5 file mới; cổng kiểm thêm UI5-T1-16/26 đã phân loại. Mục 13: SHELF-VIS-1 đòi thêm ALB-T1-09/10/13/18/19; MENU-1 áp vòng cấm `mn_gone` cho cả tường; cổng ALBUM-1 thêm `wall_glow.dart`. **UI-5 trên head mới: OK** (kèm validator + pytest 61 passed). (11) **Bảng phân loại sửa theo mục 15**: SHV-T1-05→ALB-T1-04; SHV-T1-06→ALB-T1-01+04; SHV-T1-12→ALB-T1-06/13; WID-PS-01→ALB-T1-15+13; WID-PS-02→ALB-T1-10; WID-PS-06→ALB-T1-15; UI4-T1-06 widget→ALB-T1-15; UI5-T1-27→ALB-T1-15; WID-TS-04→ALB-T1-16; thêm hàng UI5-T1-16 + UI5-T1-26 (REMOVED-WITH-SURFACE); ghi chú golden UI2-T5 "pending" đã cũ — sửa; ghi chú WID-TS-06/07 thay bằng số đo đợt 3. (12) **Gỡ 13 golden kệ mồ côi** (theme_select*.png ×7, puzzle_select_*.png ×6 — không test nào còn đọc). (13) **Ảnh render thật (mục 26)**: file mới `gallery_wall_real_render_test.dart` — provider thật + rootBundle thật + DB in-memory: Space + Landmarks đủ 11 cỡ §4 × light/dark (44 ảnh), cả 5 chủ đề ở 390×844 owned (10 ảnh), Home có thẻ tranh luân phiên owned/unowned × light/dark (4 ảnh) — mọi ô kiểm: trong lưới, đúng tỉ lệ thumb thật (webp giải mã thật), banner không chồng; ảnh + bảng số vùng chạm đo từ cây widget sống ở thư mục bằng chứng ngoài repo (ngoài repo). (14) **CI Linux trên head mới (mục 27)**: `flutter analyze` sạch; **suite đầy đủ +2119, All tests passed** (gồm W2-T1-01, WID-FS-02, WID-JP-28, WID-MS-04 và mọi golden — nhóm từng để ngỏ đã có kết quả Linux rõ ràng: đều xanh); toàn bộ 32 cổng tĩnh của CI: OK; cổng ALBUM-1 vẫn dừng ở bước kiểm file contract (file nằm ở nhánh PR #211 — mục 16 của verdict được tạm qua, điều kiện gộp #211 trước rồi chạy lại). tests.lock khóa lại: 189 → 177 mục (−13 golden mồ côi, +1 file render thật, hash các file đã sửa), `verify_tests_lock`: OK. **Vẫn chờ chốt ở 1b, giữ nguyên code:** mục 20 (bấm tranh Home vào thẳng bàn hay qua mode select), sàn vùng chạm (bảng đo đợt 3: Space 53,8dp ở 390×844; 48,8dp ở 360×740; 34,2dp ở vùng 343×324; ngang thấp 740×360 chỉ 25–27dp vì lưới bị nén chiều cao), N3, X8(iv), X10, X4, X5, X8(ii)/(iii), phần còn lại mục 19 lượt 1, "No. N" cho Level 2 (mục 22). Chưa gọi soát lượt 3 ở bước này.
- ALBUM-1 feat — đợt sửa 4 theo verdict soát code lượt 3 (28/12/2026, comment 8134166383; PR #212, nhánh `feat/album-1`, từ head `eed0371`; cây Linux của nhánh): (1) **Mục 6 — ca quầng viết lại cho bắt được lỗi cũ thật**: ca nay TẮT `debugDisableShadows` (khôi phục khi ca xong), ảnh T2 ghi đè trắng phẳng, đo pixel BÊN TRONG mép phải T2 (điểm vòng 3 đo nằm trong khe 10dp giữa hai ô nên quầng từng-ô không bao giờ chạm tới) + điểm sanity ở khe T3–T4. Mutant đưa bóng về từng ô (kiểu vòng 1): ĐỎ thật — kênh xanh lá 251 thay vì 255 tại điểm đo trong T2; code đúng: XANH (file pixel 6/6). (2) **Mục 8 — ALB-T1-18 viết lại ĐÚNG ca** ở `vintage_shell_test.dart` (lượt 3 sửa nhầm ca nhớ phòng): loader có thêm tranh Space (`space_1_01` + save dở của nó); ca 1: Continue → giải xong → "Back to themes" → assert ô `wall-tile-space_1_01` đứng, ô Animals không; ca 2: tường → phòng Space → mở game → menu "Back to Home" → Home đứng, tường không. Mutant vô hiệu `_noteExitIntent` trong `lib/app.dart`: cả hai ca ĐỎ đúng assert đích; code đúng: XANH. (3) **Mục 9 — chữ 200% CÙNG banner trên đủ 11 cỡ §4, tỉ lệ thật: bắt lỗi bố cục THẬT** — ở 740×360 chữ 200%, chrome ăn hết chiều cao, lưới cao **0dp, không ô nào đứng** (856×384 thì qua). Sửa TRONG phạm vi contract (ALB-T1-19 chỉ đòi 5 phần đứng + lưới đủ 25 ô): trần chữ của tường `wallTextScaleCap = 1,35` qua widget `_CappedTextScale` — tiền lệ 1,35 là số đã chốt ở §0 #205 điểm H2 cho chữ không được lớn quá khung. Sau sửa: 11/11 cỡ đứng đủ, banner không đè lưới/thanh; mutant bỏ trần: ca suite nhanh ĐỎ; có trần: XANH. Ca ALB-T1-19 ở suite nhanh nay cũng chạy 200% + banner đủ 11 cỡ. Hệ quả số đo (kê ở mục 17): ở 200% hai cỡ ngang thấp ô chỉ còn ~10–12,5dp cạnh ngắn — đứng được nhưng không chạm được; đổi luật cho các cỡ đó (cuộn/phóng) là việc chốt ở 1b, KHÔNG tự đổi. (4) **Mục 13 — bỏ đường dẫn cứng tuyệt đối**: file render chỉ ghi ảnh/bảng khi có biến môi trường `ALBUM1_EVIDENCE_DIR`; CI/máy khác không đặt biến → chỉ assert, chạy được ở mọi máy. (5) **Mục 14 — ảnh render đáng tin**: Home truyền `initialThemeMode` thật vào MyApp (bản vòng 3 bọc MaterialApp dark nhưng MyApp tự dựng theme light — ảnh "dark" vòng 3 nhiều khả năng là ảnh light; ảnh dark đợt này nền tối thật, đã mở kiểm bằng mắt), chờ MỌI Image (thẻ Home + cáo) giải mã xong bằng precache trước khi chụp, assert Home đứng bằng dòng caption ` · No. ` (không dựa find.byType(Image)); tự mở kiểm: Home light/dark (tranh Venice / Pissarro hiện đủ), tường Space light + Landmarks dark (25 ô tranh thật đúng tỉ lệ, ô Masterpiece đen viền vàng, banner + thanh đứng đúng), 740×360 chữ 200% (25 ô đứng một hàng, banner/thanh không đè). Bộ ảnh + bảng: thư mục bằng chứng ngoài repo (80 ảnh). (6) **Mục 17 — bảng vùng chạm đủ**: 5 chủ đề × 11 cỡ §4, CÓ banner, light (dark bằng light), kèm số chữ 200% cho Space/Landmarks, có cột `banner` phân biệt hàng đã-mua ở 390×844; ghi rõ số đo trên TOÀN BỀ MẶT TEST — vùng hệ thống (status/nav/notch) CHƯA trừ, máy thật sẽ thấp hơn đúng bằng các vùng đó. Bỏ chú thích dùng số cũ 343×324 (đo lại: vùng lưới thật ở 375×667 là 343×420 → 41,34dp). **Các cỡ DƯỚI 48dp ở chữ thường**: 360×740 (Animals 46,13 / Landmarks 46,05 / Landscapes 41,05; Maps 49,50, Space 48,75 đạt), 375×667 (Landmarks 42,59 / Landscapes 43,19 / Space 41,34; Animals 48,53, Maps 48,49 đạt), 856×384 (cả 5: 29,88–44,90), 740×360 (cả 5: 24,96–37,50). Ở chữ 200%: thêm Landmarks 360×740 = 40,49; hai cỡ ngang thấp tụt còn ~10–12,5. Bảng này là cơ sở chốt sàn ở 1b. (7) **Mục 4 (không chặn, sửa trước §0)**: Reduce Motion — controller KHÔNG chọn lại tranh khi resume (`_pick()` chỉ khi chưa có lượt; ca mới ĐỎ trên mutant chọn-lại: Expected 1, Actual 2), tile không chạy tween 1,8s khi Reduce Motion (cờ `reduceMotion` từ controller, duration zero); gỡ listener ảnh khi rời tường (theo dõi stream/listener theo id, remove trong dispose + khi hoàn tất/lỗi). (8) **Mục 5**: Home nhớ cả tranh đã Swap tới và tranh đã bấm mở — callback `onRotationPaintingShown` của HomeScreen, shell nối vào `AssetHomeProgressProvider.noteRotationPaintingShown` ghi `home_rotation_last_id` (giữ nguyên interface `HomeProgressProvider` — 10 fake `implements` trong suite không vỡ); ca Swap mở rộng assert cả hai đường ghi. **CI Linux trên head mới**: `flutter analyze` sạch; **suite đầy đủ +2123, All tests passed** (số +2135 đăng ở bản đầu của mục này KHÔNG khớp log `full-suite-r4.log` kết thúc +2123 — đính chính tại đợt bổ sung sau verdict lượt 4, xem mục ngay dưới); cổng tĩnh trong log `gates-r4.log`: **30 OK + 2 FAIL** (WORDS-2, UI-5 — lượt chạy đó thiếu pytest; chạy lại có pytest ở đợt bổ sung: **cả 32 OK**, log `gates-r4supp.log`); cổng ALBUM-1 vẫn chờ contract #211 vào cây. tests.lock khóa lại 4 file test đã đổi (giữ 177 mục), `verify_tests_lock`: OK. **Vẫn chờ chốt ở 1b**: sàn vùng chạm theo bảng đợt 4 (gồm câu hỏi riêng cho hai cỡ ngang thấp ở chữ 200%), mục 20, N3, X8(iv), X10, X4, X5, X8(ii)/(iii). Chưa gọi soát lượt 4 ở bước này.
- ALBUM-1 feat — đợt BỔ SUNG sau verdict soát code lượt 4 (28/12/2026, comment 8135727844; PR #212, nhánh `feat/album-1`, head code `1c2fa14` từ `b6e59be`; cây Linux của nhánh): đóng mục CHẶN duy nhất còn lại (mục 9 của verdict — số liệu/log không khớp) + hai nhánh Reduce Motion (mục 7) + cặp ảnh Home dark (mục 5) + sửa nhỏ trần chữ (mục 3). **Đợt này CÓ đổi `lib/` + `test/`** (kê ở cuối mục) — theo điều kiện 2 của verdict, phần diff này cần soát đối chiếu riêng; các log dưới đây là của đúng head `1c2fa14`. (1) **Số liệu chạy lại từ đầu trên đúng head, mọi log in SHA ở dòng đầu** (thư mục thư mục bằng chứng ngoài repo ngoài repo): suite đầy đủ `flutter test` = **+2127, All tests passed**, exit 0 (`full-suite-r4supp.log`) — đúng bằng 2123 của log đợt 4 + 4 ca mới của đợt này; toàn bộ cổng tĩnh với venv pytest trên PATH = **32/32 OK** gồm cả WORDS-2 và UI-5 (`gates-r4supp.log`) — hai FAIL ở log đợt 4 là do lượt chạy đó thiếu pytest, nay có log chạy lại xanh; cổng ALBUM-1 vẫn dừng ở bước kiểm file contract (file ở nhánh PR #211, như các đợt trước); `verify_tests_lock` = OK (`verify-tests-lock-r4supp.log`); `flutter analyze` = No issues found (`analyze-r4supp.log`). Số sai ở mục đợt 4 bên trên đã sửa tại chỗ: +2135 → +2123, "32 cổng OK" → 30 OK + 2 FAIL kèm giải thích. (2) **Reduce Motion, nhánh reload**: lượt sáng sống sót qua `_reloadRoot` — shell giữ trí nhớ pick theo phòng (`_wallGlowPicks` trong app.dart), tường báo pick đang đứng qua `onGlowPickChanged`, controller mới nhận `initialPick` (chỉ áp cho controller đầu tiên của phòng mở đầu; vào phòng bằng thanh I–V vẫn bắt đầu lượt mới theo §2.2); pick mang theo đứng sáng lại (pha holding), dưới Reduce Motion thì settle đúng pick đó. **Nhánh lật cờ**: `_glowFor` nay so cả cờ Reduce Motion lúc controller được dựng — bật/tắt cờ khi tường đang mở thì controller được dựng lại ngay, pick đang sáng mang sang controller mới. Ca kiểm chứng mới: 2 ca controller (pick mang theo settle dưới Reduce Motion + đứng sáng dưới chuyển động thường rồi chu trình đi tiếp; pick cũ hết hạn bị bỏ qua) + 2 ca bề mặt (pick sống sót qua reload — seed khác thì ô khác sáng, chứng minh seed quyết định; bật Reduce Motion giữa lúc tường đứng — tranh đang sáng settle và lượt dừng hẳn 30s). Mutant: bỏ so cờ → ca lật cờ ĐỎ; bỏ mang pick → ca reload ĐỎ; code đúng: XANH (log `home-reshoot-and-mutants-r4supp.log`). (3) **Cặp ảnh Home dark trùng hash — kết luận: KHÔNG phải lỗi chụp**: ca render đợt 4 cấp cho FakeEntitlementService `{'level1_pack'}` (product id) trong khi app hỏi entitlement id `'level1'` (StoreConfig + `config/game_config.json`) — cả hai lượt "owned" thật ra đều unowned, cùng rút từ pool free 10 tranh với Random không ghim, cặp dark tình cờ đứng cùng tranh đầu (~1/10) nên màn hình giống hệt từng byte (Home không có gì khác phụ thuộc owned); cặp light đợt 4 đã khác nhau (860226 vs 839020 byte) — đường chụp vốn trung thực. Đã sửa ca: fake cấp đúng `'level1'`, provider nhận Random ghim (4201 unowned / 4202 owned), in id tranh lúc chụp. Chụp lại: unowned đứng `maps_1_02`, owned đứng `landmarks_1_07` (ngoài pool free — chứng minh pool owned chạy thật); 4 hash đều khác nhau; chạy 2 lần liên tiếp khớp byte (Random ghim cho bằng chứng tái lập được). Bốn ảnh mới đã thay vào thư mục bằng chứng ngoài repo. (4) **Sửa nhỏ trần chữ (mục 3 của verdict)**: `_CappedTextScale` dùng `textScaler.clamp(maxScaleFactor: 1.35)` thay cho `TextScaler.linear(1.35)` — không còn nguy cơ phóng chữ lớn vượt mức bộ co phi tuyến của hệ thống yêu cầu; các ca chữ 200% (ALB-T1-19 + render) vẫn xanh trong suite. **Kê khai đổi code đợt này**: `lib/` — `wall_glow.dart` (thêm `initialPick`), `gallery_wall_screen.dart` (`_glowFor` so cờ + seed + báo pick, `_CappedTextScale` clamp, thêm 2 tham số widget tùy chọn), `app.dart` (trí nhớ pick + nối dây); `test/` — `gallery_wall_test.dart` (+4 ca), `gallery_wall_real_render_test.dart` (ca Home: entitlement đúng + Random ghim + in id); `harness/tests.lock` khóa lại đúng 2 file test đã đổi (giữ 177 mục). CI GitHub trên PR cho head `1c2fa14`: combined status qua connector = pending, 0 status (connector không đọc được Actions check-runs) — bằng chứng chạy thật là bộ log Linux trên. **Vẫn chờ chốt ở 1b** (không đổi): trần chữ 1,35 cho tường (mục 10 của verdict), sàn vùng chạm + ba ghi chú bảng vùng chạm (mục 6), mục 20, N3, X4, X5, X8(ii)/(iii)/(iv), X10, phần còn lại của thẻ Continue, ghi nhận chính thức quyết "chỉ lấy tranh đã mở được vào Home". Sau đợt này: gộp #211 → chạy cổng ALBUM-1 thật → §5.3 người thật → A23 §5.2 → §0 trên head cuối.
- **Đợt làm lại Home theo bản Draft 4 (chốt ở chat điều phối 28/12/2026 — quyết ở chat, CHƯA PHẢI §0; §0 chỉ tính khi chủ dự án đăng comment GitHub của chính mình trên head cuối, PR #212):** Home dựng lại thành MỘT màn không cuộn đúng bố cục đã chốt — hero chiếm phần lớn màn (tranh vẽ dạng bàn ghép có đường mảnh theo painter S3-08 dùng lại từ màn chơi, đóng khung gỗ + viền vàng; biển "PaperFox / JIGSAW PUZZLES" đè góc trên trái; đĩa menu MENU-1 ở vị trí A cạnh biển — xem điểm dừng dưới đây), panel dưới hero (dòng theme viết hoa kèm "No. N" trong chủ đề, tên tranh, tác giả + năm, tiến độ mảnh THẬT, nút hành động, cáo ngủ bên phải), đáy màn một dòng "Collection Archive · N of 125 Prints Restored". **Hai guardrail đã chốt giữ đúng và có test ghim:** (1) mảnh thiếu trên hero là HỌA TIẾT CỐ ĐỊNH theo lưới (ô (grid−1, grid−2): 3→(2,1), 4→(3,2), 6→(5,4)) — không đọc save, không theo tiến độ; panel ghi số thật của ván dở (Niagara 0/36 thì "0 of 36 pieces"). (2) Có ván dở → hero LÀ ván dở và KHÔNG có Swap; không có ván dở → hero là tranh luân phiên theo luật đã chốt (chưa mua: 2 tranh free mỗi chủ đề; đã mua: 10 tranh khắp 5 level; chỉ tranh đã mở được; nhớ tranh lần trước) và CHỈ khi đó mới có Swap. **Ba chi tiết thi công phải kê khai:** (a) nút menu GIỮ vị trí A của MENU-1 §2.2 (đĩa đứng cạnh biển, bên trái) thay vì góc trên phải như ảnh bản nháp — MENU-T1-01/05 đã khóa vị trí A và contract ALBUM-1 port nguyên vẹn, nên điểm này KHÔNG tự đổi, chờ phán ở bước 1b/§0; (b) nút Swap chuyển thành chip đè góc dưới phải của hero (nhãn nguyên văn "Swap painting") — đo thật cho thấy cột panel cạnh cáo chỉ ~238dp ở máy 390dp trong khi nút hành động + Swap cạnh nhau cần ~380dp (riêng nút "Continue" ở chữ 200%/320dp đã 275dp, tràn cột 107dp), để nguyên trong panel là tràn thật trên máy thật; (c) nhãn nút hành động ở chế độ luân phiên là "Play" (chế độ ván dở giữ "Continue"). **Các lỗi tràn đo được và đã sửa trong đợt:** hàng tiến độ cạnh cáo bị bóp còn ~70dp làm chữ quấn 8 dòng (240dp) → xếp chồng chữ trên thanh; các dòng ngắn của panel (theme/tác giả/số mảnh/dòng Archive) áp luật WID-FS co-vừa-một-dòng thay vì quấn; biển PaperFox thiếu trừ hao padding của chính nó trong công thức bề ngang → đẩy đĩa menu lòi 8dp khỏi hero ở 320dp và cổng UI2-T3-09 cắt nút chạm của đĩa còn 40dp (đã trừ đủ 28dp padding); khoảng đệm "compact" chỉ ở màn thấp <500dp + chữ >130% (tràn +27dp ở 740×360/200% trên fixture, +8dp nữa với tên tranh thật dài). Hai bản ghi record trong lib/ phải đổi sang trường có tên vì cổng tĩnh "hardcoded price" đọc `.$1`/`.$2` như giá tiền. **Bằng chứng tại máy (Linux, Flutter 3.50.1):** test mới viết đỏ-trước `test/features/home/home_hero_test.dart` (5 ca: hai guardrail hai chiều, ô họa tiết cố định ở 0 và 20 mảnh, hàm thuần, dòng chân bản nháp); suite chạy theo cụm, mọi cụm xanh — home+menu+text-scale+overflow 25, golden tối 13, tường 46, render thật 6, shell/app_shell 57, vintage+jigsaw 1366, word+completion+pixel 136, phần còn lại 508, chạy lại sau sửa cuối 70; analyze sạch; cổng tĩnh theo đúng danh sách CI 40/40 OK (32 bước check_e_step + hợp đồng E* + engine-pure + tests-lock; WORDS-2/UI-5 cần venv pytest như các đợt trước); golden `home_dark.png` sinh lại trên Linux (chụp 2 lần, sha256 `9f2f6bcb…` trùng). **Render thật (manifest + thumb thật):** Home đứng đủ 11 cỡ §4 ở light + 390×844 light/dark × owned/unowned (tranh đứng được gọi tên trong log: unowned `maps_1_02`, owned `landmarks_1_07`) + 200% chữ ở hai cỡ ngang thấp 740×360/856×384 — không exception, không tràn; ảnh ở thư mục bằng chứng ngoài repo (chữ trong ảnh render là khối giữ chỗ của rig test — hình học là thứ được đo; chữ thật nghiệm thu trên A23). tests.lock khóa lại 178 mục (thêm 1 file test mới, 19 file đổi, golden mới), verify OK; phân loại ca test đã đổi ghi ở `harness/ALBUM-1-test-case-classification.md` mục "Home rework". **Kê khai đổi file:** `lib/` — `home_screen.dart` (dựng lại), `hero_board_painter.dart` (mới), `theme_progress.dart` (thêm trường `number` cho thẻ Continue, điền bằng `positionInLevel`), `app.dart` (truyền `gridSizes` vào HomeScreen); `test/` — 1 file mới + 19 file thích ứng (finder dòng Archive ở các site thuộc Home, bỏ scrollUntilVisible ở Home vì Home hết cuộn, assert panel mới ở UI4-T1-03 và 2 ca tường, ma trận §4 cho Home ở real-render) + golden. Các điểm 1b còn lại (sàn chạm, X10, N3, X4, X5, X8(ii)/(iii)/(iv), phần còn lại thẻ Continue) KHÔNG thuộc đợt này và không đổi. Chưa gọi soát cho đợt này theo lệnh giao. Sau đợt này vẫn: gộp #211 → chạy cổng ALBUM-1 thật → §5.3 người thật → A23 §5.2 → §0 trên head cuối.
- **Đợt dời đĩa menu Home sang góc phải (chốt ở chat 28/12/2026: "the menu disc to the top right", PR #212, từ head `3871384`):** điểm dừng vị trí menu của đợt làm lại Home đã được phán — đĩa hamburger của Home rời vị trí A của MENU-1 §2.2 (cạnh biển, bên trái) sang **góc trên PHẢI của hero**, đối xứng biển PaperFox ở góc trên trái, đúng ảnh bản nháp. Đây là **ĐỔI LUẬT theo quyết đã chốt**, ghi thành erratum cho MENU-1 ở phần Home (bảng phân loại `harness/ALBUM-1-test-case-classification.md` mục "Menu disc erratum"); **phạm vi áp dụng: chỉ Home** — đĩa header của Gallery wall (key riêng `wall-menu-disc`), các đĩa của màn chơi và đĩa Back của các trang Menu giữ nguyên vị trí theo contract của chúng, không đổi. **Thi công:** đĩa thành `Positioned(right: 20, top: 20)` độc lập trong hero; biển đứng một mình ở góc trái; công thức trần bề ngang của biển giữ NGUYÊN giá trị (phần dự trữ cho đĩa bằng nhau, chỉ đối xứng phía) nên độ vừa ở 320dp/chữ 200% mà trần đó bảo vệ không đổi; comment trong `home_screen.dart` + `app.dart` ghi quyết + phạm vi. **Test đổi theo luật mới (đỏ-trước/xanh-sau):** MENU-T1-01 viết lại — một đĩa duy nhất ở góc trên phải hero (tâm đĩa phải hơn tâm wordmark và nằm nửa phải màn, cùng dải ngang với wordmark, 40×40; mép phải của VÙNG CHẠM đối xứng mép trái của biển — cả hai 32 = 12 đệm trang + 20 đệm hero; đĩa vẽ nằm giữa vùng chạm 48 nên mép đĩa vẽ lùi 4dp); MENU-T1-05 viết lại — ngang 856×384 đĩa ở góc trên phải (tâm nửa phải, inset phải vùng chạm 32), chạm vẫn mở trang Menu; cả hai ca ĐỎ trên code cũ đúng assert đích (tâm đĩa cũ ở dx=222) và XANH sau khi dời. MENU-T1-06 (320dp/200%) và UI2-T3-09 (vùng chạm 320dp/200%) chạy lại XANH không đổi assert. **Golden `home_dark.png` KHÔNG đổi, không sinh lại:** ảnh UI2-T5-01 bơm HomeScreen không nối callback menu nên đĩa không đứng trong golden — file giữ nguyên byte, ca verify XANH. **Bằng chứng tại máy (Linux, Flutter 3.50.1):** analyze sạch; suite theo cụm XANH hết — menu + home + theme/goldens + app_shell hai cây + settings + gallery_wall + privacy + store = **+317, All tests passed** (gồm render thật); cổng tĩnh đúng danh sách CI **40/40 OK** (32 bước check_e_step + hợp đồng E* + engine-pure + tests-lock; WORDS-2/UI-5 bằng venv pytest như lệ); tests.lock khóa lại đúng 1 file đổi (`menu_home_test.dart`), giữ 178 mục, `verify_tests_lock` OK. **Render lại Home 390×844 light + dark** (rig render thật qua MyApp, thumb thật): đĩa đứng góc trên phải hero ở cả hai mode, trong khung, đối xứng biển — đã xem trực tiếp ảnh light (unowned `maps_1_02`) và dark (owned `landmarks_1_07`); ma trận Home 11 cỡ §4 + 200% hai cỡ ngang thấp chạy lại trong cùng file render: không exception, không tràn; ảnh ở thư mục bằng chứng ngoài repo (chữ trong ảnh rig là khối giữ chỗ — hình học là thứ được đo; chữ thật nghiệm thu trên A23). **Kê khai đổi file:** `lib/` — `home_screen.dart` (vị trí đĩa + doc), `app.dart` (comment); `test/` — `menu_home_test.dart` (T1-01/05 + comment đầu file); `harness/` — tests.lock (1 hash), bảng phân loại (mục erratum mới), progress.md (mục này). Chưa gọi soát cho đợt này theo lệnh giao. Sau đợt này vẫn: chốt nốt 1b → gộp #211 → chạy cổng ALBUM-1 thật → §5.3 người thật → A23 §5.2 → §0 trên head cuối.
- ALBUM-1 đợt sửa Home theo verdict soát CODE **8151160070** (head `cb171b9` — CHỈNH 2 CHẶN + các KHÔNG CHẶN). Loại: **CODE CHẠY ĐƯỢC**. **CHẶN 1 + CHẶN 2 (ngang thấp §4):** đo bằng PHÔNG THẬT (Fraunces + Atkinson Hyperlegible nạp bằng FontLoader trong test) TRƯỚC khi sửa — 740×360: hero **98dp** ở chữ 100% (board 74dp; chip Swap [571.6,40 → 136.4×48] phủ gần trọn vùng chạm đĩa [660,30 → 48×48], tâm đĩa nằm trong Swap: chạm Menu thành đổi tranh) và **30dp** ở chữ 200% (board 6dp; đĩa bị hero 6–36 cắt còn ~10dp; Swap ở y −52, ngoài hero hoàn toàn); 856×384: **122dp** (Swap đè góc dưới-phải vùng chạm đĩa) và **54dp** (đĩa bị cắt 14dp; Swap y −28). Đây cũng là lời giải cho cặp ảnh text200 trùng hash từng byte qua hai đợt: đĩa không hề có trong ảnh. **Sửa bằng BỐ CỤC CẠNH** cho màn ngang thấp (cao <500 và ngang > dọc): cột panel rộng 320dp bên trái (dòng theme + "No. N"; tên tranh MỘT dòng thu-vừa theo luật WID-FS như các dòng kề; tác giả + năm; số mảnh + thanh tiến độ; nút + cáo 56dp cùng hàng), hero bên phải chiếm hết chiều cao còn lại, dòng Archive full-width ở đáy; **portrait giữ nguyên bố cục cột bản nháp**. SAU khi sửa (cùng rig đo): hero **287/273dp** ở 740×360 và **311/297dp** ở 856×384 (chữ 100%/200%) — đĩa trọn trong hero, inset phải của vùng chạm vẫn 32 (MENU-T1-05 không đổi assert), biển trọn, Swap không giao đĩa/biển, chạm tâm đĩa mở Menu và không đổi tranh, chạm Swap đổi tranh và không mở Menu. Test đỏ-trước mới `test/features/home/home_landscape_geometry_test.dart` (6 ca: 2 cỡ × 2 cỡ chữ, biến thể Continue ở 740×360/200%, biến thể dark 740×360/200%) ghim KẾT QUẢ (hero ≥180dp; đĩa/biển/Swap trọn trong hero; không rect nào giao nhau; chạm trúng đích) — đỏ đúng assert đích trên code cũ (98/30/122/54), xanh sau sửa. Ma trận render Home (`gallery_wall_real_render_test.dart`) thêm **assert hình học** tương tự cho đủ 11 cỡ §4 ở 100% + 2 cỡ ngang thấp ở 200% (trước đây ma trận chỉ assert "không exception" nên hero sập về 0 vẫn xanh); cặp ảnh text200 chụp lại: 740×360 sha256 `1a749715…`, 856×384 `2cb86160…` — khác hash cũ bị kẹt (`481b10a0…`/`dae68a35…`) và khác nhau; đã xem trực tiếp ảnh 740×360/200%: bố cục cạnh, đĩa ở góc phải hero, Swap ở góc dưới-phải hero, không chồng. **KHÔNG CHẶN (a) — trí nhớ rotation:** `_rotationPool` bỏ hẳn việc tự ghi `home_rotation_last_id` mỗi lần load; HomeScreen báo tranh đang ĐỨNG qua `onRotationPaintingShown` ngay khi hai load xong và CHỈ khi rotation là hero (ván dở đứng → không báo, trí nhớ không nhúc nhích). Test item 19 điều chỉnh theo đúng đường sản xuất (loadHome một mình KHÔNG ghi gì — assert null; ghi qua `noteRotationPaintingShown` như shell vẫn làm; lần mở sau vẫn đứng tranh khác trước, tranh cũ vẫn còn trong pool) và item 21 (notedShown bắt đầu bằng 'a1p1'); ca widget mới trong `home_progress_honesty_test.dart`. **KHÔNG CHẶN (b) — số mảnh của rotation:** `_loadCard` nay trả thêm cờ lỗi → `_HomeModel.cardFailed` → subject rotation mang `showProgress=false`: khi load Continue LỖI, panel không in số mảnh và không vẽ thanh (số 0 chỉ in khi load trả lời "không có ván dở" thật); ca widget đỏ-trước/xanh-sau trong cùng file honesty. **Kê lại phần Masterpiece của (b):** dòng SHV-T1-10 trong bảng phân loại nói sai hàm — "Continue never picks a masterpiece" là luật của `computeSuggestedPrint` (gợi ý của Desk đã gỡ), còn `computeContinueCard` chỉ lọc hợp lệ/mở-được/mới-nhất theo UI-4 §2.1 nên save Masterpiece mới nhất THẮNG thẻ và in placedCount thật của save — ca đơn vị mới trong `home_continue_test.dart` ghim đúng điều đó (thắng thẻ, 3 mảnh thật, cờ masterpiece bật). Không rò rỉ bí mật: tường chỉ mở Masterpiece ĐÃ GIẢI (`gallery_wall_screen.dart` — chưa giải không mở được) nên Masterpiece chưa giải không bao giờ có save để lên thẻ (ĐÍNH CHÍNH theo verdict 8222260268, nit 13: tiền đề này SAI — người đã mua mở được MỌI tranh Level 1 từ tường (`accessible_puzzles.dart`), Masterpiece chưa giải vẫn có save và vẫn lên thẻ được; căn cứ đúng là luật lọc theo tập mở được của UI4-T1-02, xem hàng SHV-T1-10 trong classification); Masterpiece trên thẻ luôn là tấm đã giải đang chơi lại, tranh và tên đã lộ diện hợp lệ. **KHÔNG CHẶN (c) — lời kê pool đã mua:** sửa doc `HomeData`/`_rotationPool` cho đúng sự thật: pool lấy 2 tranh mỗi theme từ tập MỞ ĐƯỢC; ở S3-01 tập mở được chỉ gồm Level 1 nên pool thực tế toàn tranh Level 1 — "10 tranh khắp 5 level" là dự định của bản nháp, chưa từng là sự thật (code đúng luật "chỉ tranh đã mở được", chỉ sai lời kê). **KHÔNG CHẶN (d) — doc lệch code:** doc HomeScreen hết nói Swap "đứng trong panel" (nay là chip trên hero, kèm lý do đo ~380dp/~238dp); doc `_plaque` bỏ chi tiết "gold hairline" mà code không vẽ. **KHÔNG CHẶN 3 (tên tranh panel portrait vẫn wrap 2 dòng + ellipsis): KÊ, không tự sửa** — §2.5 chỉ đích danh màn chọn chế độ cho luật tên-luôn-đủ; để xác nhận ở 1b/§0 (riêng panel cạnh thì tên theo luật một-dòng thu-vừa, không ellipsis). **Bằng chứng (Linux, Flutter 3.50.1):** analyze sạch; test theo cụm XANH — home + menu_home +26 (gồm 2 file mới), gallery_wall +46, cụm nhẹ (app_shell/completion/menu/mode_select/privacy/settings/store/text_scale/splash/theme_select/puzzle_select/ui/theme/no_analytics) +396, jigsaw/word/pixel/services/data/engine/goldens +415, vintage_shell trọn file +33, ca VLN-21 (bị ngắt bởi chính lệnh dừng cụm) chạy bù standalone đạt; cụm vintage_play chạy tới +1228 không lỗi thật trước khi bị dừng tay (phần còn lại là hình học màn chơi VLN/portrait/rect/rules — không bề mặt nào của đợt này chạm tới; PR CI chạy đủ suite); một lượt full-suite riêng chạy tới +1715, 0 lỗi, trước khi bị dừng vì CPU chia sẻ làm nó ì (ca ALB-T1-18 bị tưởng treo chạy standalone chỉ 2 giây). Cổng tĩnh đúng danh sách CI **40/40 OK** (32 bước check_e_step + E1–E6 + engine-pure + tests-lock; WORDS-2/UI-5 bằng venv pytest như lệ); tests.lock khóa lại **180 mục** (thêm 2 file test mới), verify OK; golden `home_dark.png` không đổi byte. **Kê khai đổi file:** `lib/` — `home_screen.dart` (bố cục cạnh + `_sidePanel` + luồng cardFailed + báo tranh đứng + sửa doc); `test/` — `home_landscape_geometry_test.dart` (mới), `home_progress_honesty_test.dart` (mới), `gallery_wall_test.dart` (item 19/21), `home_continue_test.dart` (ca Masterpiece), `gallery_wall_real_render_test.dart` (assert hình học ma trận Home + import painter); `harness/` — tests.lock (180 mục), bảng phân loại (sửa SHV-T1-10 + mục đợt sửa mới), progress.md (mục này). Ảnh bằng chứng ở `thư mục bằng chứng ngoài repo/album1-home-fix-r1/evidence/`, log ở cùng thư mục. Chưa gọi soát lại theo lệnh giao. Sau đợt này vẫn: chốt nốt 1b → gộp #211 → chạy cổng ALBUM-1 thật → §5.3 người thật → A23 §5.2 → §0 trên head cuối.
- ALBUM-1 contract vòng sửa 7 theo các quyết chat ngày 29/12/2026 của Paul (comment 8166379728 mục C — Paul ghi vào bước duyệt, CHƯA phải §0): (1) Mục danh sách tranh Home ở §1 viết lại — danh sách tranh Home cố định nay TRONG phạm vi: đã mua đúng 10 tấm theo thứ tự (landscapes_1_19, a1p5, landmarks_1_19, maps_1_21, space_1_12, landscapes_1_21, a1p13, landmarks_1_02, maps_1_16, space_1_23), chưa mua đúng 2 tấm (landmarks_1_02, landscapes_1_02); hai hiệu ứng (mở màn; mảnh cuối bay) trong phạm vi — mảnh cuối ghi rõ trong phạm vi nhưng đợt code đầu chưa làm vì chờ ảnh cáo không cầm mảnh; bay về tường khi lùi ra (X10 (i)) vẫn ngoài. (2) Mục phông logo ở §1 + X6 (§7): phông logo Berkshire Swash nay TRONG phạm vi (X6 đóng theo hướng đưa vào; chép font + OFL vào assets/fonts, family vào pubspec, giấy phép vào font_licenses.dart; không cần điểm §0 riêng nữa sau khi Paul ghi vào bước duyệt); bảng gỗ màn chính vẫn ngoài phạm vi. (3) §0 và §1 (mục tường): hình tường theo bản #212 đã dựng (head b998ab2), trừ việc 7–9 của comment 8166379728 (thanh năm phòng to như bản nháp, bỏ ổ khóa nhỏ trên thanh, quầng bo góc 7); câu trả lời ngày 23/12/2026 về tường nâu đậm cả khi Sáng không áp cho game nữa. (4) Các mục dấu mảnh gỗ và quầng ấm ở §2.4 (quầng — BoxShadow của #212: tertiaryFox 0,35, blur 12, spread 1, bo góc 7; bỏ mô tả gradient bầu dục + khung giấy của bản nháp) và mục cam kết "không đổi" ở §3 (khung/bo góc ô theo #212: bo góc 6, viền 1): đổi sang cái #212 đã dựng; §8 bước 1b bỏ "quầng ấm" khỏi danh sách điểm còn chờ chốt. (5) §2.5: thêm panel màn chính (Home — cả bố cục dọc và bố cục cạnh) vào bề mặt áp dụng luật tên (luôn đủ chữ, không cắt "…", thu cỡ sàn 17; panel Home không vừa thì tranh nhường chiều cao); mutant "tên bị cắt '…'" ở §4 giữ nguyên. (6) X10 (ii) ở §7: đề xuất huy hiệu cổng 19/25 trên ô thanh I–V nay là BỎ (quyết ở việc 8 của comment) — thanh năm phòng không ổ khóa nhỏ ở mọi trạng thái, không đặt dấu hiệu cổng ở chỗ khác; X10 đóng cả hai vế. Khối trạng thái + §8 bước 1/1b cập nhật theo (quyết 29/12 vào danh sách đã ghi nhận ở 1b). Chưa viết test/feat; chưa gọi soát lại.
- ALBUM-1 contract vòng sửa 8 — ĐÍNH CHÍNH theo lời Paul trong chat ngày 29/12/2026 (CHƯA phải §0) hai chỗ vòng sửa 7 ghi chưa khớp comment 8166379728: (1) Hiệu ứng mảnh cuối bay (việc 5) — sửa khối trạng thái, mục danh sách tranh Home ở §1, §7 và §8: hiệu ứng LÀM NGAY trong đợt code này với ảnh `card_fox.png` hiện có, mảnh vẽ sẵn vẫn nằm trên thẻ cáo (không tách mảnh khỏi ảnh cáo); chỉ ảnh cáo không cầm mảnh (tay cáo trống) là để ngoài đợt — cách ghi "trong phạm vi nhưng đợt code đầu chưa làm vì chờ ảnh cáo" của vòng sửa 7 bị thay. (2) Thêm việc 3 vào phạm vi (mục danh sách tranh Home ở §1 + khối trạng thái + §8 bước 1/1b): màn chính xoay ngang thấp để tranh bên TRÁI, cột chữ và cáo bên PHẢI, hình dáng/màu/nút giữ của #212 — đảo chiều bố cục cạnh #212 đã dựng (panel trái/tranh phải). Chưa viết test/feat; chưa gọi soát lại.
- ALBUM-1 đợt bằng chứng bổ sung sau soát đối chiếu OK 8160423314 (29/12/2026): thêm 2 ca test vào `home_landscape_geometry_test.dart` — (a) hình học 740×360 chữ 200% CÓ inset hệ thống giả lập (SafeArea: trái/phải 24, đáy 12) — không tràn, hero/đĩa/biển/Swap trọn trong vùng an toàn, chạm đĩa mở Menu; (b) đường Continue ở bố cục cạnh 740×360 chữ thường — hero là ván dở (Niagara), không Swap, panel ghi số thật "5 of 36 pieces". Cả hai ca ĐỎ trên code bố cục cột cũ (cb171b9) đúng assert đích, XANH trên head hiện tại; KHÔNG đổi code lib/ — chỉ test. tests.lock khóa lại đúng 1 file, verify OK. Full suite chạy trọn trên head cuối của đợt (SHA in trong log, hồ sơ `thư mục bằng chứng ngoài repo/album1-home-evidence-r1/`). Bố cục cạnh ở màn ngang thấp được đưa vào danh sách chờ chốt ở 1b/§0 kèm số đo + ảnh render (xem tổng kết issue #2 của đợt này).
- ALBUM-1 gộp main sau #214 + khóa lại + kiểm sau gộp (29/12/2026, theo xác nhận đích danh cho gộp main `1116dc6` vào `feat/album-1` và chạy build/test trên cây sau gộp): merge commit `f2619ac` — xung đột đúng một file `harness/tests.lock` như dự kiến, `vintage_play_screen.dart` tự gộp sạch. PHÁT HIỆN khi khóa lại: tests.lock ở head local `2ba5d4d` đã LỆCH so với chính cây của nó (khóa ghi 181 mục với hash cũ: 4 golden dark của đợt 9 việc + `gallery_wall_test.dart` + `home_landscape_geometry_test.dart` + `menu_home_test.dart` mang hash trước đợt, và 5 file test mới của đợt — `gallery_theme_bar_test.dart`, `home_featured_test.dart`, `home_flight_test.dart`, `home_intro_test.dart`, `home_title_fit_test.dart` — chưa từng vào khóa). Khóa lại từ cây sau gộp: **187 mục** (181 của nhánh + `vintage_menu_corner_test.dart` mới của #214 + 5 file mới trên), hash tính từ file thật trên đĩa; 4 file vintage của #214 (box_settings, layout, top_bar sửa + menu_corner mới) khớp hash bản khóa #214, riêng `vintage_shell_test.dart` giữ hash của nhánh này (đợt 9 việc đổi nhịp chờ downstream, #214 không đụng file đó); các entry theme_select/puzzle_select của main KHÔNG quay lại khóa vì nhánh đã gỡ hẳn các màn đó. `verify_tests_lock.sh`: OK. Kiểm sau gộp trên head `f2619ac` (log thư mục log ngoài repo): cụm vintage_play + jigsaw_play + word_play **+1477 All tests passed**; cụm home + gallery_wall + menu **+174 All tests passed**; golden UI2 dark **+13 All tests passed**; `flutter analyze` sạch. Theo chỉ đạo mới (29/12/2026): đợt này soát qua issue #2 — tổng kết trên issue #2 nhờ phía soát trên GitHub.
- ALBUM-1 vòng sửa theo verdict 8175943450 (29/12/2026; soát trên head `9c6b6b1`, kết luận CHỈNH 9 mục F1–F9 + vệ sinh chữ + nit; phân loại ca ở mục "Fix round — verdict 8175943450" trong `harness/ALBUM-1-test-case-classification.md`): (0) VỆ SINH CHỮ: quét toàn bộ dòng thêm mới của PR (89 file) — tên model 15 dòng (12 dòng verdict nêu + `tool/check_e_step.sh` + `gallery_wall_test.dart` + 1 dòng nữa trong chính progress.md), tên công cụ thiết kế 42 dòng, tên người 76 dòng ở 23 file (khớp đúng số của báo cáo soát), đường dẫn thư mục cá nhân trong các dòng thêm mới — tất cả đã bỏ/sửa trung tính, quét lại đọc 0. (1) F1 SỬA HAI LỚP: bỏ ClipRRect ở khung hero, clip chuyển vào trong bàn (chỉ bọc tranh + nét + lớp mở màn); ca pixel của chính vòng này sau đó bắt thêm lớp che thứ hai mà báo cáo soát chưa nêu — overlay bay đặt trong Stack của bàn nên panel (vẽ sau hero) che mảnh ở đoạn qua panel, kể cả đĩa cáo — overlay dời lên Stack gốc của màn, tọa độ gốc, record bay thêm `cellInBoard` cho việc cắt mặt tranh. Ca pixel `home_flight_test.dart` cả light + dark: tâm mảnh giữa đường bay trên panel đọc đúng màu gỗ (light r=90 so với panel ~250; dark |r−62|<12 so với panel ≤36) — đỏ trước, xanh sau, cả hai theme. (2) F2 SỬA: đo mảnh vẽ sẵn trên thẻ cáo (grounding + mẫu pixel trên `card_fox.png`): đứng ở phân số .64/.53–.92/.78 của đĩa; `flight.from` nay là rect con đó; ca đầu của home_flight_test viết lại ghim rect này (khai báo đổi luật trong classification). (3) F3 SỬA: cả hai mặt mảnh bay mang silhouette của chính ô thiếu (`heroPiecePath`/`heroPieceShape`): mặt gỗ vẽ bằng `_FlightPiecePainter`, mặt tranh cắt bằng `_PieceSilhouetteClipper` + nét viền; ca silhouette mới: path vươn qua cạnh phải đúng độ sâu tai, lõm vào ở giữa cạnh trên, bounds rộng hơn rect — cho cả hai mặt. (4) F4 BÁC, không sửa code: luật đã chốt của việc 4 (việc 4 của comment 8166379728 — quyết của chủ dự án trong chat điều phối ngày 29/12/2026, chưa phải §0) ghi rõ việc dừng ngay (ĐÍNH CHÍNH theo verdict 8222260268, nit 14: nhãn "chạm dừng bị nuốt" là cách gọi tắt của hàng Item 4 trong classification, KHÔNG phải chữ của comment 8166379728 — việc 4 của comment đó ghi "thì dừng ngay, mọi ô về mặt tranh, rồi làm việc 5"; cách đọc đã chốt ở phân xử 8182449134) (hàng Item 4 trong classification), code khớp luật, `home_intro_test.dart` đã có ca ghim; sửa sẽ phá contract. (5) F5 SỬA: tách ô thành hai lớp theo `_introCellProgress` (tách từ `_introCell`, một nguồn chân lý): ô chưa bắt đầu lượt (kể cả ô thiếu) nằm DƯỚI lớp tối, ô đang lật nằm TRÊN; ca pixel cả light + dark: ở 0,3s tâm ô (0,0) đọc r<40 (màu trộn) thay vì gỗ trần (light 90, dark 62). (6) F6 SỬA: góc lật idle chạy ra rồi quay lại (π·p tới góc tư ở p=0,5 rồi −π·(1−p)); dải gỗ [0.321, 0.681] giữ nguyên; ca cosin mới bám một ô idle theo key mặt: cosin không dưới −0.05 trong dải gỗ và >0,3 ở cuối lượt (luật cũ đọc −0,89 ở 85%). (7) F7 SỬA: cửa sổ crop CĂN GIỮA theo chiều dọc trong hộp — căn cứ: bảng việc 1 (comment 8166379728 — quyết chat của chủ dự án, chưa phải §0) chỉ chốt Alignment x, quy ước của script crop chuẩn chạy hy=.5 cho mọi tranh; ca hình học mới (space_1_12 trong khung 400×200: top 204,9, tâm cửa sổ trùng tâm hộp; luật ghim trên đọc 99,2), ca portrait cũ giữ nguyên số (cửa sổ đầy chiều cao thì căn giữa = ghim trên). (8) F8 SỬA: provider thêm `rotationAdvance` — shell giữ cờ advance của lần mở app, tiêu ngay khi một tranh rotation đứng (bọc `onRotationPaintingShown`); load không phải lần mở mới thì đứng LẠI tranh đã nhớ. Ca provider mới trong gallery_wall_test + file mới `home_return_test.dart` lái shell thật (Home → tường → back hệ thống) đọc cùng một tên tranh trước và sau chuyến đi. (9) F9 SỬA: bề ngang tên nay là TỈ LỆ của ô — khi vừa, mỗi ô Expanded theo tỉ lệ và thanh giãn hết bề ngang (đúng bản nháp); bề ngang tự nhiên + thu nhỏ cả thanh giữ cho mặt hẹp hơn tổng tên; ca end-to-end mới ở 390×844 và 800×1280. (10) NIT: bổ sung đủ bốn ca thiếu (advance theo lần mở app; chọn play.webp ở seam Home — `home_hero_test.dart` ghim HeroPaintingImage mang playPath, không phải thumb; tranh đứng sau khi về Home; pixel mở màn + bay). Chi tiết màu gỗ/nhấp nháy/tia sáng ở home_screen.dart:1487–1514 đối chiếu từng số với bản nháp: khớp toàn bộ (tối #0A0603 0,9 giữ 0–0,65s; nhấp nháy kết thúc 1,8s; chùm ±68°→±25° trong 1,15s; đung đưa −25→−19,5 trong 9s và 25→20 trong 11,5s; gỗ = palette.wood) — không sửa, căn cứ kê trong classification. Golden: 4 golden dark sinh lại trên VM (hai lượt chụp trùng hash) — home_dark (28px, hệ quả clip của F1), gallery_wall_owned/unowned/masterpiece_dark (4950px mỗi file, hệ quả thanh giãn của F9); word_play_dark đỏ một lần trong cụm chạy nặng (ảnh 1-pixel chưa kịp decode lúc chụp) và xanh khi chạy riêng/cả file — flake tại máy, golden không đụng. tests.lock khóa lại theo các file test + golden đã đổi.

- ALBUM-1 vòng sửa theo verdict 8182449134 (29/12/2026; soát trên head `465bcd4`, kết luận CHỈNH: F4 phân xử + F3/F5 sửa một phần + nit; phân loại ca ở mục "Fix round — verdict 8182449134" trong `harness/ALBUM-1-test-case-classification.md`): **F4 SỬA THEO PHÂN XỬ** — vòng trước phòng BÁC F4 theo luật "chạm dừng thì bị nuốt"; verdict phân xử mục 4 của 8166379728 ngược lại: chạm lúc mở dừng hiệu ứng ngay RỒI làm việc 5 (mảnh bay). `_actOrStop` nay dừng hiệu ứng (nếu đang chạy) rồi hành động luôn; ca test ghim hành vi nuốt chạm được viết lại minh bạch (đổi test khóa có kiểm soát, đã kê khai trong classification). **F3 hoàn tất:** (a) mặt bay bỏ `clipBehavior: Clip.hardEdge` ở chồng hình bên trong — ClipPath silhouette là clip duy nhất, tai mảnh giữ nguyên tranh; (b) nhịp lỗ: game mở TRƯỚC, mảnh đáp đứng yên trong lỗ thêm 300ms (flightCoverSettle, bằng thời lượng chuyển cảnh của MaterialPageRoute) rồi mới dọn — lỗ không hở lại trước khi màn chơi phủ Home. Ca 3×3 MỚI kiểm được tai PHẢI (lưới 6 cạnh phải của ô thiếu là blank nên ca cũ không kiểm được); ca Continue thêm khẳng định lỗ được che tại thời điểm game mở. Hệ quả khai báo: walk item-21 trong gallery_wall_test chờ thêm nhịp dọn mảnh trước lần Swap kế (chip Swap vốn chờ chuyến bay). **F5 hoàn tất:** thứ tự lớp intro theo đúng bản nháp (ô z2 < ánh sáng z4 < lớp tối z5, đọc từ prototype css): MỘT danh sách ô có key `intro-cells` ở dưới cùng, tia sáng + vùng sáng nằm TRÊN các ô, lớp tối nhấp nháy trên cùng khi hiệu ứng chạy; bỏ cách chia hai lớp của vòng trước. Ca pixel MỚI đọc ô gỗ giữa nhịp nhấp nháy (1.45s, bậc 0.42): đỏ trong (45, 85) so với gỗ trần ~109 và bậc chưa bước ~19. **Nit:** ô gỗ (ô hiệu ứng + ô nghỉ) vẽ silhouette mảnh (fill gỗ + viền pieceOutline) thay hình chữ nhật trơn — đường mảnh là đường viền của bàn; tia trái hết nhảy 2,75° (pha sway đổi sang cos: bắt đầu đúng ±25° nơi sweep kết thúc, ca test đọc cả hai góc ở khung cuối); Menu và Archive bị chặn trong lúc mảnh bay (như Swap); 3 chú thích cũ sai viết lại theo code hiện tại. **Nit dòng 365 (ngoặc quanh tên họa sĩ): KHÔNG TÌM THẤY** — dòng 365 ở head `465bcd4` là `_creatorLine` in "creator, year" không ngoặc; grep toàn bề mặt Home/tường/mode-select không chỗ nào in ngoặc quanh tên họa sĩ; đã báo minh bạch trong tổng kết, chờ soát chỉ đích danh nếu ở file khác. Tiêu đề + mô tả PR #212: xóa tên model/công cụ thiết kế qua GitHub API (không vào lịch sử khi squash). **Rà soát trước khi nhờ soát lại (chỉ đạo bổ sung 29/12/2026):** (1) FULL suite trọn vẹn tại máy — 132 file test chạy theo cụm nhỏ (harness chết hạ tầng ở cụm vintage lớn, chạy lại theo file/cụm nhỏ tới đủ): tổng 2.264 ca, TẤT CẢ ĐẠT, 0 đỏ (số 2.335 ghi ở bản đầu của mục này là ĐẾM SAI — đã đo lại trên cây sạch nguyên trạng tại head `26b242f` trong vòng sửa 8187709150: 4 cụm 190 + 1.352 + 261 + 461 = 2.264, khớp số của tổng kết 8186158871; đính chính theo verdict 8187709150); (2) tự rà soát toàn bộ diff đối chiếu từng mục verdict + kiểm chứng phụ kiểu mutant: chạy bộ ca mới trên code CŨ (stash riêng file lib) — đúng 7 ca mới/sửa đỏ trên code cũ (F4, F3-3×3, lỗ-che của ca Continue, Menu/Archive, pixel nhấp nháy F5, liên tục tia, silhouette gỗ), 17 ca còn lại của hai file xanh — các ca mới bắt được đúng hành vi hỏng, không ca nào xanh giả; (3) golden: KHÔNG golden nào đổi (mọi ca golden đạt nguyên trạng, git status sạch ở thư mục golden) nên không sinh lại; tests.lock khóa lại theo byte blob git và verify trên cây sạch. Analyze sạch.

- ALBUM-1 contract — cập nhật nhánh theo main (30/12/2026): đổi mốc main nền sang `82c5530` (sau khi PR #216 gộp) cho nhánh `contract/album-1`. Kiểm tra trước khi gộp: `harness/progress.md` trên main khớp byte với base `1fdbc2e` (main không đụng file này ở #214/#215/#216) nên không xung đột — phần ALBUM-1 ở cuối file giữ nguyên; phía main không có `harness/contracts/ALBUM-1.md`. Trong contract chỉ cập nhật mốc main nền `1fdbc2e` → `82c5530` (dòng Main nền, §1, §2.5, ALB-T1-14, khối trạng thái và §8 bước 1), sau khi kiểm diff: các tệp contract dẫn (`lib/app.dart`, `lib/features/theme_select/`, `lib/features/puzzle_select/`, `lib/features/mode_select/`) không đổi giữa hai mốc — không sửa điều khoản nào. Head này đã được soát lần đầu: verdict CHỈNH 8209227472 (sửa ở vòng sửa 10). **Đính chính (vòng sửa 10):** bản ghi này ban đầu viết "gộp main vào nhánh" — vòng sửa 9 làm qua connector, không tạo merge commit; việc gộp main thật bằng merge commit làm ở vòng sửa 10 (kiểm tra trước khi gộp thật: progress.md trên main khớp byte với base `1fdbc2e` nên không xung đột). **Cách xử lý xung đột progress.md với #212 đã thống nhất: #211 gộp trước, #212 cập nhật sau và giữ cả hai phần khi giải quyết xung đột ở đoạn cuối file (hunk của #211 và của #212 cùng bắt đầu ở dòng 2641).** Test/feat của bước này đã có ở PR #212 (head `9780eb2`, verdict OK 8207694370).
- ALBUM-1 contract vòng sửa 10 theo verdict soát CHỈNH 8209227472 (30/12/2026): gộp main `82c5530` vào nhánh bằng merge commit thật (vòng sửa 9 làm qua connector, không có merge commit — đính chính ở mục cập nhật nhánh ngay trên); sửa ba điểm chặn còn mở từ verdict vòng 6 (8116767677): §4 bỏ câu "M1 chốt tường là màn gốc" (thay bằng căn cứ bề mặt đã gỡ + M1 chốt Home là màn gốc); bổ sung đường về "Back to Home" cho ván mở từ Home vào §1 và ALB-T1-18; định nghĩa "tranh đang dở" là save mà `computeContinueCard` chọn trong tập mở được (T10 không tính) + hai fixture ở ALB-T1-18. Bỏ tên model AI khỏi contract, các dòng ALBUM-1 của progress.md này và mô tả PR; thông điệp commit `5993cbc` còn một lần — không viết lại lịch sử (9 commit phía trên), phải bảo đảm thông điệp squash khi gộp không chứa tên đó. Sửa trạng thái ở đầu contract: test/feat đã có ở PR #212 (head `9780eb2`, verdict OK 8207694370). Bổ sung trần chữ tường 1,35 cho mọi cỡ máy (quyết chat 28/12/2026, comment 8139002895) vào §4, ALB-T1-19 và danh sách đã ghi nhận ở §8 bước 1b. Bổ sung quyết đĩa menu Home ở góc trên phải của hero (comment 8151038624) — đổi MENU-1 §2.2 cho riêng Home — vào §1 và ALB-T1-18; contract nay có nhắc MENU-1. Đính chính §2.5: code trên main không bỏ phần trong ngoặc của tên tác giả (hiện nguyên văn) — câu "như hiện tại" đã sửa. Ghi rõ §5.2/§5.3 là cổng của PR feat và chưa làm (§5). Chưa phải §0; chờ soát lại head mới.
- ALBUM-1 contract vòng sửa 11 theo verdict soát CHỈNH 8210573620 (30/12/2026): phân biệt hai khái niệm "đang dở" (trạng thái của từng tranh — có save ván chưa xong còn hiệu lực của chính tranh đó, kể cả tranh khóa và Masterpiece; nghĩa dùng ở §2, ma trận §3 và dấu mảnh gỗ từng ô của #212) và "tranh được Continue chọn" (đúng một bức do `computeContinueCard` chọn trong tập mở được; chỉ dùng cho thẻ Continue ở Home và luật chủ đề đầu tiên khi vào tường) — sửa nhất quán khắp contract (§0, §1, X9, ALB-T1-18). Thống nhất đường về theo code #212 head `9780eb2`: đích theo tên nút — "Back to Home" về Home và "Back to themes" về tường của chủ đề của tranh cho mọi ván (kể cả hai ca chéo: ván mở từ tường bấm "Back to Home"; ván mở từ Continue bấm "Back to themes" — cả hai đã có test ở #212), đường về không gọi tên mới theo bề mặt đã vào — ghi vào §1 và ALB-T1-18. Bổ sung ca Continue của tranh Masterpiece đang dở vào ALB-T1-18 (thumb + tên thật + pill "Masterpiece", không dim — assert cũ của SHV-T1-10). Kê khai erratum MENU-1 §2.2 (phần Home) vào §3: ca MENU-T1-01/05 đổi luật vị trí, tệp `menu_home_test.dart` thêm vào danh sách sửa-khoá (phía #212 đã phân loại hai ca này là RULE-CHANGED và khóa lại tệp trong tests.lock của #212). **Thứ tự gộp và cách xử lý `harness/progress.md` với PR #212 — THỐNG NHẤT, nhắc lại từ vòng sửa 10 và nay ghi thêm vào mô tả PR #211 cho dễ thấy: #211 gộp trước; #212 cập nhật nhánh sau và giữ cả hai phần khi giải quyết xung đột ở đoạn cuối file (hunk của #211 và của #212 cùng bắt đầu ở dòng 2641).** CI của head trước `8aa0144`: 4/5 — job Release AAB trial build đỏ vì Gradle nhận HTTP 429 khi tải từ Maven Central (theo verdict 8210573620; đúng ngoại lệ duy nhất cho phép chạy lại job theo lệ phòng); head vòng sửa 11 có CI mới tự chạy khi đẩy — nếu job AAB lại đỏ vì 429 thì chạy lại job đó. Chưa phải §0; chờ soát lại head mới.
- ALBUM-1 contract vòng sửa 12 theo verdict soát CHỈNH 8211808501 (30/12/2026; lượt soát toàn diện theo quy trình mới — 5 điểm chặn + nhóm nit): (1) Định nghĩa "đang dở" thêm vế chưa giải + phân xử đã-giải-thắng theo code #212 (dấu mảnh gỗ chỉ vẽ khi chưa giải), sửa đồng bộ thứ tự ưu tiên của ma trận §3, hàng T6 thêm dấu mảnh gỗ khi đang dở, ALB-T1-01/06 thêm "mở được" và vế T9. (2) Ca Continue của Masterpiece ở ALB-T1-18 thêm điều kiện đo pixel (Reduce Motion hoặc Home đã quay lại; tránh nét cắt giữa các ô và ô thiếu) theo code #212; khẳng định ở khối trạng thái sửa đúng phạm vi: pill "Masterpiece" trên thẻ Continue ở Home CHƯA có trong bản #212 — kê khai việc feat còn thiếu ở §8 bước 1b. (3) "Back to Home": thêm mutant chiều ván mở từ tường; §1 và ALB-T1-18 nhắc cờ `PAPERFOX_VINTAGE_PLAY` mặc định tắt. (4) Kê khai test menu sửa đúng: MENU-T1-04 là ca ĐỔI nội dung (vế "ngăn còn mở" mất cùng ngăn — theo chú thích đầu tệp `menu_home_test.dart` của #212); bổ sung `menu_shell_test.dart` (MENU-T1-52) và `shelf_vis_navigation_test.dart` (nơi SHV-T1-08 đứng) vào kê khai. (5) Bổ sung ca riêng ALB-T1-20…25 cho các luật thêm ở vòng 7–8 (danh sách tranh Home + luân phiên, hiệu ứng mở màn, mảnh cuối bay, bố cục cạnh ngang thấp, phông logo, tên ở panel Home) + mutant tương ứng; §5.2 và §8 bước 3 nhắc Home. Nhóm nit xử lý trọn: nguồn "No. N" thống nhất là quyết chat 27/12/2026 (comment 8114060274); hai mục trong phạm vi (danh sách Home, phông logo) chuyển khỏi mục "Ngoài phạm vi" thành mục 5/6 của §1; tiêu đề §3 và X1 ghi rõ §3 gồm cả erratum MENU-1 cho Home; sửa các chỗ trái T8/T9 (§0, §2.4, ALB-T1-06); tiền lệ E5/E7 gắn nhãn "của UI-5"; nhãn quyết chat/"chưa phải §0" bổ sung tại chỗ ở các dòng verdict nêu; mutant bổ sung (mất viền vàng, pill trở lại trên ô, lớp 40% của tranh mở không tan khi sáng, thẻ Continue của Masterpiece mất pill, đĩa menu Home sai góc); ALB-T1-05 thêm cỡ "?" 0,52 của SHV-T1-04; mốc sanity §4 loại viền vàng khỏi phép so; hàng SHV-T1-09 sửa dẫn ALB-T1 cho Home; §1 ghi rõ chủ đề xem gần nhất giữ qua lần tắt app (khóa settings `gallery_last_theme` của #212); §6 thêm N2; trích SHELF-VIS-1 ở E1 và ALB-T1-18 có dấu "…"; §2.3/§2.4 dẫn comment 8086189333 điểm 12–14; hai mục progress của vòng 7/8 chuyển dẫn số dòng thành dẫn theo tên mục. Đã kiểm thật thông điệp commit của toàn nhánh: chỉ hai thông điệp commit của nhánh còn chứa các tên bị cấm ghi trong tài liệu của dự án (ở `5993cbc` và `4aabc50`; nội dung cụ thể không chép lại ở đây) — khi gộp kiểu squash, thông điệp squash phải không chứa các tên đó. Chưa viết test/feat (PR này vẫn chỉ là contract).
- ALBUM-1 contract vòng sửa 13 theo verdict soát CHỈNH 8213106490 (30/12/2026; 8 điểm chặn + nhóm nit): (1) Đường "Back to themes" sửa theo sự thật code kiểm thật: nút nằm trên màn hoàn thành dùng chung (`completion_screen.dart` trên main, không điều kiện cờ nào) nên chạy ở cả hai trạng thái cờ `PAPERFOX_VINTAGE_PLAY`; chỉ "Back to Home" của menu vintage mới sau cờ — sửa §1, ALB-T1-18 (thêm ca cờ tắt) và mutant tương ứng. (2) Nguồn quyết "No. N" dẫn đúng: quyết chat 25/12/2026 của Paul, mục D1, ghi nhận ở comment 8058699930; comment 8114060274 dẫn ở các vòng trước là bài mở PR của phòng, không chứa quyết — sửa §0, §2.5, §8-1b. (3) Kê khai test menu sửa đúng: MENU-T1-03 cũng đổi nội dung (vế "kể cả khi đang mở ngăn" mất cùng ngăn); vế "ngăn giữ nguyên" của MENU-T1-52 dịch sang tường ở #212; kê khai sửa-khoá §3 kê đủ theo diff thật của #212 so với main (26 tệp test sửa, 9 tệp xóa, 15 tệp mới, 13 golden xóa, 4 golden mới). (4) Bổ sung ca + mutant cho tranh đã giải còn save (ALB-T1-01/06) và cho dấu mảnh gỗ của T6. (5) Huy hiệu cổng chỉ còn một cách ghi — ĐÃ CHỐT BỎ ở X10 (quyết chat của Paul ngày 29/12/2026, comment 8166379728 — chưa phải §0) — ở khối trạng thái, §1 (mục (iii) và đoạn dịch phạm vi) và §8-1b. (6) §1 mục 5 thành mục riêng cho Home, thêm hai guardrail hero của comment 8150195881 (ô thiếu là họa tiết cố định theo lưới, painter không đọc save, panel ghi tiến độ thật; có ván dở thì hero là ván dở và không có Swap) và ca ALB-T1-26 (bố cục/chữ lớn/semantics của Home). (7) Bỏ các tên bị cấm ghi khỏi mục vòng sửa 12 của progress.md (câu kiểm thông điệp commit chỉ còn ghi hai commit `5993cbc` và `4aabc50`, không chép nội dung; thông điệp squash khi gộp phải sạch các tên đó như đã kê). (8) Pill trên thẻ Continue ở Home chuyển từ "việc feat còn thiếu" sang điểm chờ chốt ở §8 bước 1b (assert pill của SHV-T1-10 thuộc về Desk đã gỡ; ALB-T1-18 chỉ ghim thumb + tên thật + không dim, vế pill đo theo kết quả chốt). Nhóm nit đã xử lý trọn: thứ tự ưu tiên §2.1 viết lại bốn bậc khớp §3; "chưa chơi" thay "chưa giải" ở hàng T1/T4; hàng T7 ghi tường minh không dấu mảnh gỗ; E6/E8 bổ sung dấu của T6; §2.1/§2.4 giới hạn rõ dòng khóa-đã-giải-chỉ-dấu-cáo là tranh thường (T5) và dẫn T9; ALB-T1-05 tách hai fixture riêng cho T6 và T7; dẫn dấu mảnh gỗ sửa từ 8066432367 (chỉ ghi câu tranh tự sáng) sang ALBUM-UI mục 23; bổ sung nhãn chat/chưa-phải-§0 ở §2.3, E5 và N2; khẳng định Duet ở §0/§1 gắn nhãn lời chat (8101697022 không nhắc Duet); trích SHELF-VIS-1 sửa đúng chữ ở §2.3, E2, E4; `gallery_last_theme` sửa thành đọc khi vào tường (hàm `_openWall` của #212) + ca đo giữ qua lần tắt app; Continue chọn tranh đã giải còn save ghi vào §1 + fixture (iii) ở ALB-T1-18; mô tả bố cục cạnh Home sửa theo bản #212 ở `9780eb2` (đã đảo: tranh trái, chữ và cáo phải — bản `b998ab2` mới là panel trái); "không Masterpiece lên Home" ghi rõ là trong luân phiên; dòng ở Home sửa thành "Collection Archive · N of 125 Prints Restored" ở mọi chỗ (header tường giữ dạng hai dòng); ALB-T1-21 thêm đèn đung đưa và lượt lật nghỉ; ALB-T1-23 thêm bề mặt 856×384; ALB-T1-25 thêm "No. N" ở panel Home; danh sách mutant thêm mutant cho ca chéo 2; ALB-T1-14 ghi số đo vùng chạm thật của #212 (Space 53,8/48,8/34,2dp) cạnh đề xuất sàn 48dp. Chưa viết test/feat (PR này vẫn chỉ là contract). Chờ soát lại.
- ALBUM-1 contract vòng sửa 14 theo verdict soát CHỈNH 8214374288 (30/12/2026; 4 điểm chặn + nhóm nit): (1) **MENU-T1-52 bỏ hẳn vế `paywall_view`** (điểm chặn 1): đếm thật 0 assert `paywall_view` trong `test/app_shell/menu_shell_test.dart` ở cả main `82c5530` và #212 head `cd933f0`; NO-ANALYTICS-1 §4 mục 3 trên main đã kê bỏ assert này cho đúng ca MENU-T1-52 — §3 nay ghi ca ghim bằng hành vi (MenuStoreScreen đúng một, mua xong "Owned", quay về tường tranh hết khóa đọc bằng semantics). (2) **ALB-T1-14 thay bảng vùng chạm** (điểm chặn 2): bỏ số cũ 34,2dp ở "343×324" (vùng lưới thật ở 375×667 là 343×420; ca ALB-T1-14 của #212 cũng ghi số đó là số cũ) và bỏ câu “phòng chật nhất là Space” (ở 360×740 phòng chật nhất là Landscapes 41,05, Space 48,75) **(ĐÍNH CHÍNH tại chỗ ở vòng sửa 16 theo verdict 8218605240 (nội dung đính chính theo verdict 8216880785; nhãn nguồn sửa ở vòng sửa 18 theo verdict 8225282693): khẳng định “chật nhất” này là theo bảng đợt 4 trước việc 7; theo số tính lại của phía soát — chưa đo trên app — ở 360×740 Landscapes không còn chật nhất)**; ghi bảng đo lại đợt 4 của #212 theo bề mặt (360×740: Landscapes 41,05 / Landmarks 46,05 / Animals 46,13 dưới 48, Maps 49,50 / Space 48,75 đạt; 375×667: Space 41,34 / Landmarks 42,59 / Landscapes 43,19 dưới 48; 856×384 cả 5 chủ đề 29,88–44,90; 740×360 cả 5 chủ đề 24,96–37,50) — sàn 48dp không đạt ở nhiều bề mặt §4, ca của #212 ghim tối ưu bố cục trong lúc chờ chốt ở 1b. (3) **ALB-T1-26 bỏ claim trần 1,35 cho Home** (điểm chặn 3): quyết 8139002895 chỉ cho chữ tường; kiểm code #212 — trần 1,35 chỉ ở `gallery_wall_screen.dart` (`wallTextScaleCap`), `home_screen.dart`/`app.dart`/`main.dart` không kẹp chữ **(ĐÍNH CHÍNH tại chỗ ở vòng sửa 17 theo verdict 8220664426: câu “chỉ ở” này sai — trần 1,35 có ở ba tệp: `gallery_wall_screen.dart` (`wallTextScaleCap`) và hai tệp của màn chơi vintage `vintage_play_screen.dart` + `vintage_story_panel.dart` (`chromeTextScaleCap` — trần cho chữ chrome của màn chơi vintage, không phải chữ Home); contract đã sửa danh sách tệp ở ALB-T1-26 tại vòng sửa 16)**; Home phải tự vừa ở 200% như MENU-T1-06 (masthead vừa 320dp ở chữ 200%). (4) **Thêm ca ALB-T1-27 cho hai guardrail hero** (điểm chặn 4): dẫn các ca "guardrail 1/2" + chú thích đầu tệp của `test/features/home/home_hero_test.dart` ở #212; §1 sửa chữ guardrail theo "tranh được Continue chọn" (chỉ có T10 thì Swap vẫn hiện — nit 5). Nhóm nit xử lý trọn: ca cờ tắt của ALB-T1-18 ghi rõ mở ván từ Home (nit 1); ALB-T1-06 thêm fixture T8 (nit 2); fixture ALB-T1-05 nhất quán entitlement — fixture T6 đã mua gói không kèm T5/T10, ca Masterpiece-chưa-chơi-duy-nhất bỏ T8/T9 (nit 3); nguồn vế theo-chủ-đề của "No. N" sửa đúng là quyết chat 27/12/2026 ghi nhận ở 8123306102 + nhãn "chưa phải §0" ở §0/§2.5/§8-1b (nit 4, đồng thời đóng nốt điểm 2 còn mở của verdict trước); §3 sửa câu "ngoài họ SHV-T1-*" (hai tệp `shelf_vis_*` nằm trong diff — nit 6) và số tệp mới là 3 `gallery_wall_*` + `gallery_theme_bar_test.dart` (nit 7); `gallery_last_theme` ghi cả lúc phòng vừa hiện (nit 8); ALB-T1-21 thêm nhịp nghỉ ngẫu nhiên 7,6–10,8s sau lượt đầu + mutant đung đưa/lật nghỉ (nit 9); ALB-T1-26 sửa semantics — nhãn Archive ở #212 dùng dấu phẩy, hero không nhãn tiến độ, thẻ cáo luôn hiện (nit 10); dẫn head #212 ở các chỗ nói code hiện tại cập nhật `9780eb2` → `cd933f0`, diff §3 đo lại ở `cd933f0` cùng số (nit 11); §5.1 và §8 bước 2–3 sửa theo sự thật test+feat gộp ở #212 (nit 13); §2.4 sửa dẫn "giải xong tên trở lại" thành SHELF-VIS-1 §0.2 mục 7 + bổ sung điểm 14 của comment 8086189333 (nit 14); màn "Mảnh cuối" sửa thành ALBUM-UI mục 2 (nit 15); §7 thêm điểm chờ chốt N4 cho pill thẻ Continue ở Home và §6 kê thêm N4 (nit 16); §4 thêm vế Home cho cửa sổ nhỏ hơn bề mặt §4 (nit 17); bỏ giờ đồng hồ dạng số:số còn sót ở §2.4 (nit 18); gắn nhãn "chưa phải §0" ở §1 mục (iv), §1 đoạn dịch phạm vi, §6 và mục (5) của dòng vòng sửa 13 ngay trên (nit 19). **Nit 12 của verdict đính chính một nửa theo bằng chứng code:** ca mang ID ALB-T1-20…26 CÓ ở #212 (đếm tên ca tại head `cd933f0`: ALB-T1-20…26 đều có ca; cả dải có mặt là ALB-T1-01…12 và 14…26) — khe thật là chưa có ca mang ID ALB-T1-13 và chưa có ca cờ tắt cho ALB-T1-18 **(ĐÍNH CHÍNH ở vòng sửa 15 theo verdict 8216880785: câu đếm ở `cd933f0` trong mục này là SAI do quét nhầm cây — quét lại cho thấy ở `cd933f0` các ID 20–28 đếm 0; xem mục vòng sửa 15 ngay dưới.)** (hai ca `vintagePlay: false` là WF-01/WF-03, không chơi hết ván cổ điển tới "Back to themes"); khối trạng thái và §8 bước 2 đã ghi theo bằng chứng này. **Bổ sung soát độc lập (gộp vào vòng này theo lệnh điều phối, không mở vòng riêng — đối chiếu từng mục với head `ec26506`):** ĐÃ XỬ LÝ ở head `ec26506` (vòng sửa 13): ALB-T1-23 đã có bề mặt ngang A23 856×384 · §2.1 đã viết lại bốn bậc khớp §3 · §1 đã ghi `computeContinueCard` KHÔNG loại tranh đã giải (khớp định nghĩa (1) và code #212) · nhãn hàng T1/T4 của §3 đã là "chưa chơi" · ngoại lệ viền vàng T9 đã có ở §2.1 · hai chỗ "ĐỀ XUẤT ở X10" của điểm 5 verdict 8213106490 (khối M1 và §1 mục 1 đoạn (iii)) đã là "ĐÃ CHỐT BỎ ở X10". SỬA Ở VÒNG NÀY: ca mới **ALB-T1-28** cho việc 7/8/9 của 8166379728 (thanh dọc tổng 87 / ngang 62 theo chú thích `_themeBar` ở #212, vắng khóa nhỏ + huy hiệu 19/25 trên thanh ở mọi trạng thái, bo góc quầng 7 đo trên decoration) · ALB-T1-25 thêm assert Home một màn hình không cuộn, assert chuỗi "No. N" đúng dạng "No. " + số, sàn 17 đo ở cả hai bố cục · §1 mục 5 thêm luật `play.webp` cho Home (trước vòng này chuỗi `play.webp` chỉ có đúng một chỗ — trong ca ALB-T1-20) và chốt câu "không Masterpiece nào vào danh sách luân phiên của Home" · §2.4 chốt chữ bo góc: `borderRadius` 7 thuộc lớp `BoxDecoration` mang bóng `BoxShadow` (kiểm code: `gallery_wall_screen.dart` ở `cd933f0`, `BorderRadius.circular(7)` trên cùng decoration chứa bóng), khác bo góc 6 của khung ô tranh ở §3 · ALB-T1-10 làm rõ vế cổng 19/25 chỉ kiểm hàm/nguồn dữ liệu (huy hiệu đã bỏ, folio/ThemeSelect đã gỡ — không còn phần tử UI của cổng trên tường) · X4 đồng bộ phạm vi: luật tên áp cả panel Home · §2.1 (mục Masterpiece chưa giải) và E8 thêm vế T7 không dấu mảnh gỗ kể cả khi đang dở mất quyền (E6 không chứa T7 — phạm vi của E6 là dòng T6 của kệ và huy hiệu T2 — nên vế này bổ sung ở §2.1 và E8, nơi T7 thật sự xuất hiện) · §6 thêm các điểm chờ chốt không mang mã X/N vào điều kiện dừng · §8 bước 1b bỏ câu lặp về cách diễn đạt chính xác của ngưỡng X7 (giữ mục **X7:** riêng) · các mốc `b998ab2` ở chỗ nói hình hiện tại (khối trạng thái, §1 mục 1, §2.4 dấu mảnh gỗ và quầng) cập nhật `cd933f0` kèm ghi “dựng lần đầu ở `b998ab2`” **(ĐÍNH CHÍNH ở vòng sửa 16 theo verdict 8218605240: mốc dựng lần đầu `b998ab2` là sai — commit đó chỉ đổi progress/tests.lock/test hình học Home; tường dựng lần đầu ở `18ad233e`, đã sửa ở các chỗ đó)**, mốc cũ giữ nguyên ở các câu lịch sử (bố cục cạnh đầu tiên, cách ghi các vòng trước). Điểm 1/2/3 của soát độc lập không kiểm được từ tài liệu — không kết luận đúng/sai, không sửa theo. Điểm pill thẻ Continue (điểm 8) giữ nguyên là việc chờ Paul ở 1b (N4). Chưa viết test/feat (PR này vẫn chỉ là contract). Chờ soát lại.
- ALBUM-1 contract vòng sửa 15 theo verdict soát CHỈNH 8216880785 (30/12/2026; 5 điểm chặn + 11 nit): (1) **Danh sách ca còn thiếu sửa theo quét tên ca thật** (điểm chặn 1): quét tệp test của #212 ở head `cd933f0` — không tên ca nào mang ID ALB-T1-20…28 (đếm 0), ID 13 chỉ có trong tên ca ghép ALB-T1-06/13 ở `gallery_wall_test.dart`; câu của vòng sửa 14 "ALB-T1-20…26 CÓ ở `cd933f0`" là SAI do quét nhầm cây — đã đính chính ở khối trạng thái, §5.1, §8 bước 1–2 và mục này. Ở head local mới `f4402bb` của #212 (chưa đẩy), vòng #212 đã gắn khai báo ALB-T1-20…26 cho các ca — khe còn thiếu ở cả hai head: ca ALB-T1-13 độc lập, ca ALB-T1-27, ca ALB-T1-28 và ca cờ tắt của ALB-T1-18. Mọi chỗ kê trạng thái đều ghi rõ số đếm ở head nào, không lẫn cũ/mới. (2) **Bảng vùng chạm ALB-T1-14** (điểm chặn 2): ghi rõ bảng là số đo đợt 4 TRƯỚC việc 7 (commit `e6d8141` đổi thanh năm phòng), không phải số hiện tại; bỏ khẳng định phòng chật nhất theo bảng cũ; ghi số tính lại theo thuật toán của báo cáo (chưa đo trên app) của phía soát: ở 360×740 Landscapes không còn chật nhất, ở 375×667 chật nhất là Landmarks — ghi rõ là số tính; sàn chốt ở bước 1b dựa trên số đo lại trên head hiện tại của #212. (3) **Assert "No. N" của ALB-T1-25** (điểm chặn 3): sửa theo đúng chữ đã dựng — panel Home in "<TÊN CHỦ ĐỀ VIẾT HOA> · NO. <số>" (`home_screen.dart` của #212, cả panel dọc và panel cạnh); §2.5 bổ sung ghi chú dạng viết hoa này của panel Home (dạng "No. N" chữ thường là của màn chọn chế độ). (4) **ALB-T1-28** (điểm chặn 4): thêm giới hạn của quyết 8166379728 — tên phòng Atkinson Bold 12,5 và không quá 3,3% bề ngang màn (ở 360 là 11,9); code #212 đã áp `math.min(12.5, size.width * 0.033)`. (5) **Ảnh trên Home** (điểm chặn 5): §1 mục 5 giới hạn `play.webp` cho tranh luân phiên/bàn hero; thẻ Continue là bề mặt riêng, hiện thumb + tên thật (ALB-T1-18) — hết mâu thuẫn. **(ĐÍNH CHÍNH ở vòng sửa 16 theo verdict 8218605240: câu “thẻ Continue là bề mặt riêng” là ghi sai — theo code #212, hero chính là ván của tranh được Continue chọn (“a game in progress IS the hero”), không có thẻ riêng tách khỏi hero; §1 mục 5 đã sửa.)** **Nhóm nit xử lý trọn:** §3 dẫn NO-ANALYTICS-1 §4.2 mục 3 thay "§4 mục 3" (nit 1); câu về chú thích số cũ ở ALB-T1-14 sửa đúng — `gallery_wall_test.dart` ở `cd933f0` còn hai chú thích cũ (vùng 343×324 và số 34,2dp) chưa bỏ, kê là việc dọn của vòng #212 (nit 2); "hai fixture" sửa thành ba fixture ở ALB-T1-18 (nit 3); ALB-T1-26 bổ sung biển logo PaperFox khóa cỡ chữ bằng `TextScaler.noScaling` trong `home_screen.dart` — câu "không kẹp chữ ở đâu" sửa thành "không kẹp chữ đọc ở đâu, trừ biển logo" (nit 4); hai tên ca "guardrail 2" ở ALB-T1-27 ghi đủ chữ, không cắt lặng (nit 5); danh sách mutant bắt buộc thêm mutant của ALB-T1-28 (nit 6); §6 bổ sung bốn điểm không mang mã còn thiếu — "No. N", hệ số .36, cách ghép 40% + .22, đĩa chỉ hiện trong lượt sáng (nit 7); gắn nhãn "chưa phải §0"/nhãn lời chat ở §0 (cổng riêng), §1 (đoạn dịch phạm vi), §3 (quyết màn gốc), §4 (trần 1,35; ALB-T1-01; ALB-T1-10; ALB-T1-18) và §5.3 (nit 8); gán quyết ở comment 8058699930 sửa ở §0, §2.5 và §8 bước 1b theo nguyên văn ghi nhận "người dùng" (nit 9); tên người trong chữ có sẵn (contract và các dòng cũ của progress) GIỮ NGUYÊN theo quyết của chủ dự án — chỉ dòng mới ghi vai, không phải điểm chặn, PR dọn tên làm sau khi #211/#212 vào main (nit 10 — ghi trạng thái ở đây và trong tổng kết vòng); nhắc lại điều kiện gộp: thông điệp squash khi gộp không chép hai thông điệp commit có tên model AI (`5993cbc`, `4aabc50`) (nit 11). Chưa viết test/feat trong PR #211 này — câu này chỉ nói về PR #211 (test/feat của bước ALBUM-1 đã có ở PR #212); PR này vẫn chỉ là contract. Chờ soát lại.
- ALBUM-1 contract vòng sửa 16 theo verdict soát CHỈNH 8218605240 (30/12/2026; 3 điểm chặn + 13 nit; verdict xác nhận điểm 1–4 của verdict 8216880785 đã sửa — không đụng lại): (1) **§1 mục 5 bỏ câu “thẻ Continue là bề mặt riêng”** (điểm chặn 1): theo code #212 (`home_hero_test.dart` ở `cd933f0` — “a game in progress IS the hero”), khi có tranh được Continue chọn thì hero chính là ván của tranh đó; panel của hero hiện tên thật + tiến độ thật + nút Continue; luật `play.webp` chỉ áp cho tranh luân phiên; ALB-T1-18 thêm câu làm rõ “thẻ Continue” là bề mặt Continue của Home (hero + panel), không phải thẻ riêng tách khỏi hero; mục vòng sửa 15 của progress này thêm ghi chú đính chính tại chỗ cho câu “bề mặt riêng”. (2) **Mốc squash của #205** (điểm chặn 2): khối trạng thái sửa `7ac1446` → `1fdbc2e` theo comment 8110951557. (3) **Mốc dựng đầu của tường** (điểm chặn 3): `b998ab2` → `18ad233e` ở khối trạng thái, §0, §1 mục 1 và §2.4 (commit `b998ab2` chỉ đổi progress/tests.lock/test hình học Home); mục vòng sửa 14 của progress này thêm ghi chú đính chính tại chỗ cho mốc đó. **Nhóm nit xử lý trọn:** 6 chỗ tên người ở dòng mới của vòng sửa 15 (§0 cổng riêng, §1, §3, ALB-T1-10, ALB-T1-18, §5.3) đổi sang vai “chủ dự án”, chữ có sẵn giữ nguyên (nit 1); ghi chú đính chính tại chỗ cho hai câu sai của vòng sửa 14 — câu đếm ca ALB-T1-20…26 ở khối trạng thái của contract, câu “phòng chật nhất là Landscapes 41,05” ở mục vòng sửa 14 này (nit 2); §5.1 và §8 bước 2 bổ sung: các ID ALB-T1-01, 02, 06, 07 chỉ có trong tên ca ghép, chưa có ca độc lập mang riêng từng ID (nit 3); ALB-T1-14 ghi commit đo `b6e59be`, làm rõ câu “số đợt 4 ở bảng trên” (bảng trước việc 7, không phải số hiện tại) và ô 343×420 ở 375×667 cũng là số đợt 4 (nit 4); ALB-T1-28: giới hạn 3,3% chỉ áp cho điện thoại (kiểm code `_themeBar` của #212 — nhánh tablet dùng 12,5 × k, không kẹp 3,3%), thêm mutant cho giới hạn, thống nhất cách ghi vế quầng giữa §2.4, ca và danh sách mutant (nit 5); trạng thái #212 cập nhật verdict 8213672357 CHỈNH trên `cd933f0` (khối trạng thái + mô tả PR) và §0/§1 mục 1 sửa cách ghi “trừ việc 7–9” — việc 7–9 đã dựng ở #212 tại `e6d8141` (nit 6); ALB-T1-18/19/26/28 gắn nhãn “chưa phải §0” cho các quyết dẫn (8151038624, 8139002895, 8166379728) (nit 7); §2.1, §2.3 và §7 (X2, X3, X7, X9) bổ sung số comment ghi nhận quyết chat 27/12/2026: bỏ .42 → 40%, X3, X7, C1 và X2 ban đầu ở 8115827355; T10 ở 8115676399; đính chính X2 ở 8116139294; X9/M1 vòng sửa 6 ở 8116689132 (nit 8); câu “Chưa viết test/feat” ở mục vòng sửa 15 ghi rõ chỉ nói về PR #211 này (nit 9); §4 sửa dẫn nguồn các cỡ máy — 390×844 và 1180×820 không có trong ALBUM-UI mục 7, là bề mặt kiểm thường dùng của dự án (nit 10); ALB-T1-26 sửa danh sách tệp có trần 1,35: thêm `vintage_play_screen.dart` và `vintage_story_panel.dart` (`chromeTextScaleCap` của màn chơi vintage), kết luận Home không kẹp chữ đọc không đổi (nit 11); điều kiện squash khi gộp ghi đủ tám commit có tên bị cấm ghi trong thông điệp — hai commit có tên model AI (`5993cbc`, `4aabc50`) và sáu commit có tên người (`766690d`, `63e3593`, `9831367`, `ded722a`, `617c1cc`, `291e108`) — thông điệp squash không chép tên từ bất kỳ thông điệp nào trong tám commit đó (danh sách nay là chín commit sau quyết nit 14 — thêm `0d5debd`) (nit 12); ghi chú cho #212 ở §5.1/§8 bước 2: chưa ca nào ghim dòng “· NO. n” ở panel cạnh và ca đo giới hạn 3,3% của ALB-T1-28 chưa mang ID (nit 13). Chưa viết test/feat trong PR #211 này (test/feat của bước ALBUM-1 đã có ở PR #212); PR này vẫn chỉ là contract. Chờ soát lại.
- ALBUM-1 contract vòng sửa 17 theo verdict soát CHỈNH 8220664426 (30/12/2026; 4 điểm chặn + 19 nit; nit 14 để mở chờ quyết của chủ dự án, nit 19 không sửa theo quyết đã ghi): (1) **§4 sửa dẫn nguồn các cỡ máy** (điểm chặn 1): ALBUM-UI mục 7 cho 360×740, 375×667, 800×1280; mục 20 cho 768×1024, 1024×768, 1180×820, 1280×800; chỉ 390×844 không có trong ALBUM-UI. (2) **ALB-T1-28 (a) sửa câu lý do của trần 3,3%** (điểm chặn 2): việc 7 của 8166379728 có cả gạch máy tính bảng dọc và ngang và bỏ trần 3,3% ở máy tính bảng dọc (tên phòng 20,4); kết luận “trần chỉ áp cho điện thoại (cả dọc và ngang)” đứng theo code `_themeBar` của #212 (hai nhánh điện thoại dùng phép min, nhánh tablet dùng 12,5 × k). (3) **§8 bước 1b bỏ chữ cũ “trừ việc 7–9”** (điểm chặn 3): giữ chữ của quyết và thêm “đã dựng ở #212 tại commit `e6d8141`” như §0. (4) **§1 mục 5 sửa mốc bố cục cạnh của Home** (điểm chặn 4): dựng ở `d23bc9a`, còn nguyên ở `b998ab2`, đảo ở `83c2586`. **Nhóm nit:** mốc #212 đổi sang head remote `40589ad3fc9d8ef1c003191c3761fd37b9d90d5b` và đếm lại tên ca ở head đó — tự đếm trên cây của head (khớp byte với cây local `f4402bb`) **(ĐÍNH CHÍNH ở vòng sửa 18 theo verdict 8225282693: commit `f4402bb` không có trên remote — khớp byte và số 2.805 ca đạt là lời báo của phòng build, không phải số đã kiểm trên remote)**: ID 06 có hai ca độc lập mang đúng hai fixture (tranh đã giải còn save; Masterpiece T6 đang dở) **(ĐÍNH CHÍNH ở vòng sửa 18 theo verdict 8225282693: hai ca đó là tranh thường mở đã giải còn save (dòng T3) và Masterpiece T6 đang dở; ALB-T1-06 còn đòi tranh đã giải còn save ở T8, T5 và T9 — chưa có ca; ca Continue của Masterpiece trên Home của ALB-T1-18 cũng chưa có; chữ “mang đúng hai fixture” là ghi chưa đủ — trích đúng chữ của mục này; sửa trích ở vòng sửa 19 theo verdict 8228291922)**, ID 20…26 đều có ca độc lập **(ĐÍNH CHÍNH ở vòng sửa 19 theo verdict 8228291922: ở head đó ALB-T1-23 và ALB-T1-26 mới đo một phần — nit 12 của verdict 8222260268; hai ca đã đo thêm ở head `7bb94e8` của #212, phần chưa đo còn lại kê ở mục vòng sửa 19)**, ID 01/02/07/13 chỉ có trong tên ca ghép (ALB-T1-01/05/07, ALB-T1-02/11, ALB-T1-06/13), ID 27/28 đếm 0 ca mang ID, ca cờ tắt của ALB-T1-18 vẫn chưa có — kê lại ở khối trạng thái, §0, §1 mục 1, §2.4, §5.1, §8 bước 2 (nit 4, 5); nhãn đính chính “vòng sửa 15” → “vòng sửa 16” ở hai ghi chú của khối trạng thái và ghi chú “chật nhất” ở mục vòng sửa 14 này (nit 6); bỏ “§2.1” khỏi danh sách chỗ đã đổi sang `18ad233e` ở khối trạng thái và mục vòng sửa 16 này (nit 3); ALB-T1-28 (c) giữ câu đối chiếu sau khi danh sách mutant và mutant của ca ghi tên lớp `BoxDecoration` (nit 7); ALB-T1-28 (a) thêm số máy tính bảng dọc 800×1280 (thanh 1 + 86 × 1,635 ≈ 141,6; số La Mã ≈50,7; tên phòng 20,4 — ca “tablet portrait scales by k” của #212), máy tính bảng ngang ghi rõ chưa đo (nit 8); số đo trần 3,3% ghi ở bề ngang 360 (11,88) và 375 (12,38) (nit 9); §7 X2 chép đúng nguyên văn trích của 8116139294, bỏ chữ “tường” thừa trong ngoặc kép (nit 10); điểm (3) của mục vòng sửa 14 này thêm ghi chú đính chính tại chỗ (trần 1,35 ở ba tệp) (nit 11); gắn nhãn “chưa phải §0” ở ALB-T1-18 (câu dẫn mục B của 8166379728), ALB-T1-23, ALB-T1-24, ALB-T1-25 (nit 12); §8 thêm dòng riêng về điều kiện squash với đủ tám commit (nit 13; danh sách nay là chín commit sau quyết nit 14); tiêu đề §4 sửa theo §5.1 — test và feat chung một PR #212 (nit 16); ALB-T1-22 tách hai đường Continue (vào thẳng ván, mở 0,3s sau khi mảnh đáp) và Play (mở màn chọn chế độ) + §8 bước 1b thêm điểm chờ chốt cho đường Play (nit 17); mô tả PR sửa cổng §5.3 theo đúng chữ “cổng cứng trước khi gộp PR feat” (nit 15). **Nit 14 (thông điệp commit `0d5debd` có đưa vào danh sách cấm chép khi squash hay không) — ở vòng sửa 17 ĐỂ MỞ chờ quyết của chủ dự án; ĐÃ ĐÓNG ở vòng sửa ngắn xử lý nit 14: chủ dự án quyết qua chat ngày 31/12/2026 (chưa phải §0; ghi nhận ở comment 8225496152) — BỎ, tên bên dựng bản nháp trong thông điệp của `0d5debd` thuộc nhóm bị cấm chép vào thông điệp squash; danh sách trong contract nay là chín commit.** Đính chính cho comment 8219516974 (nit 18) đã soạn kèm vòng này, đăng cùng tổng kết khi head qua lượt soát trước của điều phối — theo quy trình mới từ vòng này (quyết của chủ dự án 30/12/2026): head vòng này GIỮ chờ điều phối soát trước. Chưa viết test/feat trong PR #211 này; PR này vẫn chỉ là contract.
- ALBUM-1 vòng sửa theo verdict 8187709150 (30/12/2026; soát trên head `26b242f`, kết luận CHỈNH: 3 điểm chính + 3 điểm kiểm code + tài liệu + nit; phân loại ca ở mục "Fix round — verdict 8187709150" trong `harness/ALBUM-1-test-case-classification.md`): **(1) Ngoặc tên tác giả — phòng kê khai ĐÃ SÓT ở vòng trước:** vòng trước phòng trả lời nit này "không tìm thấy" vì chỉ grep code IN ngoặc; ngoặc nằm trong DỮ LIỆU manifest (creator.name) và chảy thẳng qua `_creatorLine` lên panel. Nay thêm helper `displayCreatorName` (asset_loader.dart) bỏ phần trong ngoặc cho dòng in; mọi bề mặt in dòng tác giả đều đi qua helper (panel + dòng luân phiên ở Home qua `_creatorLine`, dòng credit ở màn vintage). Manifest giữ nguyên tên đầy đủ; 8 tên chứa ngoặc trên 8 record được ghim bởi file test MỚI creator_name_test.dart (helper từng tên + quét manifest khẳng định đúng 8 + ca widget panel hiện "Henri Rousseau, 1903"); file khóa S1-01 không đụng. **(2) Nhấp nháy màn mở:** bỏ bảng bậc 5 bậc lệch mốc + clamp làm bậc cuối 0,0 không bao giờ tới; nay nội suy TUYẾN TÍNH theo đúng mốc keyframes `lights` của bản nháp (0/10/17/30/38/100% → 0.9/0.5/0.84/0.42/0.6/0, `1150ms both linear`); ca test viết lại đọc alpha tại các mốc + 2 điểm giữa chặng; ca pixel F5 dời về 1.30s (luật mới đứng ở 0.42 như luật cũ ở 1.45s, khoảng hiệu chuẩn (45, 85) giữ nguyên). **(3) Tia trái đung đưa:** bỏ đồng hồ chung 23s (chạy chu kỳ đầy đủ trong một chặng = nhanh gấp đôi bản nháp, và 23 không chia hết cho 9 nên tia trái nhảy ~5,3° mỗi vòng); mỗi tia một controller riêng chạy MỘT chặng 9s / 11.5s, ease-in-out, lặp đảo chiều đúng bản nháp; 2 ca mới: nhịp (trung tâm −22,25° ở nửa chặng, −19,5° cuối chặng, về −25° sau chặng về; tia phải 9s vẫn đang đi) + liên tục (lấy mẫu 200ms × 26s, không bước nào ≥1°). **Điểm kiểm (a) flightCoverSettle: LỖI THẬT, ĐÃ SỬA** — app.dart await loader/DAO/entitlement TRƯỚC khi push nên máy chậm hở lỗ; nay mảnh chờ PHỦ THẬT: poll 50ms xem route của Home, route khác phủ lên thì đếm settle 300ms mới dọn (pop lại giữa chừng thì đếm lại), 5s không phủ thì dọn theo fallback. Ca Continue chính cho stub push route sau 800ms: ở +300ms mảnh VẪN che lỗ (đỏ trên code cũ), giữa chuyển cảnh vẫn che, phủ xong + settle mới đi. **Điểm kiểm (b) _decodeWidth: ĐÚNG với mặt bay featured, ĐÃ SỬA** — ghim decode 1600 cho mặt bay (fixedDecodeWidth) + lớp prime vô hình từ khung đầu của chuyến bay; đường thumb kiểm rồi: Image gaplessPlayback nên không chớp màu trơn, không sửa. **Điểm kiểm (c) Clip.hardEdge ở ô mở màn: SAI so với bản nháp, ĐÃ SỬA** — bản nháp clip mặt theo silhouette mảnh (app.js piecePath + clip, canvas rộng hơn ô); `_cellFace` nay ClipPath silhouette + stack trong không clip, ca test ghim tai phải giữ tranh. **Tài liệu:** classification dòng 306 viết lại đúng hai cơ chế khóa (Menu: đĩa vẫn wired, handler từ chối lúc bấm; Archive: unwire tại build time); đếm số ca đối chiếu khớp số đo 2.264 ca tại `26b242f` (190 + 1.352 + 261 + 461, xem mục rà soát (1) ngay dưới); mục Draft-4 trong progress bổ sung nhãn "chưa phải §0". **Nit:** điểm mở mảnh 0.64 → 0.68 đúng bản chốt 68–92; khối chết lưới 6 viết lại thành ghim blank cạnh phải (premise shape.right == −1 + notch) và đọc mặt lúc đã đáp (giữa vòng quay mặt gần edge-on, bbox là lát mỏng không nói lên silhouette); 3 chú thích cũ (home_intro_test header + beams-pool, hero_painting_image crop-box) viết lại. **Thích ứng khai báo:** các ca harness không push route nay chạy hết fallback 5s (F4 intro, second-tap, Play, đuôi ca F3 3×3); walk item-21 gallery_wall_test chờ fallback trước Swap kế. **Rà soát trước khi nhờ soát lại (chỉ đạo của chủ dự án):** (1) FULL suite trọn vẹn tại máy ở head mới: 2.271 ca (197 + 1.352 + 261 + 461 theo 4 cụm như vòng baseline), TẤT CẢ ĐẠT — một ca golden word_play_wide (WAF-T1-10) đỏ một lần ở lượt cụm đầu (ảnh 1x1 chưa decode kịp lúc chụp — cùng họ flake word_play_dark vòng trước đã ghi), chạy riêng và chạy lại cả cụm đều đạt; đối chiếu baseline tại `26b242f`: 2.264 ca, delta +7 đúng bằng số ca mới (creator_name 4 + intro 3); (2) tự rà soát toàn bộ diff đối chiếu từng mục verdict (lib + test + tài liệu, đọc lại từng hunk); (3) kiểm chứng phụ kiểu mutant: chạy bộ ca mới/sửa trên code CŨ `26b242f` (stash riêng lib/) — đỏ đúng 6 ca (Continue cover-wait/điểm mở, pixel F5, mốc nhấp nháy, nhịp tia, liên tục tia, mặt ô silhouette) + file creator_name_test không nạp được (helper chưa tồn tại ở code cũ) — đính chính theo verdict 8198147952: bản đầu của mục này ghi "7 ca" nhưng danh sách chỉ kê 6 tên; sự thật là 6 ca đỏ + 1 file không nạp được; các ca thích ứng nhịp (Menu/Archive, item-21, blank lưới 6) xanh trên cả hai code theo đúng thiết kế (ghim hình học/nhịp chờ, không ghim hành vi mới); (4) golden: KHÔNG golden nào đổi (git status sạch ở thư mục golden, mọi ca golden đạt nguyên trạng) nên không sinh lại; tests.lock khóa lại 189 mục theo byte blob git (công thức listhash tự kiểm chứng khớp header cũ trước khi ghi) + verify bằng tool/verify_tests_lock.sh trên cây sạch. Analyze sạch.
- ALBUM-1 vòng sửa CI Static gates (30/12/2026; head `59aaace`, run 52561584073: 4/5 job xanh, job Static gates ĐỎ): cổng grep dùng chung trong `tool/check_e_step.sh` cấm mẫu `$<chữ số>` trong `lib/` (bắt giá tiền hardcode) — dòng MỚI của vòng 8187709150 ở `_darkOpacity` (home_screen.dart) dùng cú pháp trường vị trí của record `marks[i].$1` nên trùng mẫu; đó là kết quả grep DUY NHẤT trong toàn `lib/`, và các check S3 chạy trong một khối bash -e nên job dừng ngay ở S3-02. **SỬA:** destructuring record ngay trong vòng lặp — `final (u1, v1) = marks[i];` đưa lên trước câu so sánh (destructure `marks[i - 1]` giữ nguyên); hành vi nội suy KHÔNG đổi (mốc keyframes `lights` 0/10/17/30/38/100% → 0.9/0.5/0.84/0.42/0.6/0 nguyên vẹn). KHÔNG sửa cổng `check_e_step.sh`, KHÔNG sửa test đã khóa. **Kiểm chứng:** `grep -rn '\$[0-9]' lib/` rỗng; `bash tool/check_e_step.sh S3-02` báo OK (S3-01 cũng OK); analyze sạch; FULL suite trọn vẹn tại máy **2.271 ca TẤT CẢ ĐẠT** (5 cụm nối tiếp 254 + 895 + 433 + 237 + 452 — cùng tổng baseline 2.271 của vòng 8187709150; flake đã biết word_play_wide WAF-T1-10 không tái diễn lượt này); KHÔNG golden nào đổi; tests.lock không đổi (vòng này chỉ sửa `lib/`).
- ALBUM-1 vòng sửa theo verdict 8198147952 (30/12/2026; soát trên head `f867c87`, kết luận CHỈNH: 4 việc + nit; phân loại ca ở mục "Fix round — verdict 8198147952" trong `harness/ALBUM-1-test-case-classification.md`): **(1) Vùng sáng bật ở 0,15s — sớm 650ms so với mốc 0,80s — ĐÃ SỬA.** (Tiêu đề mục này ở bản đầu ghi "bật sớm 150ms"; đính chính 8201312965: code cũ leo từ 0,15s, tức sớm 650ms.) Verdict cũng đính chính chính verdict 8187709150: mốc vùng sáng đúng là 0,80s, không phải "khớp độ trễ 150ms" như đã ghi. Bản nháp: pha tối 650ms (app.js `INTRO_DARK = 650`), sau đó fadein của vùng sáng chạy 1000ms với delay 150ms (app.css `#stage.intro-1 .light .pool`) → vùng sáng leo 0,80s → 1,80s. Code cũ đọc 150ms thành offset tính từ đầu màn mở nên leo từ 0,15s và đứng sẵn khi lớp tối nhấc ở 0,65s. `_poolOpacity` nay đứng 0 tới 0,80s rồi leo đúng 1 giây như cũ; doc viết lại theo số của bản nháp. Ca MỚI trong home_intro_test đọc thẳng `pool` của painter tại 0,79/1,30/1,80s (0 / 0,5 / 1) — ĐỎ trên code cũ (đứng 0,64 ở 0,79s), xanh trên code mới; ca pixel giữa nhịp nhấp nháy hiệu chuẩn lại theo vùng sáng mới leo nửa chừng ở 1,30s (đọc 63, đo thật; khoảng (45, 85) giữ nguyên); chú thích hai ca 0,3s sửa theo mốc mới (vùng sáng chưa bắt đầu). **(2) Credit màn chơi ngoài phạm vi — HOÀN NGUYÊN.** Vòng 8187709150 đã dẫn credit của `vintage_play_screen.dart` qua helper `displayCreatorName`; contract ALBUM-1 (ĐÍNH CHÍNH theo verdict 8222260268, nit 13: dẫn theo MỤC — §1 danh sách phạm vi và §2.5 — thay cho cách dẫn theo số dòng ở bản đầu của mục này) ghi màn chơi thuộc #205 và bước này không sửa, verdict phán việc dẫn đó nằm ngoài phạm vi ALBUM-1. `_credit` trở lại `widget.asset.creator.trim()` — blob sau sửa trùng byte với blob trước vòng 8187709150 (`06cd20c`). Helper giữ cho các dòng của Home (panel + dòng luân phiên qua `_creatorLine`) đúng contract; bỏ ngoặc ở credit MÀN CHƠI thuộc bước sửa màn chơi (#205/#216), không thuộc ALBUM-1 — kê khai ở classification. **(3) Classification dòng 306 — sửa bằng cách làm cho ca test đúng như câu chữ:** ca home_flight_test nay bấm lại cả đĩa Menu sau khi bay (trước chỉ bấm Archive) và ghim `calls.menus` = 1; câu "pins both, mid-flight and after" đứng nguyên vì nay đúng thật. Ca hoàn thiện xanh trên cả code cũ — hành vi vốn đúng, chỉ thiếu ghim. **(4) Mô tả PR qua GitHub API:** dòng 29 (luân phiên/Swap/mở đầu đã làm theo quyết chat 8166379728, không còn ghi "ngoài phạm vi"), dòng 35 (huy hiệu 19/25 đã bỏ theo việc 8, X10(ii) đóng = bỏ), dòng 3 (head contract hiện tại `cad8c5e`), dòng 20 (tests.lock 189 mục), dòng 22–25 (số suite hiện tại thay bộ số Windows của vòng đầu), dòng 40 (cổng tĩnh đã xanh trên CI, run 52588368044), dòng 1 bỏ "sửa cổng tĩnh" khỏi phần còn treo. **Nit:** mục 8187709150 ngay trong file này bỏ "[FILL]" (thay bằng số đo thật 2.264) và sửa "đỏ đúng 7 ca" thành sự thật — 6 ca đỏ + file creator_name_test không nạp được (đính chính ghi ngay trong mục đó); chú thích đầu file home_flight_test ".64/.53" → ".68/.53" đúng bản chốt 68–92. **Rà soát trước khi nhờ soát lại (chỉ đạo của chủ dự án trong chat điều phối — chưa phải §0):** (1) FULL suite trọn vẹn tại máy ở head mới: **2.272 ca, TẤT CẢ ĐẠT** (5 cụm: 255 + 1.003 + 325 + 261 + 428; baseline 2.271 + đúng 1 ca mới ghim mốc vùng sáng; log ở thư mục bằng chứng ngoài repo `testlogs/r8198147952/`). Sự cố hạ tầng ghi rõ: lượt cụm vintage nửa sau đầu tiên chết ở bước biên dịch vì tmpfs /tmp 512MB đầy (lỗi "No space left on device" khi nạp file portrait_name, không phải đỏ code) — chạy lại với TMPDIR trên đĩa thì xanh trọn và nhanh hơn hẳn; (2) tự rà toàn bộ diff đối chiếu từng mục verdict (lib + test + tài liệu, đọc lại từng hunk); (3) mutant: chạy home_intro + home_flight trên lib/ cũ `f867c87` — đỏ ĐÚNG 1 ca (ca mốc vùng sáng mới), 27 ca còn lại xanh, gồm ca Menu-sau-bay hoàn thiện ở mục (3) (ghim hành vi vốn đúng); (4) golden: KHÔNG golden nào đổi (git status sạch ở thư mục golden); tests.lock khóa lại 189 mục (đúng 2 file test đổi hash: home_flight_test, home_intro_test) + verify bằng tool/verify_tests_lock.sh trên cây sạch. Analyze sạch; grep cổng tĩnh `\$[0-9]` trong `lib/` vẫn rỗng.
- ALBUM-1 vòng sửa theo verdict 8201228560 + đính chính 8201312965 (30/12/2026; soát trên head `0f92e48`, kết luận CHỈNH: 1 việc chính + nit; phân loại ca ở mục "Fix round — verdict 8201228560" trong `harness/ALBUM-1-test-case-classification.md`): **(1) Độ sáng tia đèn bị kéo theo vùng sáng — ĐÃ SỬA.** Tia vẽ ở `0.34 * pool` nên khi mốc vùng sáng dời về 0,80s thì tia cũng sáng chậm (lúc 1,00s tia trái chỉ ~0,20 so với bản nháp ~1,00). Nay tia lấy độ sáng từ hàm mới `_beamOpacity` theo đúng keyframes `beam-in` của bản nháp (app.css dòng 250–251, 266–267: 1150ms từ mốc riêng của từng tia — trái 0,71s, phải 0,85s — easing cubic-bezier(.2,.8,.25,1), đạt đủ ở mốc 25% rồi giữ); painter thêm hai trường `beamLeft`/`beamRight`, vùng sáng và vignette vẫn theo `pool` (bản nháp fade chung `.pool` + `.vig`). Ca MỚI trong home_intro_test đọc độ sáng hai tia tại các mốc: 0/0 ở 0,70s; ~0,93/0 ở 0,85s; 1/~0,95 ở 1,00s (vùng sáng đứng cạnh ở ~0,31); 1/1 ở 1,15s. **(2) Nit — ca vùng sáng khóa đường tuyến tính trong khi bản nháp là ease-out — ĐÃ SỬA cùng việc (1):** `_poolOpacity` nay áp `Curves.easeOut` cho chặng leo 0,80→1,80s; ca vùng sáng ghim lại số ở 1,30s: 0,5 → ~0,68; ca pixel giữa nhịp nhấp nháy hiệu chuẩn lại theo đường leo ease-out + tia đứng trên ô ở độ sáng riêng (đọc 65, đo thật; đọc 63 trên đường tuyến tính; khoảng (45, 85) giữ nguyên). **(3) Nit — chữ "sớm 150ms"/"not 0.65s" sai sự thật — ĐÃ SỬA CHỮ ở 4 chỗ** (doc của `_poolOpacity`, tiêu đề hàng mục 1 của vòng 8198147952 trong classification, tiêu đề mục (1) của vòng 8198147952 ngay trong file này, tên ca vùng sáng): code cũ bật vùng sáng ở 0,15s, tức sớm 650ms so với mốc 0,80s (đính chính 8201312965); không đổi code ở điểm này. **(4) Nit — mô tả PR đếm sai — ĐÃ SỬA qua GitHub API:** dòng 3 base là gốc chung hiện tại `1116dc6` (không phải `1fdbc2e`); dòng 17 gallery_wall_test 47 ca (không phải 18); dòng 19 số file xóa theo diff thật so với gốc PR: **24 file** (2 mã nguồn, 9 test, 13 ảnh golden) — ui1_overflow_test và ui2_dark_goldens_test chỉ bị sửa, không bị xóa (đính chính: không đưa số về 9); dòng 38 bỏ "X10" và "quầng ấm" khỏi danh sách chờ (X10(ii) đã đóng ở mục mặc định, quầng ấm đã chọn mặc định ở đó); head/số khóa/số suite/dòng CI cập nhật theo vòng này. **(5) Nit — ghi chú ở asset_loader/creator_name_test không còn đúng sau hoàn nguyên credit màn chơi — ĐÃ SỬA:** doc của `displayCreatorName` nay ghi rõ helper phục vụ các dòng của Home (panel + dòng luân phiên), không phải mọi dạng hiển thị trong app; tên ca quét manifest sửa tương ứng. **Rà soát trước khi nhờ soát lại (chỉ đạo của chủ dự án trong chat điều phối — chưa phải §0):** (1) FULL suite trọn vẹn tại máy ở head mới: **2.273 ca, TẤT CẢ ĐẠT** (5 cụm: 256 + 1.003 + 325 + 237 + 452; baseline 2.272 + đúng 1 ca tia mới; log ở thư mục bằng chứng ngoài repo `testlogs/r8201228560/`). Sự cố hạ tầng ghi rõ: lượt chạy đầu bị runtime của VM khởi động lại cắt giữa cụm g2 (g1 đã xanh 256 đứng nguyên; g2–g5 chạy lại từ đầu và xanh trọn — không phải đỏ code); (2) tự rà toàn bộ diff đối chiếu từng mục verdict + đính chính (lib + test + tài liệu, đọc lại từng hunk); (3) mutant: ca tia mới + ca vùng sáng ghim lại chạy trên lib/ cũ `0f92e48` — đỏ ĐÚNG 2 ca đó, 18 ca còn lại của home_intro_test xanh; thêm mutant tại chỗ (ép `_beamOpacity` trả về `pool`) trên code mới — ca tia đỏ đúng như dự kiến; (4) golden: KHÔNG golden nào đổi (git status sạch ở thư mục golden); tests.lock khóa lại 189 mục (đúng 2 file test đổi hash: home_intro_test, creator_name_test) + verify bằng tool/verify_tests_lock.sh trên cây sạch. Analyze sạch; grep cổng tĩnh `\$[0-9]` trong `lib/` vẫn rỗng.
- Cập nhật nhánh `feat/album-1` theo main `82c5530` (sau khi #216 gộp vào main, 30/12/2026): merge thường, head gộp `ba92ea0`. Xung đột duy nhất: `harness/tests.lock` — khóa lại có kiểm soát trên cây đã gộp (hợp nhất 189 mục phía nhánh + 195 mục phía main; bỏ 22 mục thuộc 9 file test + 13 golden mà nhánh này đã xóa ở các vòng trước và phép gộp đã nhận xóa; hash tính theo nội dung sau gộp) → đủ **192 mục**, `verify_tests_lock: OK` trên cây sạch. `lib/features/vintage_play/vintage_play_screen.dart` tự gộp sạch và đã đối chiếu diff sau gộp: phần credit/eyebrow theo phía main (#216 — helper bỏ ngoặc KHÔNG vào màn chơi, đúng quyết hoàn nguyên ở chat của chủ dự án (chưa phải §0)), phần `onBackToHome` của #212 giữ nguyên (diff so với main chỉ +25/−1, đúng khối onBackToHome). `harness/progress.md` tự gộp, không mất mục nào của hai phía (bản gộp chứa trọn nội dung phía main, chênh +19 dòng phía nhánh). Kiểm chứng sau gộp: `flutter analyze` sạch; grep cổng tĩnh `\$[0-9]` trong `lib/` rỗng; FULL suite trọn vẹn trên cây đã gộp: **2.802 ca** (vintage 28 file 1.277 + vintage_shell 33 + vintage_long_name 547 + home/gallery/menu/shell 266 + play 276 + rest 403) — 2.801 ca đạt ngay trong lượt chạy; một ca golden `UI2-T5-07 word_play_dark` đỏ một lần ở lượt cụm (flake decode ảnh 1px đã biết, chạy riêng đạt; KHÔNG golden nào đổi byte). Đã push: head `9780eb2` trên remote, CI 5/5; verdict 8207694370 OK phạm vi code/test.
- Sửa CI Static gates đỏ trên head `c1fc669` (30/12/2026): bước **S4 pre-checks → cổng UI-5** fail với log nguyên văn `FAIL: hardcoded 125/25 in the UI-5 lib files outside comment lines (contract UI-5 §7/X3): lib/features/home/home_screen.dart:1823: if (p >= 0.25) return 1; / 1824: return const Cubic(0.2, 0.8, 0.25, 1.0).transform(p / 0.25);`. Nguyên nhân gốc: cổng UI-5 grep `\b(125|25)\b` trên 5 file lib để cấm hardcode số tranh 125/25 — số thập phân `0.25` (mốc 25% của keyframes `beam-in` + tọa độ x2 của cubic-bezier(.2,.8,.25,1)) trong `_beamOpacity` (thêm ở vòng sửa tia `e4e6100`) khớp mẫu vì "25" đứng giữa hai biên từ — báo động giả cùng họ với vụ cú pháp record `$1` ở cổng giá (8192666853). Xử lý theo đúng tiền lệ: KHÔNG nới cổng, viết lại code — `0.25` → `1 / 4` (hằng số const hợp lệ, bằng đúng 0.25) và `p / 0.25` → `p * 4` (chia cho 1/4 là phép nhân 4 chính xác từng bit); doc comment của `_beamOpacity` ghi rõ lý do. Kiểm chứng tại máy trên cây sửa: cổng UI-5 OK; toàn bộ bước script của job Static gates xanh (engine purity, gateThreshold, tests.lock verify — 192 mục không đổi vì chỉ sửa lib/, S3-01…S3-09, S4-01…NO-ANALYTICS-1, E1…E6); `flutter analyze` sạch; test thư mục home 72/72 đạt (gồm ca tia trong home_intro_test). Ghi chú: cổng WORDS-2 đỏ giả tại máy VM vì VM thiếu pytest (CI có cài) — chạy bằng venv có pytest thì 61 ca Python đạt và WORDS-2 OK. Đã push trong head `9780eb2` (CI 5/5 trên head đó).
- ALBUM-1 vòng sửa nit trước squash theo verdict 8207694370 (30/12/2026; soát trên head `9780eb2`, kết luận OK phạm vi code/test, CI 5/5; phân loại ca ở mục "Fix round — verdict 8207694370" trong `harness/ALBUM-1-test-case-classification.md`): **(1) Góc quét tia chạy tuyến tính — ĐÃ SỬA.** Đối chiếu bản nháp trước khi đụng: `beam-in1`/`beam-in2` chạy 1150ms cubic-bezier(.2,.8,.25,1) cho TOÀN BỘ animation gồm cả transform (app.css dòng 250–251, 266–267), nên ở 1,00s góc tia trái theo easing là −35,9° trong khi code tuyến tính đứng −57,2° — số ~22° của phía soát là đúng (đo lại: lệch 21,2°). `_beamAngle` nay áp cùng `Cubic(0.2, 0.8, 1 / 4, 1.0)` như `_beamOpacity`; ca MỚI trong home_intro_test ghim cả hai tia ở 1,00s (−35,93° / 47,37°) — đỏ đúng −57,16° trên mutant tuyến tính. Sway và điểm bàn giao không đổi (p = 1 thì easing = 1, quét vẫn đáp ±25°). **(2) Ca tia chỉ đọc trường painter, không đọc pixel — ĐÃ BỔ SUNG ca pixel:** mẫu nằm ngay trên trục tia trái ở 1,00s (điểm bám góc của chính painter, sâu 20% chiều cao lớp, trên ô gỗ chưa lật): kính đọc 85 khi tia ở độ sáng riêng, 69 trên mutant vẽ theo độ sáng vùng sáng — ca đỏ trên mutant đó (69 < 77) trong khi các ca đọc trường vẫn xanh, đúng như verdict nói. (Mẫu đầu ở sâu 15% đọc 90 trên cả hai: điểm đó đứng trên khung sáng ở đỉnh sân khấu (ĐÍNH CHÍNH theo verdict 8222260268, nit 13: độ sáng của khung che tia tại điểm đó — không phải 'ngoài tầm nón sáng' như bản đầu của mục này ghi; đối chiếu hàng pixel tia trong classification) — đã ghi nhận khi dò.) **(3) Hằng chết `beamSwayCentreLeftDeg` — ĐÃ XÓA** sau khi grep toàn repo (chỉ xuất hiện ở chính định nghĩa); sway tính từ điểm cuối của quét trong `_beamAngle`, chưa từng đọc hằng này. **(4) Nhãn "chưa phải §0"** đã gắn ở mô tả PR (Draft 4 "đã chốt" → đã chốt ở chat) và ở mục gộp main của file này ("đúng quyết hoàn nguyên" → quyết ở chat của chủ dự án, chưa phải §0); hai đuôi "Chưa push" cũ trong file này đã sửa thành trạng thái thật (đã push `9780eb2`, CI 5/5). **(5) Mô tả PR đồng bộ:** base main `82c5530` (đã gồm merge sau #216), tests.lock 192 mục, số suite của vòng này; phần còn treo ghi điều kiện theo thứ tự — #211 gộp trước, §5.2/§5.3 còn chờ, soát code đã đóng OK ở verdict này. **Bổ sung từ verdict 8211808501 (soát PR #211 ở head `e5f9655`, hai điểm ghi "ngoài PR #211" nhưng thuộc #212):** (a) mô tả PR nay ghi rõ thứ tự gộp — #211 gộp trước, #212 cập nhật sau và giữ cả hai phần của progress.md khi giải quyết xung đột ở đoạn cuối file; (b) bảng phân loại bổ sung ba ca còn thiếu MENU-T1-03, MENU-T1-04, MENU-T1-52 với phân loại theo code/test hiện tại — riêng MENU-T1-04: vế "ngăn đang mở giữ nguyên" đã mất cùng ngăn (chính chú thích đầu file menu_home_test.dart đã ghi nhận: vế giữ-ngăn của T1-04 chết cùng ngăn, ca nay ghim chuyến khứ hồi Menu về Home), MENU-T1-52: assert `paywall_view` đã bỏ theo NO-ANALYTICS-1 và vế ngăn thành "tường đứng vững sau chuyến khứ hồi". **Không đụng:** "anonymous" thường ở Home vs "Anonymous" ở màn chơi (giữ nguyên, chờ chủ dự án phán riêng); ci.yml (bước ALBUM-1 của check_e_step.sh đã kiểm tay 19 ID như verdict ghi). **Rà soát trước khi nhờ soát lại (chỉ đạo của chủ dự án):** (1) FULL suite trọn vẹn tại máy: **2.804 ca, TẤT CẢ ĐẠT** (7 cụm nối tiếp 384 + 201 + 149 + 1.277 + 33 + 547 + 213, bao phủ đúng 136 file test, mỗi file đúng một cụm; baseline 2.802 ở `9780eb2` + đúng 2 ca mới — ghim góc tia và pixel trong tia; log thô trọn vẹn ở thư mục bằng chứng ngoài repo `testlogs/r8207694370/`, TMPDIR đặt trên đĩa); (2) tự rà toàn bộ diff đối chiếu từng mục verdict + hai điểm bổ sung của 8211808501; (3) mutant đã kiểm ở phần việc trước cổng suite: ca góc đỏ đúng trên mutant tuyến tính (−57,16°), ca pixel đỏ đúng trên mutant độ-sáng-vùng-sáng (69 < 77), các ca đọc trường giữ xanh trên mutant pixel như verdict dự tính; (4) golden: KHÔNG golden nào đổi (git status sạch ở thư mục golden); tests.lock khóa lại 192 mục (đúng 1 file đổi hash: home_intro_test) + verify bằng tool/verify_tests_lock.sh trên cây sạch. Analyze sạch; grep cổng tĩnh `\$[0-9]` trong `lib/` vẫn rỗng. Head của vòng này là `cd933f0` — đã push, CI 5/5 trên head đó.
- ALBUM-1 vòng sửa theo verdict 8213672357 (30/12/2026; soát trên head `cd933f0`, kết luận CHỈNH: 4 điểm chặn đều ở bảng phân loại + nit; phân loại ca ở mục "Fix round — verdict 8213672357" trong `harness/ALBUM-1-test-case-classification.md`): **(1) Dòng SHV-T1-10 sai sự thật — ĐÃ SỬA:** câu "tường chỉ mở Masterpiece ĐÃ GIẢI" là sai — người đã mua mở được mọi tranh Level 1 (`accessible_puzzles.dart`), và ca qua vỏ của chính PR mở Masterpiece chưa giải từ ô T6 của tường; câu nay ghi đúng căn cứ thật (luật lọc theo tập mở được của UI4-T1-02). **(2) Pill "Masterpiece" trên thẻ Continue — ĐÃ KÊ ĐÍCH DANH:** pill của SHV-T1-10/UI5-T1-10 thuộc thẻ Continue của Desk (bề mặt đã gỡ) → REMOVED-WITH-SURFACE; pill trên thẻ Continue ở Home là điểm CHỜ CHỐT ở §8 bước 1b của contract (vòng 13), ALB-T1-18 ghim ca Masterpiece (thumb + tên thật + không dim) và để vế pill KHÔNG ghim tới khi có quyết (ĐÍNH CHÍNH theo verdict 8228899771, điểm chặn 7: chữ "ghim ca Masterpiece không pill" ở bản đầu của mục này đọc như ca đã ghim sự vắng mặt của pill — và ca viết ở vòng sau đã assert đúng như vậy, trái contract; assert đã gỡ ở vòng sửa theo 8228899771). **(3) Bốn hàng WID-PS-04, WID-TS-06, WID-TS-07, WID-TS-11 — KÊ LẠI NOT-REPLACED:** không ca tường/Home nào gọi meetsGuideline (grep: 0), không ca nào đo tương phản chữ ở bề mặt mới; nửa kích thước của WID-TS-06/07 do ALB-T1-14 đo thật (ĐÍNH CHÍNH theo verdict 8233699609, điểm chặn 1: bản đầu của mục này ghi ALB-T1-19 — đó là ca bố cục, không phải ca đo; mã đo đúng là ALB-T1-14 như hàng WID-TS-06 trong classification; điểm này là nit 4(a) của verdict 8228899771, bị sót ở vòng sửa theo verdict đó), nửa guideline + tương phản kê vào danh sách còn thiếu ở cuối mục vòng trong classification, không ghi như đã thay. **(4) UI31-T1-12/13 — ĐÃ BỔ SUNG MỤC RIÊNG** cho `completion_masterpiece_test.dart` (nửa completion đứng, nửa Shelf-tile gỡ cùng Shelf); số file classification bao quát 11 → 12. **Test đổi:** hai ca ALB-T1-08 trùng thân (thân giống hệt nhau, màn chọn chế độ không nhận cờ đã-giải) gộp thành MỘT ca mang cả hai trạng thái; thêm 2 ca ALB-T1-06 (tranh đã giải còn save KHÔNG mang dấu mảnh gỗ; Masterpiece đang dở T6 CÓ dấu) — mutant kiểm tại máy: bỏ `!card.solved` thì ca đầu đỏ, loại Masterpiece khỏi điều kiện dấu thì ca sau đỏ; gắn khai báo ALB-T1-20…26 cho các ca đã có (luân phiên, hiệu ứng mở màn, mảnh bay, bố cục cạnh, biển phông, tên panel, render thật của Home). **Cổng:** `tool/check_e_step.sh` bước ALBUM-1 nới dải 01…26 + thêm 7 file test chứa các ca mới vào tập ghim (cả 7 đều trong tests.lock, không ca skip); chạy tay với file contract lấy từ nhánh contract: OK; mutant gỡ tiền tố ALB-T1-26 làm cổng đỏ đúng ID đó. ci.yml chưa thêm dòng ALBUM-1: cổng đòi `harness/contracts/ALBUM-1.md` có trong cây — file đó vào main cùng PR #211, dòng ci.yml thuộc vòng cập nhật sau #211 theo đúng quy trình ci.yml. **Code:** `hero_painting_image.dart` — `didUpdateWidget` nay dispose ảnh clone cũ khi đổi tranh (trước bỏ không dispose, trái kỷ luật của chính lớp ở mọi đường khác); gỡ lớp `PuzzleTile` (0 tham chiếu Dart ngoài định nghĩa của nó; hai seal riêng của nó đi cùng; import `puzzle_progress.dart` mồ côi gỡ theo; doc của `puzzle_select_screen.dart` viết lại) — phần còn lại của `puzzle_tile.dart` (shelfDecodeWidth, AdaptiveThumbImage, ShelfLockDisc) vẫn có code sống đọc. **Ghi nhận kèm căn cứ, không sửa:** Reduce Motion đọc tại lúc vũ trang/lúc bấm (không contract nào ghim đổi cài đặt giữa phiên); đường "Next painting" ở app.dart (đọc lại: `_openNextPainting` đọc `_wallSession` tại lúc gọi, `_openPuzzleFromWall` kiểm lại `session.alive`/`context.mounted` sau mọi await, nhả `_navInFlight` ở mọi đường ra — ĐÍNH CHÍNH theo verdict 8222260268, điểm chặn 1: kết luận 'không dựng được interleaving làm mất bước' ở bản đầu của mục này là SAI — interleaving đứng ở `onThemeChanged`: tường báo LẠI cùng phòng khi dựng lại sau chuyến 'Next painting' làm phiên chết trong lúc đáp án entitlement còn chậm, tranh đã bấm không bao giờ mở; vòng sửa theo 8222260268 đã sửa code (chỉ xoay phiên khi phòng thật sự đổi, ghi nhớ phòng vẫn ghi ở mọi lần báo) và thêm ca ghim có kiểm mutant, xem mục của vòng đó); `nextLevelLocked` (test khóa của bước khác assert nó — gỡ phải đổi test khóa của bước khác); `AssetSuggestedProgressProvider`/`computeSuggestedPrint` (contract UI-5/SHELF-VIS còn nêu là nhà của luật gợi ý Desk, file dùng chung); `MyApp.themeProvider` (seam không code lib nào đọc, test bước khác truyền override vào); tệp OFL Berkshire Swash đã rà — văn bản giấy phép bên thứ ba, OFL đòi giữ nguyên văn, không phải dữ liệu cá nhân. **Chữ:** sửa các dẫn sai ở classification (dòng UI4-T1-09, đoạn folio, SHV-T1-02, SHV-T1-08 "untouched" → adapted, UI1-OVF-06 320dp → bề mặt §4 từ 360×740, hàng hoàn nguyên 8198147952 dẫn contract theo mục §1/§2.5 thay vì số dòng, ghi chú pixel tia 15% — khung sáng che tia chứ không phải "ngoài nón"); bổ sung hàng MENU-T1-02 và MENU-T1-06; gắn nhãn chat còn thiếu trong chính file này (mục 8175943450 hai chỗ, nhãn chỉ đạo ở hai mục 8198147952/8201228560) và sửa đuôi mục 8207694370 (head `cd933f0` đã push, CI 5/5); mô tả PR đồng bộ lại (dòng Home, đủ 15 file test mới, nhãn chat ở dòng huy hiệu 19/25, mục 1b cuối viết lại theo hiện trạng code). **Rà soát trước khi nhờ soát lại (chỉ đạo của chủ dự án trong chat điều phối — chưa phải §0):** (1) FULL suite trọn vẹn tại máy ở head mới: **2.805 ca, TẤT CẢ ĐẠT** (7 cụm: 384 + 202 + 149 + 1.277 + 33 + 547 + 213; baseline 2.804, delta −1 gộp ca trùng + 2 ca ALB-T1-06 mới = đúng 2.805; log thô trọn ở thư mục bằng chứng ngoài repo `testlogs/r8213672357/` — không ca đỏ nên không cần lọc log); (2) tự rà toàn bộ diff đối chiếu từng mục verdict + đính chính dải 01…26 (lib + test + tài liệu + cổng, đọc lại từng hunk); (3) mutant: 2 ca ALB-T1-06 mới đỏ đúng trên 2 mutant của điều kiện dấu (ở trên), cổng ALBUM-1 đỏ đúng ALB-T1-26 khi gỡ tiền tố, ca gộp ALB-T1-08 giữ xanh trên code mới và thân ca là thân đã khóa của một trong hai ca cũ; (4) golden: KHÔNG golden nào đổi (git status sạch ở thư mục golden); tests.lock khóa lại 192 mục (đúng 8 file test đổi hash) + verify bằng tool/verify_tests_lock.sh trên cây sạch (worktree mới áp patch): OK. Analyze sạch toàn dự án.
- ALBUM-1 contract vòng sửa ngắn xử lý nit 14 của verdict 8220664426 theo quyết của chủ dự án (chat ngày 31/12/2026, chưa phải §0): **BỎ — tên bên dựng bản nháp trong thông điệp commit `0d5debd` thuộc nhóm bị cấm chép vào thông điệp squash**; danh sách commit cấm chép tăng từ tám lên chín (hai commit có tên model AI `5993cbc`, `4aabc50`; sáu commit có tên người `766690d`, `63e3593`, `9831367`, `ded722a`, `617c1cc`, `291e108`; thêm `0d5debd`). Đã cập nhật: dòng điều kiện squash ở §8 của contract (danh sách chín commit + ghi nhận quyết ở ghi chú kèm dòng), khối trạng thái và §8 bước 1 của contract (đính chính tại chỗ ở các câu nit 14 và các chỗ đếm tám commit), mục vòng sửa 16 và mục vòng sửa 17 của progress (ghi chú danh sách nay là chín commit; câu nit 14 ghi quyết đóng). Nit 14 ĐÓNG. Head vòng này GIỮ chờ điều phối soát trước cùng head `28741bd` (theo quy trình mới). Chưa viết test/feat trong PR #211 này; PR này vẫn chỉ là contract.
- ALBUM-1 contract vòng sửa 18 theo verdict soát CHỈNH 8225282693 (31/12/2026; 2 điểm chặn + 16 nit; nit 5 thuộc điều phối — đã có ghi nhận ở comment 8225496152; nit 15 đính chính ở tổng kết vòng; nit 16 không sửa theo quyết đã ghi ở 8216543297 mục 4): (1) **Phần còn thiếu của ALB-T1-27/28** (điểm chặn 1): đối chiếu test thật ở head `40589ad` của #212 (bản đã cam kết tương ứng cây local `f4402bb` — cây đang có thay đổi chưa cam kết của vòng sửa #212 chạy song song nên chỉ đọc bản đã cam kết): `home_hero_test.dart` có hai khai báo "guardrail 1" và hai khai báo "guardrail 2" (bốn ca) nhưng không fixture nào dựng Home chỉ có save của tranh khóa đang dở T10 (`gallery_wall_test.dart` đã có fixture T10 nhưng ca đó đo ô trên tường); `gallery_theme_bar_test.dart` chỉ dựng `PaperFoxTokens.light`, các bề ngang 390×844, 360×740, 740×360, 800×1280, không ca nào đo huy hiệu 19/25 hay trạng thái chưa mua/đã mua riêng. Khối trạng thái và §8 bước 2 nay ghi giống nhau: ca 27 thiếu gắn ID và fixture T10-Swap; ca 28 thiếu gắn ID, nền tối, huy hiệu 19/25, hai trạng thái chưa mua và đã mua đo riêng, và số đo ở bề ngang 375. (2) **ALB-T1-22** (điểm chặn 2): vế Reduce Motion ghi riêng từng đường — Continue mở ván ngay, Play mở màn chọn chế độ ngay, cả hai không bay; kiểm `home_flight_test.dart` ở bản đã cam kết: ca "Reduce Motion opens the game at once, with no flight" chỉ bấm Continue, vế Play với Reduce Motion chưa có ca — đã kê vào phần ca còn thiếu ở khối trạng thái, §5.1 và §8 bước 2. **Nhóm nit:** danh sách ca còn thiếu kê đủ T8, T5, T9 của ALB-T1-06 (ở `40589ad` mới có ca đã giải còn save ở dòng T3 và ca Masterpiece T6 đang dở) và ca Continue của Masterpiece trên Home của ALB-T1-18 (mới có ca đơn vị ghim `computeContinueCard`), bỏ chữ "đúng hai fixture của ca đó" ở khối trạng thái, §5.1, §8 bước 2 và đính chính tại chỗ ở mục vòng sửa 17 này (nit 1); trạng thái #212 thêm verdict 8222260268 CHỈNH trên `40589ad` ở khối trạng thái và mô tả PR (nit 2); ghi chú đính chính ở §8 bước 1 sửa "chữ của vòng sửa 8" thành "vòng sửa 7" (cụm chữ đếm 0 ở `0d5debd`, 5 lần ở `291e108`) (nit 3); câu khớp byte 100% với `f4402bb` và số 2.805 ca sửa thành lời báo của phòng build ở khối trạng thái, §5.1, §8 bước 2, mô tả PR và đính chính tại chỗ ở mục vòng sửa 17 này (nit 4); dẫn comment 8225496152 cho quyết `0d5debd` và lượt soát trước trên head `5d1c05f` ở khối trạng thái, §8 bước 1, dòng điều kiện squash ở §8, mục vòng sửa 17 này và mô tả PR (nit 5 — ghi nhận do điều phối đăng); ALB-T1-22 và §8 bước 1b ghi rõ việc 5 của 8166379728 ghi "Bấm Continue hoặc Play (hay chạm tranh)" và "0,3 s sau mới mở ván" — cách ghi cũ của contract chép đúng việc 5, bản #212 khác chữ đó ở đường Play (nit 6); ALB-T1-28 (a) bốn chỗ: máy tính bảng ngang ghi luật k = min(1,6; max(1; H/620)) của code `_themeBar` kèm "chưa đo" (bỏ câu "không suy từ số dọc"); thêm "ở điện thoại" cho cỡ số La Mã 31/27; số 12,38 ở 375 ghi rõ là số tính theo phép min, chưa đo (số 11,88 ở 360 là số đo); tên ca "tablet portrait scales by k" thêm dấu "…" và ghi rõ tên ca ghi 50.6 trong khi assert ghim 50,7 (nit 7); §6 thêm điểm đường Play của ALB-T1-22 vào danh sách chờ chốt không mang mã, "cả tám" thành "cả chín" (nit 8); hai ghi chú đính chính ở khối trạng thái và ghi chú "chật nhất" ở mục vòng sửa 14 này sửa nhãn nguồn: vòng sửa 16 theo verdict 8218605240, nội dung đính chính theo 8216880785 (nit 9); §8 dòng điều kiện squash và mô tả PR ghi hai commit có tên bên dựng bản nháp — `0d5debd` và `ded722a` (nit 10); mô tả PR sửa đoạn "Vòng hiện tại" (tổng kết vòng sửa 17 đã đăng ở 8223363875) (nit 11); mô tả PR, câu cuối gạch `ALBUM-1.md`: ghi trừ các luật mang nhãn "§0 nói rõ" dẫn §0 8101697022 (nit 12); §2.5 sửa dẫn câu thẻ Continue của Masterpiece: luật Home ở §1 mục 5 và ALB-T1-18 thay SHELF-VIS-1 §2.3 (nit 13); §1 mục 1 và đoạn ĐÍNH CHÍNH PHẠM VI chép đúng chữ 8116139294 như §7 X2: "chỉ thay phần ngăn tile, giữ theme_select" (nit 14). Chưa viết test/feat trong PR #211 này; PR này vẫn chỉ là contract. Head vòng này GIỮ chờ điều phối soát trước theo quy trình mới.
- ALBUM-1 contract vòng sửa 19 theo verdict soát CHỈNH 8228291922 (31/12/2026; 2 điểm chặn + 14 nit): (1) **Số ca guardrail** (điểm chặn 1): `home_hero_test.dart` ở #212 có hai khai báo "guardrail 1" và hai khai báo "guardrail 2" — bốn ca, không phải hai và ba; đã sửa tại chỗ ở mục vòng sửa 18 trên đây và kê đúng ở tổng kết vòng này. Hai guardrail là hai luật — câu "ALB-T1-27 thiếu gắn ID cho hai ca guardrail" nay ghi rõ điều đó ở khối trạng thái, §8 bước 2 và ngay ở ALB-T1-27. (2) **Mô tả PR còn câu "chưa đăng tổng kết lên issue #2"** (điểm chặn 2): tổng kết vòng sửa 18 đã đăng ở comment 8227076047 nên câu đó sai trạng thái — mô tả PR đã sửa theo trạng thái hiện tại; đính chính Tự kiểm 4 của comment 8227076047 ở tổng kết vòng này. **Nhóm nit:** mốc #212 đổi sang head remote `7bb94e8` ở mọi chỗ nói head hiện tại của #212 trong contract và mô tả PR, và đếm lại toàn bộ danh sách ca còn thiếu trên cây #212 ở head đó (cây local tương ứng `017e020` — khớp byte với head remote theo báo cáo của phòng build ở tổng kết 8227752649; CI 5/5, suite 2.811 ca đạt, tests.lock 192 mục): ALB-T1-06 đủ ca — ba vế đã giải còn save ở T8, T5, T9 đã có ca ở vòng sửa của #212 cho verdict 8222260268; ca Continue của Masterpiece trên Home của ALB-T1-18 đã có (ca mang ID ALB-T1-18 trong `home_continue_test.dart`); danh sách còn thiếu nay kê thêm ba fixture của định nghĩa "tranh được Continue chọn" ở ALB-T1-18 — fixture (iii) chưa có ca nào; fixture (i) và (ii) mới có ca đơn vị UI4-T1-01 và UI4-T1-02, chưa có ca dựng Home hay tường cho hai fixture đó (nit 1) **(ĐÍNH CHÍNH ở vòng sửa 20 theo verdict 8230598325: câu “chưa có ca dựng Home hay tường” chưa đúng — fixture (ii) đã có ca dựng tường ở `gallery_wall_test.dart` (fixture T10, ca “T10 through the real provider”) nhưng ca đó chỉ đo ô trên tường; chữ đúng là chưa có ca dựng Home và chưa có ca đo chủ đề đầu tiên của tường)**; số đo ở máy tính bảng ngang vào phần còn thiếu của ALB-T1-28 (nit 2); phần chưa đo của ALB-T1-23 và ALB-T1-26 kê rõ ở khối trạng thái, §5.1 và §8 bước 2, và mục vòng sửa 17 trên đây gắn đính chính tại chỗ (nit 3); cách ghi fixture T10 sửa thành "chưa fixture dựng Home nào" (nit 4 — `gallery_wall_test.dart` đã có fixture T10, ca đó đo ô trên tường); §6 gọi tên từng điểm của nhóm bốn điểm bổ sung ở vòng sửa 15 (nit 5); điểm chờ chốt đường Play thêm vế Reduce Motion ở ALB-T1-22, §6 và §8 bước 1b (nit 6); ALB-T1-28 (a) ghi rõ bộ cỡ gốc của máy tính bảng (số La Mã 31, ô 78, tên phòng 12,5) nhân k một lần — ở 1280×800 số La Mã ≈ 40,0, số tính theo code chưa đo (nit 7); khối trạng thái sửa câu "vài việc code thật nhỏ" về verdict 8222260268 thành đúng số và tính chất — 10 điểm chặn, điểm chặn 1 là lỗi logic thật (nit 8); ghi chú đính chính ở mục vòng sửa 17 sửa trích thành "mang đúng hai fixture" (nit 9); mô tả PR thêm số verdict 8220664426 cho nit 14 (nit 10), thêm câu về chín điểm chờ chốt không mang mã và câu về phạm vi Home ở §1 mục 5 (nit 11), tách nguồn số 53% (§0 điểm 2, comment 8101697022) khỏi cách ghép 40% + .22 còn chờ chốt ở §8 bước 1b (nit 12); ba lời kê của comment 8227076047 ("kê đủ phần thiếu thật", "nit 1–14 xử lý xong", "khớp test thật") đính chính ở tổng kết vòng này, không sửa tệp (nit 13). Bảy mục của danh sách “Still missing” trong bảng phân loại #212 (ca meetsGuideline trên tường và Home-có-tranh; tương phản chữ trên tường và panel/hero của Home; tương phản đĩa khóa; node semantics gộp của thẻ Continue; nhãn "Loading" của tường; nút Try again nạp lại; chữ "masterpiece" trong nhãn hero của Home) đứng ở bảng phân loại của #212 như phần chưa thay của các ca bề mặt cũ **(ĐÍNH CHÍNH ở vòng sửa 20 theo verdict 8230598325: bảy mục này là danh sách “Still missing” của bảng, không phải toàn bộ phần NOT-REPLACED của bảng — hàng SHV-T1-11 còn một vế NOT-REPLACED nữa là mặt 320×568, không nằm trong bảy mục này; bảy mục chỉ gồm vế guideline của SHV-T1-11)** — không thuộc danh sách ca ALB-T1 của contract này, vòng này không đổi. Chưa viết test/feat trong PR #211 này; PR này vẫn chỉ là contract. Head vòng này GIỮ chờ điều phối soát trước theo quy trình mới.
- ALBUM-1 contract vòng sửa 20 theo verdict soát CHỈNH 8230598325 (31/12/2026; 3 điểm chặn + 6 nit): (1) **Mô tả PR còn câu nói tổng kết vòng 19 chưa đăng** (điểm chặn 1): comment 8229587139 đã đăng tổng kết vòng sửa 19 nên câu "tổng kết vòng sửa 19 chưa đăng lên issue #2" trong mô tả PR là sai trạng thái — mô tả PR sửa theo trạng thái hiện tại và bỏ hẳn câu đã đăng/chưa đăng (chỉ sửa mô tả, không đổi head cho riêng điểm này). (2) **§6 gọi sai số và nội dung bốn điểm bổ sung ở vòng 15** (điểm chặn 2): đối chiếu mục vòng sửa 15 trên đây (nit 7 của verdict 8216880785) — bốn điểm là "No. N", hệ số .36, cách ghép 40% + .22, đĩa chỉ hiện trong lượt sáng; §6 đã sửa: tách cách ghép và đĩa thành hai điểm riêng trong danh sách chín điểm, và ghi rõ dòng header "Includes 1 Masterpiece" không thuộc bốn điểm này (nó có sẵn trong danh sách từ trước vòng sửa 15), điểm đường Play bổ sung ở vòng sửa 18 cũng không thuộc bốn điểm này. (3) **Ca Continue của Masterpiece ở #212 và vế pill** (điểm chặn 3): khối trạng thái nay ghi rõ ca `ALB-T1-18 a Masterpiece Continue card on Home` ở `home_continue_test.dart` của #212 (head `7bb94e8`) hiện đang ghim VẮNG pill (tên ca ghi "no pill", assert `find.text('Masterpiece')` vắng) — điều đó đi trước điểm chờ chốt ở §8 bước 1b và khác ALB-T1-18 (vế pill KHÔNG ghim ở ca này); vế pill không tính vào phần đã có; §5.1 và §8 bước 2 gắn cùng lưu ý ngắn. Vòng sửa của #212 cho verdict 8228899771 (điểm chặn 7 của verdict đó) đang bỏ assert vắng pill và sửa tên ca — contract sửa lại câu này sau khi #212 có head mới. **(ĐÍNH CHÍNH ở vòng sửa ngắn ngay sau vòng sửa 20 theo ý kiến soát trước của điều phối: #212 đã có head mới `8abb1fa` — ca ALB-T1-18 ở head đó KHÔNG còn ghim vắng pill: vòng sửa của #212 cho verdict 8228899771 (điểm chặn 7) đã gỡ assert vắng pill và sửa tên ca, thân ca ghi rõ pill KHÔNG ghim ở ca này, khớp ALB-T1-18; câu pill ở khối trạng thái, §5.1 và §8 bước 2 của contract đã sửa lại thành trạng thái ở `8abb1fa` ngay ở vòng sửa ngắn đó, không giữ câu hẹn trên đây; vế pill vẫn là điểm chờ chốt ở §8 bước 1b của chủ dự án, không tính vào phần đã có.)** **Nhóm nit:** trạng thái #212 ở khối trạng thái ghi thêm verdict 8228899771 trên head `7bb94e8` là CHỈNH (7 điểm chặn) thay chữ "đang chờ soát lại", và vòng sửa cho verdict đó đang làm ở #212, remote chưa có head mới hơn `7bb94e8` (nit 1); ghi chú ở ALB-T1-14 ghi thêm trạng thái ở `7bb94e8` — hai chú thích số cũ trong `gallery_wall_test.dart` đã được viết lại, việc dọn đã xong (nit 2 — kiểm trên cây #212 ở `7bb94e8`: chú thích 343×324 nay ghi rõ vùng lưới thật ở 375×667 là 343×420); câu fixture (i)/(ii) của ALB-T1-18 sửa ở khối trạng thái, §5.1, §8 bước 2 và đính chính tại chỗ ở mục vòng sửa 19 trên đây (nit 3 — fixture (ii) đã có ca dựng tường ở `gallery_wall_test.dart` (fixture T10, ca "T10 through the real provider") chỉ đo ô trên tường; chưa có ca dựng Home và chưa có ca đo chủ đề đầu tiên của tường); ghi chú ở ALB-T1-28 (a) chép đủ trích "bộ cỡ dọc của máy tính bảng nhân k" của vòng sửa 18 (nit 4 — kiểm ở head vòng sửa 18: chữ gốc là "bộ cỡ dọc của máy tính bảng nhân k = min(1,6; …)"); mục vòng sửa 19 trên đây gắn đính chính tại chỗ cho câu "Bảy mục NOT-REPLACED" (nit 5 — bảy mục là danh sách "Still missing" của bảng phân loại #212; hàng SHV-T1-11 còn vế NOT-REPLACED là mặt 320×568 nằm ngoài bảy mục đó); nit 6 đối chiếu từng dòng trên cây thật trước khi sửa: phạm vi chưa đo của ALB-T1-23 (ca ở `home_landscape_geometry_test.dart` đo hình học ngang thấp + bản tối, không có assert so trực tiếp hai chiều — câu contract khớp) và ALB-T1-26 (ca real-render ở `gallery_wall_real_render_test.dart` chạy mọi bề mặt §4 và chữ 200% chỉ ở hai bề mặt ngang thấp 856×384/740×360; vế đứng dọc ở 200% do `home_title_fit_test.dart` giữ ở 390×844 và 360×740 — câu contract khớp); hàng T4 của ma trận §3 khớp §2.1/§2.3 (tối 40% + .22 ≈ 53% theo §0 điểm 2; đĩa chỉ hiện trong lượt sáng; nằm yên không dấu; semantics "Tên thật + locked"; bấm Store) **(ĐÍNH CHÍNH tại chỗ ở vòng sửa 22 theo verdict 8235824535 (nit 7): mức khoảng 53% ở câu này dẫn §0 điểm 2; cách ghép 40% + .22 không phải của §0 — §0 không nêu hệ số .22 hay cách ghép (contract §2.1) — và còn chờ chốt ở §8 bước 1b.)**; dẫn chạy vòng progress ↔ contract về "mang đúng hai fixture" khớp nhau (mục vòng sửa 17 có chữ đó kèm đính chính của vòng sửa 18; khối trạng thái và §8 bước 1 của contract dẫn đúng) — không thấy lệch, không sửa ở nit 6. Chưa viết test/feat trong PR #211 này; PR này vẫn chỉ là contract. Head vòng này GIỮ chờ điều phối soát trước theo quy trình mới. **(ĐÍNH CHÍNH ở vòng sửa 21 theo verdict 8234012609: các câu ở mục này nói vòng sửa cho verdict 8228899771 đang làm ở #212 và remote chưa có head mới hơn `7bb94e8` là trạng thái ở thời điểm vòng sửa 20; #212 đã có head `8abb1fa` — vòng sửa cho verdict 8228899771 đã xong ở head đó — và verdict 8233699609 trên `8abb1fa` là CHỈNH (8 điểm chặn), vòng sửa cho verdict đó đang làm ở #212; xem mục vòng sửa 21.)**
- ALBUM-1 contract vòng sửa ngắn ngay sau vòng sửa 20 theo ý kiến soát trước của điều phối (trên head `6735866`): **sửa ngay câu pill, không giữ câu hẹn** — ở head hiện tại `8abb1fa` của #212, ca `ALB-T1-18 a Masterpiece Continue card on Home` ở `home_continue_test.dart` KHÔNG còn ghim vắng pill: vòng sửa của #212 cho verdict 8228899771 (điểm chặn 7 của verdict đó) đã gỡ assert `find.text('Masterpiece')` vắng và bỏ chữ "no pill" khỏi tên ca, thân ca ghi rõ pill KHÔNG ghim ở ca này — kiểm trực tiếp trên tệp ở head `8abb1faaf197499aaf9ecdfe1b0ae770e6bc3e8b` (đọc qua connector): tên ca không còn chữ "no pill", thân ca có chú thích "The pill is NOT pinned by this case", và `find.text('Masterpiece')` đếm 0 lần trong tệp; khớp ALB-T1-18. Vế pill vẫn là điểm chờ chốt ở §8 bước 1b của chủ dự án, không tính vào phần đã có. Đã sửa: câu pill ở khối trạng thái của contract (viết lại thành trạng thái ở `8abb1fa`, kèm ghi chú nguồn gốc câu), lưu ý ngắn ở §5.1 và §8 bước 2 của contract (cùng nội dung, dẫn về khối trạng thái), và mục (3) của mục vòng sửa 20 trên đây (gắn đính chính tại chỗ). Các câu tóm tắt của vòng sửa 20 ở đầu khối trạng thái và ở §8 bước 1 giữ nguyên như ghi chép lịch sử của vòng sửa 20; ở đầu cả hai chỗ đã thêm đoạn vòng sửa ngắn này lên trước. Rà các chỗ còn lại nhắc pill trong contract: §4 (định nghĩa ALB-T1-18 — vế pill KHÔNG ghim ở ca này, giữ nguyên), §7 và §8 bước 1b (pill trên thẻ Continue ở Home là điểm chờ chốt — giữ nguyên), và các chỗ về pill của ô Masterpiece trên tường ở §2.4/§3/§7 (quyết đã đóng ở vòng sửa 6 — không liên quan ca này, giữ nguyên); các chỗ đó nói về bản #212 đã dựng không có pill trên thẻ (sự thật về bản dựng, vẫn đúng ở `8abb1fa`), không phải về assert của ca. Head vòng này GIỮ chờ điều phối kiểm nhanh đúng hai chỗ chính (câu pill ở khối trạng thái của contract và mục vòng sửa 20 trên đây của progress) theo quy trình soát trước. Chưa viết test/feat trong PR #211 này; PR này vẫn chỉ là contract.

- ALBUM-1 contract vòng sửa 21 theo verdict soát CHỈNH 8234012609 (31/12/2026; 2 điểm chặn + 8 nit): (1) **Contract ghi hai head hiện tại khác nhau cho #212** (điểm chặn 1): khối trạng thái còn câu “remote chưa có head mới hơn `7bb94e8`” ở đoạn verdict 8228899771 trong khi đoạn pill đã ghi “ở head hiện tại `8abb1fa`” — nay các dòng gọi `7bb94e8` là hiện tại ở khối trạng thái, §5.1, §8 bước 2 và các chỗ “head hiện tại” ở §0, §1, §2 đổi sang `8abb1fa` kèm đếm lại tên ca trên cây #212 ở head đó (cây local tương ứng `ee1dfac` theo báo cáo của phòng build; suite 2.813 ca và tests.lock 192 mục theo báo cáo của phòng build; đếm trên cây local tương ứng: tệp `gallery_wall_test.dart` có 53 khai báo ca); chỗ giữ `7bb94e8` ghi rõ là mốc lúc đếm của vòng sửa 19; đếm lại cho thấy phần còn thiếu không đổi, chỉ thêm hai ca: ca nhãn năm phòng ở `gallery_theme_bar_test.dart` (WID-TS-01, không mang ID ALB-T1 nên không kê ở contract) và ca T7 của ALB-T1-06 (Masterpiece khóa, chưa giải, còn save) ở vòng sửa của #212 cho verdict 8228899771 tại head `8abb1fa` — ghi ở khối trạng thái, §5.1 và §8 bước 2; ghi kết luận của verdict 8233699609 cho head `8abb1fa` (CHỈNH — 8 điểm chặn) ở đoạn verdict 8228899771 của khối trạng thái, và vòng sửa cho verdict đó đang làm ở #212 (ở thời điểm vòng này, remote chưa có head mới hơn `8abb1fa`); mục vòng sửa 20 trên đây gắn đính chính tại chỗ cho các câu trạng thái head đã cũ của vòng đó. (2) **Mô tả PR còn câu trạng thái quy trình** (điểm chặn 2 — chỉ sửa mô tả PR): bỏ câu “đang giữ chờ điều phối kiểm nhanh đúng hai chỗ chính” khỏi đoạn “Vòng hiện tại” của mô tả PR — mô tả PR không còn câu nói head đang chờ kiểm hay đã qua lượt kiểm. **Nhóm nit:** (nit 1) tên người và từ chỉ lời đồng ý trong chữ có sẵn của contract và progress giữ nguyên theo quyết của chủ dự án — ghi rõ ở khối trạng thái và §8 bước 1: chỉ dòng mới ghi theo vai, việc dọn tên làm ở PR riêng sau khi #211 và #212 gộp; các dòng mới của vòng này ghi theo vai. (nit 2) comment 8233098952 kê mô tả PR có câu “đang giữ chờ điều phối soát trước”, chữ thật của mô tả PR là “đang giữ chờ điều phối kiểm nhanh” — đính chính ở tổng kết vòng này. (nit 3) bỏ năm câu trạng thái “chưa đăng tổng kết lên issue #2” đã cũ ở đuôi các mục vòng sửa 17, vòng sửa ngắn nit 14, vòng sửa 18, vòng sửa 19 và vòng sửa ngắn sau vòng sửa 20 (câu trích nguyên văn mô tả PR ở mục vòng sửa 19 giữ nguyên vì là trích dẫn); mục này không viết câu kiểu đó. (nit 4) trích verdict 8230598325 ở khối trạng thái và §8 bước 1 chép đủ chữ “tổng kết vòng sửa 19 chưa đăng lên issue #2” thay cụm rút gọn “chưa đăng tổng kết”. (nit 5) hàng T4 của ma trận §3 sửa cách dẫn: mức ~53% là §0 điểm 2; cách ghép 40% + .22 là số của bản nháp, còn chờ chốt ở §8 bước 1b (điểm này vốn đã nằm trong danh sách chờ chốt ở bước 1b) — bỏ cách dẫn gán cả cách ghép cho §0 điểm 2, khớp §2.1. (nit 6) mô tả PR thêm sha256 của progress cạnh sha256 của contract. (nit 7) bỏ chữ “này” sau mã head `7bb94e8` ở contract (câu “đã có ở head `7bb94e8` này” ở khối trạng thái) và ở mô tả PR (sau cả `7bb94e8` và `8abb1fa`). (nit 8) e-mail git ở cây build này đã đặt là dạng noreply — kiểm trực tiếp ở cây: cấu hình git của cây mang địa chỉ noreply của tài khoản GitHub và các commit local của các vòng gần đây đều mang e-mail đó; các commit trên remote mang e-mail không phải noreply là commit do kênh đẩy tạo trên remote, không phải do cấu hình git ở máy build — vòng này không viết lại lịch sử commit, chỉ ghi nhận. Chưa viết test/feat trong PR #211 này; PR này vẫn chỉ là contract.
- ALBUM-1 contract vòng sửa 22 theo verdict OK 8235824535 (31/12/2026; 0 điểm chặn + 8 nit) — quyết của chủ dự án: sửa nit 3–7 trước, head mới, soát xác nhận rồi mới ký §0: (nit 3) mục vòng sửa 21 trên đây sửa câu đếm ca của #212: head `8abb1fa` thêm hai ca — ca nhãn năm phòng ở `gallery_theme_bar_test.dart` (WID-TS-01, không mang ID ALB-T1 nên không kê ở contract) và ca T7 của ALB-T1-06 — thay câu “chỉ thêm một vế đã có”. (nit 4) số khai báo ca của tệp `home_hero_test.dart` sửa thành sáu khai báo ca, bốn là guardrail ở khối trạng thái, §8 bước 2 và mục ALB-T1-27 ở §4 của contract (đếm lại trên cây #212 ở head `8abb1fa`: 5 `testWidgets` + 1 `test`, bốn ca mang tên guardrail — hai “guardrail 1” và hai “guardrail 2”; verdict nêu hai chỗ đầu, câu ở §4 ghi cùng số sai “bốn khai báo ca trong tệp” nên sửa cùng vòng này). (nit 5) các danh sách mục đã đổi khi đổi mốc head của #212 bổ sung §0 ở khối trạng thái, §8 bước 1 của contract và mục vòng sửa 21 trên đây. (nit 6) bỏ câu trạng thái quy trình ở cuối mục vòng sửa 21 trên đây (câu nói head giữ chờ lượt kiểm của điều phối) và câu tương ứng ở cuối đoạn về #212 của mô tả PR (câu nói dừng ở contract chờ lượt soát) — hai câu sẽ cũ ngay khi verdict này đăng. (nit 7) mục vòng sửa 20 trên đây gắn đính chính tại chỗ ở câu hàng T4: mức khoảng 53% dẫn §0 điểm 2; cách ghép 40% + .22 không phải của §0 và còn chờ chốt ở §8 bước 1b. **Không xử lý ở vòng này:** nit 1 (từ chỉ lời đồng ý trong chữ có sẵn của contract và progress — đã có quyết của chủ dự án (chat ngày 31/12/2026): từ chỉ lời đồng ý trong chữ có sẵn giữ nguyên như tên người, dọn ở PR riêng sau khi #211 gộp), nit 2 (e-mail tác giả commit — đã có quyết của chủ dự án ở mục E (chat ngày 31/12/2026; ghi nhận A–E ở comment 8237468793 trên issue #2): giữ nguyên lịch sử hiện tại, không viết lại; các PR sau phòng build đẩy bằng git qua PC để commit mang e-mail dạng noreply), nit 8 (đề nghị giữ mốc head đầy đủ chỉ ở khối trạng thái — chỉ là đề nghị, không phải lỗi). Chưa viết test/feat trong PR #211 này; PR này vẫn chỉ là contract.


- ALBUM-1 contract vòng sửa ngắn ngay sau vòng sửa 22 theo ý kiến soát trước của điều phối: sửa câu nit 1 đã cũ — nit 1 (từ chỉ lời đồng ý trong chữ có sẵn) nay đã có quyết của chủ dự án (chat ngày 31/12/2026): giữ nguyên như tên người, dọn ở PR riêng sau khi #211 gộp — sửa tại chỗ ở khối trạng thái và §8 bước 1 của contract và ở mục vòng sửa 22 trên đây; nit 2 (e-mail tác giả commit) giữ nguyên chờ quyết riêng của chủ dự án, không đổi. Chưa viết test/feat trong PR #211 này; PR này vẫn chỉ là contract.


- ALBUM-1 contract vòng sửa ngắn thứ hai ngay sau vòng sửa 22 theo phán quyết kiểm nhanh của điều phối: sửa câu nit 2 đã cũ — nit 2 (e-mail tác giả commit) nay đã có quyết của chủ dự án ở mục E (chat ngày 31/12/2026; ghi nhận A–E ở comment 8237468793 trên issue #2): giữ nguyên lịch sử hiện tại, không viết lại; các PR sau phòng build đẩy bằng git qua PC để commit mang e-mail dạng noreply — sửa tại chỗ ở khối trạng thái và §8 bước 1 của contract và ở mục vòng sửa 22 trên đây; câu về nit 2 ở mục ghi của vòng sửa ngắn ngay trước (giữ nguyên chờ quyết riêng, không đổi) là ghi chép của vòng đó, giữ nguyên. Chưa viết test/feat trong PR #211 này; PR này vẫn chỉ là contract.

- ALBUM-1 contract vòng sửa ngắn thứ tư và thứ năm ngay sau vòng sửa 22 (chuỗi hai commit liền nhau theo lệnh của chủ dự án): **vòng sửa ngắn thứ tư** (theo phán quyết của điều phối): bỏ 9 chuỗi giờ dạng số còn lại ở phần ĐANG SỐNG — progress 1 chuỗi (mục vòng sửa ngắn ngay sau vòng sửa 22 trên đây) và contract 8 chuỗi (4 ở khối trạng thái, 4 ở §8 bước 1) — bỏ phần giờ, giữ phần ngày, đúng cách 3 chuỗi đã sửa ở vòng sửa ngắn thứ ba (chỉ sửa progress, theo kiểm nhanh 8238080924); 28 chuỗi giờ dạng số ở phần lịch sử có nhãn trước mục ALBUM-1 của progress này GIỮ NGUYÊN theo lệ không viết lại lịch sử; sau sửa phần đang sống còn 0 chuỗi giờ dạng số. **vòng sửa ngắn thứ năm** (bổ sung gói quyết 1b theo lệnh của chủ dự án): ghi nhận trọn gói 17 quyết 1b của chủ dự án (chat ngày 31/12/2026 — lời chat, CHƯA phải §0; chủ dự án sẽ đăng lời đồng ý chính thức trên issue #2 sau khi #211 soát OK) vào §8 bước 1b của contract — bước 1b không còn điểm chờ chốt. Bốn mục sửa chữ contract vì khác hoặc thêm so với chữ hiện hành: (mục 5) mọi tranh đã giải đều có dấu cáo, gồm cả T3 — sửa §2.4 (dòng T3 và ghi chú X8 (iii)), ma trận T3 ở §3, mục E7 và ca ALB-T1-06 (thêm assert dấu cáo ở T3 và mutant mất dấu cáo ở T3); (mục 11) sàn vùng chạm: không đặt sàn số — giữ 25 bức một màn hình, trọn ô tranh là vùng chạm, không chồng nhau, không khe chết, phòng build đo lại ở head mới và ghi số, chạm nhầm kiểm trên A23 và trong buổi thử §5.3 — sửa ca ALB-T1-14 (bỏ đề xuất sàn 48×48dp) và câu sàn ở đề xuất cửa sổ nhỏ của §4; (mục 14) ngưỡng buổi thử theo chữ chốt: "Chỉ cần một lần nhầm, ở bất kỳ người nào và ô nào, là sửa rồi thử lại. Không tính tỉ lệ. Trừ cặp ở mục 16." — sửa §5.3 (gạch mở đầu và gạch Ngưỡng) và §7 X7; (mục 16) không thêm dấu riêng cho T10, cặp T1 cạnh T10 vẫn đo và ghi số trong buổi thử nhưng không tính vào ngưỡng ở mục 14 vì chỉ gặp khi mất quyền mua — sửa §7 N3, trường hợp (iv) của §5.3 và ô dấu hiệu của ma trận T10. Mười ba mục còn lại (1, 2, 3, 4, 6, 7, 8, 9, 10, 12, 13, 15, 17) ghi nhận là quyết đã chốt khớp chữ và hướng hiện hành — trạng thái chờ chốt cũ ở §0, §1, §2.1, §2.2, §2.3, §2.5, §4, §5.1, §5.3, §6, §7 (X4, X5, X7, X8 (ii)–(iv), N2, N4), §8 bước 1b và §8 bước 2 sửa đồng bộ thành đã chốt ở gói 1b; ca ALB-T1-18 và ALB-T1-22 ghi kết quả chốt cho vế pill (mục 1: không pill, thêm assert vắng pill và mutant) và đường Play (mục 17: giữ như #212). Chưa viết test/feat trong PR #211 này; PR này vẫn chỉ là contract.

- ALBUM-1 contract vòng sửa ngắn thứ sáu ngay sau vòng sửa 22 (theo kiểm nhanh 8239640314 của điều phối trên head `4a5a01e`): đổi mọi chỗ gọi head `8abb1fa` của #212 là head hiện tại sang head `1f1cb62` ở contract (khối trạng thái, §0, §1, §2, §5.1, §8 bước 2) kèm đếm lại số khai báo ca bằng grep trên cây #212 ở head `1f1cb62` — số đếm không đổi: tệp `gallery_wall_test.dart` 39 ca testWidgets + 14 ca test = 53 ca; tệp `home_hero_test.dart` sáu khai báo ca, bốn là guardrail (hai ca "guardrail 1", hai ca "guardrail 2"); tests.lock 192 mục; assert vắng pill `find.text('Masterpiece')` vẫn vắng trong tệp `home_continue_test.dart`; các ID ALB-T1-01, 02, 07 và 13 vẫn chỉ có trong tên ca ghép, ALB-T1-13 chưa có ca độc lập, ALB-T1-27 và ALB-T1-28 chưa có ca nào; hai commit sau head `47be541` của #212 chỉ đổi progress của #212 nên cây `test/` không đổi. Các chỗ nhắc `8abb1fa` như mốc lịch sử (verdict trên head đó, ca T7 thêm tại head đó, việc vòng sửa 21 đã làm) giữ nguyên. Sửa cụm câu chính thức có từ chỉ lời đồng ý thành "câu lời đồng ý chính thức": cụm này do vòng sửa ngắn thứ năm thêm vào — rà trọn vòng 1b cho 6 chỗ trong tệp của PR (contract 5 chỗ: khối trạng thái, §8 bước 1, §8 bước 1b và hai chỗ ở §8 bước 2; progress 1 chỗ ở mục vòng sửa ngắn thứ tư và thứ năm ngay trên đây) và 2 chỗ trong mô tả PR; kiểm nhanh chỉ nêu 1 chỗ ở progress và 2 chỗ ở mô tả PR — phòng sửa cả 6 chỗ trong tệp vì là cùng một cụm mới của cùng vòng 1b. Rà chữ mới của vòng 1b: ngoài cụm này, các chữ chỉ lời đồng ý còn lại trong các dòng thêm đều là chữ cũ chép lại (các nhãn trạng thái cũ, đã bỏ) — không còn từ chỉ lời đồng ý mới nào khác. Tên người trong chữ có sẵn giữ nguyên theo ghi nhận 8216933694 mục 2.


- ALBUM-1 contract vòng sửa ngắn thứ bảy ngay sau vòng sửa 22 (theo verdict soát 8240372491 trên head `4a5a01e`; làm tiếp trên head `e8c29cf`): (điểm chặn 1) câu lịch sử ở khối trạng thái của contract về vòng sửa cho verdict 8233699609 sửa thành trạng thái đã có ở head `47be541` của #212 (tổng kết 8237015931); hai head sau đó của #212 chỉ đổi một dòng progress. (điểm chặn 2) dòng X8 (iii) sửa theo gói 1b mục 5: T3 trước đây không có dấu cáo — đã chốt mọi tranh đã giải đều có dấu cáo, gồm cả T3. (điểm chặn 3) các câu vế pill còn ghi là điểm chờ chốt ở khối trạng thái, ca ALB-T1-18, §5.1, §8 bước 2 của contract và mô tả PR sửa thành đã chốt ở gói 1b mục 1 (không pill). Bỏ chữ thừa trong cụm đăng lời đồng ý chính thức ở bốn chỗ của contract. Sửa mục vòng sửa ngắn thứ sáu trên đây: cụm trong ngoặc sau chữ chép lại thay bằng nhãn chung cho các nhãn trạng thái cũ đã bỏ, chữ trong dấu nháy ở câu các chữ còn lại thay bằng chữ chỉ lời đồng ý. (nit 6 — quyết mới của chủ dự án, chat ngày 31/12/2026, chưa phải §0) định nghĩa khe chết ở ca ALB-T1-14, §4 và gói 1b mục 11 của contract: khoảng cách thiết kế giữa các ô (10 dp ngang, 12 dp dọc theo code ở head `1f1cb62` của #212) là phần bố cục, không tính là khe chết; khe chết là vùng chết ngoài ý muốn ngoài khoảng cách thiết kế đó (phần thừa cuối hàng, vùng thuộc lưới mà không ô nào nhận, khoảng trống do làm tròn). Các nit còn lại của verdict sửa theo chuỗi đã cho: nit 1 (X3 — hệ số đã được chủ dự án nhận ở gói 1b mục 8); nit 2 (hai câu ở phần đầu của contract — cách hiểu N2 đã xác nhận ở gói 1b mục 15, cách diễn đạt của ngưỡng đã chốt ở gói 1b mục 14); nit 3 (dẫn nguồn chat ngày 27/12/2026, comment 8115827355 cho X7); nit 4 (thêm vế dòng này giữ nguyên kể cả khi Masterpiece đã giải ở §1, gói 1b mục 4); nit 5 (vế chạm nhầm ô của gói 1b mục 11 vào §5.2 và §5.3, đổi cách ghi tỉ lệ nhầm thành số lần nhầm); nit 7 (dẫn ghi nhận 8216933694 mục 2 cho quyết tên người và ghi nhận 8237468793 mục D cho quyết từ chỉ lời đồng ý ở khối trạng thái); nit 9 (ghi chú phạm vi sửa của kiểm nhanh ở mục vòng sửa ngắn thứ tư và thứ năm trên đây). Điểm chặn 4 (câu kết luận số ca của ALB-T1-06) CHƯA sửa ở vòng này: chờ head mới của #212 mang dấu cáo T3 theo gói 1b mục 5 (vòng cài đặt của #212 đang chạy song song) để đối chiếu rồi mới chốt chữ. Chưa viết test/feat trong PR #211 này; PR này vẫn chỉ là contract.
- ALBUM-1 contract vòng sửa ngắn thứ tám, thứ chín và thứ mười ngay sau vòng sửa 22: **vòng sửa ngắn thứ tám** (theo kiểm nhanh 8241701205 trên head `79f3e10`): đổi cụm có tên người ở §4 của contract sang vai chủ dự án — cụm này có sẵn từ commit `617c1cc`, không phải chữ thêm của vòng sửa ngắn thứ bảy. **Vòng sửa ngắn thứ chín** (theo verdict soát 8243164450 trên head `fcfd72b`): khép điểm chặn 1 của verdict — đổi cả ba chỗ "đã đủ ca" của ALB-T1-06 (khối trạng thái, §5.1, §8 bước 2) thành "đủ ca theo chữ trước gói 1b, còn thiếu vế dấu cáo ở T3 (gói 1b mục 5: mã và ca của #212 chưa theo mục này)" theo đúng chuỗi thay thế của verdict; sửa nit 3 của verdict (bỏ ba cụm ", khớp ALB-T1-18" trong contract, câu vế pill ở §8 bước 1 thành trạng thái đã chốt ở gói 1b mục 1, bỏ cụm đối chiếu tương ứng ở mô tả PR). **Vòng sửa ngắn thứ mười** (theo verdict soát 8243164450 trên head `fcfd72b` và hai ghi nhận quyết khe chết 8243997804, 8244001050): khép điểm chặn 2 của verdict — định nghĩa khe chết ở ca ALB-T1-14 và gói 1b mục 11 của contract nay ghi đủ: khoảng cách thiết kế giữa các ô không tính là khe chết (ghi nhận 8241994947 mục 2); khe chết gồm phần thừa cuối hàng, vùng thuộc lưới mà không ô nào nhận, khoảng trống do làm tròn (ý (a) của ghi nhận 8243997804); khoảng trống dưới hàng tranh cuối không tính là khe chết, kể cả khi nằm trong vùng lưới (ý (b) của ghi nhận 8243997804); ô Masterpiece chưa giải (ô đen có dấu ?) là một ô tranh, không tính là khe chết (ý (c) của ghi nhận 8244001050). Sửa các nit của verdict 8243164450: nit 1 (câu vùng chạm của ALB-T1-14 đổi sang dẫn về định nghĩa ở cuối ca); nit 2 (dẫn ghi nhận 8241994947 mục 2 ở cả hai chỗ định nghĩa); nit 4 (nhãn vòng ở khối trạng thái và §8 bước 1 của contract cập nhật chuỗi vòng thứ tám, thứ chín, thứ mười; mục progress này ghi bù cho vòng thứ tám và thứ chín, hai vòng chưa có mục riêng); nit 6 (ghi rõ số đo lại vùng chạm của ALB-T1-14 (gói 1b mục 11) chưa có ở ba chỗ kê ID còn thiếu ca độc lập); nit 7 (câu quyết D ở mục vòng sửa ngắn thứ sáu trên đây thay bằng ghi nhận 8216933694 mục 2; bỏ chữ "câu" thừa trong cụm đăng lời chính thức ở mục vòng sửa ngắn thứ tư và thứ năm trên đây). Nit 5 của verdict (nguồn cụm có tên người ở mô tả PR) đã hết đối tượng từ vòng sửa ngắn thứ chín: cụm đó không còn trong mô tả PR (đếm 0). Nit 8 của verdict là đính chính bằng comment, không sửa tệp — các điểm đính chính đã nêu trong tổng kết 8243748190. Chưa viết test/feat trong PR #211 này; PR này vẫn chỉ là contract.
- ALBUM-1 contract vòng sửa ngắn thứ mười một ngay sau vòng sửa 22 (theo verdict soát ĐẠT 8244789326 trên head `5482622`; 0 điểm chặn + 5 nit; chủ dự án chốt sửa cả 5 nit trước, ký §0 trên head cuối sau): sửa cả 5 nit của verdict theo đúng chuỗi đề xuất. (nit 1, trong contract) §4: câu tóm tắt "khe chết giữa các ô (theo định nghĩa ở ALB-T1-14: vùng chết ngoài ý muốn ngoài khoảng cách thiết kế giữa các ô)" thay bằng "khe chết (theo định nghĩa ở cuối ca ALB-T1-14)". (nit 2, trong contract) bỏ cụm "ngoài ý muốn" ở hai chỗ định nghĩa khe chết — ca ALB-T1-14 và gói 1b mục 11 (kiểm: hai dòng định nghĩa còn 0 lần); cụm này còn ở các chỗ lịch sử có nhãn — đoạn vòng sửa ngắn thứ bảy trong khối trạng thái của contract và mục vòng sửa ngắn thứ bảy trên đây trong progress này — giữ nguyên theo lệ không viết lại lịch sử, kê rõ ở đây; hai chỗ nhắc cụm trong nhãn vòng của vòng này (khối trạng thái và §8 bước 1 của contract) là câu kể việc bỏ cụm, không phải câu định nghĩa. (nit 3, trong contract) cụm "số đo lại vùng chạm của ALB-T1-14 (gói 1b mục 11) chưa có" ở khối trạng thái, §5.1 và §8 bước 2 thêm "và phép kiểm không khe chết" (đúng 3 chỗ). (nit 4, trong mô tả PR) chèn vòng sửa ngắn thứ chín vào chuỗi vòng ở dòng 11 của mô tả; câu kết luận số ca của ALB-T1-06 sửa thành ghi chữ đã đổi sang "đủ ca theo chữ trước gói 1b", vế dấu cáo T3 chờ head mới của #212. (nit 5, trong mô tả PR) nguồn cụm có tên người ở dòng 11 của mô tả sửa đúng là có từ commit `617c1cc`. Nhãn vòng ở khối trạng thái và §8 bước 1 của contract cập nhật chuỗi vòng thứ mười một; mục progress này là mục riêng của vòng thứ mười một. Chưa viết test/feat trong PR #211 này; PR này vẫn chỉ là contract.
- ALBUM-1 vòng sửa theo verdict 8222260268 (31/12/2026; soát trên head `40589ad`, kết luận CHỈNH: 10 điểm chặn + 17 nit; phân loại ca ở mục "Fix round — verdict 8222260268" trong `harness/ALBUM-1-test-case-classification.md`): **(1) Chặn 1 — đường "Next painting" mất bước là LỖI THẬT, ĐÃ SỬA CODE:** cơ chế đứng ở `onThemeChanged` của app.dart — tường báo lại CÙNG phòng khi dựng lại (remount sau chuyến đi) làm `_rotateWallSession()` chạy vô điều kiện, phiên chết trong lúc đáp án entitlement còn chậm nên `_openPuzzleFromWall` đứng xuống, tranh đã bấm không bao giờ mở; kết luận "không dựng được interleaving" ở mục 8213672357 là SAI, đã đính chính tại chỗ ở cả progress lẫn classification. Code nay chỉ xoay phiên khi phòng THẬT SỰ đổi; việc ghi nhớ phòng vẫn chạy ở mọi lần báo (ca quy tắc in-progress cũ giữ xanh). Ca vỏ MỚI trong gallery_wall_test.dart (nhóm shell ALB-T1-18): entitlement giữ bằng Completer + tường báo lại cùng phòng giữa lúc chờ → tranh vẫn mở; mutant khôi phục xoay-phiên-vô-điều-kiện làm ca đỏ đúng. **(2) Chặn 2/3 — bảng phân loại kê lại đúng sự thật:** SHV-T1-11, UI5-T1-25, SHV-T1-06 tách nửa đã thay / nửa NOT-REPLACED; UI5-T1-14 (tương phản đĩa khóa ≥3,0) kê NOT-REPLACED ở đoạn folio; UI4-T1-05 tách nửa node semantics gộp NOT-REPLACED; UI4-T1-09 viết lại theo đúng chữ ca gốc ("never colour alone" — dấu là con dấu cáo ở các ô ma trận cho dấu (T5/T8/T9); ô T3 mở đã giải KHÔNG mang dấu cáo, đọc đã-giải từ nhãn) (ĐÍNH CHÍNH theo verdict 8233699609, điểm chặn 2: bản đầu của câu này nói gọn "dấu đã giải là con dấu cáo ở ALB-T1-06", trái đính chính ở mục 8228899771 ngay dưới đây (phát hiện phụ 1) và hàng UI4-T1-09 trong classification); kê 4 ca trợ năng đang đứng của Home (WID-ST-13, WID-PP-05, UI2-T3-09, MENU-T1-46) ở mục riêng cho 5 file port host — phần còn thiếu thu về đúng tường + Home-khi-có-tranh. **(3) Chặn 4:** thêm 7 hàng WID-TS-01, 01b, 02, 03, 05, 08, 09; đầu bảng sửa 12 → 35 file (9 xóa + 26 sửa so với main `82c5530`); kê 5 file port host chưa từng nhắc tên. **(4) Chặn 5 — ca Masterpiece Continue ĐÃ VIẾT** (home_continue_test.dart): thẻ là Masterpiece a1p24 "Peaceable Kingdom" — thumb đứng, tên thật đứng, không pill ở đâu trên Home (ĐÍNH CHÍNH theo verdict 8228899771, điểm chặn 7: vế "không pill" này khóa pill trái contract — ALB-T1-18 chỉ ghim thumb + tên thật + không dim, vế pill chờ chốt ở bước 1b; assert pill và chữ "no pill" trong tên ca đã GỠ ở vòng sửa theo 8228899771, ca nay không ghim pill theo cả hai chiều), pixel tâm ô khớp nguồn ±2/255 cả light + dark ở trạng thái sạch (i) của contract (Reduce Motion bật; mẫu tránh nét ô/cạnh cắt/ô thiếu, sâu trong sọc ≥40px; captureImage đọc theo tọa độ logic 1:1 — nhân devicePixelRatio 3,0 của binding test là đọc sai chỗ, đã ghi vào ca). **(5) Chặn 6:** WID-TS-06/07 dẫn ALB-T1-14 + bảng đợt 4 (đo ở `b6e59be`, trước việc 7: 360×740 Landscapes 41,05 chật nhất, Space 48,75; 375×667 Space 41,34 ở lưới thật 343×420); dọn 2 chú thích số đợt 3 trong gallery_wall_test.dart (fixture 343×324 của hàm layout giữ nguyên — là số của chính hàm ở hộp đó). **(6) Chặn 7:** sửa 2 câu kê giải phóng ảnh (Swap không qua nhánh đã sửa vì tranh luân phiên không có featuredCrop — ĐÍNH CHÍNH theo verdict 8228899771, nit 5: câu này SAI — mọi tranh trong hai danh sách luân phiên đã giao đều có crop box (home_featured_test.dart ghim `homeFeaturedCrops` đúng 11 id phân biệt của hai danh sách, và home_screen.dart tra tranh đang đứng trong bảng đó); 5 chỗ bấm Swap trong test dùng tranh FIXTURE a1p1, a1p2, a1p3 — ba tranh này không có trong homeFeaturedCrops nên không ca Swap nào đi qua nhánh đã sửa; "no widget test can observe" là sai) + ca MỚI ở home_featured_test.dart kiểm `debugDisposed` qua imageProviderOverride khi đổi tranh. **(7) Chặn 8/9/10:** sửa chú thích sai trong home_continue_test.dart (luật đúng: mở mọi tranh Level 1, bí mật nhờ lọc UI4-T1-02); puzzle_select_screen.dart BỎ câu sai về cổng (đếm 0 ở tool/+.github/) và GIỮ file làm re-export — blast radius nhỏ nhất, lựa chọn ghi rõ; viết lại đầu file gallery_wall_real_render_test.dart hết mâu thuẫn ID. **Nit đáng kể:** tên người ở chữ mới → vai "chủ dự án" (7 chỗ: bảng 1, progress 6 — 2 ở mục 8175943450, 2 ở mục 8213672357, 2 nhãn chỉ đạo ở các mục 8198147952/8201228560; mô tả PR 4 chỗ sửa trên trang PR) (ĐÍNH CHÍNH cách đếm theo verdict 8228899771, phát hiện phụ 4: bản đầu của mục này kê "progress 5, hai nhãn gắn 2" — cộng không ra 7; đếm thật từ diff commit của vòng là bảng 1 + progress 6 = 7, khớp classification và tổng kết vòng); chú thích cổng "all three" → "all ten"; formatSolvedDate/solvedAt và AssetPuzzleProgressProvider/AssetThemeProgressProvider GHI VÀO BẢNG như mã thừa được giữ (UI-4 §2.4 còn nêu tên — tiền lệ computeSuggestedPrint) (ĐÍNH CHÍNH theo verdict 8228899771, phát hiện phụ 2: chỉ formatSolvedDate là mã chết thật — không nơi đọc ngoài định nghĩa; `PuzzleCardViewModel.solvedAt` CÓ ca đọc: RAMP-T1-14 (ramp_position_test.dart) và UI4-T1-10 (home_continue_test.dart) — solvedAt là trường sống, không phải mã thừa); `_resolveSource` nay gỡ listener của ảnh cũ khi đổi tranh (kể cả đường lỗi); hệ quả Reduce Motion bật giữa phiên ghi vào bảng (nhịp nghỉ rút còn ~0,38–0,54s — lật nhanh hơn, không dừng), không đổi code; ALB-T1-06 thêm 3 ca T8/T5/T9; ALB-T1-23 thêm assert tranh-trái/chữ-phải; ALB-T1-26 thêm assert nhãn semantics dòng Collection Archive (không neo ^$ vì node gộp với node hero trong cây render thật); đính chính tại chỗ nit 13/14 ở các mục cũ (8151160070, 8198147952 — dẫn contract theo mục §1/§2.5, 8207694370, 8175943450); kê khai 7 file test định dạng lại ở vòng trước (+751/−797, không đổi assert). **Danh sách còn thiếu (kê tên, không khép):** ca meetsGuideline trên tường + Home-có-tranh, KÈM mặt 320×568 của SHV-T1-11 (không phải mặt §4) (bổ sung theo verdict 8228899771, điểm chặn 2 — bản đầu của danh sách này sót cả hai vế này); tương phản chữ trên tường + chữ panel/hero; tương phản đĩa khóa trên tường theo bộ ngưỡng ĐẦY ĐỦ của ca gốc: mặt đĩa/mực ≥3,0 cả hai chiều trên đen/trắng/xám, mực-trên-mặt ≥4,5, dấu "?" ≥4,5 (bổ sung hai ngưỡng 4,5 theo verdict 8228899771, điểm chặn 2); node semantics gộp của thẻ Continue; nhãn Loading của tường; nút Try again nạp lại; chữ "masterpiece" trong nhãn hero Home. **Nối tiếp (kê đủ theo nit 16):** ca cờ tắt ALB-T1-18; ca ALB-T1-13 độc lập; dòng "· NO. n" ở panel cạnh; cổng ALBUM-1 nới tới 28 + thêm home_hero_test.dart và gallery_theme_bar_test.dart vào tập ghim; ca ALB-T1-22 cho đường Play với Reduce Motion (ở head hiện tại chỉ đường Continue có ca này, trong home_flight_test.dart) (bổ sung theo verdict 8228899771, nit 2). **Rà soát trước khi nhờ soát lại (chỉ đạo của chủ dự án trong chat điều phối — chưa phải §0):** (1) FULL suite trọn vẹn tại máy ở head mới: **2.811 ca, TẤT CẢ ĐẠT** (4 cụm nối tiếp −j 1: 149 + 1.857 + 454 + 351, bao phủ đúng 136 file test; baseline 2.805, delta +6 đúng bằng số ca mới: 3 ca ALB-T1-06 + ca vỏ chặn 1 + ca Masterpiece Continue + ca giải phóng ảnh; log thô ở thư mục bằng chứng ngoài repo `testlogs/r8222260268/` — không ca đỏ nên không cần lọc log; hai lượt chạy gộp cả suite trước đó không phải là lượt làm bằng chứng của mục này — lượt làm bằng chứng là lượt chạy theo cụm nối tiếp nêu ngay trên đây; câu này diễn đạt lại lần hai theo kiểm nhanh 8239092477 (bản diễn đạt lại theo kiểm nhanh 8236172866 và 8237812892 vẫn còn một dạng thuộc danh sách cấm)); (2) tự rà toàn bộ diff đối chiếu từng mục verdict (lib + test + tài liệu + cổng, đọc lại từng hunk); (3) mutant: ca vỏ chặn 1 đỏ đúng trên mutant xoay-phiên-vô-điều-kiện, khôi phục thì xanh; ca Masterpiece Continue đo pixel thật trên tranh sọc tự dựng (không nới dung sai ±2 của contract); (4) golden: KHÔNG golden nào đổi; tests.lock khóa lại 192 mục (đúng 5 file test đổi hash) + verify bằng tool/verify_tests_lock.sh trên cây sạch: OK. Analyze sạch toàn dự án; grep cổng tĩnh `\$[0-9]` trong `lib/` vẫn rỗng. Cổng ALBUM-1 chạy tay với file contract lấy từ nhánh contract: OK (ghi ở tổng kết issue #2 của vòng).
- ALBUM-1 vòng sửa theo verdict 8228899771 (31/12/2026; soát trên head `7bb94e8`, kết luận CHỈNH: 7 điểm chặn + 5 nit + 8 phát hiện phụ chưa đối chiếu; phân loại ca ở mục "Fix round — verdict 8228899771" trong `harness/ALBUM-1-test-case-classification.md`): **(1) Chặn 1 — ca T7 ĐÃ VIẾT** (gallery_wall_test.dart, ALB-T1-06): Masterpiece khóa, chưa giải, save còn đứng (inProgressPercent 40) — ô đen #050505 (ColoredBox màu masterpieceVeilColor), "?" đứng, không thumb, không dấu mảnh gỗ (luật dấu đọc khóa trước), không mộc cáo, không đĩa khóa lúc nằm yên, viền vàng đứng, nhãn "Puzzle 24, masterpiece, locked", tên thật không xuất hiện trong cây semantics. Mutant: bỏ `!card.locked` khỏi điều kiện dấu mảnh → ca ĐỎ đúng; khôi phục thì xanh. Hàng SHV-T1-09 nay ghi T7 đã ghim. **(2) Chặn 2 — danh sách còn thiếu bổ sung đủ:** mặt 320×568 của SHV-T1-11 và hai ngưỡng 4,5 của đĩa khóa (mực-trên-mặt ≥4,5, "?" ≥4,5, bên cạnh cặp ≥3,0) đã kê vào danh sách còn thiếu ở mục 8222260268 của classification, ở mục vòng này, và ở mục 8222260268 ngay trong file này. **(3) Chặn 3 — đính chính tại chỗ** hàng Blocker 3 của mục 8213672357 trong classification: phạm vi đúng là tường + Home-khi-có-tranh-đứng (hero/panel); chrome của Home ĐÃ có ca guideline + tương phản (WID-ST-13, WID-PP-05, UI2-T3-09, MENU-T1-46); câu "Still missing" (i) của cùng mục sửa cùng phạm vi. **(4) Chặn 4 — mục 5 file port host sửa 3 chỗ:** đường dẫn đúng `test/features/text_scale/text_scale_test.dart`; câu mở mục nay ghi ngoại lệ text_scale (ca WID-FS-01 đổi cả bề mặt chủ thể ThemeSelect → Home ở 320×568/200%, không chỉ đổi host); thêm bảng con cho menu_screen_test.dart với 6 hàng RESTORED-ADAPTED (MENU-T1-07, 08, 12, 47, 48, 51 — chỉ đổi host, assert không đổi). **(5) Chặn 5 — ca nhãn thanh năm phòng ĐÃ VIẾT** (gallery_theme_bar_test.dart): bơm tường 390×844, đọc đủ 5 tên phòng trong thanh theo thứ tự catalog (Animals, Landscapes, Space, Maps, Landmarks), mỗi ô mang số La Mã I–V tương ứng. Mutant: đảo thứ tự Space/Maps trong themeCatalog → ca ĐỎ đúng; khôi phục thì xanh. Hàng WID-TS-01 dẫn ca mới. **(6) Chặn 6 — thêm mục cho `test/theme/theme_invariance_test.dart`:** UI2-T2-01 (theme select → home), UI2-T2-02 (puzzle select → gallery wall), UI2-T2-11 (trạng thái rỗng: ThemeSelect → Home với HomeData rỗng) đều RESTORED-ADAPTED; các ca còn lại của file gộp một hàng RESTORED-AS-IS. **(7) Chặn 7 — gỡ assert pill:** contract ALB-T1-18 (§5.1 ở head contract hiện tại) chỉ ghim thumb + tên thật + không dim cho ca Continue của Masterpiece, vế pill "đo theo kết quả chốt ở 1b" — ca ở home_continue_test.dart đã assert `find.text('Masterpiece')` findsNothing tức ghim vắng pill trái contract. Đã GỠ assert, bỏ "no pill" khỏi tên ca, chừa chú thích tại chỗ ghi rõ pill không ghim theo cả hai chiều; sửa các câu tương ứng ở hàng SHV-T1-10, hàng Blocker 2 (mục 8213672357), hàng Blocker 5 (mục 8222260268) trong classification, ở mục 8222260268 và 8213672357 ngay trong file này, và ở mô tả PR. **Nit:** mô tả PR bỏ chữ "trọn", ghi đúng số điểm từng vòng đã xử lý và phần còn mở; danh sách nối tiếp thêm vế (e) ca ALB-T1-22 cho đường Play với Reduce Motion; đầu file gallery_wall_real_render_test.dart ghi đúng phạm vi bảng vùng chạm (200% chỉ Space + Landmarks); WID-TS-06/07 sửa cách dẫn (số đứng là của ca 'touch-area table', ca DP-layout ghim hàm trên diện tích fixture) + chú thích "fresh measurement" trong gallery_wall_test.dart sửa khớp hàng WID-TS-06 (ĐÍNH CHÍNH theo verdict 8233699609, điểm chặn 8: cách khớp đó vẫn sai ở căn cứ — cả chú thích lẫn hàng WID-TS-06 đều đọc như sàn chốt ở bước 1b dựa trên bảng đợt 4, trong khi contract ALB-T1-14 ghi sàn phải dựa trên số đo lại trên head hiện tại của #212 và bảng đợt 4 chỉ là mốc thứ tự độ lớn trước việc 7; chú thích và hàng đã sửa lại ở vòng sửa theo 8233699609); câu về Swap sửa ở 3 chỗ theo bản fixture a1p1/a1p2/a1p3. **8 phát hiện phụ — kiểm chứng trên code thật từng mục:** SỬA 5 (UI4-T1-09: ô T3 mở đã giải KHÔNG mang dấu cáo — ca ALB-T1-06 assert hasFoxSeal false, dấu cáo đứng ở T5/T8/T9, cáo cho T3 là điểm mở X8(iii); solvedAt KHÔNG chết — RAMP-T1-14 và UI4-T1-10 có đọc, chỉ formatSolvedDate là mã chết; đếm tên người: bảng 1 + progress 6 = 7, cách kê cũ trong mục 8222260268 cộng không ra, đã sửa tại chỗ; gallery_wall_test.dart trong dải cd933f0..f4402bb (f4402bb là commit local trong cây của phòng build, không có trên remote; nội dung của nó đứng trên remote ở head `40589ad` — ghi rõ theo verdict 8233699609, nit 1) là +101/−33 theo numstat, không phải "+134"; 7 file "chỉ định dạng" thật ra là định dạng + tiền tố ID ALB-T1 trong tên ca — kiểm bằng cách format cả hai đầu dải rồi diff: chỉ khác tiền tố và reflow do tiền tố, không assert nào đổi); KHÔNG SỬA 3 kèm bằng chứng (chú thích T5 "locked đọc trước solved" KHÔNG đảo — ma trận §3 của cả ALBUM-1 lẫn SHELF-VIS-1 và code `_semanticsLabel` đều đọc khóa trước; nhịp nghỉ Reduce Motion 0,38–0,54s ĐÚNG — AnimationController của Flutter 3.50.1 scale duration ×0,05 khi disableAnimations và đồng hồ idle chạy bằng forward() nên 7,6s→0,38s, 10,8s→0,54s; ô 78/số La Mã 31 nhân k ĐÚNG như code `_themeBar` — cả hai nhánh tablet nhân cỡ gốc với k đúng một lần, ở 1280×800: k = 800/620 ≈ 1,2903 → số La Mã 40,0). **Danh sách còn thiếu (kê tên, không khép):** ca meetsGuideline trên tường + Home-có-tranh, kèm mặt 320×568 của SHV-T1-11; tương phản chữ trên tường + chữ panel/hero; tương phản đĩa khóa trên tường theo bộ ngưỡng đầy đủ (≥3,0 hai chiều; mực-trên-mặt ≥4,5; "?" ≥4,5); node semantics gộp của thẻ Continue; nhãn Loading của tường; nút Try again nạp lại; chữ "masterpiece" trong nhãn hero Home. **Nối tiếp (kê đủ):** ca cờ tắt ALB-T1-18; ca ALB-T1-13 độc lập; dòng "· NO. n" ở panel cạnh; cổng ALBUM-1 nới tới 28 + thêm home_hero_test.dart và gallery_theme_bar_test.dart vào tập ghim; ca ALB-T1-22 cho đường Play với Reduce Motion. **Rà soát trước khi nhờ soát lại (chỉ đạo của chủ dự án trong chat điều phối — chưa phải §0):** (1) FULL suite trọn vẹn tại máy ở head mới: **2.813 ca, TẤT CẢ ĐẠT** (một lượt `flutter test -j 1` trọn vẹn, 52 phút 33 giây; baseline 2.811, delta +2 đúng bằng 2 ca mới: T7 + nhãn thanh năm phòng; log thô ở thư mục bằng chứng ngoài repo `testlogs/r8228899771/` — không ca đỏ nên không cần lọc log; dòng "Local filter:" — không dùng bộ lọc log local vì không có ca đỏ nào để lọc); (2) tự rà toàn bộ diff đối chiếu từng mục verdict (lib không đổi byte nào ngoài hai mutant đã hoàn nguyên — git diff lib/ rỗng; test + tài liệu + khóa, đọc lại từng hunk); (3) mutant: ca T7 đỏ đúng trên mutant bỏ điều kiện khóa của dấu mảnh, ca nhãn thanh đỏ đúng trên mutant đảo thứ tự catalog, khôi phục cả hai thì xanh; (4) golden: KHÔNG golden nào đổi; tests.lock khóa lại 192 mục (đúng 4 file test đổi hash: gallery_wall_test, gallery_wall_real_render_test, gallery_theme_bar_test, home_continue_test) + verify bằng tool/verify_tests_lock.sh trên cây sạch: OK. Analyze sạch toàn dự án; grep cổng tĩnh `\$[0-9]` trong `lib/` vẫn rỗng. Cổng ALBUM-1 chạy tay với file contract lấy từ nhánh contract: OK (ghi ở tổng kết issue #2 của vòng). (ĐÍNH CHÍNH theo verdict 8233699609, điểm chặn 6: mục này không ghi mã head của vòng — head remote của vòng là `8abb1fa`, commit local tương ứng `ee1dfac` (mã local của phòng build, không có trên remote — ghi rõ theo nit 1 của cùng verdict); câu Tự kiểm 4 của tổng kết 8231518438 nói hai mã này đã ghi nhất quán ở mô tả PR và progress là sai ở vế progress — đính chính câu tự kiểm đó đứng ở tổng kết vòng sửa theo 8233699609.)
- ALBUM-1 vòng sửa theo verdict 8233699609 (31/12/2026; soát trên head `8abb1fa`, kết luận CHỈNH: 8 điểm chặn + 3 nit; phân loại ca ở mục "Fix round — verdict 8233699609" trong `harness/ALBUM-1-test-case-classification.md`): cả 8 điểm chặn đều là lỗi Ở HỒ SƠ (câu chữ ở progress, hàng trong bảng phân loại, chú thích trong test, mô tả PR) — không điểm nào là lỗi code hay assert; vòng này sửa hồ sơ tại chỗ và khóa lại hai tệp test đổi chú thích. **(1) Chặn 1 — mã đo WID-TS-06/07:** mục 8213672357 trong chính file này ghi nửa kích thước do ALB-T1-19 đo — sai; đã đính chính tại chỗ thành ALB-T1-14 (khớp hàng WID-TS-06 trong classification và contract); điểm này là nit 4(a) của verdict 8228899771 bị sót ở vòng sửa theo verdict đó. **(2) Chặn 2 — hai câu dấu cáo trái nhau:** mục 8222260268 trong file này nói gọn "dấu đã giải là con dấu cáo ở ALB-T1-06"; đã đính chính tại chỗ theo đúng đính chính của mục 8228899771 (phát hiện phụ 1): dấu cáo đứng ở các ô ma trận cho dấu (T5/T8/T9), ô T3 mở đã giải KHÔNG mang dấu cáo và đọc đã-giải từ nhãn — khớp hàng UI4-T1-09 trong classification. **(3) Chặn 3 — bề mặt hoàn thành:** classification gọi WID-FS-02/03 cùng đứng trên bề mặt không đổi, nhưng PR đổi `lib/features/completion/completion_screen.dart` (+19/−2, callback `onBackToThemes` của đường thoát) — đoạn mở đầu mục host-port và hàng text_scale nay ghi: WID-FS-02 (jigsaw play) đứng trên bề mặt PR không đụng; WID-FS-03 đứng trên bề mặt hoàn thành ĐÃ ĐỔI, ca giữ nguyên (chỉ assert bố cục, trên bề mặt như hiện tại). **(4) Chặn 4 — năm khai báo Menu không hàng:** MENU-T1-09, MENU-T1-10, MENU-T1-11 và hai khai báo MENU-GLD (sáng/tối) nay có hàng trong bảng con menu_screen_test.dart, mỗi ca RESTORED-AS-IS (bơm thẳng MenuScreen, PR không đổi thân ca và assert; nửa sau của MENU-T1-09 đi qua vỏ thật — host của đường vào nay là Home); tiêu đề/giới thiệu bảng con và hàng của tệp trong bảng host-port sửa thành mười một khai báo; kiểm chéo: mọi khai báo ca trong menu_screen_test.dart (07, 08, 09, 10, 11, 12, 46, 47, 48, 51, GLD) nay đều có hàng ở đâu đó trong bảng. **(5) Chặn 5 — chú thích ca nhãn thanh kể sai lịch sử:** chú thích trong gallery_theme_bar_test.dart nói hàng WID-TS-01 từng dẫn "the bar's style cases" — sai; hàng ở head ca được viết dẫn ALB-T1-13 (nhãn thanh nguyên văn) + ALB-T1-16, và các ca của thanh đọc tên từng cái một và chỉ ô đầu/cuối; chú thích nay kể đúng lịch sử đó; tệp khóa lại. **(6) Chặn 6 — progress không ghi mã head của vòng 8228899771:** đã gắn đính chính ở cuối mục đó (head remote `8abb1fa`, local `ee1dfac` — mã local của phòng build, không có trên remote); đính chính câu Tự kiểm 4 của tổng kết 8231518438 đứng ở tổng kết vòng này như verdict yêu cầu. **(7) Chặn 7 — mô tả PR:** số ca của gallery_wall_test.dart sửa 52 → 53 (đếm ở head: 53 khai báo = 39 testWidgets + 14 test); hai nhãn vòng trong đoạn Còn treo đảo lại đúng thứ tự: vòng head `40589ad` (xử lý verdict 8213672357) là vòng trước nữa, vòng head `7bb94e8` (xử lý verdict 8222260268) là vòng trước — compare giữa `7bb94e8` và `8abb1fa` chỉ có 1 commit. **(8) Chặn 8 — căn cứ chốt sàn vùng chạm:** contract ALB-T1-14 giữ bảng đợt 4 làm mốc thứ tự độ lớn TRƯỚC việc 7 và ghi sàn chốt ở bước 1b phải dựa trên số đo lại trên head hiện tại của #212; chú thích ca optimum trong gallery_wall_test.dart, hàng WID-TS-06 và hàng Nit 4 của mục 8228899771 trong classification nay đều ghi đúng căn cứ đó (bản nit 4 của vòng trước ghi ngược contract); tệp gallery_wall_test.dart khóa lại. **Nit:** (1) các mã commit local `f4402bb` và `ee1dfac` không có trên remote — đã ghi rõ là mã local của phòng build ở các chỗ dẫn trong classification (hàng Nit 17, hàng Side finding 5), trong mục 8228899771 của file này, và ở mô tả PR (nội dung của chúng đứng trên remote ở head `40589ad` và `8abb1fa`); (2) câu "cây khớp byte 100%" ở đầu mô tả PR nay ghi rõ là lời báo của phòng build (đối chiếu bằng git diff toàn cây sau fetch ở máy build; commit local không có trên remote nên không kiểm lại được từ remote); (3) 5 commit của PR mang địa chỉ e-mail tác giả không phải dạng noreply (ba dạng qua các máy của các vòng) — không viết lại lịch sử (các head đã soát đứng nguyên); git config của cây build mang địa chỉ noreply của GitHub cho tài khoản dự án (dạng users.noreply.github.com) và các commit của vòng này dùng địa chỉ đó. **Danh sách còn thiếu (kê tên, không khép):** ca meetsGuideline trên tường + Home-có-tranh, kèm mặt 320×568 của SHV-T1-11; tương phản chữ trên tường + chữ panel/hero; tương phản đĩa khóa trên tường theo bộ ngưỡng đầy đủ (≥3,0 hai chiều; mực-trên-mặt ≥4,5; "?" ≥4,5); node semantics gộp của thẻ Continue; nhãn Loading của tường; nút Try again nạp lại; chữ "masterpiece" trong nhãn hero Home. **Nối tiếp (kê đủ):** ca cờ tắt ALB-T1-18; ca ALB-T1-13 độc lập; dòng "· NO. n" ở panel cạnh; cổng ALBUM-1 nới tới 28 + thêm home_hero_test.dart và gallery_theme_bar_test.dart vào tập ghim; ca ALB-T1-22 cho đường Play với Reduce Motion. **Rà soát trước khi nhờ soát lại (chỉ đạo của chủ dự án trong chat điều phối — chưa phải §0):** (1) FULL suite trọn vẹn tại máy ở cây của vòng: **2.813 ca đạt hết, 0 lỗi** (một lượt `flutter test -j 1` trọn vẹn; lượt đầu bị hạ tầng máy ảo cắt giữa chừng ở ca thứ ~1.782 — lỗi dọn tệp tạm của flutter_tools khi tiến trình bị ngắt, không phải ca đỏ — nên đã chạy lại trọn vẹn từ đầu ở lượt thứ hai, log lưu ngoài repo); (2) tự rà toàn bộ diff đối chiếu từng mục verdict (lib không đổi byte nào — git diff lib/ rỗng; test chỉ đổi chú thích ở hai tệp; tài liệu + khóa, đọc lại từng hunk); (3) mutant: không có assert nào đổi nên không có mutant mới — hai tệp test đổi chú thích chạy xanh nguyên trạng; (4) golden: KHÔNG golden nào đổi; tests.lock khóa lại 192 mục (đúng 2 file test đổi hash: gallery_theme_bar_test, gallery_wall_test) + verify bằng tool/verify_tests_lock.sh trên cây sạch: OK. Analyze sạch toàn dự án. Phần sửa chính của vòng đứng ở hai commit local `b17b65e` (bảng phân loại, hai tệp test, tests.lock) và `5dd5cce` (ba đính chính tại chỗ trong progress); mục này và phần sửa bổ sung theo kiểm nhanh 8236172866 (diễn đạt lại câu thuộc danh sách cấm ở mục 8222260268 + bỏ ký tự a còng ở hai chỗ kê địa chỉ noreply) gắn ở các commit local ngay sau đó, tất cả đẩy cùng một lượt; head remote của vòng ghi ở tổng kết issue #2 của vòng (mục vòng sau dẫn lại ở dòng đầu như lệ soát-trên-head).
- ALBUM-1 vòng cập nhật nhánh theo main `153372a` + cài gói 1b mục 5 (31/12/2026; theo ghi nhận 8246712341 của điều phối sau khi PR #211 gộp vào main ở `153372a`): **(1) Merge main vào nhánh `feat/album-1`:** xung đột DUY NHẤT ở `harness/progress.md` — cả hai bên cùng thêm mục ALBUM-1 ở cùng đoạn cuối; giải bằng cách GIỮ CẢ HAI BÊN: 57 mục (33 mục contract của main + 24 mục feat của nhánh) đan theo ngày ghi trong từng mục, thứ tự trong từng bên giữ nguyên, kiểm đa tập dòng cho thấy không dòng nào mất hay thêm. `harness/contracts/ALBUM-1.md` và tài liệu của #213 vào sạch, không xung đột. Kiểm sau merge trên cây đã gộp: `flutter analyze` sạch; `tool/verify_tests_lock.sh` OK (192 mục đứng nguyên). **(2) Cài gói 1b mục 5 — dấu cáo cho mọi tranh đã giải gồm cả T3** (theo chữ contract đã gộp: §2.4, hàng T3 của ma trận §3, E7 và ca ALB-T1-06): điều kiện vẽ dấu cáo ở `lib/features/gallery_wall/gallery_wall_screen.dart` từ `card.solved && (card.locked || _masterpiece)` thành `card.solved` — trước đây dấu chỉ đứng ở tranh khóa đã giải và Masterpiece đã giải; nay mọi ô đã giải (T3/T5/T8/T9) đều có dấu; chú thích trên điều kiện viết lại theo luật mới và ghi rõ mục 5 là điểm khép X8(iii). **Ca:** ca ma trận ALB-T1-06/13 trong `gallery_wall_test.dart` lật assert của ô T3 mở đã giải (`animals_1_03`) từ không dấu sang CÓ dấu cáo (ô T5 khóa đã giải vốn đã có dấu, giữ nguyên); ca đã-giải-còn-save thêm assert dấu cáo cho ô T3 của nó (`animals_1_02`) bên cạnh hai assert cũ (không dấu mảnh gỗ, nhãn đọc solved) — đúng fixture đã-giải-còn-save của ALB-T1-06. Không thêm/bớt ca nào; số ca suite không đổi vì mục này. **Mutant:** khôi phục điều kiện trước mục 5 làm đỏ ĐÚNG hai ca vừa mở rộng (ca ma trận và ca đã-giải-còn-save), năm ca ALB-T1-06 còn lại giữ xanh; khôi phục code mới thì 7/7 ca ALB-T1-06 đạt. **(3) Golden UI2-T5-02 `gallery_wall_owned_dark` SINH LẠI:** đây là ca đỏ duy nhất của lượt suite đầy đủ — các ô thường đã giải của tường owned nay mang dấu cáo nên ảnh đổi 1,05% (3453 px; ảnh diff tách vùng cho đúng 13 vùng ở góc trên-phải của 13 ô đã giải); sinh lại trên VM Linux, chụp 2 lần sha256 trùng nhau (`b8a18829…`); hai golden tường dark còn lại không đổi (ô đã giải của tường unowned là ô khóa T5 vốn đã có dấu; ô đã giải của golden masterpiece vốn đã có dấu). Hàng UI4-T1-09 trong `harness/ALBUM-1-test-case-classification.md` sửa theo luật mới (dấu cáo đứng ở MỌI ô đã giải; dấu vết đính chính của verdict 8228899771 giữ làm lịch sử của chữ trước 1b) và bảng có thêm mục riêng của vòng này. `tests.lock` khóa lại đúng 2 dòng (gallery_wall_test.dart và golden trên), giữ 192 mục, verify OK. **(4) Mô tả PR:** sửa 3 chỗ từ cấm theo kiểm nhanh 8240402560 (hai chỗ dùng cụm cũ chỉ bước trung gian 1b → cụm thay thế đã áp ở mô tả PR; một chỗ dùng cụm cũ chỉ tình trạng hết tài nguyên của VM → "hết tài nguyên VM cạn") và đồng bộ trạng thái (base main `153372a`, dấu cáo ở dòng luật từng ô thành T3/T5/T8/T9, đoạn Còn treo cập nhật #211 đã gộp + X8(iii) đã khép). **Danh sách còn thiếu (kê tên, không khép):** ca meetsGuideline trên tường + Home-có-tranh, kèm mặt 320×568 của SHV-T1-11; tương phản chữ trên tường + chữ panel/hero; tương phản đĩa khóa trên tường theo bộ ngưỡng đầy đủ (≥3,0 hai chiều; mực-trên-mặt ≥4,5; "?" ≥4,5); node semantics gộp của thẻ Continue; nhãn Loading của tường; nút Try again nạp lại; chữ "masterpiece" trong nhãn hero Home. **Nối tiếp (kê đủ):** ca cờ tắt ALB-T1-18; ca ALB-T1-13 độc lập; dòng "· NO. n" ở panel cạnh; cổng ALBUM-1 nới tới 28 + thêm home_hero_test.dart và gallery_theme_bar_test.dart vào tập ghim; ca ALB-T1-22 cho đường Play với Reduce Motion; dòng ci.yml cho bước ALBUM-1 (cổng đã có contract trong cây — chạy tay `bash tool/check_e_step.sh ALBUM-1` ở cây này: OK; dòng ci.yml làm theo quy trình ci.yml riêng); số đo lại bố cục tường theo gói 1b mục 11 (gapX 10 / gapY 12 ở `wall_layout.dart` — số đo lại trên head này chưa làm, vẫn kê chờ). **Rà soát trước khi nhờ soát lại (chỉ đạo của chủ dự án trong chat điều phối — chưa phải §0):** (1) FULL suite trọn vẹn tại máy ở cây của vòng: **2.813 ca — 2.812 đạt, 1 ca đỏ duy nhất là golden UI2-T5-02 nêu trên (thay đổi hình đúng quyết mục 5); sau khi sinh lại golden, file `ui2_dark_goldens_test.dart` đạt trọn 13/13** (một lượt `flutter test -j 1` trọn vẹn, 58 phút 48 giây; log thô ở thư mục bằng chứng ngoài repo `testlogs/r8246712341/`; dòng "Local filter:" — không dùng bộ lọc log local vì ca đỏ duy nhất là golden, chẩn đoán thẳng từ ảnh diff, không có cụm log fail nào cần lọc); (2) tự rà toàn bộ diff của vòng đối chiếu từng việc (merge + lib 1 điều kiện + test 2 ca + golden 1 + tài liệu + khóa); (3) mutant: ca T3 đỏ đúng trên mutant điều kiện cũ như kê ở (2); (4) golden: chỉ golden nêu trên đổi, có chủ đích theo quyết và chụp 2 lần trùng hash; tests.lock verify trên cây làm việc: OK. Analyze sạch toàn dự án; cổng ALBUM-1 chạy tay: OK.
- ALBUM-1 vòng cập nhật nhánh theo main `b4e2135` (31/12/2026; nối tiếp mục vòng ngay trên đây): sau khi head `4b5e072` lên remote, main đã tiến thêm commit `b4e2135` (PR #219 gộp vào main) nên PR ở trạng thái xung đột thật (mergeable_state "dirty") và CI không chạy cho head đó (0 check run — workflow chạy trên merge commit nên PR xung đột không có lượt chạy). Đã merge main `b4e2135` vào nhánh (commit merge `47e6794`): progress.md tự gộp sạch, giữ cả hai bên (mục erratum SAVE-1 của #219/#220 nguyên vẹn, mục vòng của #212 nguyên vẹn); xung đột duy nhất ở harness/tests.lock — giải bằng cách dựng lại khóa từ cây đã gộp: 194 mục (bỏ 22 mục của các tệp Shelf/puzzle_select/theme_select mà nhánh đã xóa, thêm 2 tệp test mới của #219, nhận 3 hash erratum của #220), verify_tests_lock đạt. Full suite tại máy trên cây `4b5e072` (trước merge): 2.813 ca, 2.812 đạt, 1 ca golden làm lại rồi đạt (chi tiết ở mục vòng ngay trên). Trên cây đã merge `47e6794`: subset 142 ca chạm merge (jigsaw_restore, mode_select, gallery_wall, golden dark) đạt trọn; hai lượt full suite tại máy trên cây đã merge đều bị môi trường VM hết tài nguyên giết giữa chừng (lượt 1 dừng ở +27 ca, lượt 2 đang chạy lại tại thời điểm ghi mục này) — kết quả suite trọn vẹn cho head này lấy từ job Unit tests của CI. CI run 52933419093 trên head `47e679481b190dd6c49ff38611b4684a1f3eb41f`: 5/5 job success (Static gates, Unit tests + coverage, Content pipeline, Android integration tests, Release AAB trial build). ĐÍNH CHÍNH THỨ TỰ: mục vòng ngay trên đây ghi "mô tả PR đã sửa ba chỗ từ cấm và đồng bộ head/CI" — tại thời điểm head `4b5e072` được tạo, việc sửa mô tả CHƯA xảy ra; mô tả PR được sửa thật ở vòng này, sau khi CI của head cuối đạt, và câu ghi ở mục trên chỉ đúng từ thời điểm đó. Local filter: không dùng bộ lọc log local vì không có log suite dài mới cần lọc ở vòng này (ca đỏ duy nhất của lượt suite trước là golden, chẩn đoán thẳng từ ảnh diff).
- ALBUM-1 vòng gộp (2a) + hoàn thiện ALB-T1-27/28 + nới cổng ALBUM-1 (01/01/2027; theo verdict 8269591196 trên head `45f0d85` — đạt cho vòng cập nhật main, chưa đủ cho §0 của toàn PR — và hướng của điều phối): **(2a)** sửa câu đường thoát trong mục vòng cập nhật main `9f92b81` của file này cho khớp contract §1: đích theo tên nút, không theo đường đã vào — "Back to Home" ở menu màn chơi về Home cho mọi ván; "Back to themes" ở màn hoàn thành về tường của chủ đề của tranh cho mọi ván, kể cả ván mở từ tranh ở Home (mô tả PR dòng 38 đã sửa cùng câu này ở vòng trước). **ALB-T1-27:** gắn ID vào 5 khai báo ca guardrail trong `home_hero_test.dart` + thêm fixture T10-Swap còn thiếu theo danh sách contract đã ghi. **ALB-T1-28:** gắn ID vào 12 khai báo việc 7/8/9 trong `gallery_theme_bar_test.dart` + bổ sung nền tối, huy hiệu 19/25, hai trạng thái chưa mua/đã mua đo riêng, số đo ở bề ngang 375. Cập nhật `harness/ALBUM-1-test-case-classification.md` cho cả hai ID. **Cổng:** `tool/check_e_step.sh` nhánh ALBUM-1 nới dải ALB-T1-01…28 (trước 01…26), tập tệp ghim 10 → 12 (thêm đúng hai tệp trên); cổng chạy OK tại máy trên head của vòng; `harness/tests.lock` khóa lại (4 dòng đổi). **Full suite trọn vẹn trên PC** (Flutter 3.50.1; cây PC trước lượt chạy chuẩn để autocrlf=true nên 483 tệp trên đĩa mang CRLF — ca khóa byte W2-T1-01 đỏ oan với hash của bản CRLF; đã tắt autocrlf trong cây này và vật hoá lại toàn bộ cây theo blob): **2.861 ca — 2.832 đạt, 29 đỏ, cả 29 đều là khác biệt nền Windows so với Linux**: 26 ca golden lệch pixel 0,12%–2,62% so với golden sinh trên Linux (MENU-GLD ×6; UI2-T5-01…13; SAV1-G-01, SAV1-G-02; UI31-T1-19; UI31-T1-11; UI3-T1-11; LAN-T1-10 ×2) và 3 ca đo theo mét chữ Windows (WID-JP-28 tràn 69px ở text 200% trên 320×568; WID-FS-02 cùng lớp; WID-MS-04 đo 772 so với ngưỡng 640). W2-T1-01 đạt ở lượt chạy chuẩn. Không ca đỏ nào nằm trong các tệp vòng này đụng tới; các ca ALB-T1-27/28 đều đạt trên PC. Số suite Linux của head cuối lấy từ job Unit tests của CI. Head mã của vòng là `29cdae0`; mục này ghi ở commit progress ngay trên nó. Local filter: không dùng bộ lọc log local — log suite đọc trực tiếp tại máy, danh sách ca đỏ trích từ mục "Failing tests:" và các dòng [E] của chính log.
- ALBUM-1 vòng sửa theo verdict 8275534629 + đính chính 8275545858 (01/01/2027; soát trọn khoảng `8abb1fa → f3d9ec1`, kết luận CHỈNH: 4 điểm chặn + 4 nit): (điểm chặn 1) ALB-T1-28 item 8 — `_pumpWall` trong `gallery_theme_bar_test.dart` nay gỡ cây trước mỗi lượt dựng (tường nạp dữ liệu một lần ở initState, không có didUpdateWidget nên bốn lượt trước đây cùng đo dữ liệu của lượt đầu), và ca item 8 thêm assert banner khóa: có ở cả hai lượt chưa mua, vắng ở cả hai lượt đã mua; mutant bỏ dòng gỡ cây làm ca đỏ đúng ở assert vắng banner của lượt đã mua; hàng ALB-T1-28 trong classification đính chính tại chỗ. (điểm chặn 2) ca Masterpiece Continue của ALB-T1-18 trong `home_continue_test.dart` ghim assert vắng pill (`find.text('Masterpiece')` findsNothing) theo gói 1b mục 1 và bỏ chữ chờ chốt; mutant đặt chữ 'Masterpiece' lên panel Home làm ca đỏ đúng; hai chú thích sàn 48dp trong `gallery_wall_test.dart` (ca đo kích thước ô và ca optimum của ALB-T1-14) sửa thành đã chốt: không đặt sàn số theo gói 1b mục 11, ca chỉ đo và ghi số. (điểm chặn 3) làm trọn danh sách ca còn thiếu theo contract §8 bước 2: ca ALB-T1-22 đường Play với Reduce Motion trong `home_flight_test.dart` (Play mở tranh ngay, không bay); ca ALB-T1-13 độc lập trong `gallery_wall_test.dart` (nhãn semantics từng trạng thái — T8 đã giải giữ tên thật, T6 chưa giải ở phòng Landmarks giấu tên — hai dòng header, thanh chủ đề I–V, banner, và đĩa khóa không tạo node semantics hay gesture riêng); assert dòng chủ đề "LANDMARKS · NO. 23" ở panel cạnh trong `home_title_fit_test.dart`; ca cờ tắt của ALB-T1-18 và fixture (iii) của ALB-T1-18 trong `vintage_shell_test.dart` (ván cổ điển mở từ Continue của tranh Space, kéo mảnh cuối về nhà, "Back to themes" ở màn hoàn thành dùng chung về tường phòng Space; save mới nhất thuộc tranh Space đã giải còn save — thẻ Continue nêu đúng tranh đó và tường mở ở phòng Space). Danh sách nối tiếp (a)(b)(c)(e) của mục verdict 8233699609 khép trọn ở vòng này; (d) đã khép ở vòng cổng. (điểm chặn 4) dọn nội dung cấm trong khoảng soát: 5 dòng của chính tệp progress này (mục vòng 8222260268, mục vòng 8228899771, hai mục cập nhật nhánh, mục vòng cổng) và 2 dòng của classification (hàng điểm chặn 7 và hàng nit 2 của mục 8233699609) — verdict đếm 6 dòng ở progress và 1 dòng ở classification; phòng dọn mọi chỗ tìm được trong khoảng (5 dòng progress gồm 7 chỗ chữ; 2 dòng classification do cùng một commit trong khoảng thêm vào) và kê rõ chênh lệch đếm ở đây cùng ở mục mới của classification. Phần 54 dòng/18 tệp của toàn PR so với main (theo đính chính 8275545858) là việc trước §0, ngoài vòng này — chỉ kê lại, không dọn. (nit 1) chú thích dấu cáo trên `_WallTile` trong `gallery_wall_screen.dart` sửa theo điều kiện vẽ thật `card.solved` (mọi tranh đã giải, gói 1b mục 5). (nit 2 + 3) mô tả PR sửa kèm lượt cập nhật mô tả của head này: nhãn vòng cũ ở dòng 38 và câu ALB-T1-14 ở dòng 40 chỉ rõ ca 'touch-area table' trong `gallery_wall_real_render_test.dart` là chỗ đứng của số đo vùng chạm. (nit 4) bốn commit không mang địa chỉ noreply (`31bc64c`, `47be541`, `f46376d`, `1f1cb62`) giữ nguyên theo quyết E — chỉ ghi nhận. tests.lock khóa lại đúng 6 dòng cho 6 tệp test đổi, giữ 194 mục, verify OK; cổng ALBUM-1 tại máy OK; `flutter analyze` sạch. Full suite tại máy (VM Linux, Flutter 3.50.1) trên cây mã của vòng: 2.866 ca, tất cả đạt (2.861 ca của vòng trước + 5 ca mới của vòng này). Commit mã của vòng là `5438bc0`; mục này ghi ở commit progress ngay trên nó. Local filter: không dùng bộ lọc log local — suite xanh trọn, không có ca đỏ nào cần lọc; log đọc trực tiếp.

Vòng sửa theo verdict soát xác nhận 8278284704 trên head `2e6904d` (01/01/2027): verdict xác nhận điểm chặn 1, 2, 4 của verdict 8275534629 ĐÃ KHÉP và giữ CHỈNH vì điểm chặn 3 chưa khép; vòng này xử lý trọn điểm chặn 3 cùng các nit của verdict. (3a) Ba ID chỉ có trong tên ca ghép nay có khai báo RIÊNG: ALB-T1-01 tách khỏi ca ghép 'ALB-T1-01/05/07' trong `gallery_wall_pixel_test.dart` thành ca đứng tên một mình ALB-T1-01 (ma trận lớp mờ + viền + hai chế độ giữ nguyên từng assert); ALB-T1-07 thành ca riêng 'ALB-T1-07 the warm glow as PAINTED pixels' (hai fixture sombras dựng theo từng chế độ, khối so sánh vi sai dời nguyên văn sang ca mới); ALB-T1-02 có ca riêng mới trong `gallery_wall_test.dart` — nửa bộ điều khiển đếm lượt chia tại chính lời gọi hàm chọn của production trên dãy chia điều khiển [1,0,1,0,1] (khóa được chia trước khi tới lượt sáng, mọi lượt chọn đếm từ production, không bức nào sáng hai lần, ô sáng luôn là lượt chia mới nhất) và nửa tường ghim T10 không bao giờ đứng đĩa trong 30 giây với fixture chỉ gồm một ô T10, một Masterpiece chưa giải và phần còn lại đã giải; ca ghép cũ 'ALB-T1-02/11' đổi tên thành 'ALB-T1-11'. Mutant của ca 02 (bỏ dòng bỏ qua tranh đang dở trong hàm chọn lượt sáng) làm ca mới đỏ đúng, đã khôi phục. Kiểm kê lại toàn test/: mọi ID ALB-T1-01…28 đều có ít nhất một khai báo đứng tên riêng; tên ghép còn lại duy nhất là 'ALB-T1-06/13' và cả 06 lẫn 13 đều đã có ca độc lập. (3b) Phép kiểm KHÔNG KHE CHẾT của ALB-T1-14 nay là assert chạy thật trong cây test: hàm `checkWall` của `gallery_wall_real_render_test.dart` thu hình chữ nhật của đủ 25 ô trên mọi tường tệp dựng (11 cỡ × 5 chủ đề × sáng/tối ở các ca dùng chung hàm) và assert hàng đầu đứng tại mép trên của lưới, khe dọc và khe ngang đồng nhất trong hàng, khe ngang đúng 10 dp khi hàng không co (lề trái bằng lề phải — không thừa cuối hàng), tỉ lệ khe dọc/ngang đúng 1,2, và theo ý (b) của quyết khe chết thì khoảng trống dưới hàng cuối không assert; bảng số đo ghi ra tệp vẫn chỉ chạy khi biến môi trường của thư mục bằng chứng được đặt, nhưng assert chạy bất kể biến đó. Mutant của phép kiểm (hàm layout trừ thêm 3 dp vào bề ngang đầy đủ của mỗi hàng) làm assert đỏ đúng với thông điệp thừa cuối hàng, đã khôi phục. Ca vùng chạm đổi tên thành 'ALB-T1-14 touch-area table: …'. (3c) Hai mục phía soát nêu thêm, kiểm chứng trên code thật đều ĐÚNG và đã sửa: ca độc lập ALB-T1-13 trong `gallery_wall_test.dart` thêm ba hàng còn thiếu của ma trận §3 — T1 (nhãn 'Puzzle 1, Open One'), T7 (nhãn 'Puzzle 24, masterpiece, locked', tên thật vắng cả ở chữ lẫn semantics) và T9 (nhãn 'Puzzle 24, Named Gem, masterpiece, locked'); fixture (ii) của ALB-T1-18 thêm vế tường còn thiếu — save duy nhất trên tranh khóa đang dở `landscapes_1_03` qua đường dữ liệu thật: Home không thẻ Continue và tường mở ở chủ đề mặc định Animals thay vì Landscapes. (nit) Chữ gọi nhầm T8 thành T7 sửa ở bốn chỗ (hai chú thích trong ca ALB-T1-13 của `gallery_wall_test.dart`, một dòng của mục vòng 8275534629 trong classification, một dòng của mục vòng trước trong chính tệp progress này); ba hàng classification còn trạng thái cũ (đoạn UI5-T1-10 về pill, hàng SHV-T1-10, hàng WID-TS-06 về sàn vùng chạm) sửa theo trạng thái đã chốt ở gói 1b mục 1 và mục 11; chú thích sàn ở `gallery_wall_test.dart` viết lại cho khớp assert thật của ca (không assert sàn đã chốt nào; cận >25 ghi rõ là cận kiểm tra tỉnh táo); ca 'ALB-T1-18 switch OFF' dời nguyên văn khỏi nhóm 'WF-02 switch on' sang nhóm riêng đứng tên ALB-T1-18. (đối chiếu nội dung cấm toàn PR) Ba số đếm không tái lập được lẫn nhau vì bộ mẫu của mỗi phía không ghi trong verdict: điều phối 54 dòng/18 tệp, phía soát thô 94 dòng/23 tệp (11 dòng cấm thật sau khi loại dương tính giả theo phía soát), phòng quét lại diff toàn PR so với main chỉ trên dòng thêm bằng bộ mẫu nghiêm đã công bố trong mục mới của classification (tên model/công cụ + tên người) ra 8 dòng/2 tệp — cả 8 đều là tên người trong các mục lịch sử có nhãn của progress và classification, 0 dòng tên model/công cụ; thăm dò nguồn chênh: thêm từ 'chat' vào bộ mẫu ra 76 dòng/23 tệp (đúng 23 tệp như số thô của phía soát — phần lớn là nhãn "quyết chat" bắt buộc, dương tính giả). Số chốt ghi nhận: 8 dòng/2 tệp theo bộ mẫu nghiêm; không dòng nào trong 8 dòng nằm trên các dòng vòng này chạm tới, việc dọn (đổi sang vai) vẫn là việc trước §0 như verdict ghi. (mô tả PR) sửa kèm lượt cập nhật mô tả của head này: dòng số ca của `gallery_wall_test.dart` 53 → 56 (đếm thật ở `2e6904d` là 54 khai báo, nay 56 sau hai ca mới), cụm "danh sách §8 bước 2 khép hết" ở dòng của vòng trước sửa cho đúng trạng thái, câu ALB-T1-14 viết lại theo sự thật mới về ca đo (assert khe chết chạy thật trong suite; bảng số vẫn chỉ ghi khi đặt biến môi trường). Cổng ALBUM-1 tại máy OK; `flutter analyze` sạch; tests.lock khóa lại đúng 4 dòng cho 4 tệp test đổi, giữ 194 mục, verify OK. Full suite tại máy (VM Linux, Flutter 3.50.1): 2.869 ca, TẤT CẢ ĐẠT (2.866 ca của vòng trước + 3 khai báo mới ròng của vòng này: ca ALB-T1-02, fixture (ii) của ALB-T1-18, và ca ALB-T1-07 tách riêng). Lượt chạy trọn vẹn này là lượt VM thứ hai: lượt thứ nhất chạy tới +2309 ca với 0 ca đỏ thì VM khởi động lại giữa chừng làm chết tiến trình chạy (sự kiện −1 duy nhất là lỗi nạp tệp lúc máy sập; tệp đó nạp và đạt độc lập). Kiểm chéo thêm trên PC (Flutter 3.50.1, cây sao chép nguyên văn 7 tệp đổi, hash khớp): 2.867 ca — 2.838 đạt, 29 đỏ; cả 29 ca đỏ đã phân loại là khác biệt nền Windows quen thuộc (26 ca golden lệch pixel: completion 3, jigsaw landscape 2, menu/sound 6, mode-select SAV1-G 2, bộ UI2-T5 13; 3 ca đo mét chữ/bố cục Windows: WID-FS-02, WID-MS-04, WID-JP-28) — không ca nào thuộc 4 tệp vòng này chạm tới, mọi ca mới của vòng đều đạt trên cả hai nền. Commit mã của vòng là `e134bb4`; mục này ghi ở commit progress ngay trên nó. Local filter: không dùng bộ lọc log local — các ca đỏ của lượt PC đã phân loại trực tiếp từ log theo danh sách [E], log VM đọc trực tiếp.
- ALBUM-1 vòng sửa theo verdict soát xác nhận 8282560287 trên head `75fdf48` (02/01/2027): verdict giữ CHỈNH — điểm chặn 1, 2 và phần trong vòng của điểm chặn 4 đã khép; còn hai phát hiện trong điểm chặn 3, điểm chặn 4 mở lại theo đếm lại nội dung cấm, và 5 nit. Vòng này xử lý trọn cả hai phát hiện, điểm chặn 4 và 5/5 nit. (Phát hiện 1 — ALB-T1-02) nửa ca controller tự truyền `chooser` bị thay bằng ca dựng TƯỜNG THẬT (`GalleryWallScreen` — màn thật dựng `WallGlowController` không truyền chooser) với fixture chỉ có hai bức chưa chơi là T1 (mở) và T4 (khóa), đứng cạnh T10 (khóa + đang dở — không thuộc nhóm chưa chơi) và Masterpiece chưa giải; ô đang sáng đọc qua chính `onGlowPickChanged` của màn qua 480 mẫu 250ms, đĩa khóa đếm theo từng mẫu: lượt chỉ chia cho hai bức chưa chơi, cả hai đều được chia, xen kẽ nghiêm ngặt không trùng liên tiếp, mỗi lúc một ô sáng, đĩa đứng đúng khi bức khóa sáng; mutant bỏ vòng lặp chống lặp trong `_pick` của `wall_glow.dart` → ca đỏ đúng ở assert không trùng (deal 2/21); nửa T10 phía dưới nay gỡ cây trước khi dựng tường của mình (trước đó nó đọc tiếp tường đang đứng của nửa đầu — cùng cái bẫy mà chú thích pumpWall của tệp pixel đã nêu). (Phát hiện 2 — ALB-T1-07) thêm ca companion cùng ID trong `gallery_wall_pixel_test.dart`, đo pixel vẽ thật như ca đầu: T10 đo ở khe ngay trên nó trên tường trạng thái (ô phía trên là ô khóa; điểm đọc không ấm lên, và khe trên một bức mở trong cùng ảnh chụp đọc ấm lên — điểm sanity); các trạng thái Masterpiece đo vi sai ở khe bên trái Masterpiece qua bốn fixture `_masterpieceData` — T7 (chưa giải, khóa) và T9 (đã giải, khóa) đọc cùng pixel với điểm không quầng T6 (chưa giải, mở), T8 (đã giải, mở) đọc ấm hơn (sanity); hai mutant trên `_glowForCard` (cho tranh đã giải + khóa sáng quầng; cho tranh khóa + đang dở sáng quầng) đều làm ca đỏ đúng assert tương ứng; chạy cả sáng và tối. (Điểm chặn 4) dọn trọn 12 dòng thật theo đếm lại của verdict ở hai tệp văn bản (progress 7, classification 5 — gồm dòng vòng trước tự liệt kê nguyên văn bộ mẫu) viết lại theo vai, cộng 4 dòng cùng lớp đứng cạnh (ba ở progress, một tiêu đề mục trong classification); quét lại sau dọn trên toàn diff cộng thêm so với main bằng bộ mẫu nghiêm (tên người + tên mô hình/công cụ): **0 dòng theo bộ mẫu đó** — bộ mẫu đó không gồm nhóm consent words, kết quả quét theo bộ mẫu đầy đủ của điều phối ghi ở mục vòng sửa theo verdict 8289648751; phần còn bắt được bởi lưới rộng hơn chỉ là các nhắc `GitHub API` thuần kỹ thuật (không verdict nào tính) và một khớp giả ở hàng SHV-T1-10 của classification (từ thường chứa chuỗi mã múi giờ) — cả hai để nguyên có chủ đích, hàng khớp giả KHÔNG sửa. Ghi rõ về danh sách của verdict: trong 7 dòng progress verdict nêu, dòng đầu tiên đã được kiểm từng token và KHÔNG chứa token nào — cụm chỉ đường soát đứng ở mục kề bên và đã dọn cùng đợt này. (nit a) `checkWall` bỏ điều kiện lề trái: hàng căn giữa nay assert ba quan hệ của fallback (đứng một hàng duy nhất; chiều cao lấp đúng chiều cao lưới; khe = 10dp ở scale suy từ chính lề); không bề mặt §4 nào chạm fallback — toàn tệp real-render vẫn xanh dưới mutant scale fallback 0,9 ngay cả khi checkWall đã tăng cường — nên ba quan hệ được chứng minh trên chính `layoutWallTiles` bằng một ca bằng chứng mới trong cùng tệp (không mang ID, là bằng chứng theo header của tệp); mutant 0,9 làm ca đó đỏ ở quan hệ chiều cao. (nit b) mục vòng 8278284704 ở trên sửa tên chủ đề "Landmarks" → "Landscapes" (fixture đi đường dữ liệu thật đứng trên `landscapes_1_03`). (nit c) "ba chỗ" → "bốn chỗ" ở cả progress và classification. (nit d) header của tệp real-render nay nêu ALB-T1-14 cùng ALB-T1-26 là hai ca mang ID của tệp; hai chú thích của ca ALB-T1-01 trong tệp pixel không còn kể chuyện quầng (mục đích của fixture trắng phẳng ghi lại đúng là nguồn đã biết chính xác cho phép đo không lớp mờ). (nit e) mô tả PR dòng 41 đã gắn nhãn đã chốt cho sàn vùng chạm (mục 11), N3 (mục 16), X8(ii)/(iv) (mục 6), X4 (mục 2 + §7), X5 (mục 7 + §7) và thay đầu mục trung gian cũ của dòng đó; đã đọc ngược xác minh trên PR. Cổng ALBUM-1 tại máy: OK. tests.lock khóa lại đúng 3 dòng (ba tệp test đổi), giữ 194 mục, verify OK trên cây làm việc. **Rà soát trước khi nhờ soát lại:** (1) FULL suite trọn vẹn tại máy (VM) ở cây cuối: **2.871 ca, TẤT CẢ ĐẠT** (head trước 2.869 + 2 ca mới: companion ALB-T1-07 và ca bằng chứng fallback; log `full-suite-8282560287-vm2.log` ngoài repo — lượt chạy đầu bị ngắt bởi VM khởi động lại giữa chừng, đã chạy lại trọn vẹn từ đầu); (2) tự rà toàn bộ diff đối chiếu từng mục verdict 8282560287; (3) mutant: chống lặp của ALB-T1-02, hai mutant `_glowForCard` của ALB-T1-07, mutant scale fallback của nit (a) — tất cả đỏ đúng assert, mã sản phẩm khôi phục nguyên byte sau mỗi mutant (git status ở `lib/` sạch); (4) golden: không golden nào đổi. Analyze sạch. Chưa push — khâu đẩy đi đường điều phối như các lượt trước.
- ALBUM-1 vòng sửa theo verdict soát xác nhận 8289648751 trên head `b321a20` (02/01/2027): verdict xác nhận điểm chặn 1, 2, 3 của verdict 8282560287 ĐÃ KHÉP và giữ CHỈNH vì điểm chặn 4 còn bốn dòng có consent words, cộng một phát hiện mới và ba nit ở mô tả. Vòng này xử lý trọn tất cả. (Điểm chặn 4 — consent words) Bốn dòng verdict kê trong chính tệp này viết lại giữ nguyên sự thật: số 1,35 của tiền lệ ghi là số đã chốt ở §0 #205 điểm H2; bố cục Home của đợt làm lại ghi là bố cục đã chốt; mục 16 của verdict 8132397490 ghi là được tạm qua theo điều kiện gộp #211 trước rồi chạy lại; bước trung gian 1b gọi thẳng tên bước. Hai chỗ đứng cạnh cùng lớp cũng sửa: hai mục vòng trước trích nguyên văn đầu mục cũ của mô tả PR (đầu mục đó đã thay ở vòng 8282560287) nay ghi lại không trích nguyên văn. Mọi câu khẳng định "0 dòng" ở tệp này, ở classification và ở mô tả PR (dòng 3 và 26) sửa thành câu ghi rõ bộ mẫu đã dùng và kết quả quét theo bộ mẫu đó. Quét lại toàn diff cộng thêm của PR so với main bằng BỘ MẪU ĐẦY ĐỦ của điều phối (tên người + tên mô hình/công cụ + consent words): **0 dòng**. (Phát hiện 1 — ALB-T1-02) Ca nay gom tập các ô đã thấy sáng qua cả 480 mẫu và assert tập đó bằng đúng {0, 3} sau vòng lặp; assert này cũng ghim ít nhất một lượt sáng đã đứng trên tường. Mutant làm `litFor` trong `wall_glow.dart` luôn trả về false làm ca đỏ đúng ở assert mới — bản ca trước mutant này vẫn xanh — và mã production đã khôi phục nguyên byte (git status ở `lib/` sạch). (Phát hiện 2 — tên ca companion ALB-T1-07) Tên sửa cho đúng: ca đầu cũng đo ô khóa đã giải (fixture tắt quầng của nó là ô T3 khóa + đã giải, và ô T5 khóa đã giải đứng trên tường trạng thái), tên mới ghi rõ điều đó và ghi rõ ca đầu không gọi tên T9, T10 hay Masterpiece chưa giải. (Phát hiện 3 — T10) Mục vòng 8282560287 trong tệp này và hàng Finding 1 của vòng đó trong classification hết liệt kê T10 vào nhóm chưa chơi (contract §4 ca ALB-T1-02: đang dở không thuộc tập chưa chơi); một hàng cùng lớp ở mục vòng 8278284704 của classification (hàng Blocker 3(a)) cũng sửa cùng đợt và ghi rõ ở đây; chú thích nửa T10 trong chính ca ALB-T1-02 nay ghi rõ luật này. (Nit mô tả) Dòng 26 sửa điều kiện 0,75 dp cho đúng chữ: phép kiểm khe 10 dp trước đó chỉ chạy khi lề trái ≤ 0,75 dp nên hàng căn giữa lọt phép kiểm. Dòng 31 hết gọi X8(iv) là điểm mở: X8(iv) đã chốt ở gói 1b mục 6 là để PR sau. Câu "không bề mặt §4 nào chạm fallback" nay là ASSERT thật trong `checkWall` của `gallery_wall_real_render_test.dart` (cờ hàng căn giữa gom trong lúc kiểm từng tường, assert sau vòng lặp; mọi ca §4 của tệp đều chạy qua `checkWall`), chú thích của ca bằng chứng sửa theo, và toàn tệp real-render xanh với assert mới. Cổng ALBUM-1 tại máy OK; `flutter analyze` sạch; tests.lock khóa lại đúng 3 dòng (ba tệp test đổi), giữ 194 mục, verify OK. **Rà soát trước khi nhờ soát lại:** (1) FULL suite trọn vẹn tại máy (VM Linux, Flutter 3.50.1): **2.871 ca, TẤT CẢ ĐẠT** (số ca giữ nguyên so với vòng trước — vòng này không thêm ca mới, chỉ sửa ca sẵn có; log `full-suite-8289648751-vm2.log` ngoài repo — lượt chạy đầu bị ngắt bởi VM khởi động lại giữa chừng ở +2308 ca với 0 ca đỏ, đã chạy lại trọn vẹn từ đầu); (2) tự rà toàn bộ diff đối chiếu từng mục verdict 8289648751; (3) mutant `litFor` như trên, đỏ đúng assert mới; (4) golden: không golden nào đổi. Chưa push — khâu đẩy đi đường điều phối như các lượt trước. Local filter: không dùng.

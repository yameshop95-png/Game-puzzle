# Contract ALBUM-1 — Dựng phòng tranh ALBUM-UI vào game: tường tranh thay kệ, "tranh tự sáng", erratum SHELF-VIS-1 cho tường

**Trạng thái: BẢN NHÁP CONTRACT (PR contract draft) — chờ Opus soát trên issue #2. Chưa viết test, chưa viết feat.**
Nguồn duyệt: PR #208 (bản nháp ALBUM-UI, head `72d9664`) — verdict **OK 8093262525**, CI 5/5; **§0 của Paul 8101697022** trên đúng head đó (điểm 2: nhận số của bản nháp SHELF-VIS-1 — tranh chưa chơi mờ ~53%, đĩa khóa 18–34dp — làm luật cho bản nháp, erratum chốt lại khi đưa vào game: contract này là erratum đó); xác nhận hai file .webp trong `docs/proposals/NHAN-DIEN-PAPERFOX/` thuộc phạm vi §0 ở **8110489807**; hai tệp NHAN-DIEN-PAPERFOX giữ nguyên văn, contract này không đụng.
**Main nền: `1fdbc2e`** (đã gồm #205 squash `7ac1446` và #208 squash `5ef0646`). Mọi đối chiếu PLAY-1/VINTAGE-PLAY/SHELF-VIS-1 dưới đây đọc từ main này.
Tài liệu nguồn của bản nháp: `docs/proposals/ALBUM-UI.md` (mục 4, 5 điểm 13/27/41, 16, 23) — contract này chỉ chốt thành luật các điểm Paul đã quyết ở §0 #208; điểm nào của bản nháp không có trong §0 thì ghi "ngoài phạm vi" hoặc "điểm mở", không tự nhận.

---

## §0. Tóm tắt một đoạn

Game có thêm **tường phòng tranh** (gallery wall) theo bản nháp ALBUM-UI đã duyệt: mỗi chủ đề một tường treo đủ 25 bức đúng tỉ lệ gốc, thay bề mặt chọn tranh dạng kệ/tile hiện tại trong phạm vi §1. Trên tường áp luật hiển thị mới (erratum SHELF-VIS-1 ở §3): tranh chưa chơi tối đi lúc nằm yên (đã mở: thêm lớp `#0C0804` .42; còn khóa: lớp 40% của game cộng lớp `#0C0804` .22 — tối tổng ~53%), từng bức **tự sáng** ngẫu nhiên hiện đúng màu thật 2,6 giây (tranh khóa thường cũng được chọn; đĩa khóa 18–34dp chỉ hiện trong lượt sáng của tranh khóa; Masterpiece chưa giải không bao giờ được chọn, chỉ hiện "?"), quầng sáng ấm đứng yên sau tranh đã mở được giữ. Tường không ghi tên/ngày/phần trăm/"Masterpiece"; tranh khóa đã giải chỉ có dấu cáo; Masterpiece đã giải hiện lại tranh và tên. Tên tranh trên các bề mặt của bước này luôn hiện đủ, thu chữ, sàn 17; số catalogue ghi cố định "No. N". **Cổng riêng do Paul đặt: trước khi feat được coi là xong, phải có kiểm thử nhầm lẫn khóa/mở với vài người thử thật (§5.3) — kết quả không đạt thì dừng, không tự nới.**

## §1. Phạm vi

**Trong phạm vi:**
1. Tường phòng tranh theo chủ đề (25 bức/chủ đề, đúng tỉ lệ gốc của từng tranh, vừa một màn hình theo cách bản nháp đã dựng và đã kiểm ở các cỡ cửa sổ của ALBUM-UI mục 7/23) thay bề mặt chọn tranh hiện tại cho cùng một chủ đề. Bấm tranh mở được → vào luồng chọn chế độ/chơi như hiện tại; bấm tranh khóa → mở Store như hiện tại. Entitlement, cổng qua cấp 19/25, giá, thứ tự tranh, manifest: **không đổi**.
2. Luật hiển thị trên tường ở §2 (dim, tranh tự sáng, đĩa khóa, dấu cáo, quầng ấm, không nhãn phụ).
3. Luật tên + số catalogue ở §2.5 cho các bề mặt của bước này.
4. Erratum SHELF-VIS-1 ở §3 — **chỉ áp trên tường phòng tranh của bước này** (xem điểm mở X1).

**Ngoài phạm vi (ghi rõ để không rò):**
- Màn chính "Mảnh cuối" với mười bức luân phiên (ALBUM-UI mục 6, §5E điểm 26) — không nằm trong các điểm §0 #208 được điều phối chuyển cho bước này; bước riêng nếu Paul nhận sau.
- Màn hoàn thành, màn chơi, menu, Store, Settings của bản nháp — đã do #205 (VINTAGE-PLAY) chốt và đã gộp; bước này không sửa.
- Chữ PaperFox Berkshire Swash trên bảng gỗ của bản nháp (phông chưa có trong game) — asset/phông mới, không có trong các điểm §0 được chuyển; điểm mở X6.
- `content/`, `manifest.json`, ảnh, truyện: không đổi. Hai tệp NHAN-DIEN-PAPERFOX và toàn bộ `docs/proposals/` giữ nguyên văn.
- Chế độ Words, kéo thả trên tường, "Next painting": không có trong bước này.

## §2. Luật chốt

### §2.1 Độ tối lúc nằm yên (số của §0 điểm 2, chốt thành luật game)

Trên tường, lúc nằm yên (không phải lượt sáng của bức đó):
- Tranh **đã giải** hoặc **đang dở**: không lớp tối thêm nào.
- Tranh **mở được, chưa chơi** (free/đã mua, chưa giải, không phải bức đang dở): thêm một lớp `#0C0804` độ đục **.42** trên tranh đủ màu. Tranh vẫn đủ màu, chỉ tối đi; cấm trắng đen, cấm filter/blur/shader.
- Tranh **còn khóa, chưa chơi**: lớp `#140F0A` **40%** của game (SHELF-VIS-1 §2.1, giữ nguyên) **cộng** lớp `#0C0804` độ đục **.22** → tối tổng **~53%** (1 − 0,60 × 0,78 = 0,532). Đây là số Paul đã chọn ở §0 #208 điểm 2, thay "dim 40%" của SHELF-VIS-1 **trên tường này** (erratum §3).
- Tranh **khóa, đã giải**: giữ lớp 40% như dòng T5 của SHELF-VIS-1, **không** lớp .22, **không** vào lượt sáng; dấu hiệu duy nhất là dấu cáo (§2.4) — erratum §3 mục E3.
- **Masterpiece chưa giải**: nền đen + "?" như SHELF-VIS-1 §2.2, không lớp tối thêm, không bao giờ vào lượt sáng.
- Mọi lớp trên đây giống hệt light/dark, không phân nhánh brightness, không đọc token theo mode (giữ nguyên tắc bất biến mode của SHELF-VIS-1 §2.1; test đo pixel cả hai mode như §4).

### §2.2 Tranh tự sáng (theo ALBUM-UI mục 23, đã được Paul nhận ở §0 #208)

- Mỗi lượt chọn **ngẫu nhiên một** bức chưa chơi có tâm nằm trong màn hình, **không trùng** bức vừa sáng; mỗi lúc chỉ một bức sáng.
- Nhịp một lượt: lớp tối tan trong **1,8s** → giữ sáng **2,6s** → tối lại trong **1,1s**; bức kế bắt đầu sáng **1,3s** sau khi bức trước bắt đầu tối lại. Lượt đầu chờ **2,5s** sau khi vào tường (mở phòng tranh hoặc đổi phòng).
- Lúc sáng, tranh hiện **đúng màu thật**: không tăng sáng, không filter, không lớp nào đè lên tranh. (Số đo của bản nháp: lệch độ sáng vùng giữa tranh lúc sáng so với lúc đã giải ≤ 0,4/255 — test của bước này đo lại trên widget thật, §4.)
- **Tranh khóa thường được chọn.** Trong lượt sáng của tranh khóa: lớp 40% và lớp .22 đều tan hết, **đĩa khóa hiện ở tâm tranh** (§2.3); hết lượt, hai lớp trở lại và đĩa ẩn.
- **Masterpiece chưa giải không bao giờ được chọn** (không lộ tranh trước khi giải, SHELF-VIS-1 §2.2).
- Còn đúng một bức chưa chơi: bức đó sáng và đứng yên. Không còn bức nào chưa chơi: không bức nào tối thêm (mọi tranh đã giải/đang dở hiện rõ).
- **Reduce Motion**: một bức sáng ngay khi tường hiện (không chờ 2,5s) rồi đứng yên — không chuyển, không đổi lượt.
- Trang bị ẩn thì lượt chờ; rời tường thì dừng. Lượt sáng không vẽ gì ra ngoài khung tranh (quầng ấm ở §2.4 là lớp đứng yên riêng, không đổi theo lượt).

### §2.3 Đĩa khóa trên tường (số của §0 điểm 2)

- Đĩa khóa trên tường chỉ hiện **trong lượt sáng** của tranh khóa chưa chơi; lúc nằm yên tranh khóa **không** có đĩa (erratum §3 mục E4 — chỗ này đi ngược SHELF-VIS-1 §0.1 "có ổ khoá đè trên", Paul đã mở lại bằng §0 #208).
- Cạnh đĩa = **.36 × cạnh ngắn của tranh, kẹp trong 18–34dp** (thay 36dp cố định của SHELF-VIS-1 §2.1 trên tường này).
- Màu: mặt kem `#FAF5EA`, viền mực `#2E2620` — giữ hai màu cố định của SHELF-VIS-1 §2.1, giống hệt hai mode. (Bề rộng viền và tỉ lệ hình khóa trong đĩa: bản nháp dùng viền 1 và hình khóa rộng 56% đĩa, lệch §2.1 (1,5dp / `Icons.lock` 20dp) — điểm mở X3, không tự chốt.)
- Đĩa không tạo node semantics/gesture riêng; bấm tranh khóa vẫn mở Store, TalkBack vẫn đọc locked như SHELF-VIS-1 §3.

### §2.4 Dấu hiệu trên tường

- Tường **không ghi** tên tranh, ngày, phần trăm, chữ "Masterpiece" trên bất cứ ô nào.
- Tranh **đã giải**: hiện tranh rõ; tranh đã giải mà đang khóa (mất quyền) chỉ thêm **dấu cáo** (ảnh cáo chính thức của game, thu nhỏ trong khung tròn, không vẽ lại) — không đĩa, không mộc khác.
- **Masterpiece đã giải**: hiện lại tranh và tên như tranh thường đã giải.
- Đang dở: giữ dấu hiệu của bản nháp đã duyệt (dấu mảnh gỗ của tranh đang dở giữ như cũ theo lời Paul trong chat ghi ở ALBUM-UI mục 23); phần trăm không ghi số trên tường.
- **Quầng sáng ấm** đứng yên sau mỗi tranh đã mở (lớp `.pool` của bản nháp): giữ. Quầng nằm sau tranh và khung giấy, không đổi điểm ảnh nào của tranh, không đổi theo lượt sáng. (SHELF-VIS-1 không nói tới lớp sau tranh; đây là phần tử mới của tường, Paul duyệt cùng §0 #208.)

### §2.5 Tên tranh và số catalogue

- Tên tranh trên các bề mặt của bước này (nhãn xem tranh/màn xem bức được mở từ tường) **luôn hiện đủ, không cắt, không "…"**: thu cỡ chữ xuống, **sàn 17** (cỡ nhìn thấy; cách tính theo tiền lệ PLAY-1/VINTAGE-PLAY đã chốt ở #205). Tên tác giả bỏ phần trong ngoặc như hiện tại.
- Số catalogue ghi cố định dạng **"No. N"** (N là số thứ tự của tranh trong chủ đề), không đổi theo trạng thái.
- Tên trong lúc chơi và ở màn hoàn thành vẫn theo luật #205 đã gộp — bước này không sửa (điểm mở X4 về nhãn dưới ô tường: bản nháp không ghi tên trên tường, §2.4 thắng).

## §3. Erratum SHELF-VIS-1 (chỉ áp trên tường phòng tranh của ALBUM-1)

SHELF-VIS-1 §0.1 ghi các quyết 15–19/12/2026 là "đã chốt trước (không mở lại)". §0 #208 của Paul (8101697022, điểm 2 và các điểm về tường) **mở lại chính các quyết đó cho bề mặt tường này**. Erratum kê khai từng chỗ:

- **E1.** SHELF-VIS-1 §0.1 mục 1 + bảng §3 dòng T1 ("mở được chưa giải → rõ, không mờ"): trên tường, tranh mở chưa chơi có lớp .42 lúc nằm yên (§2.1). Ngoài tường, T1 giữ nguyên.
- **E2.** SHELF-VIS-1 §0.1 mục 4 + §2.1 ("một lớp duy nhất, alpha 0,40") + dòng T4: trên tường, tranh khóa chưa chơi tối tổng ~53% (40% + .22), và trong lượt sáng của nó cả hai lớp đều tan (§2.1, §2.2).
- **E3.** Dòng T5 ("dim 40% + đĩa khoá tâm, không mộc"): trên tường, tranh khóa đã giải giữ 40% nhưng **không đĩa**, và **chỉ có dấu cáo** theo quyết #208 — "lock thắng, không mộc" không áp trên tường.
- **E4.** §0.1 mục 1–2 ("có ổ khoá đè trên" thường trực) + §2.1 (đĩa 36dp): trên tường, đĩa chỉ hiện trong lượt sáng, cạnh .36 cạnh ngắn kẹp 18–34dp (§2.3).
- **E5.** §2.2 (Masterpiece): giữ nguyên toàn bộ cho Masterpiece chưa giải (đen + "?", giấu tên, không vẽ tranh); bổ sung: Masterpiece đã giải hiện lại tranh + tên (§2.4) — khớp dòng T8 hiện hành, kê khai để khỏi hiểu lầm là đổi.
- Các bề mặt SHELF-VIS-1 khác (triptych/folio ở theme_select, tile ngoài tường nếu còn) **không đổi** bởi erratum này — xem điểm mở X1.

Sửa-khoá test dự kiến (kê khai trước, chi tiết ở PR test): các ca SHV-T1-* đo T1/T4/T5 và đĩa 36dp trên bề mặt cũ **chỉ sửa trong phạm vi ô tường** nếu PR feat thay đúng bề mặt đó; ca nào đỏ ngoài kê khai ở PR test thì dừng xin phân xử (§6), không tự sửa-khoá.

## §4. Kế hoạch test (viết ở PR test sau khi contract được OK; ở đây chỉ ghim ID và kết quả đo)

Nguyên tắc như SHELF-VIS-1 §4: đo **kết quả nhìn thấy** (pixel qua widget production thật, ảnh tổng hợp đã biết, sanity ô mở = gốc ±2/255 trước mọi ca), **cả light và dark**, chênh hai mode ≤2/255, bề mặt phone ~390 / tablet 768 dọc / 1024–1180 ngang / desktop — nói rõ bề mặt nào render thật, bề mặt nào audit code.

- **ALB-T1-01 Nằm yên — pixel dim:** ô mở chưa chơi = gốc phủ `#0C0804` .42 ±2/255; ô khóa chưa chơi = phủ 40% rồi .22 (tổng ~53%) ±2/255; ô đã giải/đang dở = gốc ±2/255; ô khóa đã giải = đúng 40%, không .22. Light + dark.
- **ALB-T1-02 Lượt sáng — chọn đúng tập:** bức được chọn luôn chưa chơi, không Masterpiece, tâm trong màn, không trùng bức trước; mỗi lúc tối đa một bức sáng. (Thời gian mô phỏng bằng fake clock/điều khiển test, không chờ thật.)
- **ALB-T1-03 Lượt sáng — màu thật:** lúc giữ sáng, điểm mẫu của tranh = gốc ±2/255 (mở) và với tranh khóa = gốc ±2/255 ngoài vùng đĩa; hết lượt trở lại đúng số §2.1.
- **ALB-T1-04 Đĩa khóa trên tường:** chỉ hiện trong lượt sáng của tranh khóa chưa chơi; cạnh = .36 × cạnh ngắn kẹp [18, 34]dp ±1dp tại ít nhất 3 cỡ tranh (dưới kẹp, giữa, trên kẹp); tâm đĩa trùng tâm tranh ±1dp; mặt kem/viền mực đúng §2.3; nằm yên: đếm đĩa trên tường = 0.
- **ALB-T1-05 Masterpiece:** chưa giải — không Image/thumb trong cây ô, nền đen + "?", tên thật vắng mặt ở Text + semantics, không bao giờ được chọn sáng (chạy nhiều lượt mô phỏng); đã giải — tranh + tên hiện.
- **ALB-T1-06 Dấu hiệu tường:** không Text nào trên tường chứa tên/ngày/phần trăm/"Masterpiece"; tranh khóa đã giải chỉ có dấu cáo (đúng asset cáo chính thức), không đĩa, không phần trăm.
- **ALB-T1-07 Quầng ấm:** có lớp quầng sau tranh đã mở, không có sau tranh chưa mở; pixel của tranh không đổi vì quầng (điểm mẫu trên tranh = số đo §2.1/§2.2 như không quầng).
- **ALB-T1-08 Tên + "No. N":** tên dài nhất (145 ký tự, `landscapes_1_10`) hiện đủ không "…" ở bề mặt xem tranh, cỡ nhìn thấy ≥17 tại các bề mặt §4; chuỗi "No. N" đúng số thứ tự, không đổi theo trạng thái khóa/giải.
- **ALB-T1-09 Reduce Motion + biên tập rỗng:** Reduce Motion — đúng một bức sáng ngay, không đổi lượt; còn một bức chưa chơi — sáng đứng yên; không còn bức chưa chơi — không lớp .42/.22 nào trên tường.
- **ALB-T1-10 Luồng không đổi:** bấm tranh mở → đúng luồng hiện tại; bấm tranh khóa → Store; cổng 19/25 và entitlement đọc từ cùng nguồn hiện tại (không hằng số mới).
- **Mutant bắt buộc** (chạy thật, báo ca đỏ, không commit mutant): bỏ lớp .42 · bỏ lớp .22 (về 40%) · sáng tăng sáng/filter · Masterpiece được chọn sáng · đĩa hiện thường trực · đĩa 36dp cố định (bỏ kẹp 18–34) · khóa đã giải hiện đĩa/mất cáo · tên bị cắt "…" · quầng đè lên tranh (đổi pixel tranh).

## §5. Nghiệm thu

1. **CI + evaluate tại máy** xanh trên head feat; diff `test/` + `harness/tests.lock` giữa PR test và PR feat rỗng (trừ sửa-khoá kê khai ở §3).
2. **A23 thật, light + dark, dọc + ngang:** tường từng chủ đề, dim/sáng đúng mắt, cuộn mượt, bấm khóa ra Store, bấm mở vào chơi; kiểm entitlement trước khi chẩn đoán (bài học SHELF-VIS-1 §1).
3. **Kiểm thử nhầm lẫn khóa/mở (điều kiện của Paul, cổng cứng trước khi coi feat là xong):** cho **vài người thật** (không phải người dựng) nhìn tường ở trạng thái nằm yên và trong lượt sáng, hỏi từng ô khóa hay mở được; tỉ lệ nhầm và các ô bị nhầm phải ghi số, đăng lên issue #2. Người thử nhầm lẫn đáng kể giữa khóa và mở (đặc biệt: tưởng tranh khóa đang sáng là đã mở, hoặc tưởng tranh mở đang tối là khóa) → **dừng, báo Paul/Opus, không tự sửa luật số** (§6). Cách tổ chức buổi thử (số người, câu hỏi, bề mặt) kê ở PR test/feat để Opus soát trước khi chạy.
4. **Mắt Paul trên A23 là phán cuối** về dim ~53%, đĩa 18–34dp và cảm giác "tranh tự sáng" trên máy thật, như lệ SHELF-VIS-1 §6.

## §6. Luật dừng

Dừng và trình lại, không tự nới: ca test cũ đỏ ngoài kê khai §3 · kiểm thử nhầm lẫn §5.3 không đạt · pixel hai mode chênh >2/255 vì nền tảng (ghi số đo) · phải đụng `content/`/manifest/entitlement/giá mới làm được · điểm mở X1–X6 bị Opus/Paul phán khác phần dự thảo này (sửa contract trước, không sửa code trước).

## §7. Điểm mở — ghi rõ, chờ Opus/Paul phán, contract không tự quyết

- **X1. Phạm vi erratum:** erratum §3 dự thảo chỉ áp trên tường mới; SHELF-VIS-1 còn governs triptych/folio và mọi tile ngoài tường. Nếu chủ ý của §0 #208 là thay luật hiển thị cho **mọi** bề mặt chọn tranh, phạm vi erratum và sửa-khoá test lớn hơn nhiều — nhờ Opus đối chiếu §0 8101697022 và phán; phòng không tự mở rộng.
- **X2. Tường thay bề mặt nào:** dự thảo: tường thay màn chọn tranh của một chủ đề (puzzle_select). Theme_select (folio/triptych) giữ nguyên. Nếu Paul muốn tường thay cả tầng chọn chủ đề, đó là phạm vi khác.
- **X3. Chi tiết đĩa:** viền 1 (bản nháp) vs 1,5dp (SHELF-VIS-1 §2.1); hình khóa 56% đĩa (bản nháp) vs `Icons.lock` 20dp (§2.1). §0 điểm 2 chỉ chốt cạnh đĩa 18–34dp; hai số kia chưa ai chốt cho tường.
- **X4. Nhãn tên trên tường:** §2.4 theo bản nháp (tường không ghi tên) — nhưng luật "tên luôn đủ, sàn 17" của Paul vốn nói về nhãn tên; nếu Paul muốn tường có nhãn tên dưới ô, §2.4 và §2.5 phải viết lại. Dự thảo giữ đúng bản nháp đã duyệt.
- **X5. Số đo thời gian lượt sáng** (1,8s / 2,6s / 1,1s / 1,3s / chờ đầu 2,5s) lấy nguyên văn ALBUM-UI mục 23 (lời chat 25/12, đã nhận cùng "Tranh tự sáng" ở §0 #208) — kê ra để Opus xác nhận đây là luật, không phải số đo mô tả của bản nháp.
- **X6. Phông Berkshire Swash + bảng gỗ màn chính** của bản nháp: ngoài phạm vi (§1); muốn đưa vào phải có điểm §0 riêng và contract/asset riêng.

## §8. Thứ tự chồng việc

1. PR contract này (draft) → Opus soát → sửa theo verdict.
2. PR test: test ALB-T1-* viết trước, khóa hash `harness/tests.lock`; kê khai sửa-khoá SHV-T1-* nếu có.
3. PR feat: dựng tường + luật §2; evaluate xanh tại máy; cổng §5.3 chạy trước khi xin verdict feat; A23 §5.2.
4. §0 của Paul trên head feat cuối + code-owner 3 khóa như lệ thường; Claude merge.

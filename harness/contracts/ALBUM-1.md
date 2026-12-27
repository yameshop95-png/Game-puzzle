# Contract ALBUM-1 — Dựng phòng tranh ALBUM-UI vào game: tường tranh thay màn chọn tranh, "tranh tự sáng", erratum SHELF-VIS-1 cho tường

**Trạng thái: BẢN NHÁP CONTRACT (PR contract draft) — vòng sửa 1 theo verdict API Opus CHỈNH 8114969167 (8 mục chặn). Chưa viết test, chưa viết feat.**
Nguồn duyệt: PR #208 (bản nháp ALBUM-UI, head `72d9664`) — verdict **OK 8093262525**, CI 5/5; **§0 của Paul 8101697022** trên đúng head đó; xác nhận hai file .webp trong `docs/proposals/NHAN-DIEN-PAPERFOX/` thuộc phạm vi §0 ở **8110489807**; hai tệp NHAN-DIEN-PAPERFOX giữ nguyên văn, contract này không đụng.
**Hiệu lực của erratum: erratum §3 của contract này chỉ có hiệu lực khi Paul duyệt chính ALBUM-1** (ở bước §0 trên head feat cuối, §8) — trước lúc đó mọi số erratum dưới đây là dự thảo đã soạn để Paul duyệt, không phải luật đang chạy. Paul đã "Ok sửa đi" hướng sửa theo verdict 8114969167 trong chat ngày 27/12/2026 — đó là lệnh sửa contract, chưa phải duyệt ALBUM-1.
**Main nền: `1fdbc2e`** (đã gồm #205 squash `7ac1446` và #208 squash `5ef0646`). Mọi đối chiếu PLAY-1/VINTAGE-PLAY/SHELF-VIS-1 dưới đây đọc từ main này.
Tài liệu nguồn của bản nháp: `docs/proposals/ALBUM-UI.md` (mục 4, 5 điểm 13/27/41, 16, 23). **Quy ước ghi nguồn trong contract này:** mỗi luật ghi một trong ba nhãn — "§0 nói rõ" (có chữ trong §0 8101697022), "số của bản nháp, chờ Paul duyệt ALBUM-1" (có trong ALBUM-UI đã duyệt ở #208 nhưng §0 không nêu), hoặc "nguồn khác + số comment". Không luật nào được ghi là của §0 nếu §0 không nói.

---

## §0. Tóm tắt một đoạn

Game có thêm **tường phòng tranh** (gallery wall) theo bản nháp ALBUM-UI đã duyệt: mỗi chủ đề một tường treo đủ 25 bức đúng tỉ lệ gốc, thay màn chọn tranh của một chủ đề (puzzle_select) trong phạm vi §1 — tầng chọn chủ đề (theme_select, folio/triptych/ngăn) giữ nguyên (X2 đã chốt, §1). Trên tường áp luật hiển thị mới (erratum SHELF-VIS-1 ở §3, chỉ có hiệu lực khi Paul duyệt ALBUM-1): tranh **mở được chưa chơi** tối đi lúc nằm yên bằng lớp `#0C0804` .42 (số của bản nháp — chờ Paul duyệt ALBUM-1); tranh **còn khóa chưa chơi** tối tổng ~53% (lớp 40% của game cộng lớp `#0C0804` .22 — §0 điểm 2 nói rõ); từng bức **tự sáng** ngẫu nhiên hiện đúng màu thật 2,6 giây (2,6s là §0 điểm 1 nói rõ; tranh khóa thường cũng được chọn; đĩa khóa .36 cạnh ngắn kẹp 18–34dp — §0 điểm 2 nói rõ — chỉ hiện trong lượt sáng của tranh khóa; Masterpiece chưa giải không bao giờ được chọn, chỉ hiện "?"); quầng sáng ấm đứng yên sau tranh mở được giữ (phần tử của bản nháp, chờ Paul duyệt ALBUM-1). Tường không ghi tên/ngày/phần trăm/"Masterpiece" trên ô; tranh khóa đã giải chỉ có dấu cáo (bản nháp); Masterpiece đã giải hiện lại tranh trên tường, tên trở lại ở các bề mặt có nhãn (§2.5) — tường vẫn không in tên. Tên tranh trên các bề mặt có nhãn của bước này luôn hiện đủ, thu chữ, sàn 17; số catalogue ghi cố định "No. N" (bản nháp, chờ Paul duyệt ALBUM-1). **Cổng riêng do Paul đặt: trước khi gộp PR feat, phải có kiểm thử nhầm lẫn khóa/mở với vài người thử thật (§5.3) — kết quả không đạt thì dừng, không tự nới; ngưỡng số của cổng là điểm mở X7, có bộ số đề xuất ở §5.3 chờ Paul chốt.**

## §1. Phạm vi

**Trong phạm vi:**
1. Tường phòng tranh theo chủ đề (25 bức/chủ đề, đúng tỉ lệ gốc của từng tranh, vừa một màn hình ở các bề mặt §4 — như bản nháp đã dựng và đã kiểm ở các cỡ cửa sổ của ALBUM-UI mục 7/23) **thay màn chọn tranh của một chủ đề (puzzle_select)**. **X2 đã chốt: chỉ thay puzzle_select; theme_select (folio/triptych/ngăn, Desk Continue/Suggested) giữ nguyên từng pixel và từng luồng.**
   Đường đi thật (chốt để hết mâu thuẫn "thay kệ" vs "chỉ thay puzzle_select"): người chơi chọn chủ đề ở theme_select như hiện tại (bấm folio mở ngăn như hiện tại, SHELF-VIS-1 §0.2 mục 6 giữ nguyên) → thay vì vào màn puzzle_select cũ thì vào **tường của chủ đề đó** → bấm tranh mở được → vào luồng chọn chế độ/chơi như hiện tại; bấm tranh khóa → mở Store như hiện tại; **Back từ tường → về theme_select** như Back của puzzle_select hiện tại. **"Đổi phòng"** trong contract này nghĩa là: rời tường của một chủ đề, về theme_select, rồi vào tường của chủ đề khác — mỗi lần vào tường (mở phòng hoặc đổi phòng) nhịp lượt sáng chờ lại từ đầu (§2.2). **Vừa một màn hình:** tại mọi bề mặt §4, 25 bức nằm trọn trong một màn hình, **không cuộn**; cửa sổ nhỏ hơn bề mặt nhỏ nhất của §4 nằm ngoài phạm vi bước này (không tự chế luật cuộn). Entitlement, cổng qua cấp 19/25, giá, thứ tự tranh, manifest: **không đổi**.
2. Luật hiển thị trên tường ở §2 (dim, tranh tự sáng, đĩa khóa, dấu cáo, quầng ấm, không nhãn phụ).
3. Luật tên + số catalogue ở §2.5 cho các bề mặt có nhãn được mở từ tường (chỉ đích danh ở §2.5).
4. Erratum SHELF-VIS-1 ở §3 — **chỉ áp trên tường phòng tranh của bước này** (X1 đã chốt, §7).

**Ngoài phạm vi (ghi rõ để không rò):**
- Màn chính "Mảnh cuối" với mười bức luân phiên (ALBUM-UI mục 6, §5E điểm 26) — không nằm trong các điểm §0 #208 được điều phối chuyển cho bước này; bước riêng nếu Paul nhận sau.
- Màn hoàn thành, màn chơi, menu, Store, Settings của bản nháp — đã do #205 (VINTAGE-PLAY) chốt và đã gộp; bước này không sửa. Các quy tắc cửa sổ nhỏ của #205 thuộc màn chơi/màn hoàn thành, **không áp cho tường** của bước này; tường áp các bề mặt §4.
- Chữ PaperFox Berkshire Swash trên bảng gỗ của bản nháp (phông chưa có trong game) — asset/phông mới, không có trong các điểm §0 được chuyển; điểm mở X6 (để sau).
- `content/`, `manifest.json`, ảnh, truyện: không đổi. Hai tệp NHAN-DIEN-PAPERFOX và toàn bộ `docs/proposals/` giữ nguyên văn.
- Chế độ Words, kéo thả trên tường, "Next painting": không có trong bước này.

## §2. Luật chốt

### §2.1 Độ tối lúc nằm yên

Trên tường, lúc nằm yên (không phải lượt sáng của bức đó). Thứ tự ưu tiên khi một bức rơi vào nhiều dòng: (1) Masterpiece chưa giải → dòng Masterpiece; (2) còn khóa → dòng khóa tương ứng (khóa thắng đang dở, theo tiền lệ SHELF-VIS-1 §3 dòng ưu tiên 2); (3) còn lại → dòng mở. Ma trận đầy đủ ở §3.

- Tranh **đã giải** hoặc **đang dở** (mở được): không lớp tối thêm nào.
- Tranh **mở được, chưa chơi** (free/đã mua, chưa giải, không phải bức đang dở): thêm một lớp `#0C0804` độ đục **.42** trên tranh đủ màu. Tranh vẫn đủ màu, chỉ tối đi; cấm trắng đen, cấm filter/blur/shader. *(Việc làm tối tranh chưa chơi lúc nằm yên: §0 điểm 1 nói rõ — "tranh chưa chơi giữ đủ màu, tối đi lúc nằm yên", không giới hạn ở tranh khóa. Con số .42: số của bản nháp, ALBUM-UI mục 23 "Cách tường sáng" — §0 không nêu; Paul đã Ok hướng sửa trong chat 27/12/2026, chờ Paul duyệt chính ALBUM-1 mới là luật.)*
- Tranh **còn khóa, chưa chơi**: lớp `#140F0A` **40%** của game (SHELF-VIS-1 §2.1, giữ nguyên) **cộng** lớp `#0C0804` độ đục **.22** → tối tổng **~53%** (1 − 0,60 × 0,78 = 0,532). *(§0 điểm 2 nói rõ: Paul nhận số của bản nháp SHELF-VIS-1 cho bề mặt tường này — tối ~53% thay "dim 40%" của SHELF-VIS-1 trên tường; erratum §3, hiệu lực khi Paul duyệt ALBUM-1.)*
- Tranh **khóa, đã giải**: giữ lớp 40% như dòng T5 của SHELF-VIS-1, **không** lớp .22, **không** vào lượt sáng; dấu hiệu duy nhất là dấu cáo (§2.4) — erratum §3 mục E3.
- Tranh **khóa, đang dở** (có save nhưng mất quyền): khóa thắng — hiển thị như tranh khóa chưa chơi (40% + .22), **không** dấu mảnh gỗ, **không** vào lượt sáng (đang dở không thuộc tập "chưa chơi" của §2.2); bấm → Store. Hàng riêng trong ma trận §3 (dòng T10).
- **Masterpiece chưa giải**: nền đen + "?" như SHELF-VIS-1 §2.2, không lớp tối thêm, không bao giờ vào lượt sáng.
- Mọi lớp trên đây giống hệt light/dark, không phân nhánh brightness, không đọc token theo mode (giữ nguyên tắc bất biến mode của SHELF-VIS-1 §2.1; test đo pixel cả hai mode như §4).

### §2.2 Tranh tự sáng (ALBUM-UI mục 23; §0 #208 điểm 1 nhận ý chính)

- Mỗi lượt chọn **ngẫu nhiên một** bức **chưa chơi** có tâm nằm trong màn hình, **không trùng** bức vừa sáng; mỗi lúc chỉ một bức sáng. Tập chọn tính trên toàn tường của chủ đề; "chưa chơi" không tính Masterpiece chưa giải (nó không bao giờ được chọn — xem dưới) và không tính bức đang dở hay đã giải.
- Nhịp một lượt: lớp tối tan trong **1,8s** → giữ sáng **2,6s** → tối lại trong **1,1s**; bức kế bắt đầu sáng **1,3s** sau khi bức trước bắt đầu tối lại. Lượt đầu chờ **2,5s** sau khi vào tường (mở phòng tranh hoặc đổi phòng). *(2,6s: §0 điểm 1 nói rõ. Bốn số 1,8 / 1,1 / 1,3 / 2,5s: số của bản nháp, ALBUM-UI mục 23 "Cách tường sáng" — §0 và lời chat 25/12 chỉ nêu 2,6s; chờ Paul duyệt ALBUM-1, điểm mở X5.)*
- Lúc sáng, tranh hiện **đúng màu thật**: không tăng sáng, không filter, không lớp nào đè lên tranh — **trừ đĩa khóa ở §2.3**, vốn hiện ở tâm trong lượt sáng của tranh khóa. (Số đo của bản nháp: lệch độ sáng vùng giữa tranh lúc sáng so với lúc đã giải ≤ 0,4/255 — test của bước này đo lại trên widget thật, §4.)
- **Tranh khóa thường được chọn** (§0 điểm 1 nói rõ). Trong lượt sáng của tranh khóa: lớp 40% và lớp .22 đều tan hết, **đĩa khóa hiện ở tâm tranh** (§2.3); hết lượt, hai lớp trở lại và đĩa ẩn.
- **Masterpiece chưa giải không bao giờ được chọn** (không lộ tranh trước khi giải, SHELF-VIS-1 §2.2).
- Còn đúng một bức chưa chơi hợp lệ: bức đó sáng và đứng yên. Không còn bức nào chưa chơi hợp lệ: không bức nào tối thêm (mọi tranh đã giải/đang dở hiện rõ). Hai câu này **không tính Masterpiece chưa giải**: nếu chỉ còn Masterpiece chưa giải là chưa chơi thì coi như không còn bức hợp lệ nào. (Vì tường vừa một màn hình ở §4, mọi bức trên tường đều có tâm trong màn hình; quy tắc "tâm trong màn hình" vẫn là tiêu chí chọn ghi ở đây để PR test đo đúng.)
- **Reduce Motion**: một bức sáng ngay khi tường hiện (không chờ 2,5s) rồi đứng yên — không chuyển, không đổi lượt.
- Trang bị ẩn thì lượt chờ; rời tường thì dừng. Lượt sáng không vẽ gì ra ngoài khung tranh (quầng ấm ở §2.4 là lớp đứng yên riêng, không đổi theo lượt).

### §2.3 Đĩa khóa trên tường (§0 điểm 2 nói rõ cạnh đĩa; chi tiết còn lại chờ Paul chốt — X3)

- Đĩa khóa trên tường chỉ hiện **trong lượt sáng** của tranh khóa chưa chơi; lúc nằm yên tranh khóa **không** có đĩa (erratum §3 mục E4 — chỗ này đi ngược SHELF-VIS-1 §0.1 "có ổ khoá đè trên", Paul đã mở lại bằng §0 #208 cho bản nháp này; hiệu lực khi Paul duyệt ALBUM-1). **Thời điểm hiện/ẩn trong lượt:** đĩa xuất hiện ở đầu lượt (cùng lúc lớp tối bắt đầu tan) và biến mất ở cuối pha tối lại; trong pha giữ sáng đĩa hiện đầy đủ, độ đục của đĩa không đổi theo pha (đĩa là dấu hiệu đọc rõ, không tan theo lớp tối). Test ALB-T1-04 đo đĩa ở pha giữ sáng.
- Cạnh đĩa = **.36 × cạnh ngắn của tranh, kẹp trong 18–34dp** (§0 điểm 2 nói rõ; thay 36dp cố định của SHELF-VIS-1 §2.1 — số 36dp đó được duyệt ở SHELF-VIS-1 §0.2 mục 5 và §2.1 — trên tường này).
- Màu: mặt kem `#FAF5EA`, viền mực `#2E2620` — giữ hai màu cố định của SHELF-VIS-1 §2.1, giống hệt hai mode.
- **Bề rộng viền và hình khóa trong đĩa:** bản nháp dùng **viền 1dp** và **hình khóa rộng 56% đĩa** (ALBUM-UI mục 5 điểm 41), lệch SHELF-VIS-1 §2.1 (viền 1,5dp / `Icons.lock` 20dp). Contract ghi số của bản nháp (viền 1dp, hình khóa 56%) và đánh dấu **chờ Paul chốt khi duyệt ALBUM-1** (điểm mở X3) — lưu ý của verdict 8114969167: icon 20dp không vừa đĩa 18dp ở đầu kẹp dưới, và 56% ≈ 20/36 của SHELF-VIS-1, nên hai ứng viên thực chất là "viền 1 + hình 56%" (bản nháp) hoặc "viền 1,5 + hình theo tỉ lệ" — không giữ nguyên văn 20dp được ở mọi cạnh đĩa.
- Đĩa trên tường dùng **chung một widget đĩa** với triptych/tile theo SHELF-VIS-1 §2.4 (một đặc tả, một chỗ sửa), widget nhận tham số cạnh/viền/hình khóa; tường không tạo widget đĩa thứ hai. Các tham số riêng của tường chốt ở X3.
- Đĩa không tạo node semantics/gesture riêng; bấm tranh khóa vẫn mở Store, TalkBack vẫn đọc locked như SHELF-VIS-1 §3.

### §2.4 Dấu hiệu trên tường

- Tường **không ghi** tên tranh, ngày, phần trăm, chữ "Masterpiece" trên bất cứ ô nào. (Luật của bản nháp đã duyệt ở #208; chờ Paul duyệt ALBUM-1.)
- Tranh **đã giải** (mở được): hiện tranh rõ, không dấu hiệu nào trên ô. Mộc PF và ngày hoàn thành của SHELF-VIS-1 (dòng T3) **không áp trên tường** — erratum §3 mục E7.
- Tranh **khóa, đã giải**: chỉ thêm **dấu cáo** (ảnh cáo chính thức của game, thu nhỏ trong khung tròn ở góc ô như bản nháp ALBUM-UI mục 23, không vẽ lại) — không đĩa, không mộc, không phần trăm. *(Dấu cáo: phần tử của bản nháp — §0 8101697022 không nhắc dấu cáo; chờ Paul duyệt ALBUM-1. Cỡ dấu cáo: bản nháp không ghi số; chốt số đo ở PR test, không tự chế số ở contract.)*
- **Masterpiece đã giải**: hiện lại **tranh** trên tường như tranh thường đã giải — **không** in tên trên ô (dòng 1 của mục này thắng trên tường), không mộc vàng, không pill/viền vàng, không ngày. Tên thật trở lại ở các bề mặt có nhãn (§2.5), như SHELF-VIS-1 §2.2 "giải xong tên trở lại". Xem erratum E5 (§3) — dòng này **không** "khớp dòng T8" của kệ, vì T8 có mộc vàng + pill/viền + ngày.
- **Masterpiece chưa giải**: nền đen + "?" như SHELF-VIS-1 §2.2; trên tường **không** pill "Masterpiece", **không** viền vàng, **không** huy hiệu % khi đang dở — erratum §3 mục E8.
- Đang dở (mở được): **dấu mảnh gỗ** nhỏ của tranh đang dở như bản nháp (nguồn: lời Paul trong chat 25/12 "vậy cư để nguyên v", ghi nhận ở 8066432367 và ALBUM-UI mục 23 — lời chat, chưa phải §0); phần trăm không ghi số trên tường (khác huy hiệu % của SHELF-VIS-1 dòng T2 — erratum §3 mục E6).
- **Quầng sáng ấm** đứng yên sau mỗi tranh **mở được**: giữ (lớp `.pool` của bản nháp — gradient bầu dục ấm sau tranh và khung giấy). "Mở được" ở đây nghĩa là entitled (free hoặc đã mua), gồm cả chưa chơi, đang dở và đã giải; **không** có quầng sau tranh còn khóa (kể cả khóa đã giải) và sau Masterpiece chưa giải; Masterpiece đã giải (mở được) có quầng như tranh thường đã giải. Quầng không đổi điểm ảnh nào của tranh, không đổi theo lượt sáng. *(Quầng: phần tử mới của bản nháp, có từ bản nháp đầu tiên 23/12 và còn nguyên khi Paul xem tường 25/12; quyết "giữ" là lời trong chat ghi ở 8075652330 câu 6, chưa phải §0 — chờ Paul duyệt ALBUM-1. SHELF-VIS-1 không nói tới lớp sau tranh. Số đo hình dạng/màu/độ đục của quầng không có trong gói duyệt; PR test đo bằng phép có/không quầng ở ALB-T1-07 thay vì ghim số ở contract.)*

### §2.5 Tên tranh và số catalogue (bề mặt áp dụng chỉ đích danh)

- Bề mặt áp dụng: **màn chọn chế độ (mode select) được mở từ tường** khi bấm tranh mở được — bề mặt có nhãn tên duy nhất mà bước này mở ra từ tường. Trên bề mặt đó, tên tranh **luôn hiện đủ, không cắt, không "…"**: thu cỡ chữ xuống, **sàn 17** (cỡ nhìn thấy; cách tính theo tiền lệ PLAY-1/VINTAGE-PLAY đã chốt ở #205). Tên tác giả bỏ phần trong ngoặc như hiện tại.
- **Ngoại lệ Masterpiece chưa giải:** luật "luôn hiện đủ tên" **không** áp cho Masterpiece chưa giải — tên thật của nó bị giấu theo SHELF-VIS-1 §2.2 cho đến khi giải, ở mọi bề mặt; bước này không đổi cách game hiện tại xử lý Masterpiece chưa giải ở màn chọn chế độ/màn chơi (SHELF-VIS-1 §0 mục 4: bấm ô "?" mở được thì hai màn đó hiện tranh như hiện tại).
- Số catalogue ghi cố định dạng **"No. N"** (N là số thứ tự của tranh trong chủ đề), không đổi theo trạng thái, hiện cùng nhãn tên ở bề mặt trên. *(Nguồn: bản nháp ALBUM-UI đã duyệt ở #208 — không phải chữ của §0 8101697022; chờ Paul xác nhận khi duyệt ALBUM-1.)*
- Tên trong lúc chơi và ở màn hoàn thành vẫn theo luật #205 đã gộp — bước này không sửa. Tường không có nhãn tên dưới ô (§2.4 thắng trên tường; điểm mở X4 đã xử lý theo hướng này, chờ Paul xác nhận cùng duyệt ALBUM-1).

## §3. Erratum SHELF-VIS-1 (chỉ áp trên tường phòng tranh của ALBUM-1; hiệu lực khi Paul duyệt ALBUM-1)

SHELF-VIS-1 §0.1 ghi các quyết 15–19/12/2026 là "đã chốt trước (không mở lại)". §0 #208 của Paul (8101697022, điểm 2 và các điểm về tường) **mở lại chính các quyết đó cho bề mặt tường này** — và erratum này chỉ thành luật khi Paul duyệt chính ALBUM-1 (§8). Erratum kê khai từng chỗ, gồm ma trận đầy đủ bên dưới.

### Ma trận trạng thái trên tường (thứ tự ưu tiên là đặc tả)

Xét từ trên xuống, trúng dòng nào dừng dòng đó: (1) `masterpiece && !solved` → T6/T7; (2) `locked` → T4/T5/T9/T10 (khóa thắng, gồm khóa + đang dở); (3) còn lại → T1/T2/T3/T8.

| # | Ô trên tường | Lớp tối lúc nằm yên | Vào lượt sáng? | Dấu hiệu trên tường | Quầng | Semantics | Bấm |
|---|---|---|---|---|---|---|---|
| T1 | Thường, mở, chưa giải | Lớp `#0C0804` **.42** *(số bản nháp, chờ Paul duyệt)* | **Có** | Không | Có | Tên thật | Vào chơi |
| T2 | Thường, mở, đang dở | Không | Không | **Dấu mảnh gỗ**, không % | Có | Tên thật + in progress | Chơi tiếp |
| T3 | Thường, mở, đã giải | Không | Không | Không (không mộc PF, không ngày) | Có | Tên thật + solved | Như hiện tại |
| T4 | Thường, khóa, chưa giải | 40% + .22 ≈ **53%** *(§0 điểm 2)* | **Có** — đĩa hiện trong lượt | Nằm yên: không; trong lượt sáng: đĩa §2.3 | Không | Tên thật + locked | Store |
| T5 | Thường, khóa, đã giải | 40%, không .22 | Không | **Dấu cáo** ở góc, không đĩa, không mộc | Không | Tên thật + locked | Store |
| T6 | Masterpiece, chưa giải, mở (gồm đang dở) | Nền đen `#050505` + "?", không thumb | **Không bao giờ** | Không pill, không viền vàng, không % | Không | "Masterpiece", **không tên thật** (+ in progress nếu đang dở) | Vào chơi |
| T7 | Masterpiece, chưa giải, khóa (gồm đang dở mất quyền) | Nền đen `#050505` + "?", không thumb | **Không bao giờ** | Không pill, không viền vàng, không đĩa/khóa nhỏ | Không | "Masterpiece" + locked, **không tên thật** | Store |
| T8 | Masterpiece, đã giải, mở | Không | Không | Không (không mộc vàng, không pill/viền, không ngày, không tên trên ô) | Có | Tên thật + solved | Như hiện tại |
| T9 | Masterpiece, đã giải, khóa | 40%, không .22 | Không | **Dấu cáo** ở góc, không đĩa, không mộc | Không | Tên thật + locked | Store |
| T10 | Thường, khóa, đang dở | 40% + .22 ≈ 53% (như T4) | Không (đang dở không thuộc tập chưa chơi) | Không dấu mảnh gỗ, không % | Không | Tên thật + locked | Store |

Tên của Masterpiece đã giải (T8) trở lại ở các bề mặt có nhãn (§2.5), không trở lại trên ô tường — đây là cách §2.4 và §2.5 hết mâu thuẫn: luật "không tên trên tường" áp cho mọi ô kể cả T8; luật "tên hiện đủ" áp ở màn chọn chế độ.

### Các mục erratum

- **E1.** SHELF-VIS-1 §0.1 mục 1 — **cả hai vế**: "Đã mua → rõ 100%" và "Free/mở được chưa giải → rõ, không mờ" — cùng bảng §3 dòng T1: trên tường, tranh mở chưa chơi có lớp .42 lúc nằm yên (§2.1). Ngoài tường, T1 giữ nguyên.
- **E2.** SHELF-VIS-1 §0.1 mục 4 + §2.1 ("một lớp duy nhất, alpha 0,40") + dòng T4: trên tường, tranh khóa chưa chơi tối tổng ~53% (40% + .22), và trong lượt sáng của nó cả hai lớp đều tan (§2.1, §2.2).
- **E3.** Dòng T5 và dòng T9 ("dim 40% + đĩa khoá tâm, không mộc"): trên tường, tranh khóa đã giải (thường và Masterpiece) giữ 40% nhưng **không đĩa** — thay đĩa bằng **dấu cáo** ở góc (§2.4; dấu cáo là phần tử của bản nháp, chờ Paul duyệt ALBUM-1). Vế "không mộc" giữ nguyên trên tường. Ngoài tường, T5/T9 giữ nguyên.
- **E4.** §0.1 mục 1–2 ("có ổ khoá đè trên" thường trực) + §0.2 mục 5 (đĩa kem 36dp được duyệt ở đó) + §2.1 (đĩa 36dp, viền 1,5dp, `Icons.lock` 20dp): trên tường, đĩa chỉ hiện trong lượt sáng, cạnh .36 cạnh ngắn kẹp 18–34dp (§2.3); viền/hình khóa theo X3 chờ Paul chốt.
- **E5.** §2.2 (Masterpiece) — viết lại, không giữ cách kê cũ: phần **chưa giải giữ nguyên** (đen + "?", giấu tên, không vẽ tranh). Phần của kệ trong §2.2/§3 **không áp trên tường**: pill "Masterpiece" + viền vàng (T6/T7), huy hiệu % khi đang dở, và với đã giải: mộc vàng + pill/viền + ngày của dòng T8. Trên tường, Masterpiece đã giải hiện tranh như T8 **trừ** các dấu hiệu đó và trừ tên trên ô (tên ở §2.5). Vì vậy E5 **không** nói "giữ nguyên toàn bộ §2.2" và **không** nói "khớp dòng T8" — hai câu cũ đều sai.
- **E6.** Dòng T2 (huy hiệu %): trên tường, tranh đang dở hiện **dấu mảnh gỗ**, không huy hiệu %, không ghi số phần trăm.
- **E7.** Dòng T3 (mộc PF + ngày): trên tường, tranh thường đã giải **không** mộc PF, **không** ngày.
- **E8.** Dòng T6/T7 (pill + viền vàng, nhãn "24. Masterpiece", % ở T6): trên tường, Masterpiece chưa giải **không** pill, **không** viền vàng, **không** chữ "Masterpiece" hay % trên ô; semantics vẫn đọc "Masterpiece" + trạng thái như §2.2 (chỉ giấu tên thật).
- **Các cam kết "không đổi" của SHELF-VIS-1 §2.1** (không đổi crop/focal, bo góc 12, viền tile, nhãn dưới tranh, ngày, huy hiệu/mộc): trên tường, erratum này **thay** nhãn, ngày, huy hiệu % và mộc theo ma trận trên, và khung/bo góc của ô tường theo bản nháp tường; **giữ nguyên** cấm filter/blur/shader và việc không đổi crop/focal (tường hiện đúng tỉ lệ gốc, §1). Ngoài tường mọi cam kết giữ nguyên.

Các bề mặt SHELF-VIS-1 khác (triptych/folio ở theme_select, tile ngoài tường nếu còn) **không đổi** bởi erratum này (X1 đã chốt: erratum chỉ áp trên tường).

Sửa-khoá test dự kiến (kê khai trước, chi tiết ở PR test): các ca SHV-T1-* đo T1/T4/T5 và đĩa 36dp trên bề mặt cũ **chỉ sửa trong phạm vi ô tường** nếu PR feat thay đúng bề mặt đó. **PR test phải rà và dự đoán từng ca bằng chữ cho cả các tệp test ngoài họ SHV-T1-\*** đo kệ/bề mặt liên quan: `puzzle_select_test.dart`, `masterpiece_card_test.dart`, `masterpiece_gold_test.dart`, `unlock_flow_test.dart`, `theme_select_test.dart`, `shelf_folio_test.dart` (tiền lệ kê khai ở SHELF-VIS-1 §4 mục 12). Ca nào đỏ ngoài kê khai ở PR test thì dừng xin phân xử (§6), không tự sửa-khoá.

## §4. Kế hoạch test (viết ở PR test sau khi contract được OK; ở đây chỉ ghim ID và kết quả đo)

Nguyên tắc như SHELF-VIS-1 §4: đo **kết quả nhìn thấy** (pixel qua widget production thật, ảnh tổng hợp đã biết), **cả light và dark**, chênh hai mode ≤2/255, bề mặt phone ~390 / tablet 768 dọc / 1024–1180 ngang / desktop — nói rõ bề mặt nào render thật, bề mặt nào audit code. **Mốc sanity: ô mở, đã giải** (không lớp tối, lấy mẫu tránh mọi dấu hiệu — đĩa, cáo, mảnh gỗ, quầng) = gốc ±2/255 trước mọi ca. (Câu sanity cũ chép từ SHELF-VIS-1 §4 dùng "ô mở" là sai trên tường, vì ô mở chưa chơi có lớp .42 — đã sửa theo verdict 8114969167 mục 6.)

- **ALB-T1-01 Nằm yên — pixel dim:** ô mở chưa chơi = gốc phủ `#0C0804` .42 ±2/255; ô khóa chưa chơi = phủ 40% rồi .22 (tổng ~53%) ±2/255; ô đã giải/đang dở = gốc ±2/255; ô khóa đã giải = đúng 40%, không .22; ô khóa đang dở (T10) = như ô khóa chưa chơi. Light + dark.
- **ALB-T1-02 Lượt sáng — chọn đúng tập, có đếm:** bức được chọn luôn chưa chơi, không Masterpiece, tâm trong màn, không trùng bức trước; mỗi lúc tối đa một bức sáng. **Chống xanh rỗng:** fixture có cả tranh mở chưa chơi và tranh khóa chưa chơi, nguồn ngẫu nhiên điều khiển được (seed/inject) ép lượt chọn rơi vào cả hai loại; assert tổng số lượt chọn > 0, cả hai loại đều từng được chọn ít nhất một lần, và đếm số lần chọn từ chính production (không suy từ trạng thái cuối). (Thời gian mô phỏng bằng fake clock/điều khiển test, không chờ thật.)
- **ALB-T1-03 Lượt sáng — màu thật:** lúc giữ sáng, điểm mẫu của tranh = gốc ±2/255 (mở) và với tranh khóa = gốc ±2/255 ngoài vùng đĩa; hết lượt trở lại đúng số §2.1.
- **ALB-T1-04 Đĩa khóa trên tường:** chỉ hiện trong lượt sáng của tranh khóa chưa chơi (đo ở pha giữ sáng); cạnh = .36 × cạnh ngắn kẹp [18, 34]dp ±1dp tại ít nhất 3 cỡ tranh (dưới kẹp, giữa, trên kẹp); tâm đĩa trùng tâm tranh ±1dp; mặt kem/viền mực đúng §2.3 (viền/hình khóa theo số X3 sau khi Paul chốt); nằm yên: đếm đĩa trên tường = 0. Ở cạnh đĩa nhỏ (kẹp dưới 18dp) kiểm thêm vùng chạm của ô không đổi (đĩa không tạo gesture riêng, §2.3).
- **ALB-T1-05 Masterpiece:** chưa giải — **fixture bắt buộc có Masterpiece nằm trong màn, cả bản mở (T6) lẫn bản khóa (T7)**: không Image/thumb trong cây ô, nền đen + "?", tên thật vắng mặt ở Text + semantics; không bao giờ được chọn sáng (chạy nhiều lượt mô phỏng với nguồn ngẫu nhiên điều khiển được); **ca chỉ còn Masterpiece chưa giải là bức chưa chơi duy nhất**: không bức nào sáng, không lớp .42/.22 nào thêm trên tường. Đã giải — tranh hiện trên tường (tên kiểm ở ALB-T1-08, không kiểm tên trên ô).
- **ALB-T1-06 Dấu hiệu tường:** **sanity trước: đếm đủ 25 ô trên tường** (chống ca xanh vì tường không vẽ gì); không Text nào **và không RichText nào** trên tường chứa tên/ngày/phần trăm/"Masterpiece"; tranh khóa đã giải chỉ có dấu cáo (đúng asset cáo chính thức), không đĩa, không phần trăm; tranh đang dở có dấu mảnh gỗ, không %.
- **ALB-T1-07 Quầng ấm:** có lớp quầng sau tranh mở được, không có sau tranh khóa và Masterpiece chưa giải; **đo pixel ngoài khung tranh**: điểm mẫu ở vùng quầng khác có-khác-không quầng (so với fixture tắt quầng), còn pixel trên tranh = số đo §2.1/§2.2 như không quầng (quầng không đè tranh).
- **ALB-T1-08 Tên + "No. N":** ở màn chọn chế độ mở từ tường: tên dài nhất (145 ký tự, `landscapes_1_10`) hiện đủ — kiểm **không tràn dòng và cỡ chữ sau thu (scale) vẫn ≥17 cỡ nhìn thấy**, không chỉ kiểm chuỗi có mặt trong widget; chuỗi "No. N" đúng số thứ tự, không đổi theo trạng thái khóa/giải; Masterpiece chưa giải: tên thật vắng mặt ở bề mặt này theo ngoại lệ §2.5.
- **ALB-T1-09 Reduce Motion + biên: tập rỗng:** Reduce Motion — đúng một bức sáng ngay, không đổi lượt; còn một bức chưa chơi — sáng đứng yên; không còn bức chưa chơi — không lớp .42/.22 nào trên tường.
- **ALB-T1-10 Luồng không đổi:** bấm tranh mở → đúng luồng hiện tại; bấm tranh khóa → Store; cổng 19/25 và entitlement đọc từ cùng nguồn hiện tại (không hằng số mới).
- **ALB-T1-11 Nhịp thời gian lượt sáng:** bằng fake clock/điều khiển test: lượt đầu bắt đầu sau **2,5s** kể từ khi vào tường; pha tan **1,8s**, giữ sáng **2,6s**, tối lại **1,1s**; bức kế bắt đầu **1,3s** sau khi bức trước bắt đầu tối lại (dung sai mô phỏng chốt ở PR test); trang bị ẩn → lượt chờ (không chọn bức mới khi ẩn); rời tường → dừng (không chọn thêm sau khi rời).
- **ALB-T1-12 Tranh khóa bắt buộc được chọn:** fixture gồm tranh mở chưa chơi + tranh khóa chưa chơi + Masterpiece chưa giải; nguồn ngẫu nhiên điều khiển được chạy đủ lượt: tranh khóa thường **phải** từng được chọn ít nhất một lần (assert riêng, tách khỏi ALB-T1-02), Masterpiece không bao giờ; trong lượt của tranh khóa, lớp 40% và .22 đều bằng 0 và đĩa hiện (đo pixel + đếm đĩa = 1).
- **ALB-T1-13 Semantics từng trạng thái:** từng dòng ma trận §3 đúng chuỗi semantics (tên thật + locked / in progress / solved; T6/T7 tên thật vắng mặt trong Text, RichText và semantics, đọc "Masterpiece" + trạng thái); đĩa khóa không tạo node semantics hay gesture riêng; nhãn folio/theme_select không đổi một ký tự.
- **ALB-T1-14 Bố cục 25 bức:** đủ 25 ô trên một tường; mỗi ô đúng tỉ lệ gốc của tranh tương ứng (sai số chốt ở PR test); cả 25 ô vừa trọn một màn hình tại các bề mặt §4 (không cuộn, tâm mọi ô trong màn hình); chữ lớn của hệ thống (text scale lớn) không làm ô tràn/vỡ bố cục, vùng chạm mỗi ô không nhỏ hơn vùng chạm hiện tại của tile tương ứng.
- **Mutant bắt buộc** (chạy thật, báo ca đỏ, không commit mutant): bỏ lớp .42 · bỏ lớp .22 (về 40%) · sáng tăng sáng/filter · Masterpiece được chọn sáng · đĩa hiện thường trực · đĩa 36dp cố định (bỏ kẹp 18–34) · khóa đã giải hiện đĩa/mất cáo · tên bị cắt "…" · quầng đè lên tranh (đổi pixel tranh) · **loại tranh khóa khỏi tập chọn của lượt sáng** · **cho trùng bức vừa sáng** · **hai bức sáng cùng lúc** · **lớp 40% không tan khi tranh khóa sáng** · **.42 áp lên tranh đang dở hoặc đã giải** · **.22 áp lên tranh khóa đã giải** · **phân nhánh brightness (hai mode hai alpha)** · **Reduce Motion vẫn đổi lượt** · **sai từng mốc thời gian (từng số 2,5 / 1,8 / 2,6 / 1,1 / 1,3 — năm mutant riêng)** · **in tên hoặc % lên tường** · **"No. N" đổi theo trạng thái** · **luật tường rò ra triptych/folio (bề mặt ngoài tường đổi)** · **bấm tranh khóa không ra Store**.

## §5. Nghiệm thu

1. **CI + evaluate tại máy** xanh trên head feat; diff `test/` + `harness/tests.lock` giữa PR test và PR feat rỗng (trừ sửa-khoá kê khai ở §3).
2. **A23 thật, light + dark, dọc + ngang:** tường từng chủ đề, dim/sáng đúng mắt, bố cục 25 bức vừa màn hình đúng tỉ lệ, bấm khóa ra Store, bấm mở vào chơi; kiểm entitlement trước khi chẩn đoán (bài học SHELF-VIS-1 §1).
3. **Kiểm thử nhầm lẫn khóa/mở (điều kiện của Paul, cổng cứng trước khi gộp PR feat):** cho người thật (không phải người dựng) nhìn tường ở trạng thái nằm yên và trong lượt sáng, hỏi từng ô khóa hay mở được; tỉ lệ nhầm và các ô bị nhầm phải ghi số, đăng lên issue #2. **Ngưỡng đạt/không đạt do Paul chốt — điểm mở X7.** Bộ số **ĐỀ XUẤT** dưới đây chỉ là đề xuất của phòng, **chưa có hiệu lực**, chờ Paul chốt khi duyệt ALBUM-1 (chậm nhất ở PR test và **trước khi chạy thử**; không đặt ngưỡng sau khi đã thấy kết quả):
   - **Số người:** ít nhất **5 người** thử, không ai là người dựng tính năng này.
   - **Số ô mỗi người phán đoán:** ít nhất **10 ô**, trong đó bắt buộc có đủ ba trường hợp dễ nhầm: (i) tranh mở chưa chơi (.42) đặt cạnh tranh khóa đã giải (40%) — độ tối gần như nhau, chỉ dấu cáo phân biệt; (ii) tranh mở chưa chơi (.42) cạnh tranh khóa chưa chơi (~53%) lúc nằm yên, khi tranh khóa không có đĩa; (iii) tường ở chế độ Reduce Motion — chỉ một bức sáng đứng yên, các tranh khóa còn lại không bao giờ hiện đĩa.
   - **Cách tính:** đếm riêng hai chiều nhầm — khóa bị tưởng là mở, và mở bị tưởng là khóa — báo cả hai số, không gộp một tỉ lệ chung.
   - **Ngưỡng đề xuất:** đạt khi **không người nào nhầm quá 1 ô trong 10**, và **không ô nào bị từ 2 người trở lên nhầm cùng một chiều**. Vượt một trong hai → không đạt.
   - Không đạt → **dừng, báo Paul/Opus, không tự sửa luật số** (§6). Cách tổ chức buổi thử (bề mặt, câu hỏi nguyên văn) kê ở PR test/feat để Opus soát trước khi chạy.
4. **Mắt Paul trên A23 là phán cuối** về dim ~53%, đĩa 18–34dp và cảm giác "tranh tự sáng" trên máy thật, như lệ SHELF-VIS-1 §6.

## §6. Luật dừng

Dừng và trình lại, không tự nới: ca test cũ đỏ ngoài kê khai §3 · kiểm thử nhầm lẫn §5.3 không đạt theo ngưỡng X7 Paul đã chốt · pixel hai mode chênh >2/255 vì nền tảng (ghi số đo) · phải đụng `content/`/manifest/entitlement/giá mới làm được · điểm mở X1–X7 bị Opus/Paul phán khác phần đã ghi trong contract này (sửa contract trước, không sửa code trước).

## §7. Điểm mở và điểm đã chốt — ghi rõ nguồn và trạng thái

- **X1. Phạm vi erratum — ĐÃ CHỐT (theo phán của verdict 8114969167):** erratum §3 **chỉ áp trên tường mới**; SHELF-VIS-1 còn governs triptych/folio và mọi tile ngoài tường. Căn cứ: §0 điểm 2 chỉ nói "bản nháp này", không có căn cứ mở rộng ra mọi bề mặt.
- **X2. Tường thay bề mặt nào — ĐÃ CHỐT:** tường **chỉ thay puzzle_select** của một chủ đề; theme_select (folio/triptych/ngăn) giữ nguyên (dự thảo gốc của contract; đường đi thật ghi ở §1). Nếu sau này Paul muốn tường thay cả tầng chọn chủ đề, đó là phạm vi khác, contract riêng.
- **X3. Chi tiết đĩa — CHỜ PAUL CHỐT khi duyệt ALBUM-1:** contract ghi số của bản nháp (viền **1dp**, hình khóa **56%** đĩa) ở §2.3; ứng viên còn lại là viền 1,5dp + hình khóa theo tỉ lệ của SHELF-VIS-1 §2.1 (20dp cố định không vừa đĩa 18dp). §0 điểm 2 chỉ chốt cạnh đĩa 18–34dp; hai số kia chưa ai chốt cho tường.
- **X4. Nhãn tên trên tường — ĐÃ XỬ LÝ trong contract, chờ Paul xác nhận cùng duyệt ALBUM-1:** tường không ghi tên (§2.4); luật "tên luôn đủ, sàn 17" áp ở màn chọn chế độ mở từ tường (§2.5); tên Masterpiece đã giải trở lại ở bề mặt có nhãn, không trở lại trên ô tường.
- **X5. Số đo thời gian lượt sáng — chờ Paul duyệt ALBUM-1:** 2,6s là §0 điểm 1 nói rõ; bốn số 1,8 / 1,1 / 1,3 / 2,5s là số của bản nháp (ALBUM-UI mục 23), Paul đã Ok hướng sửa trong chat 27/12/2026 — ghi là luật dự thảo của contract này, hiệu lực khi Paul duyệt ALBUM-1.
- **X6. Phông Berkshire Swash + bảng gỗ màn chính** của bản nháp: ngoài phạm vi (§1), **để sau an toàn** (không ca ALB-T1 nào phụ thuộc); muốn đưa vào phải có điểm §0 riêng và contract/asset riêng.
- **X7. Ngưỡng kiểm thử nhầm lẫn §5.3 — CHỜ PAUL CHỐT:** bộ số đề xuất (≥5 người, ≥10 ô/người gồm 3 trường hợp bắt buộc, đếm riêng hai chiều, ngưỡng "không ai nhầm quá 1/10 và không ô nào bị ≥2 người nhầm cùng chiều") ghi ở §5.3, đánh dấu đề xuất. Paul chốt chậm nhất ở PR test và trước khi chạy thử; không đặt ngưỡng sau khi đã thấy kết quả.

## §8. Thứ tự chồng việc

1. PR contract này (draft) → Opus soát → sửa theo verdict. (Vòng hiện tại: sửa theo verdict 8114969167.)
2. PR test: test ALB-T1-* viết trước, khóa hash `harness/tests.lock`; kê khai sửa-khoá theo §3 (gồm các tệp ngoài họ SHV-T1-* phải rà).
3. PR feat: dựng tường + luật §2; evaluate xanh tại máy; cổng §5.3 chạy và đạt **trước khi gộp PR feat**; A23 §5.2.
4. §0 của Paul trên head feat cuối (đồng thời là duyệt ALBUM-1 — erratum §3 có hiệu lực từ đây) + code-owner 3 khóa như lệ thường; Claude merge.

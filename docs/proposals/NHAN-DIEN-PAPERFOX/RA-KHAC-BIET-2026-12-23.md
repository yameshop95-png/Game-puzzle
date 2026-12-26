# RÀ KHÁC BIỆT — NHẬN DIỆN PAPERFOX JIGSAW PUZZLES

Ngày: 23/12/2026 · Phòng phân tích thiết kế · Trình Paul phán — bản rà này không tự phong hạng thiết kế nào.

**Câu hỏi của Paul:** ngoài kia nhiều game giao diện na ná nhau (khuôn app/AI), nhìn sơ là biết "không chuyên nghiệp, copy, chung chung". Masterpieced và puffies. thì nhìn là nhận ra. PaperFox đang ở đâu, và phải own dấu ấn gì trước production?

## Nguồn bằng chứng đã đọc

| Nguồn | Loại | Ghi chú |
|---|---|---|
| `competitor-apple-arcade-scan-2026-12-19.md` | Listing App Store/Play + bài hãng, đọc 19/12/2026 | Nguồn chính về puffies. và Patterned; Masterpieced có teardown riêng (file dưới) |
| `competitor-icon-2026-12-19.md` | Teardown Masterpieced qua icon Paul gửi 19/12 | Xác định BorderLeap, tên cũ Illustrated |
| `play1-erratum-ngang-mau-masterpieced-2026-12-22/mau-masterpieced-ngang.jpg` + `ERRATUM-NGANG-MAU.md` | Ảnh chụp thật màn ngang Masterpieced do Paul gửi 22/12 + số đo bằng script | Bằng chứng thị giác trực tiếp nhất về màn chơi Masterpieced |
| `competitor-check-2026-12-19.md` | Kiểm chứng 4 game jigsaw khác | File này **không** chứa ghi chép chơi tay Masterpieced/puffies. — hai game đó nằm ở hai file trên và ở trải nghiệm tay của Paul ngày 19/12 (ghi trong `test-205-2026-12-23/BAN-DO-PHU-PLAY1-205.md` mục 0: "mẫu Paul đã chơi thử ngày 19/12/2026"). Không bịa thêm ngoài đó. |
| `a23-shots-2026-12-20/` (11 ảnh) | Ảnh chụp thật PaperFox trên Galaxy A23, sáng + tối | Bằng chứng chính cho mục B |
| `repo/test/goldens/` (theme_select, puzzle_select_*, store, word_play) | Golden test | **Giới hạn:** golden là bản khung xương cũ (28/11–2/12), không nạp ảnh tranh/font — chỉ dùng làm bằng chứng về *hình dạng thành phần chrome bên dưới*, không phải diện mạo cuối. Đã ghi rõ ở từng chỗ dùng. |
| Bối cảnh PR #205 (bản Duet vintage Paul đã duyệt làm chuẩn màn chơi) + `test-205-2026-12-23/BAN-DO-PHU-PLAY1-205.md` | Mô tả bản Duet + bản đồ phủ PLAY-1 | **THIẾU BẰNG CHỨNG:** #205 chưa chạy trên A23, chưa có ảnh chụp thật trong hồ sơ — rà màn chơi #205 dựa trên mô tả bản dựng + video mock Duet, không phải ảnh máy thật. |

---

## A. Masterpieced và puffies. có dấu ấn gì cụ thể

### A.1 Masterpieced (BorderLeap, Apple Arcade)

1. **Tranh là toàn bộ màn hình, chrome gần như biến mất.** Ảnh mẫu thật (Paul gửi 22/12, đo bằng script trên file 1320×608): bàn chiếm 58,7% bề ngang và **89,8% chiều cao**; panel mảnh là cột cố định sát mép phải chỉ 16,7% bề ngang; khoảng chết ngoài lề đều = **0**. Trên ảnh: nền quanh bàn là một màu nâu-đen lì đồng nhất, panel mảnh nền gần đen, toàn bộ chrome chỉ gồm **2 icon nét mảnh màu kem** (back + công cụ) ở đầu panel. Không thanh trạng thái, không nút chữ, không huy hiệu số nào chen vào tranh. Nhìn bất kỳ ảnh chụp nào cũng nhận ra: *tường tối, tranh lớn, mảnh xếp cột phải trên nền đen*.
2. **Tranh chưa ghép hiện dạng "bóng ma" xám trên nền tối** — trong ảnh mẫu, tranh Van Gogh hiện mờ xám như bản in chìm; mảnh đã có màu nằm ở panel phải. Đây là chữ ký thị giác riêng: người chơi ghép *lên một bản in ma*, không ghép trên lưới ô kẻ như jigsaw thường.
3. **Icon app là một tác phẩm minh hoạ riêng**: mảnh puzzle trung tâm chứa bóng cô gái cầm dây + mèo trên mũi thuyền, trời sao xanh, chữ cursive mờ phủ tranh (`competitor-icon-2026-12-19.md`, đối chiếu mzstatic). Không phải icon "mảnh ghép + chữ" khuôn mẫu.
4. **Khái niệm nhất quán**: tranh thật (cổ điển Van Gogh + đương thời từ v2.0, 18/12/2024) + thuê bao Arcade, không Android — toàn bộ sản phẩm phục vụ một ý "phòng tranh yên tĩnh", và giao diện không có một phần tử nào thuộc về game đại trà (không xu, không sao, không thanh năng lượng).

### A.2 puffies. (Lykke, 4/2025 — chung kết Apple Design Award 2025 hạng Inclusivity)

Nguồn: `competitor-apple-arcade-scan-2026-12-19.md` + Apple Developer story được dẫn trong đó.

1. **Chất liệu là nhận diện**: jigsaw bằng **sticker phồng 3D có vật lý** (~4.000 sticker dựng 3D, mỗi màn thiết kế tay). Mảnh không phải ô ảnh phẳng cắt răng cưa — nó *phồng*, có độ dày và hành vi vật lý riêng. Nhìn một ảnh chụp là biết ngay game nào, vì không game jigsaw nào khác có mảnh dạng sticker phồng.
2. **Một khoảnh khắc được đầu tư tới mức thành chữ ký**: team 8 người dành **"mấy tháng tinh chỉnh riêng khoảnh khắc dính mảnh"** (Apple Developer story) — snap + vật lý + âm thanh của một lần đặt mảnh. Paul đã tự chơi tay ngày 19/12 và lấy nó làm tiêu chí nghiệm thu hạng đầu cho PaperFox: "ghép mượt như puffies" (`BAN-DO-PHU-PLAY1-205.md` mục 0).
3. **Luật chơi cũng là bản sắc**: không giờ, không thua; độ khó = số sticker người chơi tự chọn. Bỏ hết áp lực khuôn mẫu của game mobile (bẫy của chính nó — daily 24h + leaderboard + XP — bị ghi nhận là phần *không* nên học).

**Kết luận mục A:** cả hai game đều own **một** thứ tới mức tuyệt đối: Masterpieced own *sự tĩnh của phòng tranh tối* (tranh nuốt màn hình, chrome rút về 2 icon); puffies. own *chất liệu mảnh* (sticker phồng + cú dính mảnh). Không game nào own bằng cách "mỗi màn một chi tiết dễ thương" — dấu ấn nằm ở **thứ người chơi nhìn/chạm ở mọi ván**, lặp lại không đổi.

---

## B. PaperFox hiện tại — màn nào còn mùi khuôn, màn nào đã có bản sắc

### B.1 Home / kệ tranh (bằng chứng: `a23-shots-2026-12-20/09-home-light-portrait.png`, `07-shelf-light-portrait.png`, `01-shelf-dark-portrait.png`)

**Đã có bản sắc:**
- Wordmark **"PaperFox" chữ Fraunces** lớn ở đầu trang + dòng "Collection Archive · 7 of 125 Prints Restored" — ngôn ngữ *lưu trữ/bản in* ("Prints Restored") không game jigsaw đại trà nào dùng.
- Nền kem giấy (sáng) / nâu mực (tối) nhất quán; thẻ chủ đề có **gáy xếp chồng ở mép trên** (nhìn thấy 2–3 lớp thẻ chồng) — gợi chồng album/giấy, là chi tiết riêng dù còn mờ.
- Thẻ Continue: tranh viền **khung vàng mảnh**, nhãn "Masterpiece", tên tranh Fraunces "Niagara", dòng "Frederic Edwin Church, 1857" — đúng ngữ pháp nhãn bảo tàng (tác phẩm · tác giả · năm).
- Tranh thật có nguồn bảo tàng (Niagara của Church, Peaceable Kingdom…) — nội dung tự nó đã khác toàn bộ game tranh AI/stock (bằng chứng khoảng trống: `competitor-check-2026-12-19.md` mục Phán).

**Còn mùi khuôn — chỉ đích danh:**
1. **Thanh tiến trình mỏng bo tròn** dưới tiêu đề trang và trong từng thẻ chủ đề (kiểu LinearProgressIndicator của Material, màu xanh rêu nhạt): đây là ngữ pháp "app năng suất" — đặt cạnh chữ Fraunces nó kéo cả trang về phía template. Xuất hiện ở *mọi* thẻ nên là phần tử khuôn lặp lại nhiều nhất.
2. **Chip pill "Masterpiece"** (viên thuốc viền vàng, chữ sans đậm): hình dạng chip lọc/tag mặc định của mọi app; một *tác phẩm đỉnh* của bảo tàng bị đóng gói như một tag giao diện.
3. **Nút "Continue" viên thuốc đen đặc** — nút CTA pill mặc định; không có gì của giấy/in/khung tranh trong đó.
4. **Icon khoá ổ khoá đen** (góc thẻ Animals) là icon Material stock nguyên dạng.
5. **Dấu tròn cam "PF"** đóng trên tranh đã giải (ảnh tối: tranh 1, 2, 4, 6 có; tranh 3, 5 **không có** — không nhất quán): hai chữ cái trong vòng tròn cam đọc như *watermark/placeholder chưa làm xong*, là chi tiết "chưa chuyên nghiệp" dễ thấy nhất trên kệ. Nó cũng đè lên mặt tranh — điều Masterpieced không bao giờ làm với chrome.
6. **Tên tranh bị cắt cụt kiểu danh sách file**: "1. View from Mount…", "2. Jalais Hill, Ponto…", "5. The Repast of the…" kèm ngày "14 Dec 2026" — nhãn bảo tàng không bao giờ cắt tên tác phẩm bằng dấu "…"; cách trình bày này là của lưới media generic.

### B.2 Màn chọn chế độ (bằng chứng: `10-modeselect-light-portrait.png` — Weaning the Calves)

**Đã có bản sắc — và đây là màn có bản sắc mạnh nhất hiện tại:**
- Tranh đặt giữa trang trên nền kem, dưới là **đoạn văn câu chuyện** ("Weaning the Calves, painted in 1879 by the French artist Rosa Bonheur, shows a mother cow…") — trang này đọc như một *trang catalogue bảo tàng*, không giống bất kỳ màn chọn level nào của đối thủ trong hồ sơ. Không đối thủ nào trong danh sách rà có câu chuyện thật đi kèm tranh (xác nhận ở cả hai file competitor).

**Còn mùi khuôn — và đây là điểm generic nặng nhất toàn app:**
1. **Chip chọn cỡ lưới "3×3" được chọn tô màu xanh ngọc (teal) sáng chói** kèm dấu ✓ đen: màu này **không thuộc bảng màu kem/nâu/đồng của PaperFox**, là màu accent mặc định kiểu template Material/AI. Một phần tử duy nhất phá vỡ toàn bộ thế giới thị giác của màn — người nhìn sơ sẽ bắt được đúng chi tiết này để kết luận "app dựng khuôn". Hai chip chưa chọn (4×4, 6×6) là ô chữ nhật viền mảnh mặc định.
2. **Hai nút "Jigsaw" / "Words"**: viên thuốc khổng lồ nền kem nhạt, chữ xanh xám, bóng đổ nhẹ — nút pill full-width mặc định của template app; không phân biệt được đây là hai *nghi thức chơi* khác nhau của một game bảo tàng.

### B.3 Store và Word mode (bằng chứng: golden `store.png`, `word_play.png`, `theme_select.png`, `puzzle_select_owned.png` — khung xương cũ, xem giới hạn ở đầu file)

- Store: một thẻ bo góc giữa màn hình trống + nút pill viền "Buy for $6.49" + link chữ "Restore" **màu tím mặc định** — bố cục IAP template nguyên dạng; chữ tím link là màu chưa hề qua hệ token của game.
- Word play: các chip từ là **viên thuốc viền đen, chữ tím** ("own / has / mood. / Every / its / calf") — chip từ mặc định; chế độ Words vốn là khác biệt nội dung của PaperFox (học từ của chính tranh) nhưng hình thức không khác bài tập ghép câu của bất kỳ app học tiếng Anh nào.
- Theme select (golden): 5 thẻ chữ nhật bo góc chỉ có tên chủ đề ở giữa — nếu đây còn là hình dạng hiện tại của màn chọn chủ đề ở bất kỳ nhánh nào, nó là màn trống bản sắc nhất. **THIẾU BẰNG CHỨNG** về diện mạo hiện tại của theme_select trên máy thật (golden từ 28/11, A23 shots chụp kệ — hai màn có thể đã nhập một; cần Paul/phòng build xác nhận trước khi kết luận).

### B.4 Màn chơi — bản Duet vintage PR #205 (Paul đã duyệt làm chuẩn; chưa có ảnh máy thật — THIẾU BẰNG CHỨNG trực tiếp)

Theo mô tả bản dựng: nền kem, tiêu đề + "LANDMARKS · 16 PIECES", hàng Preview · huy hiệu số mảnh · Hint dưới bàn, **khay gỗ nâu cuộn ngang có mũi tên**, kéo thẳng từ khay lên bàn, hoàn thành thì khay trượt đi, **panel câu chuyện dưới tranh**, vòng nguyệt quế quanh huy hiệu, màn Time played + Next painting / Back to themes / Play again.

**Đã có bản sắc:**
- **Khay nâu gỗ lõm** (token `trayWell` light `#5A3F2A` / dark `#4A3222`, §2.19 — đã thi công ở màn dọc và Paul chốt áp cho mọi bề mặt, xem ERRATUM-NGANG-MAU §7): khay là *vật thể* (một khay gỗ đựng mảnh) chứ không phải dải UI — đây là bước đi đúng hướng puffies.: nhận diện bằng vật thể/chất liệu.
- **Huy hiệu 42dp nền card, cung đồng thau `masterpieceGold`, số Fraunces 600** + hiệu ứng hoàn thành 100% riêng (§2.20) — một phần tử nhỏ nhưng là đồ *đúc riêng*, không phải icon stock.
- **Nghi thức hoàn thành có panel câu chuyện** — đối thủ không có gì tương đương (Masterpieced/Patterned không có chuyện; xem mục A).

**Rủi ro generic còn lại (theo mô tả, chờ ảnh thật để phán chắc):**
- Cụm "tiêu đề + LANDMARKS · 16 PIECES" viết hoa cách quãng là ngữ pháp header game phổ thông; nếu chỉ là chữ đặt trên nền kem, nó chưa phải *nhãn tranh*.
- Ba nút cuối ván (Next painting / Back to themes / Play again) là bộ ba nút chuẩn của mọi game puzzle — bản sắc của màn này sẽ nằm ở panel câu chuyện và vòng nguyệt quế, không nằm ở các nút; nếu panel câu chuyện trình bày như một thẻ card bo góc thường, toàn bộ nghi thức sẽ rơi về khuôn.
- Mảnh ghép hiện vẫn là ô ảnh cắt răng cưa phẳng (luật PLAY-1) — PaperFox không own được "chất liệu mảnh" như puffies. ở v1; phần bù lại phải là **khung quanh bàn + khay + nhãn**, tức bản sắc nằm ở *phòng trưng bày*, không ở mảnh. Đây là lựa chọn đã ngầm định bởi luật chơi hiện hành, bản rà chỉ ghi nhận, không đề xuất đổi luật.

### B.5 Tổng kết mục B — 3 điểm generic nặng nhất

1. **Màu teal ở chip chọn cỡ lưới (màn chọn chế độ)** — một màu ngoại lai phá thế giới kem/nâu/đồng; bằng chứng `10-modeselect-light-portrait.png`.
2. **Dấu tròn cam "PF" đè lên tranh, lúc có lúc không** — đọc như watermark placeholder; bằng chứng `01-shelf-dark-portrait.png`.
3. **Ngữ pháp thành phần mặc định chưa qua "dịch" sang thế giới giấy/bảo tàng**: thanh tiến trình Material, chip pill "Masterpiece", nút pill Continue/Jigsaw/Words, link/nút tím mặc định ở Store và Word mode; bằng chứng các ảnh A23 + golden store/word_play.

---

## C. Đề xuất 5 yếu tố nhận diện PaperFox phải own tuyệt đối nhất quán

Nguyên tắc rút từ mục A: mỗi yếu tố phải (i) xuất hiện ở **mọi** màn chính, (ii) gắn với thứ chỉ PaperFox có (tranh bảo tàng thật + chuyện + giấy/in + cáo), (iii) là *vật thể hoặc nghi thức*, không phải trang trí.

### C.1 Nhãn tường bảo tàng (wall label) — hệ thống chú thích duy nhất cho mọi tranh

- **Hình ảnh cụ thể:** mỗi tranh, ở mọi nơi nó xuất hiện, đi kèm một "nhãn" trình bày cố định: tên tác phẩm Fraunces, dòng hai *tác giả · năm* chữ nhỏ, một **gạch ngang mảnh (rule) màu đồng** ngăn cách, và số thứ tự kiểu catalogue ("No. 24"). Tranh Masterpiece không dùng chip pill nữa — thay bằng **con dấu đồng nhỏ** (xem C.4) đặt ở góc nhãn.
- **Áp vào:** lưới kệ (thay caption cắt cụt "…"), thẻ Continue ở home, đầu màn chơi (thay header "LANDMARKS · 16 PIECES" trần), màn hoàn thành, Store (mỗi pack là một "phòng" có nhãn).
- **Vì sao đối thủ/khuôn không có:** khuôn app dùng caption lưới + chip tag vì nó rẻ và tổng quát; nhãn tường đòi hỏi dữ liệu tác giả/năm/nguồn thật cho từng tranh — PaperFox đã có sẵn dữ liệu này (CC0 có nguồn truy vết), game tranh AI/stock không có gì để ghi lên nhãn. Masterpieced cố ý *không* chữ (đường tối giản của họ); nhãn là đường riêng của PaperFox: **game đọc được như catalogue**.
- **Rủi ro nếu quá tay:** nhãn dài làm lưới kệ nặng chữ, tranh bị thu nhỏ; phải khoá định dạng nhãn ngắn (tên + tác giả · năm + rule) và cấm cắt cụt bằng "…" — tên dài thì giảm cỡ chữ/xuống dòng, không cắt.

### C.2 Khung tranh + passe-partout cho bàn ghép

- **Hình ảnh cụ thể:** bàn ghép nằm trong một **viền khung mảnh** (nét kép: đường chỉ đồng ngoài + mép gỗ nâu trong, cùng họ màu với khay §2.19) và một **lớp lót kem (mat)** giữa khung và mặt tranh — đúng cấu trúc tranh đóng khung treo tường. Khung hiện diện ở cả dọc, ngang và panorama; khay gỗ nâu là "bàn thợ" dưới khung.
- **Áp vào:** màn chơi #205 (cả hai hướng + panorama §2.11), và thu nhỏ ở thẻ Continue home (viền vàng hiện tại nâng thành cùng hệ khung này cho nhất quán).
- **Vì sao đối thủ/khuôn không có:** jigsaw đại trà để bàn trần trên nền app vì khung "ăn" diện tích; Masterpieced dùng nền tối phẳng không khung (đường của họ). Khung + mat biến mỗi ván thành *một bức tranh đang được phục chế trên tường*, khớp dòng chữ sẵn có "Prints Restored".
- **Rủi ro nếu quá tay:** khung dày làm bàn nhỏ đi — mâu thuẫn trực tiếp tiêu chí "tranh phải lớn để ngắm" và hình học đã khoá (§2.3/erratum ngang). Bắt buộc: khung + mat nằm **trong phần lề sẵn có**, không đổi kích thước bàn đã chốt; nếu không vừa lề thì giảm khung xuống nét kép mảnh, không được xin thêm diện tích của bàn. Cũng phải đo lại light/dark (luật hai mode) — khung đồng trên nền tối dễ chìm.

### C.3 Chất giấy album in (print-album paper) — nền không bao giờ là màu phẳng kỹ thuật số

- **Hình ảnh cụ thể:** nền kem/nâu hiện tại thêm **thớ giấy rất nhẹ** (grain mịn, chỉ cảm nhận ở khoảng cách gần) và quy ước "mỗi màn là một trang album": thẻ chủ đề giữ gáy xếp chồng (đã có, làm rõ hơn một nấc), mép trang có bóng giấy mỏng thay cho bóng đổ Material. Splash đã chốt kem `#FAF5EA` cả hai mode (danh sách UI/UX dòng 28) — giấy là chất liệu nối splash vào mọi màn.
- **Áp vào:** home/kệ, chọn chế độ, Store, panel câu chuyện; **không** áp lên mặt tranh và khay (khay là gỗ, tranh là tranh — ba chất liệu phân vai rõ: giấy / gỗ / sơn dầu).
- **Vì sao đối thủ/khuôn không có:** template app dùng nền phẳng vì texture tốn công làm đúng hai mode; KAMI 2 đã chứng minh chất giấy làm nên cả game (scan 19/12: "chất liệu giấy thật + tiếng sột soạt làm nên cả game — PaperFox tên có Paper, giấy nên nghe và thấy được"). Tên game là **Paper**Fox — chất giấy là dấu ấn đã nằm sẵn trong tên mà giao diện chưa khai thác hết.
- **Rủi ro nếu quá tay:** grain quá tay thành "bẩn"/nhiễu, tốn hiệu năng cuộn trên máy yếu (A23 4GB), và dark mode dễ thành nâu đục. Mức đúng: grain chỉ nhận ra khi nhìn gần; phải test trên A23 thật + cả hai mode trước khi khoá (theo luật test hai mode của Paul).

### C.4 Dấu cáo — con dấu thu thập (collector's fox seal) thay dấu "PF"

- **Hình ảnh cụ thể:** một **con dấu tròn khắc nét** (kiểu dấu triện/ex-libris in trên bản in bảo tàng): hình cáo cách điệu bằng nét khắc đơn sắc đồng/nâu, vòng ngoài là vòng tròn mảnh — thay toàn bộ dấu tròn cam "PF". Dấu cáo xuất hiện: đóng lên tranh đã giải (luôn luôn, cùng vị trí, bán trong suốt nhẹ như dấu triện trên giấy — không đè kín mặt tranh), trên nhãn Masterpiece (dấu đồng), ở splash, ở trạng thái trống/khoá (cáo + "?"), và là phần tử kết của nghi thức hoàn thành.
- **Áp vào:** kệ (thay PF), home, hoàn thành, splash, Store.
- **Vì sao đối thủ/khuôn không có:** linh vật game khuôn mẫu là nhân vật hoạt hình 3D dễ thương; một *con dấu khắc* thuộc về thế giới in ấn/sưu tập — không template nào có, và nó gắn trực tiếp tên PaperFox. Đây cũng là sửa trực tiếp điểm generic số 2 ở mục B.5.
- **Rủi ro nếu quá tay:** cáo vẽ xấu/tay ngang sẽ thành "logo nghiệp dư" — rủi ro này có tiền lệ thật trong hồ sơ (Paul bắt lỗi huy hiệu vẽ tay mô phỏng ở draft ngang, ERRATUM-NGANG-MAU §12: phần tử đã có bản thật thì phải dùng nguyên file thật, cấm vẽ tay mô phỏng). Dấu cáo phải được dựng như một asset chính thức một lần, dùng nguyên file ở mọi nơi; cấm mỗi màn vẽ lại một kiểu. Nếu chưa có asset đạt, tạm thời *bỏ hẳn* dấu PF (thà không dấu còn hơn dấu placeholder) cho tới khi dấu cáo chốt.

### C.5 Panel câu chuyện trình bày như một trang bản in (story plate)

- **Hình ảnh cụ thể:** câu chuyện — ở màn chọn chế độ và ở nghi thức hoàn thành — trình bày như **một trang plate trong sách tranh in**: mở đầu bằng dòng nhãn nhỏ viết hoa "THE STORY" kèm số plate, thân văn Atkinson Hyperlegible (font đã chốt cho thân chữ) với **gạch rule đồng** ở đầu và cuối đoạn, khoảng thở rộng; ở màn hoàn thành, panel truyện nằm dưới tranh đã đóng khung (C.2) như chú thích treo dưới tranh trong phòng triển lãm.
- **Áp vào:** chọn chế độ (nâng cấp đoạn văn hiện có — nội dung đã đúng, chỉ thiếu hình thức), hoàn thành #205, và sau này màn xem lại tranh đã giải.
- **Vì sao đối thủ/khuôn không có:** không đối thủ nào trong hồ sơ có câu chuyện thật cho từng tranh (Art of Fauna có văn bản nhưng là màn chơi hai, cơ chế trượt — scan 15/12; Masterpieced/Patterned không có chuyện). Khuôn app sẽ nhét văn bản vào card bo góc có nút — plate in là hình thức không thuộc ngữ pháp đó.
- **Rủi ro nếu quá tay:** biến màn hoàn thành thành trang đọc dài, người chơi chỉ muốn qua tranh tiếp; giữ truyện ở hoàn thành dạng *mở ra khi cuộn/Skip được* như #205 đã duyệt (cuộn xuống hoặc Skip mới tới Time played + nút) — không đổi nghi thức, chỉ đổi hình thức trình bày của panel.

---

## D. Đáp lên bản #205 và thứ tự ưu tiên trước production

**Nguyên tắc:** không phá bố cục Duet đã duyệt (khay dưới/phải, hàng Preview · huy hiệu · Hint, nghi thức hoàn thành), không đổi luật chơi PLAY-1 (snap tâm ô, lift L48, 3 hint, save, panorama §2.11). Mọi yếu tố ở mục C đều là **lớp da + vật thể quanh bàn**, không đụng hình học bàn/khay đã khoá trong erratum ngang (§2.3, khe, `panelW` ≈ 210dp ở ngang).

| Ưu tiên | Việc | Đáp vào đâu | Vì sao xếp ở đây |
|---|---|---|---|
| **P0** | Xoá màu teal khỏi chip cỡ lưới; đưa chip + nút Jigsaw/Words về token đồng/nâu/kem của hệ (nút chọn chế độ phân biệt bằng *nhãn plate* thay vì hai pill giống hệt) | Màn chọn chế độ | Rẻ nhất, sửa điểm generic nặng nhất (B.5.1); không đụng bố cục |
| **P0** | Bỏ dấu tròn cam "PF" ngay (kể cả khi dấu cáo chưa xong); khi dấu cáo chốt thì đóng nhất quán 100% tranh đã giải | Kệ + home | Điểm "placeholder" dễ thấy nhất trên ảnh chụp quảng bá sau này (B.5.2) |
| **P1** | Hệ nhãn tường C.1 cho lưới kệ + thẻ Continue: hết cắt cụt "…", chip "Masterpiece" → dấu đồng trên nhãn | Home/kệ | Kệ là màn người lạ thấy đầu tiên (ảnh Play Store); sửa bằng dữ liệu đã có sẵn |
| **P1** | Khung + mat C.2 quanh bàn #205, nằm trong lề sẵn có; panel câu chuyện hoàn thành trình bày dạng plate C.5 | Màn chơi + hoàn thành #205 | Đi cùng lát thi công #205/graft PLAY-1 đang chờ, không mở lát mới; phải qua Fable phán hình học như mọi erratum ngang trước đây |
| **P1** | Dịch Store + Word mode khỏi màu tím mặc định: nút/link/chip từ về token hệ; chip từ của Words trình bày như *thẻ từ in* (nền giấy, nét mực) | Store, Word play | Hai màn này là nơi người mua/người chơi Words chạm vào; tím mặc định là dấu template lộ nhất sau teal |
| **P2** | Chất giấy C.3 (grain + gáy album rõ hơn) | Mọi màn nền | Cần vòng test A23 + hai mode riêng; làm sau khi P0/P1 ổn định để không trộn biến |
| **P2** | Thanh tiến trình: thay LinearProgressIndicator bằng "đường phục chế" mảnh màu đồng có dấu cáo nhỏ ở đầu tiến độ (gắn C.4) | Home/kệ | Đẹp nhưng là thay đổi thành phần lặp khắp nơi — làm cuối, một lần, nhất quán |

**Điều kiện nghiệm thu cho mọi mục trên** (theo luật sẵn có của Paul, không thêm luật mới): test cả light + dark bằng kết quả nhìn thấy được; kiểm iPhone/iPad/PC width cho màn ngoài game và A23 cho màn chơi; riêng cảm giác ghép vẫn theo tiêu chí hạng đầu sẵn có — **snap mượt như puffies., tay Paul trên A23 mới chốt**, bản rà này không thay đổi tiêu chí đó.

## Thiếu bằng chứng — ghi rõ để Paul biết giới hạn của bản rà

1. **#205 chưa có ảnh chụp thật trên A23 trong hồ sơ** — mọi nhận định về màn chơi #205 (B.4) dựa trên mô tả bản Duet + video mock; cần ảnh thật sau lát thi công để rà lại.
2. **puffies. không có ảnh chụp màn hình trong hồ sơ** — dấu ấn của puffies. được trích từ listing/Apple Developer story và trải nghiệm tay của Paul 19/12, không phải từ ảnh rà trực tiếp của phòng.
3. **Golden theme_select/store/word_play là khung xương 28/11–2/12** không nạp font/ảnh — bằng chứng về hình dạng thành phần, không phải diện mạo cuối; diện mạo theme_select hiện tại trên máy thật chưa được xác nhận (B.3).
4. competitor-uiux-research-2026-12-01.md được nhắc trong đầu bài nhưng bản rà này không cần tới vì hai file competitor 19/12 + ảnh mẫu Masterpieced đã đủ cho các nhận định trên; không trích dẫn gì từ file 1/12.

— Hết bản rà. Phòng không tự phong hạng: các đề xuất ở mục C chờ Paul phán, mục D chờ Paul chốt thứ tự trước khi thành erratum/brief thi công.

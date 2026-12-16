# CỔNG THIẾT KẾ MENU — Hamburger + trang Menu + Sound (Chime/Haptic/Off) + Store trong Menu

- **Trạng thái: PR DRAFT — tài liệu cổng thiết kế, mock tĩnh, CHƯA code, CHƯA phải contract.**
- Ngày: 16/12/2026 · Base: main `800c07dca1` · Phòng build trình; Paul đã phán các điểm chính (§0), phán áp soát Carbon (§0A, 19:11 AEDT 16/12/2026), và **duyệt cả gói 6 câu hỏi mở cuối (Q1/Q2/Q3/Q4/Q7/Q9) lúc 19:29 AEDT 16/12/2026 — §0B**. Cổng đã đủ phán: bước tiếp theo là contract **MENU-1** chính thức theo lệ contract → test → feat.
- Mock đi kèm: `harness/drafts/menu-gate/` (bộ v4 hiện hành — đã áp Carbon, dựng trên khung app thật — token `PaperFoxTokens` light/dark của main `800c07dca1`, font app thật, ảnh kệ A23 thật). Hồ sơ dựng đầy đủ: thư mục draft của phòng build (NOTES v1–v4).

## §0 — Các quyết định Paul ĐÃ CHỐT (không mở lại ở cổng này)

1. **Danh sách menu (duyệt 18:14 AEDT 16/12/2026, "Anh ok nhé"):** trên màn hình chính có đường vào **Setting · Sound · Privacy** với nội dung:
   - **Sound** (mở nhanh): Music bật/tắt; Sound Effects bật/tắt; phản hồi đặt mảnh **Chime / Haptic / Off**, mặc định **Haptic** (gộp erratum SOUND-1 — xem §0.4; nhãn tiếng Anh đã đổi theo soát Carbon, xem §0A.1).
   - **Setting**: Appearance (Sáng/Tối); Keep-screen-on khi đang chơi (hàng phụ, trình bày nhỏ gọn); Restore Purchases; Support (email `paperfoxtail.support@gmail.com`); About (phiên bản, PaperFoxtail); Rate the App; Show Intro Again.
   - **Privacy**: mở Privacy Policy — link ngoài tới URL policy chính thức `https://paperfox-jigsaw-puzzles-67b64.web.app/privacy-policy` (bản v3 đã duyệt, chờ publish — **điều kiện ship ở §0A.6**).
2. **Hình thức vào menu (đổi hướng 18:50, duyệt vị trí 18:58):** KHÔNG dùng dải thẻ dưới masthead (phương án v1 đã bị thay). Trên home chỉ có **một nút hamburger ở vị trí A — cuối hàng masthead, bên phải chữ "PaperFox"** (vùng chạm 48×48 dp), **có khung đĩa như nút back** (§0A.8), không kèm chữ "Menu". **Vị trí B (trái masthead) đã loại.** Bấm hamburger mở **một trang Menu riêng** (không drawer, không sheet).
3. **Store vào trang Menu (lệnh 18:59):** home **bỏ hẳn** chữ Store ở hàng tiện ích trên cùng. Trang Menu cộng hàng **Store › ở đầu danh sách**; màn Store hiện **5 gói level**: Level 1 (`level1_pack` US$3.99) hiện bình thường với nút giá / trạng thái Owned; **Level 2–5 hiện thẻ tĩnh "Coming Soon", TUYỆT ĐỐI không hiện nút giá** (§0A.3). Giá hiển thị lấy từ `priceString` của RevenueCat như luật hiện hành, không ghi cứng trong code. Đường mua hiện tại qua đĩa khoá trong folio → paywall **không đổi**; Restore Purchases giữ trong Setting. Trạng thái Owned phải đồng bộ giữa màn Store và các điểm khoá.
4. **Erratum SOUND-1 gộp chung cổng này (Paul quyết 17:53; nhãn cập nhật theo §0A.1):** mục chọn phản hồi đặt-đúng 3 trạng thái **Chime / Haptic / Off**, mặc định **Haptic**, thiết kế chung một chỗ với mục Sound của menu (một cài đặt, một UI, một nơi lưu):
   - Chime = tiếng P1 hiện tại, giữ nguyên asset và hành vi; Haptic = rung nhẹ một nhịp kiểu light impact, đúng một lần mỗi lần đặt đúng (một phản hồi duy nhất mỗi lần thả, như Q7 của SOUND-1); Off = không phản hồi.
   - Chỉ áp cho đặt-đúng ở mode Jigsaw. Đặt sai: im lặng, không rung. Words: không đổi. Chime hoàn thành C2 / masterpiece M1: giữ nguyên là âm thanh.
   - Chọn Chime mà công tắc Sound Effects đang Tắt thì không phát tiếng (Sound là cổng chung của SFX) — và UI phải nói rõ trạng thái đó (§0A.4). Rung tôn trọng cài đặt haptic của hệ điều hành.
   - **Máy không có motor rung:** luật dự phòng ở §0A.7.
   - Nghiệm thu §6.2 của SOUND-1 vẫn đứng; erratum này xuất phát từ cảm giác chơi thật, không phải lỗi của feat đã merge.
5. **Nút back (duyệt qua phản hồi 18:58):** các màn con dùng **nút back đĩa tròn có chủ đích** (đĩa 40 dp nền `tray`, viền `edge`, chevron `ink`, vùng chạm 48×48 dp, đúng token hai mode). **Home là màn gốc — tuyệt đối không có nút back.** Hamburger dùng chung ngôn ngữ đĩa này (§0A.8).
6. **Mọi công tắc/lựa chọn PHẢI lưu bền qua restart và PHẢI có test persist** (Music, Sound Effects, Chime/Haptic/Off, Appearance, Keep-screen-on). Căn cứ: quét review đối thủ — công tắc tự bật lại sau khi tắt khiến người chơi gỡ app. Bộ kịch bản persist bắt buộc ở §5.1 (theo Carbon).
7. **Không hiệu ứng chớp sáng khi đặt mảnh** — nguyên tắc đứng (một case review nghiêm trọng liên quan rối loạn co giật ở game khác). Phản hồi đặt mảnh chỉ là tiếng Chime hoặc rung nhẹ hoặc không gì.
8. **Áp dụng + kiểm thử ở cả light mode và dark mode, test đo KẾT QUẢ nhìn thấy bằng ngưỡng pixel cụ thể** (§5.3, theo Carbon) — luật Paul 15/12; và kiểm các bề rộng **phone (~390 dp) / tablet (768 dp dọc, 1024–1180 dp ngang) / desktop** — nói rõ width nào render thật, width nào audit code.
9. **Lối tắt âm thanh TRONG VÁN qua menu Pause (cộng theo §0A.2):** người chơi đang ghép phải chỉnh được Music / Sound Effects / Snap Feedback ngay trong menu Pause của ván, không bị đá ra khỏi bàn ghép.

## §0A — ÁP SOÁT CARBON (Paul phán 19:11 AEDT 16/12/2026: "Ok sửa theo carbon đi")

Carbon soát 2 lượt (cấu trúc/UX + rủi ro/kiểm chứng). Ký hiệu nguồn: **[NV-C]** = áp nguyên văn đề xuất cụ thể của Carbon; **[ĐK]** = Carbon chỉ gắn cờ, phương án lấy theo báo cáo đối chiếu James–Carbon đã đóng khung.

1. **Bộ nhãn segmented [NV-C]** (Carbon lượt 1 §4 — CHỈNH BẮT BUỘC): bỏ hẳn nhãn "Rung"/"Ting" khỏi UI tiếng Anh ("Rung" là quá khứ của *ring*, không có nghĩa là rung). Tiêu đề mục: **"Piece Snap Feedback"** (dòng phụ: *Jigsaw mode only*). Ba lựa chọn: **Chime | Haptic | Off**. Mọi chuỗi tóm tắt, chú thích và tên giá trị cài đặt trong cổng này dùng bộ nhãn mới.
2. **Lối tắt âm thanh trong ván [NV-C hướng + ĐK hình thức]** (Carbon lượt 1 §5 — "VẤN ĐỀ THẬT — CẦN CHỈNH"): tích hợp điều khiển âm thanh vào **menu Pause** của ván chơi — người chơi chỉnh Music / Effects / Snap Feedback mà không rời bàn ghép. Hình thức đóng khung: mở **chính màn Sound dưới dạng dialog/overlay từ Pause**, dùng chung một settings store (một cài đặt, một nơi lưu — không tạo bộ điều khiển trùng lặp riêng cho trong-ván). Vào phạm vi cổng MENU này (không tách erratum riêng).
3. **Store gói chưa có nội dung [NV-C]** (Carbon lượt 1 §6): Level 2–5 vẫn liệt kê thẻ gói (giữ lộ trình "còn nhiều kỳ nữa"), nhưng **ẩn hoàn toàn nút giá**; thay bằng nhãn tĩnh không bấm được **"Coming Soon"**. Level 1 giữ nguyên (nút giá / Owned).
4. **Chime khi Sound Effects tắt [NV-C]** (Carbon lượt 1 §4): khi công tắc Sound Effects TẮT, ô **Chime trên segmented bị làm mờ (disabled)** VÀ hiện dòng chú thích ngay dưới thanh chọn: **"Sound effects are currently muted"**. Không để giao diện báo hai trạng thái mâu thuẫn (chọn Chime mà im lặng = người chơi kết luận game lỗi). → Câu hỏi Q5 cũ ĐÃ ĐÓNG theo điểm này.
5. **Bộ kiểm chứng bắt buộc [NV-C]** (Carbon lượt 2 §1, §2, §4, §6): toàn văn ở **§5** — 4 kịch bản persist, test đồng bộ tóm tắt sống đọc chuỗi thật trên UI, ngưỡng đo pixel dark/light cụ thể, cộng test vùng chạm/semantics/ngưỡng 1024 dp.
6. **Policy v3 = CHẶN SHIP [NV-C phân loại]** (Carbon lượt 2 §5.1): mục Privacy trỏ tới policy — **bản release có menu này không được ship trước khi policy v3 publish xong** và URL chính thức trả HTTP 200, đọc được trên trình duyệt ngoài. Ghi chú thực tế (từ báo cáo đối chiếu): URL hiện đang phục vụ bản v2 đang live (không phải 404) — rủi ro là lệch nội dung so với v3, nên điều kiện gỡ chặn là **v3 live trên đúng URL đó**. Việc publish là của điều phối; phòng build không tự publish, chỉ ghi điều kiện vào cổng.
7. **Máy không có motor rung [NV-C]** (Carbon lượt 2 §3): lần chạy đầu trên thiết bị báo `hasVibrator == false` → giá trị mặc định ban đầu tự gán là **Chime** (không phải Haptic), đồng thời **khoá (disable) lựa chọn Haptic** trên segmented kèm chú thích ngắn — không để mặc định thành phản hồi chết mà giao diện vẫn ghi "Feedback: Haptic". Ca test inject capability ở §5.1. Luật này ghi đồng thời vào erratum SOUND-1.
8. **Hamburger có khung đĩa [NV-C]** (Carbon lượt 1 §1): giữ icon trần **không thêm chữ "Menu"** (ký hiệu đã phổ quát; home chỉ có một nút điều hướng nên không nhiễu; thêm chữ phá bố cục bìa hồ sơ), nhưng áp **đúng ngôn ngữ đĩa của nút back** (nền `tray`, viền `edge` mảnh, đĩa 40 dp trong vùng chạm 48×48 dp) để nó đọc như một nút bấm vật lý, không phải nét vẽ trang trí. Nhãn semantics của hamburger là **"Menu"** (§5.4) dù không in chữ lên màn hình.
9. **Hàng Setting = tóm tắt sống [NV-C]** (Carbon lượt 1 §2): đổi dòng tóm tắt của hàng Setting từ danh mục tĩnh ("Appearance · Purchases · Support") sang **trạng thái sống** như các hàng khác — mẫu: **"Theme: Light · Keep screen on: Off"**. (Điểm icon mở-ngoài cho hàng Privacy + chú thích "Opens in web browser" mà Carbon cũng đề xuất: draft v3 ĐÃ làm rồi — không sửa thừa, chỉ ghi nhận.)
10. **Show Intro Again sau cờ cấu hình [NV-C]** (Carbon lượt 2 §5.2): hàng "Show Intro Again" bọc sau **cờ cấu hình tĩnh = false, ẩn hoàn toàn khỏi cây UI** (không hàng xám, không bấm-không-ăn) cho tới khi cổng SPLASH merge xong; chốt trước tên key giao tiếp cờ splash (`has_seen_intro`) trong contract. → Câu hỏi Q6 cũ ĐÃ ĐÓNG theo điểm này: cổng MENU không tự đụng cơ chế splash, chỉ chờ bật cờ.

## §0B — PHÁN GÓI 6 CÂU CUỐI (Paul duyệt cả gói, chat 19:29 AEDT 16/12/2026)

Sáu câu hỏi mở cuối của cổng (§4) đã ĐÓNG bằng một lần duyệt gói của Paul ("Duyệt cả gói 6 câu như em đề xuất"). Nguyên văn gói đã duyệt:

- **Q1:** bỏ hẳn icon ⚙ và chữ "Privacy Policy" ở hàng trên cùng khi hamburger vào — một đường vào duy nhất, tránh hai lối trùng nhau.
- **Q2:** Music/Sound Effects chỉ ở màn Sound (+ overlay Pause trong ván), bỏ bản trùng trong Settings — một cài đặt một nơi, đỡ bề mặt test đồng bộ.
- **Q3:** giữ lựa chọn "Default" (theo máy) cho Appearance như app hiện tại và cổng UI/UX đã chốt, không rút còn Light/Dark.
- **Q4:** màn Sound ở ngang/tablet dùng cột nội dung giới hạn ≤560 dp như trang Menu, không kéo toàn bề rộng.
- **Q7:** đặt thêm Restore Purchases ngay gần bề mặt gói khoá/paywall (nơi người chơi hoảng khi mất gói đã mua — theme nặng nhất trong quét review), vẫn giữ trong Setting.
- **Q9:** Sound từ trang Menu là trang đầy đủ như draft; bottom-sheet/overlay chỉ dùng cho đường trong ván từ Pause.

Hệ quả cấu trúc đã phản ánh vào §1: màn Settings từ nay KHÔNG còn hai hàng Music/Sound Effects (chúng chỉ sống ở màn Sound + overlay trong ván); Appearance giữ đủ 3 lựa chọn Light/Dark/Default; màn Sound ở mọi bề rộng dùng cột nội dung ≤560 dp.

## §1 — Cấu trúc theo draft v4 (đã áp §0A)

- **Home:** masthead PaperFox + hamburger đĩa (vị trí A). Không hàng Store, không back. Phần còn lại của kệ UI-5 giữ nguyên.
- **Trang Menu:** header (nút back đĩa tròn + "Menu"), một thẻ gộp 4 hàng × 76 dp, mỗi hàng = icon trong đĩa `tray` + nhãn + dòng tóm tắt trạng thái sống + chevron (Privacy dùng icon mở-ngoài):
  0. **Store ›** — "Level packs · Level 1 owned" → màn Store.
  1. **Sound ›** — "Music on · Effects on · Feedback: Haptic" → màn Sound.
  2. **Setting ›** — "Theme: Light · Keep screen on: Off" (tóm tắt sống, §0A.9) → màn Settings đầy đủ.
  3. **Privacy ↗** — "Privacy Policy — opens in your browser" → link ngoài.
  Dưới thẻ: dòng giải thích tính lưu bền; chân trang tên app + nhà phát triển + phiên bản.
- **Màn Sound:** (trang đầy đủ khi đi từ trang Menu — Q9/§0B; cột nội dung giới hạn **≤560 dp** ở ngang/tablet — Q4/§0B) Music (công tắc); Sound effects (công tắc); cụm **"Piece Snap Feedback"** (dòng phụ: *Jigsaw mode only*) với segmented **Chime | Haptic | Off**, mặc định Haptic, + dòng chú thích quy tắc (Haptic là một nhịp nhẹ; Chime chỉ kêu khi Sound effects bật). Trạng thái Sound Effects TẮT: ô Chime mờ-disabled + chú thích "Sound effects are currently muted" (§0A.4) — mock có bản riêng cho trạng thái này.
- **Trong ván (mới, §0A.2):** menu Pause của ván có lối vào điều khiển âm thanh — mở màn Sound dạng overlay ngay trên bàn ghép; chỉnh xong quay lại đúng ván đang dở, không qua Home/Menu.
- **Màn Store:** thẻ 5 hàng gói level; Level 1 hiện nút giá / Owned; **Level 2–5 hiện nhãn tĩnh "Coming Soon", không nút giá** (§0A.3); không khuyến mãi/hype; chân trang nhắc giá do store hiển thị.
- **Màn Settings:** giữ bố cục hiện tại — Appearance (segmented **đủ 3 lựa chọn Light/Dark/Default**, Q3/§0B), Keep-screen-on (hàng phụ 1 dòng chú thích), Restore Purchases (**và thêm một điểm Restore ở bề mặt paywall**, Q7/§0B), Support (hiện thẳng email), Rate the App, Show Intro Again (**ẩn sau cờ cho tới khi SPLASH merge**, §0A.10), About. **Hai hàng Music/Sound Effects của SOUND-1 §2.6.3 bị bỏ khỏi màn này** (Q2/§0B — chỉ còn ở màn Sound + overlay trong ván).

## §2 — Bề rộng (mock nào render, mock nào suy luận)

| Trạng thái | Phone 384×856 | Ngang 856×384 | Tablet 834×1112 | Desktop 1280×800 |
|---|---|---|---|---|
| Home + hamburger A (đĩa) | render chính | render | suy luận | suy luận |
| Trang Menu | render chính | render (thẻ 470 dp cột trái — suy luận) | suy luận (cột nội dung ≤560 dp) | suy luận |
| Sound / Sound-khi-SFX-tắt / Store / Settings | render | — | — | — |

Mọi mock là render tĩnh bằng script trên khung/token/font app thật, không phải ảnh chụp app; bản code phải kiểm lại trên A23 thật và audit breakpoint như lệ (app đổi layout ở lg=1024 dp, split-pane rộng ở 1280 dp).

## §3 — Giới hạn của draft (nói thẳng)

- Icon trong mock là glyph vẽ tay xấp xỉ icon Material thật; bản code dùng icon Flutter thật.
- Tranh folio ngoài Animals ở bản tablet/desktop là crop placeholder lặp lại.
- Màn Settings trong bộ mock là bản dựng từ bố cục hiện tại (nội dung không đổi ở v4).
- Lớp veil khoá tranh ở dark mode thuộc phạm vi SHELF-VIS-1, cổng này không thiết kế lại.
- Mock trong-ván (Pause overlay) chưa dựng ở v4 — cấu trúc đã chốt ở §1, mock bổ sung khi viết contract nếu Paul yêu cầu.

## §4 — Câu hỏi mở cho cổng — TẤT CẢ ĐÃ ĐÓNG

- **Q1 — ĐÃ ĐÓNG (§0B):** bỏ hẳn icon ⚙ và chữ "Privacy Policy" ở hàng trên cùng khi hamburger vào — một đường vào duy nhất.
- **Q2 — ĐÃ ĐÓNG (§0B):** Music/Sound Effects chỉ ở màn Sound (+ overlay Pause trong ván); bỏ bản trùng trong Settings.
- **Q3 — ĐÃ ĐÓNG (§0B):** giữ "Default" (theo máy) cho Appearance như app hiện tại.
- **Q4 — ĐÃ ĐÓNG (§0B):** màn Sound ở ngang/tablet dùng cột nội dung giới hạn ≤560 dp như trang Menu.
- **Q7 — ĐÃ ĐÓNG (§0B):** đặt thêm Restore Purchases ngay gần bề mặt gói khoá/paywall, vẫn giữ trong Setting.
- **Q9 — ĐÃ ĐÓNG (§0B):** Sound từ trang Menu là trang đầy đủ như draft; overlay/bottom-sheet chỉ cho đường trong ván từ Pause.
- **Q10 — ĐÃ ĐÓNG (§0A.5):** giữ dòng tóm tắt sống, kèm test đồng bộ bắt buộc ở §5.2.
- **Q11 — ĐÃ ĐÓNG (§5.4):** nhãn semantics hamburger = "Menu", back = "Back", segmented mang role radio + cờ selected (theo Carbon lượt 2 §6.3).
- **Q5, Q6 — ĐÃ ĐÓNG** ở §0A.4 và §0A.10. (Q8 vị trí hamburger đã đóng từ trước: A.)

## §5 — Kiểm chứng bắt buộc (theo Carbon lượt 2 — khoá vào contract → test viết trước)

### §5.1 Persist — 4 kịch bản (Carbon lượt 2 §1) + capability (lượt 2 §3)
1. **Cold-kill ngay sau khi gạt (flush race):** gạt tắt Music → huỷ instance kho lưu trữ và khởi tạo lại từ file đĩa thô ngay (mô phỏng vuốt đóng app <50 ms), không thoát êm. Assert đọc lại = Off.
2. **Tái tạo UI khi đổi cấu hình:** mở Setting → đổi Feedback → đổi theme hệ thống Light↔Dark VÀ xoay qua ngưỡng **1024 dp** (cây UI dựng lại hoàn toàn). Assert giá trị không bị sự kiện mặc định lúc mount ghi đè ngược xuống kho.
3. **Migration từ bản cũ:** nạp file cài đặt của bản app hiện tại (chỉ có key Music/Effects cũ, **chưa có** key Feedback) → chạy code mới. Assert các giá trị cũ giữ nguyên, key mới nhận mặc định đúng (Haptic, hoặc Chime nếu máy không rung — §0A.7).
4. **Clear Cache (không phải Clear Data):** gạt tắt Effects → xoá `cacheDir` → mở lại. Assert Effects vẫn Off (bắt lỗi lưu config vào vùng tạm).
5. **Capability rung:** inject `VibratorCapability = false` ở lần chạy đầu (kho trống) → assert kho lưu trữ VÀ dòng tóm tắt đều hiện Feedback: **Chime**, không phải Haptic.

### §5.2 Đồng bộ tóm tắt sống (Carbon lượt 2 §2 — rủi ro Cao)
- **Test end-to-end đọc chuỗi thật trên UI:** mở Menu → đọc chuỗi semantics/DOM thực tế đang vẽ → vào Setting → tắt Music, đổi Feedback sang Off → quay lại bằng **nút back đĩa tròn** (và một ca bằng **cử chỉ Back hệ thống**) → ngay frame ổn định đầu tiên ở Menu, assert chuỗi hiển thị là "Music off · Effects on · Feedback: Off". **Cấm assert qua biến trong store** — lỗi kinh điển là màn Menu nằm dưới stack không chạy lại init nên hiện trạng thái cũ.
- **Test tràn chữ:** dòng tóm tắt tổ hợp dài nhất ở bề rộng **384 dp × font scale 1.3** — assert bounding box không cắt mất vế cuối (Feedback: …).

### §5.3 Đo pixel kết quả nhìn thấy (Carbon lượt 2 §4 — từ ảnh render thật, CẤM tính từ mã hex)
- Chữ: tương phản hiệu dụng **≥ 4.5:1**; icon/khay: **≥ 3.0:1** (lấy mẫu pixel tâm nét gạch hamburger so với nền giấy sát cạnh, bán kính 4 dp; công thức độ chói WCAG).
- Đĩa back/hamburger: tương phản nền đĩa so với nền trang **≥ 1.3:1**, hoặc chevron/glyph trong đĩa so với nền đĩa **≥ 4.5:1**.
- Segmented ở dark mode: chênh độ chói nền nấc Active so với rãnh Inactive **≥ 1.6:1** (hoặc chữ nấc Active ≥ 4.5:1 trên nền Active và phân biệt rõ với Inactive).
- Hàng Menu: chữ chính ≥ 4.5:1 và **dòng tóm tắt (chữ phụ, sau blend) vẫn ≥ 4.5:1** ở cả hai mode.

### §5.4 Vùng chạm + semantics + ngưỡng layout (Carbon lượt 2 §6)
- Vùng chạm hamburger và đĩa back **≥ 48×48 dp ở mọi breakpoint** (đo hit-test/semantic bounds thật), mép ngoài vùng chạm tôn trọng `systemGestureInsets` (chống cử chỉ Edge-Back nuốt chạm).
- Đổi kích thước khi đang mở màn con: mở Setting ở 768 dp → resize lên 1024 dp và 1180 dp → assert màn Setting vẫn mở đúng chỗ, Back quay về đúng Menu/Home, không kẹt stack, không chồng luồng nhạc.
- TalkBack/semantics: hamburger có nhãn **"Menu"**, nút back có nhãn **"Back"**, 3 nấc Feedback mang thuộc tính nhóm chọn-một (role radio / mutually-exclusive group) + cờ `selected` khớp kho cài đặt.

## §6 — Trình tự sau cổng

Paul đã phán toàn bộ câu hỏi mở (§4 — gói cuối duyệt 19:29 AEDT 16/12/2026, §0B) → **viết contract MENU-1 (gộp erratum SOUND-1 Chime/Haptic/Off)** → PR test viết trước (gồm toàn bộ §5) → PR feat → Opus soát → merge theo lệ (đủ ba khóa mới dùng uỷ quyền code-owner đứng). Không code thật trước khi contract được duyệt. **Điều kiện ship của bản release chứa menu: policy v3 đã publish (§0A.6).**

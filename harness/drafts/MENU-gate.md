# CỔNG THIẾT KẾ MENU — Hamburger + trang Menu + Sound (Ting/Rung/Tắt) + Store trong Menu

- **Trạng thái: PR DRAFT — tài liệu cổng thiết kế, mock tĩnh, CHƯA code, CHƯA phải contract.**
- Ngày: 16/12/2026 · Base: main `800c07dca1` · Phòng build trình, chờ soát (Carbon) + Paul phán các câu hỏi mở ở §4, sau đó mới viết contract MENU chính thức theo lệ contract → test → feat.
- Mock đi kèm: `harness/drafts/menu-gate/` (bộ v3 hiện hành, dựng trên khung app thật — token `PaperFoxTokens` light/dark của main `800c07dca1`, font app thật, ảnh kệ A23 thật). Hồ sơ dựng đầy đủ: thư mục draft của phòng build (NOTES v1–v3).

## §0 — Các quyết định Paul ĐÃ CHỐT (không mở lại ở cổng này)

1. **Danh sách menu (duyệt 18:14 AEDT 16/12/2026, "Anh ok nhé"):** trên màn hình chính có đường vào **Setting · Sound · Privacy** với nội dung:
   - **Sound** (mở nhanh): Music bật/tắt; Sound Effects bật/tắt; phản hồi đặt mảnh **Ting / Rung / Tắt**, mặc định **Rung** (gộp erratum SOUND-1 — xem §0.4).
   - **Setting**: Appearance (Sáng/Tối); Keep-screen-on khi đang chơi (hàng phụ, trình bày nhỏ gọn); Restore Purchases; Support (email `paperfoxtail.support@gmail.com`); About (phiên bản, PaperFoxtail); Rate the App; Show Intro Again.
   - **Privacy**: mở Privacy Policy — link ngoài tới URL policy chính thức `https://paperfox-jigsaw-puzzles-67b64.web.app/privacy-policy` (bản v3 đã duyệt, chờ publish; khi publish xong là khớp).
2. **Hình thức vào menu (đổi hướng 18:50, duyệt vị trí 18:58):** KHÔNG dùng dải thẻ dưới masthead (phương án v1 đã bị thay). Trên home chỉ có **một nút hamburger 3 gạch ở vị trí A — cuối hàng masthead, bên phải chữ "PaperFox"** (vùng chạm 48×48 dp). **Vị trí B (trái masthead) đã loại.** Bấm hamburger mở **một trang Menu riêng** (không drawer, không sheet).
3. **Store vào trang Menu (lệnh 18:59):** home **bỏ hẳn** chữ Store ở hàng tiện ích trên cùng. Trang Menu cộng hàng **Store › ở đầu danh sách**; màn Store hiện **5 gói level** để mua (Level 1 `level1_pack` US$3.99; Level 2–5 US$1.99/gói — giá hiển thị lấy từ `priceString` của RevenueCat như luật hiện hành, không ghi cứng trong code). Đường mua hiện tại qua đĩa khoá trong folio → paywall **không đổi**; Restore Purchases giữ trong Setting. Trạng thái Owned phải đồng bộ giữa màn Store và các điểm khoá.
4. **Erratum SOUND-1 gộp chung cổng này (Paul quyết 17:53):** mục chọn phản hồi đặt-đúng 3 trạng thái **Ting / Rung / Tắt**, mặc định **Rung**, thiết kế chung một chỗ với mục Sound của menu (một cài đặt, một UI, một nơi lưu):
   - Ting = tiếng P1 hiện tại, giữ nguyên asset và hành vi; Rung = rung nhẹ một nhịp kiểu light impact, đúng một lần mỗi lần đặt đúng (một phản hồi duy nhất mỗi lần thả, như Q7 của SOUND-1); Tắt = không phản hồi.
   - Chỉ áp cho đặt-đúng ở mode Jigsaw. Đặt sai: im lặng, không rung. Words: không đổi. Chime hoàn thành C2 / masterpiece M1: giữ nguyên là âm thanh.
   - Chọn Ting mà công tắc Sound Effects đang Tắt thì không phát ting (Sound là cổng chung của SFX); rung tôn trọng cài đặt haptic của hệ điều hành.
   - Nghiệm thu §6.2 của SOUND-1 vẫn đứng; erratum này xuất phát từ cảm giác chơi thật, không phải lỗi của feat đã merge.
5. **Nút back (duyệt qua phản hồi 18:58):** các màn con dùng **nút back đĩa tròn có chủ đích** (đĩa 40 dp nền `tray`, viền `edge`, chevron `ink`, vùng chạm 48×48 dp, đúng token hai mode). **Home là màn gốc — tuyệt đối không có nút back.**
6. **Mọi công tắc/lựa chọn PHẢI lưu bền qua restart và PHẢI có test persist** (Music, Sound Effects, Ting/Rung/Tắt, Appearance, Keep-screen-on): đổi giá trị → khởi động lại app → đọc lại đúng giá trị. Căn cứ: quét review đối thủ — công tắc tự bật lại sau khi tắt khiến người chơi gỡ app. Test persist là điều kiện bắt buộc của erratum lẫn feat menu.
7. **Không hiệu ứng chớp sáng khi đặt mảnh** — nguyên tắc đứng (một case review nghiêm trọng liên quan rối loạn co giật ở game khác). Phản hồi đặt mảnh chỉ là tiếng Ting hoặc rung nhẹ hoặc không gì.
8. **Áp dụng + kiểm thử ở cả light mode và dark mode, test đo KẾT QUẢ nhìn thấy** (luật Paul 15/12), và kiểm các bề rộng **phone (~390 dp) / tablet (768 dp dọc, 1024–1180 dp ngang) / desktop** — nói rõ width nào render thật, width nào audit code.

## §1 — Cấu trúc theo draft v3

- **Home:** masthead PaperFox + hamburger (vị trí A). Không hàng Store, không back. Phần còn lại của kệ UI-5 giữ nguyên.
- **Trang Menu:** header (nút back đĩa tròn + "Menu"), một thẻ gộp 4 hàng × 76 dp, mỗi hàng = icon trong đĩa `tray` + nhãn + dòng tóm tắt trạng thái sống + chevron (Privacy dùng icon mở-ngoài):
  0. **Store ›** — "Level packs · Level 1 owned" → màn Store.
  1. **Sound ›** — "Music on · Effects on · Feedback: Rung" → màn Sound.
  2. **Setting ›** — "Appearance · Purchases · Support" → màn Settings đầy đủ.
  3. **Privacy ↗** — "Privacy Policy — opens in your browser" → link ngoài.
  Dưới thẻ: dòng giải thích tính lưu bền; chân trang tên app + nhà phát triển + phiên bản.
- **Màn Sound:** Music (công tắc); Sound effects (công tắc); cụm "Piece placement feedback" (chú thích: chỉ Jigsaw, chỉ khi đặt đúng) với segmented Ting | Rung | Off mặc định Rung + dòng chú thích quy tắc cổng (Ting chỉ kêu khi Sound effects bật; rung là một nhịp nhẹ).
- **Màn Store:** thẻ 5 hàng gói level; gói đã mua hiện trạng thái Owned; gói chưa mua hiện pill giá làm nút mua; không khuyến mãi/hype; chân trang nhắc giá do store hiển thị.
- **Màn Settings:** giữ bố cục hiện tại — Appearance (segmented), Keep-screen-on (hàng phụ 1 dòng chú thích), Restore Purchases, Support (hiện thẳng email), Rate the App, Show Intro Again, About.

## §2 — Bề rộng (mock nào render, mock nào suy luận)

| Trạng thái | Phone 384×856 | Ngang 856×384 | Tablet 834×1112 | Desktop 1280×800 |
|---|---|---|---|---|
| Home + hamburger A | render chính | render | suy luận | suy luận |
| Trang Menu | render chính | render (thẻ 470 dp cột trái — suy luận) | suy luận (cột nội dung ≤560 dp) | suy luận |
| Sound / Store / Settings | render | — | — | — |

Mọi mock là render tĩnh bằng script trên khung/token/font app thật, không phải ảnh chụp app; bản code phải kiểm lại trên A23 thật và audit breakpoint như lệ (app đổi layout ở lg=1024 dp, split-pane rộng ở 1280 dp).

## §3 — Giới hạn của draft (nói thẳng)

- Icon trong mock là glyph vẽ tay xấp xỉ icon Material thật; bản code dùng icon Flutter thật.
- Tranh folio ngoài Animals ở bản tablet/desktop là crop placeholder lặp lại.
- Màn Settings trong bộ mock là bản dựng từ bố cục hiện tại, chưa dựng lại ở v3 (nội dung không đổi).
- Lớp veil khoá tranh ở dark mode thuộc phạm vi SHELF-VIS-1, cổng này không thiết kế lại.

## §4 — Câu hỏi mở còn lại cho cổng (chờ Paul phán / Opus–Carbon góp ý)

- **Q1 (phần còn lại):** icon ⚙ và chữ "Privacy Policy" ở hàng trên cùng của app hiện tại — bỏ hẳn khi hamburger vào, hay giữ song song? (Phần Store của hàng này đã quyết ở §0.3.)
- **Q2:** Music/Sound Effects chỉ sống ở màn Sound, hay giữ trùng trong màn Settings như app hiện tại? (Một cài đặt hai nơi = tăng bề mặt test persist/đồng bộ.)
- **Q3:** Appearance giữ lựa chọn thứ ba "Default" (theo máy) như app hiện tại, hay rút còn Light/Dark đúng chữ Paul duyệt?
- **Q4:** Panel Sound ở ngang/tablet (nếu dạng sheet được chọn ở Q9) bố trí thế nào?
- **Q5:** Khi Sound Effects đang Tắt, lựa chọn Ting trong segmented có làm mờ kèm chú thích, hay giữ nguyên + dòng chú thích như draft?
- **Q6:** "Show Intro Again" phụ thuộc cơ chế cờ splash (SPLASH Phần B đang gác) — cổng MENU phối hợp thứ tự, không tự đụng cờ splash.
- **Q7:** Có đặt thêm Restore Purchases gần bề mặt gói khoá (nơi người chơi hoảng) ngoài màn Setting không?
- **Q9:** Sound là trang đầy đủ (như draft v3) hay bottom-sheet đè trên trang Menu (giữ cảm giác "mở nhanh" của v1)?
- **Q10:** Dòng tóm tắt sống trên trang Menu — giữ (kèm test đồng bộ sau khi quay lại từ màn con) hay rút còn nhãn + chevron trơn?
- **Q11:** Nhãn semantics của hamburger (đề xuất "Menu" + hint) — chốt cùng test TalkBack như lệ.
- (Q8 vị trí hamburger đã đóng: A.)

## §5 — Trình tự sau cổng

Paul phán các câu hỏi mở → viết contract MENU (gộp erratum SOUND-1 Ting/Rung/Tắt) → PR test viết trước (gồm test persist bắt buộc) → PR feat → Opus soát → merge theo lệ (đủ ba khóa mới dùng uỷ quyền code-owner đứng). Không code thật trước khi contract được duyệt.

# Contract UI-5 — Màn hình chính: Bàn đọc & Tủ lưu trữ (Shelf redesign)

Bước **UI-5** nâng cấp màn hình chính (kệ, `ThemeSelectScreen`)
theo **Hướng 3 "Bàn đọc & Tủ lưu trữ" (The Reading Desk &
Folios)** của Carbon, cộng **3 tinh chỉnh** của Carbon vòng 2,
qua **cổng thiết kế Opus** (verdict API, hồ sơ
`~/workspace/puzze-game/api-review-shelf-gate/verdict-1.md` —
gồm phát hiện xuyên suốt X1–X5, phán Q1–Q8 và 14 ràng buộc
bắt buộc ở cuối; mọi ràng buộc đó đều được thi hành trong
contract này và được dẫn chiếu theo số). Paul chốt hướng +
tinh chỉnh lúc **18:23 AEDT 14/12/2026** và chốt điểm mở (OP)
của cổng lúc **18:29 AEDT 14/12/2026** (hồ sơ
`~/workspace/puzze-game/shelf-carbon-2026-12-14/paul-decision.md`;
toàn văn Carbon: `carbon-verdict.md` — Hướng 3 ở Phần 2 — và
`carbon-verdict-2.md` — 3 tinh chỉnh ở Phần 2; hai hướng phụ
4/5 trong `carbon-verdict-2.md` Phần 1 **không** thuộc bước
này). Mọi số/code trong contract này audit tại main
`12944b8a5e5aa81a374e3dcdd8b5b3900325bf5b` (đã gồm **contract**
erratum UI-3.1, PR #143 — **chưa** gồm PR feat của erratum,
xem §1.7) trong worktree `ui5-contract`. Các sự kiện
và nguồn liệt kê ở mục "Sự kiện đã kiểm chứng" cuối file;
những gì chưa có nguồn nằm ở mục "Chưa có nguồn — cấm tự
điền" và **không** được viết thành đặc tả trong §2. Các điểm
phòng phải tự quyết vì nguồn không cho sẵn được kê khai tại
§0.5 — Paul duyệt §0 là duyệt luôn các điểm đó.

## §0 — Quyết định trình Paul

### 0.1 Đã chốt từ trước (không mở lại ở PR này)

1. **Tên/đánh số bước:** UI-5, tiền tố test `UI5-`, nhánh
   cổng `check_e_step.sh UI-5`, một dòng ci.yml UI-5 thuộc
   **PR feat** (§7 — theo §7 của contract RAMP-1: dòng ci.yml
   đi cùng nhánh cổng do feat cài; phòng tự dán + commit qua
   Chrome đã đăng nhập của Paul theo luật 13/12/2026 và đọc
   lại hash khớp byte). Hàng đợi: UI-5 ưu tiên trước
   SOUND-1 (Paul chốt 18:23 AEDT 14/12/2026 — để kịp build
   Closed Testing ~21/12 nếu cổng qua nhanh); RAMP-1 đang
   chạy chồng riêng, không đổi thứ tự vì bước này.
   **Phụ thuộc cứng:** PR feat UI-5 chỉ bắt đầu sau khi PR
   feat của erratum UI-3.1 (cài `completionUsesTwoColumns`)
   đã merge main (§0.5.7); mốc ~21/12 vì vậy phụ thuộc cả
   feat erratum UI-3.1 — feat đó đứng trước UI-5 trong
   hàng đợi.
2. **Hướng thiết kế = Hướng 3 của Carbon + 3 tinh chỉnh**
   (Paul chốt 18:23 AEDT 14/12/2026): Bàn đọc là hero thật
   (ván đang dở, hoặc "Suggested Print" khi không có ván
   dở); 5 folio dạng triptych; **một ngăn mở duy nhất**
   (accordion — tinh chỉnh 1); **vạch mực tách free/khóa**
   thay ổ khóa nặng trong ruột ngăn (tinh chỉnh 2);
   **ngăn tự rớt 2 cột → 1 cột khi chữ phóng ≥ 1.4**
   (tinh chỉnh 3). Hồn "Tập tranh bảo tàng" của bản A đã
   chốt ở cổng UI/UX (UI-4 §0.1.2) giữ nguyên: giấy/mực,
   Fraunces cho tiêu đề, Atkinson cho chữ thân, vàng
   `masterpieceGold` khan hiếm — chỉ cho dấu ấn kiệt tác.
3. **OP — số phận màn chọn tranh cũ: THAY HẲN** (Paul chốt
   18:29 AEDT 14/12/2026, theo đề xuất của cổng Q3.5): kệ
   **không còn điều hướng** sang màn chọn tranh; mọi đường
   quay về — màn hoàn thành ("Back to themes"), Play
   again (qua các lần back sau đó), back từ bàn chơi —
   đều về **kệ với ngăn của theme tương ứng mở sẵn**.
   Phân biệt cứng hai trạng thái vào kệ: **mở app tươi =
   mọi ngăn đóng** (phán Q3.1 của cổng, giữ nguyên);
   **"mở sẵn ngăn" chỉ áp cho các đường quay về sâu** ở
   §2.7. Chi tiết từng lối vào: §1.6 + §2.7.
4. **Luật đứng của dự án áp nguyên:** token
   `PaperFoxTokens` là nguồn màu duy nhất (không token
   mới, không `Color(0x…)`/`Colors.` trong
   `lib/features/**`); mặc định Light, người chơi tự chọn
   Dark (UI-2); chữ 200% không vỡ ở bề rộng cổng (rubric
   §5 + thresholds `text_scale_test: 2.0`); máy chuẩn
   Galaxy A23 (SM-A235F/DS, Android 14, RAM 4 GB); không
   tính năng mới (không Daily/streak/tiền tệ — Daily/
   Mystery vẫn là v1.1); sự kiện analytics giữ đúng bảng
   đã khóa của S4-01 (không thêm/bớt sự kiện).
5. **Cổng thiết kế là nguồn đặc tả cao nhất của bước này**
   sau quyết định của Paul: phán Q1–Q8 và 14 ràng buộc bắt
   buộc của verdict cổng là đặc tả phải thi hành; chỗ nào
   contract này diễn giải khác chữ của cổng thì ghi rõ là
   diễn giải và nêu lý do (§0.5) để Paul/Opus phán khi
   duyệt/soát contract.

### 0.2 Nguyên văn chữ hiển thị mới — trình Paul duyệt

Toàn bộ chữ hiển thị MỚI của bước này (tiếng Anh — X5;
nguyên tắc Q8: giọng bảo tàng, không dấu chấm than, không
từ khẩn cấp/khuyến mãi, số lấy từ catalog, số ít/số nhiều
đúng). Chữ đã có trên các màn hiện hành (tên theme, "Store",
"Privacy Policy", "Settings", pill "Masterpiece", dạng
"`<n>` of `<m>`" của nấc D4, nhãn tile) giữ nguyên văn,
không liệt kê lại.

| # | Bề mặt | Nguyên văn | Ghi chú |
|---|---|---|---|
| C1 | Masthead, dòng lưu trữ | `Collection Archive · {solved} of {total} Prints Restored` | `{solved}`/`{total}` = tổng trên toàn catalog (§2.1); khi `total == 1` thì `1 Print Restored` — dạng số ít chỉ đổi danh từ sau `{total}` |
| C2 | Masthead ngang, dạng rút gọn | `{solved}/{total} Restored` | Chỉ ở masthead ngang (§2.5); bị bỏ khỏi masthead khi chữ ≥ ngưỡng 1.4 (Q5.4) |
| C3 | Bàn đọc, trạng thái ván dở — nút | `Continue` | Chữ hiện hành của thẻ Continue UI-4, giữ nguyên |
| C4 | Bàn đọc, trạng thái ván dở — dòng đĩa | `{title}` rồi dòng `{creator}, {creationYear}` rồi `{percent}%` | Dữ kiện manifest (§2.2); `{percent}` theo `inProgressPercent` như UI-4 |
| C5 | Bàn đọc, trạng thái gợi ý — nhãn đĩa phụ | `Suggested Print` | Hiện trên dòng đĩa, trên tên tranh |
| C6 | Bàn đọc, trạng thái gợi ý — nút | `Begin` | Một chạm đi đúng luồng chạm tile (§2.2) |
| C7 | Folio, dòng kiệt tác — chưa giải | `Includes 1 Masterpiece` | Kèm chấm tròn viền vàng (§2.3); số `1` là số kiệt tác mỗi theme theo luật manifest (đúng 1 cờ/(theme, level) — validator gác; không phải số hardcode từ catalog — xem §2.3) |
| C8 | Folio, dòng kiệt tác — đã giải | pill `Masterpiece` + `{masterpieceTitle}` | Pill dùng đúng nguyên văn + hình thức pill tile của S3-04a/UI-3.1 §2.3 (nền `disc`, viền vàng 1,5 px, chữ `ink`) |
| C9 | Vạch mực trong ruột ngăn | `The Level 1 Pack unlocks all remaining prints` | Theo mô hình mua thật (§0.4): gói là toàn cục, câu chữ nói đúng phạm vi gói — không nói "theme này" (X1) |

**Không** có chữ "Full Edition" ở bất cứ đâu: nút Store giữ
nguyên chữ `Store` hiện hành (§0.5 điểm 4 — "Full Edition"
sai mô hình mua vì gói `level1_pack` chỉ mở Level 1, không
mở các level trả phí sau).

### 0.3 Nguyên văn nhãn semantics mới — ghim lại (thay §1.4 của UI-4 cho các bề mặt bị chạm)

Nhãn đã khóa của UI-4 §1.4 được ghim lại như sau. Bất biến
(gác bởi UI5-T1-21 và bởi hai flow Maestro khóa, §1.5):
nhãn node folio và nhãn tile giữ **nguyên từng byte** dạng
UI-4 ở mọi cấu hình kệ; trạng thái ngăn không đi vào chuỗi
nhãn (§0.3.1). Thay đổi chuỗi nhãn duy nhất trên bề mặt cũ
là đoạn `, masterpiece` **chèn sau `{title}`** của nhãn
Continue khi tranh là kiệt tác (§0.3.2) — đây là chèn giữa
chuỗi, không phải hậu tố; ca tranh thường giữ nguyên từng byte.

1. **Node folio (thẻ theme):** nhãn giữ **nguyên từng byte**
   dạng UI-4 §1.4 hiện hành
   "`{Name} theme[, {n} solved][, locked]`"
   (theme_select_screen.dart, `_ThemeCard._label`) ở mọi
   cấu hình kệ — **không** cộng chữ trạng thái ngăn vào
   chuỗi nhãn. Khi kệ được nối dây ngăn (có
   `puzzleProvider`, §2.4): node mang thuộc tính semantics
   `expanded` (bool) khớp trạng thái ngăn — đây là tín hiệu
   trạng thái duy nhất (cổng Q3.6: dùng thuộc tính thay cho
   chữ khi SDK có; đã kiểm: Flutter SDK của dự án có
   `SemanticsProperties.expanded` —
   `packages/flutter/lib/src/semantics/semantics.dart:1868`).
   Khi kệ **không** nối dây ngăn (các pump độc lập cũ):
   không thuộc tính `expanded` — hành vi cũ giữ nguyên từng
   byte. UI5-T1-21 assert cả hai: chuỗi nhãn bằng đúng dạng
   UI-4, và `expanded` đổi true/false theo chạm.
2. **Node Bàn đọc, trạng thái ván dở:** đúng nhãn UI-4
   §2.1 "`Continue, {title}, {percent} percent`"; khi
   tranh là masterpiece thì cộng đoạn `, masterpiece`
   ngay sau `{title}` (đúng vị trí đoạn masterpiece
   trong nhãn tile): "`Continue, {title}, masterpiece, {percent} percent`".
   Fixture của UI4-T1-05 không phải masterpiece nên assert
   đã khóa của ca đó không đổi.
3. **Node Bàn đọc, trạng thái gợi ý:** một node, nhãn
   "`Suggested print, {title}`"; masterpiece thì
   "`Suggested print, {title}, masterpiece`".
4. **Node dòng lưu trữ (masthead):** nhãn
   "`Collection archive, {solved} of {total} prints restored`"
   (dạng chữ thường theo khuôn nhãn của app; số ít/số
   nhiều: `total == 1` → "`1 print restored`" ở phần
   cuối — ghim: khi `total == 1`, nhãn là
   "`Collection archive, {solved} of 1 print restored`").
5. **Node vạch mực:** node tĩnh (không phải nút), nhãn =
   đúng nguyên văn C9.
6. **Nhãn tile trong ngăn:** giữ nguyên toàn bộ dạng
   UI-4 §1.4 ("`Puzzle {n}, {title}[, masterpiece][, locked|, solved]`"
   + hậu tố "`, in progress, <percent> percent`" theo
   luật hiện hành) — ruột ngăn dùng lại widget tile, nhãn
   theo tile (§2.4).
7. **Hai lý do khóa phân biệt được (X2):** khóa cổng
   Level 2 chỉ tồn tại ở node folio (hậu tố `, locked`
   của nhãn folio + icon khóa trên folio — tín hiệu hiện
   hành); khóa mua chỉ tồn tại ở node tile (hậu tố
   `, locked` của nhãn tile + đĩa khóa/badge trên tile)
   và ở vạch mực C9. Không bề mặt nào dùng một tín hiệu
   cho cả hai lý do (§2.4 khoản vạch mực).

### 0.4 Mô hình mua thật của app (X1) — ghi từ code

- App bán **đúng một gói toàn cục**: product
  `level1_pack`, entitlement `level1`
  (`lib/services/store_config.dart:17–23` — mặc định
  `basePackProductId = 'level1_pack'`,
  `basePackEntitlementId = 'level1'`; đọc từ
  `config/game_config.json` khi có). Màn Store bán đúng
  một thẻ "Level 1 Pack" (`lib/features/store/store_screen.dart:186–195`:
  `Text('Level 1 Pack')`, nút `Buy for {priceString}`,
  trạng thái `Owned`).
- Predicate truy cập duy nhất: `accessiblePuzzleIds`
  (`lib/services/accessible_puzzles.dart:25–45`): trên
  các bản ghi level 1 của một theme, giữ thứ tự manifest
  — đã có entitlement thì **toàn bộ** level 1 (mọi
  theme); chưa có thì `freeCount` bản đầu tiên mỗi theme
  (`freePuzzlesPerTheme: 2` trong
  `config/game_config.json:10`, tầng gọi truyền vào —
  SA-ENT-7 cấm viết cứng trong lib). Hàm này **không**
  chạy cổng 75% và không phụ thuộc trạng thái đã giải
  (doc comment của chính hàm, accessible_puzzles.dart:16–19).
- Hệ quả cho chữ khóa (X1): mọi chữ về khóa mua phải nói
  đúng gói toàn cục — C9 nói "all remaining prints"
  (toàn bộ tranh còn khóa ở mọi theme), cấm chữ ngụ ý
  mua theo theme; cấm "Full Edition" (§0.2).

### 0.5 Các điểm phòng tự quyết khi viết contract (kê khai để Paul/Opus phán)

Nguồn (cổng/Carbon/quyết định Paul) không cho sẵn các điểm
sau; phòng quyết như ghi dưới đây, mỗi điểm nêu lý do.
Paul duyệt §0 = duyệt các điểm này; Opus soát contract
kiểm lại.

1. **Lớp `PuzzleSelectScreen` bị XÓA ở PR feat** (không
   giữ làm code chết không route nào tới): OP "thay
   hẳn" của Paul nghĩa là không đường nào vào màn cũ
   nữa; giữ một Scaffold không ai điều hướng tới chỉ để
   test khóa xanh là giữ bề mặt giả. Cái được **trích**
   theo Q3.4 là widget tile + lưới + provider (§2.4);
   16 file test khóa đụng lớp màn được sửa có kiểm soát
   theo bảng §1.5. Lớp `JigsawEmptyScreen`: sau khi bỏ
   nhánh push ở app.dart:491–494, PR feat grep tham chiếu
   trong `lib/` và `test/` — không còn tham chiếu nào
   ngoài ca jigsaw_play_test.dart:1174 (đã đổi kỳ vọng ở
   §1.5) thì **xóa** cùng PR feat; còn tham chiếu ở
   `lib/` thì giữ nguyên và không sửa. Kết quả grep ghi
   trong mô tả PR feat. Ngăn của theme rỗng không mang
   chữ hiển thị mới nào (ngoài §0.2). Đây là hệ quả phạm
   vi lớn nhất của bước — kê đầu danh sách để Paul thấy rõ.
2. **Ứng viên "Suggested Print" KHÔNG bị lọc bởi cổng
   Level 2.** Cổng Q1.4/Q1(d) viết ứng viên chưa mua là
   "2 bức free mỗi theme, và chỉ trong các theme đã qua
   cổng Level 2" và ca (d) nói "theme đầu tiên tiếp theo
   đã qua cổng". Nhưng với người chưa mua, cổng Level 2
   đóng ở **mọi** theme theo luật hiện hành
   (`computeThemeViewModel` gọi gate với (0, 0) khi chưa
   có entitlement — theme_progress.dart:139–144 — và
   `isUnlocked(0, 0, …)` trả false, gate.dart:24): đọc
   nguyên văn thì tập ứng viên của người chưa mua luôn
   rỗng, Bàn đọc không bao giờ hiện trạng thái gợi ý cho
   người mới — trái chính thiết kế Hướng 3 (trạng thái 2
   là cho người chưa chơi ván nào) và trái doc của
   predicate ("tập free không chạy cổng 75%"). Contract
   ghim: ứng viên = predicate truy cập cho là mở **và**
   chưa giải, theo thứ tự catalog (Q1.2/Q1.3 giữ nguyên);
   cổng Level 2 không tham gia lọc ứng viên. Ca (d) của
   cổng được **viết lại** (thay chữ "theme đầu tiên tiếp
   theo đã qua cổng") thành: "không có ván dở; mọi tranh
   mở của theme thứ nhất theo thứ tự catalog đã giải →
   ứng viên là tranh mở chưa giải đầu tiên của theme kế
   tiếp theo thứ tự catalog, bất kể trạng thái cổng
   Level 2 của theme đó" — fixture người chưa mua, cổng
   đóng ở mọi theme, assert Bàn đọc ở trạng thái gợi ý
   với đúng tranh đó. Ca test (d) viết theo nguyên văn
   này ở §4 (UI5-T1-04/06).
3. **Nấc tiến độ D4 của UI-4 được GIỮ trên folio** (cùng
   widget, cùng hai Key `theme-progress-track-<themeId>`/
   `theme-progress-fill-<themeId>`, cùng dạng số "N of
   M"): Carbon phác folio chỉ có tên + "2 / 25" ở dòng 1;
   nhưng D4 là bề mặt UI-4 đã ghim bằng contract + test
   khóa (UI4-T1-06) và mang cùng thông tin — bỏ nó là
   phá bề mặt đã duyệt mà không thêm thông tin. Folio
   (§2.3) đặt: dòng 1 tên theme; dòng 2 = nấc D4 như hiện
   hành; dòng 3 = dòng kiệt tác của Carbon.
4. **Nút Store giữ nguyên, không đổi thành "Full Edition"**
   (lý do ở §0.2/§0.4: sai mô hình mua + lệch từ vựng
   CTA hiện hành — rủi ro Q8.3 của cổng).
5. **Dòng header "`<solved>` of `<total>` solved" của màn
   chọn tranh cũ KHÔNG mang sang ruột ngăn:** cùng hai
   con số đã có trên folio (nấc D4 "N of M") của chính
   theme đang mở — mang sang là trùng tín hiệu (đúng
   tiền lệ UI-4 §0.2 OP-2 về việc không nhân đôi nấc).
   **Phán quyết E4(a) (Paul, 07:25 AEDT 15/12/2026,
   theo khuyến nghị Opus ở verdict `7712660668`):
   GIỮ dòng đếm ở đầu ngăn** — năm assert đã khóa
   (WID-PS-01/06, INT-UL-01/06, WID-JP-12) ghim dòng
   "`<solved>` of `<total>` solved" của theme đang mở
   ở đầu ngăn và PR feat đã cài giữ dòng này; điểm
   tự quyết trên được thay bằng phán quyết này.
6. **Diễn giải Q4.4:** cổng viết "theme chưa qua cổng
   Level 2: hiển thị theo lý do khóa Level 2, không
   dùng vạch mua". Theo mô hình hiện hành, cổng Level 2
   **không bao giờ khóa tile level 1** (nó là cổng sang
   Level 2 chưa có nội dung; tile L1 chỉ khóa bởi
   predicate mua). Contract ghim: vạch mực xuất hiện
   theo predicate mua bất kể trạng thái cổng (§2.4);
   trạng thái cổng chỉ hiển thị ở folio (§0.3.7) và
   không bề mặt nào trong ngăn gán lý do cổng cho một
   tile. Đây là cách duy nhất giữ X2 (hai lý do phân
   biệt được) mà không đổi ngữ nghĩa khóa hiện hành.
7. **Đường import hàm two-column dùng chung:** erratum
   UI-3.1 ghim `completionUsesTwoColumns` khai báo trong
   `lib/features/completion/completion_screen.dart`
   (UI-3.1 §2.1 erratum khoản (2)). Kệ gọi đúng hàm đó
   bằng import từ file đó (hàm thuần cấp top-level; đây
   là import feature→feature đầu tiên trong `lib/` —
   tiền lệ hiện tại chỉ có app.dart import feature).
   Cấm sao chép biểu thức điều kiện vào kệ (Q6.1).
   Điều kiện tiên quyết: hàm phải đã có trên main khi
   PR feat UI-5 bắt đầu (feat của erratum UI-3.1 merge
   trước); chưa có thì DỪNG và báo — không tự cài bản
   sao.
8. **Nguồn `imageAspect` cho công thức decode (Q7):**
   manifest không mang kích thước ảnh (chỉ
   `short_side_px`); các bề mặt kệ lấy tỉ lệ từ
   `ImageInfo` của lượt decode đầu (trần 600) qua
   ImageStream (tiền lệ `_trackImage` của màn hoàn
   thành, UI-3.1 §1.6). Ghim thêm: (i) khung hiển thị
   ảnh có kích thước layout **không phụ thuộc** tỉ lệ
   ảnh (ảnh lấp khung kiểu cover) — tỉ lệ về không làm
   layout nhảy; (ii) decode lại **tối đa một lần** mỗi
   ảnh mỗi kích thước khung, chỉ khi kích thước theo
   công thức §2.6 khác trần 600; (iii) UI5-T1-28 và mọi
   ca golden có ảnh phải chờ xong cả lượt decode lại
   (precacheImage trong `tester.runAsync` rồi pump) trước
   khi assert/chụp. Công thức và trần ở §2.6; UI5-T1-28
   ghim công thức bằng fixture có tỉ lệ biết trước và
   assert số lượt decode ≤ 2.
9. **Trường dữ kiện mới trên `ThemeViewModel` và
   `ContinueCardViewModel` đều là trường tùy chọn có
   mặc định** (§2.3/§2.2) để mọi fake/fixture trong test
   đã khóa biên dịch và chạy không sửa (đúng luật §1.1
   của UI-4 về interface provider; ở đây áp cho view
   model).

## §1 — Hiện trạng đo được (main `12944b8a`)

### 1.1 Màn đầu hiện tại (sau UI-4)

- Home của app là `ThemeSelectScreen`
  (`lib/app.dart:278–331`: `home:` là Builder dựng màn
  với `AssetThemeProgressProvider` + provider Continue
  của UI-4). Tên "Shelf/Kệ" chỉ màn này (UI-4 §1.1).
- Cấu trúc (`lib/features/theme_select/theme_select_screen.dart`):
  AppBar (chỉ khi có ít nhất một callback Store/Privacy/
  Settings — :117–152) với 3 nút; thân là
  `ListView.separated` (padding 16, khoảng cách 12 —
  `_shelfList`, :216–237): thẻ Continue (khi có đích)
  rồi 5 thẻ theme. Mỗi thẻ theme: skin folio UI-4 (viền
  `edge`, bo 12), tên theme (`titleLarge`), nấc D4
  (§0.5.3), icon khóa cổng Level 2 ở góc trên-phải khi
  `nextLevelLocked`, một node semantics duy nhất mang
  nhãn §0.3.1 dạng cũ (`_ThemeCard._label`, :254–258).
  **Không masthead, không ảnh bìa theme, không ngăn.**
- Màn nhận dữ kiện qua `ThemeProgressProvider`
  (`loadThemes()` — theme_progress.dart:59–61) và, tùy
  chọn, `ContinueProgressProvider`
  (`loadContinueCard()` — :233–235). **Không interface
  nào được thêm method** (luật UI-4 §1.1: ~10 fake
  `implements` trong test khóa). Dữ kiện mới đi qua
  trường tùy chọn của view model hoặc provider tùy
  chọn mới — cùng tiền lệ callback/provider tùy chọn
  của chính màn này.
- Làm tươi: shell bump `ValueKey(_themeListVersion)`
  qua `_reloadThemes()` (app.dart:200–227) — State của
  màn bị dựng lại từ đầu mỗi lần reload. Mọi trạng
  thái trong-State (ngăn đang mở) **không** tự sống
  qua reload; §2.7 ghim cơ chế đồng bộ trạng thái mở
  qua shell.

### 1.2 Dữ kiện đã có (không xây tầng dữ kiện mới)

- `ThemeViewModel` (theme_progress.dart:31–57):
  `themeId`, `displayName`, `puzzleCount` (đếm từ
  manifest), `solvedCount` (either mode — hợp
  jigsaw ∪ word), `nextLevelLocked` (gate 75% trên
  tập level-1 sở hữu; chưa mua thì gate gọi với
  (0, 0) → luôn khóa — :139–144).
  `computeThemeViewModel` là hàm thuần có test gọi
  trực tiếp (theme_progress.dart:99–155).
- `computeContinueCard` (theme_progress.dart:245–285):
  đích Continue = bản lưu hợp lệ mới nhất mà puzzle
  thuộc tập truy cập được **và** còn trong manifest;
  hòa thì (imageId, gridSize) tăng dần; null khi
  không có đích. `ContinueCardViewModel` (:195–231)
  mang `imageId`, `title`, `themeId`, `themeName`,
  `gridSize`, `percent` (= `inProgressPercent(save.placed)`),
  `thumbPath`. Provider production
  `AssetContinueProgressProvider` (:307–344) nạp
  manifest + mọi bản lưu + tập truy cập (hợp trên 5
  theme của `accessiblePuzzleIds`) — Bàn đọc dùng
  lại đúng tầng này (§2.2).
- `computePuzzleCards` (puzzle_progress.dart:76–145):
  thẻ tile của một theme — bản ghi level 1 theo thứ
  tự manifest, `position` 1-based, `solved` (either
  mode), `locked` (= **không** thuộc
  `accessiblePuzzleIds` của theme đó),
  `inProgressPercent` (bản lưu mới nhất của chính
  puzzle), `solvedAt` (lần solved đầu tiên, hai
  mode). Provider production
  `AssetPuzzleProgressProvider` (:152–200) nạp bản
  lưu + `solvedAts()` bên trong `loadPuzzles` —
  interface `PuzzleProgressProvider` (:49–51) không
  đổi. Ruột ngăn dùng lại đúng provider + hàm tính
  này (§2.4).
- `PuzzleAsset` (asset_loader.dart:24–67): `id`,
  `theme`, `level`, `title`, `textEn`, `textEnWord`,
  `textEnAlt`, `masterpiece`, `playPath`, `thumbPath`,
  `creator` (tên, chuỗi), `institution`. **Chưa có**
  trường năm sáng tác (loader có đọc kiểm
  `creation_year` nhưng không lưu — asset_loader.dart,
  `_creationYearField`) và **chưa có** trường focal
  (§2.8 ghim cả hai).

### 1.3 Mô hình mua + predicate (X1/X4)

Đã ghi ở §0.4. Một nguồn sự thật cho trạng thái tile
(X4): `locked` của tile = phủ định của
`accessiblePuzzleIds` qua `computePuzzleCards`;
`solved`/`inProgressPercent`/`solvedAt` cũng từ đó;
trạng thái Bàn đọc từ `computeContinueCard` +
`computeSuggestedPrint` (§2.2) — cả hai đều nhận tập
truy cập được do cùng hàm `accessiblePuzzleIds` sinh
ra với cùng đầu vào entitlement/config như mọi bề
mặt khác. **Cấm** viết lại logic khóa/truy cập ở kệ.

### 1.4 Nhãn semantics đã khóa bị chạm

`harness/tests.lock` hiện có **112 mục** (tại main
`12944b8a`). Các nhãn liên quan:

| Điều khoản gốc | Thay bằng ở bước này | Giữ nguyên |
|---|---|---|
| Nhãn thẻ theme SA-S5-6/SA-UI-7 "`{Name} theme[, n solved][, locked]`" (UI-4 §1.4) | Chuỗi nhãn không đổi ở mọi cấu hình; **chỉ khi** kệ nối dây ngăn, node mang thêm thuộc tính semantics `expanded` (§0.3.1) | Một node semantics duy nhất trên folio; chuỗi nhãn giữ nguyên từng byte; mọi assert khóa ghim nhãn này không đổi |
| Nhãn thẻ Continue UI-4 §2.1 "`Continue, {title}, {percent} percent`" | Giữ nguyên cho tranh thường; cộng đoạn `, masterpiece` sau title cho tranh kiệt tác (§0.3.2) | UI4-T1-05 (fixture không phải masterpiece) không sửa |
| Nhãn tile UI-4 §1.4 (mọi dạng) | Không đổi — ruột ngăn dùng lại widget tile | Toàn bộ |
| Golden `theme_select*.png` (4 file) + `puzzle_select_*.png` (6 file) | Byte đổi / tạo lại theo §5; **tên 10 file giữ nguyên** — 6 file `puzzle_select_*` chụp kệ có ngăn mở chứa cùng lưới tile của theme fixture cũ | Tên file, mã ca và mục tests.lock giữ nguyên (không gỡ/thêm khóa); thân ca sửa có kiểm soát theo bảng §1.5 để trỏ bề mặt mới; ngưỡng so khớp không đổi |

### 1.5 Blast radius: test khóa + flow đụng thay hẳn điều hướng

Grep `PuzzleSelectScreen` trên `test/` tại main
`12944b8a` trúng **16 file**. Phân loại theo cách dùng
(kiểm tại lượt viết contract; PR test rà lại từng ca
và liệt kê ca cụ thể trong mô tả PR — ca ngoài bảng
này mà đỏ là DỪNG và báo issue #2):

**Nhóm A — assert điều hướng qua widget gốc của
app.dart** (chạm theme → kỳ vọng
`find.byType(PuzzleSelectScreen)`): sau bước này các
assert đó đổi thành assert bề mặt ngăn (tile của
theme hiện trong kệ, `PuzzleSelectScreen` vắng mặt —
`findsNothing`):

| File | Dòng (tại `12944b8a`) |
|---|---|
| `test/features/app_shell/analytics_flow_test.dart` | :237 |
| `test/features/app_shell/completion_flow_test.dart` | :226 |
| `test/features/app_shell/masterpiece_flow_test.dart` | :122 |
| `test/features/app_shell/nav_guard_test.dart` | :183, :215, :236, :266 (dòng :266 đã là `findsNothing` — rà lại ngữ nghĩa) |
| `test/features/app_shell/unlock_flow_test.dart` | :163, :442 |
| `test/features/app_shell/word_completion_flow_test.dart` | :157 |
| `test/features/jigsaw_play/jigsaw_play_test.dart` | :1144; cộng ca :1174 kỳ vọng `JigsawEmptyScreen` khi chạm theme rỗng — đổi thành: ngăn mở, không tile, không màn rỗng (§2.7 khoản theme rỗng) |
| `test/features/word_play/word_play_artwork_test.dart` | :577 |

**Nhóm B — pump độc lập `PuzzleSelectScreen`** (dựng
màn làm home/child để kiểm tile, golden, bất biến):
bề mặt thay bằng kệ-có-ngăn-mở chứa cùng lưới tile
(hoặc widget tile trích xuất khi ca chỉ kiểm tile):

| File | Dòng | Ghi chú |
|---|---|---|
| `test/features/puzzle_select/puzzle_select_test.dart` | :121, :216, :264, :274 | Gồm 2 ca golden `puzzle_select_unowned.png`/`puzzle_select_owned.png` (§5) |
| `test/features/puzzle_select/masterpiece_card_test.dart` | :104, :163, :168 | Ca golden `puzzle_select_masterpiece.png` |
| `test/features/puzzle_select/masterpiece_gold_test.dart` | :108 | Kiểm tile vàng qua màn |
| `test/theme/ui2_dark_goldens_test.dart` | :208, :225, :242 | 3 ca golden Tối `puzzle_select_{owned,unowned,masterpiece}_dark.png` |
| `test/features/completion/completion_masterpiece_test.dart` | :306 | Dựng màn làm child trong harness hoàn thành |
| `test/features/theme_select/shelf_continue_test.dart` | :317 | Dựng màn làm đích so sánh trong một ca Continue |
| `test/theme/theme_invariance_test.dart` | :261 | Ma trận bất biến hai theme |
| `test/theme/ui1_overflow_test.dart` | :276 | Ma trận tràn chữ |

**Nhóm C — flow Maestro khóa (`.maestro/`, KHÔNG sửa
một byte):**

- `persistence_restart.yaml`: chạm nhãn
  "`Animals theme, locked`" → chạm tile
  "`Puzzle 1, Weaning the Calves`" → chạm "Jigsaw" →
  chơi → hoàn thành → restart → assert
  "`Animals theme, 1 solved, locked`". Nhãn folio giữ
  nguyên từng byte (§0.3.1) nên hai nhãn assert đầu/cuối
  khớp toàn chuỗi; chạm thẻ theme mở ngăn tại chỗ và kệ
  **cuộn để tile đầu tiên của ngăn nằm trọn trong khung
  nhìn** (ghim ở §2.4.1; UI5-T1-15 (i) kiểm tile đầu
  tiên có rect nằm trọn trong viewport sau chạm mở, ở
  kích thước giả lập §6.1) nên bước chạm tile tiếp theo không phụ thuộc
  cách Maestro xử lý node ngoài khung nhìn. Flow chạy
  lại ở §6.1 trên giả lập; **flow đỏ ở §6.1 là DỪNG
  và báo Paul — không tự sửa flow** (khác các bước
  trước: bước này không được ủy quyền sửa flow).
- `store_fake_purchase.yaml`: chỉ đụng Store — không
  bị ảnh hưởng; vẫn chạy ở §6.1 để chứng minh.

**Nhóm D — file khóa KHÔNG được đỏ:** mọi file trong
tests.lock ngoài nhóm A/B và ngoài các mục §4.3/§5
kê khai. Đặc biệt: `shelf_continue_test.dart` ngoài
ca :317, `theme_view_model_test.dart`,
`puzzle_view_model_test.dart` (view model cộng trường
tùy chọn — §0.5.9), hai file token test, toàn bộ ca
UI31/RAMP/WORDS/LAND/SAVE đã khóa.

### 1.6 Điều hướng hiện tại — mọi lối vào màn chọn tranh

| # | Lối vào | Code hiện tại | Sau UI-5 (§2.7) |
|---|---|---|---|
| E1 | Chạm thẻ theme ở kệ | `onThemeSelected` (app.dart:293–296: log `theme_selected` + `_openTheme`) → `_openTheme` (app.dart:466–535) push `PuzzleSelectScreen` (:512–523); theme không có level 1 → push `JigsawEmptyScreen` (:491–494) | Không push nữa: ngăn mở tại chỗ trong kệ. `theme_selected` bắn **đúng một lần mỗi chạm làm ngăn của theme đó chuyển đóng→mở** (kể cả chạm mở theme B khi ngăn A đang mở — chỉ bắn cho B); **không** bắn khi chạm đóng ngăn, **không** bắn khi ngăn được mở sẵn bởi đường quay về E3/E5/E6/E7 (§2.7); payload giữ nguyên bảng S4-01. Gác bằng UI5-T1-22 (i)+(ii) |
| E2 | Chạm tile ở màn chọn tranh | `_openPuzzle` (app.dart:549–633): guard SA-PS-2 (hỏi entitlement tại lúc chạm qua `accessiblePuzzleIds` :576–580) → mở được thì push `ModeSelectScreen` (:597–628), khóa thì `_openStore` (:592) | Cùng guard, cùng hai đích — chỉ đổi nơi phát: tile nằm trong ngăn của kệ; session guard của route chọn tranh (`_PuzzleSelectSession`) bỏ theo route (§2.7) |
| E3 | Màn hoàn thành → "Back to themes" | `popUntil((route) => route.isFirst)` (completion_screen.dart:503–506) — đã về route gốc | Vẫn về route gốc = kệ; khi chồng route phía trên kệ pop hết, kệ nạp lại dữ kiện + ngăn của theme vừa chơi mở sẵn (§2.7) |
| E4 | Màn hoàn thành → "Play again" | `pushReplacement` sang bàn chơi mới cùng puzzle (app.dart:885–899 jigsaw, :984–998 word) | Không đổi hành vi chơi lại; các lần back sau đó về kệ theo E3/E5 |
| E5 | Back từ bàn chơi / mode select | pop từng route về màn chọn tranh, rồi về kệ; `_openTheme` await route chọn tranh rồi `_reloadThemes()` (app.dart:526–534) | Pop về thẳng kệ (không còn route chọn tranh ở giữa); reload + ngăn mở sẵn theo §2.7 |
| E6 | Thẻ Continue ở kệ | `_openContinue` (app.dart:340–433): đọc lại bản lưu lúc chạm, push thẳng bàn chơi khôi phục; pop xong `_reloadThemes()` (:430) | Giữ nguyên đường đi; đích hiển thị đổi thành Bàn đọc (§2.2); reload sau pop cộng mở sẵn ngăn của theme của ván (§2.7) |
| E7 | Store mở từ AppBar kệ / từ tile khóa | `_openStore` (app.dart:447–460); về từ Store: `_reloadThemes()` (đường AppBar, :305) hoặc bump refresh của màn chọn tranh (đường tile, :593) | Đường tile: reload kệ + giữ ngăn của theme đó mở (§2.7); đường AppBar không đổi ngoài việc trạng thái ngăn được giữ qua reload (§2.7) |

Các handler hoàn thành `_onJigsawCompleted` /
`_onWordCompleted` (app.dart:858/:959 —
`markSolved`, `deleteInProgress`, analytics,
`pushReplacement` sang CompletionScreen) **không đổi
một hành vi** ở bước này; `best_time` do `markSolved`
ghi như hiện hành và không bề mặt nào của UI-5 đọc
nó. Luồng solved/Play again chỉ đổi **đích quay về**
(E3/E4/E5), không đổi ghi dữ kiện.

### 1.7 Tiền lệ hàm two-column + ngưỡng chữ

- `wordPlayUsesTwoColumns(Size)` —
  `lib/features/word_play/word_play_layout.dart:26`:
  tiền lệ hàm thuần quyết định hai cột trong một file
  layout riêng của feature.
- `completionUsesTwoColumns(Size)` — ghim bởi erratum
  UI-3.1 §2.1 khoản (2), khai báo trong
  `lib/features/completion/completion_screen.dart`,
  điều kiện `width > height && height < 480` đo trên
  **kích thước màn hình** (MediaQuery size). Tại main
  `12944b8a` hàm **chưa có trong code** (erratum mới ở
  mức contract; feat của erratum cài nó). §0.5.7 ghim
  điều kiện tiên quyết + đường import.
- Ngưỡng chữ: grep `textScalerOf|scale(14|fontScale`
  trong `lib/` tại main `12944b8a` — **không có tiền
  lệ** đo tỉ lệ phóng chữ (chỉ có `TextScaler.noScaling`
  ở các dấu mộc/pill). Vậy ngưỡng của cổng Q5 áp
  thẳng: **1.4**, đo bằng
  `MediaQuery.textScalerOf(context).scale(14) / 14`
  (§2.5).
- Thuộc tính semantics `expanded`: có trong SDK
  (§0.3.1) — không cần phương án hint-text dự phòng
  của cổng Q3.6.

### 1.8 Manifest + validator (cho trường `focal`)

- Manifest `content/manifest.json`: 125 bản ghi
  (5 theme × 25 level 1). Schema
  `content_pipeline/manifest.schema.json` có
  `additionalProperties: false` ở cấp bản ghi — thêm
  trường mới **bắt buộc** cộng vào schema, nếu không
  mọi bản ghi mang trường đó bị validator bác.
  Trường tùy chọn có tiền lệ: `masterpiece`
  (schema + loader asset_loader.dart:167–177: có mặt
  thì phải đúng kiểu, sai kiểu ném `FormatException`).
- 15 tranh mặt tiền (3 bản ghi level 1 đầu mỗi theme
  theo thứ tự manifest — đối tượng của dữ kiện focal
  §2.8): Animals `a1p1` (Weaning the Calves), `a1p2`
  (The Horse Fair), `a1p3` (Ducks Resting in Sunshine);
  Landscapes `landscapes_1_01` (The Oxbow),
  `landscapes_1_02` (Jalais Hill, Pontoise),
  `landscapes_1_03` (Delaware Water Gap); Space
  `space_1_01`, `space_1_02`, `space_1_03`; Maps
  `maps_1_01`, `maps_1_02`, `maps_1_03`; Landmarks
  `landmarks_1_01` (The Colosseum), `landmarks_1_02`
  (The Square of Saint Mark's, Venice),
  `landmarks_1_03` (The Pantheon).

## §2 — Đặc tả

Chỉ viết những gì §0 đã chốt hoặc nguồn đã có. Tên
hàm/widget/Key ghim ở contract này là một phần của
đặc tả — PR test/feat không tự đổi tên (lệ §4.1 của
UI-3.1).

### 2.1 Cấu trúc kệ mới (tổng thể)

Màn đầu vẫn là `ThemeSelectScreen`. Thân màn đổi từ
`ListView.separated` sang một `CustomScrollView` dựng
lười bằng sliver (Q7.4 — ràng buộc 10), thứ tự bề mặt:

1. **AppBar** — giữ nguyên hiện hành (3 nút Store/
   Privacy/Settings theo callback; không title).
2. **Masthead** (sliver đầu, cuộn trôi theo trang,
   không ghim): dòng wordmark `PaperFox` (Fraunces —
   qua slot chữ display của theme hiện hành, không
   font mới) + dòng lưu trữ C1 bên dưới, kèm một
   đường kẻ mảnh (token `edge`) làm thước tiến độ
   tổng: phần đã hoàn thành đậm `ink`, phần còn lại
   mờ — trang trí `ExcludeSemantics`, nghĩa do node
   semantics của dòng lưu trữ (§0.3.4) gánh. Số của
   C1: `{solved}` = Σ `solvedCount`, `{total}` =
   Σ `puzzleCount` trên danh sách theme đã nạp —
   **không** hardcode 125/25 ở bất cứ đâu (X3; test
   UI5-T1-27 gác bằng catalog fixture khác kích
   thước).
3. **Bàn đọc** (§2.2) — khi có đích; vắng mặt hoàn
   toàn khi tập ứng viên rỗng (Q1.5).
4. **Danh sách folio** (§2.3 + §2.4): 5 folio theo
   thứ tự catalog; folio đang mở mang ruột ngăn
   ngay dưới khối nhãn của nó, trong cùng cây cuộn.

Ở bản ngang đủ điều kiện (§2.5), cấu trúc đổi thành
hai cột: cột trái cố định chứa Bàn đọc, cột phải là
`CustomScrollView` riêng chứa masthead rút gọn +
danh sách folio. Ngoài điều kiện đó (gồm tablet
ngang), dùng bố cục dọc với bề rộng nội dung tối đa
**640 dp, căn giữa** (Q6.2).

Không token màu mới; mọi bề mặt dùng token hiện có
(`surface`/`card`/`edge`/`disc`/`ink`/
`masterpieceGold`/`progressFill`/`progressTrack`).
Không `BackdropFilter|ImageFilter|MaskFilter.blur|ShaderMask|FragmentShader`
trong `lib/features/theme_select/` (luật C4 của
UI-3/UI-4 giữ nguyên, §7 cổng kiểm).

### 2.2 Bàn đọc (The Desk) — luật Q1 của cổng

Bàn đọc thay thẻ Continue của UI-4 ở đầu kệ (cùng vị
trí, cùng vai trò nhịp 1). Hai trạng thái:

**(a) Có ván dở** — đích do `computeContinueCard`
quyết định, **gọi lại nguyên hàm** (UI-4 §2.1; cấm
viết lại luật chọn): bản lưu hợp lệ mới nhất thuộc
tập truy cập được và còn trong manifest. Hiển thị:
ảnh thumb của puzzle (crop 16:10, §2.6 + focal
§2.8) trong khung passepartout (lót `disc`), dòng
đĩa C4, nút C3. `%` là `percent` của view model
(= `inProgressPercent` của bản lưu — tính được từ
trạng thái đã lưu, không thêm trường lưu trữ; đúng
điều kiện Q1.1). Nếu puzzle là masterpiece: viền
`masterpieceGold` + pill `Masterpiece` (hình thức
pill tile hiện hành) — vàng chỉ xuất hiện ở đây khi
ván dở là kiệt tác (luật khan hiếm của Carbon).
**Chạm** (toàn thẻ hoặc nút): đúng đường
`onContinueSelected` hiện hành — một chạm vào thẳng
bàn chơi khôi phục, không qua mode select, không
popup (UI-4 §2.1/I4 giữ nguyên).

**(b) Không ván dở — "Suggested Print"** — đích do
hàm thuần mới (ghim tên/chữ ký):

```dart
PuzzleAsset? computeSuggestedPrint({
  required List<PuzzleAsset> assets,
  required Set<String> accessibleIds,
  required Set<String> solvedIds,
});
```

trong `lib/features/theme_select/theme_progress.dart`,
cùng khuôn `computeContinueCard` (test gọi trực
tiếp, không qua widget). Luật chọn (Q1.2–Q1.4 đã
diễn giải ở §0.5.2):

- Ứng viên: bản ghi level 1 mà `accessibleIds` chứa
  id của nó **và** id không thuộc `solvedIds`
  ("chưa chơi" = chưa có bản ghi đã giải — Q1.3;
  solved là either-mode như mọi bề mặt).
- Thứ tự: thứ tự catalog — theme theo `themeCatalog`,
  trong theme theo thứ tự manifest. **Không** dùng
  "theme tiến độ thấp nhất" (Q1.2).
- Trả bản ghi đầu tiên theo thứ tự đó; không có ứng
  viên → null → **không có Bàn đọc** (Q1.5: không
  thay bằng tranh khóa, không thay bằng tranh vừa
  giải).
- Dữ kiện hiển thị: ảnh thumb (16:10 + focal), nhãn
  đĩa phụ C5, tên tranh, dòng đĩa, nút C6. Luật
  dòng đĩa (áp cho cả trạng thái (a) và (b)):
  - cả hai khác rỗng thì `{creator}, {creationYear}`;
  - chỉ `creator` có thì `{creator}`;
  - chỉ năm có thì `{creationYear}`;
  - cả hai rỗng thì không dựng dòng đĩa.

  Test khóa đủ 4 ca bằng nguyên văn. Masterpiece: ứng viên là
  masterpiece thì mang viền vàng + pill như (a).
- **Chạm**: đúng luồng chạm tile của chính puzzle
  đó (E2 — guard SA-PS-2 của shell: hỏi entitlement
  tại lúc chạm; mở được → mode select; khóa →
  store). Không mở đường tắt mới (Q1.6). Về wiring:
  shell nối `onSuggestedSelected` vào cùng handler
  guard với `onPuzzleSelected` (§2.7).

**Dữ kiện cho dòng đĩa:** `PuzzleAsset` cộng hai
trường (ghim ở §2.8 cùng đợt focal): `creator` đã
có; cộng `creationYearText` (String — từ
`creation_year` của manifest: số nguyên thì dạng
chuỗi của nó, chuỗi thì nguyên văn). Để hai view
model mang được dòng đĩa mà không phá fixture khóa
(§0.5.9): `ContinueCardViewModel` cộng hai trường
tùy chọn `creatorName = ''` và `creationYearText = ''`
(`computeContinueCard` điền từ asset của đích);
hàm `computeSuggestedPrint` trả thẳng `PuzzleAsset`
nên trạng thái (b) đọc trực tiếp từ asset.

**Provider:** production cộng một provider tùy chọn
mới đúng tiền lệ UI-4 §2.1: interface
`SuggestedProgressProvider` (một method
`Future<PuzzleAsset?> loadSuggestedPrint()`) +
`AssetSuggestedProgressProvider` (nạp manifest +
entitlement + tập truy cập hợp trên 5 theme + tập
solved hợp hai mode, rồi gọi `computeSuggestedPrint`;
hỏi entitlement mỗi lần nạp — luật SA-ENT-5).
`ThemeSelectScreen` cộng hai tham số tùy chọn:
`SuggestedProgressProvider? suggestedProvider` và
`ValueChanged<PuzzleAsset>? onSuggestedSelected`.
Cả hai null → không có trạng thái (b) (trạng thái
(a) vẫn chạy qua provider Continue hiện hành).
Thứ tự ưu tiên tại màn: có đích Continue thì hiện
(a); chỉ khi `loadContinueCard()` trả null mới hỏi
trạng thái (b).

**Khi Bàn đọc ẩn** (tập ứng viên rỗng): ở bản ngang,
bố cục rơi về một cột folio toàn bề ngang — không
giữ cột trái rỗng (Q1.5).

### 2.3 Folio ở trạng thái đóng — triptych + nhãn

Trạng thái đóng của folio là bề mặt thay thẻ theme
của UI-4. Cấu trúc (trên xuống):

1. **Hai gờ giấy** ở đỉnh thẻ (lệch 3 dp — chi tiết
   hình thức do golden khóa, contract không ghim số
   ngoài lệch 3 dp của Carbon): vẽ bằng Container/
   border token, không shadow nặng, không filter.
2. **Dải triptych** (cao 132 dp, rộng toàn thẻ): 3 ô
   cạnh nhau, cách nhau đường kẻ giấy 4 dp; ô 1 và
   ô 2 rộng 35% mỗi ô, ô 3 rộng 30% (tỉ lệ của
   Carbon — golden khóa hình thức cuối cùng):
   - Ô 1/ô 2: ảnh thật (thumb) của 2 bản ghi level 1
     đầu tiên của theme theo thứ tự manifest,
     `BoxFit.cover` với căn focal (§2.8), decode
     theo §2.6.
   - Ô 3: bản ghi level 1 thứ ba. Khóa khi và chỉ
     khi `ThemeCoverPrint.locked` == true, với
     `locked` = id không thuộc `accessiblePuzzleIds`
     của theme. Đây là đúng tập và đúng hàm mà
     `computePuzzleCards` dùng (X4). Một ca test
     khẳng định `coverPrints[i].locked ==
     computePuzzleCards(...)[i].locked` trên cùng
     fixture (chưa mua và đã mua). Khi khóa: phủ
     token `surface` của theme hiện hành ở alpha
     `shelfLockVeilAlpha` (hằng 0.75 trong
     `shelf_layout.dart`), cộng đĩa tròn khóa ở giữa ô (đĩa `ink`, icon khóa
     `surface` — đảo vai, erratum §4.3-E2). Khi predicate trả mở: ảnh
     thật như ô 1/2, không phủ, không đĩa.
   - Theme có ít hơn 3 bản ghi level 1: ô thiếu
     không dựng (dải chia theo số ô thực có — luật
     fixture ở UI5-T1-27).
   - Độ tương phản của đĩa khóa được kiểm ở cả
     Light và Dark (Q2.4). UI5-T1-14 tính từ token:
     (i) `surface` trên `ink`; (ii) `ink` trên màu hợp
     của `surface`@`shelfLockVeilAlpha` phủ lên #000000 và phủ lên
     #FFFFFF (hai nền cực trị, lấy giá trị nhỏ hơn).
     Cả hai phải ≥ ngưỡng tương phản phi-chữ 3.0
     của thresholds/ux_rubric. (Erratum §4.3-E2:
     `disc` ≡ `surface` ở cả hai bộ token nên vế (ii)
     cũ bất khả với mọi alpha; token `disc`, ngưỡng
     3.0 và `shelfLockVeilAlpha` = 0.75 không đổi.)
3. **Khối nhãn** (dưới dải ảnh, padding như thẻ
   hiện hành):
   - Dòng 1: tên theme (Fraunces/`titleLarge` như
     hiện hành).
   - Dòng 2: nấc D4 **nguyên widget hiện hành**
     (§0.5.3 — track/fill + số "`{solved}` of
     `{total}`" ngoài fill, hai Key giữ nguyên).
   - Dòng 3 (dòng kiệt tác): theme có bản ghi
     masterpiece (đúng 1 theo luật manifest): chưa
     giải → chấm tròn nhỏ viền `masterpieceGold` +
     chữ C7; đã giải → pill C8 + tên kiệt tác.
     Theme không có bản ghi masterpiece: không có
     dòng 3.
   - Icon khóa cổng Level 2: giữ đúng vị trí hiện
     hành (góc trên-phải của thẻ, `Icons.lock`,
     `ink`) khi `nextLevelLocked` — tín hiệu cổng
     duy nhất ở cấp folio (X2, §0.3.7).
4. **Node semantics duy nhất** cho cả folio đóng
   (nhãn §0.3.1) — triptych và khối nhãn nằm trong
   `ExcludeSemantics` như khuôn `_ThemeCard` hiện
   hành; vùng chạm là toàn bộ folio (đầu ngăn —
   §2.4), ≥ 48 dp (thực tế cao hơn nhiều).

**Dữ kiện triptych + dòng kiệt tác** đi qua
`ThemeViewModel` (cấm thêm method vào provider —
§1.1): cộng các trường tùy chọn có mặc định
(§0.5.9):

```dart
final List<ThemeCoverPrint> coverPrints; // mặc định const []
final String? masterpieceTitle;          // mặc định null
final bool masterpieceSolved;            // mặc định false
```

`ThemeCoverPrint` là lớp dữ kiện nhỏ mới trong
`theme_progress.dart`, mang: `imageId`, `thumbPath`,
`locked` (bool), `focalX`, `focalY` (double, mặc
định 0). `computeThemeViewModel` điền: `coverPrints`
= tối đa 3 bản ghi level 1 đầu của theme (thứ tự
manifest) với `locked` lấy từ cùng
`accessiblePuzzleIds` của theme; `masterpieceTitle`/
`masterpieceSolved` từ bản ghi mang cờ masterpiece
của theme (nếu có) + tập solved. Muốn vậy
`computeThemeViewModel` cần `freeCount`: cộng tham
số tùy chọn `int freeCount = 2` (mặc định gương
`config/game_config.json` theo tiền lệ
`StoreConfig` — production luôn truyền giá trị
config qua `AssetThemeProgressProvider`, cộng
trường `freeCount` do shell cấp từ
`_gameConfig.freePuzzlesPerTheme` như provider
puzzle/Continue hiện hành). Khi `coverPrints` rỗng
(fixture khóa cũ): folio không dựng dải triptych —
chỉ khối nhãn như thẻ hiện hành (đây là lý do
WID-TS-10 giữ được số icon khóa của nó, §4.3).

### 2.4 Ngăn mở — accordion (Q3) + vạch mực (Q4) + rớt cột (Q5)

1. **Trạng thái:** tối đa **một** ngăn mở tại một
   thời điểm. Mở app tươi: mọi ngăn đóng, trạng
   thái mở **không** persist (Q3.1). Chạm đầu folio
   đang đóng → mở ngăn đó (đóng ngăn đang mở khác
   nếu có) rồi, trong `addPostFrameCallback` của
   frame đã dựng lại sau khi đổi trạng thái, cuộn
   để đầu ngăn vừa mở nằm ở đỉnh vùng cuộn
   (`Scrollable.ensureVisible(<context của GlobalKey
   đầu folio>, alignment: 0)`; ở bản ngang việc cuộn
   chỉ diễn ra trong cột phải — Q3.2). Test: mở
   folio 1, rồi mở folio 3, rồi `pumpAndSettle`. Kỳ
   vọng: mép trên đầu folio 3 trùng mép trên
   viewport (±1 dp). Chạm đầu folio đang
   mở → đóng ngăn. Nút Back hệ thống khi có ngăn
   mở thì **đóng ngăn trước, không thoát màn**
   (Q3.3 — cài bằng `PopScope`: `canPop` = không
   có ngăn mở; khi bị chặn thì đóng ngăn). Khi mở
   app tươi, không tự mở ngăn của theme có ván dở
   (Bàn đọc đã lo — Q3.1). Ngoại lệ duy nhất là
   các đường quay về ở §2.7.3 (E3–E7): ở đó ngăn
   mở theo `openThemeId` do shell truyền.
2. **Ruột ngăn = trích, không sao chép** (Q3.4):
   lưới tile dùng lại widget tile của màn chọn
   tranh hiện hành và cùng `PuzzleProgressProvider`/
   `computePuzzleCards`. Thi hành: ở PR feat, tile
   `_PuzzleCard` trong
   `lib/features/puzzle_select/puzzle_select_screen.dart`
   được trích thành widget công khai (ghim tên:
   `PuzzleTile`, cùng file hoặc file
   `puzzle_tile.dart` cùng thư mục feature — feat
   chọn một trong hai và cổng §7 kiểm sự tồn tại
   của lớp), giữ nguyên: hình thức (viền/pill vàng,
   mộc thường/vàng, badge %, lớp mờ + khung `edge`
   cho tile chưa solved), nhãn semantics, `ValueKey('puzzle-card-<id>')`,
   handler chạm (mọi tile đều báo chạm qua callback
   — guard là việc của shell, SA-PS-2). Lớp màn
   `PuzzleSelectScreen` bị xóa (§0.5.1) sau khi
   trích. Lưới trong ngăn: `SliverGrid` dựng lười
   trong cùng `CustomScrollView` của kệ (Q7.4),
   cột theo khoản 4 dưới đây; khoảng đệm như lưới
   hiện hành (padding 16, khoảng cách 12 — số của
   màn cũ, giữ để tile không đổi kích thước vô cớ).
   Dữ kiện ruột ngăn nạp qua provider khi ngăn mở
   lần đầu trong phiên hiển thị của màn và nạp lại
   mỗi lần kệ reload (§2.7) — provider do shell cấp
   qua tham số tùy chọn mới của `ThemeSelectScreen`:
   `PuzzleProgressProvider? puzzleProvider` +
   `ValueChanged<PuzzleAsset>? onPuzzleSelected`
   (cả hai null → folio không mở được, chạm đầu
   folio chỉ bắn `onThemeSelected` như hiện hành —
   đây là chế độ các pump khóa cũ chạy).
3. **Vạch mực** (Q4 — chỉ trong ruột ngăn): ruột
   ngăn dựng thành ba sliver liền nhau theo thứ
   tự: `SliverGrid` các tile mở, rồi
   `SliverToBoxAdapter` toàn bề ngang chứa vạch,
   rồi `SliverGrid` các tile khóa. Cấm chèn vạch
   như một phần tử lưới. Khóa cổng Level 2 không
   tạo vạch và không đổi ruột ngăn; tín hiệu duy
   nhất của nó là icon góc folio §2.3.3 (Q4.4, X2).
   Khi theme còn tile khóa theo predicate mua, một
   vạch kẻ mảnh (token `ink` ở alpha 0.4, không
   token mới) + dòng chữ C9
   đặt **ngay sau tile free cuối cùng theo catalog**
   — vị trí suy từ dữ kiện (tile khóa đầu tiên ở
   đâu thì vạch nằm ngay trước nó; với freeCount
   đổi thì vạch chạy theo — cấm ghim "sau tile 2",
   X3/Q4.3; UI5-T1-19 gác bằng fixture freeCount
   khác nhau). Khi predicate cho biết toàn bộ
   theme đã mở: **không** vạch, **không** icon khóa
   trong ngăn (Q4.2). Chạm tile khóa giữ nguyên
   hành vi hiện hành (báo qua callback → shell mở
   Store — Q4.5/E2). Vạch + chữ nằm trong
   `ExcludeSemantics` cho phần hình; node tĩnh
   §0.3.5 mang chữ cho TalkBack.
4. **Rớt cột theo cỡ chữ** (Q5 — tinh chỉnh 3): tỉ
   lệ chữ đo tại thời điểm dựng bằng
   `MediaQuery.textScalerOf(context).scale(14) / 14`
   (§1.7). Ruột ngăn: tỉ lệ < 1.4 → lưới **2 cột**;
   tỉ lệ ≥ 1.4 → lưới **1 cột**. Một ngưỡng chung
   cho cả hai hướng màn hình (Q5.3). Danh sách
   folio ở cột phải bản ngang **luôn 1 cột** (một
   folio mỗi hàng — Q5.3; không có "lưới folio 2
   cột"). Hàm đo ghim: `double shelfTextScaleRatio(BuildContext context)`
   trong file layout mới
   `lib/features/theme_select/shelf_layout.dart`
   (tiền lệ `word_play_layout.dart`, §1.7).
5. **Semantics ruột ngăn:** nhãn tile theo §0.3.6.
   Node đầu folio của mỗi ngăn bọc semantics với
   `expanded: isOpen`, trong đó `isOpen` là trạng
   thái mở của chính ngăn đó. Cụ thể: đóng →
   `expanded=false`, mở → `expanded=true`, không
   bao giờ để `null` trên node đầu folio. Cách gắn:
   dùng `Semantics.fromProperties(properties:
   SemanticsProperties(label: <nhãn folio UI-4,
   nguyên byte>, expanded: isOpen, …))` hoặc tham
   số tương đương trên `Semantics`. Không xây thêm
   nhánh dự phòng bằng chữ trong nhãn. Ruột ngăn
   (các node con hiển thị khi mở) không mang thuộc
   tính `expanded` và không lặp lại trạng thái bằng
   chữ. Khi ngăn đóng, ruột ngăn không có mặt trong
   cây semantics. Câu "không bao giờ để `null`" áp
   khi kệ được nối dây ngăn (có `puzzleProvider`);
   ở chế độ không nối dây ngăn (§2.4.2, cả hai
   null) node folio không mang thuộc tính
   `expanded` (§0.3.1, UI5-T1-21).

### 2.5 Bản ngang + bề rộng tối đa (Q6) + masthead ngang

1. **Điều kiện hai cột:** gọi
   `completionUsesTwoColumns(MediaQuery.sizeOf(context))`
   — đúng hàm của erratum UI-3.1 (§0.5.7, §1.7):
   `width > height && height < 480`. Kệ không tự
   viết lại biểu thức (Q6.1).
2. **Hai cột:** masthead rút gọn chạy ngang trên
   cùng (chiều cao tối thiểu 52 dp, giãn theo chữ;
   chứa wordmark + C2 + 3 nút hành động — vùng chạm
   vẫn ≥ 48 dp); thân dưới chia: cột trái ≈ 38% bề
   ngang chứa Bàn đọc (cố định — không cuộn cùng
   cột phải; ảnh co giãn theo `Flexible`, và khi
   chữ lớn khiến cột trái tràn thì cột trái được
   cuộn độc lập — Q5.4), cột phải ≈ 62% chứa danh
   sách folio cuộn độc lập (folio luôn 1 cột —
   §2.4.4). Từ ngưỡng chữ 1.4 trở lên: bỏ cụm C2
   khỏi masthead (Q5.4). Tỉ lệ 38/62 là tỉ lệ của
   Carbon — golden `theme_select_landscape.png`
   khóa hình thức; số đo chính xác do feat chọn
   trong khuôn flex và golden ghi lại.
3. **Ngoài điều kiện hai cột:** bố cục dọc §2.1
   với bề rộng nội dung tối đa 640 dp căn giữa
   (Q6.2) — áp cho mọi bề mặt dọc/ngang còn lại
   (tablet ngang 1280×800, tablet dọc 800×1280,
   chia đôi màn hình).
4. **Không tràn ở chữ 200%:** ở 856×384 với tỉ lệ
   chữ 2.0, không exception tràn ở bất cứ khối nào
   (UI5-T1-25 gác; khuôn UI1-OVF/text_scale).

### 2.6 Giải mã ảnh + dựng lười (Q7)

1. **Chỉ truyền một chiều decode** (Q7.1): mọi
   `Image` trên kệ và trong ngăn dùng
   `ResizeImage(AssetImage('content/<thumb>'),
   width: <decodeW>)` — **cấm** truyền cả
   `cacheWidth` lẫn `cacheHeight`/width+height.
2. **Công thức** (Q7.2) — hàm thuần ghim trong
   `lib/features/theme_select/shelf_layout.dart`:

```dart
int shelfDecodeWidth({
  required double cellWidth,
  required double cellHeight,
  required double imageAspect,
  required double devicePixelRatio,
});
```

   trả `ceil(max(cellWidth, cellHeight × imageAspect) × devicePixelRatio)`,
   kẹp trần **600** (bề rộng ảnh nguồn thumb), sàn
   1. Ví dụ kiểm (Q7.3): ô 123×132 dp, tranh 4:3,
   dpr 2.81 → **495** (UI5-T1-28 ghim số này).
   `imageAspect` lấy theo §0.5.8. Áp cho: ảnh Bàn
   đọc, 3 ô triptych, tile trong ngăn (tile trích
   xuất nhận `ImageProvider` qua cùng đường
   `imageFor` hiện hành của màn cũ — ngăn truyền
   provider đã tính theo công thức thay cho mặc
   định 600 phẳng; mặc định 600 của đường cũ chết
   cùng lớp màn bị xóa).
3. **Dựng lười** (Q7.4): `CustomScrollView` +
   sliver cho danh sách folio và ruột ngăn
   (§2.1/§2.4) — bề mặt ngoài khung nhìn không
   dựng, ảnh của chúng không giải mã (UI5-T1-29
   gác). **Không** chỉnh `imageCache` toàn cục
   (Q7.5).
4. Đo RAM thật thuộc §6.2 (máy A23), không đưa vào
   widget test (Q7.6); widget test chỉ gác dạng
   `ResizeImage` + width theo công thức + trần 600
   (UI5-T1-28).

### 2.7 Thay hẳn điều hướng (OP của Paul + bảng E ở §1.6)

1. **Chạm đầu folio** (E1): toggles ngăn trong màn
   (§2.4.1). Callback hiện hành `onThemeSelected`
   vẫn bắn **đúng một lần ở lần chạm mở** (không
   bắn ở lần chạm đóng) — shell giữ handler hiện
   tại cho sự kiện `theme_selected` (analytics
   S4-01) và bỏ phần push route trong `_openTheme`;
   `_openTheme` và route `PuzzleSelectScreen` bị
   xóa khỏi `lib/app.dart`. Theme không có bản ghi
   level 1: ngăn mở với lưới rỗng (không tile,
   không vạch) — `JigsawEmptyScreen` không còn
   được route tới và bị xóa cùng đợt (ca khóa của
   nó ở §1.5 nhóm A đổi theo).
2. **Chạm tile trong ngăn** (E2): `onPuzzleSelected`
   của kệ → handler guard của shell — **cùng luật
   SA-PS-2 hiện hành** của `_openPuzzle` (hỏi
   entitlement tại lúc chạm bằng
   `accessiblePuzzleIds` trên manifest vừa nạp;
   lỗi đọc → coi như khóa, fail-closed như hiện
   hành): mở được → push `ModeSelectScreen` (các
   đường từ mode select đi tiếp không đổi); khóa →
   `_openStore`. `refreshSignal` của route cũ bỏ
   theo route; guard chống chạm đúp dùng lại
   `_navInFlight` hiện hành của shell; lớp phiên
   giữ tên `_PuzzleSelectSession` (cổng S3-09)
   nhưng sống theo kệ (erratum §4.3-E3(b)).
3. **Reload + mở sẵn ngăn sau các đường quay về**
   (E3/E4/E5/E6/E7): cơ chế ghim —
   `ThemeSelectScreen` cộng tham số tùy chọn
   `String? openThemeId` và callback tùy chọn
   `ValueChanged<String?>? onOpenThemeChanged`.
   Màn khởi tạo trạng thái ngăn từ `openThemeId`
   (null, hoặc id không có trong danh sách theme
   đã nạp, thì đóng hết). Lần mở do khởi tạo này
   **không** bắn `onThemeSelected` và **không** bắn
   `onOpenThemeChanged`. Nó có cuộn neo đầu ngăn
   theo §2.4.1. Màn chỉ gọi `onOpenThemeChanged`
   (và `onThemeSelected` ở lần mở) khi người chơi
   tự chạm. Gác bởi UI5-T1-22 (ii). Shell giữ
   một trường tương ứng, truyền lại qua `openThemeId`
   mỗi lần dựng màn (kể cả các lần dựng lại do
   `_reloadThemes()` bump key) và đặt trường đó =
   theme của ván/tile vừa chơi **trước** lần reload
   phát sinh từ đường quay về. Hệ quả theo từng
   đường:
   - E5/E2: handler tile await route mode select
     (như `_openPuzzle` await route hiện nay); khi
     route đó pop (dù người chơi back ngay hay đi
     tiếp vào bàn chơi rồi back dần ra), shell gọi
     `_reloadThemes()` với trường mở = theme của
     tile → kệ hiện dữ kiện mới, ngăn theme đó mở.
   - E3: "Back to themes" popUntil về route gốc;
     route mode select bị pop trong cùng thao tác
     nên await ở trên hoàn tất → cùng reload như
     E5. Trạng thái cuối nhìn thấy được: dữ kiện
     mới + ngăn mở (UI5-T1-22 gác ở mức app-shell).
   - E4: Play again không đổi; khi người chơi cuối
     cùng back ra, cơ chế E5/E3 áp như trên.
   - E6: `_openContinue` giữ nguyên; trước lần
     `_reloadThemes()` sau khi route bàn chơi pop,
     shell đặt trường mở = `card.themeId`.
   - E7: về từ Store mở bằng tile khóa: reload +
     trường mở giữ theme của tile (mua xong quay
     lại thấy ngay ngăn của theme vừa mở khóa).
     Về từ Store/Privacy/Settings của AppBar:
     reload như hiện hành, trường mở giữ nguyên
     trạng thái người chơi để lại (đồng bộ qua
     `onOpenThemeChanged`).
   - Mở app tươi (cold start): trường mở của shell
     khởi tạo null → mọi ngăn đóng (Q3.1), kể cả
     khi có ván dở (UI5-T1-23 gác).
4. **Bất biến điều hướng khác:** đường Continue
   một chạm (UI-4 I4), popup Continue/New game của
   SAVE-1 ở mode select, guard `_navInFlight`,
   thứ tự bắn analytics (theme_selected ở chạm mở
   ngăn; puzzle_start ở điểm điều hướng như hiện
   hành; paywall_view chỉ qua `_openStore`) — giữ
   nguyên.

### 2.8 Trường `focal` + `creationYearText` (Q2)

1. **Manifest:** trường tùy chọn cấp bản ghi
   `focal: [x, y]` — hai số, mỗi số trong
   [-1, 1], ánh xạ sang `Alignment(x, y)` khi crop
   cover. Cộng vào
   `content_pipeline/manifest.schema.json` (thuộc
   tính mới trong `properties`, vẫn
   `additionalProperties: false`) với nguyên văn
   `"focal": {"type": "array", "minItems": 2,
   "maxItems": 2, "items": {"type": "number",
   "minimum": -1, "maximum": 1}}`. Validator từ
   chối manifest có `focal` sai dạng hoặc ngoài
   khoảng (ca pipeline UI5-T2-01: một ca hợp lệ,
   một ca ngoài khoảng, một ca 3 phần tử). Việc
   kẹp ở loader (§2.8.2) chỉ là phòng thủ lớp hai. Bản ghi không có `focal`:
   mặc định tâm (0, 0).
2. **Loader Dart** (`lib/services/asset_loader.dart`,
   theo khuôn `masterpiece` :167–177): `focal` có
   mặt thì phải là danh sách đúng 2 số — sai dạng
   ném `FormatException`; giá trị ngoài [-1, 1]
   thì **kẹp** về biên khi lưu (Q2.1). `PuzzleAsset`
   cộng: `focalX`, `focalY` (double, mặc định 0) và
   `creationYearText` (String — §2.2; từ
   `creation_year`: int → chuỗi số, String →
   nguyên văn, vắng/khác dạng → chuỗi rỗng; loader
   hiện đã kiểm dạng qua `_creationYearField` —
   feat mở rộng điểm đọc đó, không nới luật kiểm).
3. **Áp dụng:** mọi crop cover trên kệ dùng
   `Alignment(focalX, focalY)` của chính bản ghi:
   3 ô triptych, ảnh Bàn đọc (mọi tranh trong
   catalog, không chỉ 15 tranh mặt tiền — Q2.3;
   tranh ngoài danh sách 15 dùng mặc định tâm cho
   tới khi có dữ kiện, rủi ro cắt chưa tối ưu ở
   các tranh đó được chấp nhận tại bước này theo
   cổng).
4. **Dữ kiện 15 tranh mặt tiền** (§1.8): phòng nội
   dung giao trong cùng bước UI-5, dạng dữ kiện
   thuần trong `content/manifest.json` (chỉ cộng
   khóa `focal` vào các bản ghi cần lệch tâm; tranh
   nào tâm mặc định đã ổn thì không khai). Nghiệm
   thu bằng ảnh chụp A23 thật ở §6.2 (dọc + ngang).
   PR chứa dữ kiện: PR feat (§7) — diff dữ kiện
   chỉ gồm các khóa `focal` cộng thêm, không sửa
   trường nào khác của manifest.

### 2.9 Bất biến chung

- **I1 — Một predicate:** trạng thái khóa/mở/solved/
  ván dở/masterpiece trên mọi bề mặt của kệ suy từ
  cùng các hàm hiện hành (§1.3); cấm nhánh logic
  riêng ở kệ (X4).
- **I2 — Số từ catalog:** mọi tổng/đếm hiển thị suy
  từ manifest/danh sách theme đã nạp; grep cổng §7
  gác chuỗi `125` hardcode trong các file bị chạm
  (X3).
- **I3 — Không đổi dữ kiện:** không migration,
  không đổi schema DB, không đổi `markSolved`/gate
  75%/tầng lưu SAVE-1/RAMP-1 (cỡ lưới mặc định —
  bước riêng đang chạy; kệ không đọc cỡ lưới).
- **I4 — Nhãn folio giữ nguyên từng byte UI-4**
  (§0.3.1): chuỗi nhãn "`{Name} theme[, {n} solved][, locked]`"
  không đổi ở mọi cấu hình kệ, không cộng chữ trạng
  thái ngăn; trạng thái mở/đóng chỉ đi qua thuộc
  tính semantics `expanded` (chỉ khi kệ nối dây
  ngăn); flow Maestro khóa chạy không sửa (§1.5
  nhóm C).
- **I5 — Không hứa quá (P6):** Bàn đọc không bao
  giờ hiện tranh khóa làm gợi ý; folio không cộng
  dấu masterpiece lên bề mặt nào ngoài dòng kiệt
  tác §2.3 (giữ luật UI-3.1 §0.7 cho kệ: không
  cộng dấu lên thẻ theme ngoài dòng đã ghim).

## §3 — Ngoài phạm vi

- SOUND-1 (sau UI-5 theo hàng đợi Paul chốt);
  RAMP-1 (chồng riêng đang chạy — contract này
  không đụng `harness/contracts/RAMP-1.md`, ca
  RAMP-T1 hay nhánh cổng RAMP-1).
- Erratum UI-3.1 (ngang màn hoàn thành): chồng
  riêng; UI-5 chỉ **tiêu thụ** hàm
  `completionUsesTwoColumns` (§0.5.7). Điều kiện
  tiên quyết cứng: PR feat UI-5 chỉ được mở khi
  commit merge của erratum đã có trên main. Mô tả
  PR feat phải ghi SHA đó cùng file:dòng khai báo
  hàm. Cổng §7 grep đúng một khai báo
  `bool completionUsesTwoColumns(` trong `lib/` và
  không có biểu thức `height < 480` nào trong
  `lib/features/theme_select/`. Nếu erratum chưa
  lên main thì PR feat chờ. Cấm định nghĩa tạm,
  cấm copy biểu thức, cấm đổi chữ ký hàm trong
  UI-5.
- Hai mục hàng đợi của WORDS-1: mode select dùng
  thumb riêng (§0.5(b)) và trần cache + evict
  (§0.5(c)) — giữ nguyên vị trí; §2.6 chỉ ghim
  decode cho bề mặt kệ/ngăn, không đặt trần cache
  toàn cục.
- Daily/Mystery/v1.1; các level 2–5; publish/build
  phát hành (build Closed Testing do điều phối/
  Paul quyết riêng).
- Sửa `harness/ux_rubric.md`, `harness/thresholds.yaml`
  (không ngưỡng mới nào có nguồn cho bước này —
  ngưỡng chữ 1.4 ghim trong contract này và trong
  code, không vào thresholds.yaml vì nó là luật
  bố cục của riêng bước, không phải ngưỡng cổng
  máy), `.maestro/` (§1.5 nhóm C), `content/` ngoài
  khóa `focal` (§2.8.4).

## §4 — Test viết trước (tiền tố UI5-)

Bốn file test Dart mới (tên ghim ở contract này) +
cộng ca vào file pipeline đã khóa (§4.3). **Mỗi ca
ghi mutant nó phải bắt** (§5 tóm tắt lại theo ca —
bài học verdict UI-3/WORDS-1: test không nêu mutant
là test có nguy cơ xanh rỗng). Vệ sinh trạng thái
như lệ: mọi ca đặt bề mặt/DPR/textScale phải
`addTearDown` trả lại; dữ kiện tiến độ qua DAO/
provider giả lập theo khuôn các file theme_select/
puzzle_select hiện có; thứ tự manifest, tập solved,
tập bản lưu, tập truy cập và freeCount ghim tường
minh trong từng ca.

### 4.1 File mới + phân bổ ID

| File | ID |
|---|---|
| `test/features/theme_select/shelf_desk_test.dart` | UI5-T1-01..11 |
| `test/features/theme_select/shelf_folio_test.dart` | UI5-T1-12..24 |
| `test/features/theme_select/shelf_layout_test.dart` | UI5-T1-25..30 |
| `test/services/focal_asset_test.dart` | UI5-T1-31 |
| `content_pipeline/tests/test_validate_manifest.py` (cộng có kiểm soát, §4.3) | UI5-T2-01..02 |

### 4.2 Danh sách ca

**Bàn đọc (shelf_desk_test.dart):**

- UI5-T1-01 — **(Q1a) Có ván dở thì Bàn đọc hiện
  tranh của ván dở:** fixture có bản lưu hợp lệ +
  ứng viên gợi ý tồn tại đồng thời → Bàn đọc là
  trạng thái (a): đúng title/%/thumb của đích
  `computeContinueCard`, không có nhãn "Suggested
  print". *Mutant:* ưu tiên gợi ý hơn ván dở → đỏ;
  % tính bằng số mảnh đã đặt thay vì
  `inProgressPercent` → đỏ ở fixture có mảnh đặt
  sai ô.
- UI5-T1-02 — **(Q1b) Không ván dở → gợi ý = theme
  1 vị trí 1:** không bản lưu; theme 2 có tiến độ
  thấp hơn theme 1 → đích vẫn là bản ghi level 1
  đầu của theme đầu catalog. *Mutant:* chọn theo
  theme tiến độ thấp nhất → đỏ.
- UI5-T1-03 — **(Q1c) Theme 1 vị trí 1 đã giải →
  gợi ý = theme 1 vị trí 2.** *Mutant:* bỏ lọc
  solved → đỏ (vẫn hiện vị trí 1).
- UI5-T1-04 — **(Q1d) Hết free của theme 1 (chưa
  mua) → gợi ý nhảy theme:** chưa entitlement,
  freeCount 2, hai bản free của theme 1 đã giải →
  đích là bản free đầu của theme 2. *Mutant:* lọc
  ứng viên bằng cổng Level 2 (mọi theme đều
  "chưa qua cổng" khi chưa mua — §0.5.2) → tập
  rỗng, Bàn đọc ẩn → đỏ; đích là bản khóa vị trí
  3 của theme 1 → đỏ.
- UI5-T1-05 — **(Q1e) Chưa mua + giải hết free của
  mọi theme → không có Bàn đọc:** assert không
  widget Bàn đọc nào trong cây; kệ vẫn đủ 5 folio
  — đếm bằng cách cuộn tới cuối (`scrollUntilVisible`
  tới đầu folio thứ 5) và ghi nhận nhãn đầu folio
  đã xuất hiện qua quá trình cuộn = đúng 5 nhãn
  khác nhau theo thứ tự manifest.
  *Mutant:* hiện tranh khóa làm gợi ý → đỏ.
- UI5-T1-06 — **(Q1f) Đã mua + theme 1 vị trí 1–2
  đã giải → gợi ý = theme 1 vị trí 3;** cộng nửa
  sau: đã mua + chưa giải gì → gợi ý = theme 1 vị
  trí 1 (làm rõ fixture của ca (f) của cổng).
  *Mutant:* khi đã mua vẫn chỉ xét cửa sổ free →
  đỏ ở nửa đầu (đích kẹt ở vị trí đã giải hoặc
  null).
- UI5-T1-07 — **(Q1g) Đã mua + giải hết toàn bộ →
  không có Bàn đọc.** *Mutant:* thay bằng tranh
  vừa giải → đỏ.
- UI5-T1-08 — **Một chạm từ Bàn đọc (a) vào thẳng
  ván khôi phục:** dựng widget gốc của
  `lib/app.dart` (khuôn UI4-T1-04 — nối dây thật là
  đối tượng của ca): một `tap` lên Bàn đọc →
  `JigsawPlayScreen` mở đúng puzzle + gridSize +
  trạng thái khôi phục của bản lưu; assert không
  qua `ModeSelectScreen`, không
  `ContinueGameDialog`. *Mutant (ở app.dart):*
  chạm mở mode select → đỏ; đẩy ván mới không
  initialSave → đỏ.
- UI5-T1-09 — **Chạm Bàn đọc (b) đi đúng luồng
  tile:** gợi ý là bản free → một tap → tới
  `ModeSelectScreen` của đúng puzzle đó (qua
  guard của shell ở widget gốc app.dart).
  *Mutant:* tap đẩy thẳng bàn chơi (bỏ mode
  select) → đỏ; tap mở Store cho bản free → đỏ.
- UI5-T1-10 — **Bàn đọc (a) là masterpiece:** bản
  lưu thuộc bản ghi masterpiece → viền vàng +
  pill `Masterpiece` hiện; nhãn node =
  "`Continue, {title}, masterpiece, {percent} percent`".
  *Mutant:* khung thường/pill vắng → đỏ; nhãn
  thiếu đoạn masterpiece → đỏ.
- UI5-T1-11 — **Bàn đọc ẩn ở bản ngang → một cột
  folio toàn bề ngang:** bề mặt 856×384, tập ứng
  viên rỗng → không Bàn đọc, không cột trái rỗng;
  danh sách folio chiếm toàn bề ngang.
  *Mutant:* giữ khung hai cột với cột trái trống
  → đỏ.

**Folio + ngăn (shelf_folio_test.dart):**

- UI5-T1-12 — **Triptych ở folio đóng:** fixture
  theme có ≥ 3 bản ghi: ô 1/ô 2 là hai bản đầu
  (đúng thứ tự manifest, đúng thumb); ô 3 khi
  chưa mua bị phủ + đĩa khóa hiện; khi đã mua ô 3
  là ảnh thật, không phủ, không đĩa. *Mutant:*
  đảo thứ tự ô → đỏ; phủ theo hardcode "ô 3 luôn
  phủ" thay vì predicate → đỏ ở nửa đã mua; ô 3
  không phủ khi chưa mua → đỏ.
- UI5-T1-13 — **Focal áp vào crop:** bản ghi có
  `focal` (0.5, −0.5) → `Image` ở ô triptych và
  ảnh Bàn đọc mang `Alignment(0.5, -0.5)`; bản
  ghi không focal → `Alignment.center`. *Mutant:*
  luôn center → đỏ ở nửa đầu.
- UI5-T1-14 — **Tương phản đĩa khóa (Q2.4):** tính
  từ `PaperFoxTokens.light`/`.dark`: tương phản
  (i) `surface`-trên-`ink` ≥ 3.0; (ii) `ink`-trên-nền-hợp
  ≥ 3.0, với nền hợp = token `surface` của theme
  đang xét ở alpha `shelfLockVeilAlpha` phủ lên
  #000000 và phủ lên #FFFFFF, lấy tương phản nhỏ
  hơn (đúng §2.3) — ở cả Light và Dark. Alpha đọc
  từ hằng production `shelfLockVeilAlpha` (khai báo
  ở `lib/features/theme_select/shelf_layout.dart`,
  giá trị 0.75), không viết số trong test; nửa
  widget: ô 3 khóa có lớp phủ mang màu token
  `surface` của theme hiện hành với `alpha` =
  `shelfLockVeilAlpha` (±0.01); đĩa của ô 3 khóa
  mang màu token `ink` và icon khóa trong đĩa mang
  màu token `surface` (đảo vai, erratum §4.3-E2).
  *Mutant (bắt buộc đỏ):* hằng đổi thành 0.35 →
  đỏ ở (ii); lớp phủ dùng alpha cứng khác hằng,
  hoặc token khác `surface` → đỏ ở nửa widget; đĩa
  dùng token `disc` → đỏ; icon dùng token `ink` →
  đỏ. *Mutant tương đương (không tính, ghi
  progress):* icon hoặc lớp phủ dùng token `disc`
  thay `surface` (trùng giá trị ở cả hai bộ token
  — assert so màu không phân biệt được).
- UI5-T1-15 — **Accordion một ngăn + neo cuộn:**
  (i) ở kích thước màn dọc của AVD §6.1, mọi ngăn
  đóng, chạm mở ngăn Animals → rect tile đầu tiên
  của ngăn nằm trọn trong rect viewport (*mutant:*
  bỏ cuộn sau mở → đỏ); (ii)
  mở ngăn A, chạm đầu folio B → A đóng, B mở, và
  rect đầu folio B nằm ở đỉnh vùng cuộn (±1 dp
  sau settle). *Mutant:* hai ngăn cùng mở → đỏ;
  mở mà không ensureVisible → đỏ ở fixture B nằm
  ngoài khung nhìn trước khi mở.
- UI5-T1-16 — **Chạm lại đầu folio đang mở →
  đóng.** *Mutant:* chạm lại giữ mở → đỏ.
- UI5-T1-17 — **Back hệ thống đóng ngăn trước:**
  ở widget gốc app.dart: mở một ngăn, phát tín
  hiệu back hệ thống → vẫn ở kệ, ngăn đã đóng;
  phát back lần hai (không ngăn mở) qua
  `tester.binding.handlePopRoute()` → kết quả
  trả về bằng đúng kết quả ghi được khi phát
  cùng tín hiệu trên kệ chưa mở ngăn nào trong
  cùng ca (bản chụp đối chứng), và không ngăn
  nào mở. *Mutant:*
  back đầu tiên pop màn hình/thoát → đỏ.
- UI5-T1-18 — **Ruột ngăn là tile trích xuất:**
  mở ngăn → các tile mang đúng nhãn §0.3.6 (gồm
  hậu tố in-progress ở tile có bản lưu, mộc +
  ngày ở tile solved — fixture qua DAO thật trên
  DB file tạm như UI4-T1-11); chạm một tile bắn
  `onPuzzleSelected` với đúng asset. *Mutant:*
  tile sao chép với nhãn rút gọn (thiếu hậu tố)
  → đỏ; chạm tile không bắn callback → đỏ.
- UI5-T1-19 — **Vạch mực theo dữ kiện:** (i)
  freeCount 2, chưa mua → vạch nằm ngay sau tile
  vị trí 2, trước tile khóa đầu tiên, chữ đúng
  C9; (ii) freeCount 3 → vạch sau tile vị trí 3;
  (iii) đã mua → không vạch, không badge khóa
  nào trong ngăn. *Mutant:* ghim vạch "sau tile
  2" → đỏ ở (ii); vạch hiện khi đã mua → đỏ ở
  (iii).
- UI5-T1-20 — **Rớt cột theo ngưỡng 1.4 đo tại
  cỡ gốc 14:** (i) fixture `TextScaler.linear`: tỉ lệ 1.3 →
  lưới ngăn 2 cột; 1.4 → 1 cột; 1.5 → 1 cột
  (đếm cột qua rect các tile hàng đầu);
  (ii) fixture phi tuyến do test tự cài (lớp con
  của `TextScaler` trong file test): scale(14) =
  19.6 (tỉ lệ 1.4 tại 14) nhưng scale(28) = 33.6
  (tỉ lệ 1.2 tại 28) → 1 cột; và lớp ngược lại
  (1.3 tại 14, 1.5 tại 28) → 2 cột. Nếu
  `TextScaler` không cho kế thừa ở SDK dự án
  (không xác minh được từ gói) thì DỪNG, báo
  issue #2.
  *Mutant:* ngưỡng đặt ở `scale(28)/28` hoặc ở
  1.3 → đỏ ở fixture biên 1.4/1.3 tương ứng.
- UI5-T1-21 — **Nhãn folio + thuộc tính expanded
  (§0.3.1):** folio nối dây ngăn: đóng → nhãn
  bằng đúng (so sánh bằng, không `startsWith`)
  "`Animals theme, 1 solved, locked`" và node
  mang thuộc tính `expanded == false`; chạm folio
  → nhãn vẫn bằng đúng chuỗi đó từng byte và
  `expanded == true`; chạm lại → `expanded ==
  false`, nhãn không đổi. Ở pump không nối dây
  ngăn: nhãn bằng đúng dạng UI-4 và node không
  mang trạng thái expanded. *Mutant:* cộng chữ
  trạng thái (`, collapsed`/`, expanded`) vào
  nhãn → đỏ ở assert bằng; expanded đảo ngược →
  đỏ; expanded gắn cứng không đổi theo chạm →
  đỏ ở lần chạm; pump không nối dây vẫn gắn
  expanded → đỏ. Cách đọc cờ:
  `matchesSemantics(hasExpandedState: …,
  isExpanded: …)` hoặc đọc cờ từ
  `tester.getSemantics(finder)`. Tên tham số và cờ
  trong SDK dự án là điều không xác minh được từ
  gói; PR test ghi file:dòng SDK của API đã dùng.
- UI5-T1-22 — **Đường quay về sâu (app-shell) + đếm
  `theme_selected`:** (i) widget gốc app.dart, logger
  giả đếm `theme_selected`: chạm mở Animals → 1; chạm
  mở theme thứ hai khi Animals đang mở → 2 (payload
  của theme thứ hai); chạm đóng theme thứ hai → vẫn
  2; số đếm sau khi quay về ở (iii) bằng số đếm ngay
  trước khi rời kệ. (ii) dựng `ThemeSelectScreen` với
  `openThemeId` = theme 2 → số lần gọi
  `onThemeSelected` và `onOpenThemeChanged` đều = 0.
  *Mutant:* bắn khi đóng ngăn, hoặc bắn ở lần mở do
  khởi tạo/quay về → đỏ. (iii)
  widget gốc app.dart: mở ngăn Animals → chạm
  tile → chơi xong một puzzle qua đường flow
  hiện có (khuôn completion_flow_test) → "Back
  to themes" → kệ hiện: ngăn Animals mở, tile
  vừa giải mang mộc, số solved của folio Animals
  đã tăng. *Mutant:* reload mà không mở sẵn
  ngăn → đỏ; số solved cũ (không reload) → đỏ.
- UI5-T1-23 — **Mở app tươi: mọi ngăn đóng kể cả
  khi có ván dở:** DB có bản lưu của Animals →
  pump app tươi → Bàn đọc hiện ván dở, ngăn
  Animals vẫn đóng (node folio Animals mang
  `expanded == false`; không tile nào của ngăn
  được dựng).
  *Mutant:* tự mở ngăn của theme có ván dở → đỏ.
- UI5-T1-24 — **Tile khóa trong ngăn → Store;
  quay về giữ ngăn mở:** chưa mua, mở ngăn, chạm
  tile khóa → Store mở; pop Store → kệ reload,
  ngăn của theme đó vẫn mở. *Mutant:* chạm tile
  khóa mở mode select → đỏ; về từ Store ngăn
  đóng → đỏ.

**Bố cục + decode + golden (shelf_layout_test.dart):**

- UI5-T1-25 — **Ma trận bề mặt không tràn:** các
  bề mặt 384×856, 856×384, 800×1280, 1280×800 ×
  tỉ lệ chữ {1.0, 2.0} × {Sáng, Tối} (mẫu đầy đủ
  ở hai bề mặt điện thoại; hai bề mặt tablet ở
  Sáng cả hai tỉ lệ, Tối ở 1.0): dựng kệ đầy đủ
  (Bàn đọc hiện, một ngăn mở) → `takeException()`
  null; mọi đầu folio + nút Bàn đọc đạt
  `meetsGuideline(androidTapTargetGuideline)`.
  *Mutant:* ghim chiều cao cố định cho khối nhãn
  folio → đỏ ở 200%; cột trái ngang không cuộn
  khi tràn → đỏ ở 856×384 × 2.0.
- UI5-T1-26 — **Hai cột ngang + biên điều kiện +
  max-width 640:** (i) 856×384 → Bàn đọc ở cột
  trái, folio ở cột phải; drag cột phải → rect
  Bàn đọc không đổi (±0,5 dp); (ii) 800×480 →
  cột đơn (điều kiện `height < 480` sai); (iii)
  1180×834 → cột đơn, bề rộng nội dung ≤ 640 dp
  và căn giữa (rect nội dung cân hai phía ±1 dp).
  *Mutant:* điều kiện tự viết với `<= 480` → đỏ
  ở (ii); thiếu max-width → đỏ ở (iii).
- UI5-T1-27 — **Tổng số từ catalog (X3):** fixture
  catalog lệch chuẩn (theme có 3 và 2 bản ghi;
  tổng 5): dòng lưu trữ đọc "Collection Archive
  · {s} of 5 Prints Restored" với {s} là solved
  fixture; folio đọc đúng "N of 3"/"N of 2";
  triptych của theme 2 bản ghi chỉ có 2 ô.
  *Mutant:* hardcode 125/25 ở bất cứ bề mặt nào
  → đỏ.
- UI5-T1-28 — **Decode một chiều theo công thức
  (Q7):** (đơn vị) `shelfDecodeWidth` với ô
  123×132, aspect 4/3, dpr 2.81 → 495; ô lớn →
  trần 600; ô nhỏ → đúng công thức, ≥ 1;
  (widget) mọi `Image` trên kệ + trong ngăn mở
  có `image is ResizeImage`, `width` khác null,
  ≤ 600 và bằng giá trị công thức cho ô của nó
  ở fixture có aspect biết trước, `height` null.
  *Mutant:* truyền cả height → đỏ; width phẳng
  600 → đỏ ở ca 495.
- UI5-T1-29 — **Dựng lười:** kệ ở 384×856 với 5
  theme đầy dữ kiện: số `Image` được dựng ban
  đầu < tổng số ảnh của mọi folio + Bàn đọc
  (folio ngoài khung nhìn chưa dựng); mở ngăn
  cuối sau khi cuộn tới → tile của nó mới xuất
  hiện. *Mutant:* dựng háo hức toàn bộ (ListView
  children thường) → đỏ ở assert đếm ban đầu.
- UI5-T1-30 — **Golden kệ:** đúng các lần so
  golden kê ở §5.1 trong ca này (mỗi PNG do đúng
  một ca so — cấm hai ca so một PNG, lệ
  UI4-T1-12). *Mutant:* Bàn đọc vắng ở fixture
  continue → đỏ ở golden continue; triptych
  vắng → đỏ ở golden kệ thường.

**Loader (focal_asset_test.dart):**

- UI5-T1-31 — **`focal` + `creationYearText` ở
  loader:** bản ghi không `focal` → (0, 0);
  `focal: [0.25, -0.75]` → đúng giá trị;
  `focal: [1.5, 0]` → kẹp thành (1.0, 0);
  `focal` sai dạng (không phải danh sách / 1
  phần tử / phần tử không phải số) →
  `FormatException`; `creation_year` dạng int →
  `creationYearText` là chuỗi số; dạng chuỗi →
  nguyên văn. *Mutant:* không kẹp → đỏ; bỏ qua
  trường focal → đỏ; năm dạng chuỗi bị parse
  thành số → đỏ.

**Pipeline (test_validate_manifest.py — cộng ca):**

- UI5-T2-01 — **Schema `focal`:** bản ghi có
  `focal: [0.5, -0.5]` hợp lệ; `focal: [1.5, 0]`
  → lỗi schema; `focal: "x"` → lỗi; khóa lạ cấp
  bản ghi vẫn bị bác (additionalProperties còn
  nguyên). *Mutant:* schema thiếu `focal` trong
  properties → đỏ ở nửa đầu (mọi bản ghi có
  focal bị bác oan).
- UI5-T2-02 — **Manifest thật qua validator:**
  `validate()` trên manifest thật trả 0 error, VÀ
  tập asset có khóa `focal` bằng đúng tập 15 bản
  ghi mặt tiền kê ở §2.8.4 (so tập, không so
  đếm) — ca chạy trên dữ kiện thật như lệ W2-T2.
  Ca này đỏ ở nhánh test (chưa có dữ kiện) và
  thuộc danh sách đỏ kỳ vọng.

**Danh sách đỏ kỳ vọng ở PR test:** toàn bộ
UI5-T1-01..31 + UI5-T2-01..02 đỏ vì hành vi/dữ kiện
chưa có (Bàn đọc chưa tồn tại ngoài thẻ Continue
cũ, folio chưa có triptych/ngăn, hàm
`completionUsesTwoColumns` và `shelfDecodeWidth`/
`shelfTextScaleRatio`/`computeSuggestedPrint`
chưa có, loader chưa đọc focal) — trừ các ca gác
hồi quy được ghi rõ là xanh-theo-thiết-kế trong
từng ca nếu có; cộng các ca sửa khóa §4.3 đỏ đúng
phạm vi đã kê; cộng các ca golden §5 so với PNG
tạo lại (đỏ vì PNG trên nhánh test đã sinh từ
code feat trong khi code nhánh test chưa có bề
mặt mới — lệ UI-4 §4). PR test liệt kê tên từng
ca đỏ thực tế đối chiếu danh sách này; đỏ ngoài
danh sách là DỪNG và báo issue #2.

### 4.3 Sửa khóa có kiểm soát (phạm vi ghim)

Chỉ các mục sau, chỉ ở PR test, mỗi mục khóa lại
hash sau khi sửa:

1. **16 file ở bảng §1.5 nhóm A + B** — sửa đúng
   các assert/pump đã kê (đổi đích assert sang bề
   mặt ngăn; golden trỏ lại theo §5). Không sửa
   assert nào khác trong các file đó.
2. **`content_pipeline/tests/test_validate_manifest.py`**
   — cộng UI5-T2-01..02, không sửa ca cũ.
3. **`test/features/theme_select/theme_select_test.dart`
   và `shelf_continue_test.dart`** — chỉ các ca mà
   bề mặt masthead/Bàn đọc đổi làm assert hiện
   hành sai trực tiếp (PR test liệt kê từng ca +
   lý do trong mô tả PR trước khi sửa; ca không
   liệt kê thì không sửa). Kỳ vọng thiết kế: nhãn
   folio ở pump không-nối-dây giữ nguyên (§0.3.1)
   nên nhóm này phải rất nhỏ; nếu PR test thấy
   phải sửa quá 3 ca trong hai file này thì DỪNG
   và báo issue #2 để phòng chính phán lại.
4. **Golden** theo §5.

### 4.3-E1 — Sửa-khóa bổ sung tại PR feat: các assert ghim bề mặt
màn chọn tranh cũ (phân xử Opus, 2026-12-14)

Lỗi gốc nằm ở PR test: stub feat giữ lớp `PuzzleSelectScreen` nên
bốn assert ghim hành vi cũ (đẩy route) vẫn xanh trong khi contract
yêu cầu thay hẳn bề mặt (OP của Paul: thay hẳn màn chọn tranh cũ).
Sửa test, không sửa lib cho hợp test. Phạm vi sửa-khóa này chỉ gồm:

- **Nhóm A** (viết lại theo bề mặt ngăn, mẫu của ca UI5 đã khóa
  INT-NG-02): `nav_guard_test.dart` INT-NG-05 (hai assert
  `find.byType(PuzzleSelectScreen), findsOneWidget` sau khi chạm
  theme), INT-NG-06 (một assert cùng dạng), và
  `ramp_shell_test.dart` dòng 116 và dòng 196 (cùng dạng). Mỗi
  assert viết lại thành assert ngăn-mở của theme vừa chạm trên
  cùng fixture, chép nguyên văn biểu thức của INT-NG-02 đã khóa.
- **Nhóm B** (mọi tham chiếu `PuzzleSelectScreen` còn lại trong
  chín file của chồng test): chỉ theo ba luật — B1: import chỉ
  phục vụ lớp này thì xóa dòng import; B2:
  `expect(find.byType(PuzzleSelectScreen), findsNothing)` thì xóa
  dòng nếu cùng test đã có assert bề mặt ngăn kiểu INT-NG-02, chưa
  có thì thay bằng assert đó; B3: đọc thuộc tính của lớp thì thay
  bằng assert ngăn mở của đúng theme id đó, kiểu INT-NG-02. Ngoài
  A + B1–B3 không được đụng dòng nào; ca không khớp ba luật thì
  DỪNG, trả về phân xử.

Điều kiện khóa lại của E1: (1) `grep -rn "PuzzleSelectScreen"
lib/ test/` = 0 dòng; (2) mutant M-E1 — handler chạm theme đổi
thành đẩy route `Placeholder` — làm mọi assert Nhóm A và mọi
assert thay thế ở B2/B3 ĐỎ, ghi log đỏ vào progress; (3) tính lại
hash khóa cho đúng các file bị sửa; bảng progress liệt kê
file:dòng, nguyên văn Cũ → Mới, luật áp dụng (A/B1/B2/B3), hash
cũ → mới.

### 4.3-E2 — Đảo vai token đĩa khóa ô triptych (phân xử Opus,
2026-12-14)

Q2.4 cũ (đĩa `disc`, icon `ink`) không đạt được ngưỡng 3.0 ở vế
(ii): `disc` ≡ `surface` ở cả hai bộ token (Light `0xFFFAF5EA`,
Dark `0xFF241C14`) nên vế (ii) xấp xỉ 1 với mọi alpha — bất khả,
không phải lỗi cài đặt. Sửa-khóa này đảo vai: **đĩa dùng token
`ink`, icon khóa dùng token `surface`**, ở cả hai theme. Không
thêm token mới; token `disc`, ngưỡng 3.0 trong
thresholds/ux_rubric và hằng `shelfLockVeilAlpha` = 0.75 đều
không đổi. Thân ca UI5-T1-14 và đoạn Q2.4 ở §2.3 sửa theo đảo vai
này (nguyên văn ở phân xử). Sửa test T1-14 chỉ trong file chứa ca
đó, đúng ba thay đổi: cặp token ở vế (i), cặp token ở vế (ii),
thêm hai assert màu đĩa = `ink` / màu icon = `surface` trong nửa
widget (lặp cho cả hai theme nếu nửa widget hiện chỉ chạy một
theme). Hash khóa tính lại một lần sau cả E1 và E2, ghi rõ từng
file thuộc E1 hay E2.

## §5 — Golden và tests.lock (sửa có kiểm soát, phạm vi ghim)

### 5.1 Golden

- **Tạo lại (byte đổi, có kiểm soát):**
  `theme_select.png`, `theme_select_dark.png`
  (kệ có masthead + folio triptych thay thẻ cũ);
  `theme_select_continue.png`,
  `theme_select_continue_dark.png` (trạng thái
  Continue nay là Bàn đọc (a)).
- **Tạo lại trên bề mặt mới (ghi rõ đổi bề mặt):**
  6 golden `puzzle_select_{owned,unowned,masterpiece}{,_dark}.png`
  — bề mặt chụp đổi từ màn chọn tranh độc lập
  sang **kệ với ngăn Animals mở** ở cùng bề mặt
  test hiện hành của từng ca (800×1000 cho các ca
  ở puzzle_select_test/masterpiece_card_test;
  bề mặt của ui2_dark_goldens_test cho 3 ca Tối).
  Trạng thái sở hữu/kiệt tác giữ đúng fixture
  hiện hành của từng ca. Đây là đổi bề mặt có
  chủ đích theo §0.5.1, không phải tạo lại thầm.
- **Mới:** `theme_select_drawer.png` (Sáng, ngăn
  Animals mở ở 390×844),
  `theme_select_drawer_dark.png` (Tối, cùng
  trạng thái), `theme_select_landscape.png`
  (Sáng, 856×384 hai cột, Bàn đọc hiện). Đặt tên
  theo tiền lệ `theme_select_continue*`.
- **Golden ngoài danh sách này đổi byte = DỪNG
  và báo issue #2** (lệ WORDS-1 §8/LAND-1 §5.2/
  UI-4 §5.2). PNG sinh từ feat thật bằng
  `--update-goldens` chạy **cả file test** (bài
  học LAND-1/UI-3.1 về cache ảnh), commit trên
  nhánh test rồi rebase nhánh feat (giữ diff
  `test/` + `tests.lock` rỗng — §8); đẩy qua
  tree-sync PC như lệ (connector không đẩy được
  PNG); hash đọc ngược đối chiếu sau khi đẩy.

### 5.2 tests.lock

Cộng mục cho 4 file test Dart mới + 3 golden mới;
cập nhật hash của: 10 golden §5.1, các file sửa
khóa §4.3. Không sửa/xóa mục nào khác. Tổng mục
sau bước: 112 + 7 = **119** (trừ khi chồng
RAMP-1/erratum UI-3.1 merge trước làm tổng nền
thay đổi — PR test ghi tổng thực tế và đối chiếu
theo diff, không theo con số này).

## §6 — Cổng máy thật

### 6.1 Giả lập (sau merge, khuôn UI-4 §6.1/LAND-1 §6)

- 5 AVD như các lượt trước (paperfox_api30,
  paperfox_test, điện thoại nhỏ 360×800, Tab A11,
  Tab S12 Ultra); APK profile +
  `--dart-define=GAME_SEED=42` build từ main chứa
  UI-5; Maestro theo nhãn semantics + `adb
  screencap`, cả hai hướng.
- **Chuẩn PASS:**
  - Kệ ở cả hai hướng × 5 thiết bị: masthead +
    Bàn đọc (khi có ván dở seed) + 5 folio hiện
    đủ, không tràn; folio đóng hiện triptych.
  - Mở/đóng từng ngăn trên giả lập: mở ngăn →
    tile hiện; mở ngăn khác → ngăn trước đóng;
    chạm tile free → mode select; chạm tile khóa
    (bản chưa mua) → Store.
  - Kịch bản Continue nối tiếp SAVE-1/UI-4: chơi
    dở (≥ 3 mảnh đặt) → `adb screencap` bàn chơi
    → force-stop → mở lại → Bàn đọc hiện đúng
    tranh + % (so nhãn semantics) → một chạm →
    `adb screencap` bàn chơi; hai ảnh đặt cạnh
    nhau trong hồ sơ: cùng mảnh ở cùng ô, cùng
    khay, cùng cỡ lưới.
  - Trạng thái (b): không bản lưu → Bàn đọc hiện
    gợi ý theme 1 vị trí 1 → một chạm →
    `ModeSelectScreen` đúng puzzle.
  - Một AVD điện thoại nhỏ với
    `adb shell settings put system font_scale 2.0`:
    kệ + một ngăn mở cả hai hướng, không tràn.
  - Nhãn folio trên máy: `adb shell uiautomator
    dump` ở trạng thái đóng và sau khi chạm mở —
    nhãn node folio bằng đúng từng byte chuỗi UI-4
    ở cả hai lần, không chứa `expanded` hay
    `collapsed`. Thuộc tính `expanded` được chứng
    minh ở UI5-T1-21 (widget) và bằng TalkBack ở
    §6.2; §6.1 không tự đọc cờ này. Hai flow
    Maestro khóa phải chạy xanh mà không sửa selector.
  - **Hai flow Maestro khóa chạy nguyên byte và
    xanh:** `persistence_restart.yaml` +
    `store_fake_purchase.yaml` (§1.5 nhóm C).
    Flow đỏ = DỪNG, báo Paul, không sửa flow.
  - Các màn còn lại không hồi quy so với hồ sơ
    LAND-1/UI-4.

### 6.2 Máy thật A23 — nghiệm thu + đo bộ nhớ (cổng phát hành, không chặn merge)

Theo ràng buộc 14 của cổng, kiểm trên A23 thật
(R58T32YKR0E) cả dọc và ngang:

- **Cold start:** mở app từ trạng thái đã
  force-stop: ghi thời gian tới khung hình kệ
  đầu tiên ổn định + ảnh chụp kệ (Sáng và Tối).
- **Cuộn nhanh + mở/đóng từng ngăn:** cuộn kệ
  hết tốc độ vài lượt; mở/đóng lần lượt cả 5
  ngăn; ghi nhận khựng rõ rệt nếu có (quan sát +
  ghi mô tả, không cổng số — không ngưỡng nào có
  nguồn cho bước này).
- **Bộ nhớ:** `adb shell dumpsys meminfo` (PSS)
  ở 3 điểm: vừa mở kệ; sau khi mở cả 5 ngăn lần
  lượt (mỗi lần một ngăn — đúng luật một ngăn
  mở); sau khi đóng hết. Ghi 3 số vào hồ sơ —
  số để Paul/người soát đọc, không đặt cổng
  PASS/FAIL bằng số (chưa có ngưỡng nguồn).
- **Ảnh 15 tranh mặt tiền + Bàn đọc:** chụp
  triptych của cả 5 folio (dọc + ngang) và Bàn
  đọc ở cả hai trạng thái — đối chiếu focal
  §2.8.4: trọng tâm tranh (đầu con vật, đỉnh
  tháp…) không bị cắt; ảnh là tiêu chí nghiệm
  thu của dữ kiện focal.
- **Nghiệm thu của Paul:** kệ mới ở cả hai
  theme, cả hai hướng; TalkBack thủ công: đọc
  đúng nhãn folio nguyên dạng UI-4, và TalkBack
  tự thông báo trạng thái mở/đóng của ngăn từ
  thuộc tính semantics `expanded` (không phải
  chữ trong nhãn), đổi đúng sau mỗi chạm; Bàn
  đọc, dòng lưu trữ (rubric §5.3). Nhận xét của
  Paul là chốt cuối cho phần nhìn như lệ
  UI-3/UI-4.
- Sau phiên: khôi phục A23 về bản app gốc (cài
  lại base.apk đã sao lưu, kiểm sha256 khớp —
  lệ các phiên UI-3.1).

## §7 — Phạm vi file theo PR + nhánh cổng UI-5

Paul là code owner duy nhất; lời duyệt tính cho
đúng head lúc đăng (lệ đứng yên).

| PR | Đường chạm chính | Paul duyệt gì |
|---|---|---|
| Contract | `harness/contracts/UI-5.md` (file này), `harness/progress.md` | §0.1–§0.5 (gồm bảng chữ §0.2, bảng nhãn §0.3, mô hình mua §0.4 và 9 điểm tự quyết §0.5) |
| Test | 4 file test mới §4.1; sửa khóa §4.3 (16 file §1.5 + pipeline + tối đa 3 ca ở 2 file theme_select); golden §5 qua tree-sync PC; `harness/tests.lock` | Danh sách đỏ kỳ vọng §4.2 + phạm vi sửa khóa §4.3 + phạm vi golden §5 |
| Feat | `lib/features/theme_select/theme_select_screen.dart` (masthead/Bàn đọc/folio/ngăn/hai cột), `lib/features/theme_select/theme_progress.dart` (trường view model mới + `computeSuggestedPrint` + provider Suggested + trường `freeCount`), `lib/features/theme_select/shelf_layout.dart` (MỚI — `shelfDecodeWidth` + `shelfTextScaleRatio` + hằng `shelfLockVeilAlpha` = 0.75), `lib/features/puzzle_select/puzzle_select_screen.dart` (trích `PuzzleTile`, xóa lớp màn), file khai báo lớp `JigsawEmptyScreen` (chỉ xóa lớp/file theo điều kiện grep §0.5.1; đường dẫn và kết quả grep ghi trong mô tả PR feat; không sửa nội dung nếu giữ), `lib/services/asset_loader.dart` (`focal` + `creationYearText`), `lib/app.dart` (bỏ route chọn tranh + `_openTheme`; handler tile từ kệ; đồng bộ `openThemeId`; cấp `freeCount` cho provider theme), `content/manifest.json` (chỉ cộng khóa `focal`, §2.8.4), `content_pipeline/manifest.schema.json` (khóa `focal`); `tool/check_e_step.sh` nhánh UI-5 (dưới đây) + `tool/evaluate.sh` một dòng, `.github/workflows/ci.yml` đúng một dòng (chép nguyên dòng UI-4 tại main `12944b8a`, chỉ thay chuỗi `UI-4` → `UI-5`; contract dán nguyên văn dòng này vào đây trước khi Paul duyệt — phòng không xác minh được dạng dòng từ gói), `harness/MUSE_STEPS.md`, `harness/progress.md` | Nội dung feat đúng contract + §0 đã chốt; một dòng ci.yml UI-5 áp qua Chrome trên nhánh feat theo luật 13/12/2026 (phòng tự dán, đọc lại hash khớp byte) |

Dòng ci.yml nguyên văn (chép từ dòng UI-4 tại
`.github/workflows/ci.yml` của main `12944b8a`,
dòng 116, chỉ thay `UI-4` → `UI-5`):

```
          bash tool/check_e_step.sh UI-5
```

Không PR nào của bước này sửa
`.github/CODEOWNERS`, `harness/ux_rubric.md`,
`harness/thresholds.yaml`, `lib/engine/**`,
`config/`, `.maestro/`, DAO/DB,
`lib/features/completion/**` (chỉ **đọc** hàm
`completionUsesTwoColumns` qua import — §0.5.7),
`lib/data/**`.

Điều kiện tiên quyết (cùng nội dung §0.1 và §1.7):
erratum UI-3.1 (khai báo `completionUsesTwoColumns`
theo §2.1 khoản (2) của erratum) đã merge vào main
trước khi mở PR **feat** UI-5; mô tả PR feat ghi SHA
commit merge đó cùng file:dòng khai báo hàm. PR test
UI-5 không phụ thuộc điều kiện này (ca dùng hàm nằm
trong danh sách đỏ §4.2). Nếu erratum chưa merge thì
PR feat chờ — feat UI-5 không tự khai báo hàm, không
chạm `lib/features/completion/**`.

**Nhánh `check_e_step.sh UI-5`** (feat cài đúng
định nghĩa này, không tự nới — cùng khuôn nhánh
UI-4):

- File phải tồn tại:
  `lib/features/theme_select/theme_select_screen.dart`,
  `lib/features/theme_select/theme_progress.dart`,
  `lib/features/theme_select/shelf_layout.dart`,
  4 file test mới §4.1, và mọi golden nêu tên ở
  §5.1.
- Không test bị skip trong 4 file test mới (grep
  `skip:`/`@Skip(`/`markTestSkipped(` như lệ);
  không `pytest.mark.skip`/`pytest.skip(`/
  `xfail` trong thân hai ca UI5-T2-01/02.
- Mọi ID `UI5-T1-01`..`UI5-T1-31` có mặt đúng một
  lần trong đúng file §4.1 của chúng (đếm theo
  khai báo ca test như lệ SAVE-1 §8); không ID
  `UI5-T1-*` nào xuất hiện ở file khác dưới
  `test/`; `UI5-T2-01`/`UI5-T2-02` có mặt trong
  `content_pipeline/tests/test_validate_manifest.py`.
- `PuzzleSelectScreen` không còn xuất hiện trong
  `lib/` (grep đếm = 0) — thay hẳn đã thi hành;
  `completionUsesTwoColumns` được **gọi** trong
  `lib/features/theme_select/` (grep ≥ 1) và
  biểu thức `height < 480` không xuất hiện trong
  `lib/features/theme_select/` (grep = 0 — cấm
  sao chép điều kiện, Q6.1).
- Cấm `Color(0x`/`Colors.` trong `lib/features/`
  (cổng UI-1 giữ nguyên); cấm
  `BackdropFilter|ImageFilter|MaskFilter.blur|ShaderMask|FragmentShader`
  trong `lib/features/theme_select/`; cấm số cứng
  khớp mẫu `\b(125|25)\b` trong
  `lib/features/theme_select/theme_select_screen.dart`,
  `theme_progress.dart` và `shelf_layout.dart` (X3
  — trừ trong comment
  dẫn contract, mẫu grep loại dòng comment như
  các nhánh cổng trước vẫn áp).
- `harness/tests.lock` có mục cho 4 file test
  mới và từng golden §5.1.
- Không giá cứng trong `lib/` (cổng đứng yên).
- Validator manifest chạy sạch (0 error) trong
  cổng này (dữ kiện focal đã vào — §2.8).
- Xanh thì in đúng `check_e_step: OK for UI-5`.
- [ ] §4.3-E1 thi hành đủ: grep `PuzzleSelectScreen` trong `lib/`
  và `test/` = 0 dòng; mutant M-E1 đỏ ở mọi assert Nhóm A và mọi
  assert thay thế ở B2/B3; bảng Cũ → Mới và hash cũ → mới của
  mọi file E1 có trong progress.md.
- [ ] §4.3-E2 thi hành đủ: đĩa ô khóa dùng token `ink`, icon dùng
  token `surface` ở cả hai theme; T1-14 xanh với 8 số tương phản
  máy đo ghi trong progress.md; các mutant bắt buộc đỏ, mutant
  tương đương ghi "tương đương, loại".

## §8 — Điều kiện merge / xong bước

Theo luồng merge của dự án tại thời điểm chạy
chồng (ba khóa khi ủy quyền còn hiệu lực: Opus
OK trên đúng head, Paul duyệt code owner trên
đúng head, CI 5/5 trên head đó):

- CI 5/5 trên PR feat và trên main sau merge;
  `check_e_step.sh UI-5` OK; `verify_tests_lock`
  OK; validator manifest 0 error; pytest
  pipeline xanh.
- **Diff `test/` + `tests.lock` giữa nhánh test
  (head đã được Opus OK) và nhánh feat rỗng tuyệt
  đối** (lệ chồng UI-1..UI-4); PR test đã đăng
  danh sách đỏ thực tế khớp §4.2.
- **Golden ngoài §5.1 đổi byte thì DỪNG và báo
  issue #2.**
- Toàn suite tại máy xanh (số ca ghi trong PR);
  hai flow Maestro khóa xanh không sửa (§6.1).
- Điều kiện merge dừng ở các mục trên. Điều kiện
  XONG BƯỚC (sau merge): bước 9 trên main PASS;
  §6.1 giả lập đạt chuẩn PASS và có hồ sơ, hai
  flow `.maestro/` có sha256 khớp main
  `12944b8a`; §6.1 FAIL thì mở issue hồi quy,
  không coi bước xong. §6.2 là cổng phát hành,
  không chặn merge lẫn xong bước.
- Hàng đợi `harness/MUSE_STEPS.md` cập nhật:
  UI-5 xong → kế tiếp **SOUND-1**; mode select
  §0.5(b) và trần cache §0.5(c) của WORDS-1 giữ
  nguyên vị trí.

## §9 — Ghi nhận

### 9.1 Kiểm xung đột với điểm ghim của các bước trước

- UI-4 §2.1 (đích Continue + một chạm): giữ
  nguyên — Bàn đọc (a) là bề mặt mới cho cùng
  đích/cùng đường chạm; `computeContinueCard`
  không đổi luật (chỉ cộng trường tùy chọn vào
  view model).
- UI-4 §2.2 (D4 trên thẻ theme): giữ nguyên
  widget trên folio (§0.5.3) — không mâu thuẫn:
  UI-4 ghim D4 "trên thẻ theme"; folio là hậu duệ
  của thẻ theme.
- UI-4 §2.3/§2.4 (tile + solvedAts): tile được
  trích nguyên trạng; dữ kiện tile không đổi.
- UI-3.1 §0.7 ("không cộng dấu masterpiece lên
  thẻ theme ở Shelf"): dòng kiệt tác §2.3 là
  **dòng chữ + pill theo đúng ngoại lệ đã có của
  tile**, không phải dấu cộng thêm lên thẻ —
  điểm này phòng đọc là tương thích (UI-3.1 §0.7
  cấm cộng *dấu* lên thẻ theme trong bối cảnh
  nhận diện masterpiece của UI-3.1; dòng C7/C8
  là một phần của thiết kế Hướng 3 do Paul chốt
  sau UI-3.1). Ghi rõ để Opus soát contract phán
  lại nếu đọc khác.
- SAVE-1 (bản lưu/%/xóa khi solved): không đổi.
- RAMP-1 (mặc định cỡ lưới theo vị trí): kệ
  không đọc cỡ lưới; đường vào mode select giữ
  nguyên nên mặc định ramp áp như RAMP-1 ghim.

### 9.2 Nợ và việc không thuộc bước này

- Trần `imageCache` + evict (WORDS-1 §0.5(c)):
  giữ nguyên hàng đợi — §2.6 giảm decode theo ô
  nhưng không đặt trần cache.
- Focal cho các tranh ngoài 15 tranh mặt tiền:
  mặc định tâm cho tới khi phòng nội dung bổ
  sung dữ kiện (Q2.3 — rủi ro đã chấp nhận tại
  cổng).
- Nợ test chạm đúp thẻ Continue của UI-4: Bàn
  đọc (a) kế thừa cùng callback/guard
  `_navInFlight` ở shell; nợ ghi sổ cũ giữ
  nguyên, không thuộc bước này.

### 9.3 Chưa có nguồn — cấm tự điền

1. Số đo hình thức chi tiết của folio/Bàn đọc
   ngoài các số Carbon/cổng đã cho (cao triptych
   132 dp, tỉ lệ ô 35/35/30, kẻ 4 dp, gờ lệch
   3 dp, crop Bàn đọc 16:10, masthead ngang tối
   thiểu 52 dp, tỉ lệ cột 38/62): bo góc, độ dày
   viền passepartout (Carbon nói 12 dp ở bản
   phác — phòng ghi nhận là số phác, golden khóa
   hình thức cuối), khoảng cách giữa các khối —
   feat chọn trong khuôn token, golden + §6.2
   khóa lại; contract không bịa thêm số.
2. Thời lượng/hiệu ứng động của mở/đóng ngăn
   ("khép êm" của Carbon): không nguồn số —
   feat hoặc không animate, hoặc animate bằng
   thời lượng mặc định của framework; không
   ghim số ở contract này.
3. Ngưỡng PASS bằng số cho cold start/bộ nhớ ở
   §6.2: không nguồn — chỉ ghi số đo (theo đúng
   cách cổng ràng buộc 14 mô tả việc kiểm).

### 9.4 Hồ sơ lý do (5 trường, rubric §5.2(c))

- **Quyết định:** màn đầu thành "Bàn đọc & Tủ
  lưu trữ": masthead lưu trữ + Bàn đọc (ván dở
  hoặc gợi ý) + 5 folio triptych mở ngăn
  accordion chứa toàn bộ lưới tile của theme
  ngay tại kệ; màn chọn tranh riêng bị thay hẳn.
- **Lý do:** Paul nghiệm thu sideload và chê kệ
  UI-4 đơn điệu ("mỗi 5 chủ đề v thôi hả",
  17:57 AEDT 14/12/2026) vì thẻ theme chỉ có chữ
  — `ThemeViewModel` không mang ảnh bìa. Carbon
  phản biện hai hướng nháp của phòng (Hero vỡ ở
  ngang + đẩy Continue xuống; Album lạm phát
  vàng + vỡ chữ 200%) và đề xuất Hướng 3; Paul
  chốt Hướng 3 + 3 tinh chỉnh; cổng Opus ghim
  các luật còn mở và bắt 5 điểm xuyên suốt
  (X1–X5) trước khi viết contract.
- **Nguyên tắc tâm lý theo số** (rubric §5.2):
  **P2 — Flow bất biến** (Bàn đọc đưa ván dở lên
  vị trí số 1 kèm ảnh lớn; tiến độ tổng + từng
  theme luôn nhìn thấy); **P6 — Khớp kỳ vọng**
  (màn đầu là phòng lưu trữ bản in như lời hứa
  của listing; gợi ý không bao giờ là tranh
  khóa); **P7 — Công thái học** (vùng chạm ≥ 48
  dp, chữ 200% ở mọi bề mặt cổng, một ngăn mở
  duy nhất để người lớn tuổi không lạc trong
  cuộn dài, trạng thái mở/đóng của ngăn báo cho
  TalkBack qua thuộc tính semantics `expanded`,
  nhãn folio giữ nguyên dạng UI-4).
- **Nhịp phiên:** nhịp 1 (0–30 giây): mở app
  thấy ngay tranh đang dở + một chạm chơi tiếp;
  người mới thấy ngay một tranh lớn để bắt đầu.
- **Phương án đã loại:** Hướng 1 Hero và Hướng
  2 Album của phòng (Carbon phản biện, Paul
  không chọn); Hướng 4 (tab mục lục — giấu nội
  dung sau thao tác chuyển thẻ) và Hướng 5 (giá
  trưng bày + sổ chữ — duyệt tranh bằng chữ)
  của Carbon vòng 2 (chính Carbon xếp dưới
  Hướng 3, Paul không chọn); giữ màn chọn tranh
  làm route riêng song song với ngăn (mâu thuẫn
  OP thay hẳn của Paul); "Full Edition" (§0.5.4).

### 9.5 Sự kiện đã kiểm chứng (sự kiện → nguồn)

1. Paul chốt Hướng 3 + 3 tinh chỉnh (18:23 AEDT
   14/12/2026) và OP thay hẳn (18:29 AEDT
   14/12/2026) →
   `~/workspace/puzze-game/shelf-carbon-2026-12-14/paul-decision.md`.
2. Verdict cổng thiết kế UI-5 (X1–X5, Q1–Q8, 14
   ràng buộc) →
   `~/workspace/puzze-game/api-review-shelf-gate/verdict-1.md`.
3. Toàn văn Hướng 3 + 3 tinh chỉnh →
   `shelf-carbon-2026-12-14/carbon-verdict.md`
   Phần 2; `carbon-verdict-2.md` Phần 2.
4. Mô hình mua: một gói `level1_pack`/entitlement
   `level1`; Store bán một thẻ "Level 1 Pack" →
   `lib/services/store_config.dart:17–23`;
   `lib/features/store/store_screen.dart:186–195`.
5. Predicate truy cập + freeCount từ config →
   `lib/services/accessible_puzzles.dart:25–45`;
   `config/game_config.json:10`.
6. Luật Continue hiện hành + view model + provider
   → `lib/features/theme_select/theme_progress.dart:195–344`;
   contract UI-4 §2.1.
7. Dữ kiện tile (locked/solved/%/solvedAt) →
   `lib/features/puzzle_select/puzzle_progress.dart:49–200`;
   widget tile + nhãn →
   `lib/features/puzzle_select/puzzle_select_screen.dart`
   (`_PuzzleCard`, nhãn tại :163–194 theo đánh số
   UI-4 §1.3 — đọc lại tại main `12944b8a`).
8. Mọi lối vào màn chọn tranh + handler hoàn
   thành → `lib/app.dart:278–331` (home),
   `:340–433` (`_openContinue`), `:447–460`
   (`_openStore`), `:466–535` (`_openTheme`),
   `:549–633` (`_openPuzzle`), `:858/:959`
   (hai handler hoàn thành);
   `lib/features/completion/completion_screen.dart:503–506`
   (Back to themes popUntil).
9. Nhãn thẻ theme hiện hành →
   `lib/features/theme_select/theme_select_screen.dart`
   (`_ThemeCard._label`); thẻ Continue UI-4 cùng
   file (`_ContinueCard`).
10. Gate Level 2 khi chưa mua luôn đóng →
    `theme_progress.dart:139–144` +
    `lib/engine/progress/gate.dart:24`
    (`totalOwned == 0` → false).
11. `completionUsesTwoColumns` ghim ở contract
    erratum UI-3.1 §2.1 khoản (2) (chữ ký + nơi
    khai báo + điều kiện), chưa có trong code
    tại main `12944b8a` (grep `lib/` = 0 kết
    quả); tiền lệ `wordPlayUsesTwoColumns` →
    `lib/features/word_play/word_play_layout.dart:26`.
12. Không tiền lệ đo tỉ lệ chữ trong `lib/`
    (grep `textScalerOf|scale(14|fontScale` = 0
    kết quả ngoài `noScaling`) → ngưỡng 1.4 của
    cổng Q5 áp thẳng.
13. `SemanticsProperties.expanded` tồn tại
    trong Flutter SDK của dự án →
    `~/workspace/tools/flutter/packages/flutter/lib/src/semantics/semantics.dart:1868`.
14. 16 file test khóa đụng `PuzzleSelectScreen`
    + phân loại → grep tại main `12944b8a`
    (bảng §1.5); tests.lock = 112 mục tại cùng
    main.
15. Manifest 125 bản ghi; schema
    `additionalProperties: false`; tiền lệ
    trường tùy chọn `masterpiece` →
    `content/manifest.json`;
    `content_pipeline/manifest.schema.json`;
    `lib/services/asset_loader.dart:167–177`.
16. Flow Maestro khóa và các nhãn chúng assert →
    `.maestro/persistence_restart.yaml`,
    `.maestro/store_fake_purchase.yaml`.

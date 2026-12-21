# Contract SHELF-VIS-1 — Kệ không scam: chưa mua dim 40% + khoá, masterpiece đen + "?"; nhãn app "PaperFox"

**Trạng thái: OPUS API ĐÃ SOÁT 19/12/2026 — CHỈNH 10 mục (15 neo), ĐÃ ÁP ĐỦ nguyên văn, kiểm cơ học từng neo đúng 1 lần (Opus tuyên trước áp đủ là OK, không soát delta) — CHỜ PAUL DUYỆT §0.** Chưa có comment §0 của chính Paul trên đúng head PR contract thì không viết PR test/feat (AGENT-BRIEF §12.6). Paul bấm chọn trong chat 13:26:56 AEDT 19/12/2026: "Duyệt SHELF-VIS dim 40% + nhãn PaperFox" — duyệt hướng, **không thay** comment §0. Câu bấm đó tường minh đúng hai điểm (dim 40%, nhãn PaperFox); mọi điểm còn lại trong §0 dưới đây là **đề xuất của phòng** đưa vào §0 để Paul duyệt toàn văn, không ghi là anh đã nói.

Nguồn: thiết kế Paul chốt 15–16/12 (masterpiece đen + "?" 22:03 15/12; mô hình dim + khoá và nguyên tắc 23:36–23:40 16/12); luật light/dark 15/12; hồ sơ cổng 17/12 (composite thật 4 tranh cực trị trong 125 thumb Level 1, mock light/dark tranh thật, dải 30/40/50%); tờ trình + mock bổ sung sáng 19/12. **Main nền đã kiểm remote 19/12: `b82add881cc2862d6bd14ef8c3fc3220d15b868f`.** Mọi số dòng dưới đây đọc trực tiếp từ main này qua connector (không chép audit cũ). Song song: #183 INSET-1 (draft, Completion + ModeSelect, không đụng kệ/nhãn), #181 NO-ANALYTICS-1 feat (draft, **có sửa `lib/app.dart` và `AndroidManifest.xml`** — hai trong ba chỗ nhãn; xem §7.3 thứ tự), PLAY-1 (màn chơi, không đụng kệ/nhãn theo contract đã merge #177/#180).

**Vì sao nhãn app nằm trong contract này:** tờ trình sáng 19/12 từng đề xuất tách để khỏi phình phạm vi. Paul sau đó bấm duyệt hai việc trong một câu; nhãn là 3 chuỗi tĩnh, không chung logic với kệ, có mục riêng (§2.5), test riêng (§4 mục 13), cổng riêng — gộp cho Paul **một PR, một §0, dán một lần**, và hai việc cùng là điều kiện production. Nếu một nửa bị chặn (vd #181 chưa merge làm xung đột nhãn), §8 cho phép tách feat nhãn ra mà không mở lại §0.

## §0 — Quyết định trình Paul

### 0.1 Đã chốt trước (không mở lại)

1. Đã mua → tranh bìa/tile rõ 100%. Chưa mua/khoá mua → tranh để như bình thường, chỉ dim nhẹ vẫn nhận ra tranh + ổ khoá đè trên; bấm tile khoá mở Store. Free/mở được chưa giải → rõ, không mờ (suy từ câu 23:40 "nhìn app như là mua rồi"; hệ quả bỏ dim 0.45 UI-4 khỏi mọi tile chưa giải là erratum do phòng kê, Paul duyệt tường minh qua câu §0 (1)). Masterpiece chưa giải → đen thui + "?", ngoại lệ nghi lễ. (Paul 15–16/12.)
2. Nguyên văn Paul 23:40 16/12: "nhìn app như là mua rồi vậy nhưng chỉ là hình mờ có hình ổ khoá thôi, chứ che hết v nhìn như app scam". Cấm che hết tranh thường; người chơi thấy rõ mình sắp mua gì. Đây là đối trọng có chủ ý với tiêu chí che cũ (tương phản ≤ ~2:1) — contract này theo phán 16/12.
3. Áp cả triptych lẫn tile, cả light lẫn dark; test **đo kết quả nhìn thấy** (pixel) cả hai mode, không chỉ cơ chế (Paul 15/12).
4. **Dim 40%** và **nhãn app "PaperFox"** (Paul bấm chọn 19/12, câu ở đầu file). Tên trên Play Store vẫn "PaperFox Jigsaw Puzzles" — nhãn launcher và tên listing là hai trường riêng, không mất chữ khoá ASO nào.

### 0.2 Đề xuất của phòng — Paul duyệt bằng chính §0 này (chưa phải lời anh)

5. **Đĩa khoá kem 36dp ở giữa tranh, viền mực 1.5dp, icon mực 20dp** (§2.1), cả ô triptych khoá lẫn tile khoá — thay icon trần góc phải của tile hiện tại (dễ chìm vào cành cây/trời sáng; mock bổ sung 19/12). Đánh đổi nói thẳng: đĩa che một chấm 36dp giữa tranh chưa mua. Viền bắt buộc: kem trần trên tranh trắng-đã-dim chỉ 2.43:1, viền mực 5.63:1.
6. **Bấm folio vẫn mở ngăn như cũ** — ô 3 triptych không thành nút Store riêng. Người chơi thấy toàn ngăn (gồm 2 tranh free) trước khi gặp giá; không vùng chạm lồng nhau, không phá accessibility UI-5. Đánh đổi: chậm hơn một chạm tới giá.
7. **Giấu tên masterpiece chưa giải:** tile in "24. Masterpiece", TalkBack không đọc tên thật; giải xong tên trở lại. Tiền lệ folio đã giấu ("Includes 1 Masterpiece").
8. **Masterpiece chưa mua: đen + "?" thuần, không khoá nhỏ.** Semantics vẫn đọc "locked", bấm vẫn ra Store. Hệ quả nói thẳng: người chưa mua bấm ô "?" sẽ ra Store mà hình không báo trước — phòng vẫn đề xuất vì tile thường quanh nó đều có khoá, ngữ cảnh đã rõ, và khoá nhỏ sẽ lộ trạng thái mua trên ô nghi lễ.
9. **Hai chỗ rò masterpiece phòng tìm thấy khi kiểm code main 19/12 (tờ trình chưa có):** (a) **Suggested Print** hiện chọn tranh Level-1 mở được chưa giải đầu tiên (`theme_progress.dart:497-515`) — khi 23 tranh trước đã giải, nó sẽ bày masterpiece rõ mặt + tên thật trên Desk, phá đen + "?". Đề xuất: Suggested **không bao giờ chọn masterpiece** (nhảy sang tranh thường kế tiếp; hết ứng viên thì không có Desk). (b) **Continue** giữ nguyên kể cả masterpiece đang dở: người chơi đã tự vào chơi và đã thấy tranh trong màn chơi, giấu ở đây chỉ làm khó nhận ra ván dở của chính mình. Tile masterpiece đang dở vẫn đen + "?" kèm huy hiệu %.
10. **Trước production:** không phát hành production khi kệ còn che hết ở light / lộ ở dark và nhãn máy còn "Game Puzzle". Bản tester không bị chặn.

## §1 — Hiện trạng code thật (main `b82add88`)

### 1.1 Hai lớp che lật theo mode — gốc lỗi

- **Triptych** `lib/features/theme_select/theme_select_screen.dart:1577-1597` (`_CoverCell`): `tokens.surface.withValues(alpha: shelfLockVeilAlpha)` với `shelfLockVeilAlpha = 0.75` (`shelf_layout.dart:14`), cộng đĩa 36dp giữa ô màu `tokens.ink`, icon khoá 20dp màu `tokens.surface`. `surface` là `#FAF5EA` light / `#241C14` dark (`paper_fox_tokens.dart:129,159`) nên cùng alpha cho hai kết quả ngược nhau: light = sương mù giấy (đo hồ sơ: bão hoà còn 0.20–0.57×, cực trị đen/trắng 1.86:1 — che hết, đúng thứ Paul cấm), dark = bóng râm, tranh còn rõ (rò dark mode Paul bắt trên A23 15/12).
- **Tile** `lib/features/puzzle_select/puzzle_tile.dart:273-280`: `if (!card.solved)` phủ `tokens.surface` alpha 0.45 — dim theo *chưa giải*, không theo *khoá*: tile free/đã mua chưa giải trông như bị khoá; tile khoá đã giải thì không dim. Khoá hiện là icon trần `Icons.lock` góc trên phải (`puzzle_tile.dart:316-321`, cỡ mặc định, không đĩa); thứ tự dấu hiệu hiện tại: khoá > mộc PF (đã giải) > huy hiệu % (đang dở), cùng góc.
- **Masterpiece chưa giải chưa được che:** tile vẽ `AdaptiveThumbImage` thật (`puzzle_tile.dart:263-267`), pill "Masterpiece" + viền vàng 2dp, in "24. <tên thật>" (`:368`), semantics có tên thật (`_label`, `:205-214`: `'Puzzle {n}, {title}, masterpiece'` + `, locked`/`, solved`/`, in progress, {p} percent`).
- Test lọt vì UI5-T1-14 (`shelf_folio_test.dart:920-…`, `_isVeil` `:464-472`) assert cơ chế — đúng token `surface`, đúng alpha hằng số, tương phản đĩa — không assert tranh sau veil còn nhận ra được hay hai mode có giống nhau không; golden dark khoá luôn ảnh lỗi. Bài học: cơ chế xanh ≠ kết quả nhìn thấy.
- Bài học entitlement 16/12: trên A23 của Paul veil light "không chạy" vì máy đã có entitlement Level 1 → `locked=false`, app đúng đặc tả cho máy đã mua. Hệ quả nghiệm thu §6: kiểm entitlement trước mọi chẩn đoán.

### 1.2 Logic khoá/mở (không đổi trong bước này)

- Một vị từ duy nhất: `accessiblePuzzleIds(themeAssets, ownsBasePack, freeCount)`. Tile: `puzzle_progress.dart:83,127` (`locked: !accessible.contains(asset.id)`). Triptych: `theme_progress.dart:203-222` — 3 bản ghi Level-1 đầu theo manifest, `locked` từ cùng lời gọi; **masterpiece vị trí 24 không bao giờ vào triptych**. Bấm tile: `app.dart:1155-1202` `_openPuzzleFromShelf` hỏi entitlement lúc bấm (không tin hiển thị), không mở được → `_openStore`, quay lại ngăn vẫn mở (E7). Triptych không có vùng chạm riêng: cả đầu folio là một `Semantics` + `GestureDetector` mở ngăn (`theme_select_screen.dart:1389-…`, nhãn `'{theme} theme'` + `, {n} solved` + `, locked` khi `nextLevelLocked`).
- **Khoá cổng level là dấu hiệu khác, giữ nguyên:** icon `Icons.lock` màu `tokens.ink` góc trên phải folio đóng khi `nextLevelLocked` (`theme_select_screen.dart:1508-1518`; gate `theme_progress.dart:243`). Bước này không đổi nó, không đổi nhãn folio.
- Continue chỉ lấy save trong tập mở được (`theme_progress.dart:396`), Suggested chỉ tranh mở được chưa giải (`:504-505`) — cả hai không bao giờ khoá mua, nhưng **cả hai có thể là masterpiece chưa giải** (§0.2 mục 9; Desk vẽ thumb + tên + plate line tác giả/năm, `theme_select_screen.dart:786-819`).
- Dòng masterpiece trên folio đã đúng nghi lễ: chưa giải "Includes 1 Masterpiece", giải xong mới in tên (`theme_select_screen.dart:1604-1660`) — không đụng.

### 1.3 Nhãn app — đúng 3 chỗ, đã kiểm lại trên main này

1. `android/app/src/main/AndroidManifest.xml:18` — `android:label="Game Puzzle"` (launcher, Settings, TalkBack). Không `strings.xml`/`app_name` (liệt kê `res/` trên main: chỉ drawable/mipmap/values), không shortcut, không `android:label` thứ hai trong manifest.
2. `lib/app.dart:704` — `MaterialApp(title: 'Game Puzzle')` (tên màn đa nhiệm/recents).
3. `ios/Runner/Info.plist:7-8` — `CFBundleDisplayName = Game Puzzle`; `CFBundleName = game_puzzle` (`:15-16`) giữ nguyên.
- `tool/check_e_step.sh` trên main: 0 lần xuất hiện "Game Puzzle", không cổng nào đọc `android:label` (các nhánh chạm manifest là S4-01 analytics/AD_ID, allowBackup, SNAP-1 VIBRATE). `harness/tests.lock`: 0. **Giới hạn bằng chứng nói thẳng:** tìm kiếm code toàn cây qua connector trả `incomplete_results` ngày 19/12 nên khẳng định "không test khoá nào ghim chuỗi" của tờ trình (grep cây crop1-feat `4ac5b59`) **chưa kiểm lại được toàn cây trên main này**; §4 mục 13 bắt grep toàn cây ở vòng test và kê khai mọi chỗ tìm thấy trước khi sửa — thấy chỗ thứ tư thì dừng kê khai (§8), không tự sửa ké.
- **Tuyệt đối không đụng:** package `com.paperfox.game_puzzle`, file dữ liệu `game_puzzle.sqlite` (đổi là mất tiến độ), tên package Dart `game_puzzle`, `CFBundleName`.

### 1.4 Song song và blast radius đã rà

#183 INSET-1: Completion + ModeSelect, không file chung với bước này. PLAY-1 (#177/#180): màn chơi/khay, không kệ. #181 NO-ANALYTICS-1: sửa `lib/app.dart` (gỡ analytics) và `AndroidManifest.xml` (gỡ meta-data) — xung đột chữ có thể xảy ra ở hai file nhãn, không xung đột logic (§7.3). `app.dart:1014` scrim đen 0.45 là bề mặt khác (menu), không đụng.

## §2 — Đặc tả hiển thị

### 2.1 Tranh khoá mua (triptych + tile) — một lớp, giống hệt hai mode

- Bỏ hẳn veil/dim màu `surface`. Một lớp phủ duy nhất trên tranh: **đen ấm `#140F0A`, alpha 0.40, giống hệt nhau light/dark, không phân nhánh brightness, không đọc token theo mode**. Lý do đen ấm: lớp giấy sáng giết bão hoà và lật theo mode (gốc lỗi §1.1); lớp đen hạ sáng nhưng giữ hue/bão hoà, bất biến mode theo cấu trúc. Số đo 40% (composite thật, hồ sơ 17/12): trắng tuyệt đối xuống sRGB ~161/159/157 (R/G/B), tương phản nội tại 4 tranh cực trị còn 1.71–4.92:1, bão hoà 0.98–1.14×, meanL còn 0.35–0.60× gốc, cực trị đen/trắng sau dim 7.67:1. 30% hơi nhẹ (trắng 184), 50% tranh tối nhất p98 L 0.030 ≈ card dark 0.0239 (chìm ở dark) — 40% là điểm Paul đã chọn và là điểm giữa có biên.
- **Đĩa khoá:** tròn **36dp** ở **tâm hộp tranh**, mặt kem **`#FAF5EA`**, viền mực **`#2E2620` 1.5dp**, `Icons.lock` màu **`#2E2620` 20dp** ở tâm đĩa. Bốn giá trị này cố định, giống hệt hai mode (không lấy `tokens.disc`/`tokens.ink` — hai token đó đổi theo mode: disc dark là `#241C14`, ink dark là `#F1E6CF`). Tương phản đo hồ sơ: viền trên tranh trắng-đã-dim 5.63:1, mặt kem trên tranh đen-đã-dim 18.6:1, icon/mặt 13.66:1.
- Đĩa là dấu hiệu thị giác, **không phải nút**: không gesture riêng, không node semantics riêng (`ExcludeSemantics` như dấu hiệu hiện tại). Vùng chạm là toàn tile / toàn đầu folio như cũ.
- Không filter/blur/shader (UI-4 §8 vẫn đứng). Không đổi crop/focal, bo góc 12, viền tile (`edge` 1dp chưa giải thường, vàng 2dp masterpiece, đã giải thường không viền), nhãn số/tên dưới tranh (trừ §2.2), ngày hoàn thành, huy hiệu %/mộc PF ngoài ma trận §3.
- Khoá cổng level trên folio (§1.2) giữ nguyên từng pixel: nó nói "level sau chưa mở", không phải "tranh này chưa mua".

### 2.2 Masterpiece chưa giải (tile)

- Hộp tranh là nền đặc **`#050505`** (giống hệt hai mode) + **"?" Fraunces 600 màu `#FAF5EA`** ở tâm (tương phản 18.74:1). Cỡ chữ "?" = **0.52 × chiều cao hộp tranh**, đo bằng `LayoutBuilder` trên chính hộp tranh, `textScaler: TextScaler.noScaling` (dấu hiệu nghi lễ, không phải chữ đọc — chữ lớn của hệ thống không được làm "?" tràn hộp; nhãn dưới tile vẫn scale như cũ). Font family lấy từ slot display hiện có (`titleLarge?.fontFamily`, tiền lệ `puzzle_tile.dart:375-377`), không viết cứng tên font mới.
- **Không decode thumb:** không `AdaptiveThumbImage`/`Image` của tranh trong cây widget tile này — che bằng cách không vẽ, không vẽ rồi phủ.
- Pill "Masterpiece" + viền vàng giữ như app thật (viền vàng trên đen 5.32:1 light / 10.47:1 dark — hai token vàng theo mode giữ nguyên, đây là viền thẻ, không phải lớp che). Đang dở: huy hiệu % góc trên phải giữ như cũ. Không đĩa khoá, không khoá nhỏ (§0.2 mục 8).
- Tên: nhãn in **"24. Masterpiece"** (tổng quát: `'{position}. Masterpiece'`); semantics **bỏ tên thật**: `'Puzzle {n}, masterpiece'` + hậu tố trạng thái như cũ (`, locked` / `, in progress, {p} percent`). Tên thật không xuất hiện trong nhãn in, semantics hay tooltip của tile chưa giải. Giải xong: tên thật trở lại cả hai chỗ, đúng chuỗi hiện tại.

### 2.3 Desk (Continue / Suggested)

- Suggested không bao giờ là masterpiece: `computeSuggestedPrint` bỏ qua bản ghi `masterpiece` (§0.2 mục 9a). Hết ứng viên thường → null → không Desk, như hôm nay khi hết ứng viên.
- Continue giữ nguyên hoàn toàn, kể cả masterpiece đang dở (thumb, tên, plate line, pill/viền vàng — UI5-T1-10 sống nguyên).
- Cả hai vẫn chỉ từ tập mở được: không dim, không khoá, không đổi nhãn semantics.

### 2.4 Hằng số và vị trí code

- Hằng số màu/alpha/cỡ mới là `static const` trong `lib/theme/paper_fox_tokens.dart` (tiền lệ `hintOuter`…`:188-193`; cổng raw-colour cấm `Color(0x` trong `lib/features/`). Contract khoá **giá trị và tính bất biến mode**, không khoá tên biến; tên ghim ở PR test và test đọc hằng số production, không chép literal (tiền lệ UI5-T1-14) — trừ ca pixel §4, nơi dải số là đặc tả nhìn thấy và phải viết bằng số.
- Xoá `shelfLockVeilAlpha` (`shelf_layout.dart:14`) và mọi đường veil/dim `surface` của kệ; không hằng số chết, không comment sót nói veil cũ còn sống.
- Một widget đĩa khoá dùng chung cho triptych và tile (một đặc tả, một chỗ sửa), đặt ở nơi cả hai file với tới được mà không vòng import; vị trí chính xác là của PR feat, Opus soát; được phép tạo đúng MỘT file mới trong lib/features/ cho widget này (hoặc đặt trong một file đã có ở §7 mục 2), kê khai trong bài nộp — ngoài điều này vẫn là rò phạm vi.

### 2.5 Nhãn app "PaperFox"

- Đúng 3 chuỗi §1.3 thành `PaperFox`, không hơn: manifest `android:label="PaperFox"`, `MaterialApp(title: 'PaperFox')`, `CFBundleDisplayName = PaperFox`. Không thêm `strings.xml`, không bản dịch, không đổi icon/splash/tên listing.
- Erratum một dòng cho S1-01 (contract từng đặt nhãn "Game Puzzle") nằm trong chính file này (§5); không sửa chữ contract cũ.

## §3 — Ma trận trạng thái (thứ tự ưu tiên là đặc tả)

Xét từ trên xuống, trúng dòng nào dừng dòng đó:

1. `masterpiece && !solved` → đen + "?" (§2.2), khoá hay mở, đang dở hay chưa.
2. `locked` → dim 40% + đĩa khoá (§2.1), **gồm locked+solved** (lock wins cũ giữ: đã giải mà mất quyền vẫn khoá, không mộc PF) và locked+đang-dở nếu fixture dựng được (không kiểu hiển thị thứ tư, không huy hiệu %).
3. Còn lại → rõ 100%.

| # | Tile | Tranh | Dấu hiệu | Nhãn/semantics | Bấm |
|---|---|---|---|---|---|
| T1 | Thường, mở, chưa giải | Rõ | — | Tên thật | Vào chơi |
| T2 | Thường, mở, đang dở | Rõ | Huy hiệu % | Tên thật + in progress | Chơi tiếp |
| T3 | Thường, mở, đã giải | Rõ | Mộc PF + ngày | Tên thật + solved | Như hiện tại |
| T4 | Thường, khoá, chưa giải | Dim 40% | Đĩa khoá tâm | Tên thật + locked | Store |
| T5 | Thường, khoá, đã giải | Dim 40% | Đĩa khoá tâm, không mộc | Tên thật + locked | Store |
| T6 | Masterpiece, chưa giải, mở | `#050505` + "?", không thumb | Pill + viền vàng (+ % nếu đang dở) | "Masterpiece", không tên thật | Vào chơi |
| T7 | Masterpiece, chưa giải, khoá | `#050505` + "?", không thumb | Pill + viền vàng, không khoá | "Masterpiece" + locked | Store |
| T8 | Masterpiece, đã giải, mở | Rõ (lộ tranh) | Mộc vàng + pill/viền + ngày | Tên thật + solved | Như hiện tại |
| T9 | Masterpiece, đã giải, khoá (biên) | Dim 40% | Đĩa khoá tâm, không mộc | Tên thật + locked | Store |

- T1 test cả fixture free và đã-mua (hai đường entitlement, cùng kết quả rõ). T6 test cả chưa bắt đầu và đang dở. T7 đang dở (fixture mất quyền có save): đen + "?", KHÔNG huy hiệu % (khoá thắng, khớp _label hiện tại trả ", locked" trước nhánh %), test cả hai biến thể. T5/T9: ngày hoàn thành dưới tên giữ như hiện tại (code in ngày khi solved && solvedAt, không xét locked; §2.1 không đổi ngày) — không tính là dấu hiệu T3 rò sang ở §4 mục 7.
- **Triptych:** ô mở rõ; ô khoá dim 40% + đĩa khoá cùng §2.1; đã mua rõ cả ba. Bấm bất cứ đâu trên đầu folio (kể cả ô 3) mở ngăn, không nhảy Store. Folio mở: triptych và khoá cổng level biến mất như hiện tại (`theme_select_screen.dart:1495,1508`).
- **Desk:** §2.3. **Thumbnail nơi khác** (Store, ModeSelect, Completion, màn chơi): không đổi — người chơi tới được đó là đã mở được tranh hoặc đã giải; bước này không vẽ lại bề mặt nào ngoài kệ. Thấy bề mặt nào bày masterpiece chưa giải ngoài kệ/Desk thì dừng kê khai (§8).

## §4 — Test viết trước (khoá hash; ID `SHV-T1-01…13`)

Nguyên tắc: mọi ca hiển thị chạy **cả light và dark**; pixel/kết quả là chính, token là tầng phụ. Pixel: `RepaintBoundary` → `toImage`, ảnh test tổng hợp đã biết (nửa đen/nửa trắng + ô màu bão hoà đã biết), ghim `devicePixelRatio` (≥2 để lấy mẫu viền 1.5dp), điểm lấy mẫu ghi trong test, tránh mép bo góc/đĩa/huy hiệu/pill; ảnh test phải đi qua chính widget production (tile/ô bìa thật với fixture), không dựng lại lớp phủ trong test. Cơ chế nạp ghim: ảnh tổng hợp sinh bytes trong test (hoặc file dưới test/), cấp cho đúng thumbPath của fixture qua cơ chế mà AdaptiveThumbImage thật đọc (vd DefaultAssetBundle thay thế) — không thêm asset vào pubspec, không thêm seam test vào lib/; giải mã thật trong tester.runAsync + precache trước toImage. Mỗi ca pixel có assert sanity trước tiên: một ô MỞ dùng cùng ảnh trong cùng lần pump phải bằng gốc ±2/255 tại điểm mẫu — chứng minh ảnh đã thực sự vẽ, để ca đỏ/xanh không phải do ảnh chưa nạp. Nếu AdaptiveThumbImage không nhận được ảnh tổng hợp mà không sửa lib/ hay pubspec thì dừng trình (§8).

1. **SHV-T1-01 Tile khoá, light + dark — đủ tối VÀ đủ rõ cùng một ca:** mỗi kênh pixel trắng-đã-dim trong **150–172**; tương phản hai nửa đen/trắng sau dim **≥4.5:1**; bão hoà ô màu **≥0.85×** gốc (bão hoà = HSV (max−min)/max trên giá trị sRGB 8-bit tại điểm mẫu; ô màu ghim #C83232, hoặc màu khác ghi bằng số trong test với kênh max ≥180); cùng điểm mẫu giữa hai mode chênh **≤2/255 mỗi kênh** (khoá chống tái phát gốc lỗi).
2. **SHV-T1-02 Ô triptych khoá:** cùng bộ assert mục 1, cả hai mode (điểm code khác, không suy từ tile).
3. **SHV-T1-03 Mở được là rõ thật:** T1 free, T1 đã mua, T2, T3, ô triptych mở — pixel tranh = gốc **±2/255 mỗi kênh**, cả hai mode. Bắt dim sót theo `!solved`.
4. **SHV-T1-04 Masterpiece chưa giải:** T6, T7 — pixel nền `#050505` ±2/255 ở điểm mẫu ngoài "?" và pill, cả hai mode và chênh hai mode ≤2/255; **không `Image`/`AdaptiveThumbImage` trong cây tile**; "?" có mặt (widget + đếm ≥20 pixel vật lý #FAF5EA ±2/255 trong hình vuông tâm cạnh 0.5× cao hộp — không dựa một điểm, vì tâm hình học của "?" có thể rơi vào khoảng trống giữa móc và chấm); "cỡ chữ" = fontSize của TextStyle "?" với TextScaler.noScaling, bằng 0.52 × cao hộp tranh đo bằng tester.getSize ±1dp, ở hai cỡ hộp khác nhau; ở text scale 2.0 vẫn đúng 0.52 × cao hộp đo tại chính scale đó (hộp có thể co vì nhãn dưới lớn lên — assert tỉ lệ, không assert số tuyệt đối không đổi); mutant bỏ noScaling phải đỏ ở ca scale 2.0.
5. **SHV-T1-05 Đĩa khoá:** tâm đĩa trùng tâm hộp tranh ±1dp, đường kính 36dp ±1, pixel mặt kem và icon mực đo được, pixel viền mực trên vòng viền: DPR ghim 3.0 cho ca này (viền 1.5dp = 4.5px vật lý; xác định vị trí vòng viền theo strokeAlign thật của widget — với mặc định vẽ phía trong, vòng nằm ở bán kính 16.5–18dp, lấy mẫu ở 17.25dp), tại 8 góc chia đều tránh icon, mỗi điểm #2E2620 ±6/255 mỗi kênh, ≥7/8 điểm đạt; mutant bỏ-viền phải đỏ ở chính assert này. Không ổn định ở DPR 3.0 thì dừng trình (§8) — không chuyển gánh sang mục 6. Cả tile lẫn triptych, cả hai mode, chênh hai mode ≤2/255.
6. **SHV-T1-06 Tầng hằng số hai chiều:** từ hằng số production — trắng sau dim L **≤0.45** và cực trị đen/trắng sau dim **≥4.5:1**; đĩa `max(tương phản mặt, tương phản viền) ≥ 3.0` trên nền cực đen-đã-dim, cực trắng-đã-dim và nền giữa (xám sRGB #808080 đã dim); icon/mặt **≥4.5:1**; "?" kem trên `#050505` **≥4.5:1**.
7. **SHV-T1-07 Ma trận T1–T9 × light/dark:** đúng kiểu hiển thị đo bằng pixel tại điểm mẫu ngoài đĩa/pill/huy hiệu (dim = dải mục 1; rõ = gốc ±2/255; đen = #050505 ±2/255), đúng dấu hiệu của dòng, không dấu hiệu dòng khác rò sang (kể cả: T5/T9 không mộc, T7 không icon khoá nào, T4 không %). Đếm `Icons.lock` trong tile: T4/T5/T9 đúng 1, còn lại 0.
8. **SHV-T1-08 Điều hướng:** bấm T4/T5/T7/T9 → Store; T1/T2/T6 → vào chơi/tiếp; T3/T8 như hiện tại (đi qua guard thật `_openPuzzleFromShelf` hoặc tiền lệ unlock_flow, không chỉ đếm callback tile). Bấm vùng ô 3 của folio đóng → ngăn mở, Store không xuất hiện; bấm lại đầu folio đóng ngăn như cũ.
9. **SHV-T1-09 Semantics/TalkBack:** từng dòng T1–T9 đúng chuỗi §3; T6/T7 **tên thật vắng mặt** trong semantics và mọi `Text` của tile (assert vắng mặt, không chỉ nhãn mới có mặt); T7 đọc `locked` dù không vẽ khoá; đĩa khoá không tạo node semantics/gesture riêng, không đọc "locked" hai lần; nhãn folio không đổi một ký tự.
10. **SHV-T1-10 Desk:** Suggested khi ứng viên đầu là masterpiece → tranh thường kế tiếp; chỉ còn masterpiece → null/không Desk; Continue masterpiece đang dở giữ thumb + tên + pill (UI5-T1-10 không sửa-khoá); Desk không dim/khoá, pixel tranh = gốc ±2 cả hai mode.
11. **SHV-T1-11 Text scale + bề mặt:** text scale 2.0 (tiền lệ WID-PS-04, 320×568) và các mức bộ kệ hiện có: nhãn dưới tile/pill không cắt chồng đĩa hay "?", không exception, `labeledTapTargetGuideline` + `textContrastGuideline` đạt; phone ~390, tablet 768 dọc / 1024–1180 ngang, desktop — đĩa 36dp và "?" đúng tỉ lệ, không tràn. Nói rõ bề mặt nào render thật, bề mặt nào audit.
12. **SHV-T1-12 Sửa-khoá test cũ — kê khai, không tự ý:** (a) `shelf_folio_test.dart` `_isVeil` + UI5-T1-14 + các ca dùng `_isVeil` (`:779,832,992,1047` trên main nền) — sửa-khoá theo erratum này: veil là lớp cố định §2.1, đĩa kem/viền mực; kê khai từng dòng `tests.lock` đổi. (b) masterpiece_card_test.dart: CẢ HAI chuỗi masterpiece chưa giải — 'Puzzle 1, Alpha, masterpiece' (Alpha mở chưa giải = T6, dòng ngay trước :165) và :165 'Puzzle 2, Beta, masterpiece, locked' — sửa-khoá kê khai; ca đã giải :169 và WID-MP-02 phải sống nguyên. (a') shelf_folio_test.dart :806, :839, :1008, :1383 (find.byIcon(Icons.lock) trong folio — đĩa đổi màu theo §2.1) phải được đối chiếu và dự đoán bằng chữ như mục (c). (d) grep test/ mọi assert lớp dim UI-4 §2.3 (surface alpha 0.45 / overlay theo !solved) — erratum UI-4 §2.3 đã kê nhưng test của nó chưa kê; kê khai từng ca. (e) grep test/ mọi assert tên thật hoặc "{n}. {title}" của masterpiece chưa giải, và mọi đếm Image/AdaptiveThumbImage trên kệ (T6/T7 nay không có thumb); kê khai từng ca. (c) Đếm `Icons.lock` hiện có phải đối chiếu từng fixture và **dự đoán trước bằng chữ trong bài nộp test**: `puzzle_select_test.dart:210,227,284,291` (fixture thường — dự kiến sống), `masterpiece_gold_test.dart:351` (khoá+đã giải T9 — dự kiến sống), `theme_select_test.dart:102,121,346` (346 = 3 đĩa triptych + 1 khoá cổng — dự kiến sống), `unlock_flow_test.dart:227,234,252,259,359,548`. Ca nào đỏ ngoài kê khai này: dừng, xin Opus phân xử (§8), không tự sửa-khoá.
13. **SHV-T1-13 Nhãn app (tĩnh):** trước khi sửa, grep toàn cây `Game Puzzle` và kê khai mọi chỗ (hồ sơ, contract cũ, tài liệu lịch sử được phép giữ; code/cấu hình chạy thì không). Test ghim: manifest `android:label="PaperFox"` đúng một lần, `MaterialApp` title `PaperFox`, `CFBundleDisplayName` `PaperFox`, ba chỗ khớp nhau; `CFBundleName`/package/`game_puzzle.sqlite` không đổi; không `android:label` thứ hai. Test đọc file thật trong cây, không chép chuỗi kỳ vọng từ hằng số production dùng chung (ba file ba ngôn ngữ, không có hằng số chung — chuỗi `PaperFox` trong test là đặc tả).

**Mutant bắt buộc** (chạy thật, báo số đo + ca đỏ trong bài nộp, không commit mutant; mỗi mutant phải đỏ ít nhất một ca kết quả theo bảng: PIXEL cho alpha 0 · veil giấy · dim theo !solved · phân nhánh brightness · bỏ viền đĩa · lock thua solved (T5/T9) · masterpiece đã giải vẫn đen (T8) · bỏ đĩa; CÂY WIDGET cho masterpiece vẫn vẽ thumb (thumb nằm dưới nền đặc nên pixel không thể thấy — kết quả là không Image/RawImage/AdaptiveThumbImage trong cây tile); SEMANTICS cho tên thật T7; GIÁ TRỊ computeSuggestedPrint cho Suggested; ĐỌC FILE cho 3 mutant nhãn. Đỏ chỉ ở tầng hằng số (§4 mục 6) không tính): alpha 0 · veil giấy `surface` 0.75 cũ · dim theo `!solved` cũ · phân nhánh brightness (hai mode hai alpha hoặc lấy `tokens.disc`/`tokens.ink` cho đĩa) · masterpiece vẫn vẽ thumb dưới lớp đen · bỏ viền đĩa · lock thua solved (T5/T9 rõ) · masterpiece đã giải vẫn đen (T8) · bỏ đĩa khoá chỉ dim · Suggested lại chọn masterpiece · tên thật trở lại trong semantics T7 · từng chỗ nhãn một (3 mutant, mỗi chỗ về "Game Puzzle").

## §5 — Erratum và ngoài phạm vi

Erratum kê khai (file này là erratum riêng, không sửa chữ contract cũ): **UI-5 §2.3** (veil `surface` 0.75 + đĩa E2 → §2.1); **UI-4 §2.3** (dim 0.45 mọi tile chưa giải → §3); **S3-04a SA-MP-3 / SA-PS-6** (tên masterpiece chưa giải → §2.2); **UI-5 §2.2** (Suggested bỏ masterpiece → §2.3); **UI5-T1-14** sửa-khoá §4 mục 12; **S1-01** nhãn "Game Puzzle" → "PaperFox" (§2.5).

Ngoài phạm vi: PLAY-1, INSET-1, NO-ANALYTICS-1; entitlement/giá/Store/thứ tự tranh/điều kiện mở level/khoá cổng level; typography/Menu/Sound/Settings; scrim `app.dart:1014`; filter/blur; crop/layout kệ; icon/splash/listing; nội dung. Thấy lỗi kề bên thì ghi báo cáo, không sửa ké.

## §6 — Nghiệm thu

1. **Kiểm entitlement trước mọi chẩn đoán/nghiệm thu:** ghi head bản cài, entitlement Level 1 của máy/fixture, theme, mode, trạng thái giải của tranh đang nhìn. Ảnh không kèm bốn thông tin này thì không kết luận.
2. **Chưa mua không nghiệm thu chay trên máy Paul:** A23 đã mua Level 1 nên T4/T5/T7/ô 3 khoá không xuất hiện tự nhiên. Chưa mua nghiệm thu bằng fixture/giả lập riêng (hoặc bản fixture Paul duyệt); **không** xoá dữ liệu, không thu hồi entitlement máy Paul. Báo cáo ghi rõ bề mặt nào máy thật, fixture, hay chỉ audit.
3. **A23 thật, light + dark, dọc + ngang:** kệ đã mua rõ 100% triptych lẫn ngăn; masterpiece chưa giải đen + "?" hai mode; đang dở/đã giải giữ %/mộc; cuộn mượt, nhãn đọc được; nhãn app "PaperFox" ở launcher + recents + Settings, light/dark. **Mắt Paul là phán cuối** về "trông như đã mua, không scam" trên fixture chưa mua và phần đã mua trên máy thật — dim 40% trên màn A23 thật mà anh thấy sai thì đó là phán mới, không phải lỗi test.
4. TalkBack: tile khoá, tile mở, masterpiece chưa giải khoá/mở (fixture), folio có ô 3 khoá — đúng trạng thái + hành động, không lộ tên.
5. Dữ liệu/tiến độ A23 giữ nguyên nếu sideload; tiến độ còn nguyên sau đổi nhãn (bằng chứng không đụng package/sqlite).

## §7 — Golden, phạm vi file, cổng

1. **Golden dự kiến đổi đúng 13** (tên kiểm trên `tests.lock` main nền): `theme_select`, `theme_select_dark`, `theme_select_continue`, `theme_select_continue_dark`, `theme_select_drawer`, `theme_select_drawer_dark`, `theme_select_landscape`, `puzzle_select_owned`, `puzzle_select_owned_dark`, `puzzle_select_unowned`, `puzzle_select_unowned_dark`, `puzzle_select_masterpiece`, `puzzle_select_masterpiece_dark`. Sinh lại trong môi trường golden đã khoá, **đọc ngược từng ảnh** (light/dark, khoá/mở/masterpiece đúng §3) trước khi khoá hash — golden sinh máy móc không đọc là cách ảnh lỗi dark lọt lần trước. Golden nào trong 13 không đổi cũng phải giải trình (fixture của nó có thể không chứa trạng thái đổi); diff golden **ngoài** 13 là lỗi phạm vi, dừng giải trình. Nhãn app không vẽ trong app: 0 golden vì nhãn.
2. **Phạm vi file dự kiến:** `theme_select_screen.dart` (`_CoverCell`), `puzzle_tile.dart`, `theme_progress.dart` (Suggested một vị từ), `paper_fox_tokens.dart`, `shelf_layout.dart` (xoá hằng số), `app.dart` (một chuỗi title), `AndroidManifest.xml` (một chuỗi), `Info.plist` (một chuỗi), test `SHV-` mới + sửa-khoá §4 mục 12, 13 golden, `harness/tests.lock`, `harness/progress.md`, nhánh `check_e_step.sh SHELF-VIS-1` + dòng ci.yml theo lệ (ci.yml qua Chrome của Paul: file chuẩn bị sẵn, hash tính trước, đọc ngược byte-identical; mỗi nhánh cần dòng CI có commit riêng). Ngoài danh sách là rò phạm vi.
3. **Thứ tự với #181:** feat của bước này dựng trên main lúc đó; nếu #181 merge trước, đối chiếu lại 3 chỗ nhãn + `app.dart` trên main mới trước khi sửa (số dòng §1 sẽ trôi, đặc tả không trôi). Không chồng nhánh lên #181 chưa merge.
4. Test viết trước, đỏ trước đúng lý do (ca pixel đỏ trên code cũ cả hai mode — ghi số đo đỏ: light che hết, dark lộ), khoá hash; feat không sửa test ngoài kê khai. Suite đầy đủ + CI xanh toàn bộ trên đúng head; báo cáo mutant kèm bài nộp.

## §8 — Điều kiện dừng, merge, câu §0 sẵn dán

**Dừng và trình lại (không tự nới):** grep thấy chỗ nhãn thứ tư trong code/cấu hình chạy · ca test cũ đỏ ngoài kê khai §4 mục 12 · golden đổi ngoài 13 · bề mặt ngoài kệ/Desk bày masterpiece chưa giải · pixel hai mode không đạt ≤2/255 vì lý do nền tảng (ghi số đo, không nới ngưỡng cho xanh) · đĩa/"?" không vừa ở bề mặt nào trong §4 mục 11 · Paul nhìn fixture/A23 phán dim hay đĩa sai.

**Merge:** contract Opus OK → Paul §0 trên đúng head → test Opus OK → feat Opus OK + code-owner đủ 3 khoá (Opus OK đúng head, CI xanh đúng head, head đối chiếu remote) → merge theo lệ đang hiệu lực. Production không phát hành trước khi bước này merge và nghiệm thu §6 đạt; bản tester không bị chặn. Nếu nhãn bị chặn bởi #181 trong khi kệ xong, được tách feat nhãn thành PR riêng dưới cùng §0 này, kê khai trong báo cáo — không mở lại quyết định.

**Câu §0 sẵn dán (chính Paul đăng trên đúng head; phòng không đăng thay):**

> §0 SHELF-VIS-1 — Paul duyệt: (1) chưa mua dim 40% một lớp đen ấm #140F0A giống hệt light/dark, đã mua/free/mở được rõ 100% (bỏ lớp mờ cũ trên mọi tranh chưa giải; tranh đã giải mà mất quyền cũng mờ + khoá, không mộc), không che hết tranh thường — app trông như đã mua, chỉ là hình mờ có ổ khoá, không scam; (2) đĩa khoá kem 36dp viền mực ở giữa tranh cho cả ô triptych khoá lẫn tile khoá, chấp nhận đĩa che một chấm nhỏ giữa tranh chưa mua; (3) bấm folio vẫn mở ngăn như cũ, ô 3 không thành nút Store riêng, tile khoá trong ngăn bấm ra Store; (4) masterpiece chưa giải đen #050505 + "?" kem, không vẽ tranh, giấu tên thật cả nhãn in lẫn TalkBack ("24. Masterpiece"), giải xong tên và tranh trở lại; bấm ô "?" mở được thì màn chọn chế độ và màn chơi hiện tranh như hiện tại (tranh lộ khi chính người chơi bấm vào); chưa mua cũng đen + "?" thuần không khoá nhỏ, chấp nhận bấm ô "?" ra Store mà hình không báo trước, TalkBack vẫn đọc locked; (5) Suggested Print không bao giờ chọn masterpiece (khi chỉ còn masterpiece chưa giải thì Desk không hiện), Continue giữ nguyên kể cả masterpiece đang dở vì người chơi đã tự vào chơi; tile masterpiece đang dở vẫn đen + "?" kèm huy hiệu %; (6) khoá cổng level, entitlement, giá, Store, thứ tự tranh không đổi; test đo pixel cả light lẫn dark, 13 golden kệ sinh lại đọc ngược từng ảnh, trạng thái chưa mua nghiệm thu bằng fixture riêng không xoá dữ liệu máy anh, mắt anh là phán cuối; anh duyệt kèm erratum UI-5 §2.3/§2.2, UI-4 §2.3, S3-04a SA-MP-3/SA-PS-6, S1-01 và sửa-khoá có kê khai các test cũ va chạm (UI5-T1-14, nhãn masterpiece chưa giải, dim UI-4); (7) nhãn app dưới icon đổi "Game Puzzle" thành "PaperFox" đúng 3 chỗ (AndroidManifest, MaterialApp title, iOS CFBundleDisplayName), tên Play Store vẫn "PaperFox Jigsaw Puzzles", không đụng package/file dữ liệu/tiến độ; (8) làm trước production — không phát hành production khi kệ còn che hết ở light/lộ ở dark và nhãn còn "Game Puzzle", bản tester không bị chặn; nhãn được tách PR feat riêng dưới cùng §0 này nếu bị chặn bởi NO-ANALYTICS-1.

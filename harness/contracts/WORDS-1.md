# Contract WORDS-1 — Màn Words artwork-first: tranh là nhân vật chính

Cơ sở: main `0b0222806b71cc49cb711ad8c327c749b1c2c924` (UI-3 đã merge sáng
11/12/2026; UI-1/UI-2/UI-3 đã đóng). Bước này đứng **sau UI-3, trước UI-4
Shelf** theo chỉ đạo của Paul 21:12 AEDT 10/12/2026. Bản này là bản phòng
build soạn để Opus soát và Paul duyệt; **mọi con số chưa có nguồn đo thật đều
ghi "đề xuất chờ chốt"**, không số nào được trình như đã khóa. **Bản sửa
theo verdict Opus CHỈNH `7602104588` trên PR #118 head `79572b4`**: các
chốt của Opus ghi ở §10 đã đưa vào thân contract như đã quyết; §0.5(b)/(c)
đã **TÁCH** (§0.5) và thứ tự LAND-1 đã chốt (§0.8) — không còn điểm
gộp/tách nào còn mở.
**Bản sửa vòng 2 theo verdict Opus CHỈNH `7604861464` trên PR #118 head
`92c8de2`**: Opus chốt TÁCH §0.5(b)/(c), chốt PERF/PSS, analytics,
Maestro, trần bề rộng PC và bộ nhãn zoom (§10).
**Bản sửa vòng 3 theo verdict Opus CHỈNH `7606840162` trên PR #118 head
`6467c64`**: verdict này chỉ ra bản vòng 2 áp dụng chưa đủ — một số mục
mới áp một phần và có mâu thuẫn mới sinh. Lời duyệt của Paul thống nhất
một câu ở §0 đầu mục.
**Bản sửa vòng 4 theo verdict Opus CHỈNH `7608754417` trên PR #118 head
`b9ef95a`**: verdict này chỉ ra trong 21 mục của verdict `7606840162`
chỉ 10 mục đạt, mục scale áp sai, và có lỗi mới ở §0.6/§2.2, §5.4, §9,
§10. Bản vòng 4 sửa theo 13 mục của verdict `7608754417`; **bảng
đối chiếu mục → đoạn đã sửa đăng kèm trong chính comment báo bản sửa
trên issue #2** (không để ở file local — verdict `7608754417` ghi bảng
đối chiếu nêu ở vòng trước không có trong PR).
**Bản sửa vòng 5 theo verdict Opus CHỈNH `7610637073` trên PR #118 head
`9ffdb8b`**: verdict này ghi bản v5 áp đúng 10/13 mục của verdict
`7608754417`; mục 2, 6, 10 mới đúng một phần; và có ba lỗi mới ở
golden (WAF-T1-10) và tỉ lệ cột. Bản vòng 5 sửa theo 8 mục verdict
`7610637073` liệt kê; bảng đối chiếu đăng kèm trong comment báo bản
sửa như lệ vòng 4.
**Bản sửa vòng 6 theo verdict Opus CHỈNH `7611581111` trên PR #118 head
`40439e7`**: verdict này ghi v6 áp trọn 5/8 mục của verdict `7610637073`;
ba mục còn lại (WAF-T1-10, §6 chuỗi 10 tranh, câu "chốt chặn") có lỗi
trong chính chữ vừa viết. Bản vòng 6 áp nguyên văn 3 mục bắt buộc và 4
mục nên sửa của verdict đó; bảng đối chiếu đăng ở comment `7611983746`.
**Bản sửa vòng 7 theo verdict Opus CHỈNH `7612452469` trên PR #118 head
`1d5d82e`**: verdict này ghi v7 áp đúng nguyên văn cả 3 mục bắt buộc và
4 mục nên sửa của verdict `7611581111`, nhưng hai lỗi kỹ thuật nằm
trong chính nguyên văn của verdict đó (Opus tự nhận ở `7612452469`, đã
kiểm bằng chạy thử trên SDK Flutter 3.50.1): `tester.ensureSemantics()`
không `dispose()` làm test đỏ ở cuối, và `semantics.tap` nhận
`find.semantics.*` chứ không nhận `find.bySemanticsLabel`; cộng ca
chốt chặn 800×600 còn đường xanh rỗng do bề mặt test rò từ test trước.
Bản vòng 7 sửa 3 mục bắt buộc và 2 mục nên sửa của verdict đó; bảng đối
chiếu đăng kèm trong comment báo bản sửa như lệ vòng 4.
Nguồn chốt:

- **Chỉ đạo + hướng thiết kế Paul đã duyệt** (chat điều phối 21:12 AEDT
  10/12/2026, hồ sơ `words-artwork-first-queue.md`): tranh là nhân vật chính,
  không phải thumbnail trang trí; điện thoại dọc tranh trọn chiều ngang ở
  trên, không cắt hình (contain trong khung giấy Variant A), ~40% chiều cao
  màn hình là điểm khởi đầu để đo/chốt bằng bằng chứng; tên tranh ngay dưới;
  câu đang ghép và word bank cuộn ở dưới mà tranh vẫn còn nhìn được hoặc có
  cơ chế giữ tranh rõ ràng; chạm tranh mở toàn màn hình, phóng to hai
  ngón/chạm đúp, đóng lại đúng ván đang chơi, không mất trạng thái/thời
  gian; dùng ảnh play với trần giải mã hợp lý thay thumb 600 px, đo bộ
  nhớ/hiệu năng trên máy chuẩn Galaxy A23 4 GB, không đoán; iPad ngang/PC
  tranh một bên câu chữ một bên; kiểm 320/390/834/1112 dp, chữ 200%, câu dài
  nhất 31 token, dọc/ngang, TalkBack/Semantics, nút chạm và nhãn phóng
  to/đóng.
- **Bằng chứng bệnh** (ảnh chụp màn Words thật của Paul trên điện thoại,
  Jalais Hill, Pontoise = `landscapes_1_02`, câu 21 token nhắc "gardens,
  fences and red roofs"): tranh hiện render **64×64 dp, `BoxFit.cover` (cắt
  hình)** từ thumb 600 px — chi tiết câu nhắc tới không nhìn được, nửa dưới
  màn hình trống. Đối chiếu code cây UI-3 (`lib/features/word_play/
  word_play_screen.dart`, 300 dòng): bố cục là **một `SingleChildScrollView`
  duy nhất** (cuộn là tranh đi mất), tranh 64×64 ở dòng 169–179, cấp ảnh
  `_thumbImage(asset)` = `ResizeImage(AssetImage(thumbPath), width: 600)`
  (`lib/app.dart:579-580`, call site Words ở `lib/app.dart` ~706). Đây là
  "compact thumb header" từ contract S2-01; UI-1/UI-2 chỉ đổi token màu/
  font/golden, UI-3 không chạm màn này — chưa bước UI nào sửa bố cục Words.
- **Số đo thật từ data** (manifest 125 mục L1 + đo file play/thumb bằng PIL,
  10/12/2026; hồ sơ `words-artwork-first-draft.md` §2): câu dài nhất **31
  token — `space_1_09` "Planisphaerium Braheum"** (155 ký tự); dài nhất theo
  ký tự `maps_1_19` 29 token/157 ký tự; phân bố token min 6 / trung vị 14 /
  trung bình 15,5 / max 31; **hiện có 14 câu dài quá 22 token**. Tỉ lệ khung
  hình 125 tranh: **114 ngang, 11 dọc**, 3 gần vuông; w/h min 0,601
  (`space_1_02`), max 2,424 (`landmarks_1_08`), trung vị 1,262. `play.webp`
  cạnh dài 1600 px, giải mã trọn trung vị 7,5 MiB / max 9,5 MiB; `ResizeImage
  width 1080` trung vị 3,5 MiB / max 6,0 MiB; đường thumb hiện tại giải mã
  trung vị **1,06 MiB** / max **1,33 MiB** (đo lại bằng PIL 11/12/2026).
  File play nặng nhất: `landscapes_1_21` **859 KiB**; ảnh giải mã lớn nhất:
  `maps_1_06` (1600×1551, 9,5 MiB).
- `harness/thresholds.yaml`: viewports [320, 390, 834, 1112], text_scale 2.0
  ở 320 dp, touch_target 56 dp (sàn 48 dp cho control phụ còn là đề xuất chờ
  Paul), spacing tối thiểu 12 dp, TalkBack labels bắt buộc, frame p90 16 ms
  máy thật profile; `reference_device` = Samsung Galaxy A23 SM-A235F/DS,
  Android 14 (One UI 6.1), RAM 4 GB (Paul đã xác nhận ở chồng UI-3).
  **Thiếu nguồn, ghi rõ:** thresholds/repo **không có dp/density của A23** —
  không đoán từ thông số mạng; §6 đặt cổng đo `adb shell wm size` +
  `wm density` trên máy Paul trước khi khóa bất kỳ số dp nào suy từ A23.
- Bài học verdict UI-3 `7582323586` + `7583258503`: test viết trước mà chưa
  có feat thật dễ "xanh rỗng" — Opus cài 5 lỗi giả vào feat và test gốc cho
  lọt hết. Vì vậy §4 của contract này yêu cầu **mỗi test nêu lỗi cài sẵn nó
  phải bắt được**.

## §0 — Quyết định của Paul (chờ duyệt trên PR contract này)

Bản ghi hướng thiết kế ở nguồn chốt trên là **bản James ghi lại** lời Paul
quyết trong chat điều phối (lệ UI-3 §0.7); xác nhận duy nhất của chính Paul
là lời duyệt code owner của Paul trên PR contract này và trên PR test
(cho các sửa khóa §5). Chưa có lời duyệt PR contract thì chưa mở PR test.
Các mục Opus đã chốt ở verdict `7602104588` và `7604861464` được ghi
dưới đây như **đã quyết**, không còn là câu hỏi. **Lời duyệt thống nhất
của Paul trên PR contract này (dùng nguyên câu này ở mọi chỗ dẫn chiếu —
§7, §10): "Paul duyệt §0.1–§0.6 và §0.8, gồm xác nhận TÁCH"** — tức
duyệt các mục §0.1–§0.6, duyệt thứ tự LAND-1 ở §0.8, và trong đó xác
nhận **TÁCH §0.5(b)/(c)** (Opus đã chốt TÁCH ở verdict `7604861464`).

1. **Tên/đánh số bước — OPUS ĐÃ CHỐT (verdict `7602104588`), Paul duyệt
   khi duyệt PR này.** Bước riêng tên **WORDS-1** (contract này), tiền tố
   test `WAF-`, nhánh cổng `check_e_step.sh WORDS-1`, một dòng ci.yml
   WORDS-1. **Không** đổi số UI-4/UI-5, **không** dùng "UI-3.5". Hệ quả
   chốt cùng lúc: bước này đứng trước **UI-4 Shelf**, không đổi phạm vi
   Shelf; lỗi tablet ngang là bước riêng **LAND-1** (§0.8). Kèm theo:
   **rubric §5 (`harness/ux_rubric.md`, dòng 49 hiện ghi "áp cho các bước
   UI-1..UI-4") được tuyên bố áp cho WORDS-1** theo contract này; nếu
   tuyên bố đó bị coi là chưa đủ, PR test sẽ sửa rubric dòng 49 thêm
   WORDS-1 và Paul duyệt việc sửa đó trên PR test.
2. **Hướng artwork-first: đã duyệt** (21:12 AEDT 10/12/2026) — tranh trọn
   ngang contain trong khung giấy Variant A, tranh ghim trên + vùng chữ
   cuộn riêng ở điện thoại dọc, chạm mở zoom toàn màn hình giữ nguyên ván.
   Paul xác nhận lại khi duyệt PR này.
3. **Đồng hồ khi xem zoom: ĐÃ CHỐT — chạy tiếp** (Opus chốt ở verdict
   `7602104588`: xem tranh là một phần của ván, đúng tiền lệ Preview của
   màn jigsaw — mở Preview không dừng đồng hồ — và hợp P1 không áp lực;
   đồng hồ Words hiện không hiển thị, chỉ đo ngầm qua
   `_stopwatch`/`onCompleted(elapsed)`). Test WAF-T1-04 ghim theo chốt
   này: elapsed **không** bị trừ đoạn zoom, không về 0.
4. **Trần khung tranh: ĐÃ CHỐT cơ chế (verdict `7602104588`).** Tỉ lệ gốc
   là **~40% chiều cao thân màn** (điểm khởi đầu Paul đã duyệt) — đọc là
   **trần ≤ 40%**, không phải xấp xỉ hai phía (ghim ở R2, §2.1); **khung
   cố định, không co theo từng tranh**; **bỏ trần dp tuyệt đối cho iPad
   dọc** — không đặt trần riêng, khung theo cùng tỉ lệ/cơ chế. Số học tham
   khảo từ draft (AppBar 56 dp, tranh trung vị AR 1,262): 320×568 → khung
   ~205 dp, vùng chữ còn ~265 dp; 390×844 → khung ~315 dp, vùng chữ ~430
   dp. Số dp cuối cùng vẫn khóa ở PR test bằng test hình học + các ràng
   buộc đo được R1–R5 (§2.1); bậc theo chiều cao cho màn thấp không đặt
   riêng — R2 là sàn đo được thay cho bậc. Lưu ý: số học tham khảo ở
   mục này là ở chữ 100%; **phương trình ngân sách ghim ở R2 là ở
   320×568, chữ 200%** — khi hai số lệch nhau, phương trình R2 thắng.
5. **Ba việc cùng gốc "ảnh nhỏ hơn khung":**
   (a) **Completion đường Words — GỘP, đã chốt theo chốt nguồn ảnh §2.4
   và test WAF-T1-02.** Đường Words hiện dùng `_thumbImage` 600 px trong
   hộp 240 dp (`lib/app.dart` ~757; điều khoản gốc S4-05 §6, xem §1),
   trong khi đường jigsaw dùng play 1080 (`lib/app.dart:663-667`) — bất
   nhất có thật trong cùng một màn. Ở bước này cả màn Words lẫn
   CompletionScreen đường Words dùng cùng biểu thức §2.4 đã chốt.
   (b) **Mode select** dùng `_thumbImage` trong khung 160 dp contain
   (`lib/app.dart:478`) — cùng bệnh nhẹ hơn, mờ trên màn rộng. **Opus
   chốt TÁCH (verdict `7604861464`) — Paul xác nhận khi duyệt PR #118:**
   không sửa ở bước này; ghi thành mục hàng đợi trong
   `harness/MUSE_STEPS.md` ở điều kiện xong (§8) để không rơi.
   (c) **Trần cache ảnh + evict** theo `harness/MUSE_STEPS.md:319-321`
   (trần `ResizeImage`/`cacheWidth`, `imageCache.maximumSizeBytes`
   "khoảng 64–100 **MB**" — trích đúng đơn vị **MB** của MUSE_STEPS,
   evict khi rời màn chơi): grep `lib/` xác nhận app **chưa tự đặt
   trần riêng** (không có `maximumSizeBytes`/`evict` nào) — nhưng cache
   **không phải "không trần"**: `ImageCache` của Flutter có trần mặc
   định **100 MiB / 1000 mục** (kiểm trong source SDK local:
   `painting/image_cache.dart`, `_kDefaultSizeBytes = 100 << 20`,
   `_kDefaultSize = 1000`). **Opus chốt TÁCH (verdict `7604861464`) —
   Paul xác nhận khi duyệt PR #118:** việc tự đặt trần + evict là bước
   riêng sau này; bước này chỉ ghi cổng đo PSS §6 và ghi mục hàng đợi
   vào `harness/MUSE_STEPS.md` (§8).
6. **Nút phóng to/thu nhỏ thật trong màn zoom cho TalkBack: ĐÃ CHỐT —
   có trong v1** (verdict `7602104588`). Thông số chốt: control **≥56 dp**,
   có nhãn; scale đi theo **bước ×2 trong khoảng [1, 4]** nhưng **ba
   hành vi là ba quy tắc riêng** (ghim chi tiết ở §2.2, đính chính ở
   verdict `7608754417`): **chạm đúp** nhân đôi tới trần 4 và **chỉ
   chạm đúp ở scale ≥ 4 mới quay về 1**; **nút phóng (+)** nhân đôi tới
   trần 4 và **vô hiệu khi scale ≥ 4** (không quay về 1); **nút thu
   (−)** chia đôi tới sàn 1 và **vô hiệu khi scale ≤ 1**; `minScale` 1,
   `maxScale` 4 (khớp trần phóng ở §2.2). Pinch
   không dùng được qua TalkBack nên thiếu nút thì zoom là tính năng chỉ
   cho người chạm được — không chấp nhận ở v1.
7. **Máy chuẩn:** Galaxy A23 đã xác nhận ở UI-3 (model/Android/RAM). Còn
   thiếu dp/density — đo bằng adb trên máy Paul ở đầu chồng feat (§6),
   không phải điều kiện mở PR test.
8. **Lỗi tablet ngang — bước riêng LAND-1; thứ tự ĐÃ CHỐT.**
   Opus đã chốt (verdict `7602104588`): lỗi này là **bước riêng tên
   LAND-1**, không gộp vào WORDS-1. **Paul quyết trong chat điều phối
   10:40 AEDT 11/12/2026; phòng ghi lại ở comment `7604285098`; Paul
   xác nhận khi duyệt §0.8 trên PR này: LAND-1 ngay sau WORDS-1, trước
   UI-4 Shelf** — đúng đề xuất của Opus;
   thứ tự hàng đợi từ đây: WORDS-1 → LAND-1 → UI-4 Shelf. Bằng chứng (hồ sơ `ui-queue-tablet-landscape.md`,
   emulator-comparison + 4 screenshot, APK UI-2 `fcebaef`): ở ngang, cả
   Galaxy Tab A11 (1191,1×711,1 dp) và Galaxy Tab S12 Ultra (1973,3×1232
   dp) đều render game theo chiều rộng dọc dồn bên trái, vùng đen lớn bên
   phải, bàn jigsaw bị cắt đáy, **khay mảnh ghép nằm ngoài màn hình** —
   lỗi ở màn **jigsaw**, không phải màn Words. Dọc cả hai máy dùng được.
   Giới hạn số đo: Samsung không công bố logical densityDpi, density
   trong hồ sơ là ppi vật lý làm tròn; emulator không thay máy thật. Bố
   cục hai cột của Words ở §2.3 dùng **một hàm điểm gãy dùng chung** (§7)
   để LAND-1 sau này không phải sửa lại cơ chế điểm gãy. Điều kiện xong
   của bước này gồm ghi mục hàng đợi LAND-1 kèm bằng chứng vào
   `harness/MUSE_STEPS.md` (§8), cùng hai mục hàng đợi của §0.5(b)/(c)
   đã tách — các mục này không được rơi khỏi hàng đợi.
9. Còn cần Paul khi chồng chạy (lệ UI-1/UI-2/UI-3): duyệt code owner các PR;
   áp một dòng ci.yml của bước này qua web UI (file hoàn chỉnh do phòng
   gửi); nghiệm thu máy thật + đo PERF/PSS trên A23 là **cổng phát hành**,
   không chặn merge.

## §1 — Điều khoản đã khóa bị chạm

| Điều khoản gốc | Thay bằng ở bước này | Giữ nguyên |
|---|---|---|
| S2-01 "compact thumb header" của màn Words (tranh 64×64 cover cạnh tên tranh) | Tranh trọn ngang contain trong khung giấy ghim trên; tên tranh ngay dưới khung (§2.1) | Tên tranh là text riêng; chip là `ElevatedButton` thật tối thiểu 48×48 dp; hai vùng câu/bank và notice live region |
| S2-01 bố cục một `SingleChildScrollView` cho cả màn | Điện thoại dọc: khung tranh + tên **ghim cố định**, vùng câu/notice/bank cuộn riêng trong `Expanded` (§2.1); ngang rộng: hai cột (§2.3) | Thứ tự nội dung: tranh → tên → câu đang ghép → notice → word bank |
| Nguồn ảnh Words: `_thumbImage` = thumb 600 px (`app.dart:579-580`, call site ~706) | Ảnh **play** với trần giải mã theo §2.4 (một biểu thức duy nhất, chốt ở §0/§2.4) | `thumbPath` vẫn là nguồn cho lưới puzzle select (đúng thiết kế, không chạm) |
| S4-05 §6: CompletionScreen đường Words dùng `image: _thumbImage(asset)` — cùng nguồn thumb mà WordPlayScreen đang dùng (call site `lib/app.dart` ~757) | CompletionScreen đường Words dùng **cùng biểu thức §2.4 đã chốt** như màn Words (`ResizeImage(play, width: 1080)`), hết bất nhất với đường jigsaw trong cùng màn | `story: asset.textEn` và bố cục/semantics của CompletionScreen (UI-3) giữ nguyên; test WAF-T1-02 kiểm cả `CompletionScreen.image` ở đường Words |
| Notice của màn Words ghim trong `SizedBox(height: 20)` (`word_play_screen.dart:254-255`) — chữ 200% bị cắt | Notice không ghim chiều cao cố định 20 dp: **chiều cao tối thiểu đúng một dòng chữ** ở text scale hiện tại, cao hơn khi nội dung cần, vẫn là live region | Văn bản notice và hành vi hiện notice giữ nguyên |
| Bất biến semantics S2-04 của Words: chip có nhãn vùng+vị trí, hai vùng container có nhãn, notice live region, "Puzzle completed" khi xong | Giữ toàn bộ, **cộng** nhãn cho khung tranh (hiện tranh không có nhãn semantics nào) và nhãn nút đóng/phóng-thu ở màn zoom (§2.5) | Không gỡ nhãn nào; cây semantics Sáng = Tối |
| WID-WP-09 golden `word_play.png`, golden Tối `word_play_dark.png` (UI2-T5-07) | Tạo lại cả hai ở bố cục mới bằng chính test khóa của từng golden, theo đúng khuôn riêng của từng test (§5.1); ràng buộc feat: **trạng thái cuối ngay ở t = 0** (§5.1) | Khuôn riêng của từng test khóa (§5.1 tả đúng từng khuôn) + font thật |
| MUSE_STEPS §6: lưới chọn dùng thumb là đúng thiết kế | Không đổi — puzzle select không thuộc bước này | Toàn bộ §6 ngoài hàng trần cache ở §0.5(c) — mục đó đã **TÁCH** (§0.5(c)), chỉ ghi mục hàng đợi ở §8 |

## §2 — Quyết định thiết kế

### 2.1 Điện thoại dọc — tranh ghim trên, chữ cuộn dưới (cơ chế đã chốt §0.4, số dp khóa ở PR test)

- Bỏ scroll chung: `Column` gồm [khung tranh + tên tranh] cố định ở trên,
  dưới là `Expanded` chứa vùng cuộn riêng cho câu đang ghép → notice → word
  bank. Tranh nhìn được 100% thời gian chơi; không dùng collapsing app bar
  (ít trạng thái, hình học kiểm được bằng test đơn giản). Đánh đổi ghi rõ:
  vùng chữ nhỏ lại trên máy thấp — đó là lý do cuộn vùng chữ là bắt buộc,
  không phải lựa chọn: câu dài nhất 31 token (155 ký tự) ước **~10–12 hàng
  chip** (56 dp/hàng gồm runSpacing) ở ngang 288 dp, tổng **≈550–665 dp**
  cho cả hai vùng, **không bao giờ vừa một màn 320/390 cùng tranh 40%**
  (số ước lượng đã sửa theo verdict `7602104588` — số hàng chip thật đo
  lại bằng widget test ở PR test). **Đánh đổi ghi rõ ở 320×568, chữ
  200%:** lúc mới vào ván, vùng cuộn chưa chắc thấy hàng chip nào của
  word bank — tín hiệu cuộn lúc đó là dòng placeholder "Tap the words
  below to build your sentence" của vùng câu; đó là hành vi chốt, không
  phải lỗi (điểm 14 của verdict `7604861464`).
- Khung tranh: trọn chiều ngang trừ padding hai phía (hiện 16 dp), 
  `BoxFit.contain` — **không cắt hình trong mọi trường hợp**; nền giấy +
  viền từ token có sẵn của Variant A (`PaperFoxTokens` surface/disc/edge —
  cùng ngôn ngữ UI-1/UI-3), **không token màu mới**, không `Color(0x…)`/
  `Colors.` trong `lib/features/**`.
- **Chiều cao khung cố định theo trần** (§0.4), không co theo từng tranh:
  bố cục dự đoán được, golden ổn định; tranh panorama có giấy trên/dưới như
  tranh đóng khung, tranh dọc bị trần chặn chiều cao và có giấy hai bên —
  cả hai đuôi đều có zoom (§2.2) làm đường xem trọn.
- **Định nghĩa "thân màn" (dùng cho mọi ràng buộc R và §0.4):** chiều
  cao vùng nội dung của `Scaffold` dưới AppBar, sau khi trừ phần lấn của
  `SafeArea` (notch/thanh hệ thống) — tức chiều cao thật mà `Column`
  [khung tranh + tên + vùng cuộn] được phép dùng. Tỉ lệ 40% ở §0.4 và
  các sàn R dưới đây đều tính trên thân màn theo nghĩa này.
- **Ràng buộc đo được của bố cục điện thoại (ghim, test ở §4):**
  - **R1 — Tên tranh tối đa 2 dòng + ellipsis:** tên dài nhất trong data
    là `landscapes_1_10` (145 ký tự) — ở 2 dòng nó bị ellipsis, và đó là
    hành vi chốt, không phải lỗi; tên đầy đủ vẫn có trong nhãn semantics
    của khung tranh (§2.5). Test assert trực tiếp trên widget tên:
    **`maxLines == 2`** và kiểu tràn là **ellipsis** (`TextOverflow.ellipsis`)
    — không chỉ assert "không overflow" (WAF-T1-07).
  - **R2 — Vùng cuộn ≥ 1/3 chiều cao thân màn** ở 320×568, chữ 200%:
    dưới sàn này ván không chơi được ở máy stress. **Phương trình ngân
    sách ghim cứng ở đúng kích thước này** (test dựng với **inset
    SafeArea = 0** — môi trường test không có notch/thanh hệ thống):
    thân màn B = 568 − 56 (AppBar) = **512 dp**; khung tranh **≤ 40%
    của B** — "~40%" ở §0.4 nghĩa là **trần ≤ 40%**, không phải xấp xỉ
    hai phía — tức khung ≤ **204,8 dp**; tên tranh 2 dòng ở chữ 200% =
    **96 dp**; **tổng đệm dọc cố định** (mọi khoảng đệm/khoảng cách dọc
    ngoài khung tranh, tên tranh và nội dung vùng cuộn) **≤ 40 dp**.
    Cộng: 204,8 + 96 + 40 = 340,8 → vùng cuộn còn **171,2 dp ≥ 170,7
    dp** (= B/3 làm tròn từ 170,67), **dư ≈ 0,53 dp** — ngân sách vừa
    khít, không có khoảng đệm để nới. Nếu hình học không đạt đồng thời phương trình
    này thì **DỪNG và báo issue #2** — **không tự thu khung hay tên**,
    không tự nới sàn hay trần (điểm 7 của verdict `7604861464`, siết
    thêm ở verdict `7606840162`).
  - **R3 — Ít nhất 2 hàng word bank nhìn thấy** ở 390×844 tại vị trí cuộn
    ban đầu (chữ 100%): người chơi phải thấy bank có thể cuộn và có chip
    để bắt đầu mà không cần đoán. Test ghim ở WAF-T1-01 (cùng kích thước
    390×844, chữ 100%).
  - **R4 — Vùng cuộn dùng `SingleChildScrollView`, không lazy:** toàn bộ
    chip dựng ngay (không `ListView.builder`/lazy-build cho vùng câu và
    bank) — giữ hành vi tìm chip theo key và thứ tự semantics như hiện
    tại, và giữ chi phí dựng một lần đo được ở §6.
  - **R5 — `SafeArea` bọc thân màn:** khung tranh và vùng cuộn không bị
    notch/thanh hệ thống che ở mọi kích thước §4. Test R5 phải dựng
    **inset khác 0 thật** (giả lập `MediaQuery` padding trên/dưới) ở
    **390×844 và 844×390** và assert khung tranh + vùng cuộn nằm trọn
    trong vùng an toàn — test ở inset 0 (như R2) không chứng minh được
    R5. Ghim vị trí test: ca 390×844 nằm ở **WAF-T1-01**, ca 844×390
    nằm ở **WAF-T1-08** (hai test đã ghim đúng hai kích thước đó).
- **Không thu tranh theo text scale** (chốt thiết kế): tranh là nội dung,
  người dùng chữ 200% càng cần nhìn tranh; chữ phình thì vùng chữ cuộn
  nhiều hơn (và notice không còn bị cắt — §1). Test WAF-T1-07 ghim hành
  vi này.
- Thiếu ảnh/lỗi tải: giữ lệ hiện tại — khung giấy rỗng đúng kích thước
  khung, không crash, ván chơi trọn được; khung rỗng **không mở zoom**.

### 2.2 Chạm mở toàn màn hình + zoom

- Toàn bộ khung tranh là một nút chạm (kích thước vượt xa sàn 56 dp). Chạm
  mở route toàn màn hình **đè lên** bằng `Navigator.push` — **tuyệt đối
  không `pushReplacement`/dựng lại màn Words**: toàn bộ trạng thái ván
  (`_sentence`, `_board`, `_notice`, `_completed`) và `_stopwatch` sống
  trong `_WordPlayScreenState` nên route đè lên giữ nguyên ván và đồng hồ;
  thay route là mất cả hai. Route zoom là **route opaque** (màn Words
  không phải vẽ lại dưới zoom) và **không đụng `SystemChrome`** (không đổi
  thanh hệ thống khi mở/đóng zoom).
- **Cờ chặn chạm kép (cơ chế cố định, điểm 6 của verdict `7604861464`,
  đính chính ở verdict `7606840162`):** một cờ đang-mở **riêng của màn
  Words** — **khác cờ S3-09** (`_navInFlight` ở `lib/app.dart:211` là
  của app shell; không dùng lại, không sửa cờ đó) — với vòng đời ghim
  cứng: cờ **bật trước khi push** route zoom, và **nhả trong `finally`**
  sau khi lời gọi push hoàn tất (tức khi route zoom đã pop) — không nhả
  ở chỗ nào khác. Handler mở zoom kiểm tra theo thứ tự: widget còn
  `mounted`, ván **chưa** xong (`_completed == false`), cờ đang tắt —
  thiếu một điều kiện là không mở; và **sau mọi `await`** trong đường mở
  zoom phải **kiểm lại `mounted` và `_completed`** trước khi hành động
  tiếp (ván có thể hoàn thành hoặc widget có thể bị tháo trong lúc chờ).
  Hai chạm nhanh liên tiếp chỉ mở **một** route zoom. Và **không mở zoom
  khi ván đã xong**: sau hoàn thành, chạm tranh không làm gì (màn hoàn
  thành là điểm đến, không phải zoom).
- **Cờ bật thì handler chip cũng đứng im (bổ sung ở verdict
  `7608754417`):** trong lúc cờ đang bật (route zoom vừa push, chưa
  pop), **handler chạm chip `_pick`/`_return` cũng bỏ qua** — không
  chọn chip, không trả chip, không bắn hoàn thành. Lý do có bằng chứng
  code: đường hoàn thành của Words ở `lib/app.dart` chạy
  `Navigator.of(context).pushReplacement(...)` (khối `app.dart:738–748`,
  lời gọi ở dòng 748) — nếu người chơi chạm chip cuối làm ván xong
  **đúng lúc route zoom vừa được push**, `pushReplacement` sẽ thay
  chính route zoom vừa push bằng màn hoàn thành, và route Words bên
  dưới mất trạng thái điều hướng đúng. Cờ chặn cả hai cửa (mở zoom và
  chạm chip) trong cùng khoảng chờ thì đường hoàn thành không thể chen
  vào giữa push và pop của zoom.
- Đồng hồ trong lúc zoom mở: **chạy tiếp** (§0.3 đã chốt). Vì đồng hồ
  chạy tiếp và route chỉ đè lên, mở/đóng zoom không được reset, dừng hay
  trừ thời gian; vị trí cuộn của vùng chữ cũng phải nguyên vẹn sau khi
  đóng zoom. Test WAF-T1-04 ghim cả ba: trạng thái ván, elapsed, vị trí
  cuộn. Để test tiêm được thời gian, feat phải có **điểm tiêm stopwatch
  `@visibleForTesting`** trên màn Words (cùng khuôn điểm tiêm của UI-3)
  cho phép tiêm **stopwatch giả** có elapsed điều khiển được và đọc được
  trạng thái đang chạy — WAF-T1-04 assert bằng stopwatch giả đó (điểm 5
  của verdict `7604861464`). **Đặc tả stopwatch giả ghim cứng (verdict
  `7606840162`):** lớp giả **`implements Stopwatch`** (không phải
  subclass/mock lỏng), có hàm **`advance(Duration)` chỉ cộng vào elapsed
  khi `isRunning` đang đúng** — advance lúc đồng hồ dừng là không đổi
  elapsed, đúng ngữ nghĩa Stopwatch thật; WAF-T1-04 assert thêm
  **`isRunning` vẫn đúng sau khi đóng zoom** (đồng hồ không bị dừng lén
  ở bất kỳ điểm nào của đường mở/đóng zoom). **Ba hàm điều khiển của
  lớp giả cũng phải chạy đúng ngữ nghĩa dart:core (verdict
  `7608754417`):** `start()` bắt đầu/nối tiếp việc đếm, `stop()` giữ
  nguyên elapsed và dừng đếm, và **`reset()` đưa elapsed về 0 nhưng
  giữ nguyên trạng thái chạy** — đang chạy thì sau `reset()` vẫn đang
  chạy (chỉ số bắt đầu lại từ 0), đang dừng thì vẫn dừng; cài `reset()`
  thành "về 0 và dừng" là sai ngữ nghĩa Stopwatch thật và bị mutant
  bắt ở WAF-T1-04. **Vì sao phải tiêm đồng hồ giả thay vì dùng
  Stopwatch thật rồi `pump`:** `_now()` của Stopwatch là hàm
  **`external`** (`dart-sdk/lib/core/stopwatch.dart:138` trong SDK
  Flutter 3.50.1 / Dart 3.14.0) — nó đọc đồng hồ thật của hệ thống,
  nên thời gian giả của tester (`pump(Duration)` / fake async) **không
  điều khiển được** elapsed của Stopwatch thật; test bằng đồng hồ thật
  sẽ là test chờ thời gian thật, không tất định.
- Zoom: `InteractiveViewer` (pinch + kéo, có sẵn trong Flutter) với
  **`minScale` 1, `maxScale` 4** (đã chốt, §0.6) +
  `TransformationController` nối chạm đúp (InteractiveViewer không tự
  có double-tap). **Quy tắc scale gồm BA hành vi riêng — không gộp
  (đính chính ở verdict `7608754417`; bản trước gộp chạm đúp và nút +
  thành một công thức là SAI):**
  - **Chạm đúp:** `s' = (s ≥ 4) ? 1 : min(4, 2 × s)` — 1→2→4, và
    **chỉ chạm đúp** ở s ≥ 4 mới quay về 1 (4→1).
  - **Nút phóng (+, nhãn "Zoom in"):** `s' = min(4, 2 × s)` — 1→2→4,
    và **vô hiệu khi s ≥ 4**: `onPressed` là `null` và nút khai
    semantics ở trạng thái **disabled**; bấm nữa (kể cả qua TalkBack)
    không đổi scale, **không quay về 1**.
  - **Nút thu (−, nhãn "Zoom out"):** `s' = max(1, s / 2)` — 4→2→1,
    và **vô hiệu khi s ≤ 1**: `onPressed` là `null`, semantics
    **disabled**; scale giữ nguyên 1.
  Ba quy tắc này là ba hành vi phân biệt được bằng test (WAF-T1-05
  assert từng chuỗi riêng); cài một công thức chung cho cả chạm đúp
  lẫn nút + là mutant phải bắt. Căn cứ trần 4:
  play 1600 px trên màn ~1080 px vật lý thì phóng quá ~2–3× chỉ phóng
  mờ, nhưng phóng to vật lý vẫn có lợi cho người mắt yếu.
- **Tắt hoạt ảnh khi hệ thống yêu cầu:** khi `disableAnimations` hoặc
  `accessibleNavigation` bật, mở/đóng zoom không chạy hoạt ảnh chuyển
  route (hiện trạng thái cuối ngay, lệ UI-3). WAF-T1-05 có ca riêng cho
  cả hai cờ này và assert route zoom vẫn **`opaque`** trong cả hai ca
  (tắt hoạt ảnh không được đổi tính đục của route).
- Ảnh trong zoom: **play trọn**, biểu thức ghim cứng:
  **`AssetImage('content/${asset.playPath}')`** — không bọc
  `ResizeImage`, không trần nào khác (giải mã max 9,5 MiB —
  `maps_1_06`). **Nơi dựng ghim (verdict `7608754417`):** màn Words
  **tự dựng** biểu thức này từ **`widget.asset.playPath`** ngay trong
  đường dựng route zoom của chính nó — không nhận một `ImageProvider`
  làm sẵn truyền từ app shell (app shell chỉ cấp ảnh màn chính theo
  §2.4); WAF-T1-02 assert provider của ảnh trong zoom đúng là
  `AssetImage` mang tên `content/<playPath>` và **không phải
  `ResizeImage`**. **Play trọn chỉ nằm trong zoom**; ảnh ở màn chính theo
  §2.4.
- **Nút điều khiển của màn zoom (điểm 10 của verdict `7604861464`):**
  nút đóng và nút phóng/thu (§0.6) nằm trên một **thanh nền đục bằng
  token `surface`/`disc`** (không để nút trôi trên tranh, không nền
  trong suốt); mỗi nút **≥56 dp**, khoảng cách giữa các nút **≥12 dp**
  (vùng chạm và khoảng cách theo **rubric §5.1** + `thresholds.yaml`;
  WAF-T1-09 assert cả ba số này và tính đục của nền).
- Đóng zoom: nút đóng rõ ràng ≥56 dp có nhãn (§2.5) + Back hệ thống; chạm
  đúp không đóng (tránh đóng nhầm khi đang phóng).
- Nền màn zoom: **đã chốt — token `surface` theo theme** (không đen
  thuần): zoom là một màn của game, theo cùng ngôn ngữ token Variant A
  hai chế độ; ở theme Tối nó tự nằm trong trần luminance nền 0,03 của
  UI-2.

### 2.3 Hai cột — iPad ngang / PC **và điện thoại ngang**

- **Định nghĩa điểm gãy (chốt):** bố cục **hai cột** khi
  (`w > h` **và** `w ≥ 834`) **hoặc** (`w > h` **và** `h < 480`); ngoài
  hai trường hợp đó là một cột. Nhánh `h < 480` là cho **điện thoại
  ngang** (568×320, 844×390): màn thấp ngang mà giữ tranh ghim trên +
  chữ dưới thì vùng chữ không đạt R2, nên điện thoại ngang cũng hai cột
  — tranh cột trái, câu/bank cột phải. 834×1112 **dọc giữ một cột** như
  điện thoại phóng to (điểm gãy xét cả hướng, không chỉ bề rộng — test
  WAF-T1-08 ghim cả bốn kích thước: 1112×834, 834×1112, 568×320,
  844×390). **Hàm điểm gãy ghim tên/chữ ký/đường dẫn (verdict
  `7606840162`):** `bool wordPlayUsesTwoColumns(Size size)` trong
  **`lib/features/word_play/word_play_layout.dart`** — mọi nơi cần biết
  "hai cột hay một cột" gọi đúng hàm này (§7), test gọi trực tiếp hàm
  này. **Bảng biên ghim — unit test phải assert đúng từng ô (không chỉ
  "ngay dưới/trên"):** **834×833 → hai cột** (w > h, w = 834 trúng
  nhánh ≥ 834); **834×834 → một cột** (w = h, không phải ngang);
  **833×480 → một cột** (w < 834 và h = 480 không < 480); **833×479 →
  hai cột** (nhánh h < 480); **800×600 → một cột** (điểm 9 của verdict
  `7604861464`: w > h nhưng w < 834 và h ≥ 480 — cả hai nhánh đều không
  trúng). Lệch một ô biên là đỏ. **Ghi blast radius của ô 800×600:**
  bề mặt mặc định 800×600 của flutter_test là nơi một loạt test khóa
  đang chạy — **WID-WP-01..07, 09, 10, 13..16, 18** (trong
  `word_play_test.dart`) và **UI2-T2-05** (trong
  `theme_invariance_test.dart`). Các test này dựng màn Words ở
  800×600 nên bố cục chúng thấy đổi theo hàm điểm gãy, nhưng **phần
  lớn không tự đỏ** (khẳng định của chúng là hành vi; UI2-T2-05 chỉ
  so Sáng với Tối). Nguy cơ thật: golden `word_play.png` tạo lại ở
  800×600 sẽ **khóa luôn bố cục sai** nếu hàm trả hai cột ở ô này;
  chốt chặn là hai ca 800×600 của WAF-T1-08: ca widget "800×600:
  một cột" và ô unit test hàm điểm gãy 800×600 → `false` — đó là lý
  do ô này ghim riêng dù nó không nằm sát
  biên nào (đính chính ở verdict `7610637073`: bản trước ghi "sẽ làm
  đỏ hàng loạt test khóa" là sai).
- Điểm gãy cài bằng **một hàm điểm gãy dùng chung** duy nhất (§7) — mọi
  nơi cần biết "đang hai cột hay một cột" gọi cùng hàm đó, để LAND-1
  (§0.8) dùng lại thay vì phát minh điểm gãy thứ hai.
- Khung tranh ở dọc rộng (iPad dọc): **không trần dp tuyệt đối** (§0.4
  đã chốt bỏ trần) — cùng tỉ lệ/cơ chế như điện thoại.
- 1112×834 ngang: tranh cột trái (contain, căn
  giữa dọc, tên tranh dưới tranh), câu + bank cột phải cuộn độc lập. Căn cứ
  số: tranh trung vị AR 1,262, cột tranh ~612–667 dp cho tranh cao ~483 dp
  trong thân ~778 dp — vừa. **Tỉ lệ cột: HOÃN CÓ CƠ CHẾ (verdict
  `7608754417` — "chốt bằng golden" không phải cơ chế):** feat được
  chọn tỉ lệ cột tranh **trong khoảng [55%, 60%]** bề rộng thân màn;
  **WAF-T1-08 assert tỉ lệ thực đo được nằm trong khoảng này**; giá
  trị cụ thể feat chọn được **Paul duyệt qua golden
  `word_play_wide.png`** ở chồng test/feat (chỗ duyệt ghi ở bảng §7).
  Ngoài khoảng là đỏ, trong
  khoảng là quyền của feat — không ghim một số chết ở contract này.
  **Cách đo tỉ lệ ghim cứng (verdict `7610637073`):** tỉ lệ cột =
  **bề rộng rect của cột trái chia cho bề rộng thân màn trong
  SafeArea** — WAF-T1-08 đo đúng cách này, không đo theo bề rộng toàn
  màn hình hay rect của widget con bên trong cột.
- **Điện thoại ngang (nhánh `h < 480`): hai cột chia đều 50/50** bề
  rộng (ghim, verdict `7606840162`; đo trong SafeArea như §2.3: rect
  cột trái và rect cột phải rộng bằng nhau, lệch ≤ 1 dp) — màn thấp
  không đủ chỗ cho tỉ lệ
  55–60% của nhánh rộng; **nhánh `h < 480` thắng nhánh bề rộng: chia
  50/50 kể cả khi w ≥ 834** (ví dụ 844×390 — verdict `7610637073`);
  tranh cột trái contain trong nửa của nó, tên
  dưới tranh, câu/bank cột phải cuộn độc lập như nhánh rộng.
- Rộng hơn nữa (PC): **đã chốt — WORDS-1 không đặt trần bề rộng nội
  dung** (điểm chốt của verdict `7604861464`); câu hỏi trần bề rộng PC
  ghi vào **hàng đợi LAND-1** trong `harness/MUSE_STEPS.md` (§8), vì
  LAND-1 là bước xử lý bố cục rộng/ngang tiếp theo.
- Thiết kế điểm gãy/hai cột không được mâu thuẫn hướng sửa lỗi tablet
  ngang (LAND-1, §0.8).

### 2.4 Nguồn ảnh + trần giải mã

- Words chuyển từ thumb 600 px sang **play**. **Nguồn ảnh ĐÃ CHỐT trước
  PR test (verdict `7602104588`):** màn chính dùng
  `ResizeImage(playPath, width: 1080)` — đúng biểu thức màn jigsaw
  (`app.dart:600`) và completion đường jigsaw, nên **dùng chung cache
  entry** với hai màn kia cho cùng puzzle; giải mã trung vị 3,5 MiB / max
  6,0 MiB. Lưu ý đã đo: `ResizeImage(width:)` chỉ chặn chiều ngang — tranh
  dọc 962×1600 không bị thu ở trần 1080. **Play trọn chỉ dùng trong zoom**
  (§2.2). Phương án (b) một bản trọn play duy nhất cho cả màn chính lẫn
  zoom đã bị loại: màn chính không cần giải mã 9,5 MiB khi bản 1080 dùng
  chung cache đã đủ nét ở khung §0.4.
- Kết luận có bằng chứng từ draft §2.3: play vốn bị pipeline chặn ở cạnh
  dài 1600 px nên nâng từ thumb lên play **không phải rủi ro bộ nhớ lớn**.
  Về cache tích lũy: **bỏ khẳng định cũ "cache không trần"** (điểm 2 của
  verdict `7604861464`) — `ImageCache` của Flutter có trần mặc định
  **100 MiB / 1000 mục** (source SDK local `painting/image_cache.dart`:
  `_kDefaultSizeBytes = 100 << 20`, `_kDefaultSize = 1000`), và app chưa
  tự đặt trần riêng hay `evict` (grep `lib/` rỗng). Việc tự đặt trần +
  evict đã chốt TÁCH (§0.5(c)); bước này chỉ đo PSS trên A23 (§6), không
  kết luận bộ nhớ từ phép tính.
- Completion đường Words dùng cùng biểu thức đã chốt ở mục này (§0.5(a)
  đã gộp), hết bất nhất 600/1080 trong cùng màn hoàn thành.

### 2.5 TalkBack / Semantics

- **Bộ nhãn ĐÃ CHỐT (verdict `7604861464`)** — dùng nguyên văn, không
  chờ chốt thêm: khung tranh là nút có nhãn **"Artwork: <title>"** (chỉ
  tên tác phẩm, **không nhét hướng dẫn vào nhãn**) và hành động mở zoom
  khai bằng **`onTapHint` = "view full screen"** của semantics. Hiện
  trạng tranh không có nhãn nào là lỗi phải sửa ở bước này, test
  WAF-T1-09 ghim.
- Tên tranh hiển thị vẫn là text riêng: tránh đọc hai lần bằng cách gộp
  semantics hoặc exclude một phía — cơ chế chốt ở PR test, test ghim kết
  quả (mỗi tên tác phẩm xuất hiện đúng một lần trong cây semantics).
- Màn zoom: nút đóng nhãn **"Close artwork"**, nút phóng to nhãn
  **"Zoom in"**, nút thu nhỏ nhãn **"Zoom out"** (đã chốt, nguyên văn);
  tranh trong zoom có nhãn tên tác phẩm; các nút là control ≥56 dp (§0.6
  đã chốt có trong v1) trên thanh nền đục (§2.2).
- Giữ nguyên bất biến S2-04 (§1): nhãn chip theo vùng+vị trí, hai vùng
  container, notice live region, thông báo hoàn thành.

## §3 — Analytics, điều hướng, dữ liệu

Không đổi: sự kiện start bắn ở điểm điều hướng (`lib/app.dart` quanh
478–490), `onCompleted(elapsed)` đúng một lần khi ghép đúng, DAO/DB,
engine word (`Sentence`/`validator` không chạm), nội dung/manifest (đợt
soát 125 câu Words là việc riêng của điều phối, ngoài bước này — §11).
Zoom là route phụ: **ĐÃ CHỐT — không thêm sự kiện analytics** cho
mở/đóng zoom (verdict `7604861464`; hợp đồng analytics S4-01 đang khóa,
không mở lại ở bước này). Điều hướng vào Words và thoát Words không
đổi (zoom chỉ là route đè lên, Back đóng zoom trước).

## §4 — Test mới (viết trước, ID tiền tố WAF- — đã chốt ở §0.1)

File mới ghim cứng tên:
**`test/features/word_play/word_play_artwork_test.dart`** (không còn là
"đề xuất", không đổi tên ở PR test). **Mỗi test ghi lỗi cài sẵn (mutant) nó phải
bắt** — bài học verdict UI-3: test không nêu mutant là test có nguy cơ
xanh rỗng. Dữ liệu dùng câu/tranh thật từ manifest như ghi từng mục.

**Vệ sinh trạng thái giữa các test (đã kiểm trên SDK Flutter
3.50.1):** flutter_test không tự trả `tester.view` (bề mặt,
devicePixelRatio, padding) hay `tester.platformDispatcher` (cờ trợ
năng) giữa các test trong cùng một file. Mọi test trong
`word_play_artwork_test.dart` đổi các giá trị đó phải trả lại bằng
`addTearDown` ngay trong test. **Mọi ca có kích thước ghim đặt bề
mặt tường minh, kể cả ca "800×600: một cột" của WAF-T1-08** — không
dựa vào bề mặt mặc định 800×600.

- WAF-T1-01 — **Hình học tranh + R3:** ở 390×844, dùng fixture
  **`space_1_09`** (câu 31 token — fixture ghim của bước này): tranh
  hiện `contain` trọn ngang trong khung, tỉ lệ render bằng tỉ lệ gốc,
  khung đúng trần §0.4; cộng kiểm **R3 ở đúng kích thước này, chữ
  100%**: assert **ít nhất 2 hàng chip của word bank nằm trọn trong
  viewport của vùng cuộn tại offset cuộn 0** (rect của mọi chip thuộc
  hai hàng đầu nằm hoàn toàn trong rect viewport — "nhìn thấy một
  phần" không tính). Cộng **ca R5 ở đúng kích thước này**: dựng lại
  với **inset SafeArea khác 0** (padding trên/dưới giả lập) và assert
  khung tranh + vùng cuộn nằm trọn trong vùng an toàn (§2.1 R5).
  *Mutant phải bắt:* đổi lại `BoxFit.cover` hoặc khung 64×64 → đỏ;
  khung phình ăn hết vùng chữ (bank còn <2 hàng trọn) → đỏ; bỏ
  `SafeArea` (khung bị inset đè) → đỏ ở ca R5.
- WAF-T1-02 — **Nguồn ảnh:** dựng **shell thật với loader giả** như
  khuôn `test/features/app_shell/word_completion_flow_test.dart` (manifest
  giả qua `AssetLoader` thật), vào màn Words và so **imageProvider +
  width**: provider của màn Words phải là `ResizeImage` trên `playPath`
  với **width 1080** (§2.4 đã chốt), không phải thumb; và
  **`CompletionScreen.image` ở đường Words** (sau khi hoàn thành một ván
  qua shell) cũng phải là cùng biểu thức đó (S4-05 §6 đã thay, §1).
  Cộng **assert ảnh trong zoom**: mở zoom từ màn Words, provider của
  ảnh trong route zoom phải là **`AssetImage` mang tên đúng
  `content/<playPath>`** của asset đang chơi và **không phải
  `ResizeImage`** (nơi dựng ghim ở §2.2 — màn Words tự dựng từ
  `widget.asset.playPath`).
  *Mutant:* nối lại `_thumbImage` (600) ở một trong hai đường → đỏ;
  bọc ảnh zoom bằng `ResizeImage` hoặc cấp ảnh zoom bằng provider
  truyền từ shell thay vì tự dựng → đỏ.
- WAF-T1-03 — **Tranh ghim:** kích thước ghim **390×844**, câu 31 token
  thật (`space_1_09`): ghi **rect của khung tranh trước khi cuộn**,
  cuộn vùng chữ tới cuối, assert **rect khung tranh sau cuộn bằng đúng
  rect trước cuộn** (bằng nhau từng cạnh, không chỉ "còn trong
  viewport") và tên tranh vẫn hiện. *Mutant:* gộp lại một scroll chung
  → đỏ.
- WAF-T1-04 — **Zoom giữ ván + đồng hồ + vị trí cuộn:** tiêm **stopwatch
  giả** qua điểm tiêm `@visibleForTesting` (§2.2) — elapsed điều khiển
  được theo bước Δ xác định, đọc được trạng thái đang chạy; chọn vài
  token (và gây notice nếu dựng được), cuộn vùng chữ tới một vị trí khác
  đầu, mở zoom, đóng — board, thứ tự chip đã chọn, notice và **vị trí
  cuộn** y nguyên; **assert đồng hồ bằng số chính xác**: stopwatch giả
  theo đặc tả §2.2 (`implements Stopwatch`, `advance` chỉ cộng khi
  `isRunning`); trong lúc zoom mở, stopwatch giả vẫn **đang chạy**
  (`isRunning` đúng) và sau khi đóng zoom **elapsed == e0 + Δ** (e0 =
  elapsed ngay trước khi mở, Δ = thời gian giả cho trôi qua đoạn zoom)
  — không chỉ "≥" hay "không về 0"; assert thêm **`isRunning` vẫn đúng
  ngay sau khi đóng zoom**; hoàn thành ván sau đó vẫn `onCompleted`
  đúng một lần với elapsed đó. Cộng **assert ngữ nghĩa dart:core của
  chính lớp giả** (đặc tả §2.2): `advance` khi đang dừng không đổi
  elapsed; **`reset()` đưa elapsed về 0 nhưng giữ trạng thái chạy**
  (đang chạy → vẫn chạy, đang dừng → vẫn dừng).
  *Mutant:* `pushReplacement`, dựng lại State, reset stopwatch khi mở
  zoom, **tạm dừng stopwatch khi zoom mở**, **`reset()` của lớp giả
  dừng luôn đồng hồ** (sai ngữ nghĩa dart:core), hoặc vùng cuộn bị đưa về đầu
  → đỏ.
- WAF-T1-05 — **Zoom thật sự phóng + chặn mở sai:** scale của
  `TransformationController` đi đúng **ba quy tắc riêng của §2.2**,
  assert từng chuỗi riêng: **chạm đúp: 1→2→4→1** (chỉ chạm đúp ở 4
  mới về 1); **nút + ("Zoom in"): 1→2→4 rồi VÔ HIỆU** — ở scale 4,
  assert `onPressed` của nút là `null` (và nút ở trạng thái semantics
  disabled) và kích hoạt nữa cũng không đổi scale (không về 1);
  **nút − ("Zoom out"): 4→2→1 rồi VÔ HIỆU** — ở scale 1, `onPressed`
  là `null`/disabled và scale giữ 1. **Cơ chế phát cho nút đã vô
  hiệu ghim riêng (verdict `7610637073`):** dùng `tester.tap` hoặc
  assert nút **không có `SemanticsAction.tap`** — không phát bằng
  `tester.semantics.tap` cho nút disabled vì nó ném `StateError`.
  Nút
  đóng và Back hệ thống đều đóng được zoom. **Chặn mở sai:** hai tap mở
  zoom **liền nhau không pump ở giữa** → `NavigatorObserver` ghi
  **`didPush` đúng 1 lần** (cờ chặn chạm kép §2.2 — cờ riêng của màn
  Words, khác cờ S3-09); **cơ chế phát hai tap ghim cứng: dùng
  `tester.semantics.tap`** — không dùng `tester.tap`, vì cú `tap` thứ
  hai bị Navigator nuốt (`_cancelActivePointers`) nên nếu phát bằng
  `tester.tap` thì mutant "không có cờ" vẫn xanh rỗng; đóng zoom xong (cờ đã nhả ở `finally`) thì
  chạm lại mở lại được đúng một route; sau khi ván `_completed`, chạm
  tranh **không** mở zoom. Cộng **ca cờ chặn cả handler chip (§2.2)**:
  dựng ván còn đúng một chip cuối là hoàn thành; **chạm khung tranh
  (mở zoom, cờ bật) rồi chạm chip cuối ngay, không pump xen giữa —
  cả hai chạm phát bằng `tester.semantics.tap`** (ghim ở verdict
  `7610637073`: sau khi route zoom push, cú pointer tap bị Navigator
  nuốt qua `_cancelActivePointers`, nên phát bằng `tester.tap` thì
  mutant "cờ chỉ chặn mở zoom, không chặn `_pick`" vẫn xanh rỗng) —
  assert **`onCompleted` không bắn** và ván chưa hoàn thành (handler
  `_pick` bị cờ chặn); **cộng assert cho `_return` trong cùng ca:**
  khi cờ đang bật, chạm một chip đang nằm ở hàng câu (phát bằng
  `tester.semantics.tap`) **không làm hàng câu đổi** — chip không bị
  trả về bank (handler `_return` bị cờ chặn); đóng zoom, chạm lại chip cuối thì hoàn thành
  bình thường đúng một lần. Cộng **hai ca cờ hệ thống**: bật ở cấp
  nền tảng trước `pumpWidget` bằng
  `tester.platformDispatcher.accessibilityFeaturesTestValue`
  (`FakeAccessibilityFeatures(disableAnimations: true)`, rồi
  `FakeAccessibilityFeatures(accessibleNavigation: true)`), mỗi ca
  kèm `addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue)`
  như thứ tự chụp của WAF-T1-10 (flutter_test không tự xoá cờ này
  giữa các test), không bọc `MediaQuery` riêng quanh `home` —
  mở/đóng zoom
  hiện trạng thái cuối ngay và route zoom vẫn **`opaque == true`**
  trong cả hai ca. *Mutant:* InteractiveViewer không nối controller,
  double-tap không làm gì, **gộp chạm đúp và nút + thành một công thức
  (nút + ở 4 quay về 1)**, **nút biên không vô hiệu** (ở 4 nút + vẫn
  bấm được, ở 1 nút − vẫn bấm được), thiếu cờ chặn (hai tap không pump mở hai route, `didPush` = 2), **cờ chỉ chặn mở
  zoom mà không chặn `_pick`/`_return`** (ca chip cuối: `onCompleted`
  bắn trong lúc zoom vừa push), cờ
  không nhả sau khi pop (không mở lại được), nhả cờ sớm trước khi pop,
  vẫn mở zoom sau hoàn thành, hoặc route thành non-opaque khi tắt hoạt
  ảnh → đỏ.
- WAF-T1-06 — **Hai đuôi phân bố:** tranh dọc 0,601 (`space_1_02`) và
  panorama 2,424 (`landmarks_1_08`) đều không tràn, không bị cắt, khung
  đúng trần §0.4. *Mutant:* khung theo AR cố định 4:3 hoặc `BoxFit.fill`
  → đỏ.
- WAF-T1-07 — **Stress chữ to:** 320×568, chữ 200% — fixture ghim: **câu
  31 token cố định** (`space_1_09`) và **tên dài nhất `landscapes_1_10`
  (145 ký tự, bị ellipsis ở 2 dòng theo R1 nhưng không overflow)**; kiểm
  các ràng buộc **R1, R2, R4** ở kích thước này (R1: assert `maxLines
  == 2` + ellipsis trên widget tên; R2: vùng cuộn ≥ 1/3 thân màn theo
  đúng bất đẳng thức ngân sách §2.1 đọc thành chuỗi: **khung ≤ 204,8 dp
  (= 40% × B) và tên = 96 dp và tổng đệm dọc ≤ 40 dp, nên vùng cuộn
  = B − khung − tên − đệm ≥ 512 − 204,8 − 96 − 40 = 171,2 dp, và
  171,2 dp ≥ B/3 ≈ 170,7 dp** (ở B = 512); R4: assert vùng cuộn là đúng một
  **`SingleChildScrollView`** và **đủ 31 key `pool_0`..`pool_30` tìm
  thấy ngay trước khi cuộn** — chip dựng hết, không lazy); không
  exception/overflow bố cục, mọi chip tới được bằng cuộn vùng chữ,
  khung tranh vẫn nguyên trần (không thu theo text scale, §2.1), nút mở
  zoom vẫn chạm được, notice hiện đủ chiều cao chữ với chiều cao tối
  thiểu một dòng (không còn bị `SizedBox` 20 dp cắt — §1). Cộng **vòng
  qua cả 125 câu thật** ở cùng kích thước stress: không câu nào gây
  overflow/exception bố cục. *Mutant:* bỏ `Expanded`/vùng cuộn riêng,
  ghim lại notice 20 dp, đệm dọc phình quá 40 dp, tên để 1 dòng tràn,
  hoặc vùng cuộn thành lazy (`ListView.builder` — key `pool_*` cuối
  không tồn tại trước khi cuộn) → đỏ.
- WAF-T1-08 — **Hai cột (cả tablet và điện thoại ngang):** 1112×834:
  tranh cột trái, câu/bank cột phải, hai vùng không chồng nhau, cuộn cột
  phải không kéo tranh; cộng **assert tỉ lệ cột tranh nằm trong
  [55%, 60%]** bề rộng thân màn (cơ chế hoãn của §2.3 — feat chọn giá
  trị trong khoảng, Paul duyệt qua golden `word_play_wide.png`), **đo
  theo cách đã ghim ở §2.3: bề rộng rect cột trái chia bề rộng thân
  màn trong SafeArea**.
  834×1112: vẫn một cột. **800×600: một cột**
  (điểm 9 của verdict `7604861464`). **568×320 và 844×390 (điện thoại
  ngang, nhánh `h < 480` của điểm gãy §2.3): hai cột chia 50/50**, kiểm
  ở **cả chữ 100% và chữ 200%** — không overflow, chip tới được, tranh
  cột trái còn nhìn được. Cộng **ca R5 ở 844×390**: dựng với **inset
  SafeArea khác 0** và assert hai cột nằm trọn trong vùng an toàn
  (§2.1 R5). Cộng **unit test trực tiếp hàm
  `wordPlayUsesTwoColumns(Size)` (§2.3) ở đúng bảng biên đã ghim**:
  834×833 → `true`, 834×834 → `false`, 833×480 → `false`, 833×479 →
  `true`, 800×600 → `false`. *Mutant:* điểm gãy chỉ theo bề rộng (iPad
  dọc bị hai cột), thiếu nhánh `h < 480` (điện thoại ngang bị một cột
  dọc), **tỉ lệ cột tranh ngoài [55%, 60%] ở 1112×834**, hoặc **sai
  đúng một ô biên của bảng — viết theo từng ô: 834×833 thành một cột;
  834×834 thành hai cột; 833×480 thành hai cột; 833×479 thành một
  cột** (bốn ô này là lệch một đơn vị tại biên); **riêng 800×600
  thành hai cột là sai nhánh, không phải lệch một đơn vị** (cả hai
  nhánh đều không trúng ở ô này; ô này cùng ca widget "800×600: một
  cột" là chốt chặn cho golden 800×600 theo §2.3) → đỏ.
- WAF-T1-09 — **Semantics + hình học nút zoom:** nút khung tranh có nhãn
  đúng **"Artwork: <title>"** và `onTapHint` đúng **"view full screen"**
  (§2.5 đã chốt); nút đóng nhãn **"Close artwork"**, nút phóng/thu nhãn
  **"Zoom in"** / **"Zoom out"**; tên tác phẩm xuất hiện đúng một lần
  trong cây semantics; hai vùng chip giữ nhãn S2-04; cây Sáng = Tối.
  Cộng assert hình học theo **rubric §5.1** (vùng chạm và khoảng cách
  theo `thresholds.yaml`): mỗi nút của thanh zoom **≥ 56×56 dp**,
  **khoảng cách giữa các nút ≥ 12 dp**, và thanh nút có **nền đục**
  (màu token có alpha = 1, không trong suốt/bán trong suốt). *Mutant:*
  tranh không nhãn như hiện tại, tên bị đọc hai lần, hướng dẫn bị nhét
  vào nhãn thay vì `onTapHint`, nhãn nút khác chữ đã chốt, nút nhỏ hơn
  56 dp, nút cách nhau dưới 12 dp, hoặc nền thanh bán trong suốt → đỏ.
- WAF-T1-10 — **Golden các trạng thái MỚI (không trùng golden đã khóa):**
  golden `word_play.png` (WID-WP-09) và `word_play_dark.png`
  (UI2-T5-07) thuộc §5 — tạo lại ở đó, **không** dựng lại ở test này.
  Test này chỉ chụp hai trạng thái chưa có golden nào: **màn zoom**
  (`test/goldens/word_zoom.png`, **390×844, Sáng**, scale 1) và **bố
  cục hai cột** (`test/goldens/word_play_wide.png`, 1112×834, Sáng).
  **Khuôn chụp ghim (đính chính ở verdict `7610637073`):** cả hai
  golden chụp bằng **code cục bộ trong chính
  `word_play_artwork_test.dart`** (`word_play_wide.png` qua helper
  chép khuôn `shot()` của §5.1; `word_zoom.png` theo thứ tự riêng
  ghim dưới đây) —
  **không gọi được `shot()`** vì nó là hàm cục bộ nằm trong `main()`
  của `ui2_dark_goldens_test.dart`, không import được. **Font thật
  bắt buộc:** `setUpAll` của file test mới nạp **Fraunces và Atkinson
  Hyperlegible bằng `FontLoader`** đúng như
  `ui2_dark_goldens_test.dart:151–161` (helper `_loadFamily` của file
  đó: `FontLoader` + `rootBundle.load` từng file ttf + `load()`) —
  golden chụp bằng font giả/font thay thế là không đạt. Riêng từng
  golden: **`word_play_wide.png`** ở 1112×834 chụp bằng helper cục bộ
  theo khuôn `shot()` (đặt bề mặt 1112×834, pumpWidget, pump,
  `runAsync` 30 ms, pump, không tiến thời gian giả); ảnh màn chính
  là `MemoryImage` PNG 1×1 như UI2-T5-07 — không dùng asset play
  thật với chờ 30 ms.
  **`word_zoom.png` KHÔNG chụp bằng khuôn `shot()`** (khuôn đó không
  có bước mở zoom, lại chờ 30 ms trước khi mở, và route zoom có
  chuyển cảnh) — thứ tự chụp ghim riêng: **đặt bề mặt 390×844,
  devicePixelRatio 1.0 → bật `disableAnimations` ở cấp nền tảng:
  `tester.platformDispatcher.accessibilityFeaturesTestValue = const
  FakeAccessibilityFeatures(disableAnimations: true)` kèm
  `addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue)`
  (không bọc `MediaQuery` riêng quanh `home` — route zoom push trên
  Navigator gốc không thấy cờ đó) → `pumpWidget` (MaterialApp, theme
  Sáng `buildPaperFoxTheme(PaperFoxTokens.light)`, màn Words với
  fixture `playPath` thật, ví dụ `a1p1`) → `pump` →
  mở zoom bằng `tester.semantics.tap` lên khung tranh (finder ngữ
  nghĩa, ví dụ `find.semantics.byLabel('Artwork: <title>')` —
  semantics đã bật sẵn vì `testWidgets` mặc định
  `semanticsEnabled: true`, nên không gọi `tester.ensureSemantics()`;
  gọi mà không `dispose()` handle thì test đỏ ở cuối với "A
  SemanticsHandle was active at the end of the test") → `pump` →
  `runAsync` chờ
  `precacheImage(AssetImage('content/<playPath>'))` xong → `pump` →
  chụp**; không có bước `runAsync` 30 ms của `shot()`. Không tiến
  thời gian giả ở bất kỳ bước nào. Ràng buộc feat
  đi kèm như §5.1: **trạng thái cuối ngay ở t = 0** — sau đúng các
  bước của thứ tự chụp, màn đã ở trạng thái cuối, không còn hoạt ảnh
  hay frame chờ nào chạy tiếp. *Mutant:*
  chụp khi trạng thái chưa phải trạng thái cuối ở t = 0 (còn hoạt ảnh
  chạy) / sai theme / zoom ở scale khác 1 →
  đỏ (golden là test so byte, mutant ở đây là quy trình chụp, ghi rõ).
- WAF-T1-11 — **Thiếu ảnh:** fixture thiếu/lỗi ảnh → khung giấy rỗng đúng
  kích thước, không crash, chạm khung rỗng không mở zoom, ván chơi trọn
  tới hoàn thành được. *Mutant:* errorBuilder trả hộp 0 dp hoặc khung
  rỗng vẫn mở zoom → đỏ.

**Danh sách đỏ kỳ vọng trên nhánh test (liệt kê từng ID):**
**WAF-T1-01, WAF-T1-02, WAF-T1-03, WAF-T1-04, WAF-T1-05, WAF-T1-06,
WAF-T1-07, WAF-T1-08, WAF-T1-09, WAF-T1-10, WAF-T1-11** (hành vi chưa
có: nguồn ảnh, khung/ghim, zoom, hai cột, nhãn tranh, golden mới) cộng
**WID-WP-09** (golden `word_play.png` tạo lại ở §5) và **UI2-T5-07**
(golden `word_play_dark.png` tạo lại ở §5). Thân PR test ghi rõ danh
sách đỏ này và bằng chứng phần khóa còn lại xanh; **đỏ ngoài danh sách
là dừng và báo, không nới danh sách lặng lẽ** (lệ UI-3 §4).

## §5 — Test đã khóa, golden, tests.lock (sửa có kiểm soát, phạm vi ghim)

Đúng các mục sau, không hơn; mọi sửa khóa nằm trong cùng chồng, khóa lại
hash, Paul duyệt PR test (phạm vi dòng cụ thể chốt sau khi đọc kỹ từng
test ở PR test — contract này ghim nguyên tắc và danh sách, không bịa số
dòng chưa đọc lại):

1. **Golden `test/goldens/word_play.png`** (WID-WP-09, trong
   `word_play_test.dart`) và **`test/goldens/word_play_dark.png`**
   (UI2-T5-07, trong `test/theme/ui2_dark_goldens_test.dart`): **cả hai
   PNG tạo lại bằng chính test khóa của chúng, theo đúng khuôn riêng
   của từng test** (điểm 11 của verdict `7604861464`; tả đúng khuôn,
   đính chính ở verdict `7608754417`): WID-WP-09 **không** dùng helper
   `shot()` — nó `pumpWidget` trực tiếp
   `MaterialApp(home: WordPlayScreen(...))` với ảnh test nạp qua
   `tester.runAsync(...)`, `pumpAndSettle()`, rồi
   `matchesGoldenFile('../../goldens/word_play.png')` (chỉ so trên
   Linux, tag `golden`); UI2-T5-07 dùng **helper `shot()` của chính
   file `ui2_dark_goldens_test.dart`**, khuôn của helper đó ghim từng
   bước: **đặt bề mặt 390×844 (devicePixelRatio 1.0) → `pumpWidget`
   (MaterialApp + theme) → `pump()` → `runAsync` chờ thật 30 ms →
   `pump()`** — chỉ vậy, **không tiến thời gian giả** (không
   `pumpAndSettle`, không `pump(Duration)`). Font thật theo cơ chế
   chung của từng file như hiện hành. **Điều kiện kèm theo cho feat
   (bản chặt, khôi phục ở verdict `7608754417`):** màn Words phải ở
   **trạng thái cuối ngay ở t = 0** — tức sau đúng các bước pump của
   khuôn `shot()` ở trên, màn đã là trạng thái cuối: không hoạt ảnh
   nào còn chạy, không frame chờ nào còn treo; feat không được dựa
   vào "pump thêm vài lần nữa rồi cũng tới" — khuôn chụp không có
   bước pump thêm đó. PNG vào bằng tree-sync từ head
   feat như UI-1/UI-2/UI-3. **File `ui2_dark_goldens_test.dart` không
   đổi một byte nào** — chỉ PNG của nó đổi; golden mới của bước này nằm
   ở WAF-T1-10 với tên riêng (`word_zoom.png`, `word_play_wide.png`),
   không trùng hai golden này.
2. **`word_play_test.dart` — danh sách ID tường minh: WID-WP-01, 02,
   03, 04, 05, 06, 07, 08, 10, 11, 12, 13, 14, 15, 16, 17, 18, 20**
   (không có WID-WP-19 — đã bỏ theo Hướng B, verdict `7242884665`, ghi
   trong chính file test): dự kiến xanh nguyên — các khẳng định là hành
   vi (chip, vùng, hoàn thành). **WID-WP-09 KHÔNG nằm trong danh sách
   này** (đính chính ở verdict `7608754417`): nó là golden tạo lại ở
   mục 1 và nằm trong **danh sách đỏ kỳ vọng §4** — liệt kê nó ở cả
   "dự kiến xanh nguyên" lẫn danh sách đỏ là mâu thuẫn, bản trước đã
   mắc lỗi đó. Phải chạy chứng minh ở PR test. Nếu có
   khẳng định nào ghim bố cục cũ (ví dụ tìm tranh 64 dp hay vị trí trong
   scroll chung) thì sửa **có kiểm soát đúng khẳng định đó**, giữ ID, ghi
   rõ trong thân PR test để Opus xác nhận — không sửa lan.
3. **WID-WP-08** (chữ 200% ở 320×568) và **WID-WP-18** (labeled tap
   target): dự kiến xanh nguyên nhưng thuộc diện phải chạy chứng minh vì
   chạm trực tiếp cổng stress của bước này; xử lý như mục 2 nếu đỏ vì ghim
   bố cục cũ.
4. **Test khóa liên quan phải xanh không sửa một byte:**
   `word_completion_flow_test.dart`, `analytics_flow_test.dart`,
   `theme_invariance_test.dart`, `ui1_overflow_test.dart` (đọc `en_word`
   thật — **ghi rõ: file này không có ca nào dựng màn Words**, nó chỉ
   kiểm overflow của các màn khác với dữ liệu `en_word` thật, nên nó
   xanh/đỏ không nói gì về bố cục Words), `puzzle_select_test.dart`,
   engine word (`sentence_test`,
   `validator_test`, `asset_loader_word_test`). Ghi rõ để không nhầm
   phạm vi: các test mode select **WID-WP-10, 11, 12, 17, 20 nằm trong
   chính `word_play_test.dart`** (không nằm ở `puzzle_select_test.dart`;
   **WID-WP-13 không phải test mode select** — nó là test nhãn
   semantics của chip/vùng, bản trước ghi nó vào nhóm mode select là
   sai) — mode select đã TÁCH (§0.5(b)) nên các test đó phải xanh **không
   sửa**, và đỏ ở chúng là lỗi của feat như nhóm này. Nếu bố cục mới
   làm một test trong nhóm này đỏ, đó là lỗi của feat, không phải lý
   do sửa test — trừ khi Opus xác nhận khẳng định đó ghim bố cục cũ.
5. `harness/tests.lock`: cập nhật hash file test sửa (nếu có theo mục
   2–3) + hai golden tạo lại (`test/goldens/word_play.png`,
   `test/goldens/word_play_dark.png`), và **thêm mục mới nêu tên tường
   minh**: file test mới
   **`test/features/word_play/word_play_artwork_test.dart`** cùng hai
   golden mới **`test/goldens/word_zoom.png`** và
   **`test/goldens/word_play_wide.png`**; không xoá mục nào khác.
6. §0.5(a) đã gộp (completion đường Words): **chỉ cho sửa có kiểm
   soát các test completion** có khẳng định về nguồn ảnh đường Words
   (theo đúng nguyên tắc sửa khóa ở mục 2) và ghi vào danh sách đỏ kỳ
   vọng; **golden của completion KHÔNG được đổi một byte nào** —
   nguồn ảnh đổi (thumb 600 → play 1080) không được làm đổi byte
   golden completion, và nếu golden completion đổi byte thì **DỪNG và
   báo issue #2** như điều kiện §8 (đính chính ở verdict `7608754417`:
   bản trước ghi "golden/test bị chạm tới đâu sửa tới đó" là rộng hơn
   §8 và sai). §0.5(b) mode select và §0.5(c) trần cache đã
   chốt TÁCH (§0.5) — **không thuộc sửa khóa của bước này**; không tự mở
   rộng phạm vi trong lúc làm.

## §6 — Maestro và đo máy thật (PERF/PSS)

- **Maestro: không chạm Words — ĐÃ CHỐT** (verdict `7604861464`).
  `.maestro/` hiện chỉ có `persistence_restart.yaml` và
  `store_fake_purchase.yaml`, grep "word" cả hai file = rỗng. Điều kiện
  giữ nguyên: cả hai flow xanh **không sửa một byte**, chạy trên AVD như
  lệ. Bước này **không thêm flow Maestro cho Words** — chốt, không còn
  là điểm mở.
- **Cổng đo trước khi khóa số (đầu chồng feat):** trên Galaxy A23 của
  Paul, ghi `adb shell wm size` + `wm density` vào progress — đây là
  nguồn dp/density duy nhất được dùng để chốt số suy từ máy chuẩn (§0.7).
- **Đo trên A23, profile mode** (AVD chỉ indicative như lệ PERF-03/04):
  (a) mở màn Words với tranh nặng nhất theo hai nghĩa đã đo:
  `landscapes_1_21` (file play nặng nhất, 859 KiB) và `maps_1_06` (giải
  mã lớn nhất, 9,5 MiB) — thời gian tới khung ổn định và p90 frame khi
  cuộn vùng chữ với câu 31 token; (b) mở/đóng zoom + pinch — p90 ≤
  `frame_p90_ms` (16 ms); (c) `dumpsys meminfo` Total PSS theo **chuỗi
  đo cố định** ở mục PERF/PSS ngay dưới (không tự chọn chuỗi khác).
- **PERF/PSS — ĐÃ CHỐT, siết lại ở verdict `7606840162`:** đo hiệu năng
  của bước này **gộp vào cổng §6 này, không tách PERF-05 riêng**.
  **Chuỗi đo cố định:** xen kẽ đúng hai puzzle `landscapes_1_21` ↔
  `maps_1_06`, mỗi vòng = chọn puzzle → Words → mở zoom → hoàn thành,
  lặp **×5 vòng**, ghi Total PSS sau từng vòng. Tổng giải mã của hai
  tranh trong chuỗi **≈ 27,4 MiB**; sau vòng 2 cả hai tranh đã nằm đủ
  trong cache nên **cache ổn định từ vòng 2** — các vòng 3–5 không được
  cộng thêm ảnh mới. **Ngưỡng: Total PSS vòng 5 − vòng 2 ≤ 30 MiB.**
  Vì sao chốt vòng 2 cũ ("vòng 5 − vòng 2 ≤ 30 MiB" không kèm chuỗi)
  là **thiếu dữ kiện** và nay mới có cơ sở: mỗi tranh giải mã
  6,4–15,1 MiB (trung vị 12,4 MiB) tùy bản 1080/trọn, nên một chuỗi tự
  do đổi puzzle mới mỗi vòng cộng ~37 MiB là **cache nạp thêm ảnh mới,
  không phải rò**; và trần cache mặc định 100 MiB đầy quanh vòng 8 ở
  chuỗi đổi puzzle liên tục — chỉ chuỗi cố định hai tranh xen kẽ mới
  tách được "cache ổn định" khỏi "rò thật". **Không đặt ngưỡng PSS
  tuyệt đối mới** — số cũ trong MUSE_STEPS §6 là "Total PSS dưới
  khoảng **250 MB**" (trích đúng nguyên văn nguồn: **MB**, không đổi
  sang MiB) cho máy 2–3 GB RAM, máy chuẩn nay 4 GB, và contract này
  không thay nó.
- **Chuỗi 10 tranh cố định — chỉ để GHI SỐ, không ngưỡng (bổ sung ở
  verdict `7608754417`):** cùng lượt đo §6, chạy thêm một chuỗi cố
  định **10 tranh**: tranh ở **vị trí 1 và vị trí 24** của lần lượt 5
  theme theo thứ tự manifest — **Animals, Landscapes, Space, Maps,
  Landmarks** (vị trí 24 là masterpiece của mỗi theme) — mỗi tranh:
  mở Words → mở zoom → đóng zoom → thoát, ghi Total PSS sau từng
  tranh. **10 image_id ghim tường minh theo thứ tự chuỗi (verdict
  `7610637073`):** `a1p1`, `a1p24`, `landscapes_1_01`,
  `landscapes_1_06`, `space_1_01`, `space_1_24`, `maps_1_01`,
  `maps_1_24`, `landmarks_1_01`, `landmarks_1_24`. **Ghi rõ:
  Landscapes vị trí 24 là `landscapes_1_06`** (masterpiece của theme
  nằm ở vị trí 24) — **không phải `landscapes_1_24`** (tranh đó nằm ở
  vị trí 6, không thuộc chuỗi). Chuỗi này **không có ngưỡng đạt/trượt** ở bước này; toàn bộ
  10 số PSS được ghi vào PR feat và vào mục hàng đợi trần cache ở
  `harness/MUSE_STEPS.md` (§8(iii)) làm **điểm xuất phát đo được**
  cho bước §0.5(c) sau này — bước đó sẽ có chuỗi xuất phát thật thay
  vì bắt đầu từ con số 0.
- **Tiền điều kiện của cả hai chuỗi đo §6 (verdict `7610637073`):**
  bản **profile trên A23 phải có quyền `level1`** — mỗi theme chỉ
  free 2 tranh đầu, nên các tranh vị trí sâu của hai chuỗi đều bị
  khóa nếu chưa có quyền: chuỗi 10 tranh (5 tranh vị trí 24 bị khóa;
  5 tranh vị trí 1 nằm trong 2 tranh free nên không bị khóa) và **cả chuỗi 2 tranh đã chốt ở
  mục PERF/PSS trên** (`landscapes_1_21` ở vị trí 21, `maps_1_06` ở
  vị trí 6). Fake store chỉ chạy ở bản debug nên **không** dùng để
  mở khóa cho lượt đo profile; thiếu quyền `level1` trên máy đo là
  dừng và báo, không đo thiếu tranh rồi ghi số.
- Số đo ghi trong PR feat (lệnh đã chạy + số thật); nghiệm thu máy thật
  là cổng phát hành, không chặn merge (lệ §0.9).

## §7 — Phạm vi file theo PR + CODEOWNERS + nhánh cổng WORDS-1

Tên bước đã chốt là **WORDS-1** (§0.1); bước landscape riêng tên
**LAND-1** (§0.8) — không bước nào trong chồng này được đặt tên khác.

- PR contract: `harness/contracts/WORDS-1.md` (Paul duyệt bằng **lời
  duyệt thống nhất ở đầu §0**: "Paul duyệt §0.1–§0.6 và §0.8, gồm xác
  nhận TÁCH").
- PR test: file test mới §4, sửa khóa §5 (gồm bốn golden qua tree-sync),
  `harness/tests.lock`. Không sửa thresholds trừ khi §0.4 chốt một trần
  cần ghi vào thresholds — nếu có, ghi kèm dẫn lời duyệt.
- PR feat: `lib/features/word_play/word_play_screen.dart` (bố cục +
  khung + vùng cuộn + điểm tiêm stopwatch `@visibleForTesting` §2.2),
  file con cùng thư mục cho màn zoom nếu tách, **hàm điểm gãy dùng
  chung đã ghim tên ở §2.3** (`wordPlayUsesTwoColumns(Size)` trong
  `lib/features/word_play/word_play_layout.dart` — đặt ở thư mục
  word_play để LAND-1 sau này cùng gọi được),
  `lib/app.dart` đúng dòng cấp ảnh Words theo §2.4 và đúng dòng
  completion đường Words (§0.5(a) đã gộp; mode select và trần cache đã
  chốt TÁCH ở §0.5(b)/(c) — **không chạm** ở bước này), `tool/check_e_step.sh` nhánh
  WORDS-1 (định nghĩa dưới) + `tool/evaluate.sh` một dòng,
  `harness/MUSE_STEPS.md` (gồm ba mục hàng đợi ở §8: LAND-1, mode
  select, trần cache + evict — kèm thứ tự WORDS-1 → LAND-1 → UI-4),
  `harness/progress.md`; Paul áp một dòng ci.yml qua web UI (phòng gửi
  link edit đúng nhánh + file hoàn chỉnh như lệ UI-3).
- **Bảng duyệt theo PR** (thay cho ghi chú CODEOWNERS chung — điểm 12
  của verdict `7604861464`): Paul là code owner duy nhất theo
  `.github/CODEOWNERS` hiện hành; không PR nào của bước này sửa
  `.github/CODEOWNERS`. Từng PR cần lời duyệt của Paul trên đúng head
  của nó cho đúng phạm vi sau:

  | PR | Đường chạm chính | Paul duyệt gì trên PR đó |
  |---|---|---|
  | Contract | `harness/contracts/WORDS-1.md` (đường `/harness/contracts/`) | Lời duyệt thống nhất ở đầu §0: §0.1–§0.6 và §0.8, gồm xác nhận TÁCH |
  | Test | file test mới §4, sửa khóa §5, bốn golden qua tree-sync, `harness/tests.lock` (đường `/test/`, `/harness/tests.lock`); cộng `/harness/ux_rubric.md` **chỉ khi** dùng đường dự phòng sửa dòng 49 ở §0.1 và `/harness/thresholds.yaml` **chỉ khi** §0.4 chốt một trần cần ghi vào thresholds — cả hai đường đều có chủ là Paul trong CODEOWNERS hiện hành | Danh sách đỏ kỳ vọng §4 và mọi sửa khóa §5 |
  | Feat | `lib/features/word_play/**`, `lib/app.dart` (đúng dòng §2.4 + §0.5(a)), `tool/check_e_step.sh` + `tool/evaluate.sh` (đường `/tool/`), `harness/MUSE_STEPS.md`, `harness/progress.md` | Nội dung feat đúng contract; **duyệt giá trị tỉ lệ cột feat chọn trong [55%, 60%] qua golden `word_play_wide.png`** (§2.3 — quyết định hoãn ngoài §0, duyệt riêng ở PR này); một dòng ci.yml áp qua web UI trên nhánh feat (đường `/.github/`) |

  **Hai ghi rõ về chủ sở hữu ở hàng feat (verdict `7606840162`, bổ
  sung ở verdict `7608754417`):**
  (i) các đường `lib/**` của hàng feat **không có chủ trong
  `.github/CODEOWNERS` hiện hành** (file đó không có mục `/lib/` nào),
  và **cùng tình trạng không có chủ là hai file sổ của chính hàng feat
  này: `harness/MUSE_STEPS.md` và `harness/progress.md`** (trong
  nhóm `harness/`, CODEOWNERS chỉ có `/harness/contracts/`,
  `/harness/tests.lock`, `/harness/thresholds.yaml`,
  `/harness/ux_rubric.md` — không có mục nào cho hai file sổ này;
  toàn file CODEOWNERS có 13 mục, đối chiếu file thật ở verdict
  `7610637073`) —
  lời duyệt của Paul trên PR feat là duyệt theo luồng làm việc đã chốt,
  không phải duyệt code-owner theo CODEOWNERS, và bước này không tự
  thêm mục `/lib/` hay mục cho hai file sổ vào CODEOWNERS; (ii) **ngoại lệ riêng được phép:**
  sửa đúng **comment doc ở `lib/features/completion/completion_screen.dart:73–76`
  tại main `0b02228`**
  (đoạn mô tả "the thumb on the word path (S4-05 §6)" — thành sai sau
  §0.5(a)) thành mô tả nguồn ảnh mới, **chỉ sửa comment, không sửa code**
  của CompletionScreen; ngoài comment đó, feat không chạm file
  completion. **Cơ chế cập nhật tham chiếu này (lưu ý của verdict
  `7608754417` về PR #119):** PR #119 (hạ nấc PERF-04) cộng ròng 2
  dòng ở hunk đầu của `completion_screen.dart` (phía trên comment
  này); **#119 đã merge (main `fc34ca0`); comment nay ở dòng 75–78
  (đã đối chiếu)** — PR feat khi mở vẫn phải đối chiếu lại vị trí
  thật trên main tại thời điểm đó, sửa đúng comment tại vị trí thật,
  và ghi vị trí đã dùng trong thân PR; không sửa theo số dòng cũ một
  cách mù.
- Không đụng: `content/`, `config/`, DAO/DB, engine word, token/theme,
  `.maestro/`, puzzle select, màn jigsaw (gồm lỗi tablet ngang — bước
  riêng LAND-1, §0.8).

**Nhánh `check_e_step.sh WORDS-1`** (cùng khuôn nhánh UI-3; feat cài đúng
định nghĩa này, không tự nới):

- File phải tồn tại: `lib/features/word_play/word_play_screen.dart`,
  `lib/app.dart`, file test mới §4
  (`test/features/word_play/word_play_artwork_test.dart`),
  `test/goldens/word_play.png`, `test/goldens/word_play_dark.png`,
  `test/goldens/word_zoom.png`, `test/goldens/word_play_wide.png`.
- Không test bị skip trong file test mới (cùng grep `skip:`/`@Skip(`/`markTestSkipped(` như UI-2/UI-3).
- Mọi ID `WAF-T1-01`..`WAF-T1-11` có mặt trong file test mới.
- Cấm `BoxFit.cover` trong `lib/features/word_play/` (bệnh gốc của bước
  này); cấm
  `BackdropFilter|ImageFilter|MaskFilter.blur|ShaderMask|FragmentShader`
  trong `lib/features/word_play/` (lệ UI-3 C4 — zoom không được dùng
  blur/shader để làm hiệu ứng); cấm `Color(0x`/`Colors.` trong
  `lib/features/` (cổng UI-1 giữ nguyên); không `pushReplacement` trong
  file màn Words (bất biến §2.2).
- `harness/tests.lock` có mục cho file test mới
  (`test/features/word_play/word_play_artwork_test.dart`) và từng
  golden nêu tên: `word_play.png`, `word_play_dark.png`,
  `word_zoom.png`, `word_play_wide.png`.
- Không giá cứng trong `lib/` (cổng đứng yên).
- Xanh thì in đúng `check_e_step: OK for WORDS-1`.

## §8 — Điều kiện xong bước này

CI 5/5 trên PR feat và trên main sau merge; `check_e_step.sh WORDS-1` OK;
`verify_tests_lock` OK; **diff `test/` + `tests.lock`
giữa nhánh test và nhánh feat rỗng** (lệ chồng UI-1/UI-2/UI-3); **golden
có sẵn nào ngoài `word_play.png`/`word_play_dark.png` đổi byte thì DỪNG
và báo issue #2** (kể cả golden completion nếu §0.5(a) chạm — tạo lại
golden ngoài danh sách §5 là dừng); Maestro hai flow xanh
không sửa; số đo A23 §6 ghi trong PR feat; **ba mục hàng đợi đã ghi
vào `harness/MUSE_STEPS.md`**: (i) **LAND-1 kèm bằng chứng** (hồ sơ
`ui-queue-tablet-landscape.md` + 4 screenshot) và **kèm câu hỏi trần bề
rộng PC** (§2.3) — thứ tự ghi rõ trong MUSE_STEPS là **WORDS-1 →
LAND-1 → UI-4**; (ii) **mode select** — sửa nguồn thumb 600 trong khung
160 dp (§0.5(b) đã tách); (iii) **trần cache ảnh + evict** — tự đặt
`imageCache.maximumSizeBytes` + evict khi rời màn chơi (§0.5(c) đã
tách; ghi kèm trần mặc định hiện tại 100 MiB/1000 mục **và 10 số PSS
của chuỗi 10 tranh cố định ở §6** để bước sau có điểm xuất phát đo
được, không bắt đầu từ con số 0). Ba mục này không được rơi khỏi hàng đợi; bước 9 trên
main PASS.
Nghiệm thu máy thật (mở Words + zoom trên A23, TalkBack thủ công, phòng
tối/sáng) là cổng phát hành, không chặn merge. Giao diện vào build kế
tiếp theo quyết định build của Paul/điều phối, không tự publish.

## §9 — Hồ sơ lý do (5 trường, rubric §5.2(c))

- **Quyết định:** màn Words đổi từ thumb header 64 dp sang artwork-first:
  tranh play trọn ngang contain trong khung giấy ghim trên, vùng chữ cuộn
  riêng, chạm mở zoom toàn màn hình giữ nguyên ván, hai cột ở ngang rộng.
- **Lý do:** gameplay Words là "nhìn tranh mà đoán câu chữ" — tranh 64×64
  cover từ thumb 600 làm chi tiết câu nhắc tới (mái đỏ, hàng rào, sườn đồi
  ở `landscapes_1_02`) không nhìn được, và scroll chung làm tranh biến mất
  khi cuộn ghép chữ. Paul bắt bệnh này trên máy thật 10/12/2026. Data ủng
  hộ cách chữa: 114/125 tranh ngang, play chỉ 1600 px / ≤9,5 MiB giải mã
  nên tranh lớn không đắt; câu dài nhất 31 token bắt buộc vùng chữ cuộn
  riêng dưới tranh ghim.
- **Nguyên tắc tâm lý theo số** (theo đúng định nghĩa rubric §5.2 —
  lưu ý P4 trong rubric là "Truyện", không phải tranh, nên không dùng
  P4 ở đây): **P2 — Flow bất biến** (tranh luôn hiện và tiến bộ luôn
  nhìn thấy được khi ghép chữ: tranh ghim + vùng chữ cuộn riêng, zoom
  giữ nguyên ván/đồng hồ/vị trí cuộn nên không bao giờ "kẹt" hay mất
  tiến bộ), **P6 — Khớp kỳ vọng** (game hứa "nhìn tranh mà đoán câu
  chữ" thì tranh phải nhìn được thật — artwork-first sửa đúng chỗ lời
  hứa và trải nghiệm thật đang lệch nhau ở bản 64 dp), **P7 — Công thái
  học người lớn tuổi** (tranh không thu theo text scale, zoom có nút
  phóng/thu TalkBack ≥56 dp, chạm đúp theo bước ×2 dễ đoán), **P1 —
  Nơi trú ẩn** (lập luận viết lại ở verdict `7608754417` — bản trước
  viết ngược): đồng hồ của Words là **đồng hồ ẩn trong lúc chơi** —
  không hiển thị trên màn chơi, không đếm ngược, không tạo áp lực nhìn
  thấy được trong lúc ghép câu; nó chỉ **hiện đúng một lần ở màn hoàn
  thành** dưới dạng "Time: m:ss" (CompletionScreen render ở
  `completion_screen.dart:329–330` tại main `fc34ca0`, tức 319–320 tại
  `0b02228`) và **không có
  "Best"** đi kèm (UI-3 đã bỏ — không xếp hạng, không so sánh với quá
  khứ). Vì đồng hồ chạy tiếp (§0.3), **thời gian xem zoom CÓ cộng vào
  con số Time đó** — ghi thẳng như vậy, không viết ngược; chốt chạy
  tiếp vẫn giữ P1 vì nó theo **tiền lệ Preview của màn jigsaw** (mở
  Preview xem tranh cũng không dừng đồng hồ) và vì con số cuối chỉ là
  thông tin một lần, không phải đồng hồ đếm ngược gây áp lực trong lúc
  chơi. Không chạm P3/P4/P5. Rubric §5 được tuyên bố áp cho WORDS-1
  (§0.1).
- **Nhịp phiên: nhịp 2 và nhịp 3** của vòng cung phiên (rubric §5.2) —
  một ván Words nằm trong nhịp 2 (phút 0–5: hạ nhịp, ghép được những
  token đầu) và chạm nhịp 3 (phút 5–10: đỉnh nhỏ trọn vẹn là khoảnh
  khắc ghép đúng cả câu); tranh hiện diện suốt ván là điều kiện của
  chính gameplay ở cả hai nhịp, không phải trang trí. Nhịp 4 (kết
  phiên) thuộc màn hoàn thành của UI-3, bước này không chạm.
- **Phương án đã loại:** giữ thumb nhưng phóng to (vẫn là bản 600 px mờ
  trong khung lớn, và vẫn cắt nếu cover); collapsing app bar cho tranh
  (trạng thái/thu gọn khó kiểm, tranh vẫn có lúc khuất — cơ chế ghim cố
  định đơn giản và kiểm được); một scroll chung nhưng tranh `sticky` nửa
  vời; thay route để mở zoom (mất ván + đồng hồ, §2.2); thu tranh theo
  text scale (§2.1 — tranh là nội dung); **khung co theo từng tranh**
  (Opus loại ở verdict `7602104588` — khung cố định mới giữ bố cục và
  golden ổn định); **trần dp tuyệt đối cho iPad dọc** (Opus loại — thêm
  một cơ chế trần thứ hai không có bằng chứng cần); **bản play trọn cho
  cả màn chính** (§2.4 phương án (b) — màn chính dùng bản 1080 chung
  cache là đủ); gộp sửa lỗi tablet ngang vào bước này (Opus chốt bước
  riêng LAND-1 ở §0.8 — khác màn jigsaw, thứ tự đã chốt); **gộp mode
  select và trần cache + evict vào bước này** (Opus chốt TÁCH ở verdict
  `7604861464`, §0.5(b)/(c) — giữ bước Words đúng một màn, hai việc kia
  vào hàng đợi MUSE_STEPS §8); **tách PERF-05 riêng, đặt ngưỡng PSS
  tuyệt đối mới, thêm analytics cho zoom, thêm flow Maestro cho Words,
  đặt trần bề rộng PC ở WORDS-1** (cả năm đều bị Opus loại ở verdict
  `7604861464` — §6, §3, §2.3); sửa nội dung
  125 câu trong bước này (đợt soát clues riêng, §11).

## §10 — Chốt của Opus (verdict `7602104588` và `7604861464`)

**Opus đã chốt** (đã ghi vào thân contract ở các mục dẫn chiếu, không
còn là câu hỏi):

1. **Tên bước WORDS-1** — không đổi số UI-4/UI-5, không "UI-3.5";
   rubric §5 tuyên bố áp cho WORDS-1 (§0.1).
2. **Đồng hồ khi zoom: chạy tiếp** — tiền lệ Preview jigsaw, hợp P1
   (§0.3); test vẫn phải tiêm stopwatch (§2.2, WAF-T1-04).
3. **Khung 40% thân màn làm tỉ lệ gốc; khung cố định, không co theo
   tranh; bỏ trần dp tuyệt đối cho iPad dọc** (§0.4).
4. **Nút phóng/thu TalkBack có ở v1**: ≥56 dp, có nhãn, bước ×2 trong
   [1, 4], `minScale` 1, `maxScale` 4 (§0.6, §2.2).
5. **Nguồn ảnh:** màn chính `ResizeImage(play, width: 1080)` dùng chung
   cache với jigsaw; play trọn chỉ trong zoom — chốt trước PR test
   (§2.4). **Nền zoom: token `surface` theo theme**, không đen thuần
   (§2.2).
6. **Lỗi tablet ngang: bước riêng LAND-1**; thứ tự: Paul quyết trong
   chat điều phối 10:40 AEDT 11/12/2026; phòng ghi lại ở comment
   `7604285098`; Paul xác nhận khi duyệt §0.8 trên PR này (đề xuất
   của Opus: ngay sau WORDS-1, trước UI-4) — §0.8.
7. **§0.5(b) mode select: TÁCH. §0.5(c) trần cache + evict: TÁCH**
   (verdict `7604861464`) — Paul xác nhận khi duyệt PR #118; cả hai ghi
   thành mục hàng đợi trong `harness/MUSE_STEPS.md` ở điều kiện xong
   (§0.5, §8).
8. **Đo hiệu năng: gộp vào cổng §6, không tách PERF-05.** PSS đo bằng
   **chuỗi cố định xen kẽ `landscapes_1_21` ↔ `maps_1_06` ×5** (tổng
   giải mã ≈ 27,4 MiB, cache ổn định sau vòng 2); ngưỡng **vòng 5 −
   vòng 2 ≤ 30 MiB**; không đặt ngưỡng PSS tuyệt đối mới (§6).
9. **Analytics mở zoom: không thêm sự kiện** — hợp đồng analytics S4-01
   đang khóa (§3).
10. **Maestro: không thêm flow cho Words** ở bước này (§6).
11. **Trần bề rộng nội dung ở PC: không đặt ở WORDS-1** — câu hỏi này
    ghi vào hàng đợi LAND-1 (§2.3, §8).
12. **Bộ nhãn zoom:** khung "Artwork: <title>" với `onTapHint` "view
    full screen"; nút "Close artwork", "Zoom in", "Zoom out" (§2.5).
13. **Cache:** `ImageCache` mặc định 100 MiB/1000 mục — bỏ khẳng định
    "cache không trần" (§0.5(c), §2.4).

**Không còn câu hỏi mở.** Mọi mục từng mở đều đã **ghim** ở các mục
trên, hoặc **hoãn có cơ chế** ghi rõ nơi nó sống tiếp: mode select và
trần cache + evict hoãn thành **mục hàng đợi trong
`harness/MUSE_STEPS.md`** ở điều kiện xong (§8) — không rơi vì có
điều kiện xong bắt ghi; câu hỏi trần bề rộng PC hoãn vào **hàng đợi
LAND-1** cùng cơ chế đó (§2.3, §8); **giá trị tỉ lệ cột hai cột hoãn
có cơ chế: feat chọn trong [55%, 60%], WAF-T1-08 assert khoảng theo
cách đo đã ghim, Paul duyệt qua golden `word_play_wide.png` ở PR
feat (§2.3, §7)** — quyết định này nằm ngoài §0 nên có chỗ duyệt
riêng ở bảng §7. Việc còn chờ Paul trên PR này là
**lời duyệt thống nhất ở đầu §0** ("Paul duyệt §0.1–§0.6 và §0.8, gồm
xác nhận TÁCH") — không còn việc chờ nào khác.

## §11 — Ngoài phạm vi

UI-4 Shelf + thẻ Continue; sửa lỗi tablet ngang ở màn jigsaw (bước
riêng **LAND-1**, §0.8 — thứ tự đã chốt: ngay sau WORDS-1); khôi phục ván dở
Words; sửa
nội dung 125 câu Words và lỗi dữ liệu manifest (đợt soát clues/Gemini/
Opus Max riêng của điều phối — gồm cả việc trần 22 token cho câu Level 1
mà Opus Max đã nêu ở verdict Words `7583833919`, thuộc đợt nội dung,
không thuộc bước giao diện này); đổi engine word/chip kéo-thả; âm
thanh/haptic; Daily/Mystery/v1.1; **sửa nguồn ảnh mode select (§0.5(b)
đã tách — mục hàng đợi MUSE_STEPS)**; **trần cache + evict (§0.5(c) đã
tách — mục hàng đợi MUSE_STEPS)**; publish/build phát hành; tài
khoản/tiền.

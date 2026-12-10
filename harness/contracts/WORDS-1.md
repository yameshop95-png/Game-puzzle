# Contract WORDS-1 — Màn Words artwork-first: tranh là nhân vật chính

Cơ sở: main `0b0222806b71cc49cb711ad8c327c749b1c2c924` (UI-3 đã merge sáng
11/12/2026; UI-1/UI-2/UI-3 đã đóng). Bước này đứng **sau UI-3, trước UI-4
Shelf** theo chỉ đạo của Paul 21:12 AEDT 10/12/2026. Bản này là bản phòng
build soạn để Opus soát và Paul duyệt; **mọi con số chưa có nguồn đo thật đều
ghi "đề xuất chờ chốt"**, không số nào được trình như đã khóa. **Bản sửa
theo verdict Opus CHỈNH `7602104588` trên PR #118 head `79572b4`**: các
chốt của Opus ghi ở §10 đã đưa vào thân contract như đã quyết; điểm còn
mở cho Paul chỉ còn gộp/tách §0.5(b)/(c) — thứ tự LAND-1 đã chốt (§0.8).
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
  cạnh dài 1600 px, giải mã trọn trung vị 7,5 MB / max 9,5 MB; `ResizeImage
  width 1080` trung vị 3,5 MB / max 6,0 MB; đường thumb hiện tại giải mã
  trung vị **1,06 MiB** / max **1,33 MiB** (đo lại bằng PIL 11/12/2026).
  File play nặng nhất: `landscapes_1_21` **859 KiB**; ảnh giải mã lớn nhất:
  `maps_1_06` (1600×1551, 9,5 MB).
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
là lời duyệt code owner của Paul trên PR contract này (cho §0.1–§0.4) và
trên PR test (cho các sửa khóa §5). Chưa có lời duyệt PR contract thì chưa
mở PR test. Các mục Opus đã chốt ở verdict `7602104588` được ghi dưới đây
như **đã quyết**, không còn là câu hỏi; mục còn mở duy nhất cho Paul là
gộp/tách §0.5(b)/(c) (thứ tự LAND-1 đã chốt, §0.8).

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
   là **~40% chiều cao thân màn** (điểm khởi đầu Paul đã duyệt); **khung
   cố định, không co theo từng tranh**; **bỏ trần dp tuyệt đối cho iPad
   dọc** — không đặt trần riêng, khung theo cùng tỉ lệ/cơ chế. Số học tham
   khảo từ draft (AppBar 56 dp, tranh trung vị AR 1,262): 320×568 → khung
   ~205 dp, vùng chữ còn ~265 dp; 390×844 → khung ~315 dp, vùng chữ ~430
   dp. Số dp cuối cùng vẫn khóa ở PR test bằng test hình học + các ràng
   buộc đo được R1–R5 (§2.1); bậc theo chiều cao cho màn thấp không đặt
   riêng — R2 là sàn đo được thay cho bậc.
5. **Ba việc cùng gốc "ảnh nhỏ hơn khung":**
   (a) **Completion đường Words — GỘP, đã chốt theo chốt nguồn ảnh §2.4
   và test WAF-T1-02.** Đường Words hiện dùng `_thumbImage` 600 px trong
   hộp 240 dp (`lib/app.dart` ~757; điều khoản gốc S4-05 §6, xem §1),
   trong khi đường jigsaw dùng play 1080 (`lib/app.dart:663-667`) — bất
   nhất có thật trong cùng một màn. Ở bước này cả màn Words lẫn
   CompletionScreen đường Words dùng cùng biểu thức §2.4 đã chốt.
   (b) **Mode select** dùng `_thumbImage` trong khung 160 dp contain
   (`lib/app.dart:478`) — cùng bệnh nhẹ hơn, mờ trên màn rộng. **Gộp hay
   tách: còn chờ Paul chốt.**
   (c) **Trần cache ảnh + evict** theo `harness/MUSE_STEPS.md:319-321`
   (trần `ResizeImage`/`cacheWidth`, `imageCache.maximumSizeBytes` ~64–100
   MB, evict khi rời màn chơi): grep `lib/` xác nhận **chưa từng được cài**
   (không có `maximumSizeBytes`/`evict` nào). **Gộp hay tách bước riêng:
   còn chờ Paul chốt.** Nếu tách, contract này chỉ ghi cổng đo PSS §6 để
   hồ sơ không mất.
6. **Nút phóng to/thu nhỏ thật trong màn zoom cho TalkBack: ĐÃ CHỐT —
   có trong v1** (verdict `7602104588`). Thông số chốt: control **≥56 dp**,
   có nhãn; mỗi lần bấm nhân/chia scale theo **bước ×2 trong khoảng
   [1, 4]**; `minScale` 1, `maxScale` 4 (khớp trần phóng ở §2.2). Pinch
   không dùng được qua TalkBack nên thiếu nút thì zoom là tính năng chỉ
   cho người chạm được — không chấp nhận ở v1.
7. **Máy chuẩn:** Galaxy A23 đã xác nhận ở UI-3 (model/Android/RAM). Còn
   thiếu dp/density — đo bằng adb trên máy Paul ở đầu chồng feat (§6),
   không phải điều kiện mở PR test.
8. **Lỗi tablet ngang — bước riêng LAND-1; thứ tự ĐÃ CHỐT.**
   Opus đã chốt (verdict `7602104588`): lỗi này là **bước riêng tên
   LAND-1**, không gộp vào WORDS-1. **Paul quyết 10:40 AEDT 11/12/2026:
   LAND-1 ngay sau WORDS-1, trước UI-4 Shelf** — đúng đề xuất của Opus;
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
   `harness/MUSE_STEPS.md` (§8) — lỗi này không được rơi khỏi hàng đợi.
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
| Notice của màn Words ghim trong `SizedBox(height: 20)` (`word_play_screen.dart:254-255`) — chữ 200% bị cắt | Notice không ghim chiều cao cố định: chiều cao theo nội dung chữ ở mọi text scale, vẫn là live region | Văn bản notice và hành vi hiện notice giữ nguyên |
| Bất biến semantics S2-04 của Words: chip có nhãn vùng+vị trí, hai vùng container có nhãn, notice live region, "Puzzle completed" khi xong | Giữ toàn bộ, **cộng** nhãn cho khung tranh (hiện tranh không có nhãn semantics nào) và nhãn nút đóng/phóng-thu ở màn zoom (§2.5) | Không gỡ nhãn nào; cây semantics Sáng = Tối |
| WID-WP-09 golden `word_play.png`, golden Tối `word_play_dark.png` (UI2-T5 khuôn) | Tạo lại cả hai ở bố cục mới, trạng thái tất định (§5) | Khuôn `shot()` + font thật + `pumpAndSettle` của các golden hiện có |
| MUSE_STEPS §6: lưới chọn dùng thumb là đúng thiết kế | Không đổi — puzzle select không thuộc bước này | Toàn bộ §6 ngoài hàng trần cache ở §0.5(c) nếu được gộp |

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
  lại bằng widget test ở PR test).
- Khung tranh: trọn chiều ngang trừ padding hai phía (hiện 16 dp), 
  `BoxFit.contain` — **không cắt hình trong mọi trường hợp**; nền giấy +
  viền từ token có sẵn của Variant A (`PaperFoxTokens` surface/disc/edge —
  cùng ngôn ngữ UI-1/UI-3), **không token màu mới**, không `Color(0x…)`/
  `Colors.` trong `lib/features/**`.
- **Chiều cao khung cố định theo trần** (§0.4), không co theo từng tranh:
  bố cục dự đoán được, golden ổn định; tranh panorama có giấy trên/dưới như
  tranh đóng khung, tranh dọc bị trần chặn chiều cao và có giấy hai bên —
  cả hai đuôi đều có zoom (§2.2) làm đường xem trọn.
- **Ràng buộc đo được của bố cục điện thoại (ghim, test ở §4):**
  - **R1 — Tên tranh tối đa 2 dòng + ellipsis:** tên dài nhất trong data
    là `landscapes_1_10` (145 ký tự) — ở 2 dòng nó bị ellipsis, và đó là
    hành vi chốt, không phải lỗi; tên đầy đủ vẫn có trong nhãn semantics
    của khung tranh (§2.5).
  - **R2 — Vùng cuộn ≥ 1/3 chiều cao thân màn** ở 320×568, chữ 200%:
    dưới sàn này ván không chơi được ở máy stress.
  - **R3 — Ít nhất 2 hàng word bank nhìn thấy** ở 390×844 tại vị trí cuộn
    ban đầu (chữ 100%): người chơi phải thấy bank có thể cuộn và có chip
    để bắt đầu mà không cần đoán.
  - **R4 — Vùng cuộn dùng `SingleChildScrollView`, không lazy:** toàn bộ
    chip dựng ngay (không `ListView.builder`/lazy-build cho vùng câu và
    bank) — giữ hành vi tìm chip theo key và thứ tự semantics như hiện
    tại, và giữ chi phí dựng một lần đo được ở §6.
  - **R5 — `SafeArea` bọc thân màn:** khung tranh, vùng cuộn và hai nút
    ghim không bị notch/thanh hệ thống che ở mọi kích thước §4.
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
- **Cờ chặn chạm kép:** mở zoom qua một cờ đang-mở kiểu `_navInFlight`
  (lệ S3-09, `lib/app.dart:211`) — hai chạm nhanh liên tiếp chỉ mở **một**
  route zoom. Và **không mở zoom khi ván đã xong** (`_completed == true`):
  sau hoàn thành, chạm tranh không làm gì (màn hoàn thành là điểm đến,
  không phải zoom).
- Đồng hồ trong lúc zoom mở: **chạy tiếp** (§0.3 đã chốt). Vì đồng hồ
  chạy tiếp và route chỉ đè lên, mở/đóng zoom không được reset, dừng hay
  trừ thời gian; vị trí cuộn của vùng chữ cũng phải nguyên vẹn sau khi
  đóng zoom. Test WAF-T1-04 ghim cả ba: trạng thái ván, elapsed, vị trí
  cuộn. Để test tiêm được thời gian, feat phải có **điểm tiêm stopwatch
  `@visibleForTesting`** trên màn Words (cùng khuôn điểm tiêm của UI-3).
- Zoom: `InteractiveViewer` (pinch + kéo, có sẵn trong Flutter) với
  **`minScale` 1, `maxScale` 4** (đã chốt, §0.6) +
  `TransformationController` nối chạm đúp: mỗi chạm đúp nhân scale theo
  **bước ×2 trong [1, 4]** (1→2→4), chạm đúp ở 4 quay về 1
  (InteractiveViewer không tự có double-tap). Căn cứ trần 4: play 1600 px
  trên màn ~1080 px vật lý thì phóng quá ~2–3× chỉ phóng mờ, nhưng phóng
  to vật lý vẫn có lợi cho người mắt yếu. Nút phóng/thu TalkBack (§0.6)
  dùng đúng cùng bước ×2 và cùng khoảng [1, 4].
- **Tắt hoạt ảnh khi hệ thống yêu cầu:** khi `disableAnimations` hoặc
  `accessibleNavigation` bật, mở/đóng zoom không chạy hoạt ảnh chuyển
  route (hiện trạng thái cuối ngay, lệ UI-3).
- Ảnh trong zoom: **play trọn** (không ResizeImage, hoặc trần 1600 = trọn;
  giải mã max 9,5 MB — `maps_1_06`). **Play trọn chỉ nằm trong zoom**;
  ảnh ở màn chính theo §2.4.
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
  844×390).
- Điểm gãy cài bằng **một hàm điểm gãy dùng chung** duy nhất (§7) — mọi
  nơi cần biết "đang hai cột hay một cột" gọi cùng hàm đó, để LAND-1
  (§0.8) dùng lại thay vì phát minh điểm gãy thứ hai.
- Khung tranh ở dọc rộng (iPad dọc): **không trần dp tuyệt đối** (§0.4
  đã chốt bỏ trần) — cùng tỉ lệ/cơ chế như điện thoại.
- 1112×834 ngang: tranh cột trái (đề xuất ~55–60% bề rộng, contain, căn
  giữa dọc, tên tranh dưới tranh), câu + bank cột phải cuộn độc lập. Căn cứ
  số: tranh trung vị AR 1,262, cột tranh ~610 dp cho tranh cao ~483 dp
  trong thân ~778 dp — vừa. Tỉ lệ cột là đề xuất chờ chốt bằng golden.
- Rộng hơn nữa (PC): có trần bề rộng nội dung hay không — **chưa có chuẩn
  nào trong cây hiện tại được biết**; không tự phát minh trong contract
  này, ghi vào danh sách chờ ở §10.
- Thiết kế điểm gãy/hai cột không được mâu thuẫn hướng sửa lỗi tablet
  ngang (LAND-1, §0.8).

### 2.4 Nguồn ảnh + trần giải mã

- Words chuyển từ thumb 600 px sang **play**. **Nguồn ảnh ĐÃ CHỐT trước
  PR test (verdict `7602104588`):** màn chính dùng
  `ResizeImage(playPath, width: 1080)` — đúng biểu thức màn jigsaw
  (`app.dart:600`) và completion đường jigsaw, nên **dùng chung cache
  entry** với hai màn kia cho cùng puzzle; giải mã trung vị 3,5 MB / max
  6,0 MB. Lưu ý đã đo: `ResizeImage(width:)` chỉ chặn chiều ngang — tranh
  dọc 962×1600 không bị thu ở trần 1080. **Play trọn chỉ dùng trong zoom**
  (§2.2). Phương án (b) một bản trọn play duy nhất cho cả màn chính lẫn
  zoom đã bị loại: màn chính không cần giải mã 9,5 MB khi bản 1080 dùng
  chung cache đã đủ nét ở khung §0.4.
- Kết luận có bằng chứng từ draft §2.3: play vốn bị pipeline chặn ở cạnh
  dài 1600 px nên nâng từ thumb lên play **không phải rủi ro bộ nhớ lớn**;
  rủi ro thật là cache tích lũy không trần (§0.5(c)) — đo trên A23, không
  kết luận từ phép tính.
- Completion đường Words dùng cùng biểu thức đã chốt ở mục này (§0.5(a)
  đã gộp), hết bất nhất 600/1080 trong cùng màn hoàn thành.

### 2.5 TalkBack / Semantics

- Khung tranh là nút có nhãn gồm tên tác phẩm + hành động, ví dụ
  "Artwork: <title>. Double tap to view full screen" — **chữ cuối chờ chốt**
  cùng giọng UI hiện có; hành động mở zoom khai bằng **`onTapHint`** của
  semantics (không nhét hướng dẫn vào giữa nhãn). Hiện trạng tranh không
  có nhãn nào là lỗi phải sửa ở bước này, test WAF-T1-09 ghim.
- Tên tranh hiển thị vẫn là text riêng: tránh đọc hai lần bằng cách gộp
  semantics hoặc exclude một phía — cơ chế chốt ở PR test, test ghim kết
  quả (mỗi tên tác phẩm xuất hiện đúng một lần trong cây semantics).
- Màn zoom: nút đóng có nhãn (ví dụ "Close artwork" — chờ chốt), tranh có
  nhãn tên tác phẩm; nút phóng to/thu nhỏ có nhãn và là control ≥56 dp
  (§0.6 đã chốt có trong v1).
- Giữ nguyên bất biến S2-04 (§1): nhãn chip theo vùng+vị trí, hai vùng
  container, notice live region, thông báo hoàn thành.

## §3 — Analytics, điều hướng, dữ liệu

Không đổi: sự kiện start bắn ở điểm điều hướng (`lib/app.dart` quanh
478–490), `onCompleted(elapsed)` đúng một lần khi ghép đúng, DAO/DB,
engine word (`Sentence`/`validator` không chạm), nội dung/manifest (đợt
soát 125 câu Words là việc riêng của điều phối, ngoài bước này — §11).
Zoom là route phụ: **đề xuất không thêm sự kiện analytics** cho mở/đóng
zoom (điểm còn mở, ghi ở §10). Điều hướng vào Words và thoát Words không
đổi (zoom chỉ là route đè lên, Back đóng zoom trước).

## §4 — Test mới (viết trước, ID tiền tố WAF- — đã chốt ở §0.1)

File mới đề xuất `test/features/word_play/word_play_artwork_test.dart`
(tên file chốt ở PR test). **Mỗi test ghi lỗi cài sẵn (mutant) nó phải
bắt** — bài học verdict UI-3: test không nêu mutant là test có nguy cơ
xanh rỗng. Dữ liệu dùng câu/tranh thật từ manifest như ghi từng mục.

- WAF-T1-01 — **Hình học tranh:** ở 390×844, tranh AR trung vị hiện
  `contain` trọn ngang trong khung, tỉ lệ render bằng tỉ lệ gốc, khung
  đúng trần §0.4. *Mutant phải bắt:* đổi lại `BoxFit.cover` hoặc khung
  64×64 → đỏ.
- WAF-T1-02 — **Nguồn ảnh:** dựng **shell thật với loader giả** như
  khuôn `test/features/app_shell/word_completion_flow_test.dart` (manifest
  giả qua `AssetLoader` thật), vào màn Words và so **imageProvider +
  width**: provider của màn Words phải là `ResizeImage` trên `playPath`
  với **width 1080** (§2.4 đã chốt), không phải thumb; và
  **`CompletionScreen.image` ở đường Words** (sau khi hoàn thành một ván
  qua shell) cũng phải là cùng biểu thức đó (S4-05 §6 đã thay, §1).
  *Mutant:* nối lại `_thumbImage` (600) ở một trong hai đường → đỏ.
- WAF-T1-03 — **Tranh ghim:** câu 31 token thật (`space_1_09`), cuộn vùng
  chữ tới cuối — rect của khung tranh vẫn nguyên trong viewport, tên
  tranh vẫn hiện. *Mutant:* gộp lại một scroll chung → đỏ.
- WAF-T1-04 — **Zoom giữ ván + đồng hồ + vị trí cuộn:** tiêm stopwatch
  qua điểm tiêm `@visibleForTesting` (§2.2); chọn vài token (và gây
  notice nếu dựng được), cuộn vùng chữ tới một vị trí khác đầu, mở zoom,
  đóng — board, thứ tự chip đã chọn, notice và **vị trí cuộn** y nguyên;
  **assert elapsed**: đồng hồ chạy tiếp qua đoạn zoom (§0.3 đã chốt) nên
  elapsed sau khi đóng zoom ≥ elapsed trước khi mở và không về 0; hoàn
  thành ván sau đó vẫn `onCompleted` đúng một lần với elapsed đó.
  *Mutant:* `pushReplacement`, dựng lại State, reset/dừng stopwatch khi
  mở zoom, hoặc vùng cuộn bị đưa về đầu → đỏ.
- WAF-T1-05 — **Zoom thật sự phóng + chặn mở sai:** chạm đúp → scale của
  `TransformationController` đi đúng bước ×2 (1→2→4), chạm đúp ở 4 → về
  đúng 1; nút phóng/thu TalkBack (§0.6) đi cùng bước và cùng khoảng
  [1, 4]; nút đóng và Back hệ thống đều đóng được zoom. Hai chạm mở zoom
  liên tiếp thật nhanh chỉ mở **một** route (cờ chặn chạm kép §2.2);
  sau khi ván `_completed`, chạm tranh **không** mở zoom. *Mutant:*
  InteractiveViewer không nối controller, double-tap không làm gì,
  thiếu cờ chặn (mở hai route), hoặc vẫn mở zoom sau hoàn thành → đỏ.
- WAF-T1-06 — **Hai đuôi phân bố:** tranh dọc 0,601 (`space_1_02`) và
  panorama 2,424 (`landmarks_1_08`) đều không tràn, không bị cắt, khung
  đúng trần §0.4. *Mutant:* khung theo AR cố định 4:3 hoặc `BoxFit.fill`
  → đỏ.
- WAF-T1-07 — **Stress chữ to:** 320×568, chữ 200% — fixture ghim: **câu
  31 token cố định** (`space_1_09`) và **tên dài nhất `landscapes_1_10`
  (145 ký tự, bị ellipsis ở 2 dòng theo R1 nhưng không overflow)**; kiểm
  các ràng buộc R1–R5 ở kích thước này (vùng cuộn ≥ 1/3 thân màn — R2);
  không exception/overflow bố cục, mọi chip tới được bằng cuộn vùng chữ,
  khung tranh vẫn nguyên trần (không thu theo text scale, §2.1), nút mở
  zoom vẫn chạm được, notice hiện đủ chiều cao chữ (không còn bị
  `SizedBox` 20 dp cắt — §1). Cộng **vòng qua cả 125 câu thật** ở cùng
  kích thước stress: không câu nào gây overflow/exception bố cục.
  *Mutant:* bỏ `Expanded`/vùng cuộn riêng, ghim lại notice 20 dp, hoặc
  tên để 1 dòng tràn → đỏ.
- WAF-T1-08 — **Hai cột (cả tablet và điện thoại ngang):** 1112×834:
  tranh cột trái, câu/bank cột phải, hai vùng không chồng nhau, cuộn cột
  phải không kéo tranh. 834×1112: vẫn một cột. **568×320 và 844×390
  (điện thoại ngang, nhánh `h < 480` của điểm gãy §2.3): hai cột**, kiểm
  ở **cả chữ 100% và chữ 200%** — không overflow, chip tới được, tranh
  cột trái còn nhìn được. *Mutant:* điểm gãy chỉ theo bề rộng (iPad dọc
  bị hai cột), hoặc thiếu nhánh `h < 480` (điện thoại ngang bị một cột
  dọc) → đỏ.
- WAF-T1-09 — **Semantics:** nút khung tranh có nhãn gồm tên tác phẩm và
  `onTapHint` cho hành động mở zoom; nút đóng và nút phóng/thu (§0.6) có
  nhãn; tên tác phẩm xuất hiện đúng một lần trong cây semantics; hai
  vùng chip giữ nhãn S2-04; cây Sáng = Tối. *Mutant:* tranh không nhãn
  như hiện tại, tên bị đọc hai lần, hoặc hướng dẫn bị nhét vào nhãn thay
  vì `onTapHint` → đỏ.
- WAF-T1-10 — **Golden các trạng thái MỚI (không trùng golden đã khóa):**
  golden `word_play.png` (WID-WP-09) và `word_play_dark.png`
  (UI2-T5-07) thuộc §5 — tạo lại ở đó, **không** dựng lại ở test này.
  Test này chỉ chụp hai trạng thái chưa có golden nào: **màn zoom**
  (`test/goldens/word_zoom.png`, Sáng, scale 1, trạng thái tất định) và
  **bố cục hai cột** (`test/goldens/word_play_wide.png`, 1112×834,
  Sáng), cùng khuôn `shot()` + font thật + `pumpAndSettle`. *Mutant:*
  chụp giữa trạng thái chưa settle / sai theme / zoom ở scale khác 1 →
  đỏ (golden là test so byte, mutant ở đây là quy trình chụp, ghi rõ).
- WAF-T1-11 — **Thiếu ảnh:** fixture thiếu/lỗi ảnh → khung giấy rỗng đúng
  kích thước, không crash, chạm khung rỗng không mở zoom, ván chơi trọn
  tới hoàn thành được. *Mutant:* errorBuilder trả hộp 0 dp hoặc khung
  rỗng vẫn mở zoom → đỏ.

**Danh sách đỏ kỳ vọng trên nhánh test (liệt kê từng ID):**
**WAF-T1-01, WAF-T1-02, WAF-T1-03, WAF-T1-04, WAF-T1-05, WAF-T1-06,
WAF-T1-07, WAF-T1-08, WAF-T1-09, WAF-T1-10, WAF-T1-11** (hành vi chưa
có: nguồn ảnh, khung/ghìm, zoom, hai cột, nhãn tranh, golden mới) cộng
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
   (UI2-T5-07, trong `ui2_dark_goldens_test.dart`): tạo lại cả hai PNG ở
   bố cục mới, trạng thái cuối tất định, cùng khuôn `shot()` + font thật
   + `pumpAndSettle` sau `shot(...)` (bài học C2 của UI-3). PNG vào bằng
   tree-sync từ head feat như UI-1/UI-2/UI-3. **File
   `ui2_dark_goldens_test.dart` không đổi một byte nào** — chỉ PNG của
   nó đổi; golden mới của bước này nằm ở WAF-T1-10 với tên riêng
   (`word_zoom.png`, `word_play_wide.png`), không trùng hai golden này.
2. **`word_play_test.dart` (WID-WP-01..18, 20):** dự kiến xanh nguyên —
   các khẳng định là hành vi (chip, vùng, hoàn thành). Phải chạy chứng
   minh ở PR test. Nếu có khẳng định nào ghim bố cục cũ (ví dụ tìm tranh
   64 dp hay vị trí trong scroll chung) thì sửa **có kiểm soát đúng khẳng
   định đó**, giữ ID, ghi rõ trong thân PR test để Opus xác nhận — không
   sửa lan.
3. **WID-WP-08** (chữ 200% ở 320×568) và **WID-WP-18** (labeled tap
   target): dự kiến xanh nguyên nhưng thuộc diện phải chạy chứng minh vì
   chạm trực tiếp cổng stress của bước này; xử lý như mục 2 nếu đỏ vì ghim
   bố cục cũ.
4. **Test khóa liên quan phải xanh không sửa một byte:**
   `word_completion_flow_test.dart`, `analytics_flow_test.dart`,
   `theme_invariance_test.dart`, `ui1_overflow_test.dart` (đọc `en_word`
   thật), `puzzle_select_test.dart`, engine word (`sentence_test`,
   `validator_test`, `asset_loader_word_test`). Nếu bố cục mới làm một
   test trong nhóm này đỏ, đó là lỗi của feat, không phải lý do sửa test
   — trừ khi Opus xác nhận khẳng định đó ghim bố cục cũ.
5. `harness/tests.lock`: cập nhật hash file test sửa (nếu có theo mục 2–3)
   + hai golden tạo lại + file test mới; không xoá mục nào khác.
6. §0.5(a) đã gộp (completion đường Words): golden/test của completion
   bị chạm tới đâu, sửa khóa tới đó theo đúng nguyên tắc trên và ghi vào
   danh sách đỏ kỳ vọng. Nếu §0.5(b) được Paul chốt gộp sau: áp cùng
   nguyên tắc cho mode select — phạm vi cụ thể bổ sung vào contract này
   bằng bản sửa trước khi mở PR test, không tự mở rộng trong lúc làm.

## §6 — Maestro và đo máy thật (PERF/PSS)

- **Maestro: không chạm Words.** `.maestro/` hiện chỉ có
  `persistence_restart.yaml` và `store_fake_purchase.yaml`, grep "word"
  cả hai file = rỗng. Điều kiện giữ nguyên: cả hai flow xanh **không sửa
  một byte**, chạy trên AVD như lệ. Bước này không thêm flow Maestro cho
  Words (không có hạ tầng flow Words để mở rộng trong phạm vi này; việc
  thêm flow tối thiểu là điểm còn mở ở §10).
- **Cổng đo trước khi khóa số (đầu chồng feat):** trên Galaxy A23 của
  Paul, ghi `adb shell wm size` + `wm density` vào progress — đây là
  nguồn dp/density duy nhất được dùng để chốt số suy từ máy chuẩn (§0.7).
- **Đo trên A23, profile mode** (AVD chỉ indicative như lệ PERF-03/04):
  (a) mở màn Words với tranh nặng nhất theo hai nghĩa đã đo:
  `landscapes_1_21` (file play nặng nhất, 859 KiB) và `maps_1_06` (giải
  mã lớn nhất, 9,5 MB) — thời gian tới khung ổn định và p90 frame khi
  cuộn vùng chữ với câu 31 token; (b) mở/đóng zoom + pinch — p90 ≤
  `frame_p90_ms` (16 ms); (c)
  `dumpsys meminfo` Total PSS sau chuỗi thật: chọn puzzle → mode select
  → Words → zoom → hoàn thành → puzzle khác, lặp ×5, để thấy cache tích
  lũy có trần hay không (liên quan trực tiếp §0.5(c)).
- **Ngưỡng PSS tuyệt đối: chờ Opus/Paul chốt.** Số cũ ~250 MB trong
  MUSE_STEPS §6 là cho máy 2–3 GB; máy chuẩn nay 4 GB — contract này
  không tự đặt ngưỡng mới. Có tách một PERF riêng (kiểu PERF-05 cho cuộn
  Words + zoom) hay gộp vào cổng máy thật ở mục này: câu hỏi §10.
- Số đo ghi trong PR feat (lệnh đã chạy + số thật); nghiệm thu máy thật
  là cổng phát hành, không chặn merge (lệ §0.9).

## §7 — Phạm vi file theo PR + CODEOWNERS + nhánh cổng WORDS-1

Tên bước đã chốt là **WORDS-1** (§0.1); bước landscape riêng tên
**LAND-1** (§0.8) — không bước nào trong chồng này được đặt tên khác.

- PR contract: `harness/contracts/WORDS-1.md` (Paul duyệt; lời duyệt xác
  nhận §0.1–§0.4 và các quyết gộp/tách còn mở §0.5(b)/(c), thứ tự LAND-1 (đã chốt: ngay sau WORDS-1, trước UI-4)
  §0.8).
- PR test: file test mới §4, sửa khóa §5 (gồm hai golden qua tree-sync),
  `harness/tests.lock`. Không sửa thresholds trừ khi §0.4 chốt một trần
  cần ghi vào thresholds — nếu có, ghi kèm dẫn lời duyệt.
- PR feat: `lib/features/word_play/word_play_screen.dart` (bố cục +
  khung + vùng cuộn + điểm tiêm stopwatch `@visibleForTesting` §2.2),
  file con cùng thư mục cho màn zoom nếu tách, **một hàm điểm gãy dùng
  chung** cho định nghĩa hai cột §2.3 (đặt ở nơi cả màn Words và LAND-1
  sau này cùng gọi được; tên/vị trí ghi trong thân PR feat),
  `lib/app.dart` đúng dòng cấp ảnh Words theo §2.4 và đúng dòng
  completion đường Words (§0.5(a) đã gộp; mode select chỉ khi §0.5(b)
  được Paul chốt gộp; trần cache chỉ khi §0.5(c) được Paul chốt gộp —
  điểm chạm cụ thể ghi trong thân PR), `tool/check_e_step.sh` nhánh
  WORDS-1 (định nghĩa dưới) + `tool/evaluate.sh` một dòng,
  `harness/MUSE_STEPS.md` (gồm mục hàng đợi LAND-1 — §8),
  `harness/progress.md`; Paul áp một dòng ci.yml qua web UI (phòng gửi
  link edit đúng nhánh + file hoàn chỉnh như lệ UI-3).
- CODEOWNERS: mọi PR của chồng này chỉ chạm đường đã có chủ trong
  `.github/CODEOWNERS` hiện hành (`/test/`, `/harness/tests.lock`,
  `/harness/contracts/`, `/tool/`, `/.github/` — Paul là code owner);
  không PR nào của bước này sửa `.github/CODEOWNERS`.
- Không đụng: `content/`, `config/`, DAO/DB, engine word, token/theme,
  `.maestro/`, puzzle select, màn jigsaw (gồm lỗi tablet ngang — bước
  riêng LAND-1, §0.8).

**Nhánh `check_e_step.sh WORDS-1`** (cùng khuôn nhánh UI-3; feat cài đúng
định nghĩa này, không tự nới):

- File phải tồn tại: `lib/features/word_play/word_play_screen.dart`,
  `lib/app.dart`, file test mới §4, `test/goldens/word_play.png`,
  `test/goldens/word_play_dark.png`, `test/goldens/word_zoom.png`,
  `test/goldens/word_play_wide.png`.
- Không test bị skip trong file test mới (cùng grep `skip:`/`@Skip(`/`
  markTestSkipped(` như UI-2/UI-3).
- Mọi ID `WAF-T1-01`..`WAF-T1-11` có mặt trong file test mới.
- Cấm `BoxFit.cover` trong `lib/features/word_play/` (bệnh gốc của bước
  này); cấm
  `BackdropFilter|ImageFilter|MaskFilter.blur|ShaderMask|FragmentShader`
  trong `lib/features/word_play/` (lệ UI-3 C4 — zoom không được dùng
  blur/shader để làm hiệu ứng); cấm `Color(0x`/`Colors.` trong
  `lib/features/` (cổng UI-1 giữ nguyên); không `pushReplacement` trong
  file màn Words (bất biến §2.2).
- `harness/tests.lock` có mục cho file test mới và các golden.
- Không giá cứng trong `lib/` (cổng đứng yên).
- Xanh thì in đúng `check_e_step: OK for WORDS-1`.

## §8 — Điều kiện xong bước này

CI 5/5 trên PR feat và trên main sau merge; `check_e_step.sh WORDS-1` OK;
`verify_tests_lock` OK; **diff `test/` + `tests.lock`
giữa nhánh test và nhánh feat rỗng** (lệ chồng UI-1/UI-2/UI-3); **golden
có sẵn nào ngoài `word_play.png`/`word_play_dark.png` đổi byte thì DỪNG
và báo issue #2** (kể cả golden completion nếu §0.5(a) chạm — tạo lại
golden ngoài danh sách §5 là dừng); Maestro hai flow xanh
không sửa; số đo A23 §6 ghi trong PR feat; **mục hàng đợi LAND-1 kèm
bằng chứng (hồ sơ `ui-queue-tablet-landscape.md` + 4 screenshot) đã ghi
vào `harness/MUSE_STEPS.md`** để bước landscape không rơi khỏi hàng
đợi dù thứ tự của nó đã chốt ngay sau WORDS-1 (§0.8); bước 9 trên main PASS.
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
  hộ cách chữa: 114/125 tranh ngang, play chỉ 1600 px / ≤9,5 MB giải mã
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
  phóng/thu TalkBack ≥56 dp, chạm đúp theo bước ×2 dễ đoán). Không chạm
  P1/P3/P4/P5. Rubric §5 được tuyên bố áp cho WORDS-1 (§0.1).
- **Nhịp phiên:** nhịp chơi chính của mode Words (không phải nhịp kết
  phiên như UI-3) — tranh hiện diện suốt ván là điều kiện của chính
  gameplay, không phải trang trí.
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
  riêng LAND-1 ở §0.8 — khác màn jigsaw, thứ tự đã chốt); sửa nội dung
  125 câu trong bước này (đợt soát clues riêng, §11).

## §10 — Chốt của Opus (verdict `7602104588`) và điểm còn mở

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
6. **Lỗi tablet ngang: bước riêng LAND-1**; thứ tự đã chốt theo đề xuất của Opus (Paul quyết 11/12/2026; Opus
   đề xuất ngay sau WORDS-1, trước UI-4) — §0.8.

**Điểm còn mở** (chưa ai chốt; không chặn soát contract này):

7. **Gộp/tách §0.5(b) mode select và §0.5(c) trần cache + evict** —
   chờ Paul (§0.5).
8. **Đo hiệu năng:** tách PERF riêng (PERF-05) cho cuộn Words + zoom hay
   gộp cổng §6; ngưỡng PSS tuyệt đối cho A23 4 GB (§6).
9. **Analytics mở zoom:** giữ đề xuất không thêm sự kiện (§3), hay đo
   tỉ lệ mở zoom để biết người chơi có dùng không?
10. **Maestro:** giữ không flow Words (§6), hay thêm flow Words tối
    thiểu khi đã có màn zoom (mở Words → mở/đóng zoom → hoàn thành)?
11. **Trần bề rộng nội dung ở PC** (§2.3): chưa có chuẩn trong cây; để
    golden quyết hay chốt chuẩn ở PR test?

## §11 — Ngoài phạm vi

UI-4 Shelf + thẻ Continue; sửa lỗi tablet ngang ở màn jigsaw (bước
riêng **LAND-1**, §0.8 — thứ tự đã chốt: ngay sau WORDS-1); khôi phục ván dở
Words; sửa
nội dung 125 câu Words và lỗi dữ liệu manifest (đợt soát clues/Gemini/
Opus Max riêng của điều phối — gồm cả việc trần 22 token cho câu Level 1
mà Opus Max đã nêu ở verdict Words `7583833919`, thuộc đợt nội dung,
không thuộc bước giao diện này); đổi engine word/chip kéo-thả; âm
thanh/haptic; Daily/Mystery/v1.1; trần cache nếu §0.5(c) chốt tách bước
riêng; publish/build phát hành; tài khoản/tiền.

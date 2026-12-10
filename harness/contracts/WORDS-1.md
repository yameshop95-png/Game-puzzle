# Contract WORDS-1 (tên/đánh số ĐỀ XUẤT, chờ Opus chốt ở §0.1) — Màn Words artwork-first: tranh là nhân vật chính

Cơ sở: main `0b0222806b71cc49cb711ad8c327c749b1c2c924` (UI-3 đã merge sáng
11/12/2026; UI-1/UI-2/UI-3 đã đóng). Bước này đứng **sau UI-3, trước UI-4
Shelf** theo chỉ đạo của Paul 21:12 AEDT 10/12/2026. Bản này là bản phòng
build soạn để Opus soát và Paul duyệt; **mọi con số chưa có nguồn đo thật đều
ghi "đề xuất chờ chốt"**, không số nào được trình như đã khóa.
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
  trung bình 15,5 / max 31. Tỉ lệ khung hình 125 tranh: **114 ngang, 11 dọc**,
  3 gần vuông; w/h min 0,601 (`space_1_02`), max 2,424 (`landmarks_1_08`),
  trung vị 1,262. `play.webp` cạnh dài 1600 px, giải mã trọn trung vị 7,5 MB
  / max 9,5 MB; `ResizeImage width 1080` trung vị 3,5 MB / max 6,0 MB; width
  600 hiện tại 1,1/2,3 MB.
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
là lời duyệt code owner của Paul trên PR contract này (cho §0.2–§0.4) và
trên PR test (cho các sửa khóa §5). Chưa có lời duyệt PR contract thì chưa
mở PR test.

1. **Tên/đánh số bước — CÂU HỎI MỞ, Opus chốt, Paul duyệt.** Đề xuất của
   phòng: bước riêng tên **WORDS-1** (contract này), tiền tố test `WAF-`,
   nhánh cổng `check_e_step.sh WORDS-1`, một dòng ci.yml WORDS-1. Phương án
   khác để Opus cân: "UI-3.5", hoặc đổi thứ tự số (Words = UI-4, Shelf =
   UI-5). Hệ quả phải chốt cùng lúc: quan hệ với **UI-4 Shelf** (bước này
   đứng trước Shelf, không đổi phạm vi Shelf) và với **lỗi tablet ngang**
   (§0.8). Phòng không tự quyết đánh số/tên.
2. **Hướng artwork-first: đã duyệt** (21:12 AEDT 10/12/2026) — tranh trọn
   ngang contain trong khung giấy Variant A, tranh ghim trên + vùng chữ
   cuộn riêng ở điện thoại dọc, chạm mở zoom toàn màn hình giữ nguyên ván.
   Paul xác nhận lại khi duyệt PR này.
3. **Đồng hồ khi xem zoom: CHỜ PAUL CHỐT.** Đề xuất của phòng: **chạy tiếp**
   (xem tranh là một phần của ván; đồng hồ Words hiện không hiển thị, chỉ đo
   ngầm qua `_stopwatch`/`onCompleted(elapsed)`; màn jigsaw cũng không có
   pause). Phương án kia: tạm dừng trong lúc zoom mở. Test WAF-T1-04 ghim
   theo lựa chọn cuối cùng; contract không tự chốt.
4. **Trần khung tranh: ĐỀ XUẤT CHỜ CHỐT bằng số đo.** Điểm khởi đầu Paul
   duyệt: ~40% chiều cao thân màn. Số học từ draft (AppBar 56 dp, tranh
   trung vị AR 1,262): 320×568 → khung ~205 dp, tranh trung vị bị trần chặn
   nhẹ (ngang ~259 dp), vùng chữ còn ~265 dp; 390×844 → khung ~315 dp, tranh
   trung vị hiện trọn ngang, vùng chữ ~430 dp. Chưa chốt: trần có bậc theo
   chiều cao cho màn thấp hay không; sàn/trần dp tuyệt đối cho iPad dọc
   (40% của thân 1112 dp là quá lớn — cần trần tuyệt đối, số đề xuất chốt
   bằng golden 834). Mọi số dp cuối cùng khóa ở PR test bằng test hình học,
   không khóa trong contract này ngoài tỉ lệ ~40% làm điểm khởi đầu.
5. **Ba việc cùng gốc "ảnh nhỏ hơn khung" — quyết GỘP hay TÁCH, chờ
   Paul/Opus chốt từng mục:**
   (a) **Completion đường Words** dùng `_thumbImage` 600 px trong hộp 240 dp
   (`lib/app.dart` ~757), trong khi đường jigsaw dùng play 1080
   (`lib/app.dart:663-667`) — bất nhất có thật trong cùng một màn. Đề xuất
   phòng: **gộp** (cùng call-site pattern, cùng loại sửa một dòng).
   (b) **Mode select** dùng `_thumbImage` trong khung 160 dp contain
   (`lib/app.dart:478`) — cùng bệnh nhẹ hơn, mờ trên màn rộng. Gộp hay tách
   chờ chốt.
   (c) **Trần cache ảnh + evict** theo `harness/MUSE_STEPS.md:315-317`
   (trần `ResizeImage`/`cacheWidth`, `imageCache.maximumSizeBytes` ~64–100
   MB, evict khi rời màn chơi): grep `lib/` xác nhận **chưa từng được cài**
   (không có `maximumSizeBytes`/`evict` nào). Bước này thêm ảnh lớn + ảnh
   zoom vào cache nên là lúc tự nhiên để đóng, nhưng nó chạm mọi màn dùng
   ảnh — gộp hay tách bước riêng chờ chốt. Nếu tách, contract này chỉ ghi
   cổng đo PSS §6 để hồ sơ không mất.
6. **Nút phóng to/thu nhỏ thật trong màn zoom cho TalkBack: chờ chốt phạm
   vi v1.** Pinch không dùng được qua TalkBack; thiếu nút thì zoom là tính
   năng chỉ cho người chạm được. Đề xuất phòng: **có** trong v1 (control
   ≥56 dp, có nhãn). Opus cân phạm vi.
7. **Máy chuẩn:** Galaxy A23 đã xác nhận ở UI-3 (model/Android/RAM). Còn
   thiếu dp/density — đo bằng adb trên máy Paul ở đầu chồng feat (§6),
   không phải điều kiện mở PR test.
8. **Lỗi tablet ngang — trình để chốt thứ tự, KHÔNG tự gộp.** Bằng chứng
   (hồ sơ `ui-queue-tablet-landscape.md`, emulator-comparison + 4
   screenshot, APK UI-2 `fcebaef`): ở ngang, cả Galaxy Tab A11 (1191,1×711,1
   dp) và Galaxy Tab S12 Ultra (1973,3×1232 dp) đều render game theo chiều
   rộng dọc dồn bên trái, vùng đen lớn bên phải, bàn jigsaw bị cắt đáy,
   **khay mảnh ghép nằm ngoài màn hình** — lỗi ở màn **jigsaw**, không phải
   màn Words. Dọc cả hai máy dùng được. Giới hạn số đo: Samsung không công
   bố logical densityDpi, density trong hồ sơ là ppi vật lý làm tròn;
   emulator không thay máy thật. Câu hỏi cho Opus/Paul: sửa landscape là
   **bước riêng sau bước này**, hay gộp một phần (điểm gãy hai cột dùng
   chung) vào bước này? Đề xuất của phòng: **bước riêng** — khác màn, khác
   cơ chế (bàn/khay jigsaw), gộp sẽ phình phạm vi và lẫn golden; nhưng bố
   cục hai cột của Words ở §2.3 phải thiết kế không mâu thuẫn với hướng sửa
   landscape sau này. Dù chốt thế nào, lỗi này không được rơi khỏi hàng đợi.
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
| Bất biến semantics S2-04 của Words: chip có nhãn vùng+vị trí, hai vùng container có nhãn, notice live region, "Puzzle completed" khi xong | Giữ toàn bộ, **cộng** nhãn cho khung tranh (hiện tranh không có nhãn semantics nào) và nhãn nút đóng/phóng-thu ở màn zoom (§2.5) | Không gỡ nhãn nào; cây semantics Sáng = Tối |
| WID-WP-09 golden `word_play.png`, golden Tối `word_play_dark.png` (UI2-T5 khuôn) | Tạo lại cả hai ở bố cục mới, trạng thái tất định (§5) | Khuôn `shot()` + font thật + `pumpAndSettle` của các golden hiện có |
| MUSE_STEPS §6: lưới chọn dùng thumb là đúng thiết kế | Không đổi — puzzle select không thuộc bước này | Toàn bộ §6 ngoài hàng trần cache ở §0.5(c) nếu được gộp |

## §2 — Quyết định thiết kế

### 2.1 Điện thoại dọc — tranh ghim trên, chữ cuộn dưới (cơ chế đề xuất, số chờ chốt §0.4)

- Bỏ scroll chung: `Column` gồm [khung tranh + tên tranh] cố định ở trên,
  dưới là `Expanded` chứa vùng cuộn riêng cho câu đang ghép → notice → word
  bank. Tranh nhìn được 100% thời gian chơi; không dùng collapsing app bar
  (ít trạng thái, hình học kiểm được bằng test đơn giản). Đánh đổi ghi rõ:
  vùng chữ nhỏ lại trên máy thấp — đó là lý do cuộn vùng chữ là bắt buộc,
  không phải lựa chọn: câu dài nhất 31 token (155 ký tự) ước ~8–10 hàng chip
  (56 dp/hàng gồm runSpacing) ở ngang 288 dp, tổng ~450–560 dp cho cả hai
  vùng, **không bao giờ vừa một màn 320/390 cùng tranh 40%** (số ước lượng
  từ draft §3.1 — số hàng chip thật đo lại bằng widget test ở PR test).
- Khung tranh: trọn chiều ngang trừ padding hai phía (hiện 16 dp), 
  `BoxFit.contain` — **không cắt hình trong mọi trường hợp**; nền giấy +
  viền từ token có sẵn của Variant A (`PaperFoxTokens` surface/disc/edge —
  cùng ngôn ngữ UI-1/UI-3), **không token màu mới**, không `Color(0x…)`/
  `Colors.` trong `lib/features/**`.
- **Chiều cao khung cố định theo trần** (§0.4), không co theo từng tranh:
  bố cục dự đoán được, golden ổn định; tranh panorama có giấy trên/dưới như
  tranh đóng khung, tranh dọc bị trần chặn chiều cao và có giấy hai bên —
  cả hai đuôi đều có zoom (§2.2) làm đường xem trọn.
- Tên tranh: ngay dưới khung, đề xuất tối đa 2 dòng, không cắt tên tác phẩm
  bằng ellipsis một dòng (tên dài nhất trong data kiểm lại khi viết test).
- **Không thu tranh theo text scale** (đề xuất): tranh là nội dung, người
  dùng chữ 200% càng cần nhìn tranh; chữ phình thì vùng chữ cuộn nhiều hơn.
  Đưa thành điểm Opus xác nhận ở §10; test WAF-T1-07 ghim hành vi này.
- Thiếu ảnh/lỗi tải: giữ lệ hiện tại — khung giấy rỗng đúng kích thước
  khung, không crash, ván chơi trọn được; khung rỗng **không mở zoom**.

### 2.2 Chạm mở toàn màn hình + zoom

- Toàn bộ khung tranh là một nút chạm (kích thước vượt xa sàn 56 dp). Chạm
  mở route toàn màn hình **đè lên** bằng `Navigator.push` — **tuyệt đối
  không `pushReplacement`/dựng lại màn Words**: toàn bộ trạng thái ván
  (`_sentence`, `_board`, `_notice`, `_completed`) và `_stopwatch` sống
  trong `_WordPlayScreenState` nên route đè lên giữ nguyên ván và đồng hồ;
  thay route là mất. Test WAF-T1-04 ghim bất biến này, kể cả `onCompleted`
  vẫn bắn đúng một lần với elapsed không về 0 sau khi mở/đóng zoom.
- Đồng hồ trong lúc zoom mở: theo §0.3 (chờ Paul chốt; đề xuất chạy tiếp).
- Zoom: `InteractiveViewer` (pinch + kéo, có sẵn trong Flutter) +
  `TransformationController` nối chạm đúp phóng/về 1× (InteractiveViewer
  không tự có double-tap). Trần phóng và `minScale`: **đề xuất chờ chốt**
  (draft đề xuất ~4× / min 1; căn cứ: play 1600 px trên màn ~1080 px vật lý
  thì phóng quá ~2–3× chỉ phóng mờ, nhưng phóng to vật lý vẫn có lợi cho
  người mắt yếu — số cuối Opus/Paul chốt, test WAF-T1-05 chỉ ghim cơ chế
  phóng >1 và về đúng 1).
- Ảnh trong zoom: **play trọn** (không ResizeImage, hoặc trần 1600 = trọn;
  giải mã max 9,5 MB theo §2.3 của draft). Ảnh ở màn chính: xem §2.4.
- Đóng zoom: nút đóng rõ ràng ≥56 dp có nhãn (§2.5) + Back hệ thống; chạm
  đúp không đóng (tránh đóng nhầm khi đang phóng).
- Nền màn zoom (tối trung tính từ token hay đen thuần): **đề xuất chờ
  Opus chốt** (dark theme đã có trần luminance nền 0,03 ở UI-2 — nếu dùng
  token thì theo trần đó).

### 2.3 iPad ngang / PC — hai cột

- Điểm gãy **đề xuất**: bề rộng ≥ 834 dp **và** rộng hơn cao → hai cột;
  834×1112 **dọc giữ một cột** như điện thoại phóng to (điểm gãy phải xét cả
  hướng, không chỉ bề rộng — test WAF-T1-08 ghim). Khung dọc cần trần dp
  tuyệt đối (§0.4).
- 1112×834 ngang: tranh cột trái (đề xuất ~55–60% bề rộng, contain, căn
  giữa dọc, tên tranh dưới tranh), câu + bank cột phải cuộn độc lập. Căn cứ
  số: tranh trung vị AR 1,262, cột tranh ~610 dp cho tranh cao ~483 dp
  trong thân ~778 dp — vừa. Tỉ lệ cột là đề xuất chờ chốt bằng golden.
- Rộng hơn nữa (PC): có trần bề rộng nội dung hay không — **chưa có chuẩn
  nào trong cây hiện tại được biết**; không tự phát minh trong contract
  này, để §10 hỏi Opus.
- Thiết kế điểm gãy/hai cột không được mâu thuẫn hướng sửa lỗi tablet
  ngang (§0.8) nếu bước đó đi sau.

### 2.4 Nguồn ảnh + trần giải mã

- Words chuyển từ thumb 600 px sang **play**. Hai phương án trần, **Opus
  chốt một** kèm số đo A23 (§6):
  (a) `ResizeImage(playPath, width: 1080)` — đúng biểu thức màn jigsaw
  (`app.dart:600`) và completion đường jigsaw, nên **dùng chung cache
  entry** với hai màn kia cho cùng puzzle; giải mã trung vị 3,5 MB / max
  6,0 MB. Lưu ý đã đo: `ResizeImage(width:)` chỉ chặn chiều ngang — tranh
  dọc 962×1600 không bị thu ở trần 1080.
  (b) Một bản trọn play duy nhất cho cả màn chính và zoom (không bản 1080
  riêng): ít entry cache hơn, giải mã max 9,5 MB.
- Kết luận có bằng chứng từ draft §2.3: play vốn bị pipeline chặn ở cạnh
  dài 1600 px nên nâng từ thumb lên play **không phải rủi ro bộ nhớ lớn**;
  rủi ro thật là cache tích lũy không trần (§0.5(c)) — đo trên A23, không
  kết luận từ phép tính.
- Nếu §0.5(a) được gộp: completion đường Words dùng cùng biểu thức đã chốt
  ở mục này, hết bất nhất 600/1080 trong cùng màn hoàn thành.

### 2.5 TalkBack / Semantics

- Khung tranh là nút có nhãn gồm tên tác phẩm + hành động, ví dụ
  "Artwork: <title>. Double tap to view full screen" — **chữ cuối chờ chốt**
  cùng giọng UI hiện có. Hiện trạng tranh không có nhãn nào là lỗi phải sửa
  ở bước này, test WAF-T1-09 ghim.
- Tên tranh hiển thị vẫn là text riêng: tránh đọc hai lần bằng cách gộp
  semantics hoặc exclude một phía — cơ chế chốt ở PR test, test ghim kết
  quả (mỗi tên tác phẩm xuất hiện đúng một lần trong cây semantics).
- Màn zoom: nút đóng có nhãn (ví dụ "Close artwork" — chờ chốt), tranh có
  nhãn tên tác phẩm; nếu §0.6 được duyệt, nút phóng to/thu nhỏ có nhãn và
  là control ≥56 dp.
- Giữ nguyên bất biến S2-04 (§1): nhãn chip theo vùng+vị trí, hai vùng
  container, notice live region, thông báo hoàn thành.

## §3 — Analytics, điều hướng, dữ liệu

Không đổi: sự kiện start bắn ở điểm điều hướng (`lib/app.dart` quanh
478–490), `onCompleted(elapsed)` đúng một lần khi ghép đúng, DAO/DB,
engine word (`Sentence`/`validator` không chạm), nội dung/manifest (đợt
soát 125 câu Words là việc riêng của điều phối, ngoài bước này — §11).
Zoom là route phụ: **đề xuất không thêm sự kiện analytics** cho mở/đóng
zoom; Opus xác nhận ở §10. Điều hướng vào Words và thoát Words không đổi
(zoom chỉ là route đè lên, Back đóng zoom trước).

## §4 — Test mới (viết trước, ID tiền tố WAF- — tiền tố chờ §0.1)

File mới đề xuất `test/features/word_play/word_play_artwork_test.dart`
(tên file chốt ở PR test). **Mỗi test ghi lỗi cài sẵn (mutant) nó phải
bắt** — bài học verdict UI-3: test không nêu mutant là test có nguy cơ
xanh rỗng. Dữ liệu dùng câu/tranh thật từ manifest như ghi từng mục.

- WAF-T1-01 — **Hình học tranh:** ở 390×844, tranh AR trung vị hiện
  `contain` trọn ngang trong khung, tỉ lệ render bằng tỉ lệ gốc, khung
  đúng trần §0.4. *Mutant phải bắt:* đổi lại `BoxFit.cover` hoặc khung
  64×64 → đỏ.
- WAF-T1-02 — **Nguồn ảnh:** provider cấp cho màn Words là play theo biểu
  thức §2.4 đã chốt, không phải thumb. *Mutant:* nối lại `_thumbImage`
  (600) → đỏ. (Test ở tầng shell/wiring như khuôn test nguồn ảnh hiện có.)
- WAF-T1-03 — **Tranh ghim:** câu 31 token thật (`space_1_09`), cuộn vùng
  chữ tới cuối — rect của khung tranh vẫn nguyên trong viewport, tên
  tranh vẫn hiện. *Mutant:* gộp lại một scroll chung → đỏ.
- WAF-T1-04 — **Zoom giữ ván + đồng hồ:** chọn vài token (và gây notice
  nếu dựng được), mở zoom, đóng — board, thứ tự chip đã chọn, notice y
  nguyên; hoàn thành ván sau đó vẫn `onCompleted` đúng một lần và elapsed
  không về 0 / không bị trừ đoạn zoom nếu §0.3 chốt tạm dừng. *Mutant:*
  `pushReplacement`, dựng lại State, hoặc reset stopwatch khi mở zoom → đỏ.
- WAF-T1-05 — **Zoom thật sự phóng:** chạm đúp → scale của
  `TransformationController` > 1; chạm đúp nữa → về đúng 1; nút đóng và
  Back hệ thống đều đóng được zoom. *Mutant:* InteractiveViewer không nối
  controller, hoặc double-tap không làm gì → đỏ.
- WAF-T1-06 — **Hai đuôi phân bố:** tranh dọc 0,601 (`space_1_02`) và
  panorama 2,424 (`landmarks_1_08`) đều không tràn, không bị cắt, khung
  đúng trần §0.4. *Mutant:* khung theo AR cố định 4:3 hoặc `BoxFit.fill`
  → đỏ.
- WAF-T1-07 — **Stress chữ to:** 320×568, chữ 200%, câu 31 token thật —
  không exception/overflow bố cục, mọi chip tới được bằng cuộn vùng chữ,
  khung tranh vẫn nguyên trần (không thu theo text scale, §2.1), nút mở
  zoom vẫn chạm được. *Mutant:* bỏ `Expanded`/vùng cuộn riêng → đỏ.
- WAF-T1-08 — **Hai cột:** 1112×834: tranh cột trái, câu/bank cột phải,
  hai vùng không chồng nhau, cuộn cột phải không kéo tranh. 834×1112:
  vẫn một cột. *Mutant:* điểm gãy chỉ theo bề rộng (iPad dọc bị hai cột)
  → đỏ.
- WAF-T1-09 — **Semantics:** nút khung tranh có nhãn gồm tên tác phẩm;
  nút đóng (và phóng/thu nếu §0.6 có) có nhãn; tên tác phẩm xuất hiện đúng
  một lần trong cây semantics; hai vùng chip giữ nhãn S2-04; cây Sáng =
  Tối. *Mutant:* tranh không nhãn như hiện tại, hoặc tên bị đọc hai lần
  → đỏ.
- WAF-T1-10 — **Golden Sáng + Tối:** bố cục mới ở trạng thái tất định,
  cùng khuôn `shot()` + font thật + `pumpAndSettle` (chi tiết khóa ở §5).
  *Mutant:* chụp giữa trạng thái chưa settle / sai theme → đỏ (golden là
  test so byte, mutant ở đây là quy trình chụp, ghi rõ để Opus cân).
- WAF-T1-11 — **Thiếu ảnh:** fixture thiếu/lỗi ảnh → khung giấy rỗng đúng
  kích thước, không crash, chạm khung rỗng không mở zoom, ván chơi trọn
  tới hoàn thành được. *Mutant:* errorBuilder trả hộp 0 dp hoặc khung
  rỗng vẫn mở zoom → đỏ.

Đỏ kỳ vọng trên nhánh test: file mới WAF-T1-01..11 đỏ vì hành vi chưa có
(nguồn ảnh, khung/ghìm, zoom, hai cột, nhãn tranh, golden mới), cộng đúng
các mục khóa đã sửa ở §5 cũng đỏ trên nhánh test. Thân PR test ghi rõ danh
sách đỏ này và bằng chứng phần khóa còn lại xanh; **đỏ ngoài danh sách là
dừng và báo, không nới danh sách lặng lẽ** (lệ UI-3 §4).

## §5 — Test đã khóa, golden, tests.lock (sửa có kiểm soát, phạm vi ghim)

Đúng các mục sau, không hơn; mọi sửa khóa nằm trong cùng chồng, khóa lại
hash, Paul duyệt PR test (phạm vi dòng cụ thể chốt sau khi đọc kỹ từng
test ở PR test — contract này ghim nguyên tắc và danh sách, không bịa số
dòng chưa đọc lại):

1. **Golden `test/goldens/word_play.png`** (WID-WP-09, trong
   `word_play_test.dart`) và **`test/goldens/word_play_dark.png`** (khuôn
   UI2-T5): tạo lại cả hai ở bố cục mới, trạng thái cuối tất định, cùng
   khuôn `shot()` + font thật + `pumpAndSettle` sau `shot(...)` (bài học
   C2 của UI-3). PNG vào bằng tree-sync từ head feat như UI-1/UI-2/UI-3.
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
6. Nếu §0.5(a)/(b) được gộp: golden/test của completion và mode select bị
   chạm tới đâu, sửa khóa tới đó theo đúng nguyên tắc trên và ghi vào
   danh sách đỏ kỳ vọng — phạm vi cụ thể bổ sung vào contract này bằng
   bản sửa trước khi mở PR test, không tự mở rộng trong lúc làm.

## §6 — Maestro và đo máy thật (PERF/PSS)

- **Maestro: không chạm Words.** `.maestro/` hiện chỉ có
  `persistence_restart.yaml` và `store_fake_purchase.yaml`, grep "word"
  cả hai file = rỗng. Điều kiện giữ nguyên: cả hai flow xanh **không sửa
  một byte**, chạy trên AVD như lệ. Bước này không thêm flow Maestro cho
  Words (không có hạ tầng flow Words để mở rộng trong phạm vi này; Opus
  cân ở §10 nếu muốn khác).
- **Cổng đo trước khi khóa số (đầu chồng feat):** trên Galaxy A23 của
  Paul, ghi `adb shell wm size` + `wm density` vào progress — đây là
  nguồn dp/density duy nhất được dùng để chốt số suy từ máy chuẩn (§0.7).
- **Đo trên A23, profile mode** (AVD chỉ indicative như lệ PERF-03/04):
  (a) mở màn Words với tranh nặng nhất (play 859 KB / giải mã max) —
  thời gian tới khung ổn định và p90 frame khi cuộn vùng chữ với câu 31
  token; (b) mở/đóng zoom + pinch — p90 ≤ `frame_p90_ms` (16 ms); (c)
  `dumpsys meminfo` Total PSS sau chuỗi thật: chọn puzzle → mode select
  → Words → zoom → hoàn thành → puzzle khác, lặp ×5, để thấy cache tích
  lũy có trần hay không (liên quan trực tiếp §0.5(c)).
- **Ngưỡng PSS tuyệt đối: chờ Opus/Paul chốt.** Số cũ ~250 MB trong
  MUSE_STEPS §6 là cho máy 2–3 GB; máy chuẩn nay 4 GB — contract này
  không tự đặt ngưỡng mới. Có tách một PERF riêng (kiểu PERF-05 cho cuộn
  Words + zoom) hay gộp vào cổng máy thật ở mục này: câu hỏi §10.
- Số đo ghi trong PR feat (lệnh đã chạy + số thật); nghiệm thu máy thật
  là cổng phát hành, không chặn merge (lệ §0.9).

## §7 — Phạm vi file theo PR + nhánh cổng (định nghĩa chờ tên §0.1)

Tên nhánh cổng và dòng ci.yml dưới đây viết theo tên đề xuất WORDS-1;
nếu §0.1 chốt tên khác, thay tên tương ứng, cấu trúc không đổi.

- PR contract: `harness/contracts/WORDS-1.md` (Paul duyệt; lời duyệt xác
  nhận §0.2–§0.4 và các quyết gộp/tách §0.5–§0.6, §0.8).
- PR test: file test mới §4, sửa khóa §5 (gồm hai golden qua tree-sync),
  `harness/tests.lock`. Không sửa thresholds trừ khi §0.4 chốt một trần
  cần ghi vào thresholds — nếu có, ghi kèm dẫn lời duyệt.
- PR feat: `lib/features/word_play/word_play_screen.dart` (bố cục +
  khung + vùng cuộn), file con cùng thư mục cho màn zoom nếu tách,
  `lib/app.dart` đúng dòng cấp ảnh Words theo §2.4 (và đúng dòng
  completion đường Words / mode select nếu §0.5(a)/(b) được gộp; trần
  cache nếu §0.5(c) được gộp — điểm chạm cụ thể ghi trong thân PR),
  `tool/check_e_step.sh` nhánh WORDS-1 (định nghĩa dưới) +
  `tool/evaluate.sh` một dòng, `harness/MUSE_STEPS.md`,
  `harness/progress.md`; Paul áp một dòng ci.yml qua web UI (phòng gửi
  link edit đúng nhánh + file hoàn chỉnh như lệ UI-3).
- Không đụng: `content/`, `config/`, DAO/DB, engine word, token/theme,
  `.maestro/`, puzzle select, màn jigsaw (gồm lỗi tablet ngang — §0.8,
  trừ khi Opus/Paul chốt khác ở §0.1/§0.8).

**Nhánh `check_e_step.sh WORDS-1`** (cùng khuôn nhánh UI-3; feat cài đúng
định nghĩa này, không tự nới):

- File phải tồn tại: `lib/features/word_play/word_play_screen.dart`,
  `lib/app.dart`, file test mới §4, `test/goldens/word_play.png`,
  `test/goldens/word_play_dark.png`.
- Không test bị skip trong file test mới (cùng grep `skip:`/`@Skip(`/`
  markTestSkipped(` như UI-2/UI-3).
- Mọi ID `WAF-T1-01`..`WAF-T1-11` có mặt trong file test mới.
- Cấm `BoxFit.cover` trong `lib/features/word_play/` (bệnh gốc của bước
  này); cấm `Color(0x`/`Colors.` trong `lib/features/` (cổng UI-1 giữ
  nguyên); không `pushReplacement` trong file màn Words (bất biến §2.2).
- `harness/tests.lock` có mục cho file test mới và hai golden.
- Không giá cứng trong `lib/` (cổng đứng yên).
- Xanh thì in đúng `check_e_step: OK for WORDS-1`.

## §8 — Điều kiện xong bước này

CI 5/5 trên PR feat và trên main sau merge; `check_e_step.sh WORDS-1` OK
(tên theo §0.1); `verify_tests_lock` OK; **diff `test/` + `tests.lock`
giữa nhánh test và nhánh feat rỗng** (lệ chồng UI-1/UI-2/UI-3); **golden
có sẵn nào ngoài `word_play.png`/`word_play_dark.png` đổi byte thì DỪNG
và báo issue #2** (kể cả golden completion/mode select nếu §0.5 được
gộp — tạo lại golden ngoài danh sách §5 là dừng); Maestro hai flow xanh
không sửa; số đo A23 §6 ghi trong PR feat; bước 9 trên main PASS.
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
- **Nguyên tắc tâm lý theo số:** **P4** (tranh là nội dung và phần thưởng
  trực quan của ván Words — người chơi phải nhìn được tranh mới ghép được
  câu), **P7** (công thái học — tranh luôn hiện khi ghép chữ, zoom giữ
  nguyên ván/đồng hồ, TalkBack có đường dùng zoom), **P1** (khung giấy +
  giấy thừa quanh tranh dọc/panorama giữ cảm giác tập tranh bảo tàng,
  không cắt xén tác phẩm). Không chạm P2/P3/P5/P6.
- **Nhịp phiên:** nhịp chơi chính của mode Words (không phải nhịp kết
  phiên như UI-3) — tranh hiện diện suốt ván là điều kiện của chính
  gameplay, không phải trang trí.
- **Phương án đã loại:** giữ thumb nhưng phóng to (vẫn là bản 600 px mờ
  trong khung lớn, và vẫn cắt nếu cover); collapsing app bar cho tranh
  (trạng thái/thu gọn khó kiểm, tranh vẫn có lúc khuất — cơ chế ghim cố
  định đơn giản và kiểm được); một scroll chung nhưng tranh `sticky` nửa
  vời; thay route để mở zoom (mất ván + đồng hồ, §2.2); thu tranh theo
  text scale (§2.1 — tranh là nội dung); gộp sửa lỗi tablet ngang vào
  bước này (đề xuất loại ở §0.8 — khác màn jigsaw, chờ Opus/Paul chốt);
  sửa nội dung 125 câu trong bước này (đợt soát clues riêng, §11).

## §10 — Câu hỏi mở cho Opus

1. **Đánh số/tên bước** (§0.1): WORDS-1 riêng, "UI-3.5", hay đổi thứ tự
   số với Shelf? Tiền tố test `WAF-` và tên nhánh cổng theo đó.
2. **Thứ tự lỗi tablet ngang** (§0.8): bước riêng sau bước này (đề xuất
   phòng) hay gộp một phần? Nếu bước riêng, contract này cần ghim gì ở
   điểm gãy hai cột để không phải sửa lại sau?
3. **Gộp/tách ba việc cùng gốc** (§0.5): completion đường Words (đề xuất
   gộp), mode select, trần cache + evict — gộp tới đâu thì bước chưa
   phình quá?
4. **Trần khung** (§0.4): 40% thân có đúng ở 320×568 không; có bậc theo
   chiều cao cho màn thấp; trần dp tuyệt đối cho iPad dọc là bao nhiêu;
   khung cố định hay co theo tranh?
5. **Một bản ảnh hay hai** (§2.4): 1080 chung cache với jigsaw, hay trọn
   play duy nhất? Trần phóng zoom (~4× đề xuất) chốt bao nhiêu?
6. **Nút phóng/thu cho TalkBack** (§0.6) trong phạm vi v1 không; nền màn
   zoom theo token (trần luminance 0,03) hay đen thuần?
7. **Đo hiệu năng:** tách PERF riêng (PERF-05) cho cuộn Words + zoom hay
   gộp cổng §6; ngưỡng PSS cho A23 4 GB là bao nhiêu?
8. **Analytics mở zoom:** giữ đề xuất không thêm sự kiện, hay đo tỉ lệ mở
   zoom để biết người chơi có dùng không?
9. **Maestro:** giữ không flow Words (§6), hay thêm flow Words tối thiểu
   khi đã có màn zoom (mở Words → mở/đóng zoom → hoàn thành)?
10. **Tên tranh 2 dòng** (§2.1) và trần bề rộng nội dung ở PC (§2.3): có
    chốt chuẩn nào không, hay để golden quyết?

## §11 — Ngoài phạm vi

UI-4 Shelf + thẻ Continue; sửa lỗi tablet ngang ở màn jigsaw (hàng đợi
riêng, §0.8 — trừ khi Opus/Paul chốt khác); khôi phục ván dở Words; sửa
nội dung 125 câu Words và lỗi dữ liệu manifest (đợt soát clues/Gemini/
Opus Max riêng của điều phối — gồm cả việc trần 22 token cho câu Level 1
mà Opus Max đã nêu ở verdict Words `7583833919`, thuộc đợt nội dung,
không thuộc bước giao diện này); đổi engine word/chip kéo-thả; âm
thanh/haptic; Daily/Mystery/v1.1; trần cache nếu §0.5(c) chốt tách bước
riêng; publish/build phát hành; tài khoản/tiền.

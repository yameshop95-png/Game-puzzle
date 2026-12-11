# Contract UI-3 — Màn hoàn thành: đảo F2, bỏ "Best", nghi thức 3 lớp + PERF-04 (bản sửa theo verdict CHỈNH `7578647264` + `7580244423`)

Cơ sở: main `eab1f34` (UI-2 đã merge, bước 9 PASS, CI 5/5, tests.lock 85 mục).
Bản này sửa đủ C1–C13, 3 điểm "cần Paul/James biết trước" và các chốt §9 của
verdict Opus `7578647264`, cộng ba mục của verdict soát lại mức medium
`7580244423` (N1 PERF-04/driver, mô tả WID-CP-03, §0.7) và hai gợi ý không
chặn của verdict đó, cho PR #115 (head trước `aa75d4e`).
Nguồn chốt:

- **Verdict cổng UI/UX `7516341004`** (Q3 + bộ 5 sửa điểm (e) + thứ tự triển khai):
  UI-3 = "màn hoàn thành: bỏ 'Best', dời 'Time', nghi thức 3 lớp và PERF-04".
  Nghi thức 3 lớp độc lập **ép phẳng → dấu mộc → lật trang**; lật trang hạ cấp
  đầu tiên, biến đổi 2D trên ảnh đã cache, không shader, không blur; thang hạ
  cấp lật trang → cross-fade → chỉ dấu mộc. Bất biến: chạm để bỏ qua;
  `disableAnimations` hoặc TalkBack bật → hiện ngay trạng thái cuối; trần tổng
  ≤ 2.500 ms (trạng thái xác nhận xem §0.2); node "Completed" và "Play again"
  có mặt từ khung đầu; Maestro persistence xanh không sửa. Đo PERF-04 (profile)
  trên máy Paul theo luật cổng phương án A ở §6 (trung vị — tính riêng từng
  chỉ số — của 5 lượt xác nhận Impeller bật, cùng commit, cùng phiên, p90
  ≤ 16 ms; ít nhất một lượt tắt đo để chẩn đoán, không chặn); chạy lại PERF-03.
- **Paul duyệt đảo F2 lúc 17:51 AEDT 10/12/2026** (phòng build): thứ tự cuộn
  thành **tranh → tên puzzle → truyện → Time**. Đây là việc Paul cần quyết số 5
  của verdict cổng; thủ tục theo điểm (e): sửa contract, viết lại WID-CP-10(ii),
  cập nhật tests.lock, Paul duyệt code owner. Bản ghi trên issue #2 xem §0.7.
- `harness/thresholds.yaml`: `ritual_max_ms: 2500`, `perf_04_p90_ms: 16`,
  viewports [320, 390, 834, 1112], text_scale 2.0, touch 56dp.
- `harness/ux_rubric.md` §5, nhịp 4: tranh trọn vẹn + truyện + dấu mộc trong
  trần `ritual_max_ms`, cùng bộ bất biến như verdict Q3; §5.2(c) hồ sơ lý do
  5 trường ở §9 của contract này; §5.3 cổng máy thật.

## §0 — Quyết định của Paul

1. Đảo F2: **có** (17:51 AEDT 10/12/2026) — Time xuống dưới truyện.
2. Trần nghi thức 2.500 ms: **đề xuất ở PR #108; Paul xác nhận khi duyệt PR
   này** (C10). `thresholds.yaml` dòng 25 hiện vẫn ghi "proposal, pending
   Paul's confirmation" — bản trước ghi "đã OK ở bước 0/UI-2" là nói quá.
   PR test sửa chú thích dòng 25 thành đã xác nhận, dẫn lời duyệt PR #115.
3. Dấu mộc v1: **vẽ bằng token** (Paul OK 17:55 AEDT 10/12/2026) — đĩa giấy +
   vòng màu cáo/monogram, không chờ asset cáo thật và không thêm file nhị phân
   ở UI-3. Spec ghim ở §2.4.
4. Golden màn hoàn thành: **thêm `completion_light.png`** (Paul OK 17:55 AEDT
   10/12/2026) ngoài việc tạo lại `completion_dark.png`, để khóa cả hai theme.
5. Máy chuẩn (nguồn, C10): **Samsung Galaxy A23 SM-A235F/DS, Android 14
   (One UI 6.1), RAM 4 GB / storage 128 GB** — Paul xác nhận qua ảnh chụp
   About-phone, software-info và Device Care tối 09/12/2026.
   `reference_device` trong thresholds hiện vẫn `pending` cả ba trường, và
   dòng 20 của thresholds ghi "Paul fills in each field" — nên ở PR test James
   chỉ điền ba trường theo nguồn này kèm dẫn lời duyệt của Paul, không tự điền
   thay Paul; Paul xác nhận khi duyệt PR test.
6. Còn cần Paul khi chồng chạy: duyệt code owner các PR chạm đường dẫn của Paul;
   áp dòng ci.yml UI-3; nghiệm thu máy thật + PERF-04 là **cổng phát hành**,
   không chặn merge (lệ UI-1/UI-2, rubric §5.3).
7. Bản ghi quyết định (C11 + verdict `7580244423` mục 3): bản ghi hai quyết
   định §0.1/§0.3/§0.4 (17:51/17:55 AEDT) nằm ở comment issue #2 `7580050702`,
   và đó là **bản James ghi lại** lời Paul quyết trong phòng build, không phải
   Paul tự đăng. **Xác nhận duy nhất của chính Paul** là lời duyệt code owner
   của Paul trên PR #115 (cho §0.1–§0.4, gồm trần §0.2) và trên PR test (cho
   `reference_device`, §0.5). Hiện chưa có lời duyệt nào của Paul; comment của
   James không tính là lời duyệt. Chưa có lời duyệt PR #115 thì chưa mở PR test.
8. Luật cổng PERF-04 — phương án A (ghi theo đúng §0.7): Opus đề xuất ở comment
   issue #2 `7611246740` (cổng theo renderer mặc định — Impeller bật — thay vì
   bắt buộc cả hai chế độ). **Paul quyết chọn phương án A lúc 16:52 AEDT
   11/12/2026 trong phòng build**; bản James ghi lại quyết định đó nằm ở comment
   `7611551406` và thân PR #120 — bản ghi lại không phải xác nhận của chính
   Paul. **Xác nhận của chính Paul trên GitHub:** comment của Paul trên PR
   #120 `7616670375` (20:55 AEDT 11/12/2026), nêu rõ phương án A và duyệt PR
   #120 tại head lúc đó; lời duyệt code owner tại head cuối của PR #120 là căn
   cứ chốt. Định nghĩa luật đầy đủ ở §6; đồng bộ ở `harness/thresholds.yaml`
   (khóa `perf_04_p90_ms`) và rubric §5.3.

## §1 — Điều khoản đã khóa bị chạm

| Điều khoản gốc | Thay bằng ở UI-3 | Giữ nguyên |
|---|---|---|
| S4-05 §3.1 (F2): ảnh → tên → Time → Best → truyện | ảnh → tên → truyện → Time; "Best" không còn render | C1 hai nút ghim đáy ngoài vùng cuộn; nguồn ảnh §6 hai call site; hook §4.1–§4.3 + §5 |
| S4-05 §2: thiếu ảnh+truyện render "tên + Time + Best + 2 nút"; có truyện thì truyện sau Time/Best (F2) | Thiếu cả hai: tên → Time + 2 nút; truyện đứng trên Time | Hai tham số không bắt buộc `image`/`story`; ảnh cao tối đa 240dp, `BoxFit.contain`, `errorBuilder` giữ `SizedBox(height: 240)` |
| S4-05 §3.3 C2: "Tên/Time/Best giữ khuôn `ExcludeSemantics`" | Tên/Time giữ khuôn `ExcludeSemantics`; "Best" không còn widget | Một node `Completed`; truyện `Semantics(container: true)` riêng; ảnh `excludeFromSemantics: true` trên chính `Image` |
| S4-05 §4.4 C6 + §10: "không thêm nghi thức/trang trí mới (hướng 'chữ ký' Paul đang HOÃN)"; §10 ngoài phạm vi "thêm phong cách 'chữ ký'" | **Gỡ phần nghi thức trong phạm vi màn hoàn thành**: UI-3 được thêm nghi thức 3 lớp + dấu mộc theo verdict cổng `7516341004` Q3 | Không thêm font; ModeSelect không thêm trang trí; phần "chữ ký" còn lại (Kệ, thẻ Continue) vẫn ngoài UI-3, thuộc UI-4 |
| S1-05 §4 (qua S4-05 §1b): hiện "Best: m:ss" khi có `bestSeconds` | Không render "Best" trong mọi trường hợp | Chữ ký constructor (xem §2.1), `onPlayAgain`, `popUntil(isFirst)`, nhãn `Completed`, thời điểm push sau `markSolved`, `formatClock` |
| S1-05 §10, hàng WID-CP-03: `bestSeconds = 95` → hiện `Best: 1:35` | `bestSeconds = 95` → không có `Best:` ở bất kỳ đâu (sửa test có kiểm soát §5.2, hệ quả bắt buộc theo verdict `7578647264` §9(i)) | ID `WID-CP-03` (mô tả đổi theo §5.2); WID-CP-04 (null → không "Best:") nguyên văn |
| UI-1/UI-2 token + bất biến hai theme | Không thêm token màu mới; dấu mộc dùng token có sẵn (`disc`, màu cáo theo lớp của nó, `edge`) | Cấm `Color(0x…)`/`Colors.` trong `lib/features/**`; đổi theme chỉ đổi màu; cây semantics/layout hai theme như nhau |

## §2 — Quyết định thiết kế

### 2.1 `bestSeconds`: giữ tham số, ngừng render (Opus chốt, verdict §9(i))

`bestSeconds` hiện bằng đúng "Time" ở cả hai call site (`lib/app.dart:659,754`
— verdict cổng điểm (e) đã ghi). Chốt: **giữ tham số trong constructor nhưng
không render**, đánh dấu deprecated trong doc comment; hai call site bỏ dòng
truyền `bestSeconds`. Lý do: xoá tham số sẽ vỡ biên dịch **5 file test đã khóa**
đang truyền nó — `completion_screen_test.dart`, `completion_story_test.dart`,
`theme_invariance_test.dart` (UI2-T2-09), `ui2_dark_goldens_test.dart`
(UI2-T5-12) và `text_scale_test.dart:165` (WID-FS-03). Xoá hẳn tham số để một
bước dọn dẹp riêng nếu Opus muốn.

Hệ quả bắt buộc: **WID-CP-03** (`completion_screen_test.dart:45–51`) sẽ đỏ khi
bỏ "Best", ngoài WID-CP-10(ii) mà verdict cổng đã nêu; verdict `7578647264`
§9(i) xác nhận sửa nó là hệ quả bắt buộc. Phạm vi sửa ghim ở §5. WID-CP-04
(null → không có "Best:") vẫn xanh nguyên.

### 2.2 Bố cục và Semantics sau đổi

- Phần cuộn (`SingleChildScrollView`): ảnh (nếu có, cao 240dp, `BoxFit.contain`,
  `errorBuilder` giữ `SizedBox(height: 240)`) → tên puzzle → truyện (nếu có,
  toàn văn) → `Time: m:ss`. Không có "Best" ở bất kỳ đâu.
- Thiếu truyện: ảnh → tên → Time. Thiếu ảnh: tên → truyện → Time. Thiếu cả hai:
  tên → Time + hai nút (vẫn là màn hợp lệ; các test S1-05 còn lại xanh).
- Hai nút `Play again` / `Back to themes` ghim đáy ngoài vùng cuộn, nhãn/thứ tự/
  callback nguyên từng chữ (C1), bấm được từ khung đầu kể cả khi nghi thức đang
  chạy.
- Semantics: đúng **một** node `Completed`; truyện là `Semantics(container:
  true)` riêng; ảnh `excludeFromSemantics: true`; tên/Time giữ khuôn
  `ExcludeSemantics` hiện tại; dấu mộc là trang trí thuần — `ExcludeSemantics`,
  không tạo node, không đổi cây semantics giữa hai theme hay giữa các trạng thái
  nghi thức. Toàn bộ nội dung (gồm truyện và Time) có mặt trong cây từ khung đầu;
  nghi thức chỉ là biến đổi hình ảnh, không chèn/gỡ widget nội dung theo thời gian.
- Mọi lớp opacity của nghi thức dùng **`alwaysIncludeSemantics: true`** (C5) để
  nội dung đang mờ vẫn có mặt trong cây semantics từ khung đầu; chạm để bỏ qua
  đi qua `Listener` (§2.3), không thêm node semantics nào.

### 2.3 Nghi thức 3 lớp

Một `AnimationController` duy nhất trong `CompletionScreen` (chuyển sang
`StatefulWidget`; chữ ký constructor không đổi; **dispose controller** trong
`dispose()` — C5), tổng **1.800 ms** — 600/500/700 và cơ chế hằng số đã được
Opus chốt (verdict §9(ii), với điều kiện C4/C6/C7); trần `ritual_max_ms` là
bất biến:

1. **Ép phẳng (0–600 ms):** tranh "ngồi xuống" trang — scale nhẹ từ 1,04 → 1,0
   kèm bóng/mép giấy (`edge`) ổn định lại; chỉ `Transform` 2D trên ảnh đã cache.
2. **Dấu mộc (600–1.100 ms):** dấu mộc cáo hiện ở góc tranh trên đĩa giấy
   (`disc`), scale 1,25 → 1,0 + opacity 0 → 1 như một lần đóng mộc; sau đó đứng
   yên vĩnh viễn trong trạng thái cuối.
3. **Lật trang (1.100–1.800 ms):** khối truyện lộ ra bằng **biến đổi affine 2D**
   (C4 — chỉ tịnh tiến/scale trục, **không thành phần perspective**, bỏ hẳn
   "perspective Matrix4" của bản trước) + opacity, trên khối truyện có
   **`RepaintBoundary`**; không đổi layout cuối.

Cấm trong `lib/features/completion/` (C4, cổng grep ở §7): `BackdropFilter`,
`ImageFilter`, `MaskFilter.blur`, `ShaderMask`, `FragmentShader`.

Bất biến (nguyên verdict Q3 + rubric nhịp 4):

- **Chạm để bỏ qua:** một `Listener` bọc vùng nội dung (C5 — không
  `GestureDetector`, không thêm node semantics); chạm xuống bất kỳ đâu trên
  vùng nội dung trong lúc nghi thức chạy → nhảy ngay tới trạng thái cuối
  (controller về 1,0). Hai nút đáy nằm ngoài `Listener` này nên chạm nút vẫn
  là hành vi của nút, không bị nuốt.
- **`disableAnimations` hoặc TalkBack bật** (`MediaQuery.disableAnimations`
  hoặc `MediaQuery.accessibleNavigation`) → không chạy controller, render ngay
  trạng thái cuối từ khung đầu.
- Node `Completed` và `Play again` có mặt từ khung đầu; không chặn cuộn, không
  chặn nút trong lúc chạy.
- Trạng thái cuối = bố cục §2.2 + dấu mộc đứng yên; không animation lặp, không
  timer nào sống sau khi xong (test `pumpAndSettle` hiện có phải settle được).
- Thiếu ảnh: bỏ lớp 1–2 về mặt hình (không có tranh để ép/đóng mộc), truyện hiện
  ngay hoặc chỉ cross-fade ngắn; thiếu truyện: bỏ lớp 3. Không trường hợp nào
  vượt trần hay để màn trống chờ.
- **Thang hạ cấp — ba nấc định nghĩa rõ (C6):**
  - **Nấc 0 — lật trang (mặc định):** đủ 3 lớp như trên.
  - **Nấc 1 — cross-fade:** lớp 1–2 giữ nguyên; lớp 3 chỉ cross-fade opacity
    của khối truyện, không biến đổi affine.
  - **Nấc 2 — chỉ dấu mộc:** tranh và truyện ở trạng thái cuối ngay từ khung
    đầu; chỉ dấu mộc chạy lớp 2.
  - **Trạng thái cuối của ba nấc giống hệt nhau** — cùng layout, cùng cây
    semantics, cùng golden; nấc chỉ đổi đường đi, không đổi đích.
  - Cơ chế: một hằng cấu hình nội bộ của màn, kèm **điểm tiêm test
    `@visibleForTesting`** để UI3-T1-12 dựng được cả ba nấc. **Chỉ hạ nấc khi
    PERF-04 trên máy chuẩn (§0.5) trượt p90 theo luật cổng ở §6 (phương án A:
    trung vị 5 lượt Impeller bật; lượt tắt không chặn), và chỉ sau phép thử
    phân pha: trước khi lấy một lượt trượt làm căn cứ hạ nấc, phải phân pha
    timeline của lượt đó (pha nghi thức hoàn thành tách khỏi pha giải màn
    chơi/chuyển cảnh) và ghi kết quả phân pha vào hồ sơ đo — nếu phần trượt
    nằm ngoài pha nghi thức thì không hạ nấc vì lượt đó, mà báo issue #2 xin
    quyết định riêng (tiền lệ: lượt Impeller tắt tại main `fc34ca0` trượt ở
    pha giải màn chơi, không phải pha nghi thức — phân pha ở verdict
    `7611246740`)** — hạ một nấc bằng đổi hằng + ghi
    sổ, không cần contract mới; số AVD indicative không đủ căn cứ hạ nấc.
    Không tự đo máy lúc chạy để chọn nấc trong v1 (tránh hành vi không tất
    định trong test).

### 2.4 Dấu mộc — v1 vẽ bằng token, spec ghim (Paul đã chốt; gợi ý verdict)

Repo chưa có asset dấu mộc (`assets/` chỉ có fonts + privacy; token `disc` đã
dành sẵn "đĩa giấy sau dấu mộc"). Paul đã OK lúc 17:55 AEDT 10/12/2026: v1 không
thêm file nhị phân. Spec ghim để golden không trôi:

- Vẽ bằng `CustomPaint`/widget từ token có sẵn: đĩa giấy `disc`, vòng dùng
  token `tertiaryFox`, chữ/monogram ngắn ở giữa, mép `edge` nếu cần; không
  token màu mới, không `Color(0x…)`/`Colors.`.
- **Không dùng widget `Image` hay `ImageProvider`** — WID-CP-09 đếm đúng một
  `Image` trên màn (tranh); dấu mộc bằng `Image` sẽ làm test khóa đó đỏ.
- Là lớp phủ (overlay) **nằm trọn trong hộp layout 240dp của ảnh, ở một góc
  cố định** (góc dưới-phải của hộp), không chiếm chỗ trong cột cuộn, không đổi
  layout khi hiện/ẩn; thiếu ảnh thì không có dấu mộc (§2.3), và **nhánh
  `errorBuilder` (ảnh lỗi tải) cũng không có dấu mộc** — không có tranh hiện
  ra thì không đóng mộc lên hộp trống.
- `ExcludeSemantics`, không node semantics, hai theme cùng hình học, chỉ khác
  màu token.
- Hình cáo giấy thật (từ icon chính thức) là nâng cấp sau nếu Paul muốn; đổi
  hình sau UI-3 phải tạo lại golden theo thủ tục sửa khóa.

## §3 — Analytics, điều hướng, dữ liệu

Không đổi: `markSolved` trước khi push, `pushReplacement`, sự kiện analytics ở
hai call site và ở `onPlayAgain` (S4-01 SA-AN-5), DAO/DB (không migration —
`bestSeconds` chưa từng là số đọc từ DB), RevenueCat, nội dung/manifest.
Nghi thức không phát sự kiện analytics mới.

## §4 — Test mới (viết trước, ID tiền tố UI3-)

File mới `test/features/completion/completion_ritual_test.dart` (golden Sáng
UI3-T1-11 cùng file, cùng khuôn `shot()`; golden Tối sửa ở §5.3):

- UI3-T1-01: thứ tự dọc mới — tranh trên tên, tên trên truyện, truyện trên
  `Time`; không có `Best:` dù truyền `bestSeconds`.
- UI3-T1-02: thiếu truyện / thiếu ảnh / thiếu cả hai → bố cục §2.2, không lỗi.
- UI3-T1-03 (C7): ngay **khung đầu**, trước khi nghi thức chạy xong — đúng một
  node `Completed`, `Play again` hiện và bấm được (callback được gọi), truyện
  có mặt trong cây widget và cây semantics dù lớp opacity chưa tới 1
  (`alwaysIncludeSemantics: true`, §2.2).
- UI3-T1-04 (C7): chạm vùng nội dung giữa nghi thức (qua `Listener`) → trạng
  thái cuối ngay trong khung kế (dấu mộc ở opacity/vị trí cuối, truyện hiện
  trọn, controller xong); và chạm `Play again` giữa nghi thức vẫn gọi callback
  của nút, không bị lớp bỏ qua nuốt.
- UI3-T1-05: `disableAnimations: true` → trạng thái cuối ở khung đầu.
- UI3-T1-06: `accessibleNavigation: true` (TalkBack) → như trên.
- UI3-T1-07 (C7): pump đúng **`ritual_max_ms`** (đọc từ thresholds, không ghim
  số cứng trong test) từ khung đầu → đã ở trạng thái cuối; sau đó không còn
  frame nào được hẹn (`pumpAndSettle` kết thúc ngay). Trần được ghim bằng hành
  vi này, không bằng cách đọc hằng nội bộ.
- UI3-T1-08: truyện dài nhất thật (landmarks_1_24, 667 ký tự) ở 320×568dp chữ
  200% → không overflow, cuộn tới được `Time` ở cuối, hai nút vẫn bấm được.
- UI3-T1-09 (C7 — nhiều kích thước): trạng thái cuối không overflow và hai nút
  bấm được ở mọi cỡ của cổng — 320×568, 390×844, 834×1112 (iPad dọc),
  1112×834 (iPad ngang), chữ 100% và ca chữ 200% ở 320dp đã có ở T1-08; nói
  rõ trong PR test cỡ nào render trong test, máy thật là cổng phát hành §5.3.
- UI3-T1-10: dấu mộc không tạo node semantics; cây semantics Sáng = Tối ở trạng
  thái cuối (bổ trợ UI2-T2-09, không thay nó).
- UI3-T1-11 (C7 — golden Sáng): `completion_light.png` ở trạng thái cuối, cùng
  khuôn `shot()` của UI-2 (390×844, dpr 1,0), **font thật** nạp bằng
  `FontLoader`, **`pumpAndSettle` sau `shot(...)`** trước khi chụp (C2 — helper
  `shot()` chỉ pump khung 0 nên không settle là chụp giữa nghi thức).
- UI3-T1-12 (C7 — ba nấc hạ cấp): tiêm từng nấc 0/1/2 qua điểm
  `@visibleForTesting` (§2.3); mỗi nấc settle được, và **trạng thái cuối ba
  nấc giống hệt nhau** — cùng thứ tự dọc, cùng cây semantics, dấu mộc và
  truyện ở trạng thái cuối.

Đỏ kỳ vọng trên nhánh test (C8): file mới UI3-T1-01..12 đỏ vì hành vi chưa có
(thứ tự/Best/nghi thức/nấc/golden Sáng), **cộng đúng các mục khóa đã sửa ở §5
cũng đỏ trên nhánh test** — **WID-CP-03** (code cũ còn hiện "Best:"),
**WID-CP-10** (thứ tự cũ), **UI2-T5-12** (golden `completion_dark.png` mới
không khớp màn cũ), **golden Sáng** UI3-T1-11. Thân PR test ghi rõ danh sách đỏ
này và bằng chứng phần khóa còn lại xanh, theo lệ S4-05 §7; đỏ ngoài danh sách
là dừng và báo, không nới danh sách lặng lẽ.

## §5 — Test đã khóa, golden, tests.lock (sửa có kiểm soát, phạm vi ghim C9)

Đúng các mục sau, không hơn; mọi sửa khóa nằm trong cùng chồng, khóa lại hash,
Paul duyệt PR test:

1. `completion_story_test.dart` **WID-CP-10**: **chỉ thay khối (ii) dòng
   119–127** (comment F2 + ba `getTopLeft` + hai assert thứ tự) thành thứ tự
   mới — truyện trên `Time`, không có `Best:`; (i) và (iii) và phần còn lại của
   file không đụng một byte.
2. `completion_screen_test.dart` **WID-CP-03**: **chỉ thay dòng 45–51**; giữ
   ID `WID-CP-03` (để `check_ids_declared S1-05` pass) nhưng **đổi mô tả**
   thành `'WID-CP-03 never shows Best even when bestSeconds is given'` — mô tả
   cũ "shows the best time when bestSeconds is given" nói ngược assert mới
   (verdict `7580244423` mục 2); assert: không có `Best:` dù
   `bestSeconds: 95`. WID-CP-04 và phần còn lại không đụng.
3. `ui2_dark_goldens_test.dart` **UI2-T5-12** (C2): thêm đúng
   **`await tester.pumpAndSettle();` sau `shot(...)`** trước `expectLater` —
   helper `shot()` chụp khung 0, không settle thì `completion_dark.png` sẽ là
   khung đầu nghi thức, sai và không tất định. Không sửa ca golden nào khác
   trong file. Golden `test/goldens/completion_dark.png` tạo lại ở trạng thái
   cuối (mất "Best", Time xuống dưới, có dấu mộc); `completion_light.png` mới
   theo UI3-T1-11 (Paul duyệt §0.4). Cả hai golden chụp ở trạng thái cuối tất
   định, không chụp giữa nghi thức; PNG vào bằng tree-sync từ head feat như
   UI-1/UI-2.
4. `harness/tests.lock`: cập nhật hash ba file test sửa (mục 1–3) + golden
   đổi/thêm + file test mới + `integration_test/perf_ritual_test.dart` (§6);
   không xoá mục nào khác.

Mọi test khóa khác xanh không sửa một byte — đặc biệt WID-CP-09 (đúng một
`Image`, §2.4), UI2-T2-09 (bất biến hai theme; builder truyền
`bestSeconds: 125` vẫn biên dịch nhờ §2.1), UI1-OVF-03, text_scale (gồm
WID-FS-03 ở `text_scale_test.dart:165`), completion_flow,
word_completion_flow, analytics_flow, nav_guard. Nếu animation làm một test
khóa nào không settle được, đó là lỗi của feat, không phải lý do sửa test.

## §6 — Maestro và PERF

- `.maestro/persistence_restart.yaml` xanh **không sửa một byte** (assert
  `Completed` + `Play again` — cả hai có từ khung đầu theo §2.3); chạy trên AVD
  api30 từ nhánh feat như lệ.
- **PERF-04 ở file mới `integration_test/perf_ritual_test.dart`, thuộc PR
  test** (C3 — không phải PR feat). **Không sửa `integration_test/perf_test.dart`**
  và không sửa driver đã khóa `test_driver/perf_driver.dart` (tests.lock dòng
  67), vì driver chỉ tóm tắt `data['timeline']` — nên **PERF-04 giữ đúng
  `reportKey: 'timeline'`** trong `perf_ritual_test.dart` (N1, verdict
  `7580244423`; reportKey khác sẽ không sinh `timeline_summary.json`, không
  đọc được p90). Mỗi lần `flutter drive` là một tiến trình riêng; **sau mỗi
  lượt đo phải lưu/đổi tên `build/timeline.timeline_summary.json`** — mỗi
  lượt một tên file riêng (5 lượt xác nhận Impeller bật, lượt Impeller tắt,
  PERF-03) để lượt sau không ghi đè lượt trước. **Hồ sơ từng lượt:** tên file
  summary, số p90 build và rasterizer của lượt, nhiệt độ pin đầu lượt, và
  việc nghỉ ≥ 3 phút trước lượt đó; hồ sơ đo ghi cả 5 số p90 từng chỉ số và
  trung vị của chúng. Nội dung: trace
  nghi thức hoàn thành trọn vẹn (giải 3×3 → màn hoàn thành → trạng thái cuối),
  profile mode; cổng thật là máy chuẩn §0.5 (Galaxy A23 SM-A235F/DS, Android
  14, RAM 4 GB), p90 ≤ `perf_04_p90_ms` (16 ms) theo **luật cổng phương án A
  (§0.8 — đề xuất Opus `7611246740`, Paul quyết 16:52 AEDT 11/12/2026, xác
  nhận của chính Paul ở PR #120 `7616670375`): cổng tính ở renderer mặc định
  của bản phát hành (Impeller bật) bằng trung vị của 5 lượt đo xác nhận —
  trung vị tính riêng cho build p90 và cho rasterizer p90; 5 lượt là lượt
  mới, cùng commit, cùng phiên, lấy 5 lượt hợp lệ đầu tiên; ít nhất một lượt
  Impeller tắt vẫn bắt buộc đo, ghi số và phân pha nhưng không chặn cổng;
  nghỉ ≥ 3 phút giữa mọi lượt (kể cả lượt tắt) và ghi nhiệt độ pin từng
  lượt**. Số AVD
  chỉ indicative (SA-S6-1), ghi trong PR feat; chỉ số máy chuẩn mới được hạ
  nấc (§2.3).
- Cơ chế Impeller (đã kiểm trên Flutter 3.50.1 đang dùng): renderer mặc định
  của bản phát hành trên Android là Impeller; cờ verbose-only
  `--[no-]enable-impeller` có ở `flutter drive` (thấy trong `flutter drive -h
  -v`) dùng để ép tường minh từng chế độ khi đo — không dựa vào câu trợ giúp
  của cờ để kết luận renderer mặc định. Lượt đo máy chuẩn gồm 5 lượt xác nhận
  `--enable-impeller` và ít nhất một lượt `--no-enable-impeller`, lệnh đầy đủ
  có driver đã khóa (N1):
  `flutter drive --profile --enable-impeller
  --driver=test_driver/perf_driver.dart
  --target=integration_test/perf_ritual_test.dart` và cùng lệnh với
  `--no-enable-impeller`; đổi tên `timeline_summary.json` sau từng lượt như
  trên. Hồ sơ đo ghi nguyên lệnh đã chạy. Nếu bản Flutter trên máy build đổi cờ,
  ghi lại cơ chế thật đã dùng thay vì bỏ lượt đo.
- Chạy lại **PERF-03** (verdict Q3) từ `perf_test.dart` không sửa. Lệnh chuẩn
  có `--no-dds` như đã chứng minh ở UI-2 trên AVD này.

## §7 — Phạm vi file theo PR + CODEOWNERS + nhánh cổng UI-3 (C13)

- PR contract: `harness/contracts/UI-3.md` (Paul duyệt; lời duyệt xác nhận
  §0.1/§0.2/§0.3/§0.4 theo §0.7).
- PR test: file test mới §4, ba sửa khóa §5.1–§5.3, golden §5.3,
  `integration_test/perf_ritual_test.dart` (C3), `harness/thresholds.yaml`
  (chú thích dòng 25 + điền `reference_device`, C10/§0.5),
  `harness/tests.lock` (Paul duyệt; golden PNG qua tree-sync PC như UI-1/UI-2).
- PR feat: `lib/features/completion/completion_screen.dart` (+ file dấu mộc/
  nghi thức riêng trong cùng thư mục nếu cần tách), `lib/app.dart` chỉ bỏ hai
  dòng `bestSeconds:`, `tool/check_e_step.sh` nhánh UI-3 (định nghĩa dưới) +
  `tool/evaluate.sh` một dòng, `harness/MUSE_STEPS.md`,
  `harness/progress.md`; Paul áp một dòng ci.yml UI-3 qua web UI.
- Không đụng: `content/`, `config/`, DAO, engine, token/theme (trừ khi Opus bắt
  buộc), `.maestro/`, `integration_test/perf_test.dart`, thresholds ngoài hai
  sửa C10 ở PR test.

**Nhánh `check_e_step.sh UI-3`** (C13, cùng khuôn nhánh UI-2; feat cài đúng
định nghĩa này, không tự nới):

- File phải tồn tại: `lib/features/completion/completion_screen.dart`,
  `lib/app.dart`, `test/features/completion/completion_ritual_test.dart`,
  `integration_test/perf_ritual_test.dart`,
  `test/goldens/completion_dark.png`, `test/goldens/completion_light.png`.
- Không test bị skip trong file test mới và `perf_ritual_test.dart`
  (cùng grep `skip:`/`@Skip(`/`markTestSkipped(` như UI-2).
- Mọi ID `UI3-T1-01`..`UI3-T1-12` có mặt trong `completion_ritual_test.dart`;
  `PERF-04` có mặt trong `perf_ritual_test.dart`.
- Cấm `BackdropFilter|ImageFilter|MaskFilter.blur|ShaderMask|FragmentShader`
  trong `lib/features/completion/` (C4); cấm `Color(0x`/`Colors.` trong
  `lib/features/` (cổng UI-1 giữ nguyên).
- `harness/tests.lock` có mục cho file test mới, `perf_ritual_test.dart` và
  `completion_light.png`.
- Không giá cứng trong `lib/` (cổng đứng yên).
- Xanh thì in đúng `check_e_step: OK for UI-3`.

## §8 — Điều kiện xong UI-3

CI 5/5 trên PR feat và trên main sau merge; `check_e_step.sh UI-3` OK;
`verify_tests_lock` OK; **diff `test/` + `tests.lock` giữa nhánh test và nhánh
feat rỗng** (C13, lệ chồng UI-1/UI-2); **golden có sẵn nào ngoài
`completion_dark.png` đổi byte thì DỪNG và báo issue #2** (C13 —
`completion_light.png` là file mới, không thuộc diện này; không tự cập nhật
golden khác cho xanh); Maestro xanh không sửa; PERF-03 chạy lại + PERF-04
indicative trên AVD ghi trong PR; bước 9 trên main PASS. Nghiệm thu máy thật
(rubric §5.3: PERF-04 trên máy chuẩn §0.5 theo luật cổng phương án A ở §6 —
trung vị 5 lượt Impeller bật chặn cổng, lượt tắt chỉ chẩn đoán — TalkBack thủ công,
phòng tối/sáng) là cổng phát hành, không chặn merge. Giao diện UI-3 vào build
kế tiếp cùng UI-1/UI-2 theo quyết định build của Paul/điều phối, không tự
publish.

## §9 — Hồ sơ lý do (5 trường, rubric §5.2(c) — C12)

- **Quyết định:** màn hoàn thành đảo F2 (tranh → tên → truyện → Time), bỏ
  "Best", thêm nghi thức 3 lớp ép phẳng → dấu mộc → lật trang trong trần
  `ritual_max_ms`, dấu mộc v1 vẽ bằng token, PERF-04 ở file riêng.
- **Lý do:** thứ tự S4-05 đặt con số thành tích trên truyện và "Best" hiện bằng
  đúng "Time" ở cả hai call site (verdict cổng điểm (e)) — màn thưởng đang mở
  bằng điểm số thay vì bức tranh và câu chuyện; nghi thức là nhịp 4 còn thiếu
  của vòng cung phiên (rubric §5.2), và verdict cổng `7516341004` Q3 đã chốt
  hình của nó.
- **Nguyên tắc tâm lý theo số:** **P1** (nơi trú ẩn — bỏ "Best", Time xuống
  cuối, không áp lực thành tích), **P4** (truyện đầy đủ là phần thưởng sau hoàn
  thành, nay đứng ngay dưới tên tranh), **P7** (công thái học — chạm để bỏ qua,
  TalkBack/tắt animation hiện ngay trạng thái cuối, nút bấm được từ khung đầu),
  **P6** (dấu mộc folio khớp lời hứa của icon/listing). Không chạm P2/P3/P5.
- **Nhịp phiên:** nhịp 4 — kết phiên trên khoảnh khắc hoàn thành: tranh trọn
  vẹn + truyện + dấu mộc trong trần `ritual_max_ms`, đủ bộ bất biến của rubric.
- **Phương án đã loại:** giữ F2 (Paul đã quyết đảo, §0.1 — thành tích trên
  truyện trái P1/P4); xoá hẳn tham số `bestSeconds` (vỡ biên dịch 5 file test
  đã khóa, §2.1); lật trang perspective/shader/blur (C4 — rủi ro p90 trên máy
  yếu, affine 2D + `RepaintBoundary` đủ); tự đo máy lúc chạy để chọn nấc hạ cấp
  (hành vi không tất định trong test, §2.3); chờ asset cáo giấy thật cho dấu mộc
  (Paul chốt token v1, §0.3 — không chặn chồng vì file nhị phân); đặt PERF-04
  vào `perf_test.dart` (file đã khóa, PERF-02/03 dùng chung
  `reportKey: 'timeline'`, C3); âm thanh/haptic cho nghi thức (không có trong
  verdict cổng — muốn có phải là quyết định riêng); **phương án B cho cổng
  PERF-04 — bắt buộc cả hai chế độ Impeller đạt (đã loại khi Paul quyết
  phương án A, §0.8: lượt tắt trượt ở pha giải màn chơi chứ không phải pha
  nghi thức, và thang §2.3 không cứu được — Opus phân tích ở `7611246740`)**.

## §10 — Chốt của Opus (verdict `7578647264` §9, thay câu hỏi mở của bản trước; mục (iv) theo đề xuất `7611246740`, Paul quyết — §0.8)

1. (i) Sửa WID-CP-03 là hệ quả bắt buộc của việc bỏ "Best"; giữ `bestSeconds`
   không render (§2.1, §5.2).
2. (ii) 600/500/700 ms và cơ chế hằng số được chốt, với điều kiện C4/C6/C7
   (§2.3, §4).
3. (iii) PERF-04 ở file riêng `integration_test/perf_ritual_test.dart`, thuộc
   PR test (§6, §7).
4. (iv) Luật cổng PERF-04 — phương án A (đề xuất Opus `7611246740`; Paul quyết
   — §0.8): cổng tính ở renderer mặc định (Impeller bật), trung vị (tính riêng
   từng chỉ số) của 5 lượt đo xác nhận ≤ 16 ms cho cả build p90 và rasterizer
   p90; lượt Impeller tắt đo/ghi số/phân pha, không chặn cổng (§6, §2.3, §8;
   đồng bộ `harness/thresholds.yaml` và rubric §5.3).

Không còn câu hỏi mở trong contract; điểm cần Paul xác nhận khi duyệt PR #115
là §0.1/§0.2/§0.3/§0.4 (§0.7), khi duyệt PR test là `reference_device`
(§0.5) cùng các sửa khóa §5, và khi duyệt PR luật cổng (PR #120) là phương
án A (§0.8).

## §11 — Ngoài phạm vi

UI-4 (Kệ + Continue) — gồm cả **widget nấc tiến độ "19 of 25" của UI-1 D4**
(token `progressFill`/`progressTrack` đã định nghĩa ở UI-1, số đặt ngoài fill;
UI-3 không dựng widget này, chuyển hẳn sang UI-4), khôi phục ván dở,
Daily/Mystery/v1.1, "Look again", âm thanh/haptic cho nghi thức (chưa có trong
verdict — không tự thêm), đổi nguồn ảnh hoàn thành, sửa nhãn app,
publish/build phát hành, tài khoản/tiền.

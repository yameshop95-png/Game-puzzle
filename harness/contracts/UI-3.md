# Contract UI-3 — Màn hoàn thành: đảo F2, bỏ "Best", nghi thức 3 lớp + PERF-04 (bản gửi Opus soát)

Cơ sở: main `eab1f34` (UI-2 đã merge, bước 9 PASS, CI 5/5, tests.lock 85 mục).
Nguồn chốt:

- **Verdict cổng UI/UX `7516341004`** (Q3 + bộ 5 sửa điểm (e) + thứ tự triển khai):
  UI-3 = "màn hoàn thành: bỏ 'Best', dời 'Time', nghi thức 3 lớp và PERF-04".
  Nghi thức 3 lớp độc lập **ép phẳng → dấu mộc → lật trang**; lật trang hạ cấp
  đầu tiên, biến đổi 2D trên ảnh đã cache, không shader, không blur; thang hạ
  cấp lật trang → cross-fade → chỉ dấu mộc. Bất biến: chạm để bỏ qua;
  `disableAnimations` hoặc TalkBack bật → hiện ngay trạng thái cuối; trần tổng
  ≤ 2.500 ms; node "Completed" và "Play again" có mặt từ khung đầu; Maestro
  persistence xanh không sửa. Đo PERF-04 (profile, Impeller bật và tắt) trên máy
  Paul, p90 ≤ 16 ms; chạy lại PERF-03.
- **Paul duyệt đảo F2 lúc 17:51 AEDT 10/12/2026** (phòng build): thứ tự cuộn
  thành **tranh → tên puzzle → truyện → Time**. Đây là việc Paul cần quyết số 5
  của verdict cổng; thủ tục theo điểm (e): sửa contract, viết lại WID-CP-10(ii),
  cập nhật tests.lock, Paul duyệt code owner.
- `harness/thresholds.yaml`: `ritual_max_ms: 2500`, `perf_04_p90_ms: 16`,
  viewports [320, 390, 834, 1112], text_scale 2.0, touch 56dp.
- `harness/ux_rubric.md` §5, nhịp 4: tranh trọn vẹn + truyện + dấu mộc trong
  trần `ritual_max_ms`, cùng bộ bất biến như verdict Q3.

## §0 — Quyết định của Paul

1. Đảo F2: **có** (17:51 10/12/2026) — Time xuống dưới truyện.
2. Trần nghi thức 2.500 ms: đã OK ở bước 0/UI-2 (thresholds).
3. Dấu mộc v1: **vẽ bằng token** (Paul OK 17:55 10/12/2026) — đĩa giấy + vòng
   màu cáo/monogram, không chờ asset cáo thật và không thêm file nhị phân ở UI-3.
4. Golden màn hoàn thành: **thêm `completion_light.png`** (Paul OK 17:55
   10/12/2026) ngoài việc tạo lại `completion_dark.png`, để khóa cả hai theme.
5. Còn cần Paul khi chồng chạy: duyệt code owner các PR chạm đường dẫn của Paul;
   áp dòng ci.yml UI-3; nghiệm thu máy thật + PERF-04 là **cổng phát hành**,
   không chặn merge (lệ UI-1/UI-2, rubric §5.3).
6. Câu hỏi mở còn lại là câu kỹ thuật cho Opus ở §9 (phạm vi sửa test khóa, số
   ms/cơ chế hạ cấp, chỗ đặt PERF-04).

## §1 — Điều khoản đã khóa bị chạm

| Điều khoản gốc | Thay bằng ở UI-3 | Giữ nguyên |
|---|---|---|
| S4-05 §3.1 (F2): ảnh → tên → Time → Best → truyện | ảnh → tên → truyện → Time; "Best" không còn render | C1 hai nút ghim đáy ngoài vùng cuộn; C2 Semantics ("Completed" một node, truyện container riêng, ảnh `excludeFromSemantics: true`); nguồn ảnh §6 hai call site; hook §4–§5 |
| S1-05 §4 (qua S4-05 §1b): hiện "Best: m:ss" khi có `bestSeconds` | Không render "Best" trong mọi trường hợp | Chữ ký constructor (xem §2.1), `onPlayAgain`, `popUntil(isFirst)`, nhãn `Completed`, thời điểm push sau `markSolved`, `formatClock` |
| UI-1/UI-2 token + bất biến hai theme | Không thêm token màu mới; dấu mộc dùng token có sẵn (`disc`, màu cáo theo lớp của nó, `edge`) | Cấm `Color(0x…)`/`Colors.` trong `lib/features/**`; đổi theme chỉ đổi màu; cây semantics/layout hai theme như nhau |

## §2 — Quyết định thiết kế

### 2.1 `bestSeconds`: giữ tham số, ngừng render (đề xuất của James, cần Opus chốt)

`bestSeconds` hiện bằng đúng "Time" ở cả hai call site (`lib/app.dart:659,754`
— verdict cổng điểm (e) đã ghi). Đề xuất: **giữ tham số trong constructor nhưng
không render**, đánh dấu deprecated trong doc comment; hai call site bỏ dòng
truyền `bestSeconds`. Lý do: nhiều file test đã khóa đang truyền `bestSeconds`
(completion_screen, completion_story, theme_invariance UI2-T2-09,
ui2_dark_goldens UI2-T5-12) — xoá tham số sẽ vỡ biên dịch tất cả và buộc sửa
hàng loạt test khóa ngoài phạm vi verdict cho phép. Xoá hẳn tham số để một bước
dọn dẹp riêng nếu Opus muốn.

Hệ quả phải nói thẳng: **WID-CP-03** (`completion_screen_test.dart:48–51`,
"shows the best time when bestSeconds is given") sẽ đỏ khi bỏ "Best", ngoài
WID-CP-10(ii) mà verdict đã nêu. UI-3 cần Opus + Paul cho phép sửa đúng hai
assert này trong cùng chồng, khóa lại hash (xem §5). WID-CP-04 (null → không có
"Best:") vẫn xanh nguyên.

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

### 2.3 Nghi thức 3 lớp

Một `AnimationController` duy nhất trong `CompletionScreen` (chuyển sang
`StatefulWidget`; chữ ký constructor không đổi), tổng **1.800 ms** (đề xuất của
James trong trần 2.500 ms của thresholds; Opus/Paul có thể chỉnh số, trần là
bất biến):

1. **Ép phẳng (0–600 ms):** tranh "ngồi xuống" trang — scale nhẹ từ 1,04 → 1,0
   kèm bóng/mép giấy (`edge`) ổn định lại; chỉ `Transform` 2D trên ảnh đã cache.
2. **Dấu mộc (600–1.100 ms):** dấu mộc cáo hiện ở góc tranh trên đĩa giấy
   (`disc`), scale 1,25 → 1,0 + opacity 0 → 1 như một lần đóng mộc; sau đó đứng
   yên vĩnh viễn trong trạng thái cuối.
3. **Lật trang (1.100–1.800 ms):** khối truyện lộ ra bằng biến đổi 2D kiểu lật
   trang nhẹ (perspective `Matrix4` giới hạn + opacity), không shader, không
   blur, không đổi layout cuối.

Bất biến (nguyên verdict Q3 + rubric nhịp 4):

- **Chạm để bỏ qua:** chạm bất kỳ đâu trên vùng nội dung trong lúc nghi thức chạy
  → nhảy ngay tới trạng thái cuối (controller về 1,0). Chạm vào hai nút đáy vẫn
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
- **Thang hạ cấp:** lật trang → cross-fade → chỉ dấu mộc. Đề xuất cơ chế: một
  hằng cấu hình nội bộ của màn (mặc định lật trang); nếu PERF-04 trên máy chuẩn
  trượt p90, hạ một nấc bằng đổi hằng + ghi sổ, không cần contract mới. Không tự
  đo máy lúc chạy để chọn nấc trong v1 (tránh hành vi không tất định trong test).

### 2.4 Dấu mộc — v1 vẽ bằng token (Paul đã chốt)

Repo chưa có asset dấu mộc (`assets/` chỉ có fonts + privacy; token `disc` đã
dành sẵn "đĩa giấy sau dấu mộc"). Paul đã OK lúc 17:55 10/12/2026: v1 không thêm
file nhị phân, dấu mộc vẽ bằng widget/`CustomPaint` từ token (đĩa `disc`, vòng
màu cáo, chữ/monogram ngắn) để chồng UI-3 không phụ thuộc tree-sync asset; hình
cáo giấy thật (từ icon chính thức) là nâng cấp sau nếu Paul muốn. Opus soát hình
cụ thể trong contract/PR test vì golden sẽ ghim nó.

## §3 — Analytics, điều hướng, dữ liệu

Không đổi: `markSolved` trước khi push, `pushReplacement`, sự kiện analytics ở
hai call site và ở `onPlayAgain` (S4-01 SA-AN-5), DAO/DB (không migration —
`bestSeconds` chưa từng là số đọc từ DB), RevenueCat, nội dung/manifest.
Nghi thức không phát sự kiện analytics mới.

## §4 — Test mới (viết trước, ID tiền tố UI3-)

File mới `test/features/completion/completion_ritual_test.dart` (và golden ở §5):

- UI3-T1-01: thứ tự dọc mới — tranh trên tên, tên trên truyện, truyện trên
  `Time`; không có `Best:` dù truyền `bestSeconds`.
- UI3-T1-02: thiếu truyện / thiếu ảnh / thiếu cả hai → bố cục §2.2, không lỗi.
- UI3-T1-03: khung đầu đã có đúng một node `Completed`, `Play again` bấm được,
  truyện có trong cây (trước khi nghi thức xong).
- UI3-T1-04: chạm vùng nội dung giữa nghi thức → trạng thái cuối ngay (dấu mộc
  ở vị trí/opacity cuối, truyện hiện trọn).
- UI3-T1-05: `disableAnimations: true` → trạng thái cuối ở khung đầu.
- UI3-T1-06: `accessibleNavigation: true` (TalkBack) → như trên.
- UI3-T1-07: tổng thời lượng controller ≤ `ritual_max_ms` đọc từ thresholds
  (ghim trần, không ghim số 1.800 nếu Opus chỉnh); sau khi xong không còn frame
  nào được hẹn (`pumpAndSettle` kết thúc).
- UI3-T1-08: truyện dài nhất thật (landmarks_1_24, 667 ký tự) ở 320×568dp chữ
  200% → không overflow, cuộn tới được `Time` ở cuối, hai nút vẫn bấm được.
- UI3-T1-09: 390 / 834 / 1112dp trạng thái cuối không overflow (viewports của
  cổng; nói rõ width nào render trong test, máy thật là cổng phát hành).
- UI3-T1-10: dấu mộc không tạo node semantics; cây semantics Sáng = Tối ở trạng
  thái cuối (bổ trợ UI2-T2-09, không thay nó).

Đỏ kỳ vọng trên nhánh test: file mới đỏ vì hành vi chưa có (thứ tự/Best/nghi
thức); thân PR test ghi rõ danh sách đỏ và bằng chứng phần khóa còn lại xanh,
theo lệ S4-05 §7.

## §5 — Test đã khóa, golden, tests.lock (sửa có kiểm soát, cần Opus + Paul duyệt)

Đúng các mục sau, không hơn:

1. `completion_story_test.dart` **WID-CP-10(ii)** viết lại theo thứ tự mới
   (verdict cổng điểm (e) đã cho phép đích danh); (i) và (iii) giữ nguyên ý,
   chỉ chỉnh nếu chúng tham chiếu "Best".
2. `completion_screen_test.dart` **WID-CP-03**: đổi thành "không hiện Best dù
   có `bestSeconds`" (verdict chưa nêu đích danh — xin Opus xác nhận ở §9).
3. Golden `test/goldens/completion_dark.png` (UI2-T5-12) tạo lại ở trạng thái
   cuối (mất "Best", Time xuống dưới, có dấu mộc), và thêm
   `completion_light.png` vì hiện chưa có golden Sáng cho màn này — Paul đã duyệt
   thêm 1 golden Sáng lúc 17:55 10/12/2026. Golden chụp ở trạng thái cuối tất định
   (`disableAnimations` hoặc pump tới cuối), không chụp giữa nghi thức.
4. `harness/tests.lock`: cập nhật hash hai file test sửa + golden đổi/thêm +
   file test mới; không xoá mục nào khác.

Mọi test khóa khác xanh không sửa một byte — đặc biệt UI2-T2-09 (bất biến hai
theme; builder truyền `bestSeconds: 125` vẫn biên dịch nhờ §2.1), UI1-OVF-03,
text_scale, completion_flow, word_completion_flow, analytics_flow, nav_guard.
Nếu animation làm một test khóa nào không settle được, đó là lỗi của feat, không
phải lý do sửa test.

## §6 — Maestro và PERF

- `.maestro/persistence_restart.yaml` xanh **không sửa một byte** (assert
  `Completed` + `Play again` — cả hai có từ khung đầu theo §2.3); chạy trên AVD
  api30 từ nhánh feat như lệ.
- **PERF-04 mới** trong `integration_test/perf_test.dart` hoặc file riêng (Opus
  chốt chỗ đặt): trace nghi thức hoàn thành trọn vẹn (giải 3×3 → màn hoàn thành
  → trạng thái cuối), profile mode; cổng thật là máy chuẩn của Paul (Galaxy A23
  SM-A235F/DS, Android 14, RAM 4 GB), Impeller bật và tắt, p90 ≤
  `perf_04_p90_ms` (16 ms). Số AVD chỉ indicative (SA-S6-1), ghi trong PR feat.
- Chạy lại **PERF-03** (verdict Q3). Lệnh chuẩn có `--no-dds` như đã chứng minh
  ở UI-2 trên AVD này.

## §7 — Phạm vi file theo PR + CODEOWNERS

- PR contract: `harness/contracts/UI-3.md` (Paul duyệt).
- PR test: file test mới §4, hai sửa khóa §5.1–5.2, golden §5.3,
  `harness/tests.lock` (Paul duyệt; golden PNG qua tree-sync PC như UI-1/UI-2).
- PR feat: `lib/features/completion/completion_screen.dart` (+ file dấu mộc/
  nghi thức riêng trong cùng thư mục nếu cần tách), `lib/app.dart` chỉ bỏ hai
  dòng `bestSeconds:`, `integration_test/` PERF-04, `tool/check_e_step.sh` block
  UI-3 + `tool/evaluate.sh` một dòng, `harness/MUSE_STEPS.md`,
  `harness/progress.md`; Paul áp một dòng ci.yml UI-3 qua web UI.
- Không đụng: `content/`, `config/`, DAO, engine, token/theme (trừ khi Opus bắt
  buộc), `.maestro/`, thresholds (số đã có sẵn).

## §8 — Điều kiện xong UI-3

CI 5/5 trên PR feat và trên main sau merge; `check_e_step.sh UI-3` OK;
`verify_tests_lock` OK; Maestro xanh không sửa; PERF-03 chạy lại + PERF-04
indicative trên AVD ghi trong PR; bước 9 trên main PASS. Nghiệm thu máy thật
(rubric §5.3: PERF-04 Impeller bật/tắt, TalkBack thủ công, phòng tối/sáng) là
cổng phát hành, không chặn merge. Giao diện UI-3 vào build kế tiếp cùng UI-1/UI-2
theo quyết định build của Paul/điều phối, không tự publish.

## §9 — Câu hỏi mở

1. (Opus) Xác nhận sửa WID-CP-03 ngoài WID-CP-10(ii), và giữ tham số
   `bestSeconds` không render (§2.1) thay vì xoá hẳn?
2. (Opus) Thời lượng 600/500/700 ms và cơ chế thang hạ cấp bằng hằng (§2.3) có
   đạt, hay chốt số/cơ chế khác trong trần 2.500 ms?
3. (Opus) PERF-04 đặt trong `perf_test.dart` hiện có hay file integration riêng?

Hai điểm của Paul đã chốt ở §0.3–§0.4: dấu mộc v1 vẽ bằng token; thêm golden
`completion_light.png`.

## §10 — Ngoài phạm vi

UI-4 (Kệ + Continue), khôi phục ván dở, Daily/Mystery/v1.1, "Look again", âm
thanh/haptic cho nghi thức (chưa có trong verdict — không tự thêm), đổi nguồn
ảnh hoàn thành, sửa nhãn app, publish/build phát hành, tài khoản/tiền.

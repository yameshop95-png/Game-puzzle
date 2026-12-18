# Contract MENU-TITLE-1 — Chỉ tiêu đề "Menu" to và đậm hơn, trước production

**Trạng thái: CHỜ OPUS SOÁT.** Chưa Opus OK thì không viết PR test; chưa sửa code/test đã khoá.

Nguồn: Paul nghiệm thu MENU-1 trên A23 17/12/2026. 21:24 AEDT: "Chữ Menu anh muốn to hơn nữa, cữ nhỏ quá, để chữ đậm và to hơn". Sau khi xem mock rộng, 21:28 AEDT Paul chốt lại nguyên văn: **"Chỉ sửa mỗi chữ menu thôi còn các mục khác để như cũ ok rồi"**. Comment đề xuất rộng `7802889807` trên issue #2 vì vậy bị rút lại ở mọi phần ngoài tiêu đề. Main nền: `54f90df4d5388ac6abd44418423b03dbc879317d`. SNAP-1 và nút back Settings disc là việc riêng, KHÔNG gộp vào bước này nếu chưa có chốt mới.

## §0 — Phạm vi Paul đã chốt

1. Chỉ đổi chữ tiêu đề **"Menu"** trên `MenuScreen`: **Fraunces 22sp / w400 → 30sp / w600**.
2. Giữ nguyên tuyệt đối nhãn Store/Sound/Setting/Privacy, mọi dòng tóm tắt, dòng set-and-forget, footer, icon, chiều cao hàng 76dp, thẻ, padding, cột nội dung và mọi mục khác.
3. Không đổi `TextTheme` hay `AppBarTheme` toàn app; các màn khác không đổi pixel vì bước này.
4. Ngoại lệ cơ học duy nhất được phép trình Opus: AppBar của riêng `MenuScreen` được cao lên khi text scale lớn làm dòng tiêu đề vượt 56dp, để chữ không bị cắt. Ở scale thường không đổi chiều cao trang.

## §1 — Hiện trạng kiểm từ code main 54f90df4

- `lib/features/menu/menu_screen.dart`: AppBar có `title: const Text('Menu')`, không style cục bộ.
- `lib/theme/paper_fox_theme.dart`: `AppBarTheme.titleTextStyle = textTheme.titleLarge` màu `tokens.ink`; `titleLarge` chỉ đổi family sang Fraunces. Material 3 nền của Flutter: 22sp, w400, letterSpacing 0, height 1.27.
- Fraunces w600 là asset thật đã đóng gói (`assets/fonts/Fraunces-600.ttf`), không phải bold giả.
- `DiscAppBar` giữ `appBar.preferredSize`; AppBar mặc định cao 56dp. Tiêu đề mới cao dòng 30 × 1.27 = 38,1dp ở scale 1,0 và khoảng 49,5dp ở scale tuyến tính 1,3 — vẫn trong 56dp. Ở scale 2,0 dòng khoảng 76,2dp nên AppBar cố định 56dp có thể cắt chữ; đó là lý do duy nhất của §2.2.
- Contract MENU-1 §2.3.1 khoá header gồm back disc + tiêu đề "Menu" và hàng 76dp, nhưng không ghim cỡ/weight tiêu đề. Bước này không sửa chữ contract MENU-1; nó là contract erratum/UI nhỏ riêng.

## §2 — Hành vi sau bước

### 2.1 Tiêu đề

- Chỉ `Text('Menu')` trong AppBar của `MenuScreen` nhận style cục bộ suy ra từ `titleLarge` hiện tại, đổi đúng hai thuộc tính: `fontSize: 30`, `fontWeight: FontWeight.w600`.
- Giữ Fraunces, màu `ink` theo mode, letterSpacing 0, height 1.27 và baseline/leading của `titleLarge`. Không ghi cứng màu, không thêm token/font/asset.
- Một dòng, không ellipsis. Ở A23 384dp, chữ "Menu" kể cả text scale 2,0 vẫn hẹp hơn nhiều so với vùng title còn lại sau back disc; không cần đổi leading/actions.

### 2.2 Giãn AppBar cơ học ở text scale lớn

- Chỉ AppBar của `MenuScreen`: `toolbarHeight` là giá trị lớn hơn giữa 56dp và chiều cao dòng tiêu đề đã qua `MediaQuery.textScaler` (công thức chính xác/làm tròn ghim ở PR test sau khi Opus soát; đề xuất `max(56, ceil(textScaler.scale(30) * 1.27))`).
- Hệ quả dự kiến: scale 1,0 và 1,3 vẫn 56dp; scale 2,0 AppBar khoảng 77dp. Thân trang đã là `SingleChildScrollView`, nên dọc/ngang chỉ cuộn thêm, không nén hàng hay cắt nội dung.
- Back disc vẫn 40dp trong vùng chạm 48×48, căn giữa AppBar; gesture insets của `DiscAppBar` giữ nguyên.

### 2.3 Không đổi

Mọi style/kích thước khác trong `MenuScreen`, toàn bộ `TextTheme`/`AppBarTheme`, Sound/Store/Settings/Privacy, home hamburger, semantics/chuỗi, điều hướng, lưu trữ và hành vi. Không sửa TalkBack summary hay Settings back disc trong bước này.

## §3 — Ngoài phạm vi

Typography nhãn/tóm tắt/footer; chiều cao hàng; SNAP-1 (Haptic/Chime); mục 7 Support; Settings disc; TalkBack summary; đổi font/token; iOS.

## §4 — Test viết trước và blast radius thật

Test mới đề xuất ở file riêng (vd `test/features/menu/menu_title_test.dart`) để không sửa code test MENU-1 đã khoá:

1. **MENU-TITLE-T1-01:** tiêu đề "Menu" là Fraunces 30sp/w600 ở light và dark; đồng thời assert mẫu nhãn hàng, tóm tắt và footer vẫn giữ style/cỡ cũ, hàng vẫn 76dp — bắt rò phạm vi sang mục khác.
2. **MENU-TITLE-T1-02:** không exception/cắt tiêu đề ở 384×856, 856×384, 834×1112 và 1280×800; text scale 1,0/1,3/2,0. Rect tiêu đề nằm trong AppBar, back disc ≥48×48; scale 1,0/1,3 AppBar vẫn 56dp, scale 2,0 chỉ AppBar Menu giãn theo công thức đã ghim.
3. **MENU-TITLE-T1-03:** đo pixel render thật: tương phản chữ "Menu" so với nền ≥4.5:1 ở cả light và dark (luật đo kết quả nhìn thấy, không assert token thay pixel).

Chạm thật:

- Golden `test/goldens/menu.png` và `test/goldens/menu_dark.png` chắc chắn đổi vì tiêu đề trong khung; sinh lại có kiểm soát và khoá lại đúng hai dòng `tests.lock` tương ứng, cộng dòng test mới.
- Code của `menu_screen_test.dart` không cần sửa: MENU-T1-07 (hàng 76dp), T1-11 (cột), T1-48 (back disc/breakpoint), T1-51 (tóm tắt scale 1,3) và hai ca MENU-GLD phải chạy lại; chỉ ảnh golden đổi. Nếu thực tế một ca cũ đỏ ngoài dự kiến này, dừng xin Opus phân xử, không tự sửa-khoá.
- Sound/Store/Settings/home golden không được đổi; diff golden ngoài hai file Menu là lỗi phạm vi.

## §5 — Nghiệm thu

- Giả lập/render: phone dọc/ngang, tablet, desktop theo §4; light và dark; nói rõ bề mặt nào render thật, bề mặt nào audit.
- A23 thật: Menu dọc và ngang, light/dark, scale thường; tiêu đề to/đậm rõ, các mục khác nhìn như cũ, back disc chạm được, trang cuộn được ở ngang. Mắt Paul là phán cuối.
- Dữ liệu/tiến độ A23 giữ nguyên nếu sideload.

## §6 — Phạm vi file và cổng

Dự kiến: `lib/features/menu/menu_screen.dart` (chỉ title + toolbarHeight cơ học), test mới, hai golden Menu, `harness/tests.lock`, `harness/progress.md`. Opus soát quyết có cần nhánh `check_e_step.sh` MENU-TITLE-1 + dòng ci.yml riêng cho bước rất nhỏ này hay cổng hiện có + test/golden là đủ; phòng không tự thêm dòng CI khi chưa được phán.

## §7 — Điều kiện merge

Lệ chung: contract Opus OK; test viết trước/khoá hash + Opus OK; feat suite xanh, diff test/lock chỉ phần kê khai, CI 5/5, Opus OK + duyệt code-owner đủ 3 khoá → Claude merge. Xong bước: Step 9 + nghiệm thu A23, mắt Paul chấp nhận tiêu đề.

## Erratum 18/12/2026 (§4.4) — nguồn của `s` trong công thức chiều cao

Paul chọn hướng (a) (issue #2 comment `7826938715`): mở PR erratum nhỏ cho contract này trước khi soát tiếp PR test #167. Erratum này không cần §0 mới, vì không đổi quyết định của Paul.

- Công thức Opus ghim ở comment `7819412670` giữ nguyên: `toolbarHeight = max(kToolbarHeight, (MediaQuery.textScalerOf(context).scale(s.fontSize!) * s.height!).ceilToDouble())`.
- Chỉ sửa nguồn của `s`. Verdict đó lấy `s` từ `AppBarTheme.titleTextStyle` cộng `fontSize: 30`, `fontWeight: FontWeight.w600`; nhưng style đã lưu đó chỉ có Fraunces và màu ink, không có fontSize/weight/height (Opus xác nhận ở comment `7825003886`), nên `s.height!` sẽ ném lỗi — và đó cũng là lý do tiêu đề hôm nay hiệu dụng 14sp mặc định. Nay ghim lại: `s = Theme.of(context).textTheme.titleLarge!.copyWith(fontSize: 30, fontWeight: FontWeight.w600)`, chính là style tiêu đề cuối cùng của §2.1; cỡ chữ và height trong công thức lấy từ chính `s`.
- `titleLarge` đã resolve là Fraunces 22/w400/height 1,27, đúng như §1 ghi. Hệ quả: scale 1,0 và 1,3 AppBar vẫn 56dp; scale 2,0 AppBar cao **77dp** — 77dp là đúng, không phải 78dp (78dp là hệ quả của height 1,3 ghi sai trong hồ sơ PR test, đã được Opus đính chính).
- Không đổi §0 (30sp, w600, chỉ chữ "Menu"), không đổi công thức `max(kToolbarHeight, …)`, không đổi phạm vi hay bất kỳ mục nào khác của contract này.

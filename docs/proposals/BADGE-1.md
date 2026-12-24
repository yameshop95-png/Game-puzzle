# BADGE-1 (bản nháp) — Huy hiệu đồng đếm mảnh giữa Hint và Look

**Trạng thái: ĐỀ XUẤT, CHƯA PHẢI CONTRACT.** James chọn 21/12/2026 cách 1 cho ô tiến độ giữa hai nút Hint và Look của thiết kế D ("Chọn cách 1"), rồi xin xem hiệu ứng khi đạt 100% ("Em làm hiệu ứng khi đạt 100% ở icon giữa a xem"). Đây là bản nháp để cầm máy xem trước. Muốn đưa vào game thật vẫn đi đúng lệ của repo: contract → Opus soát → Paul duyệt §0 → PR test khóa → PR feat. Bản nháp này **không sửa** màn chơi thật, test, `tests.lock`, contract, `config/` hay `ci.yml`.

Lưu ý: main hiện chưa có hàng nút Hint / vòng % / Look; vòng "17%" chỉ có trong ảnh thiết kế D. PLAY-1 §2.12 mới ghim hàng điều khiển 48dp (Hint/Preview/Sound), chưa có ô tiến độ. Vì vậy huy hiệu được làm thành widget độc lập + phòng thử, chưa gắn vào màn chơi.

## 1. Có gì trong nhánh

| File | Vai trò |
|---|---|
| `lib/features/progress_badge/progress_badge.dart` | Widget `ProgressBadge(placed, total)` và painter. Cung đồng chạy theo số mảnh, hiệu ứng hoàn thành, nhãn đọc màn hình. Thời gian gom ở `ProgressBadgeTimings`, các pha hiệu ứng tính thuần ở `BadgeFinalePhase.at(f)` (test sau này đọc được không cần ticker). |
| `lib/features/progress_badge/badge_lab_screen.dart` | Phòng thử: hàng nút kiểu D (Hint · 3, huy hiệu, Look) sáng và tối cạnh nhau; chọn 9/16/36 mảnh; nút − / + mảnh, **Play finish** (xem lại hiệu ứng 100%), Reset. Hai nút Hint/Look ở đây chỉ là hình vẽ để nhìn cả hàng. |
| `lib/main_badge_lab.dart` | Điểm vào chỉ chạy bản debug (release ném lỗi ngay, như `main_feel_lab.dart`). Không đụng DB, tiến độ, cài đặt hay âm thanh. |
| `docs/proposals/BADGE-1/` | Ảnh tĩnh và GIF xem trước (vẽ lại bằng script Python theo đúng số của painter, không phải chụp từ máy). |

## 2. Thử trên máy

```
flutter run -t lib/main_badge_lab.dart
```

Bấm **+ piece** vài lần xem cung chạy, **Play finish** xem hiệu ứng 100%. Bật "Remove animations" trong trợ năng Android: cung nhảy thẳng tới số mới, hiệu ứng 100% hiện ngay trạng thái cuối.

## 3. Huy hiệu — từng lựa chọn và lý do

| Lựa chọn | Giá trị | Lý do |
|---|---|---|
| Đường kính = chiều cao nút | 48 dp | Vòng cũ to hơn hai nút nên hàng lệch. Bằng nhau thì hàng thẳng, và 48dp là hàng điều khiển PLAY-1 §2.12. |
| Nền và viền giống nút | viền 1,5 dp; sáng: `onSurfaceVariant` / nền `surface`; tối: `slotBorder` / nền `tray` | Huy hiệu đọc như cùng một bộ với hai nút. Màu lấy từ token gần nhất với viền nút trong ảnh D (luật UI-1 §2 D2 cấm màu cứng trong `lib/features/`); khi hàng nút thật vào code thì truyền đúng màu/độ dày viền của nút qua `rimColor`/`fillColor`/`rimWidth`. |
| Chữ "6/36" Fraunces đậm 600 + "pieces" nghiêng nhỏ, **bỏ %** | 30% / 17% đường kính | Khay bên dưới đã có "30 left" và thanh tiến độ; đếm mảnh dễ hơn đọc phần trăm. Fraunces là font có chân đã đóng gói (UI-1), hợp tranh thế kỷ 19. |
| Cung đồng mảnh trên vạch mờ, bắt đầu 12 giờ, chạy theo chiều kim đồng hồ | cung 2,5 dp, vạch 1 dp (viền 22%), cách viền 4,5 dp | Như kim đồng hồ quả quýt. Mảnh và nhạt hơn vòng cũ nên không giống app tập thể dục. Màu là `masterpieceGold` sẵn có (A97A0F sáng / E3B341 tối), nổi trên cả hai nền. |
| Cung chạy tới số mới khi đặt mảnh | 320 ms, ease-out cubic | Chuyển động gắn với hành động của người chơi, đủ ngắn để không chờ, đủ dài để mắt thấy cung lớn thêm. |
| Chữ cỡ cố định, co lại nếu không vừa | FittedBox trong 70% đường kính | Huy hiệu là hình học cố định; ở text scale 2,0 chữ co lại trong vòng thay vì tràn ra. Nhãn đọc màn hình đầy đủ: "6 of 36 pieces placed" / "Puzzle complete, 36 of 36 pieces". |

## 4. Hiệu ứng khi đạt 100% — từng lựa chọn và lý do

Tổng 1,8 giây, chạy **một lần**, rồi đứng yên. Không pháo giấy, không nhấp nháy. Hiệu ứng không làm chậm màn hoàn thành (xem §5 mục 1).

| Pha | Thời điểm | Lý do |
|---|---|---|
| Cung khép kín, số đổi thành 36/36 | 0–0,32 s | Giống mọi lần đặt mảnh, chỉ là lần cuối: người chơi thấy vòng tròn trọn. Đầu cung đổi sang mép phẳng khi đầy để vòng liền, không có nốt tròn ở 12 giờ. |
| Một vệt sáng chạy **một vòng** quanh viền, theo chiều kim đồng hồ từ 12 giờ | 0,29–1,12 s, vệt dài 16% vòng, mờ vào và mờ ra | Như ánh đèn lướt qua viền đồng. Đi theo vòng tròn nên mắt không phải nhảy chỗ. Chỉ một vòng nên đọc là "xong", không thành đèn chớp. |
| Huy hiệu "thở" một nhịp | 0,29–0,9 s, lên tối đa ×1,06 rồi về | Đủ thấy có sự kiện, nhỏ hơn cú nảy của FEEL-1 nên không lố. |
| Quầng vàng mềm sau huy hiệu, lên một lần rồi tắt | lên tới 0,72 s, tắt hẳn ở 1,53 s, độ đậm tối đa 38% | Ấm, không chói. Một lần lên một lần xuống, xa dưới ngưỡng 3 lần/giây của WCAG 2.3.1 về nhấp nháy. |
| Chữ "pieces" mờ đi, hai cành **nguyệt quế** đồng hiện ra dưới số | 0,81–1,44 s | Nguyệt quế là dấu hoàn thành quen của thế kỷ 19 (huy chương, nhãn sách), không cần đọc chữ. Ở lại sau khi xong để nếu người chơi nhìn lại vẫn thấy ván đã trọn. |
| Không tiếng, không rung riêng | — | SOUND-1 đã có tiếng hoàn thành; thêm nữa thành hai tiếng chồng nhau. |
| "Remove animations" bật | hiện ngay trạng thái cuối | WCAG 2.3.3, cùng cách FEEL-1 làm. |
| Gỡ một mảnh ra sau khi xong | huy hiệu về trạng thái thường | Không giữ nguyệt quế khi tranh không còn trọn. |

## 5. Điểm cần Paul / James phán nếu đi tiếp

1. **Đã có lựa chọn của James (21/12/2026): "Hiện ngay"** — màn hoàn thành hiện ngay khi đặt mảnh cuối, không chờ hiệu ứng. Huy hiệu không giữ, không trì hoãn gì: hiệu ứng chỉ là trang trí, chạy được bao nhiêu thì chạy, bị màn hoàn thành che thì thôi. Paul vẫn có thể phán khác ở contract.
2. Màu và độ dày viền cuối cùng của hàng nút D (huy hiệu sẽ theo đúng nút).
3. Vệt sáng ở nền sáng cố ý nhẹ; muốn rõ hơn thì tăng độ sáng vệt (hiện pha 55% tông sáng nhất của theme vào màu đồng).
4. Hàng nút D dùng chữ "Look", contract hiện hành gọi là "Preview".

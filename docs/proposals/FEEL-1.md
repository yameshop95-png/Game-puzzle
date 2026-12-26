# FEEL-1 (bản nháp) — Cảm giác nhặt, kéo, đặt mảnh êm như Puffies

**Trạng thái: ĐỀ XUẤT, CHƯA PHẢI CONTRACT.** James yêu cầu 21/12/2026: "lên bản draft code cho game play paperfox đi, làm mượt mà như puffies". Đây là bản nháp để cầm máy cảm nhận trước. Muốn đưa vào game thật vẫn đi đúng lệ của repo: contract FEEL-1 → Opus soát → Paul duyệt §0 → PR test khóa → PR feat. Bản nháp này **không sửa** màn chơi thật, test, `tests.lock`, contract, `config/` hay `ci.yml`.

## 1. Có gì trong nhánh

| File | Vai trò |
|---|---|
| `lib/features/piece_feel/piece_feel.dart` | Lớp chuyển động thuần: nâng mảnh, trượt hút vào ô, nảy nhẹ khi chạm, trượt về khi không đặt được. Không biết gì về bàn, khay, ảnh hay engine — chỉ nhận "chuyện gì vừa xảy ra" và trả về "mảnh đang ở đâu, to bao nhiêu, bóng cao bao nhiêu". |
| `lib/features/piece_feel/feel_lab_screen.dart` | Phòng thử 3×3 dùng tranh thật `a1p1`, engine thật (`Board`, `PlacePiece`, `UnplacePiece`, `TrayOrder`) và phản hồi thật (`playPlace` → Chime hoặc rung 60 ms). Có nút **Smooth / Current** để so ngay với hành vi hiện tại. |
| `lib/main_feel_lab.dart` | Điểm vào chỉ chạy bản debug (bản release ném lỗi ngay, như `main_fake_store.dart`). Không đụng DB, tiến độ hay cài đặt; nhạc tắt. |

## 2. Thử trên máy

```
flutter run -t lib/main_feel_lab.dart
```

Chạm một mảnh ở khay (phòng thử không có khay cuộn nên nhặt ngay, không cần nhấn giữ), kéo lên bàn, thả. Bấm **Current** để so với cảm giác hiện tại, **Smooth** để quay lại bản mới. Chime / Haptic / Off đổi kiểu phản hồi khi đặt đúng. Nút ↻ chia lại ván.

Điều cần để ý khi thử (ghi lại để chốt số):
1. Lúc nhặt: mảnh có "nổi lên" trên ngón tay mượt không, hay vẫn thấy giật?
2. Lúc thả đúng: đoạn trượt vào ô có nhanh quá / chậm quá không? Cú nảy nhẹ có thấy được mà không lố không?
3. Tiếng ting / rung có trùng đúng lúc mảnh chạm ô không?
4. Lúc thả sai chỗ: mảnh trượt về khay có dễ theo mắt không, có cảm giác bị "phạt" không?
5. Bật "Remove animations" trong cài đặt trợ năng Android: mọi chuyển động phải tắt, rung/tiếng vẫn còn.

## 3. Từng lựa chọn và lý do

Nguồn chính: bài phỏng vấn Apple Developer về Puffies ("Lykke Studios: In pursuit of puffy perfection", https://developer.apple.com/news/?id=5t9gew40), hướng dẫn chuyển động Material (https://m1.material.io/motion/duration-easing.html), WCAG 2.3.3 Animation from Interactions (https://w3.org/WAI/WCAG21/Understanding/animation-from-interactions). Học ý tưởng, không chép code hay tài nguyên nào của Puffies.

| Lựa chọn | Giá trị | Lý do |
|---|---|---|
| Vị trí mảnh khi kéo bám ngón **1:1, không làm mượt** | — | Thao tác trực tiếp phải chính xác; làm trễ vị trí cho "mượt" sẽ thành trơn trượt, khó nhắm. Chỉ phần nâng, trượt và nảy là có hoạt ảnh. |
| Nâng mảnh lên trên ngón | 48 dp | Số L48 Paul chọn trong probe A23 (PLAY-1, 19/12/2026). Puffies có tùy chọn lệch ngón tay để ngón không che sticker và giúp người vận động khó khăn. Khi ghép vào PLAY-1 thì dùng lift động của PLAY-1 thay hằng này. |
| Mảnh **nổi lên dần** thay vì nhảy lên | 120 ms, ease-out | Hiện tại mảnh dịch ngay ra chỗ mới khi nhặt. Cho mảnh đi từ chỗ nó nằm tới trên ngón trong ~1/8 giây: đủ ngắn để thấy tức thì, đủ dài để mắt thấy nó di chuyển chứ không biến mất rồi hiện lại. Material: vật đi quãng ngắn dùng thời lượng ngắn. |
| Mảnh to lên chút khi cầm, bóng cao lên | ×1,06; bóng 1 → 8 | Tín hiệu "đã nhấc khỏi bàn" quen thuộc của vật thật. Thấp hơn nhiều so với trần 1,5× ô bàn của PLAY-1. |
| Thả đúng: **trượt hút vào ô** | 160–260 ms theo quãng đường, ease-out cubic | Puffies: mảnh đủ gần sẽ "gently click into place when released". Material: vật đi vào và dừng dùng đường giảm tốc; chuyển cảnh trên điện thoại ~225–300 ms, quá 400 ms bắt đầu thấy chậm. Thời lượng tăng theo quãng để cú hút ngắn vẫn ngắn. |
| **Tiếng/rung phát lúc mảnh chạm ô**, không phải lúc nhấc ngón | — | Để mắt, tai và tay cùng nhận một khoảnh khắc "đã vào chỗ" (Puffies gọi là cú "blop"). Đây là điểm **khác** luật hiện hành (SOUND-1/SNAP-1 phát tại điểm phân giải, tức lúc thả) — cần Paul phán. Với "Remove animations" thì hai thời điểm trùng nhau. |
| Nảy nhẹ khi chạm | co còn 97% rồi về 100%, 180 ms, không rung lắc | Một cú nhấn mềm, không bật nảy kiểu trò chơi trẻ em — hợp người chơi 35+ chơi để thư giãn. |
| Thả sai chỗ: **trượt về chỗ cũ** | 200–340 ms, ease-in-out | Puffies chọn cho sticker "zip back" về chỗ nó đến sau 3 tháng thử. Ở đây chậm hơn "zip" một chút để mắt theo kịp mảnh về đâu — giữ bản đồ trí nhớ của khay (cùng tinh thần "khay cố định" Paul chốt 18/12). Không rung, không tiếng báo lỗi: không có trạng thái thua. |
| Đổi chỗ (swap): mảnh bị đẩy ra **cũng trượt** | như trên | Không mảnh nào được "nhảy" — mắt luôn thấy mảnh đi đâu. Mảnh bị đẩy về đúng nhà thì cũng có tiếng/rung, tổng cộng vẫn **một** lần mỗi lần thả (luật SOUND-1). |
| Viền ô đích khi đang kéo | viền màu `primary` | Thấy trước mảnh sẽ vào ô nào (cùng ý "sáng ô đích" của PLAY-1). |
| Tôn trọng "Remove animations" | tắt mọi chuyển động | WCAG 2.3.3: chuyển động do tương tác gây ra phải tắt được; người nhạy tiền đình có thể chóng mặt. Phản hồi rung/tiếng giữ nguyên. |
| Không đồng hồ, không màn thua | — | Puffies: "Timers and 'game over' screens aren't a thing". PaperFox đã như vậy; bản nháp không thêm gì làm áp lực. |

## 4. Ghép vào màn chơi thật sau này (khi có contract)

Lớp chuyển động chỉ cần 4 móc, đặt được vào màn chơi hiện tại hoặc bản PLAY-1:
- Lúc bắt đầu kéo (`_beginDrag`): `pickUp(...)` với tâm và cỡ mảnh đang nằm.
- Lúc ngón di chuyển (`_onPointerMove`): `moveFinger(...)`.
- Lúc thả (`_onPointerEnd`): sau khi engine phân giải như cũ, `release(to: ..., correct: result.isCorrect, onLanded: ...)`; mảnh bị swap đẩy ra dùng `send(...)`.
- Painter: mảnh nào `isMoving` thì không vẽ ở chỗ nghỉ mà vẽ theo `lookOf(id)`; mảnh đang cầm vẽ theo `heldLook(cell)`.

Engine (`Board`, `PlacePiece`) không đổi: bàn vẫn đổi đúng lúc thả, chuyển động chỉ là phần nhìn. Lưu ván, semantics và chạm-chọn–chạm-đặt không bị ảnh hưởng. Điểm cần contract quyết: thời điểm phát `playPlace` (lúc thả hay lúc chạm), có cho chạm mảnh đang trượt không (bản nháp: có, nhặt từ chỗ nó đang ở), và các số ở §3.

## 5. Chưa làm trong bản nháp

- Không có test trong `test/` (theo lệ, test viết ở PR test sau khi contract được duyệt). Đã chạy thử tạm ngoài repo: thời lượng, nâng/trượt/chạm/nảy, chế độ tắt chuyển động, và phòng thử đặt đúng một mảnh từ khay chỉ kêu một lần sau khi chạm.
- Mảnh vuông, không có tai (lớp chuyển động không phụ thuộc hình mảnh).
- Không có khay cuộn, không có nhấn giữ khay, không có lift động gần mép dưới (PLAY-1 lo phần này).
- Chưa đo khung hình trên A23.

# VINTAGE-PLAY — màn chơi vintage "Bản chốt · v 22/12 e" (bản nháp, chưa phải contract)

**Trạng thái:** bản nháp để Paul soát. James đã duyệt bản vẽ chốt ngày 22/12/2026 và yêu cầu dựng
đúng bản vẽ đó bằng Flutter cho Android, kể cả ở những chỗ bản vẽ lệch contract PLAY-1, rồi kê mọi
chỗ lệch để Paul quyết. File này là danh sách đó. Không contract nào bị sửa.

Code nằm sau một công tắc, **mặc định tắt**. Không bật thì app, các test đã khoá và bản build CI
chạy y như trước.

## 1. Thử

```
flutter run --dart-define=PAPERFOX_VINTAGE_PLAY=true
flutter build apk --debug --dart-define=PAPERFOX_VINTAGE_PLAY=true
```

Trong test: `MyApp(vintagePlay: true)`.

## 2. Có gì

| Ngang, đang chơi | Ngang, 100% (truyện trước) | Ngang, đọc xong (3 nút) |
|---|---|---|
| ![](VINTAGE-PLAY/ngang-dang-choi.jpg) | ![](VINTAGE-PLAY/ngang-100-truyen.jpg) | ![](VINTAGE-PLAY/ngang-100-nut.jpg) |

| Dọc, đang chơi | Dọc, 100% | Dọc, đọc xong | Dọc, tối |
|---|---|---|---|
| ![](VINTAGE-PLAY/doc-dang-choi.jpg) | ![](VINTAGE-PLAY/doc-100-truyen.jpg) | ![](VINTAGE-PLAY/doc-100-nut.jpg) | ![](VINTAGE-PLAY/doc-dang-choi-toi.jpg) |

| Ngang, tối | Menu | Gợi ý | Tablet 1280×800 |
|---|---|---|---|
| ![](VINTAGE-PLAY/ngang-dang-choi-toi.jpg) | ![](VINTAGE-PLAY/ngang-menu.jpg) | ![](VINTAGE-PLAY/ngang-goi-y.jpg) | ![](VINTAGE-PLAY/ngang-tablet-dang-choi.jpg) |

| Máy nhỏ 360×800 | Máy 16:9 cũ 640×360 | Chữ 200%, đọc xong | Dọc tối, đọc xong |
|---|---|---|---|
| ![](VINTAGE-PLAY/doc-360x800-dang-choi.jpg) | ![](VINTAGE-PLAY/ngang-640x360-dang-choi.jpg) | ![](VINTAGE-PLAY/doc-100-chu-to-200.jpg) | ![](VINTAGE-PLAY/doc-100-nut-toi.jpg) |

Ảnh trên do `flutter test` dựng bằng đúng code và phông của game, ở cỡ màn ghi trong tên. **Không
phải ảnh chụp từ máy thật.**

- **Ngang:** menu riêng ở góc trái trên; cột trái là tên tranh, vạch đồng, tên chủ đề, số mảnh; bên
  phải là Preview / huy hiệu đếm bằng đồng / Hint (nến) nằm trên khay gỗ 2 cột cuộn lên xuống.
- **Dọc:** menu nhỏ góc phải trên, tên tranh ở giữa trên cùng, khay một hàng 3 mảnh có phím ◀ ▶ và
  thanh cuộn màu đồng.
- **100%:** khay trượt ra; tranh dời sang trái (ngang) hoặc lên trên và nhỏ lại (dọc); khung truyện
  hiện ra. Lúc đầu chỉ có truyện. Đọc tới cuối hoặc bấm "Skip ›" thì hiện dòng nhỏ "Time played
  m:ss", rồi 3 nút: "Next painting" (tấm gỗ nâu), "Back to themes", "Play again" (hai nút ngà).
- **Giờ:** không hiện khi chơi. Chỉ tính lúc lắp ghép: chạy từ khi bàn hiện, dừng ở mảnh cuối; đứng
  khi mở menu, khi app ra nền, khi khoá máy; ván lưu dở thì cộng dồn. Giữ Preview và xem Hint vẫn
  tính. Đọc truyện không tính.

File: `lib/features/vintage_play/` (9 file) và `lib/theme/vintage_palette.dart`. `lib/app.dart` chỉ
thêm nhánh rẽ sau công tắc (+186 dòng, không xoá dòng nào). Màn chơi và màn hoàn thành hiện tại,
engine, save (schema 2), `test/`, `tests.lock`, contract, `config/`, `content/`, `ci.yml` không đổi.

## 3. Các chỗ bản chốt lệch contract — cần Paul phán

Mỗi dòng: bản chốt (code PR này) làm gì → contract nói gì (nguồn).

### A. Khung màn chơi

| # | Bản chốt | Contract | Nguồn |
|---|---|---|---|
| A1 | Không có AppBar. Menu là một nút tròn riêng (ngang 48dp, dọc vẽ 40dp chạm 48dp); tên tranh là khối chữ riêng. | Giữ AppBar; không thêm chrome mới ngoài hàng nút §2.20. | PLAY-1 §0.2(b), §2.11, §2.15(E), §3 (PLAY-1.md:57, 169, 264, 379) |
| A2 | Ngang: Preview / huy hiệu / Hint nằm ở cột phải, ngay trên khay. | Mọi bề mặt ngang: cụm này nằm trong AppBar. | PLAY-1 §2.20(A), (F) (PLAY-1.md:359, 369) |
| A3 | Huy hiệu 64dp, màu đồng riêng. Preview và Hint là nút tròn 48dp với hình vẽ riêng (con mắt, cây nến); Hint ghi "Hint" kèm chấm số lượt. | Huy hiệu 42dp, chỉ dùng màu token; icon `Icons.visibility_outlined` và `lightbulb_outline`; nhãn "Hint · x". | PLAY-1 §2.20(D) (PLAY-1.md:365) |
| A4 | Chữ "pieces" trong huy hiệu và "Time played" là chữ nghiêng giả lập (phông Fraunces đóng gói không có bản nghiêng). | Cấm nghiêng giả cho chữ huy hiệu. | PLAY-1 §2.20(G) (PLAY-1.md:371) |
| A5 | Bảng màu riêng `VintagePalette` trong `lib/theme/` (kem, gỗ, đồng, ngà). | Một `ThemeExtension` `PaperFoxTokens` chứa mọi màu của app. | UI-1 D1 (UI-1.md:27) |
| A6 | Hình học riêng trong `vintage_layout.dart`. | Một nguồn hình học cho màn chơi. | LAND-1 I4 |

### B. Khay

| # | Bản chốt | Contract | Nguồn |
|---|---|---|---|
| B1 | Ngang, mọi tranh: khay 2 cột rộng khoảng 1/4 màn (211–340dp), cuộn dọc bằng vuốt và bằng hai dải mũi tên ▲ ▼. | Ngang không phải panorama: khay lưới hiện đủ mảnh, không cuộn. Panorama: khay B 2 cột lật trang bằng ▲/▼ 64×48, không cuộn bằng cử chỉ, không thanh cuộn. | PLAY-1 §2.1, §2.11, §2.12, §2.13(B) (PLAY-1.md:107, 165, 173, 175, 185, 211) |
| B2 | Khay gỗ nâu có viền trong màu kem và bóng đổ. | Lòng khay phẳng `#5A3F2A` / `#4A3222`, không viền kem. | PLAY-1 §2.19 (PLAY-1.md:318–327) |
| B3 | Dọc: một hàng 3 mảnh, thân mảnh theo bề rộng màn (48–120dp); phím ◀ ▶ vẽ 52×38 (chạm ≥48); thanh cuộn màu đồng. | Cỡ mảnh theo luật nền/nới §2.17; nút ◀ ▶ ≥64×48; rãnh và cục trượt giữ `progressTrack` / `progressFill`. | PLAY-1 §2.12, §2.17, §2.19 (PLAY-1.md:195, 282, 323) |
| B4 | Thứ tự khay xáo ngẫu nhiên như main. | Gom màu ấm/lạnh. | PLAY-1 §2.13(A) (PLAY-1.md:209) |
| B5 | Bắt dính dùng `Board.snapTarget` và dung sai của main. | Dính theo ô chứa tâm mảnh; cỡ mảnh khi nhấc theo §2.6. Chưa có trên main. | PLAY-1 §2.6 (PLAY-1.md:140–143) |

B4 và B5 không phải do bản chốt vẽ khác, mà do bản chốt không vẽ luật đó và main chưa có; em giữ
cách của main để PR này không tự đặt luật.

### C. Tranh trên bàn

| # | Bản chốt | Contract | Nguồn |
|---|---|---|---|
| C1 | Bàn luôn vuông. Mọi tranh được cắt vuông quanh tiêu điểm, không méo. Niagara (bản vẽ chốt) hiện đúng như vậy. | 54 tranh `original_ratio` (Niagara là một) chơi đúng tỉ lệ thật: bàn chữ nhật, không cắt, không giãn; panorama khoá ngang. Trên main hiện 54 tranh này là `full` (ép cả tranh vào ô vuông) trong lúc chờ PLAY-1. | CROP-1 §0 câu 5 và 12, §2 (CROP-1.md:15, 23, 68); PLAY-1 §2.1, §2.11 (PLAY-1.md:106, 167) |
| C2 | Màn hoàn thành vẫn là bản cắt vuông đó. | Màn hoàn thành hiện trọn tranh. | CROP-1 §3 (CROP-1.md:99) |

Với 54 tranh original, bảng đo của CROP-1 ghi rõ chủ thể không lọt khung vuông. Cắt vuông như bản
chốt nghĩa là 54 tranh đó mất hai bên (hoặc trên dưới). Đây là chỗ lệch lớn nhất về nội dung.

### D. Hoàn thành

| # | Bản chốt | Contract | Nguồn |
|---|---|---|---|
| D1 | Không mở route `CompletionScreen`. Truyện hiện ngay trên màn chơi. | Route riêng `CompletionScreen`, `markSolved` rồi `pushReplacement`. | S1-05 §5 (S1-05.md:124); UI-3 (UI-3.md:205) |
| D2 | Lúc đầu chỉ có truyện. Đọc tới cuối hoặc bấm "Skip ›" mới hiện dòng thời gian và nút. | Hiện ngay; hai nút ghim đáy, bấm được từ khung hình đầu; không đưa nút vào sau vùng cuộn. | UI-3 (UI-3.md:108–115); UI-3.1 (UI-3.1.md:76); S4-05 C1 (S4-05.md:132–138); ux_rubric.md:110–111; INSET-1 §0 mục 4 (INSET-1.md:12) |
| D3 | Ba nút: "Next painting", "Back to themes", "Play again". | Hai nút, thứ tự `Play again` rồi `Back to themes`. "Next puzzle" là mục ngoài phạm vi. | UI-3 (UI-3.md:108); INSET-1 (INSET-1.md:55) |
| D4 | Nhãn "Time played m:ss", nhỏ, ở cuối truyện. | "Time: m:ss". | UI-3 (UI-3.md:105); S1-05 (S1-05.md:130) |
| D5 | Không có con dấu 36dp và nghi thức masterpiece. Thay bằng hiệu ứng huy hiệu 1,8 giây (vệt sáng, quầng, hai cành nguyệt quế). | Con dấu 36×36dp, nghi thức masterpiece thay thế. | UI-3.1 (UI-3.1.md:854, 927, 955) |
| D6 | Chuông hoàn thành được gọi từ màn vintage lúc đặt mảnh cuối (tranh masterpiece vẫn phát chuông masterpiece). | Móc trong `CompletionScreen.initState`; đúng một lời gọi `playCompletion(`. | SOUND-1 (SOUND-1.md:526–531, 1131) |
| D7 | "Play again" chơi lại ngay trên màn: xáo mới, 3 gợi ý, giờ từ 0. | Play again đi qua shell. Kết quả như nhau; ghi để biết. | S1-05 |

Cổng grep của SOUND-1 vẫn đạt vì `completion_screen.dart` và `jigsaw_play_screen.dart` không đổi.

### E. Đồng hồ

| # | Bản chốt | Contract | Nguồn |
|---|---|---|---|
| E1 | Không hiện đồng hồ khi chơi. | **Khớp.** | PLAY-1 §2.20(E) (PLAY-1.md:367) |
| E2 | Chạy từ khi bàn hiện, dừng ở mảnh cuối, ván lưu dở cộng dồn. | **Khớp.** | S1-05 (S1-05.md:168–170); SAVE-1 (SAVE-1.md:112) |
| E3 | Đứng khi mở menu, và khi tờ Sound mở từ menu. | Mở overlay Sound trong ván: đồng hồ mặc định vẫn chạy. | MENU-1 (MENU-1.md:207–208) |
| E4 | Đứng khi app ra nền hoặc khoá máy. | Chưa contract nào nói. | — |
| E5 | Vì E3 và E4, `best_time` ghi qua `markSolved` là giờ lắp ghép thuần. | Nghĩa cũ của `best_time` gồm cả thời gian đó. Hai màn ghi chung một cột. | SAVE-1 (SAVE-1.md:253–257) |

### F. Menu

| # | Bản chốt | Contract | Nguồn |
|---|---|---|---|
| F1 | "Sound" là một dòng trong menu; bấm thì mở đúng tờ Sound hiện có. | Sound là một action riêng trên AppBar. | MENU-1 (MENU-1.md:463–467); PLAY-1 §2.20(A) (PLAY-1.md:359) |
| F2 | Menu có "Back to themes" và "Restart" (hỏi lại "Start this puzzle again?"). | Không có menu Pause/Restart/Quit trong ván. | MENU-1 (MENU-1.md:647) |

### G. Gợi ý

| # | Bản chốt | Contract | Nguồn |
|---|---|---|---|
| G1 | 3 lượt mỗi ván; chọn mảnh đầu khay. | **Khớp.** | PLAY-1 §2.12 (PLAY-1.md:199) |
| G2 | Sáng ô đích 1,2 giây; chỉ ô, không làm nổi mảnh trong khay (khay cuộn về đầu để mảnh đó lộ ra). | Sáng mảnh và ô nhà 1,6 giây. | PLAY-1 §2.12 (PLAY-1.md:199, 509) |
| G3 | Số lượt đã dùng không lưu theo ván: thoát rồi vào lại có lại 3 lượt. | `hints_used` lưu cùng ván. | PLAY-1 §2.12, §2.13 (PLAY-1.md:199, 220) |

### H. Chạm và chữ

| # | Bản chốt | Contract | Nguồn |
|---|---|---|---|
| H1 | Sàn chạm 48dp cho mọi nút. | 56dp cho điều khiển; sàn 48 cho nút phụ mới là đề xuất chờ Paul. | thresholds.yaml:15 |
| H2 | Chữ phần khung (nhãn nút, tên tranh, đầu khung truyện, 3 nút, dòng thời gian) ngừng lớn ở 1,35×. Truyện theo đủ cỡ chữ của máy. | Không kẹp cỡ chữ. | PLAY-1 §2.15(E), §2.20(E) (PLAY-1.md:264, 367); thresholds.yaml:18 |

Ở cỡ chữ 2,0× trên màn 320dp không có chỗ tràn (đã thử cả dọc và ngang).

### I. Quy trình

| # | Việc | Ghi chú |
|---|---|---|
| I1 | Công tắc mặc định tắt. | 25 file test đã khoá gọi `JigsawPlayScreen`, và `.maestro/persistence_restart.yaml` khẳng định "Completed" / "Play again". Bật mặc định cần PR test đi trước theo quy trình. |
| I2 | PR này không thêm test trong `test/`. | Thư mục đã khoá và thuộc code owner. Bộ kiểm của em (mục 5) nằm ngoài kho; cần thì em đưa nguyên bộ cho người viết PR test. |
| I3 | Không thêm phông hay ảnh. | Tấm gỗ "Next painting" vẽ bằng code, không dùng ảnh Canva của bản vẽ (PLAY-1 §3 cấm asset mới, PLAY-1.md:379). |

## 4. Những chỗ bản chốt không vẽ, em tự chọn

Paul hoặc James đổi được từng mục.

1. **Next painting:** mở tranh kế tiếp cùng chủ đề theo thứ tự manifest, qua đúng cửa cũ (kiểm
   quyền mở khoá, rồi màn chọn chế độ). Hết chủ đề thì về kệ.
2. **Preview:** giữ nút thì tranh mẫu hiện mờ 70% trên bàn; thả ra thì tắt.
3. **Máy ngang rất hẹp (16:9 trở xuống):** cột trái thu còn 96dp; hẹp hơn nữa thì ẩn tên tranh để
   bàn không quá nhỏ.
4. **Khung truyện hẹp:** hai nút ngà luôn cùng một hàng; thiếu chỗ thì chữ nhỏ lại, vùng chạm vẫn 48dp.
5. **TalkBack bật:** dòng thời gian và 3 nút hiện ngay, không bắt cuộn. **Giảm chuyển động:** bỏ
   trượt và mờ dần, hiện ngay trạng thái cuối.
6. **Ảnh tranh không tải được:** mảnh tô màu phẳng, vẫn chơi được.
7. **Nút lùi của máy:** đang mở menu thì đóng menu; không thì rời ván (ván được lưu).
8. **Wakelock, tờ Sound, rung khi đặt mảnh:** dùng lại đúng dây nối của màn chơi hiện tại.

Một điều thấy được khi cắt vuông: vài ảnh tranh có sẵn viền tối trong file (ví dụ `a1p1`), nên mép
bàn lộ một vạch tối ở trên và dưới. Đó là dữ liệu ảnh, PR này không đụng `content/`.

## 5. Đã kiểm gì

- `flutter analyze`: sạch.
- `flutter test` (bộ đã khoá, công tắc tắt): 875/875 đạt.
- Toàn bộ cổng tĩnh của `ci.yml` chạy tại chỗ: engine purity, tests lock, 32 bước `check_e_step.sh`
  và 6 bước E đều đạt.
- Bộ kiểm riêng cho màn vintage, nằm ngoài kho: 208 phép thử đạt. Gồm đồng hồ (dừng khi mở menu, ra
  nền, khoá máy; cộng dồn ván lưu; chơi lại tính từ 0), 3 lượt gợi ý, menu và Restart, điểm lưu,
  kéo và chạm đặt mảnh, cuộn khay và phím mũi tên, truyện trước rồi nút, xoay máy giữa ván và ở màn
  truyện, TalkBack, giảm chuyển động, cỡ chữ 1,0 / 1,3 / 2,0 ở 320×568, 568×320, 360×640, 640×360,
  hình học ở 15 cỡ màn × 5 cỡ lưới, và cả app thật với công tắc bật (chơi, hoàn thành, ghi
  `markSolved`, Next painting, tiếp tục ván lưu) lẫn tắt.

## 6. Chưa kiểm được

- **Chưa chạy trên máy Android thật hay máy ảo.** Môi trường dựng không có Android SDK nên cũng
  chưa build được APK có bật công tắc. CI build APK debug với công tắc tắt.
- Vì vậy chưa đo: độ mượt khi kéo mảnh và cuộn khay trên máy yếu, phông chữ và bóng đổ thật trên
  màn hình máy, tai thỏ / lỗ camera / thanh điều hướng cử chỉ, rung, âm thanh, TalkBack thật.
- Chưa so từng điểm ảnh với bản vẽ; em so bằng mắt từng ảnh với ảnh bản chốt.

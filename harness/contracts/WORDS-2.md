# Contract WORDS-2 — Thay 45 câu Words Level 1 theo bộ câu cuối đã duyệt + sửa dữ liệu a1p10 theo The Met + khóa quy tắc Q3 vào pipeline

Cơ sở: main tại thời điểm soạn nháp — worktree bước 9 UI-4
(`~/workspace/tmp-wt/ui4-step9`, main sau merge UI-4; số commit ghi lại
khi mở PR contract). Bước này đứng **ngay sau UI-4, trước UI-3.1** theo
hàng chờ Paul chốt (`~/workspace/puzze-game/queue-words-2.md`, Paul
duyệt bộ câu cuối 08:32 AEDT 13/12/2026 qua chat điều phối). Bản này là
**NHÁP phòng build soạn để Opus soát và Paul duyệt**; mọi điểm chưa
chốt ghi rõ "chờ duyệt", không điểm nào được trình như đã khóa.

Nguồn chốt:

- **Bộ câu cuối (nguồn sự thật duy nhất cho 45 câu thay):**
  `~/workspace/puzze-game/words-audit/final-125.json` — 125 câu:
  **45 REPLACE** (kèm câu mới + căn cứ) + **80 KEEP**; sha256 của file
  tại thời điểm soạn nháp:
  `a8891162836e0708c92a86a31c6d60d26b37063b1816d10cba0aba750628503f`.
  Bản Paul đã duyệt: `~/workspace/your_files/bo-cau-words-level-1-final-2026-12-13.md`.
  Phán quyết gốc: Opus Max comment `7583833919` trên issue #2.
- **Dữ liệu a1p10 theo The Met:** object 57278
  (https://www.metmuseum.org/art/collection/search/57278), đối chiếu
  13/12/2026 theo hàng chờ: creator = "School of Katsushika Hokusai";
  niên đại Met ghi **"18th–19th century"** — bỏ năm 1700, **không điền
  năm đoán**.
- **Quy tắc Q3 của Opus** (verdict `7583833919`, ghi lại ở hàng chờ):
  trần cứng **22 token** cho mọi câu Level 1; câu viết mới **≤ 20
  token**; **đúng một dấu kết câu**; **không dấu chấm giữa câu**; mỗi
  câu một thứ tự đúng (diễn giải ở §0.5/§2.3 — chờ Opus xác nhận).
- Khuôn contract: theo WORDS-1 (`harness/contracts/WORDS-1.md`) —
  test viết trước, mỗi test nêu lỗi cài sẵn (mutant) nó phải bắt được
  (bài học verdict UI-3/WORDS-1: test viết trước dễ "xanh rỗng").

## §0 — Quyết định của Paul (chờ duyệt trên PR contract này)

Lời duyệt thống nhất đề xuất cho PR contract này (dùng nguyên câu này
ở mọi chỗ dẫn chiếu): **"Paul duyệt §0.1–§0.6 của WORDS-2"** — câu
này bao trọn cả §0.1–§0.8 dưới đây (§0.7 `death_year` và §0.8 mở rộng
story a1p10 là các quyết định bổ sung Paul đã chốt 13/12/2026, được
bao trong cùng một lời duyệt); chưa có lời duyệt PR contract thì
chưa mở PR test.

1. **Tên/đánh số bước (đề xuất, chờ duyệt).** Bước riêng tên
   **WORDS-2**, tiền tố test `W2-`, nhánh cổng
   `check_e_step.sh WORDS-2`, một dòng ci.yml WORDS-2 do Paul áp qua
   web UI như lệ. Không đổi số UI-3.1 (bước này đứng trước UI-3.1
   trong hàng đợi, không gộp vào UI-3.1).
2. **Cách ghi `creation_year` của a1p10 — ĐIỂM THEN CHỐT.**
   Đo thật (§1.3): schema hiện **ép `creation_year` là integer và bắt
   buộc có mặt**; validator làm số học với nó (phải < 1931); app nạp
   manifest cũng kiểm kiểu int (không phải int là `FormatException`,
   bản ghi không nạp được). Chuỗi "18th–19th century" của Met **không
   ghi thẳng được** ở bất kỳ tầng nào hiện tại. Đã xét ba phương án
   (A), (B), (C); (B) bị Paul loại ngày 13/12/2026 và đã gỡ khỏi thân
   contract (dấu vết duy nhất là dòng quyết định cuối mục này). Còn
   lại hai phương án ghi dưới đây:
   - **(A) — ĐÃ CHỌN (Paul, 13/12/2026): nới schema có kiểm soát để
     ghi nguyên văn Met.**
     `creation_year` thành `{"type": ["integer", "string"]}` (vẫn
     bắt buộc); validator: nếu là string thì tra trong một dict đóng
     ghim trong `validate_manifest.py`, ánh xạ chuỗi → năm kết thúc
     (int), khởi đầu đúng một mục: `"18th–19th century"` → `1900`.
     Chuỗi so khớp tuyệt đối theo codepoint: dấu nối là EN DASH
     U+2013, khoảng trắng là U+0020 (biến thể U+002D hoặc NBSP là
     error). Chuỗi không có trong dict → error; năm kết thúc trong
     dict được validator so `< CUTOFF_YEAR` bằng chính code cutoff
     hiện có (không chỉ assert trong pytest). App loader: chỉ riêng
     khóa `creation_year` chấp nhận int hoặc String (String phải
     khác rỗng); mọi trường khác đang dùng `_intField` giữ nguyên ép
     int — có test loader chứng minh `death_year`/trường int khác vẫn
     `FormatException` khi là string. Giá trị vẫn chỉ để kiểm tra,
     không hiển thị — §1.3. Hệ quả: manifest mang đúng chữ của Met,
     không năm đoán; blast radius = schema + validator + loader +
     fixture test của loader (mục §7) + mọi nơi khác đọc
     `creation_year`: kết quả `grep -rn "creation_year\|creationYear"`
     trên toàn repo (trừ `build/`, `.dart_tool/`) phải được dán
     nguyên văn vào PR contract này trước khi Paul duyệt; nơi nào đọc
     trường này như số (sắp xếp, so sánh, báo cáo, script ingest) mà
     chưa có trong danh sách trên là điểm dừng, báo điều phối.

     **Kết quả đo grep theo C3 (13/12/2026, trên worktree main
     `ui4-step9` sau merge UI-4; lệnh:
     `grep -rn "creation_year\|creationYear" . --exclude-dir=build
     --exclude-dir=.dart_tool --exclude-dir=.git`) — nguyên văn:**

     ```
./content/manifest.json:3:    "creation_year": 1879,
./content/manifest.json:41:    "creation_year": 1836,
./content/manifest.json:80:    "creation_year": 1867,
./content/manifest.json:119:    "creation_year": 1861,
./content/manifest.json:158:    "creation_year": 1857,
./content/manifest.json:197:    "creation_year": 1836,
./content/manifest.json:236:    "creation_year": 1665,
./content/manifest.json:275:    "creation_year": 1866,
./content/manifest.json:314:    "creation_year": 1859,
./content/manifest.json:353:    "creation_year": 1846,
./content/manifest.json:392:    "creation_year": 1820,
./content/manifest.json:431:    "creation_year": 1869,
./content/manifest.json:470:    "creation_year": 1899,
./content/manifest.json:509:    "creation_year": 1820,
./content/manifest.json:548:    "creation_year": 1862,
./content/manifest.json:587:    "creation_year": 1899,
./content/manifest.json:626:    "creation_year": 1845,
./content/manifest.json:665:    "creation_year": 1878,
./content/manifest.json:704:    "creation_year": 1888,
./content/manifest.json:743:    "creation_year": 1875,
./content/manifest.json:782:    "creation_year": 1833,
./content/manifest.json:821:    "creation_year": 1889,
./content/manifest.json:860:    "creation_year": 1881,
./content/manifest.json:899:    "creation_year": 1869,
./content/manifest.json:938:    "creation_year": 1863,
./content/manifest.json:978:    "creation_year": 1865,
./content/manifest.json:1017:    "creation_year": 1660,
./content/manifest.json:1056:    "creation_year": 1660,
./content/manifest.json:1095:    "creation_year": 1660,
./content/manifest.json:1134:    "creation_year": 1660,
./content/manifest.json:1173:    "creation_year": 1660,
./content/manifest.json:1212:    "creation_year": 1660,
./content/manifest.json:1251:    "creation_year": 1660,
./content/manifest.json:1290:    "creation_year": 1660,
./content/manifest.json:1329:    "creation_year": 1660,
./content/manifest.json:1368:    "creation_year": 1660,
./content/manifest.json:1407:    "creation_year": 1525,
./content/manifest.json:1446:    "creation_year": 1660,
./content/manifest.json:1485:    "creation_year": 1660,
./content/manifest.json:1524:    "creation_year": 1660,
./content/manifest.json:1563:    "creation_year": 1660,
./content/manifest.json:1602:    "creation_year": 1515,
./content/manifest.json:1641:    "creation_year": 1660,
./content/manifest.json:1680:    "creation_year": 1660,
./content/manifest.json:1719:    "creation_year": 1660,
./content/manifest.json:1758:    "creation_year": 1660,
./content/manifest.json:1797:    "creation_year": 1660,
./content/manifest.json:1836:    "creation_year": 1660,
./content/manifest.json:1875:    "creation_year": 1660,
./content/manifest.json:1914:    "creation_year": 1660,
./content/manifest.json:1954:    "creation_year": 1660,
./content/manifest.json:1993:    "creation_year": 1670,
./content/manifest.json:2035:    "creation_year": 1618,
./content/manifest.json:2077:    "creation_year": 1658,
./content/manifest.json:2119:    "creation_year": 1869,
./content/manifest.json:2161:    "creation_year": 1720,
./content/manifest.json:2203:    "creation_year": 1662,
./content/manifest.json:2245:    "creation_year": 1645,
./content/manifest.json:2287:    "creation_year": 1590,
./content/manifest.json:2329:    "creation_year": 1675,
./content/manifest.json:2371:    "creation_year": 1631,
./content/manifest.json:2413:    "creation_year": 1658,
./content/manifest.json:2455:    "creation_year": 1646,
./content/manifest.json:2497:    "creation_year": 1635,
./content/manifest.json:2539:    "creation_year": 1680,
./content/manifest.json:2581:    "creation_year": 1855,
./content/manifest.json:2623:    "creation_year": 1690,
./content/manifest.json:2665:    "creation_year": 1660,
./content/manifest.json:2707:    "creation_year": 1596,
./content/manifest.json:2749:    "creation_year": 1602,
./content/manifest.json:2791:    "creation_year": 1685,
./content/manifest.json:2833:    "creation_year": 1575,
./content/manifest.json:2875:    "creation_year": 1681,
./content/manifest.json:2917:    "creation_year": 1650,
./content/manifest.json:2959:    "creation_year": 1630,
./content/manifest.json:3002:    "creation_year": 1596,
./content/manifest.json:3044:    "creation_year": 1852,
./content/manifest.json:3083:    "creation_year": 1753,
./content/manifest.json:3122:    "creation_year": 1826,
./content/manifest.json:3161:    "creation_year": 1902,
./content/manifest.json:3200:    "creation_year": 1856,
./content/manifest.json:3239:    "creation_year": 1845,
./content/manifest.json:3278:    "creation_year": 1820,
./content/manifest.json:3317:    "creation_year": 1655,
./content/manifest.json:3356:    "creation_year": 1700,
./content/manifest.json:3395:    "creation_year": 1847,
./content/manifest.json:3434:    "creation_year": 1630,
./content/manifest.json:3473:    "creation_year": 1875,
./content/manifest.json:3512:    "creation_year": 1879,
./content/manifest.json:3551:    "creation_year": 1611,
./content/manifest.json:3590:    "creation_year": 1568,
./content/manifest.json:3629:    "creation_year": 1665,
./content/manifest.json:3668:    "creation_year": 1822,
./content/manifest.json:3707:    "creation_year": 1877,
./content/manifest.json:3746:    "creation_year": 1828,
./content/manifest.json:3785:    "creation_year": 1795,
./content/manifest.json:3824:    "creation_year": 1768,
./content/manifest.json:3863:    "creation_year": 1868,
./content/manifest.json:3902:    "creation_year": 1830,
./content/manifest.json:3942:    "creation_year": 1831,
./content/manifest.json:3981:    "creation_year": 1776,
./content/manifest.json:4020:    "creation_year": 1742,
./content/manifest.json:4059:    "creation_year": 1761,
./content/manifest.json:4098:    "creation_year": 1730,
./content/manifest.json:4137:    "creation_year": 1780,
./content/manifest.json:4176:    "creation_year": 1890,
./content/manifest.json:4215:    "creation_year": 1884,
./content/manifest.json:4254:    "creation_year": 1842,
./content/manifest.json:4293:    "creation_year": 1876,
./content/manifest.json:4332:    "creation_year": 1884,
./content/manifest.json:4371:    "creation_year": 1831,
./content/manifest.json:4410:    "creation_year": 1865,
./content/manifest.json:4449:    "creation_year": 1880,
./content/manifest.json:4488:    "creation_year": 1871,
./content/manifest.json:4527:    "creation_year": 1831,
./content/manifest.json:4566:    "creation_year": 1846,
./content/manifest.json:4605:    "creation_year": 1848,
./content/manifest.json:4644:    "creation_year": 1839,
./content/manifest.json:4683:    "creation_year": 1839,
./content/manifest.json:4722:    "creation_year": 1880,
./content/manifest.json:4761:    "creation_year": 1885,
./content/manifest.json:4800:    "creation_year": 1885,
./content/manifest.json:4839:    "creation_year": 1916,
./content/manifest.json:4878:    "creation_year": 1857,
./content/manifest.json:4918:    "creation_year": 1820,
./content_pipeline/CONTENT_PIPELINE.md:9:| Created before 1931 | `creation_year` < 1931; `publication_year` < 1931 if set |
./content_pipeline/manifest.schema.json:7:    "image_id", "theme", "level", "title", "creator", "creation_year",
./content_pipeline/manifest.schema.json:26:    "creation_year": { "type": "integer" },
./content_pipeline/tests/test_validate_manifest.py:30:    "creation_year": 1889,
./content_pipeline/tests/test_validate_manifest.py:89:    def test_creation_year_after_cutoff_fails(self):
./content_pipeline/tests/test_validate_manifest.py:90:        self.assertError(make(creation_year=1931), "creation_year")
./content_pipeline/validate_manifest.py:124:    if manifest["creation_year"] >= CUTOFF_YEAR:
./content_pipeline/validate_manifest.py:126:            f"date: creation_year {manifest['creation_year']} is not before {CUTOFF_YEAR}"
./harness/contracts/S1-01.md:103:  "creation_year": 1845,
./harness/contracts/S1-01.md:173:   `creator`, `creation_year`, `source`, `rights`, `image`,
./harness/contracts/S1-01.md:178:   `reviewed_on`), số nguyên (`level`, `creation_year`),
./harness/contracts/S1-05.md:83:creator/creation_year/source/rights/image/text/
./harness/contracts/S1-05.md:87:`creation_year` 1879 < 1931, `death_year` 1899 <
./lib/services/asset_loader.dart:14:  'creation_year',
./lib/services/asset_loader.dart:112:    _intField(raw, 'creation_year');
./test/app_shell/theme_mode_startup_test.dart:49:    'creation_year': 1879,
./test/data/asset_loader_test.dart:20:  "creation_year": 1845,
./test/data/asset_loader_word_test.dart:24:  'creation_year': 1879,
./test/features/app_shell/analytics_flow_test.dart:82:    'creation_year': 1879,
./test/features/app_shell/completion_flow_test.dart:83:    'creation_year': 1879,
./test/features/app_shell/masterpiece_flow_test.dart:37:    'creation_year': 1879,
./test/features/app_shell/nav_guard_test.dart:38:    'creation_year': 1900,
./test/features/app_shell/unlock_flow_test.dart:40:    'creation_year': 1900,
./test/features/app_shell/unlock_flow_test.dart:66:    'creation_year': 1879,
./test/features/app_shell/word_completion_flow_test.dart:87:    'creation_year': 1879,
./test/features/jigsaw_play/jigsaw_play_test.dart:1399:    'creation_year': 1900,
./test/features/puzzle_select/puzzle_view_model_test.dart:29:    'creation_year': 1900,
./test/features/theme_select/shelf_continue_test.dart:157:    'creation_year': 1900,
./test/features/theme_select/theme_view_model_test.dart:22:    'creation_year': 1900,
./test/features/word_play/word_play_artwork_test.dart:393:    'creation_year': 1879,
./test/fixtures/manifest_valid.json:1:[{"creation_year":1845,"creator":{"anonymous":false,"death_year":1851,"name":"John James Audubon"},"image":{"file":"animals/red-fox.jpg","phash":"a1b2c3d4e5f60718","sha256":"3f5c9a1e7b2d4a6f8e0c1b3d5a7f9e2c4b6a8d0f1e3a5c7b9d2f4a6c8e0b1d3f","short_side_px":1200},"image_id":"animals_1_01","level":1,"reviewed_by":"James","reviewed_on":"2026-11-27","rights":{"contains_identifiable_person":false,"status":"cc0","trademark_or_logo":false},"source":{"institution":"Smithsonian Institution","license_evidence_url":"https://www.si.edu/openaccess","license_text":"CC0","object_url":"https://www.si.edu/object/red-fox","record_id":"si-fox-001","retrieved_on":"2026-11-27"},"text":{"en":"A red fox sits in the grass."},"theme":"animals","title":"Red Fox"},{"creation_year":1863,"creator":{"anonymous":false,"death_year":1902,"name":"Albert Bierstadt"},"image":{"file":"landscapes/mountain-lake.jpg","phash":"b2c3d4e5f6071829","sha256":"b2c4d6e8f0a1b3c5d7e9f2a4b6c8d0e1f3a5b7c9d2e4f6a8b0c1d3e5f7a9b2c4","short_side_px":1400},"image_id":"landscapes_1_01","level":1,"reviewed_by":"James","reviewed_on":"2026-11-27","rights":{"contains_identifiable_person":false,"status":"cc0","trademark_or_logo":false},"source":{"institution":"The Metropolitan Museum of Art","license_evidence_url":"https://www.metmuseum.org/openaccess","license_text":"CC0","object_url":"https://www.metmuseum.org/art/collection/search/10101","record_id":"met-lake-002","retrieved_on":"2026-11-27"},"text":{"en":"A calm lake reflects the mountains at dawn."},"theme":"landscapes","title":"Mountain Lake at Dawn"},{"creation_year":1690,"creator":{"anonymous":false,"death_year":1687,"name":"Johannes Hevelius"},"image":{"file":"space/orion-engraving.jpg","phash":"c3d4e5f60718293a","sha256":"c3d5e7f9a1b3c5d7e9f1a3b5c7d9e1f3a5b7c9d1e3f5a7b9c1d3e5f7a9b1c3d5","short_side_px":1100},"image_id":"space_1_01","level":1,"reviewed_by":"James","reviewed_on":"2026-11-27","rights":{"contains_identifiable_person":false,"status":"cc0","trademark_or_logo":false},"source":{"institution":"Library of Congress","license_evidence_url":"https://www.loc.gov/rights","license_text":"Public domain","object_url":"https://www.loc.gov/item/orion-engraving","record_id":"loc-orion-003","retrieved_on":"2026-11-27"},"text":{"en":"Stars form the hunter Orion in the night sky."},"theme":"space","title":"Orion Constellation Engraving"}]
./test/services/masterpiece_asset_test.dart:22:      'creation_year': 1879,
     ```

     **Đọc kết quả:** ngoài ba tầng đã biết (schema
     `manifest.schema.json:26`, validator `validate_manifest.py:124`
     làm số học cutoff, loader `asset_loader.dart:14,112` ép int),
     các dòng còn lại là: chính dữ liệu `content/manifest.json` (125
     giá trị, không phải bề mặt đọc); test của validator
     `test_validate_manifest.py:30,89-90` (fixture + ca cutoff — bề
     mặt test của chính tầng validator); các fixture Dart trong
     `test/` và `test/fixtures/manifest_valid.json` chỉ *cung cấp*
     giá trị int làm đầu vào cho loader, không làm số học/so sánh/
     sắp xếp trên trường này (int vẫn hợp lệ theo đường (A) đã chọn);
     còn lại là chữ trong tài liệu (`CONTENT_PIPELINE.md:9`, contract
     cũ S1-01/S1-05). **Kết luận: không có nơi nào ngoài ba tầng đã
     biết đọc `creation_year` như số (số học, sắp xếp, so sánh, báo
     cáo, script ingest) — không có điểm dừng ở phép đo này.**
   - **(C) Giữ integer và chọn một năm — LOẠI.** Met chỉ cho khoảng
     thế kỷ; bất kỳ năm đơn nào cũng là năm đoán, trái chỉ thị của
     Paul ở hàng chờ ("không điền năm đoán"). Ghi lại để rõ là đã xét
     và loại, không phải phương án chờ chọn.
   **Quyết định (13/12/2026): Paul chọn (A), (B) loại.** Danh sách
   chuỗi thế kỷ chấp nhận được khóa đúng một giá trị ở PR test.
3. **Cơ chế khóa 45 câu (đề xuất, chờ duyệt).** Chặt nhất khả thi
   trong pipeline hiện có — khóa hai lớp độc lập:
   - **Lớp dữ liệu (Python):** file tham chiếu ghim vào repo
     `content_pipeline/words_final_125.json` là **bản sao nguyên byte**
     của `final-125.json` (sha256 bắt buộc bằng
     `a8891162836e0708c92a86a31c6d60d26b37063b1816d10cba0aba750628503f`;
     không định dạng lại, không đổi thứ tự khóa, không cắt trường —
     giữ đủ vế `old`, vế câu cuối, trạng thái REPLACE/KEEP, token và
     căn cứ). Nếu sao chép không giữ được byte (vd. git đổi EOL) thì
     DỪNG, báo điều phối — không ghim hash của bản đã biến đổi. Tên
     trường định danh dùng để so với `image_id` của manifest được ghi
     nguyên văn vào PR test (đo trên file thật); nếu final-125 không
     mang trực tiếp `image_id` của manifest thì DỪNG, báo điều phối.
     **Đã đo trên file thật (13/12/2026):** `final-125.json` là một
     list 125 mục, mọi mục đều có khóa `image_id` (các khóa đầy đủ:
     `image_id`, `theme`, `title`, `old`, `old_tokens`, `final`,
     `final_tokens`, `action`, `basis`) — trường định danh là
     `image_id`, khớp trực tiếp với `image_id` của manifest, không có
     điểm dừng ở điểm này.
     `validate_manifest.py` cộng check: mọi image_id có trong file
     tham chiếu phải tồn tại trong manifest, có `text.en_word`, và
     `en_word` **khớp tuyệt đối theo từng ký tự** với câu cuối của
     chính image_id đó (cả 125, không chỉ 45 — khóa luôn 80 câu KEEP
     khỏi bị sửa lặng lẽ). CI đã chạy validator trên
     `content/manifest.json` ở job Static gates nên check này chặn
     ngay ở CI.
   - **Lớp test (Dart):** test mới (§4) đọc manifest thật + file tham
     chiếu và assert lại cùng bất biến trong `flutter test` (chạy ở
     job Unit), để một thay đổi đồng thời ở cả manifest lẫn validator
     vẫn bị bắt ở tầng độc lập; file test được khóa hash trong
     `harness/tests.lock` như lệ.
   - File tham chiếu tự nó được bảo vệ bằng sha256 ghim trong test
     Dart (§4 W2-T1-01): đổi chữ trong file tham chiếu mà không đổi
     hash ghim thì test đỏ.
   Phương án nhẹ hơn (chỉ ghim hash của 45 câu trong test Dart, không
   file tham chiếu, không check validator) bị loại vì: hash không cho
   người duyệt đọc được câu nào đang khóa, và validator là cổng CI
   duy nhất đang chạy trên manifest.
4. **Ba câu story a1p10 sửa quy thuộc (đề xuất chờ duyệt — §2.2).**
   Story hiện tại quy thuộc tác phẩm cho cá nhân Hokusai, lệch quy
   thuộc Met ("School of Katsushika Hokusai"). Paul chốt 13/12/2026
   mở rộng phạm vi theo Opus (§0.8): sửa cả ba câu dưới đây — mỗi câu
   thay đều giữ tối đa chữ cũ, chỉ sửa quy thuộc, không thêm thông
   tin mới ngoài quy thuộc. **Đây là đề xuất của phòng, chưa phải chữ
   đã duyệt**; Paul duyệt hoặc sửa trên PR contract này.
   - **Câu 1 (có từ bản đầu):** cũ — "The Japanese artist Hokusai
     loved catching nature at exactly this tense moment, using only
     ink and colour on paper." → mới — "The school of Katsushika
     Hokusai — followers of the Japanese master — loved catching
     nature at exactly this tense moment, using only ink and colour
     on paper."
   - **Câu 2 (mở rộng):** cũ — "Hokusai changed his artist name more
     than thirty times during his long life." → mới — "Hokusai, the
     master whose followers made this picture, changed his artist
     name more than thirty times during his long life." (Chỉ cộng
     mệnh đề quy thuộc "the master whose followers made this
     picture", phần còn lại nguyên văn — sửa tối thiểu, không phải
     viết lại. Lưu ý: câu cũ này trùng nguyên văn với `en_word` hiện
     tại của a1p10; `en_word` thay theo §2.1 thuộc 45 REPLACE, độc
     lập với câu story này.)
   - **Câu 3 (mở rộng):** cũ — "He was still working in his late
     eighties, always trying to draw animals and waves better than
     before." → mới — "Hokusai himself was still working in his late
     eighties, always trying to draw animals and waves better than
     before." (Chỉ thay đại từ "He" bằng "Hokusai himself" để chủ
     thể là bậc thầy mà trường phái mang tên, không phải người vẽ
     bức này; phần còn lại nguyên văn — sửa tối thiểu, không phải
     viết lại.)
5. **Diễn giải quy tắc Q3 "mỗi câu một thứ tự đúng" (đã chốt sau
   soát Opus).**

**Diễn giải Q3 "mỗi câu một thứ tự đúng" (chốt sau soát Opus phần 2):**
"Một thứ tự đúng" xét theo NGHĨA: không tồn tại hoán vị token nào khác
cho ra một câu vừa tự nhiên vừa mô tả đúng bức tranh. Hoán vị đúng ngữ
pháp nhưng sai nghĩa/gượng (ví dụ a1p10 "a splendid snake and a coiled
pheasant") không vi phạm. Luật này duyệt tay, không check máy. Bất biến
máy kiểm được:
(a) Token lặp vô hại: AnswerValidator so chuỗi khóa chuẩn hóa
    (Sentence.normalizeWords), hoán đổi hai token cùng khóa cho cùng
    chuỗi khóa → vẫn chấm đúng (cơ chế hiện có, không thêm test).
(b) 7 ID gắn cờ (maps_1_24, a1p9, landscapes_1_08, landscapes_1_17,
    a1p7, a1p22, a1p10) đều nằm trong 45 REPLACE; câu cuối hoặc bỏ cặp
    đổi chỗ (maps_1_24, a1p9, landscapes_1_08) hoặc neo cặp bằng tính
    từ/đại từ để hoán đổi tạo câu sai nghĩa (a1p10, a1p22, a1p7,
    landscapes_1_17); Paul duyệt tay 13/12.
(c) Không khai `en_alt` ở bước này; khóa bằng W2-T1-05. Dùng alternates
    là mục mở cho tương lai, cần contract riêng.

   Ghi chú hợp nhất hai vòng soát: khối trên (verdict phần 2, mục 1)
   là bản chốt cuối cùng và THẮNG khối diễn giải MỞ mà verdict phần 1
   (C4) đã đề xuất cho mục này. C4 yêu cầu trước khi duyệt phải đo
   cách màn Words chấm đáp án và đếm câu có token lặp vì lo game chấm
   theo vị trí/định danh token; phần 2 đã phân xử xong điểm đó: game
   chấm theo chuỗi khóa chuẩn hóa (vế (a) trên) nên token lặp vô hại,
   và luật "một thứ tự đúng" xét theo nghĩa, duyệt tay — không viết
   check máy cho nó. Tính duy nhất toàn manifest và câu đứng đúng bản
   ghi của nó (diễn giải cũ của phòng) vẫn giữ nhưng thuộc V3/V4
   (§2.3, §0.3), không tính là luật Q3 này. Phần "không có thứ tự ngữ
   pháp thay thế hợp lệ" không kiểm máy được; coi là đã đạt qua lần
   duyệt tay bộ câu cuối của Paul 08:32 AEDT 13/12/2026, contract
   không viết check giả cho nó.
6. **Phạm vi Q3 vào pipeline (đề xuất, chờ duyệt).** Đưa vào
   validator (chặn ở CI) các luật áp cho **mọi** `en_word` Level 1:
   ≤ 22 token; đúng một dấu kết câu ở cuối câu; không dấu kết câu
   (. ! ?) ở giữa câu; không trùng câu giữa các bản ghi. Luật "câu
   viết mới ≤ 20 token" **không** thành luật toàn cục của validator
   (80 câu KEEP có câu đúng 22 token đã duyệt — §1.4); nó được khóa
   riêng cho 45 câu REPLACE qua file tham chiếu (45 câu mới đo thật
   đều ≤ 20 token, §1.4) và test §4 assert riêng trần 20 cho đúng tập
   45 đó.
7. **`death_year` của a1p10 — giữ 1849 (Paul chốt 13/12/2026).**
   `creator.death_year: 1849` giữ nguyên sau khi `creator.name` đổi
   thành "School of Katsushika Hokusai"; `anonymous` giữ `false`.
   Lý do: trường phái mang tên bậc thầy Katsushika Hokusai (mất
   1849); tác phẩm thuộc 18th–19th century theo Met; luật tác giả
   (3) của validator qua bằng năm này (1849 < 1926) và luật (4) CC0
   độc lập với nó. Đây là điểm OPEN-POINTS mục 11 — đã quyết, đóng.
8. **Mở rộng phạm vi story a1p10 (Paul chốt 13/12/2026, theo
   Opus).** Ngoài câu 1 ở §0.4, sửa thêm hai câu tiểu sử Hokusai còn
   lại trong story (câu 2 và câu 3 ở §0.4, đặc tả ở §2.2): sau khi
   đổi quy thuộc, hai câu đó đứng cạnh câu đã sửa sẽ thành nhận
   định lệch về chính tác phẩm nếu giữ nguyên. Ngoài ba câu đó,
   story a1p10 giữ nguyên văn; §3 đã cập nhật theo phạm vi này.

## §1 — Hiện trạng đo được (đo 13/12/2026 trên worktree `ui4-step9`)

### 1.1 Đối chiếu 45 câu REPLACE với manifest — KHỚP TOÀN BỘ, không điểm dừng

Đo bằng script: nạp `content/manifest.json` (125 bản ghi, tất cả
`level: 1`, tất cả đều có `text.en_word`) và `final-125.json`, so
`text.en_word` hiện tại với vế `old` của từng mục:

- **125/125 khớp tuyệt đối** (45 REPLACE + 80 KEEP) — **0 lệch**.
  Tức manifest hiện tại đúng là trạng thái "trước" mà bộ câu cuối giả
  định; thay 45 câu là phép thay thẳng, không có câu nào đã bị sửa
  trước, không có câu nào thiếu. **Không có điểm dừng ở mục này.**
- Hệ quả cho §4: test đối chiếu có mặt "trước" sạch — sau feat, 45
  câu phải bằng vế `final`, 80 câu phải còn bằng vế `old` (= `final`
  của KEEP).

### 1.2 a1p10 hiện tại (nguyên văn từ manifest)

- `creation_year`: **1700** (số nguyên).
- `creator`: `{"name": "Katsushika Hokusai", "anonymous": false,
  "death_year": 1849}`.
- `source`: institution `the_met`, record_id `57278`, object_url
  https://www.metmuseum.org/art/collection/search/57278 (khớp object
  Met ở hàng chờ).
- `text.en_word` hiện tại: "Hokusai changed his artist name more
  than thirty times during his long life." (= vế `old` của a1p10
  trong final-125; câu thay thuộc 45 REPLACE ở Phụ lục A).
- `text.en` (story, nguyên văn đầy đủ):

  > Two enemies are frozen face to face on a rocky slope: a splendid
  > pheasant above, and a snake coiled below. Who will move first?
  > The Japanese artist Hokusai loved catching nature at exactly
  > this tense moment, using only ink and colour on paper. Hokusai
  > changed his artist name more than thirty times during his long
  > life. He was still working in his late eighties, always trying
  > to draw animals and waves better than before. The male
  > pheasant's long, banded tail feathers were meant to impress
  > female pheasants, not snakes. Look at how the tail sweeps across
  > the whole picture in bands of green, gold and brown.

  Story dài **106 từ** (validator hiện yêu cầu story 40–150 từ —
  §1.4; câu thay ở §2.2 giữ nguyên độ dài ±vài từ, vẫn trong trần).
  Dòng cần sửa là câu thứ ba ("The Japanese artist Hokusai loved
  catching nature …").

### 1.3 Schema của `creation_year` — ÉP SỐ ở cả ba tầng (điểm §0.2)

- **Schema** (`content_pipeline/manifest.schema.json`):
  `creation_year` là `{"type": "integer"}`, nằm trong danh sách
  `required` cấp bản ghi; schema có `additionalProperties: false` ở
  cấp bản ghi (không thêm trường mới được nếu không sửa schema).
  Chuỗi và `null` đều **không** qua được schema hiện tại.
- **Validator** (`content_pipeline/validate_manifest.py`, 351 dòng):
  sau khi qua schema, validator làm số học trực tiếp
  `manifest["creation_year"] >= CUTOFF_YEAR` với
  `CUTOFF_YEAR = 1931` (năm tạo và năm xuất bản phải < 1931). Truyền
  chuỗi vào là lỗi kiểu ngay trong validator, không chỉ lỗi schema.
- **App** (`lib/services/asset_loader.dart`): `_requiredKeys` có
  `creation_year`; khi nạp, `_intField(raw, 'creation_year')` được
  gọi (dòng 112) — giá trị không phải `int` thì ném
  `FormatException` và bản ghi không nạp được. Giá trị **chỉ dùng để
  kiểm tra kiểu**: `PuzzleAsset` không mang theo `creationYear`, app
  không hiển thị năm này ở màn nào (grep `creationYear` trong `lib/`
  chỉ có loader). Đổi kiểu dữ liệu vì vậy không chạm UI — chỉ chạm
  loader + fixture test của loader (§7).

### 1.4 Checks nội dung hiện có trong pipeline + số đo Q3 hiện tại

Validator hiện kiểm (theo thứ tự trong file): (1) schema JSON
(Draft202012); (2) năm tạo/xuất bản < 1931; (3) tác giả đã mất trước
1926 trừ khi anonymous; (4) trạng thái quyền/CC0 theo institution;
(5) rủi ro quyền (người thật nhận diện được, trademark); (6) cạnh
ngắn ảnh ≥ 2048 px (trừ 4 ngoại lệ ghim); (7) maps phải có
sovereignty check; (8) **story `text.en` dài 40–150 từ**
(`TEXT_MIN_WORDS`/`TEXT_MAX_WORDS`); (9) masterpiece bắt buộc có
`en_word`. Cộng check liên bản ghi: trùng phash/sha256, luật
masterpiece (đúng vị trí 24 mỗi theme/level). **Chưa có bất kỳ check
nào về `en_word`** ngoài (9): không trần token, không luật dấu câu.
CI chạy validator ở job Static gates ("Validate content manifest
(when present)" trong `.github/workflows/ci.yml`); test Python của
validator ở `content_pipeline/tests/test_validate_manifest.py`
(38 test def tại thời điểm đo).

Định nghĩa token dùng trong contract này: **tách theo khoảng trắng**
(`split()`), cùng định nghĩa validator đang dùng cho story. Đã kiểm
chéo: trường `final_tokens`/`old_tokens` trong final-125.json khớp
`len(split())` ở **125/125** câu.

Số đo Q3 trên dữ kiện thật:

- Hiện tại có **14 câu `en_word` vượt 22 token**: landscapes_1_03
  (23), landscapes_1_04 (25), landscapes_1_07 (23), landscapes_1_08
  (25), space_1_02 (24), space_1_05 (26), space_1_09 (31 — dài nhất),
  maps_1_03 (24), maps_1_04 (27), maps_1_10 (25), maps_1_12 (23),
  maps_1_17 (26), maps_1_19 (29), maps_1_21 (29). **Cả 14 đều nằm
  trong tập 45 REPLACE** — sau khi thay, trần 22 toàn cục đạt được
  mà không đụng câu KEEP nào.
- Sau thay (theo final-125): **0/125 câu vượt 22 token**; 45 câu mới
  có max **20 token** (đúng luật câu viết mới ≤ 20); các câu KEEP dài
  nhất đúng 22 token (maps_1_01, space_1_24, landmarks_1_10).
- Dấu câu trên bộ cuối: **125/125 câu cuối** có đúng một dấu kết câu
  (. ! ?) đặt ở cuối câu, không dấu kết câu nào ở giữa câu, và
  **0 câu trùng nhau** (đã kiểm bằng script trên final-125). Tức cả
  ba luật Q3 dạng kiểm được đều **đạt ngay trên dữ kiện đích** —
  check mới khóa trạng thái này lại, không tạo việc sửa thêm.

## §2 — Đặc tả

### 2.1 Thay 45 câu `en_word`

Trong `content/manifest.json`: với đúng 45 image_id ở **Phụ lục A**,
thay `text.en_word` bằng câu ở cột "Câu mới" **nguyên văn từng ký
tự** (gồm dấu câu và chữ hoa). Không sửa bất kỳ trường nào khác của
45 bản ghi đó, không sửa 80 bản ghi KEEP ở bất kỳ trường nào. Câu
nào vướng kỹ thuật khi áp (ví dụ ký tự không khớp file tham chiếu)
thì **DỪNG, báo điều phối** — không tự ý sửa chữ (chỉ thị ở hàng
chờ).

### 2.2 Sửa a1p10 theo Met

Trong bản ghi `a1p10` của `content/manifest.json`:

- `creator.name`: "Katsushika Hokusai" → **"School of Katsushika
  Hokusai"**. `anonymous: false` giữ nguyên; `death_year: 1849`
  **giữ nguyên theo quyết định của Paul ở §0.7** (điểm OPEN-POINTS
  mục 11 — đã quyết: trường phái mang tên bậc thầy mất 1849;
  validator luật tác giả: 1849 < 1926, vẫn qua). Blast radius đo
  NGAY trong PR contract này: kết quả `grep -rn "creator\|\.name\b"`
  giới hạn trong `lib/` và `content_pipeline/` được dán nguyên văn
  vào §7 trước khi Paul duyệt, liệt kê từng nơi đọc `creator.name`
  và nơi đó có hiển thị ra UI hay không. Có màn hiển thị
  `creator.name` thì ghi vào §7 như thay đổi hiển thị có Met hậu
  thuẫn (không phải điểm dừng), và §6 kiểm máy phải chụp màn đó với
  chuỗi mới.
- `creation_year`: 1700 → chuỗi **"18th–19th century"** nguyên
  văn Met, theo đường (A) Paul đã chọn ở §0.2. Không phương án nào
  khác được áp.
- Story `text.en`: thay đúng ba câu (Paul duyệt ở §0.4; phạm vi mở
  rộng theo §0.8):
  1. "The Japanese artist Hokusai loved catching nature at exactly
     this tense moment, using only ink and colour on paper." → câu 1
     mới ở §0.4.
  2. "Hokusai changed his artist name more than thirty times during
     his long life." → câu 2 mới ở §0.4.
  3. "He was still working in his late eighties, always trying to
     draw animals and waves better than before." → câu 3 mới ở §0.4.
  Mọi câu khác của story giữ nguyên văn. Sau sửa story vẫn phải
  trong trần 40–150 từ của validator. Đếm `split()` trên story thật:
  story hiện tại 106 từ; ba câu thay cộng ròng +16 từ (câu 1:
  19 → 27 token, vì hai dấu "—" đứng riêng mỗi dấu là một token;
  câu 2: 13 → 20; câu 3: 18 → 19) → story sau sửa **122 từ**, đạt.
  Nếu Paul sửa chữ ở §0.4, số từ đo lại và ghi vào PR feat. Các câu
  thay phải khớp tuyệt đối theo codepoint với chữ Paul duyệt (dấu
  "—" là EM DASH U+2014); test §4 assert story chứa nguyên văn ba
  câu mới và không còn chứa ba câu cũ.
- `text.en_word` của a1p10 thay theo §2.1 (nằm trong 45 REPLACE).

### 2.3 Checks Q3 vào pipeline

**Vào validator** (`content_pipeline/validate_manifest.py` + schema
theo §0.2(A)) — check mới áp cho mọi bản ghi có
`text.en_word` (hiện 125/125 bản ghi đều có):

- **V1 — trần 22 token:** `len(en_word.split()) > 22` → error
  `words: en_word has N tokens, max 22 (Q3)`.
- **V2 — đúng một dấu kết câu, ở cuối:** câu phải kết thúc bằng đúng
  một trong `. ! ?` và không ký tự kết câu nào xuất hiện ở phần
  trước đó ("không chấm giữa câu") → error riêng cho từng dạng lỗi
  (thiếu dấu cuối / có dấu giữa câu).
- **V3 — không trùng câu:** cùng một `en_word` xuất hiện ở hai bản
  ghi khác nhau → error ở check liên bản ghi (đặt cạnh
  `check_duplicates` hiện có).
- **V4 — khóa câu cuối (theo §0.3):** `en_word` của mỗi bản ghi
  Level 1 phải khớp tuyệt đối với câu cuối trong file tham chiếu
  `content_pipeline/words_final_125.json` theo image_id; các trường
  hợp sau đều → error: (a) bản ghi Level 1 thiếu trong file tham
  chiếu; (b) file tham chiếu có image_id không còn trong manifest;
  (c) image_id có trong file tham chiếu nhưng bản ghi **không có**
  `text.en_word` hoặc `en_word` không phải string (chặn xóa câu lặng
  lẽ — luật (9) chỉ bắt masterpiece); (d) lệch dù một ký tự. (File
  tham chiếu chỉ khóa Level 1; bản ghi level khác — chưa tồn tại —
  không bị V4 chặn, nhưng vẫn chịu V1–V3.)
- **Định nghĩa token thống nhất:** V1 và test Dart §4 đếm token
  cùng một định nghĩa — Python `str.split()` (không đối số); Dart
  `s.trim().split(RegExp(r'\s+'))` (chuỗi rỗng = 0 token). Test §4
  phải có ít nhất một ca đối chiếu số token Dart với trường token
  trong file tham chiếu trên cả 125 câu.
- Theo §0.2(A): validator cộng nhánh kiểm chuỗi thế kỷ cho
  `creation_year` dạng string (danh sách đóng ở §0.2) + schema nới
  kiểu. Có pytest phủ (§4).

**Vào test Dart** (không vào validator): trần **20 token cho đúng
tập 45 REPLACE** (luật "câu viết mới" — khóa theo danh sách ID ghim
trong test, không suy từ dữ liệu) và toàn bộ bất biến đối chiếu
manifest ↔ file tham chiếu (§4). Lý do tách: validator không có
khái niệm "câu mới/cũ"; ép luật 20 vào validator sẽ làm đỏ 3 câu
KEEP 22 token đã duyệt.

**Không đổi:** trần story 40–150 từ, luật masterpiece phải có
`en_word`, mọi check hiện hữu khác.

## §3 — Ngoài phạm vi

- Không sửa UI, engine Words, màn chơi, golden nào (bước này là dữ
  liệu + pipeline thuần; §5).
- Không sửa 80 câu KEEP, không sửa story nào ngoài đúng ba câu của
  a1p10 ở §2.2, không sửa trường nào khác của a1p10 ngoài
  `creator.name`, `creation_year`, ba câu story đó và `en_word`
  (theo §2.1).
- Không đụng danh sách ghi nhận ở §9 (8 lệch năm, space_1_16,
  maps_1_17) — kể cả khi check mới tình cờ chạm tới chúng: V1–V4 chỉ
  kiểm `en_word` và dạng dữ liệu, không kiểm nội dung story.
- Không xử lý mode select, trần cache + evict (hai mục TÁCH từ
  WORDS-1 §0.5(b)/(c), vẫn nằm hàng đợi riêng).
- Không thêm level/theme/bản ghi mới; không đổi `reviewed_by`/
  `reviewed_on` của các bản ghi bị sửa **trừ khi** Opus yêu cầu ở
  vòng soát (mở ở OPEN-POINTS).

## §4 — Test viết trước (ID tiền tố W2- — theo §0.1)

Viết trước ở PR test, đỏ đúng thiết kế khi chưa có feat (manifest
chưa thay / validator chưa có check), xanh sau feat. Mỗi ca nêu
mutant nó phải bắt (lệ §12: tự làm mutant ở PR test/feat và ghi kết
quả vào PR).

**Test Dart mới** — `test/data/words_final_content_test.dart` (đọc
manifest thật `content/manifest.json` + file tham chiếu
`content_pipeline/words_final_125.json` bằng `dart:io`, theo tiền lệ
các test đọc manifest thật hiện có):

- **W2-T1-01 — Khóa 125 câu tuyệt đối.** Mọi bản ghi Level 1:
  `en_word` trong manifest **bằng từng ký tự** câu ghim trong file
  tham chiếu theo image_id; tập image_id hai phía bằng nhau. Cộng:
  sha256 của file tham chiếu (đọc byte thật) bằng hash ghim trong
  test — hash ghim lấy từ file final-125 gốc
  `a8891162836e0708c92a86a31c6d60d26b37063b1816d10cba0aba750628503f`;
  file trong repo phải là bản sao **nguyên byte** của file gốc (không
  định dạng lại, không đổi xuống dòng/BOM). Nếu không đạt được nguyên
  byte thì DỪNG và báo điều phối, không tự ghim hash khác (điểm
  OPEN-POINTS về hai hash đóng). *Mutant phải bắt:* sửa một ký tự
  trong `en_word` của manifest → đỏ; sửa một ký tự trong file tham
  chiếu → đỏ (hash); hoán đổi `en_word` của hai bản ghi → đỏ (so
  theo image_id).
- **W2-T1-02 — Trần token + dấu câu toàn bộ 125.** Đầu ca assert số
  bản ghi Level 1 duyệt qua == 125 (không cho vòng lặp rỗng). Mọi
  `en_word`: ≤ 22 token; kết thúc bằng đúng một dấu kết câu; không dấu
  kết câu ở giữa. Số token theo luật Q3 là số tách khoảng trắng (như
  validator Python, §2.3) và phải bằng `final_tokens` của bản ghi cùng
  image_id trong file tham chiếu. Thêm đối chiếu với tokenizer thật của
  engine Words (hàm tạo token mà Sentence/AnswerValidator dùng): assert
  1 ≤ số token engine ≤ số token tách khoảng trắng cho từng câu —
  tokenizer gộp mảnh dấu câu đứng riêng (ví dụ hai dấu "—" trong
  `maps_1_07`: split 18, engine 16) vào token trước nên được phép ít
  hơn, không bao giờ được nhiều hơn (bảo đảm số ô người chơi xếp ≤ 22).
  Không assert hai số bằng nhau. Trường `old_tokens` của file tham
  chiếu không dùng trong test (đếm không đồng nhất giữa các mục, ví dụ
  `maps_1_07` old_tokens=16 theo kiểu engine; file khóa hash, không
  sửa). *Mutant:* nối thêm một từ vào một câu KEEP cho thành 23
  token → đỏ; bỏ dấu chấm cuối một câu → đỏ; chèn ". " vào giữa một
  câu → đỏ; xóa toàn bộ bản ghi Level 1 khỏi bản manifest đọc vào →
  đỏ (assert 125); sửa tokenizer engine cho tách dấu câu thành token
  riêng (nhiều hơn số tách khoảng trắng) → đỏ.
- **W2-T1-03 — Trần 20 cho tập viết mới.** Đúng 45 image_id ở Phụ
  lục A (danh sách ghim trong test; assert danh sách dài 45, không
  trùng, và từng ID phải tìm thấy trong manifest — thiếu là đỏ, không
  bỏ qua): `en_word` ≤ 20 token (đếm như W2-T1-02). *Mutant:*
  thay một câu trong 45 bằng một câu 21 token (vẫn ≤ 22) → ca này
  đỏ trong khi W2-T1-02 vẫn xanh — chứng minh hai trần là hai luật
  riêng.
- **W2-T1-04 — a1p10 theo Met.** Bản ghi a1p10: `creator.name` ==
  "School of Katsushika Hokusai"; `creation_year` == chuỗi
  "18th–19th century" (§0.2(A)); story chứa nguyên văn ba câu mới
  đã duyệt ở §0.4 và **không còn** ba câu cũ (không còn chuỗi "The
  Japanese artist Hokusai", không còn "Hokusai changed his artist
  name", không còn câu bắt đầu "He was still working"); độ dài
  story trong 40–150 từ. *Mutant:* trả `creator.name` về
  "Katsushika Hokusai" → đỏ; trả `creation_year` về 1700 → đỏ; trả
  bất kỳ câu nào trong ba câu story về câu cũ → đỏ.
- **W2-T1-05 — Không alternates (khóa Q3(c)).** Không bản ghi Level 1
  nào có khóa `en_alt` (hoặc tên khóa manifest tương ứng
  asset.textEnAlt — xác nhận tên khóa thật ở PR test). Xanh ngay từ
  PR test theo thiết kế (manifest hiện không có `en_alt`). *Mutant:*
  thêm `en_alt` cho một bản ghi → đỏ.

**Test Python** — cộng vào
`content_pipeline/tests/test_validate_manifest.py` (khuôn test def
hiện có; cổng bước kiểm từng def theo ID như lệ S3-06). Hai luật
chống xanh rỗng cho mọi ca W2-T2-*: (1) ca "→ lỗi Vn" phải assert có
lỗi mang đúng mã/tiền tố "Vn" trong thông báo, không chỉ "có lỗi";
(2) manifest tối thiểu của các ca W2-T2-01..03 và 05 đi kèm file tham
chiếu tạm khớp từng bản ghi, để V4 không bắn lỗi ngoài ý muốn; ca
"→ qua" assert 0 error. Validator phải in mã V1–V4 trong thông báo
lỗi.

- **W2-T2-01** — manifest tối thiểu hợp lệ có `en_word` 23 token →
  validate báo lỗi V1; đúng 22 token → qua.
- **W2-T2-02** — `en_word` thiếu dấu kết câu / có dấu kết câu giữa
  câu / hai dấu kết câu → lỗi V2; một dấu ở cuối → qua.
- **W2-T2-03** — hai bản ghi dùng chung một `en_word` → lỗi V3.
- **W2-T2-04** — `en_word` lệch một ký tự so với file tham chiếu →
  lỗi V4; bản ghi Level 1 thiếu trong file tham chiếu → lỗi V4;
  image_id có trong file tham chiếu nhưng không có trong manifest →
  lỗi V4; khớp hoàn toàn → 0 error.
- **W2-T2-05** — `creation_year` = "18th–19th century" → qua
  schema + cutoff; chuỗi thế kỷ ngoài danh sách đóng (ví dụ
  "20th–21st century") → lỗi; `creation_year: null` → lỗi schema
  (đường (A) không cho phép null); thiếu hẳn trường → vẫn lỗi
  schema như hiện tại.

**Trạng thái đỏ kỳ vọng ở PR test:** W2-T1-01/03/04 đỏ (dữ liệu chưa
thay; nếu W2-T1-03 tình cờ xanh vì 45 câu cũ đều ≤ 20 token thì ghi
rõ vào PR test kèm mutant chứng minh), W2-T1-02 đỏ (14 câu hiện vượt
22 token — §1.4), W2-T1-05 xanh theo thiết kế (khóa giữ nguyên trạng
thái), toàn bộ W2-T2-* đỏ (check chưa tồn tại). Các test đã khóa khác phải xanh
nguyên — đặc biệt test loader: §0.2(A) đổi kiểu `creation_year`
thành int|string, fixture loader hiện dùng số nguyên vẫn hợp lệ,
không sửa test khóa nào.

## §5 — Golden và tests.lock

- **Không golden nào đổi** (không chạm UI/màn chơi). Golden có sẵn
  nào đổi byte ở PR feat thì DỪNG và báo issue #2 (lệ §8 WORDS-1).
- `harness/tests.lock` cộng dòng cho các file test mới/sửa:
  `test/data/words_final_content_test.dart`,
  `content_pipeline/tests/test_validate_manifest.py` (nếu lệ khóa
  áp cho file Python — đối chiếu tests.lock hiện hành ở PR test;
  file Python của pipeline đã từng được khóa ở các bước S3-06/S4),
  và file tham chiếu `content_pipeline/words_final_125.json` **nếu**
  cơ chế khóa của repo cho phép khóa file dữ liệu ngoài `test/` —
  nếu không, hash của nó sống trong W2-T1-01 (§0.3) là đủ và ghi rõ
  vào PR test. Điểm này chốt ở PR test, không mở ở contract.
- `content/manifest.json` **không** nằm trong tests.lock (lệ hiện
  hành: manifest là dữ liệu nội dung, cổng của nó là validator +
  W2-T1-01).

## §6 — Cổng máy thật / giả lập

Bước dữ liệu thuần — không cổng PERF/PSS, không đo frame. Cổng thay
thế (ghi kết quả vào PR feat):

- Validator chạy trên manifest sau sửa: **0 error** (lệnh CI dùng:
  `python3 content_pipeline/validate_manifest.py content/manifest.json`),
  và pytest của pipeline xanh toàn bộ.
- Giả lập (AVD chuẩn `paperfox_api30`): gỡ app cũ trước (cài sạch,
  không còn cache nội dung), cài bản build từ nhánh feat (ghi SHA
  build vào hồ sơ), mở Words mode ở 5 tranh mẫu — a1p10 + một câu
  REPLACE của mỗi theme còn lại (landscapes_1_18, space_1_09,
  maps_1_19, landmarks_1_13) — câu hiện trên màn khớp Phụ lục A, số ô
  token bằng cột Token, ghép xong không lỗi; mở story a1p10 ở màn hoàn
  thành, các câu đã sửa hiển thị đúng; mọi chỗ hiển thị tác giả/năm
  của a1p10 hiện "School of Katsushika Hokusai" và niên đại
  "18th–19th century" theo §0.2(A) (không hiện số 1700, không hiện
  chữ "null" hay chuỗi rỗng lạ). Chụp màn hình lưu hồ sơ kèm PR.
- Máy thật A23: **không phải cổng merge** của bước này (không đổi
  UI/hiệu năng); nghiệm thu nội dung trên A23 là cổng phát hành
  chung trước build tester kế tiếp, theo quyết định build của
  Paul/điều phối.

## §7 — Phạm vi file theo PR + CODEOWNERS

Paul là code owner duy nhất; từng PR cần lời duyệt của Paul trên
đúng head của nó. Không PR nào sửa `.github/CODEOWNERS`.

| PR | Đường chạm | Paul duyệt gì |
|---|---|---|
| Contract | `harness/contracts/WORDS-2.md` | Lời duyệt thống nhất ở đầu §0: §0.1–§0.8 (§0.2 đã gọt còn đường (A) — Paul chọn 13/12/2026; §0.4 ba câu story; §0.7 death_year; §0.8 mở rộng story). Bản duyệt không còn câu điều kiện hai nhánh ở bất kỳ đâu (§2, §4 W2-T1-04/W2-T2-05, §7) |
| Test | `test/data/words_final_content_test.dart` (mới), `content_pipeline/tests/test_validate_manifest.py` (cộng W2-T2-*), `content_pipeline/words_final_125.json` (mới — file tham chiếu §0.3), `harness/tests.lock` | Danh sách đỏ kỳ vọng §4; hash ghim của file tham chiếu; danh sách đóng chuỗi thế kỷ theo §0.2(A) |
| Feat | `content/manifest.json` (45 `en_word` + a1p10 theo §2), `content_pipeline/validate_manifest.py` (V1–V4 + nhánh §0.2), `content_pipeline/manifest.schema.json` (nới kiểu theo §0.2(A)), `lib/services/asset_loader.dart` (nới kiểm kiểu `creation_year` theo §0.2(A)), `tool/check_e_step.sh` nhánh WORDS-2 + `tool/evaluate.sh` một dòng, `harness/MUSE_STEPS.md`, `harness/progress.md` | Nội dung feat đúng contract; một dòng ci.yml WORDS-2 áp qua web UI trên nhánh feat |

- Ngoài bảng trên, feat **không** chạm: `lib/` khác (trừ loader
  theo §0.2(A) ở trên), `test/` đã khóa, golden, `content/` ngoài
  `content/manifest.json`, DAO/DB, engine.
- PR test lập bảng "Bề mặt tiêu thụ creation_year": grep
  `creation_year` và `creationYear` trên toàn `lib/` và `test/`, ghi
  mọi nơi đọc trường này theo file + dòng tại head của PR test. Bảng
  có 3 cột: (1) file:dòng; (2) loại bề mặt (parse / model / hiển thị /
  sắp xếp-lọc / test); (3) xử lý giá trị theo §0.2 đã chọn.
  **Ghi chú:** verdict phần 2 (tiếp) từng ghi nhãn hai nhánh lệch
  so với §0.2 của contract này; bản này đã ánh xạ lại theo §0.2 thật
  và gọt còn đường (A) đã chọn — xem dòng quyết định ở §0.2.
- Theo đường (A) đã chọn (giá trị có thể là String): mỗi dòng trong
  bảng phải ghi cách bề mặt xử lý giá trị String theo §0.2(A) — bề
  mặt parse/model phải chấp nhận String cho riêng khóa
  `creation_year` (String khác rỗng), không ép số gây
  `FormatException`; bề mặt hiển thị hoặc sắp xếp-lọc (nếu có) phải
  ghi rõ cách trình bày/so sánh chuỗi thế kỷ, không giả định giá
  trị là số. Feat không được thêm bề mặt mới đọc `creation_year`.
- Mỗi dòng hiển thị trong bảng có ít nhất một ca test đi qua bản ghi
  a1p10. Ca test có thể là test hiện có hoặc test thêm ở PR test,
  nhưng không sửa `test/` đã khóa. Ca test khẳng định chuỗi tác giả
  "School of Katsushika Hokusai" và phần năm đúng theo §0.2. Mutant
  bắt buộc ghi trong PR test: trả lại tác giả cũ của a1p10 → ca đỏ;
  ghi `creation_year` của a1p10 thành số 1700 thay cho chuỗi thế kỷ
  → ca đỏ.
- Mục này đã gọt theo hàng Contract: chỉ còn đường (A) đã chọn.

**Đo blast radius `creator.name` (theo §2.2/C5 — đo 13/12/2026 trên
worktree main `ui4-step9`; lệnh:
`grep -rn "creator\|\.name\b" lib/ content_pipeline/`) — nguyên
văn:**

```
lib/services/analytics_events.dart:23:  const AnalyticsEvent(this.name, this.parameters);
lib/services/analytics_service.dart:72:        _sink.logEvent(event.name, event.parameters).catchError((_) {}),
lib/services/asset_loader.dart:13:  'creator',
lib/services/asset_loader.dart:49:  final String creator;
lib/services/asset_loader.dart:63:    required this.creator,
lib/services/asset_loader.dart:113:    final creator = _objectField(raw, 'creator');
lib/services/asset_loader.dart:179:    final creatorName = _stringField(creator, 'name');
lib/services/asset_loader.dart:193:      creator: creatorName,
content_pipeline/CONTENT_PIPELINE.md:10:| Author died before 1926 | `creator.death_year` < 1926, unless `anonymous` |
content_pipeline/manifest.schema.json:7:    "image_id", "theme", "level", "title", "creator", "creation_year",
content_pipeline/manifest.schema.json:16:    "creator": {
content_pipeline/tests/test_validate_manifest.py:29:    "creator": {"name": "Vincent van Gogh", "anonymous": False, "death_year": 1890},
content_pipeline/tests/test_validate_manifest.py:96:        self.assertError(make(creator__death_year=1940), "death_year")
content_pipeline/tests/test_validate_manifest.py:99:        self.assertError(make(creator__death_year=_DELETE), "death_year")
content_pipeline/tests/test_validate_manifest.py:102:        m = make(creator__anonymous=True, creator__death_year=_DELETE)
content_pipeline/tests/test_validate_manifest.py:258:                path = f.name
content_pipeline/tests/test_validate_manifest.py:297:                path = f.name
content_pipeline/validate_manifest.py:119:    creator = manifest["creator"]
content_pipeline/validate_manifest.py:133:    if not creator["anonymous"]:
content_pipeline/validate_manifest.py:134:        death = creator.get("death_year")
content_pipeline/validate_manifest.py:136:            res.errors.append("creator: death_year required unless anonymous")
content_pipeline/validate_manifest.py:139:                f"creator: death_year {death} is not before {AUTHOR_DEATH_CUTOFF}"
```

**Liệt kê nơi đọc `creator.name` và hiển thị UI:**

- `lib/services/asset_loader.dart`: dòng 13 khai khóa bắt buộc
  `creator`; dòng 113 đọc object `creator`; dòng 179 đọc
  `creator.name` bằng `_stringField` → `creatorName`; dòng 193 gán
  vào trường model `PuzzleAsset.creator` (khai ở dòng 49/63). Đây là
  nơi đọc `creator.name` **duy nhất** trong `lib/`. Đối chiếu thêm
  `grep -rn "\.creator" lib/`: ngoài chính loader, **không** nơi nào
  tiêu thụ `PuzzleAsset.creator` — không màn nào hiển thị
  `creator.name` ra UI (các hit `.name` ở
  `analytics_events.dart`/`analytics_service.dart` là
  `AnalyticsEvent.name`, không liên quan).
- `content_pipeline/`: schema (dòng 16–…) định nghĩa object
  `creator`; validator dòng 119, 133–139 đọc `creator` để kiểm
  `anonymous`/`death_year` — không đọc `name` ngoài việc schema bắt
  buộc có mặt và là string; test validator dòng 29 là fixture.
- **Kết luận:** đổi `creator.name` của a1p10 là thay đổi dữ liệu
  thuần, **không** có bề mặt hiển thị nào thay đổi; vì vậy không phát
  sinh nghĩa vụ chụp màn bổ sung theo §2.2 (không có màn hiển thị
  `creator.name`). §6 vẫn kiểm mọi chỗ hiển thị tác giả/năm của a1p10
  như đã ghim.
- Lưu ý CODEOWNERS như lệ WORDS-1 §7: các đường `lib/**`,
  `content/**`, `content_pipeline/**` có thể không có chủ trong
  `.github/CODEOWNERS` hiện hành — lời duyệt của Paul trên PR là
  duyệt theo luồng đã chốt; đối chiếu CODEOWNERS thật ở PR contract
  và ghi lại, không tự thêm mục.

**Nhánh `check_e_step.sh WORDS-2`** (khuôn nhánh WORDS-1; feat cài
đúng định nghĩa này):

- File phải tồn tại: `harness/contracts/WORDS-2.md`,
  `test/data/words_final_content_test.dart`,
  `content_pipeline/words_final_125.json`.
- Mọi ID `W2-T1-01..04` có mặt trong file test Dart; mọi def
  `W2-T2-01..` (theo số ca §4 đã khóa ở PR test) có mặt trong
  `content_pipeline/tests/test_validate_manifest.py`.
- Không test bị skip trong các file test mới (grep `skip:`/`@Skip(`/
  `markTestSkipped(` như lệ).
- Chạy `python3 content_pipeline/validate_manifest.py content/manifest.json`
  phải 0 error; chạy pytest của `content_pipeline/tests/` phải xanh.
- `harness/tests.lock` có mục cho file test Dart mới.
- Xanh thì in đúng `check_e_step: OK for WORDS-2`.

## §8 — Điều kiện xong bước này

CI 5/5 trên PR feat và trên main sau merge; `check_e_step.sh
WORDS-2` OK; `verify_tests_lock` OK; **diff `test/` + `tests.lock`
giữa nhánh test và nhánh feat rỗng** (lệ chồng); validator 0 error
trên manifest cuối; cổng giả lập §6 đạt và ghi hồ sơ trong PR feat;
bước 9 trên main PASS; mục WORDS-2 ghi vào `harness/MUSE_STEPS.md`
kèm hàng đợi tiếp theo (UI-3.1 → RAMP-1, giữ nguyên thứ tự đã chốt ở
điều phối). Merge theo luồng tại thời điểm đó (ủy quyền tạm nếu còn
hiệu lực, không thì qua Claude như lệ gốc).

## §9 — Ghi nhận: danh sách KHÔNG đụng (giữ làm danh sách chờ kiểm)

Nguyên văn từ hàng chờ WORDS-2 (`queue-words-2.md` mục 4) — các mục
sau **chưa kiểm bảo tàng**, bước này không sửa, không kết luận:

- **8 lệch năm manifest–story chưa kiểm bảo tàng:** a1p2, a1p14,
  a1p18, a1p19, a1p21, landscapes_1_10, landscapes_1_23,
  landscapes_1_24.
- **Khẳng định trong story của space_1_16** — giữ nguyên, chờ kiểm.
- **Chi tiết 1622 trong story maps_1_17** — giữ nguyên, chờ kiểm.
  (Lưu ý phân biệt: `en_word` của maps_1_17 **có** thay theo §2.1 vì
  nằm trong 45 REPLACE đã duyệt — câu mới không chứa chi tiết 1622;
  mục ghi nhận này chỉ nói về **story** của maps_1_17, không phải
  `en_word`.)

## Phụ lục A — 45 câu thay (nguyên văn từ final-125.json)

Cột "Token" đếm theo `split()`; cả 45 câu đều ≤ 20 token (luật câu
viết mới, §0.6). Thứ tự theo theme rồi vị trí như final-125.json.

| # | image_id | Token | Câu mới (final) |
|---|---|---|---|
| 1 | `a1p2` | 14 | In a Paris horse market, a white horse rears up among the work horses. |
| 2 | `a1p3` | 19 | One duck throws its wings wide in the sunshine, while the rest of the flock dozes beside the water. |
| 3 | `a1p4` | 19 | A tall deerhound stands on a Highland rock like a statue, ears up, listening to something we cannot hear. |
| 4 | `a1p5` | 15 | Deep in a moonlit jungle, a lion is eating its dinner, hidden among giant leaves. |
| 5 | `a1p7` | 16 | A tiger sleeps on warm rock in the sun, coiled like a spring even in sleep. |
| 6 | `a1p9` | 15 | Two young herdsmen chat beside their cows while the evening sun turns everything to gold. |
| 7 | `a1p10` | 14 | A splendid pheasant and a coiled snake face each other on a rocky slope. |
| 8 | `a1p12` | 18 | A river of wool flows down a village path, and the shepherds try not to let it spill. |
| 9 | `a1p19` | 17 | A tabby cat has frozen mid-step, ears forward, eyes locked on a small frog in the grass. |
| 10 | `a1p20` | 18 | A tiger has dragged a wild horse to the ground, and the whole page shakes with the struggle. |
| 11 | `a1p22` | 13 | A dark hunting horse stands perfectly still while its groom waits beside it. |
| 12 | `landscapes_1_03` | 19 | A rainbow rises over the river after the rain, and cattle wander down to drink in the golden light. |
| 13 | `landscapes_1_04` | 18 | High green mountains lean over a calm river, and the whole valley seems to be holding its breath. |
| 14 | `landscapes_1_05` | 14 | A small lake mirrors the autumn trees, and blue mountains sleep in the distance. |
| 15 | `landscapes_1_06` | 17 | Snowy peaks rise over a still lake, and a village of tipis rests in the meadow below. |
| 16 | `landscapes_1_07` | 17 | Granite giants stand guard over a quiet river, their pale faces doubled in the still water below. |
| 17 | `landscapes_1_08` | 13 | A small wooden cross stands in a jungle valley, far below snowy peaks. |
| 18 | `landscapes_1_17` | 13 | A carriage rolls along a green avenue of chestnut trees beside the river. |
| 19 | `landscapes_1_18` | 11 | White and pink blossoms crowd the branches above a green field. |
| 20 | `landscapes_1_23` | 19 | Three haystacks stand like small houses in the evening field, and a flock of sheep drifts home past them. |
| 21 | `space_1_02` | 19 | Urania, the muse of astronomy, sits among the great sky-watchers of the past, surrounded by globes, quadrants and telescopes. |
| 22 | `space_1_05` | 18 | Here the southern stars wear figures from the Old Testament, and the great ship Argo becomes Noah's Ark. |
| 23 | `space_1_09` | 20 | The Earth stays still at the centre, the Sun circles the Earth, and all the other planets circle the Sun. |
| 24 | `space_1_11` | 14 | Twelve signs ride this wheel, and every one of them is painted by hand. |
| 25 | `space_1_16` | 14 | The great ship Argo sails across the lower part of the southern star chart. |
| 26 | `space_1_18` | 15 | Tiny figures stand at the bottom edge in the shadow of a solid celestial globe. |
| 27 | `space_1_25` | 15 | Around a dark, clouded Earth, the Moon's changing faces form a ring, crescent by crescent. |
| 28 | `maps_1_03` | 17 | Nobody in Europe yet knew where that coast ended, or whether it joined the great southern land. |
| 29 | `maps_1_04` | 17 | Tracks of exploring ships cross a vast ocean, with the coast of the Americas at the right. |
| 30 | `maps_1_10` | 15 | A great bite of water, the Zuiderzee, cuts into the middle of this single sheet. |
| 31 | `maps_1_12` | 16 | This island is drawn as the first Dutch sailors found it, fifty years out of date. |
| 32 | `maps_1_17` | 20 | California floats off the west coast as an island, an error copied from map to map for a hundred years. |
| 33 | `maps_1_19` | 19 | This chart follows the winding Strait of Magellan, where Sebald de Weert's fleet spent a freezing winter in 1599. |
| 34 | `maps_1_21` | 15 | On the little island at the harbour mouth stands a tower, heir to the Pharos. |
| 35 | `maps_1_24` | 12 | Two small round maps of the poles sit in the lower corners. |
| 36 | `landmarks_1_01` | 16 | Seen from above, the Colosseum becomes a perfect stone oval, its arena open to the sky. |
| 37 | `landmarks_1_02` | 17 | The pink Doge's Palace and the domed basilica face crowds drifting across the square in morning light. |
| 38 | `landmarks_1_05` | 17 | St Peter's Basilica rises as a pale ghost behind summer trees, its vast dome softening into mist. |
| 39 | `landmarks_1_11` | 13 | The rising sun turns the bare mountain slopes red beneath a snow-crowned peak. |
| 40 | `landmarks_1_12` | 14 | The white dome of the Taj Mahal glows through the trees from its garden. |
| 41 | `landmarks_1_13` | 15 | A single carved doorway stands inside the walls, its stone lintel alive with carved figures. |
| 42 | `landmarks_1_14` | 14 | A grey stone ribbon follows the mountain ridge, climbing and dipping with the land. |
| 43 | `landmarks_1_22` | 12 | Her torch lifts high above a harbour crowded with ships and flags. |
| 44 | `landmarks_1_23` | 13 | The Brooklyn Bridge is broken into bold patches of teal, gold and rose. |
| 45 | `landmarks_1_24` | 17 | The whole river bends at the lip of the Horseshoe Falls and pours itself into the mist. |
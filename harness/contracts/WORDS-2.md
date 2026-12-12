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
ở mọi chỗ dẫn chiếu): **"Paul duyệt §0.1–§0.6 của WORDS-2"** — từng
mục dưới đây; chưa có lời duyệt PR contract thì chưa mở PR test.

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
   ghi thẳng được** ở bất kỳ tầng nào hiện tại. Ba phương án:
   - **(A) — ĐỀ XUẤT: nới schema có kiểm soát để ghi nguyên văn Met.**
     `creation_year` thành `{"type": ["integer", "string"]}` (vẫn
     bắt buộc); validator: nếu là string thì chỉ chấp nhận dạng thế
     kỷ đã ghim (danh sách đóng — khởi đầu đúng một giá trị
     `"18th–19th century"`; thế kỷ kết thúc phải < 1931 theo cùng
     luật cutoff, kiểm bằng pytest); app loader: chấp nhận int hoặc
     string cho riêng trường này (giá trị vẫn chỉ để kiểm tra, không
     hiển thị — §1.3). Hệ quả: manifest mang đúng chữ của Met, không
     năm đoán; blast radius = schema + validator + loader + fixture
     test của loader (mục §7).
   - **(B) Cho phép `null`:** schema thành `["integer", "null"]`,
     a1p10 ghi `creation_year: null`; niên đại Met chỉ sống trong
     contract/PR này chứ không trong dữ liệu. Loader + validator nới
     tương tự (A). Nhược: dữ liệu mất thông tin Met đã cho; người đọc
     manifest không biết vì sao trống.
   - **(C) Giữ integer và chọn một năm — LOẠI.** Met chỉ cho khoảng
     thế kỷ; bất kỳ năm đơn nào cũng là năm đoán, trái chỉ thị của
     Paul ở hàng chờ ("không điền năm đoán"). Ghi lại để rõ là đã xét
     và loại, không phải phương án chờ chọn.
   Paul chọn (A) hay (B) trên PR contract này; chọn (A) thì danh sách
   chuỗi thế kỷ chấp nhận được khóa đúng một giá trị ở PR test.
3. **Cơ chế khóa 45 câu (đề xuất, chờ duyệt).** Chặt nhất khả thi
   trong pipeline hiện có — khóa hai lớp độc lập:
   - **Lớp dữ liệu (Python):** file tham chiếu ghim vào repo
     `content_pipeline/words_final_125.json` (bản sao nguyên văn của
     `final-125.json` tại thời điểm mở PR test — 125 mục: image_id +
     câu cuối); `validate_manifest.py` cộng check: mọi bản ghi Level
     1 có `en_word` phải **khớp tuyệt đối theo từng ký tự** với câu
     ghim của chính image_id đó (cả 125, không chỉ 45 — khóa luôn 80
     câu KEEP khỏi bị sửa lặng lẽ). CI đã chạy validator trên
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
4. **Câu story thay thế cho a1p10 (đề xuất chờ duyệt — §2.2).** Câu
   hiện tại trong story: "The Japanese artist Hokusai loved catching
   nature at exactly this tense moment, using only ink and colour on
   paper." — quy thuộc cá nhân Hokusai, lệch quy thuộc Met ("School
   of Katsushika Hokusai"). Câu thay **đề xuất** (giữ tối đa chữ cũ,
   chỉ sửa quy thuộc): "The school of Katsushika Hokusai — followers
   of the Japanese master — loved catching nature at exactly this
   tense moment, using only ink and colour on paper." **Đây là đề
   xuất của phòng, chưa phải chữ đã duyệt**; Paul duyệt hoặc sửa trên
   PR contract này. Lưu ý blast radius ghi ở §2.2: trong story còn
   hai câu tiểu sử Hokusai khác — ngoài phạm vi hàng chờ, ghi ở
   OPEN-POINTS để Opus/Paul thấy, contract này không tự sửa.
5. **Diễn giải quy tắc Q3 "mỗi câu một thứ tự đúng" (chờ Opus xác
   nhận khi soát).** Phòng diễn giải thành các bất biến kiểm được:
   (i) mỗi `en_word` là **duy nhất** trong toàn manifest (không hai
   tranh dùng cùng một câu — đo hiện tại: 0 trùng, §1.4); (ii) mỗi
   câu đứng đúng ở bản ghi của chính nó (đã khóa bởi cơ chế §0.3 —
   so theo image_id, câu bị hoán đổi giữa hai tranh là đỏ). Nếu Opus
   hiểu khác (ví dụ: ràng buộc thứ tự từ trong câu ghép), mục này mở
   lại ở vòng soát contract.
6. **Phạm vi Q3 vào pipeline (đề xuất, chờ duyệt).** Đưa vào
   validator (chặn ở CI) các luật áp cho **mọi** `en_word` Level 1:
   ≤ 22 token; đúng một dấu kết câu ở cuối câu; không dấu kết câu
   (. ! ?) ở giữa câu; không trùng câu giữa các bản ghi. Luật "câu
   viết mới ≤ 20 token" **không** thành luật toàn cục của validator
   (80 câu KEEP có câu đúng 22 token đã duyệt — §1.4); nó được khóa
   riêng cho 45 câu REPLACE qua file tham chiếu (45 câu mới đo thật
   đều ≤ 20 token, §1.4) và test §4 assert riêng trần 20 cho đúng tập
   45 đó.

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
  Hokusai"**. Giữ nguyên `anonymous: false`, `death_year: 1849`
  (validator luật tác giả: 1849 < 1926, vẫn qua). Blast radius phải
  kiểm ở PR feat: grep nơi tiêu thụ `creator.name` (loader chỉ đọc
  để kiểm tra object; completion/story hiển thị story chứ không hiển
  thị creator.name — kết luận kiểm lại bằng grep ở PR test, ghi vào
  PR; nếu có màn nào hiển thị creator.name thì đó là thay đổi hiển
  thị đã được Met hậu thuẫn, không phải điểm dừng).
- `creation_year`: 1700 → theo phán §0.2: phương án (A) ghi chuỗi
  **"18th–19th century"** nguyên văn Met; phương án (B) ghi `null`.
  Không phương án nào khác được áp.
- Story `text.en`: thay đúng một câu — câu "The Japanese artist
  Hokusai loved catching nature at exactly this tense moment, using
  only ink and colour on paper." → câu Paul duyệt ở §0.4 (bản đề
  xuất của phòng ghi ở §0.4). Mọi câu khác của story giữ nguyên văn.
  Sau sửa story vẫn phải trong trần 40–150 từ của validator (đề xuất
  hiện tại: 106 → ~110 từ, đạt).
- `text.en_word` của a1p10 thay theo §2.1 (nằm trong 45 REPLACE).

### 2.3 Checks Q3 vào pipeline

**Vào validator** (`content_pipeline/validate_manifest.py` + schema
nếu §0.2 chọn (A)/(B)) — check mới áp cho mọi bản ghi có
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
  Level 1 phải khớp tuyệt đối với file tham chiếu
  `content_pipeline/words_final_125.json` theo image_id; bản ghi
  Level 1 thiếu trong file tham chiếu, hoặc file tham chiếu có
  image_id không còn trong manifest → error. (File tham chiếu chỉ
  khóa Level 1; bản ghi level khác — chưa tồn tại — không bị V4
  chặn, nhưng vẫn chịu V1–V3.)
- Nếu §0.2 chọn (A): validator cộng nhánh kiểm chuỗi thế kỷ cho
  `creation_year` dạng string (danh sách đóng ở §0.2) + schema nới
  kiểu; chọn (B): schema nới `null` + validator bỏ qua cutoff khi
  `null`. Cả hai đều có pytest phủ (§4).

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
- Không sửa 80 câu KEEP, không sửa story nào ngoài đúng một câu của
  a1p10 ở §2.2, không sửa trường nào khác của a1p10 ngoài
  `creator.name`, `creation_year`, câu story đó và `en_word` (theo
  §2.1).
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
  `a8891162836e0708c92a86a31c6d60d26b37063b1816d10cba0aba750628503f`
  (nếu bản sao trong repo khác byte với bản gốc vì định dạng lại,
  hash ghim là của **bản trong repo**, tính ở PR test và ghi rõ hai
  hash trong PR — xem OPEN-POINTS). *Mutant phải bắt:* sửa một ký tự
  trong `en_word` của manifest → đỏ; sửa một ký tự trong file tham
  chiếu → đỏ (hash); hoán đổi `en_word` của hai bản ghi → đỏ (so
  theo image_id).
- **W2-T1-02 — Trần token + dấu câu toàn bộ 125.** Mọi `en_word`:
  ≤ 22 token; kết thúc bằng đúng một dấu kết câu; không dấu kết câu
  ở giữa. *Mutant:* nối thêm một từ vào một câu KEEP cho thành 23
  token → đỏ; bỏ dấu chấm cuối một câu → đỏ; chèn ". " vào giữa một
  câu → đỏ.
- **W2-T1-03 — Trần 20 cho tập viết mới.** Đúng 45 image_id ở Phụ
  lục A (danh sách ghim trong test): `en_word` ≤ 20 token. *Mutant:*
  thay một câu trong 45 bằng một câu 21 token (vẫn ≤ 22) → ca này
  đỏ trong khi W2-T1-02 vẫn xanh — chứng minh hai trần là hai luật
  riêng.
- **W2-T1-04 — a1p10 theo Met.** Bản ghi a1p10: `creator.name` ==
  "School of Katsushika Hokusai"; `creation_year` == giá trị §0.2 đã
  phán ((A): chuỗi "18th–19th century"; (B): null); story chứa câu
  đã duyệt ở §0.4 và **không còn** chuỗi "The Japanese artist
  Hokusai"; độ dài story trong 40–150 từ. *Mutant:* trả
  `creator.name` về "Katsushika Hokusai" → đỏ; trả `creation_year`
  về 1700 → đỏ.

**Test Python** — cộng vào
`content_pipeline/tests/test_validate_manifest.py` (khuôn test def
hiện có; cổng bước kiểm từng def theo ID như lệ S3-06):

- **W2-T2-01** — manifest tối thiểu hợp lệ có `en_word` 23 token →
  validate báo lỗi V1; đúng 22 token → qua.
- **W2-T2-02** — `en_word` thiếu dấu kết câu / có dấu kết câu giữa
  câu / hai dấu kết câu → lỗi V2; một dấu ở cuối → qua.
- **W2-T2-03** — hai bản ghi dùng chung một `en_word` → lỗi V3.
- **W2-T2-04** — `en_word` lệch một ký tự so với file tham chiếu →
  lỗi V4; bản ghi Level 1 thiếu trong file tham chiếu → lỗi V4.
- **W2-T2-05** — (chỉ khi §0.2 chọn (A)) `creation_year` =
  "18th–19th century" → qua schema + cutoff; chuỗi thế kỷ ngoài
  danh sách đóng (ví dụ "20th–21st century") → lỗi; (chọn (B)):
  `creation_year: null` → qua; thiếu hẳn trường → vẫn lỗi schema
  như hiện tại.

**Trạng thái đỏ kỳ vọng ở PR test:** W2-T1-01/03/04 đỏ (dữ liệu chưa
thay), W2-T1-02 đỏ (14 câu hiện vượt 22 token — §1.4), toàn bộ
W2-T2-* đỏ (check chưa tồn tại). Các test đã khóa khác phải xanh
nguyên — đặc biệt test loader: nếu §0.2 đổi kiểu `creation_year`,
fixture loader hiện dùng số nguyên vẫn hợp lệ, không sửa test khóa
nào.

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
- Giả lập (AVD chuẩn `paperfox_api30`): cài bản build từ nhánh feat,
  mở Words mode ở 5 tranh mẫu — a1p10 + một câu REPLACE của mỗi theme
  còn lại (landscapes_1_18, space_1_09, maps_1_19, landmarks_1_13) —
  câu hiện trên màn khớp Phụ lục A, ghép xong không lỗi; mở story
  a1p10 ở màn hoàn thành, câu đã sửa hiển thị đúng. Chụp màn hình
  lưu hồ sơ kèm PR.
- Máy thật A23: **không phải cổng merge** của bước này (không đổi
  UI/hiệu năng); nghiệm thu nội dung trên A23 là cổng phát hành
  chung trước build tester kế tiếp, theo quyết định build của
  Paul/điều phối.

## §7 — Phạm vi file theo PR + CODEOWNERS

Paul là code owner duy nhất; từng PR cần lời duyệt của Paul trên
đúng head của nó. Không PR nào sửa `.github/CODEOWNERS`.

| PR | Đường chạm | Paul duyệt gì |
|---|---|---|
| Contract | `harness/contracts/WORDS-2.md` | Lời duyệt thống nhất ở đầu §0: §0.1–§0.6 (gồm chọn (A)/(B) ở §0.2 và câu story ở §0.4) |
| Test | `test/data/words_final_content_test.dart` (mới), `content_pipeline/tests/test_validate_manifest.py` (cộng W2-T2-*), `content_pipeline/words_final_125.json` (mới — file tham chiếu §0.3), `harness/tests.lock` | Danh sách đỏ kỳ vọng §4; hash ghim của file tham chiếu; danh sách đóng chuỗi thế kỷ nếu chọn (A) |
| Feat | `content/manifest.json` (45 `en_word` + a1p10 theo §2), `content_pipeline/validate_manifest.py` (V1–V4 + nhánh §0.2), `content_pipeline/manifest.schema.json` (chỉ khi §0.2 chọn (A)/(B)), `lib/services/asset_loader.dart` (chỉ khi §0.2 chọn (A)/(B) — nới kiểm kiểu `creation_year`), `tool/check_e_step.sh` nhánh WORDS-2 + `tool/evaluate.sh` một dòng, `harness/MUSE_STEPS.md`, `harness/progress.md` | Nội dung feat đúng contract; một dòng ci.yml WORDS-2 áp qua web UI trên nhánh feat |

- Ngoài bảng trên, feat **không** chạm: `lib/` khác (trừ loader có
  điều kiện ở trên), `test/` đã khóa, golden, `content/` ngoài
  `content/manifest.json`, DAO/DB, engine.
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
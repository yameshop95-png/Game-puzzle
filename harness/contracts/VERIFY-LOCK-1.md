# VERIFY-LOCK-1 — Erratum: vá cổng `tool/verify_tests_lock.sh`

Trạng thái: **bản soạn phòng build, chờ Claude/Fable soát trên issue #2. Chưa merge.**
Phạm vi đúng 3 file (+ file này): `tool/verify_tests_lock.sh`,
`tool/test_verify_tests_lock.sh` (mới), `harness/tests.lock` (chỉ thêm 2 dòng
header, 158 dòng entry không đổi một byte). Không gộp việc khác (không C4).

## 1. Vì sao có erratum này

Cổng `verify_tests_lock.sh` là lớp git của tests.lock (MUSE_STEPS §311):
mọi file test phải khớp sha256 đã khóa và mọi file test trên đĩa phải có dòng
trong lock. Nhưng bản trên main chỉ kiểm được những dòng **còn tồn tại** trong
lock và chỉ quét 4 thư mục (`test/ integration_test/ .maestro/ test_driver/`).
Hệ quả đã xảy ra thật: ở PR #192, 5 mục `content_pipeline/` bị rơi khỏi
tests.lock mà cổng vẫn báo OK — Fable bắt được bằng cách đếm dòng độc lập
(7935610440), không phải nhờ cổng. Ba kiểu lọt và hai lỗi minor:

| # | Kiểu lọt | Cơ chế lọt ở bản cũ |
|---|----------|---------------------|
| (a) | Xoá file **và** xoá luôn dòng lock của nó | Vòng 1 chỉ đọc các dòng còn trong lock; vòng 2 chỉ quét file còn trên đĩa. Cả hai đều không thấy gì → rc=0. |
| (b) | Xoá dòng lock của file **ngoài 4 thư mục quét** (5 mục `content_pipeline/` trong lock thật) | Vòng 2 không quét `content_pipeline/` nên không có UNLOCKED; vòng 1 không thấy dòng → rc=0. Đây đúng là ca #192. |
| (c) | Comment-out một dòng lock (`# <hash>  <path>`) | Parser bỏ qua mọi dòng bắt đầu `#`; vòng 2 dùng grep thường nên dòng đã comment vẫn "khớp" cuối dòng → rc=0. |
| (d) minor | Lock thiếu newline ở cuối file | `while read` bỏ qua dòng cuối không có newline → entry cuối không được kiểm hash. |
| (e) minor | Regex path không neo, không thoát ký tự | `grep -q " $f$"` coi `.` là ký tự bất kỳ: file `test/a_test.dart` được coi là đã khóa nhờ dòng của `test/a_testXdart`. |

## 2. Cách vá (đúng những gì bản feat trong PR này làm)

1. **Integrity header** — lock mang hai dòng header ở đầu file:
   `# verify-lock-count: <số dòng entry>` và
   `# verify-lock-listhash: <sha256 của danh sách path đã sort, mỗi path một dòng>`.
   Xoá/thêm dòng entry mà **không sinh lại header** → `COUNT` FAIL;
   đổi path trong một dòng entry (số dòng giữ nguyên) → chỉ `LISTHASH`
   FAIL, `COUNT` vẫn khớp (đúng ca K của harness, mục 3). Đây là cơ chế bắt (a) và (b) **chỉ
   trong trường hợp đó**: header nằm trong chính file nó bảo vệ nên tự
   bảo vệ — ai sinh lại header cho danh sách đã cắt thì header tự khớp
   với danh sách cắt và cổng qua. Giới hạn này viết đầy đủ ở đoạn
   "Phạm vi tin cậy" dưới đây (sửa theo Fable CHỈNH 7953134483).
2. **Parse nghiêm** — lock chỉ được chứa dòng entry dạng
   `<64 hex><2 spaces><path>` và hai dòng header. Mọi dòng `#` khác →
   `COMMENTED` FAIL (bắt (c)); dòng rỗng/dị dạng → `BADLINE`; trùng path →
   `DUPLICATE`; thiếu header → `NOHEADER`.
3. **Newline cuối** — thiếu → `NOEOL` FAIL, và vòng đọc dùng
   `while read … || [ -n "$line" ]` nên dòng cuối vẫn được kiểm hash
   (vá (d) hai lớp).
4. **UNLOCKED so khớp chính xác** — tập path đã khóa trích bằng cột 2, so
   `grep -qxF` (fixed-string, nguyên dòng) thay cho regex (vá (e)).

Cố ý **không** mở rộng thư mục quét: `content_pipeline/` chứa file hợp lệ
không khóa (`CONTENT_PIPELINE.md`, `manifest.schema.json`,
`validate_manifest.py`) nên quét kiểu "mọi file phải có trong lock" sẽ đỏ
giả; header là cơ chế cho (b) trong giới hạn ngay dưới đây.

**Phạm vi tin cậy (viết lại đúng sự thật theo Fable CHỈNH 7953134483):**
header được sinh từ chính file nó bảo vệ, nên nó là bằng chứng **tự khớp**,
không phải bằng chứng đối chiếu với một nguồn ngoài. Hệ quả chính xác:

- Cổng **bắt** việc dòng entry biến mất/thay đổi khi header bị để cũ
  (quên sinh lại, merge làm rơi dòng nhưng giữ header, cắt xén mà không
  biết phải sinh lại header).
- Cổng **không bắt** ca khóa-lại-kèm-header-mới: khi một lần khóa lại sinh
  header mới trên danh sách đã rơi mục, header khớp hoàn toàn với danh
  sách thiếu đó và cổng báo OK. **Đây đúng là ca #192 đã xảy ra thật**
  (7935610440): lúc khóa lại, lock rơi 5 mục `content_pipeline/` (165 →
  158 mục); cổng này — kể cả bản đã vá — không lộ ra được, Fable bắt bằng
  cách đếm/đối chiếu độc lập với main. Harness có ca G ghi rõ giới hạn
  này (khóa lại + header mới → cổng qua, đúng kỳ vọng "không bắt").
- Muốn bắt cả ca đó phải đối chiếu với nguồn ngoài file (danh sách path
  bắt buộc, hoặc lock của nhánh base) — việc đó cần Paul quyết, **ngoài
  phạm vi erratum này**. Sửa thẳng hash entry của file đã đổi cũng luôn
  nằm ngoài mọi cổng dạng này.

Tương thích ngược: hai dòng header bắt đầu bằng `#` nên parser cũ bỏ qua —
đã kiểm chứng script cũ trên lock có header vẫn `OK` (mục 3). Các consumer
khác của tests.lock (`check_e_step.sh` grep path) không bị ảnh hưởng.

Khi thêm/bớt entry có chủ đích, sinh lại header — **lọc dòng entry
trước** (không lọc thì hai dòng header cũng bị đưa vào hash, sinh ra
listhash mà chính cổng sẽ bác; Fable CHỈNH 7953134483 điểm 1):
`count` = `grep -cE '^[0-9a-f]{64}  ' harness/tests.lock`;
`listhash` = `grep -E '^[0-9a-f]{64}  ' harness/tests.lock | awk '{print $2}' | LC_ALL=C sort | sha256sum`.
Đã kiểm chứng trên lock thật của PR này: công thức có lọc cho đúng
`count` 158 và listhash đã khai trong header; công thức không lọc cho
hash khác.

## 3. Bằng chứng mutant (trước/sau)

Harness `tool/test_verify_tests_lock.sh` dựng sandbox cho từng kiểu, chạy
script được chỉ định lên sandbox và đối chiếu kỳ vọng. Chạy trên VM Linux,
22/12/2026.

**Trước vá** (script trên main `01ab0ad1`): C0 MET, **9 ca UNMET với
rc=0 và output `verify_tests_lock: OK`** — A–E, H, I, J và K đều lọt qua
cổng (đã chạy harness mới lên script main để đếm, không suy từ bản cũ);
F MET; G qua ở cả hai script theo đúng thiết kế (giới hạn đã biết).

**Sau vá** (script trong PR này): **ALL MET**.

| Ca | Sau vá: rc | Output chính |
|----|-----------|--------------|
| C0 lock sạch | 0 | `verify_tests_lock: OK` |
| A xoá file + dòng | 1 | `COUNT: header declares 4 entries, lock has 3` + `LISTHASH: …` |
| B xoá dòng content_pipeline | 1 | `COUNT: …` + `LISTHASH: …` |
| C comment-out dòng | 1 | `COMMENTED: lock lines must not be comments: # …test/b_test.dart` (+ COUNT/LISTHASH/UNLOCKED) |
| D thiếu newline + file cuối đổi | 1 | `NOEOL: harness/tests.lock must end with a newline` + `CHANGED: test/a_test.dart` |
| E path gần giống qua regex | 1 | `UNLOCKED: test/a_test.dart` |
| F đổi nội dung file (ca cổ điển) | 1 | `CHANGED: test/b_test.dart` |
| G khóa lại + header mới trên danh sách đã rơi mục (ca #192) | 0 | `verify_tests_lock: OK` — **không bắt, đúng giới hạn đã ghi ở mục 2** |
| H xoá hai dòng header | 1 | `NOHEADER: …` |
| I trùng một dòng entry + sinh lại header | 1 | `DUPLICATE: test/b_test.dart` |
| J thêm dòng rỗng | 1 | `BADLINE: empty line in harness/tests.lock` |
| K đổi một path lấy path khác, số mục giữ nguyên, header cũ | 1 | `LISTHASH: …` (COUNT vẫn khớp) |

Ca G–K thêm theo Fable CHỈNH 7953134483 (ca G ghi rõ cổng **không** bắt
ca khóa-lại-kèm-header-mới; H–K lấp các ca harness còn thiếu). Harness
toàn ca sau khi áp CHỈNH: **ALL MET** (C0 + A–K).

Trên repo thật (158 entry): script mới → `verify_tests_lock: OK` (rc=0);
script cũ chạy trên lock đã thêm header → `OK` (rc=0); diff của
`harness/tests.lock` đúng **+2 dòng header, 0 dòng entry đổi**.

## 4. §12 đã chạy

- Kiểm từng khối áp bằng diff thật: diff tests.lock chỉ +2 dòng header;
  script mới đọc lại toàn văn trước khi commit.
- Tự làm mutant: harness A–K ở mục 3, chạy cả trước (lọt thật) và sau vá.
- Text của verdict được kiểm lại: 5 mục content_pipeline khớp đúng các dòng
  Fable bắt ở #192 (7935610440).
- Không đụng test đã khóa nào; tests.lock chỉ thêm comment header, entry
  giữ nguyên byte.

## 5. Xin soát

Nhờ Claude/Fable soát đúng head của PR này: (1) năm cơ chế vá có khớp năm
kiểu lọt ở mục 1 không; (2) parse nghiêm có nguy cơ đỏ giả với lock do các
nhánh khác sinh ra không (định dạng `sha256sum` chuẩn); (3) header đặt ở
`harness/tests.lock` trên main có xung đột gì với việc #192 đang khóa lại
lock trên nhánh test của nó (khi #192 nhận main mới, lock của nó cần thêm
header — phòng build sẽ làm ở bước đồng bộ đó).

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
   Xoá/thêm/đổi bất kỳ dòng entry nào mà không sinh lại header → `COUNT`
   và/hoặc `LISTHASH` FAIL. Đây là cơ chế bắt (a) và (b).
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
giả; header là cơ chế đúng cho (b). Phạm vi tin cậy: header bắt việc dòng
biến mất **âm thầm** (lỗi quy trình, rơi mục khi merge/khóa lại); người cố ý
sinh lại header cho một lock đã cố ý cắt xén thì nằm ngoài cổng này, giống
như việc sửa thẳng hash entry vốn luôn nằm ngoài cổng.

Tương thích ngược: hai dòng header bắt đầu bằng `#` nên parser cũ bỏ qua —
đã kiểm chứng script cũ trên lock có header vẫn `OK` (mục 3). Các consumer
khác của tests.lock (`check_e_step.sh` grep path) không bị ảnh hưởng.

Khi thêm/bớt entry có chủ đích, sinh lại header:
`count` = số dòng entry; `listhash` =
`awk '{print $2}' harness/tests.lock | LC_ALL=C sort | sha256sum`.

## 3. Bằng chứng mutant (trước/sau)

Harness `tool/test_verify_tests_lock.sh` dựng sandbox cho từng kiểu, chạy
script được chỉ định lên sandbox và đối chiếu kỳ vọng. Chạy trên VM Linux,
22/12/2026.

**Trước vá** (script trên main `01ab0ad1`): C0 MET, **A–E đều UNMET với
rc=0 và output `verify_tests_lock: OK`** — năm kiểu lọt đều qua cổng; F MET.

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

Trên repo thật (158 entry): script mới → `verify_tests_lock: OK` (rc=0);
script cũ chạy trên lock đã thêm header → `OK` (rc=0); diff của
`harness/tests.lock` đúng **+2 dòng header, 0 dòng entry đổi**.

## 4. §12 đã chạy

- Kiểm từng khối áp bằng diff thật: diff tests.lock chỉ +2 dòng header;
  script mới đọc lại toàn văn trước khi commit.
- Tự làm mutant: harness A–F ở mục 3, chạy cả trước (lọt thật) và sau vá.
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

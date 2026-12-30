# ERRATUM LỌC CỔNG `tool/check_e_step.sh` — CHO PHÉP ĐÚNG CÁC PATH PACKS CỦA 7 VỊ TRÍ THAY TRANH LEVEL 1

**Trạng thái:** văn bản erratum soạn ở bước 1 của kế hoạch thay tranh panorama Level 1 (PR #213), theo đường đã chốt ở mục 4 điểm 3 của `KE-HOACH-THAY-TRANH-V9.md` và việc đã gán ở bước 0 của mục 7 trong cùng kế hoạch. File này đính kèm PR #213 để soát và để Paul đăng §0 cho phần văn bản này trong phạm vi §0 của PR đó. Việc áp khối Cũ→Mới dưới đây vào `tool/check_e_step.sh` trên repo thi công ở **PR feat dữ liệu (bước 3 của kế hoạch)** — PR đầu tiên chạm `content/packs` — trong cùng PR đó. Đây là văn bản erratum, chưa phải §0. Sửa theo nit 9 của verdict soát PR #213 `8225320513`: chú thích tiếng Anh trong khối Mới dưới đây dẫn kế hoạch thay tranh theo dạng cũ "plan section 4.3" — sửa thành "plan section 4, item 3" (điểm chứa việc này trong kế hoạch là mục 4 điểm 3). Chú thích ở khối Cũ ghi "MENU-1 §4.3 item 9" là dẫn mục của contract MENU-1 trong mã cổng gốc, chép nguyên văn — KHÔNG đổi.

**Vấn đề:** nhánh SAVE-1 của cổng `tool/check_e_step.sh` cấm mọi path thuộc `content/` trong diff của nhánh, chỉ trừ hai ngoại lệ đã có (`.maestro/store_fake_purchase.yaml` của MENU-1 và `content/manifest.json` của CROP-1 §6). Đợt thay tranh chạm **15 file trong `content/packs`** (14 file webp `play.webp`/`thumb.webp` của 7 vị trí + `content/packs/SHA256SUMS`), nên cổng sẽ báo FAIL ở nhánh SAVE-1 nếu không có erratum này. Phương án tách phần packs thành PR riêng đã bị bác ở mục 4 điểm 3 của kế hoạch: PR đó vẫn chạm `content/packs` và vẫn FAIL ở cùng nhánh cổng.

**Cơ sở đối chiếu:** mã cổng thật trên main `82c553019cea6092aa948570875c3f83c22c8a20` — khối Cũ dưới đây chép đoạn lọc của nhánh SAVE-1 (chép nguyên văn, chỉ lược một từ trong dòng chú thích đầu của khối — chỗ lược đánh dấu bằng "…" ngay trong khối, theo mẫu erratum) (dòng `sv_bad`, dòng 2487 trên main đó, cùng khối chú thích hai ngoại lệ ngay trên nó).

## Khối Cũ→Mới

**Cũ** (trên main `82c5530`, nhánh SAVE-1 của `tool/check_e_step.sh`; khối chép nguyên văn, chỉ lược một từ ở dòng chú thích đầu, đánh dấu "…"):

```sh
    # Erratum (MENU-1 §4.3 item 9, … ruling P1):
    # .maestro/store_fake_purchase.yaml alone is
    # allowed through — the fake-store purchase
    # flow the MENU-1 store work drives; every
    # other .maestro/ path stays forbidden.
    # Erratum (CROP-1 §6): content/manifest.json
    # alone is allowed through — the data PR that
    # writes jigsaw_framing/focal for the 71
    # focal_crop paintings from the locked table;
    # every other content/ path stays forbidden.
    sv_bad=$(printf '%s\n' "$sv_diff" | grep -E "^(lib/engine/|content/|config/|\.maestro/|\.github/CODEOWNERS|harness/ux_rubric\.md|harness/thresholds\.yaml)" | grep -vE "^(\.maestro/store_fake_purchase\.yaml|content/manifest\.json)$" || true)
```

**Mới:** giữ nguyên khối chú thích và dòng lọc hiện hành, thêm khối chú thích của erratum này và mở rộng đúng danh sách cho qua của cùng dòng `grep -vE`:

```sh
    # Erratum (MENU-1 §4.3 item 9, … ruling P1):
    # .maestro/store_fake_purchase.yaml alone is
    # allowed through — the fake-store purchase
    # flow the MENU-1 store work drives; every
    # other .maestro/ path stays forbidden.
    # Erratum (CROP-1 §6): content/manifest.json
    # alone is allowed through — the data PR that
    # writes jigsaw_framing/focal for the 71
    # focal_crop paintings from the locked table;
    # every other content/ path stays forbidden.
    # Erratum (Level 1 painting swap, plan section
    # 4, item 3): content/packs/SHA256SUMS and the
    # play/thumb webp files of exactly the 7
    # swapped or reprocessed paintings are allowed
    # through — the data PR that replaces those
    # paintings and their pinned hashes; every
    # other content/ path stays forbidden.
    sv_bad=$(printf '%s\n' "$sv_diff" | grep -E "^(lib/engine/|content/|config/|\.maestro/|\.github/CODEOWNERS|harness/ux_rubric\.md|harness/thresholds\.yaml)" | grep -vE "^(\.maestro/store_fake_purchase\.yaml|content/manifest\.json|content/packs/SHA256SUMS|content/packs/(landmarks/1/(landmarks_1_08|landmarks_1_24|landmarks_1_23)|animals/1/(a1p2|a1p23)|landscapes/1/landscapes_1_08|space/1/space_1_02)/(play|thumb)\.webp)$" || true)
```

## Phạm vi của ngoại lệ mới — đúng 15 path, không hơn

- `content/packs/SHA256SUMS` (1 file).
- `content/packs/landmarks/1/landmarks_1_08/play.webp` và `thumb.webp`; `content/packs/landmarks/1/landmarks_1_24/play.webp` và `thumb.webp`; `content/packs/landmarks/1/landmarks_1_23/play.webp` và `thumb.webp` (3 vị trí thay ở theme landmarks).
- `content/packs/animals/1/a1p2/play.webp` và `thumb.webp` (vị trí thay ở theme animals); `content/packs/animals/1/a1p23/play.webp` và `thumb.webp` (vị trí xử lý lại ở theme animals).
- `content/packs/landscapes/1/landscapes_1_08/play.webp` và `thumb.webp` (vị trí thay ở theme landscapes).
- `content/packs/space/1/space_1_02/play.webp` và `thumb.webp` (vị trí xử lý lại ở theme space).

Mọi path `content/` khác vẫn bị cổng chặn như hiện hành. Tổng record vẫn 125, tổng file webp trong `content/packs` vẫn 250, tập path của game không đổi — đợt thay chỉ đổi nội dung và hash của đúng 15 file trên. Mẫu `grep -vE` neo cả hai đầu (`^…$`) và liệt kê đích danh từng thư mục tranh, nên một path packs của bất kỳ tranh nào khác vẫn FAIL.

## Kiểm chứng khi thi công (ở PR feat dữ liệu, bước 3)

1. Áp khối Mới vào `tool/check_e_step.sh`, chạy cổng tại máy trên nhánh feat: bước SAVE-1 phải xanh với diff chứa đúng 15 file packs trên.
2. Ca âm: thêm thử một path `content/` ngoài danh sách 15 path (ví dụ một file webp của tranh không thuộc 7 vị trí) vào diff — cổng phải FAIL với đúng thông điệp "branch diff touches a path contract SAVE-1 §8 forbids"; bỏ path thử ra sau khi kiểm.
3. Hai ngoại lệ cũ (`.maestro/store_fake_purchase.yaml`, `content/manifest.json`) giữ nguyên hành vi.

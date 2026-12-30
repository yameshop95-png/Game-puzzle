# 5 ẢNH CUỐI TRÌNH PAUL — TRƯỚC KHI KHÓA ĐẶC TẢ (quyết K5, 24/12/2026 — qua chat, chưa phải §0)

> **Ghi chú hết hiệu lực (cập nhật 29/12/2026):** bảng này là bản lịch sử — bộ ảnh trình Paul ngày 24/12/2026. Hàng 4 (Brooklyn Bridge cũ, 5031×3354) **ĐÃ HẾT HIỆU LỰC**: `landmarks_1_23` đã thay bằng "Bird's-Eye View of the Great New York and Brooklyn Bridge, and Grand Display of Fireworks on Opening Night...May 24, 1883", The Metropolitan Museum of Art (Object Number 54.90.709; trang record của The Met ghi "Public Domain" — căn cứ CC0 là chính sách Open Access của The Met) theo quyết của Paul 29/12/2026 (qua chat, chưa phải §0; ghi nhận `8170011484`); bản thay Currier & Ives (ghi nhận `8118234023`) cũng đã hết hiệu lực. Tỉ lệ a1p23 ở hàng 3 (1,4665) là số tại thời điểm trình — **đặc tả khóa D3 chốt 3332×2270 (1,4678)** (ghi nhận `8167684677`).

> **Ghi chú xoá ảnh khỏi PR (30/12/2026):** theo quyết BỎ bộ ảnh V6 của điều phối (`8213053981` trên issue #2; Paul ủy quyền cho James điều phối quyết tại `8213010958`; quyết của điều phối, không phải §0), 6 file ảnh của bộ này (5 ảnh kê trong bảng dưới + contact sheet `00-contact-sheet-5-anh-cuoi.jpg`) đã XOÁ khỏi PR #213. **Bảng này GIỮ NGUYÊN trong PR** theo điều kiện 2 của quyết, làm hồ sơ trình và hồ sơ đo. Bản lưu đầy đủ của bộ ảnh (cả 6 ảnh khớp từng byte với bản đã xoá khỏi PR — đã đối chiếu blob SHA từng file trên nhánh) cất ở thư mục `ban-luu-v6-anh-cuoi-2026-12-24/` trong kho làm việc của phòng ngoài repo (đường dẫn đầy đủ đã ghi ở tổng kết `8213941951` trên issue #2) — đó là căn cứ đo của các số trong bảng này. Riêng tọa độ cắt của tranh Harmonia (`space_1_02`) KHÔNG nằm ở bảng này: tọa độ (171, 40) trên ảnh trình v6 ghi ở bảng trình V7 (hàng 5) và ở kế hoạch thay tranh (đoạn cập nhật 24/12/2026 tại mục 5.2).

Chuẩn bị 24/12/2026 theo quyết K5 của Paul: gửi lại **năm ảnh cuối** để Paul xem trước khi khóa đặc tả cắt. Trạng thái: **chờ Paul xem và phán** — chưa khóa đặc tả, chưa phải §0.

| # | File | Nội dung | Kích thước | Tỉ lệ |
|---|---|---|---|---|
| 1 | `01-landmarks_1_24-olinda-150.jpg` | View of Olinda (tranh thay, masterpiece) — cắt sản xuất về 1,50 | 6372×4248 | 1,5000 |
| 2 | `02-landscapes_1_08-sierra-nevada-150.jpg` | Among the Sierra Nevada (tranh thay) — cắt sản xuất về 1,50 | 9447×6298 | 1,5000 |
| 3 | `03-a1p23-noahs-ark-file-goc-met.jpg` | Noah's Ark (a1p23) — **LẤY LẠI từ file gốc Met DT4929, trọn phần hình trong khung viền, KHÔNG cắt về 1,50** (quyết K1 — qua chat, chưa phải §0) | 3332×2272 | 1,4665 |
| 4 | `04-landmarks_1_23-brooklyn-bridge-150.jpg` | Brooklyn Bridge — cắt sản xuất về 1,50 | 5031×3354 | 1,5000 |
| 5 | `05-space_1_02-harmonia-150.jpg` | Harmonia Macrocosmica (tranh dọc) — cắt sản xuất về 1,50 | 2928×4392 | 1,5000 (dài/ngắn) |

Contact sheet: `00-contact-sheet-5-anh-cuoi.jpg` (đã xoá khỏi PR — chỉ còn ở bản lưu ở máy theo ghi chú xoá ảnh ở đầu bảng).

## Số đo a1p23 trên file gốc Met (quyết K1 — qua chat, chưa phải §0; phòng đo lại trước khi làm)

- File gốc: Met DT4929 (object 371039, accession **63.550.434**), tải trực tiếp từ `images.metmuseum.org/CRDImages/dp/original/DT4929.jpg` ngày 24/12/2026 — **khớp từng byte** (sha256 `b15bf989…`) với file đã giữ ở `content-staging/animals/originals/a1p23.jpg`. Kích thước file: **3811×2963 px** (toàn tờ giấy, tỉ lệ 1,286).
- Met ghi phần hình: **21,6 × 31,4 cm** → tỉ lệ danh nghĩa 31,4/21,6 = **1,4537**.
- Phòng đo đường viền khung in trên file gốc (quét profile pixel tối + kiểm 4 góc phóng to): tâm đường viền trái ≈ x 242, phải ≈ x 3581, trên ≈ y 232, dưới ≈ y 2511. Phần hình trong khung viền: **≈ 3339×2279 px, tỉ lệ ≈ 1,465** (đo theo mép trong của viền: 3332×2272, tỉ lệ 1,4665 — chính là ảnh số 3 ở trên). Lệch ~0,8% so với tỉ lệ danh nghĩa của Met là trong biên độ dày nét viền/quét.
- Kết luận đo: tỉ lệ phần hình thật **≈ 1,46–1,47, dưới trần 1,50** → lấy trọn phần hình trong khung viền thì **không cần cắt về 1,50**, và **đủ cả hai con hươu cao cổ** ở mép trái (đã kiểm bằng mắt trên ảnh số 3). Bản 1600×1010 trong game hiện nay (tỉ lệ 1,584) là bản đã bị xén trên/dưới so với phần hình này.
- Hệ quả: các số ghim của a1p23 trong PLAY-1/erratum/kế hoạch phải **tính lại theo tỉ lệ mới ≈ 1,4665** ở bước contract/PR test (đã ghi vào erratum v6 mục 10-K1 và kế hoạch v6). **(Tỉ lệ 1,4665 là số đo tại thời điểm soạn bảng này — lịch sử; số hiện hành là 1,4678 với bộ số 3332×2270 đã khóa ở D3.)**

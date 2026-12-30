# Ảnh chụp trang bảo tàng cho 5 tranh thay (PR #213, mục R4)

Chụp ngày 30/12/2026 từ đúng năm đường dẫn ghi trong `TRUYEN-5-TRANH-THAY.md`. Đủ ảnh cho cả 5 tranh, 12 tấm. **Nguồn ảnh:** 8 tệp PNG do phía Duet chụp trên Chrome của chủ dự án ngày 30/12/2026 tại các trang bảo tàng, nội dung không chỉnh sửa; siêu dữ liệu C2PA trong các tệp PNG do công cụ chụp tự gắn (trong khối siêu dữ liệu có tên một mô hình AI — không ghi tên mô hình vào tệp hồ sơ theo quy tắc). 4 tệp JPG chụp bằng Chrome trên máy của chủ dự án. **Quyết của chủ dự án (chat điều phối 30/12/2026, chưa phải §0): GIỮ NGUYÊN 8 tệp PNG, không thay tệp** — điểm 3 của verdict soát `8216351738` đóng theo quyết này và dòng nguồn này (các mô tả nguồn trước đó — "chủ dự án tự chụp" ở ghi nhận `8216527519` và "qua trình web của công cụ" ở ghi nhận `8216543297` — đều đã bị lời của chủ dự án lúc 20:40 cùng ngày thay: phía Duet chụp trên Chrome thật của chủ dự án). Đã so với PR ở head `7f057dd`.

## Ảnh

| Tranh | Tệp | Thấy gì trên ảnh |
|---|---|---|
| `landmarks_1_08` (Vesuvius) | `landmarks_1_08-1-ten-tac-gia-nam-ban-quyen.jpg` | Tên "An Eruption of Vesuvius", họa sĩ Johan Christian Dahl, năm 1824, dòng "Public Domain" |
| | `landmarks_1_08-2-so-hieu.jpg` | Object Number 2019.167.1, họa sĩ (1788 tới 1857), năm 1824, dòng "Public Domain" |
| `landmarks_1_24` (Olinda) | `landmarks_1_24-1-ten-so-tac-gia.png` | Tên "View of Olinda, Brazil", số SK-A-742, chữ ký và năm "F. Post 1662", họa sĩ Frans Jansz Post |
| | `landmarks_1_24-2-tac-gia-nam.png` | Số SK-A-742, họa sĩ, năm 1662 |
| | `landmarks_1_24-3-ban-quyen.png` | Dòng Copyright: "Public domain" |
| `a1p2` (bồ nông) | `a1p2-1-ten-so-tac-gia-nam.png` | Tên tranh, số SK-A-175, họa sĩ Melchior d'Hondecoeter, năm "c. 1680" |
| | `a1p2-2-ban-quyen.png` | Dòng Copyright: "Public domain" |
| `landscapes_1_08` (Sierra Nevada) | `landscapes_1_08-1-ten-tac-gia.png` | Tên "Among the Sierra Nevada, California", họa sĩ Albert Bierstadt (1830 tới 1902), biểu tượng CC0 |
| | `landscapes_1_08-2-nam-ban-quyen.png` | Năm 1868, dòng Restrictions & Rights: "CC0" |
| | `landscapes_1_08-3-so-ma-record.png` | Số 1977.107.1, Record ID `saam_1977.107.1`, Metadata Usage: "CC0" |
| `landmarks_1_23` (cầu Brooklyn) | `landmarks_1_23-1-ten-nha-xuat-ban-nam-ban-quyen.jpg` | Tên tranh đầy đủ, Publisher A. Major, năm 1883, dòng "Public Domain" |
| | `landmarks_1_23-2-so-hieu.jpg` | Object Number 54.90.709, Publisher A. Major (New York, NY), năm 1883, Color lithograph, dòng "Public Domain" |

## Trang đã chụp

- https://www.metmuseum.org/art/collection/search/438159
- https://www.rijksmuseum.nl/en/collection/SK-A-742 (tự chuyển sang địa chỉ dài có tên tranh)
- https://www.rijksmuseum.nl/en/collection/SK-A-175 (tự chuyển sang địa chỉ dài có tên tranh)
- https://www.si.edu/object/among-sierra-nevada-california:saam_1977.107.1
- https://www.metmuseum.org/art/collection/search/341751

## So với record trong PR

Số hiệu, họa sĩ hoặc nhà xuất bản, và năm của cả 5 tranh đều khớp. Chỗ khác chữ:

1. **Giấy phép của hai tranh The Met và hai tranh Rijksmuseum:** trang tác phẩm ghi "Public Domain" (Rijksmuseum: "Public domain"), không có chữ CC0. `license_text` trong kế hoạch ghi "CC0 1.0" theo chính sách chung của từng bảo tàng, và validator bắt trường này phải có chữ CC0. Ở file truyện, hai tranh Rijksmuseum đã ghi "Public Domain", còn hai tranh The Met vẫn ghi "CC0".
2. **Tên tranh bồ nông:** trang ghi "A Pelican and other Birds near a Pool, known as 'The Floating Feather'". PR ghi "A Pelican and other Birds near a Pool ('The Floating Feather')".
3. **Năm của tranh bồ nông:** trang ghi "c. 1680" (khoảng 1680). Record ghi 1680, truyện ghi "around 1680".
4. **Nơi vẽ tranh Sierra Nevada:** trang có hai nhãn không khớp nhau. Nhãn 2015 ghi Rome, nhãn 2006 ghi London. Truyện đã duyệt theo Rome.
5. **Tác giả bản in cầu Brooklyn:** trang chỉ ghi nhà xuất bản A. Major, không ghi họa sĩ. Khớp với `creator.name` = "anonymous" trong record.

## Xác nhận của chủ dự án (30/12/2026, qua chat điều phối — chưa phải §0)

Hai điểm của verdict soát PR #213 `8216351738` liên quan tới bộ ảnh này đã có xác nhận của Paul:

1. **Nguồn của 8 ảnh PNG (điểm 3 của verdict) — ĐÃ ĐÓNG theo quyết của chủ dự án:** tám ảnh PNG (`a1p2` ×2, `landmarks_1_24` ×3, `landscapes_1_08` ×3): 8 tệp PNG do phía Duet chụp trên Chrome của chủ dự án ngày 30/12/2026 tại các trang bảo tàng, nội dung không chỉnh sửa; siêu dữ liệu C2PA trong các tệp PNG do công cụ chụp tự gắn (trong khối siêu dữ liệu có tên một mô hình AI — không ghi tên mô hình vào tệp hồ sơ theo quy tắc). Khối C2PA có dòng "may have created or modified the file contents" — dòng đó thuộc khối siêu dữ liệu do công cụ chụp tự gắn, không phải dấu vết sửa nội dung ảnh. Chủ dự án ĐÃ QUYẾT (chat điều phối 30/12/2026, chưa phải §0) GIỮ NGUYÊN 8 tệp PNG này, không thay tệp. Bốn ảnh JPG không có khối C2PA này. (Đính chính nguồn: ghi nhận `8216527519` nói chủ dự án tự chụp là sai; ghi nhận `8216543297` nói 8 PNG qua trình web của công cụ là chưa đúng kênh — bản đúng là lời của chủ dự án lúc 20:40 30/12/2026 như dòng nguồn ở trên.)
2. **Nơi vẽ Sierra Nevada (điểm 4 của verdict) — ĐÃ ĐÓNG theo xác nhận của Paul:** giữ nguyên truyện đã duyệt với chữ "in Rome". Hai nguồn của Smithsonian khác nhau: sách hướng dẫn năm 2015 ghi Rome (nguyên văn "in his Rome studio"), nhãn 2006 ghi London (ảnh `landscapes_1_08-1` ở bộ này hiện nhãn "made in London"); truyện đi theo sách hướng dẫn 2015 (Rome). Ghi chú về sự khác nhau của hai nhãn nằm ở phần truy vết của truyện `landscapes_1_08` trong `TRUYEN-5-TRANH-THAY.md` và ở (R5) mục 7 của kế hoạch; chữ truyện không sửa.

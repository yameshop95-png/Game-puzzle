# TOÀN VĂN 5 TRUYỆN + 5 CÂU WORD MODE CỦA 5 TRANH THAY LEVEL 1 — ĐÍNH KÈM PR #213 (BƯỚC 1)

File đính kèm của PR contract/data-spec #213 theo yêu cầu bước 1 ở mục 7 của kế hoạch thay tranh v9 (sửa K11): toàn văn 5 truyện (`text.en`) và 5 câu Word mode (`text.en_word`, viết riêng theo phương án (B)) của 5 record thay, để chủ dự án duyệt trong PR này. **Quyết của Paul (chat điều phối 30/12/2026, chưa phải §0): PR #213 LÀ bước 1 của kế hoạch** — phòng gắn đủ toàn văn 5 truyện + câu Word vào #213; Paul duyệt truyện, rồi §0 riêng cho #213 trên head cuối.

**Trạng thái duyệt:** 4 truyện đầu (mục 1–4) lấy nguyên văn từ `TRUYEN-NHAP-4-TRANH-THAY-2026-12-23.md` — Paul đã duyệt qua chat phòng build ngày 23/12/2026 (ghi nhận `7980100775`; chưa phải §0; trạng thái D6 xem danh sách điểm mở của kế hoạch). Truyện thứ 5 (mục 5, `landmarks_1_23`) soạn ngày 29/12/2026 (bản nháp `truyen-landmarks-1-23-met-2026-12-29.md` trên máy phòng) — **CHƯA được Paul duyệt, chờ duyệt ở PR này**. Cả 5 truyện vào game ở bước feat dữ liệu sau khi Paul duyệt và §0 của PR này hoàn tất.

**Lưu ý về câu Word mode:** file nháp 23/12/2026 ghi kèm mỗi truyện một câu trích "Look for…" — đó KHÔNG phải câu Word mode chốt. Theo quyết phương án (B) (Paul, 23/12/2026, qua điều phối, chưa phải §0), câu Word mode VIẾT RIÊNG theo mẫu mô tả cảnh; các câu ở file này là các câu viết riêng đã ghi ở mục 5.3 và mục 4.6 của kế hoạch. Đếm token = tách theo khoảng trắng, cùng cách của `words_final_125.json`.

## 1. `landmarks_1_08` — An Eruption of Vesuvius

- Họa sĩ: Johan Christian Dahl (mất 1857); năm sáng tác 1824; nguồn: The Metropolitan Museum of Art, record 438159 (2019.167.1), CC0 — https://www.metmuseum.org/art/collection/search/438159

**text.en (102 từ)**

Smoke rolls from Mount Vesuvius while glowing lava runs down its dark slopes above the Bay of Naples. Norwegian painter Johan Christian Dahl climbed the volcano in December 1820, soon after arriving in Naples, to watch an eruption with his own eyes. He made an oil sketch on the spot, then turned it into this larger painting in 1824 for Prince Christian Frederik of Denmark. Dahl loved wild weather and grand, untamed nature, and here tiny watchers in the foreground remind us how small people are beside a mountain that breathes fire. Look for the small figures watching from the rocky foreground.

**text.en_word (13 token) — BẢN THAY THẾ NHÁP, THUỘC NHÓM D2 CHỜ PAUL DUYỆT TỪNG CÂU**

Glowing lava pours down Mount Vesuvius past tiny watchers on the rocks below.

Câu này thay câu cũ có "while" ("Glowing lava pours down Mount Vesuvius while tiny watchers stand on the rocks below.", 14 token — Paul đã duyệt giữ nguyên ngày 24/12/2026 (quyết qua chat, chưa phải §0) rồi MỞ LẠI cùng ngày (cũng qua chat, chưa phải §0) vì luật mỗi câu một thứ tự đúng của WORDS-2). Bản thay thế là một mệnh đề duy nhất, không dùng "while" — **chưa khóa, chờ Paul duyệt**.

**Nguồn truy vết:** The Met 2019.167.1 (trang record ở trên: tiêu đề/họa sĩ/năm); tư liệu Met qua Dickinson: Dahl thăm Vesuvius ngay trước Giáng sinh 1820, phác thảo dầu tại chỗ, hoàn thành bản lớn bốn năm sau cho Hoàng tử Christian Frederik.

## 2. `landmarks_1_24` — View of Olinda, Brazil

- Họa sĩ: Frans Jansz Post (mất 1680); năm sáng tác 1662; nguồn: Rijksmuseum, SK-A-742, CC0 — https://www.rijksmuseum.nl/en/collection/SK-A-742
- Vị trí 24 — giữ cờ masterpiece.

**text.en (109 từ)**

A ruined cathedral rises above palms and a quiet river plain in Olinda, on the coast of Brazil. Dutch painter Frans Post first saw Brazil in 1637, when he travelled there with John Maurice of Nassau and became one of the first European-trained artists to paint the Americas from life. He made this view in 1662, eighteen years after returning home, working from memory and his Brazilian sketches. The cathedral had been damaged when the Dutch seized the region from the Portuguese in the 1630s. In front, Post gathered Brazilian animals together like a small parade. Look for the monkey, the sloth and the anteater hiding among the plants.

**text.en_word (15 token) — BẢN THAY THẾ NHÁP, THUỘC NHÓM D2 CHỜ PAUL DUYỆT TỪNG CÂU, CÓ CỜ SOÁT PLAN8-08**

An anteater and a monkey hide in the greenery around a ruined cathedral among palms.

Câu này thay câu Paul tự sửa (qua chat, chưa phải §0) có "while" ("A ruined cathedral stands among palms, while an anteater and a monkey hide in the greenery.", 16 token — MỞ LẠI ngày 24/12/2026 (qua chat, chưa phải §0) vì luật WORDS-2). **Cờ soát PLAN8-08 giữ nguyên để Paul thấy khi duyệt: câu thay thế còn cặp đổi chỗ được ("An anteater and a monkey" / "A monkey and an anteater") và đặt hai con vật quanh nhà thờ trong khi tranh vẽ chúng ở bụi cây cận cảnh, xa nhà thờ trên đồi — phải sửa khi Paul duyệt từng câu (D2); phòng không tự sửa chữ.**

**Nguồn truy vết:** Rijksmuseum SK-A-742 — https://www.rijksmuseum.nl/en/collection/object/View-of-Olinda-Brazil--10e90773f58752273e0118fe83c3dc16 (nhà thờ, khỉ/lười/thú ăn kiến ở tiền cảnh); vẽ 1662, 18 năm sau khi Post rời Brazil; nhà thờ hư hại khi người Hà Lan chiếm vùng này từ người Bồ Đào Nha thập niên 1630 (Google Arts & Culture / truyện Rijksmuseum).

## 3. `a1p2` — A Pelican and other Birds near a Pool ('The Floating Feather')

- Họa sĩ: Melchior d'Hondecoeter (mất 1695); năm sáng tác khoảng 1680; nguồn: Rijksmuseum, SK-A-175, CC0 — https://www.rijksmuseum.nl/en/collection/SK-A-175

**text.en (97 từ)**

One great white pelican stands proudly in front of a pool crowded with birds from faraway places. Dutch painter Melchior d'Hondecoeter made this regal scene around 1680 for Het Loo, the palace of William and Mary. Behind the pelican are a cassowary, a flamingo and a black crowned crane, while ducks and geese of many colours gather in and around the water. D'Hondecoeter was famous for making painted birds feel alive, with every feather in place. The painting is known as The Floating Feather, after one tiny detail. Look for the single feather floating on the water.

**text.en_word (17 token) — ĐÃ CHỐT (câu Paul TỰ SỬA ngày 24/12/2026, qua chat, chưa phải §0)**

A big white pelican stands by the pool, with ducks, a flamingo and a crowned crane nearby.

**Cảnh báo đổi chỗ (bổ sung theo verdict `8211859737`):** câu này có cụm đổi chỗ được — trong cụm liệt kê sau "with", cặp "a flamingo and a crowned crane" (và thứ tự các con vật trong cụm) có thể đảo thứ tự mà vẫn đúng nghĩa và dùng cùng một bộ từ, nên bản đảo đó sẽ bị game chấm sai theo luật WORDS-2 mỗi câu một thứ tự đúng. Câu này đã chốt theo chữ Paul tự sửa (24/12/2026, qua chat, chưa phải §0); phòng chỉ bổ sung cảnh báo, KHÔNG đổi chữ câu — quyết giữ nguyên hay sửa thuộc Paul khi duyệt.

**Nguồn truy vết:** Rijksmuseum SK-A-175 — https://www.rijksmuseum.nl/en/collection/object/A-Pelican-and-other-Birds-near-a-Pool-Known-as-The-Floating-Feather--01bb30d2f6e625c798fcc40e8dd554de (khoảng 1680, Het Loo, William và Mary, bồ nông/đà điểu đầu mào/hồng hạc/sếu mào đen, chiếc lông trên mặt nước).

## 4. `landscapes_1_08` — Among the Sierra Nevada, California

- Họa sĩ: Albert Bierstadt (mất 1902); năm sáng tác 1868; nguồn: Smithsonian American Art Museum, 1977.107.1, CC0 — https://www.si.edu/object/among-sierra-nevada-california:saam_1977.107.1

**text.en (98 từ)**

Sunlight breaks through clouds over snowy peaks, a still lake and a waterfall deep in California's Sierra Nevada. German-American painter Albert Bierstadt painted this huge view in his Rome studio in 1868, building an ideal western valley from sketches and memory rather than one real place. He then showed it in Berlin and London before sending it to the United States, unveiling it behind drapes in a darkened room like a theatre curtain rising. Deer and ducks rest calmly at the shore, small against the mountains. Look for the deer standing quietly at the edge of the lake.

**text.en_word (13 token) — BẢN THAY THẾ NHÁP, THUỘC NHÓM D2 CHỜ PAUL DUYỆT TỪNG CÂU, CÓ CẢNH BÁO D2 CỦA VERDICT `8012769416`**

Deer gather beside a still mountain lake under sunlight breaking over snowy peaks.

Câu này thay câu cũ có "while" ("Sunlight breaks over snowy peaks while deer gather beside a still mountain lake.", 13 token — MỞ LẠI ngày 24/12/2026 vì luật WORDS-2 — quyết mở lại qua chat, chưa phải §0). Bản thay thế là một mệnh đề duy nhất, không dùng "while" — **chưa khóa, chờ Paul duyệt**. **Cảnh báo theo verdict `8012769416` (ghi chú D2): với câu Sierra Nevada này, bỏ "while" CHƯA ĐỦ để đạt luật mỗi câu một thứ tự đúng — hai cụm "beside a still mountain lake" và "under sunlight breaking over snowy peaks" có thể đổi chỗ cho nhau mà vẫn đúng nghĩa và dùng cùng một bộ từ, nên bản đảo cụm đó sẽ bị game chấm sai; phải nói rõ và sửa khi Paul duyệt từng câu (D2) — phòng không tự sửa chữ câu, giữ nguyên nháp kèm cảnh báo này (như cờ PLAN8-08 của câu Olinda ở mục 2).**

**Nguồn truy vết:** Smithsonian SAAM 1977.107.1, CC0 (trang record ở trên: vẽ ở studio Rome, trưng ở Berlin và London trước khi về Mỹ, vén màn trong phòng tối, đề tài hươu/vịt/thác nước). Điểm "ghép từ phác thảo và trí nhớ" theo hồ sơ mạch truyện của ứng viên, nhất quán với tư liệu Smithsonian về studio Rome.

## 5. `landmarks_1_23` — Bird's-Eye View of the Great New York and Brooklyn Bridge, and Grand Display of Fireworks on Opening Night...May 24, 1883

- Tác giả: anonymous (`creator.anonymous` = true — bản in không ghi họa sĩ; nhà xuất bản A. Major, New York); năm sáng tác 1883; nguồn: The Metropolitan Museum of Art, Object Number 54.90.709 (record 341751), CC0 — https://www.metmuseum.org/art/collection/search/341751
- **Truyện này soạn ngày 29/12/2026 ở bước contract — CHƯA được Paul duyệt; chờ duyệt ở PR này. Bốn truyện trên đã được Paul duyệt qua chat ngày 23/12/2026 (chưa phải §0); truyện này là truyện duy nhất trong 5 truyện còn chờ duyệt.**

**text.en (107 từ)**

Fireworks burst above the East River on the night of 24 May 1883, celebrating the opening of the great bridge between New York and Brooklyn. This colour lithograph, published by A. Major, shows the two stone towers, crowded decks, horse-drawn carriages and ships gathered below. The bridge was then the longest suspension bridge in the world, and more than 150,000 people crossed during its first day. It gave the two cities their first fixed crossing over the river. Its designer, John Roebling, did not live to see it finished; his son Washington and daughter-in-law Emily carried the work through. Look for the fireworks rising from both towers.

**text.en_word (11 token) — SOẠN CÙNG TRUYỆN 29/12/2026, CHỜ PAUL DUYỆT CÙNG TRUYỆN**

Fireworks burst above the crowded Brooklyn Bridge on its opening night.

Câu viết riêng theo phương án (B): một mệnh đề duy nhất, không dùng "while" — không thuộc nhóm 3 câu "while" của D2. **Cảnh báo đổi chỗ (bổ sung theo verdict `8211859737`): hai cụm "above the crowded Brooklyn Bridge" và "on its opening night" đổi chỗ được cho nhau ("Fireworks burst on its opening night above the crowded Brooklyn Bridge.") mà vẫn đúng nghĩa và dùng cùng một bộ từ, nên bản đảo cụm đó sẽ bị game chấm sai theo luật WORDS-2 mỗi câu một thứ tự đúng — phòng giữ nguyên chữ câu kèm cảnh báo này; quyết giữ nguyên hay sửa thuộc Paul khi duyệt câu này cùng truyện.**

**Nguồn truy vết:** The Met, Object Number 54.90.709 (record 341751): tiêu đề, nhà xuất bản A. Major, năm 1883, in thạch bản màu — trang record ở trên. Smithsonian National Postal Museum: cầu mở 24/5/1883, là cầu treo dài nhất thế giới khi mở, cầu đầu tiên nối Manhattan–Brooklyn — https://postalmuseum.si.edu/exhibition/america%E2%80%99s-mailing-industry-industry-segments-financial-services-industry/jpmorgan-chase. Smithsonian: John A. Roebling thiết kế, con trai Washington phụ trách thi công với sự giúp sức của vợ Emily Warren Roebling — https://postalmuseum.si.edu/object/npm_1999.2004.295 và https://www.si.edu/object/siris_sil_1081702. Số người qua cầu ngày đầu: Wikipedia, bài "Brooklyn Bridge" — ngày đầu có 1.800 xe và 150.300 người qua cầu (https://en.wikipedia.org/wiki/Brooklyn_Bridge); HISTORY, "10 Things You May Not Know About the Brooklyn Bridge" — hơn 150.000 người qua cầu trong 24 giờ đầu sau khi cầu mở cho công chúng (https://www.history.com/news/10-things-you-may-not-know-about-the-brooklyn-bridge). Pháo hoa đêm khai trương: chính bản in của The Met (Object 54.90.709) vẽ cảnh pháo hoa đêm mở cầu. (Đính chính theo verdict `8210574136`: câu truy vết trước ghi nguồn của con số này là "hồ sơ kế hoạch thay tranh v9" là sai — kế hoạch v9 không có chuỗi "150.000"; nguồn đúng là hai nguồn trên.)

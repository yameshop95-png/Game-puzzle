# TOÀN VĂN 5 TRUYỆN + 5 CÂU WORD MODE CỦA 5 TRANH THAY LEVEL 1 — ĐÍNH KÈM PR #213 (BƯỚC 1)

File đính kèm của PR contract/data-spec #213 theo yêu cầu bước 1 ở mục 7 của kế hoạch thay tranh v9 (sửa K11): toàn văn 5 truyện (`text.en`) và 5 câu Word mode (`text.en_word`, viết riêng theo phương án (B)) của 5 record thay. **Quyết của Paul (chat điều phối 30/12/2026, chưa phải §0): PR #213 LÀ bước 1 của kế hoạch** — phòng gắn đủ toàn văn 5 truyện + câu Word vào #213; Paul duyệt truyện, rồi §0 riêng cho #213 trên head cuối.

**Trạng thái duyệt:** Paul ĐÃ DUYỆT cả 5 truyện và cả 5 câu Word mode dưới đây qua chat ngày 30/12/2026 (ghi nhận `8213063796` trên issue #2; toàn văn chữ đã duyệt gửi tại `8213207120`; chưa phải §0). Nguyên văn lời Paul: "Đổi câu mới" (cho câu `a1p2`) và "Ok a duyệt nhé" (cho cả bộ). Lời duyệt này THAY hai lời duyệt qua chat cũ: bốn truyện đầu ngày 23/12/2026 (bản lấy từ `TRUYEN-NHAP-4-TRANH-THAY-2026-12-23.md`, ghi nhận `7980100775`) và câu `a1p2` Paul tự viết ngày 24/12/2026. Toàn văn tại `8213207120` là BẢN CUỐI — không còn bản sửa chữ truyện nào gửi riêng (quyết của Paul, chat điều phối 30/12/2026). Đây không phải §0 và không phải lời cho gộp — Paul ký §0 riêng trên head cuối của PR này. Cả 5 truyện vào game ở bước feat dữ liệu sau khi §0 của PR này hoàn tất.

**Ghi chú giấy phép (đối chiếu bộ ảnh trang record (R4) do Paul gửi 30/12/2026):** chữ giấy phép ở từng mục dưới đây ghi theo đúng chữ trên trang record của bảo tàng: The Met và Rijksmuseum ghi "Public Domain", Smithsonian ghi CC0. Trường `license_text` của record trong manifest giữ "CC0 1.0" (validator bắt trường này có chữ CC0; căn cứ chính sách của The Met là Open Access/CC0 và của Rijksmuseum là Public Domain/CC0 dedication — xem mục 1 của kế hoạch thay tranh).

**Lưu ý về câu Word mode:** file nháp 23/12/2026 ghi kèm mỗi truyện một câu trích "Look for…" — đó KHÔNG phải câu Word mode chốt. Theo quyết phương án (B) (Paul, 23/12/2026, qua điều phối, chưa phải §0), câu Word mode VIẾT RIÊNG theo mẫu mô tả cảnh; các câu ở file này là 5 câu chốt do Paul duyệt tại `8213063796`/`8213207120`, đã ghi ở mục 5.3 và mục 4 điểm 6 của kế hoạch. Đếm token = tách theo khoảng trắng, cùng cách của `words_final_125.json`.

## 1. `landmarks_1_08` — An Eruption of Vesuvius

- Họa sĩ: Johan Christian Dahl (mất 1857); năm sáng tác 1824; nguồn: The Metropolitan Museum of Art, record 438159 (2019.167.1), Public Domain (trang record ghi "Public Domain"; căn cứ CC0 là chính sách Open Access của The Met) — https://www.metmuseum.org/art/collection/search/438159

**text.en (106 từ) — ĐÃ DUYỆT (Paul duyệt nguyên văn qua chat 30/12/2026, ghi nhận `8213063796`, toàn văn tại `8213207120`, chưa phải §0)**

Smoke rolls from Mount Vesuvius while glowing lava runs down its dark slopes above the Bay of Naples. Norwegian painter Johan Christian Dahl climbed the volcano in December 1820, four months after arriving in Naples, to watch an eruption with his own eyes. He made an oil sketch straight away, and from it painted this larger picture in 1824 for Prince Christian Frederik of Denmark. Dahl was drawn to nature at its wildest, and here two tiny watchers at the edge of the lava remind us how small people are beside a mountain that breathes fire. Look for the donkeys near the rocks on the right.

**text.en_word (11 token) — ĐÃ CHỐT (Paul duyệt nguyên văn qua chat 30/12/2026, ghi nhận `8213063796`, toàn văn tại `8213207120`, chưa phải §0)**

Two people watch a river of lava pour down Mount Vesuvius.

Câu chốt này thay các bản nháp trước đó (câu "while" 14 token đã duyệt giữ nguyên rồi MỞ LẠI ngày 24/12/2026 vì luật mỗi câu một thứ tự đúng của WORDS-2, và bản thay thế nháp 13 token) — lịch sử ở mục 5.3 của kế hoạch. Nhóm D2 đóng ở câu này. (Các duyệt và MỞ LẠI nhắc ở đoạn này đều là quyết qua chat, chưa phải §0.)

**Nguồn truy vết:** The Met 2019.167.1, record 438159 (trang record ở trên: bản phác và bản lớn hoàn thành 1824 cho Hoàng tử Christian Frederik; hai người xem và nhóm dẫn đường với lừa ở tiền cảnh); Fondation Custodia, hồ sơ Johan Christian Dahl (tới Naples tháng 8/1820, leo Vesuvius ngày 20/12/1820): https://fondationcustodia.fr/90-Johan-Christian-Clausen-Dahl-1529; The Met, bài về tranh Lãng mạn Bắc Âu: https://www.metmuseum.org/pt/perspectives/sublime-northern-romantic-painting-christen-sveaas.

## 2. `landmarks_1_24` — View of Olinda, Brazil

- Họa sĩ: Frans Jansz Post (mất 1680); năm sáng tác 1662; nguồn: Rijksmuseum, SK-A-742, Public Domain (trang tác phẩm ghi "Public domain") — https://www.rijksmuseum.nl/en/collection/SK-A-742
- Vị trí 24 — giữ cờ masterpiece.

**text.en (116 từ) — ĐÃ DUYỆT (Paul duyệt nguyên văn qua chat 30/12/2026, ghi nhận `8213063796`, toàn văn tại `8213207120`, chưa phải §0)**

A ruined cathedral stands among palms above a quiet river plain in Olinda, on the coast of Brazil. Dutch painter Frans Post first saw Brazil in 1637, when he travelled there with John Maurice of Nassau and became one of the first trained European painters to work there. He made this view in 1662, eighteen years after returning home, working from memory and his Brazilian sketches. The cathedral had been damaged when the Dutch seized the region from the Portuguese in the 1630s. In front, Post scattered Brazilian animals along the edge of the bushes. Look for the anteater sniffing a yellow fruit, the sloth sprawled on the sand and the monkey sitting by the leaves.

**text.en_word (13 token) — ĐÃ CHỐT (Paul duyệt nguyên văn qua chat 30/12/2026, ghi nhận `8213063796`, toàn văn tại `8213207120`, chưa phải §0)**

The ruins of a cathedral look down on an anteater sniffing a fruit.

Câu chốt này thay các bản nháp trước đó (câu "while" 16 token Paul tự sửa rồi MỞ LẠI ngày 24/12/2026 vì luật WORDS-2, và bản thay thế nháp 15 token) — lịch sử ở mục 5.3 của kế hoạch. Nhóm D2 đóng ở câu này.

**Nguồn truy vết:** Rijksmuseum SK-A-742 — https://www.rijksmuseum.nl/en/collection/object/View-of-Olinda-Brazil--10e90773f58752273e0118fe83c3dc16 (nhà thờ, khỉ/lười/thú ăn kiến ở tiền cảnh); vẽ 1662, 18 năm sau khi Post rời Brazil; nhà thờ hư hại khi người Hà Lan chiếm vùng này từ người Bồ Đào Nha thập niên 1630 (Google Arts & Culture / truyện Rijksmuseum); Rijksmuseum Bulletin (Post ở Brazil 1637 tới 1644, các con vật dựa trên bản phác, Olinda bị phá năm 1631): https://bulletin.rijksmuseum.nl/article/download/9682/10199; Museo Thyssen (một trong những họa sĩ châu Âu đầu tiên tới Tân Thế giới, về nước 1644, vẽ sau này theo bản phác và trí nhớ): https://www.museothyssen.org/en/node/14827.

## 3. `a1p2` — A Pelican and other Birds near a Pool, known as 'The Floating Feather'

- Họa sĩ: Melchior d'Hondecoeter (mất 1695); năm sáng tác khoảng 1680; nguồn: Rijksmuseum, SK-A-175, Public Domain (trang tác phẩm ghi "Public domain") — https://www.rijksmuseum.nl/en/collection/SK-A-175

**text.en (108 từ) — ĐÃ DUYỆT (Paul duyệt nguyên văn qua chat 30/12/2026, ghi nhận `8213063796`, toàn văn tại `8213207120`, chưa phải §0)**

One great white pelican stands proudly in front of a pool crowded with birds from near and far. Melchior d'Hondecoeter, a Dutch artist, painted this scene around 1680, probably for Het Loo, a palace of William and Mary. Behind the pelican stand three tall neighbours: a blue-necked cassowary, a pink flamingo and a crane with a golden crown. Ducks and geese of many colours swim below them or rest on the bank. D'Hondecoeter was famous for making painted birds feel alive, with every feather in place. The painting is known as The Floating Feather, after one tiny detail. Look for the single white feather floating on the water.

**text.en_word (8 token) — ĐÃ CHỐT (Paul duyệt nguyên văn qua chat 30/12/2026, ghi nhận `8213063796`, toàn văn tại `8213207120`, chưa phải §0)**

A giant pelican dwarfs every duck beside it.

Câu chốt này THAY câu Paul tự sửa ngày 24/12/2026 (17 token) — comment `8213207120` ghi rõ câu số 5 thay câu Paul tự viết ngày 24/12/2026, theo nguyên văn lời Paul "Đổi câu mới".

**Nguồn truy vết:** Rijksmuseum SK-A-175 — https://www.rijksmuseum.nl/en/collection/object/A-Pelican-and-other-Birds-near-a-Pool-Known-as-The-Floating-Feather--01bb30d2f6e625c798fcc40e8dd554de (khoảng 1680, Het Loo, William và Mary, bồ nông/đà điểu đầu mào/hồng hạc/sếu mào, chiếc lông trên mặt nước; Wikipedia ghi cung điện là Het Loo hoặc Soestdijk — truyện ghi "probably for Het Loo": https://en.wikipedia.org/wiki/The_Floating_Feather). Đối chiếu năm: trang record ghi "c. 1680" (khoảng năm 1680); record trong manifest ghi `creation_year` 1680; truyện ghi "around 1680" — ba cách ghi cùng một năm khoảng, đã đối chiếu với ảnh chụp trang record (R4). Ý "họa sĩ nổi tiếng vẽ chim như sống" trong truyện: National Gallery, hồ sơ Melchior d'Hondecoeter — https://nationalgallery.org.uk/artists/melchior-d-hondecoeter; Wikipedia, "Melchior d'Hondecoeter" — https://en.wikipedia.org/wiki/Melchior_d%27Hondecoeter (hai nguồn kê tại `8213207120`).

## 4. `landscapes_1_08` — Among the Sierra Nevada, California

- Họa sĩ: Albert Bierstadt (mất 1902); năm sáng tác 1868; nguồn: Smithsonian American Art Museum, 1977.107.1, CC0 — https://www.si.edu/object/among-sierra-nevada-california:saam_1977.107.1

**text.en (94 từ) — ĐÃ DUYỆT (Paul duyệt nguyên văn qua chat 30/12/2026, ghi nhận `8213063796`, toàn văn tại `8213207120`, chưa phải §0)**

Sunlight breaks through clouds over snowy peaks, a still lake and waterfalls deep in California's Sierra Nevada. German-American painter Albert Bierstadt made this huge view in Rome in 1868, far from the mountains he had sketched five years earlier. Berlin and London saw it before America did. Bierstadt was a showman too: people bought tickets to watch a new canvas being uncovered in a darkened room. Here ducks fly low over the water, tiny against the mountains. Look for the deer at the edge of the lake, two of them already in the water.

**text.en_word (13 token) — ĐÃ CHỐT (Paul duyệt nguyên văn qua chat 30/12/2026, ghi nhận `8213063796`, toàn văn tại `8213207120`, chưa phải §0)**

Snowy peaks look down on a herd of deer wading into a lake.

Câu chốt này thay các bản nháp trước đó (câu "while" 13 token đã MỞ LẠI ngày 24/12/2026 vì luật WORDS-2, và bản thay thế nháp 13 token) — lịch sử ở mục 5.3 của kế hoạch. Nhóm D2 đóng ở câu này.

**Nguồn truy vết:** Smithsonian SAAM 1977.107.1, CC0 (trang record ở trên và trang tác phẩm https://americanart.si.edu/node/13380: vẽ ở Rome, trưng ở Berlin và London trước khi về Mỹ, bán vé xem mở màn trong phòng tối). Hai nguồn của Smithsonian không khớp nhau: sách hướng dẫn của bảo tàng (Smithsonian American Art Museum: Commemorative Guide, 2015 — trang bảo tàng trình bày nguồn này dưới tên "Publication Label"; "nhãn 2015" và "sách 2015" trong các bản ghi trước là CÙNG một nguồn) ghi "in his Rome studio", còn nhãn 2006 ghi London — truyện theo sách hướng dẫn 2015 (Rome), khớp Wikipedia (vẽ ở Rome, mùa đông 1867 sang 1868: https://en.wikipedia.org/wiki/Among_the_Sierra_Nevada,_California). **Xác nhận của chủ dự án (chat điều phối 30/12/2026, chưa phải §0; đóng điểm 4 của verdict soát PR #213 `8216351738`): GIỮ NGUYÊN chữ "in Rome" của truyện đã duyệt — truyện đi theo sách hướng dẫn năm 2015 (Rome); ghi chú này ghi rõ hai nguồn của bảo tàng khác nhau để người đọc hồ sơ biết nguồn không thống nhất; không sửa chữ truyện.** National Gallery of Art, tiểu sử Bierstadt (chuyến đi miền Tây 1863, vẽ phác ở Yosemite): https://nga.gov/collection/artist-info.6707.html.

## 5. `landmarks_1_23` — Bird's-Eye View of the Great New York and Brooklyn Bridge, and Grand Display of Fireworks on Opening Night...May 24, 1883

- Tác giả: anonymous (`creator.anonymous` = true — bản in không ghi họa sĩ; nhà xuất bản A. Major, New York); năm sáng tác 1883; nguồn: The Metropolitan Museum of Art, Object Number 54.90.709 (record 341751), Public Domain (trang record ghi "Public Domain"; căn cứ CC0 là chính sách Open Access của The Met) — https://www.metmuseum.org/art/collection/search/341751
- **Truyện này soạn ngày 29/12/2026 ở bước contract. Paul ĐÃ DUYỆT truyện này cùng 4 truyện trên qua chat 30/12/2026 (ghi nhận `8213063796`, toàn văn chữ đã duyệt tại `8213207120`, chưa phải §0) — chữ ở mục này là nguyên văn đã duyệt tại `8213207120`, thay bản nháp 107 từ soạn ngày 29/12/2026.**

**text.en (103 từ) — ĐÃ DUYỆT (Paul duyệt nguyên văn qua chat 30/12/2026, ghi nhận `8213063796`, toàn văn tại `8213207120`, chưa phải §0)**

Fireworks burst above the East River on the night of 24 May 1883, celebrating the opening of the great bridge between New York and Brooklyn. This colour lithograph, published by A. Major, shows the two stone towers, crowded decks, horse-drawn carriages and ships gathered below. The bridge was then the longest suspension bridge in the world, and more than 150,000 people crossed during its first day. It gave the two cities their first bridge across the river. Its designer, John Roebling, died before building began; his son Washington and daughter-in-law Emily carried the work through. Look for the fireworks rising from both towers.

**text.en_word (8 token) — ĐÃ CHỐT (Paul duyệt nguyên văn qua chat 30/12/2026, ghi nhận `8213063796`, toàn văn tại `8213207120`, chưa phải §0)**

The Brooklyn Bridge wears a crown of fireworks.

Câu chốt này thay câu nháp soạn cùng truyện 29/12/2026 (11 token).

**Nguồn truy vết:** The Met, Object Number 54.90.709 (record 341751): tiêu đề, nhà xuất bản A. Major, năm 1883, in thạch bản màu — trang record ở trên. (trang record chỉ ghi nhà xuất bản A. Major, không ghi họa sĩ — đối chiếu với ảnh chụp trang record (R4): khớp `creator.name` = "anonymous" của record.) The Met, Object 54.90.779 (record 341752), bản in cùng sự kiện: 150.300 người và 1.800 xe qua cầu trong ngày đầu; đường bộ duy nhất nối Manhattan với Brooklyn lúc mở; pháo hoa đêm khai trương — https://www.metmuseum.org/art/collection/search/341752. Smithsonian National Postal Museum: cầu mở 24/5/1883, là cầu treo dài nhất thế giới khi mở, cầu đầu tiên nối Manhattan–Brooklyn — https://postalmuseum.si.edu/exhibition/america%E2%80%99s-mailing-industry-industry-segments-financial-services-industry/jpmorgan-chase. ASCE, hồ sơ Brooklyn Bridge (cầu treo dài nhất thế giới lúc xây; John Roebling mất trước khi khởi công, Washington và Emily làm tiếp): https://www.asce.org/about-civil-engineering/history-and-heritage/historic-landmarks/brooklyn-bridge. Smithsonian: John A. Roebling thiết kế, con trai Washington phụ trách thi công với sự giúp sức của vợ Emily Warren Roebling — https://postalmuseum.si.edu/object/npm_1999.2004.295 và https://www.si.edu/object/siris_sil_1081702. Số người qua cầu ngày đầu: Wikipedia, bài "Brooklyn Bridge" — ngày đầu có 1.800 xe và 150.300 người qua cầu (https://en.wikipedia.org/wiki/Brooklyn_Bridge); HISTORY, "10 Things You May Not Know About the Brooklyn Bridge" — hơn 150.000 người qua cầu trong 24 giờ đầu sau khi cầu mở cho công chúng (https://www.history.com/news/10-things-you-may-not-know-about-the-brooklyn-bridge). Pháo hoa đêm khai trương: chính bản in của The Met (Object 54.90.709) vẽ cảnh pháo hoa đêm mở cầu. (Đính chính theo verdict `8210574136`: câu truy vết trước ghi nguồn của con số này là "hồ sơ kế hoạch thay tranh v9" là sai — kế hoạch v9 không có chuỗi "150.000"; nguồn đúng là các nguồn trên.)

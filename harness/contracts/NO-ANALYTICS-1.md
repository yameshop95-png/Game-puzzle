# Contract NO-ANALYTICS-1 — Erratum S4-01: bỏ Analytics/Firebase toàn bộ, privacy sạch không tracking, trước production

**Trạng thái: CHỜ OPUS SOÁT VÀ PAUL DUYỆT §0.** Chưa duyệt §0 thì không viết PR test.

Nguồn: quyết định của Paul 19:09 18/12/2026, nguyên văn: **"Bỏ Analytics luôn, privacy sạch không tracking"**. Câu này Paul nói ở chat điều phối; theo AGENT-BRIEF §12.6 bản thuật lại không thay comment của chính Paul trên GitHub — §0 chỉ chốt khi Paul tự đăng câu duyệt trên đúng PR/head của contract này. Bổ sung phòng pháp lý 18/12: gỡ **cả `firebase_analytics` LẪN `firebase_core`**, kèm `Firebase.initializeApp()` và meta-data analytics trong manifest, xác nhận trên bản release thật (manifest merge/AAB); bản privacy cuối (không Analytics, 18/12/2026, Part A văn bản đăng + Part B Data Safety 2 loại) là văn bản đích của bước này — bản v3 ngày 13/12 (phần GA4) bị thay thế, không cần v4 riêng. Main nền: `0d47681a7157c775440449fd8eb49dc24b27e728` (sau #170 MENU-TITLE-1 feat + #169 CROP-1 contract). Mười một file then chốt của bước này đã đối chiếu blob SHA với đúng main đó qua GitHub connector 18/12 và khớp cả 11 (`lib/main.dart`, `lib/app.dart`, `pubspec.yaml`, manifest, `ci.yml`, `tool/check_e_step.sh`, `tool/check_release_aab.sh`, `docs/privacy/data_safety.md`, `shelf_folio_test.dart`, `menu_shell_test.dart`, `harness/tests.lock`); mọi số đo dưới đây lấy từ cây đó.

Tên bước theo lệ erratum có tên riêng (SNAP-1, MENU-TITLE-1) chứ không sửa lặng lẽ S4-01: contract S4-01 giữ nguyên làm hồ sơ lịch sử, bước này tuyên bố thay thế nó.

## §0 — Quyết định trình Paul

1. **Gỡ toàn bộ (phương án a), không giữ seam NoOp.** Xóa cả hai gói Firebase, `initializeApp()`, lớp analytics nội bộ (events/service/store decorator/sink Firebase), mọi điểm gọi `log*` trong shell, tham số `analytics` của `MyApp`, và test của lớp đó (§2, §4 kê khai từng file). Lý do bằng số ở §1.3: phần khó của bước (manifest, cổng tĩnh, AAB, privacy, Data Safety) giống hệt nhau ở cả hai phương án; giữ seam chỉ tiết kiệm một diff cơ học trong `lib/app.dart` + 4 file test, đổi lại để tên sự kiện (`app_open`, `paywall_view`…) nằm trong binary phát hành và một bộ test xanh cho tính năng không còn tồn tại — đúng thứ policy mới tuyên bố là không có.
2. **Giữ 3 dòng `tools:node="remove"`** (`com.google.android.gms.permission.AD_ID`, `android.permission.ACCESS_ADSERVICES_AD_ID`, `android.permission.ACCESS_ADSERVICES_ATTRIBUTION`), **bỏ 3 meta-data analytics chết**. Lý do hai vế: (i) remove-node là khóa, không phải dấu vết SDK — gỡ nó thì bất kỳ SDK nào sau này (kể cả bản nâng cấp RevenueCat) kéo AD_ID vào manifest merge mà không ai tuyên bố; (ii) policy cuối §6 ghi đúng cơ chế này ("the permissions that would grant access to it are explicitly removed from the app") — bỏ node là policy sai chữ. Ba meta-data thì ngược lại: chúng chỉ nói chuyện với SDK đã gỡ, giữ lại là khai một SDK không tồn tại.
3. **minSdk giữ 24.** Nó vào repo vì `firebase_core` 5.2.0, nhưng hạ xuống là mở API 21–23 chưa từng test (nhánh native SNAP-1 viết cho 24+, cổng máy thật là A23 Android 14) để đổi lấy một dải máy không đo được, ngay trước production. Chỉ comment trong gradle đổi lý do.
4. **Bảng quyền sau gỡ là số đo, không phải số đoán.** Bảy quyền hiện tại có ba quyền nguồn Firebase/Play-services (`ACCESS_NETWORK_STATE`, `WAKE_LOCK`, `BIND_GET_INSTALL_REFERRER_SERVICE` — bảng S4-02 ghi vậy) có thể rụng theo SDK. Contract không ghim "đúng 7" hay bất kỳ con số nào trước: tập quyền merged đo được phải là **tập con của 7 quyền hiện tại**, chứa tối thiểu `INTERNET`, `com.android.vending.BILLING`, `VIBRATE`, vắng cả 3 quyền đã gỡ; quyền nào ngoài 7 quyền cũ xuất hiện là DỪNG xin phân xử. Tập đo được đó mới thành `expected_perms` của cổng AAB và bảng trong `data_safety.md`, mỗi quyền còn lại ghi thư viện nguồn từ manifest-merger report, không đoán.
5. **URL privacy trong app đổi cùng bước** từ `https://paperfox-jigsaw-puzzles-67b64.web.app/privacy-policy` sang `https://paperfoxtail.com/privacy/`. Hàng Privacy của Menu hiện mở bản policy cũ có GA4 (`lib/services/external_link_service.dart:9`, đúng một chỗ); để nguyên là app sạch trỏ vào văn bản bẩn. Đây là điểm phát sinh từ đối chiếu policy cuối, trình Paul duyệt cùng §0.
6. **Cổng thứ tự phát hành (§8):** Data Safety 2-loại chỉ nộp khi build đã gỡ Firebase là bản phát hành; policy không đăng với ngày hiệu lực còn là placeholder; bước này không đụng Play Console.

## §1 — Hiện trạng đo được (main 0d47681a)

### 1.1 Analytics chết từ đầu, SDK thì còn

Không có `google-services.json` trong repo, không plugin google-services trong gradle. `lib/main.dart` gọi `Firebase.initializeApp()` trong try/catch (comment của chính code: "there is deliberately no provider config file"), khởi tạo fail, `defaultAnalyticsService()` đòi `kReleaseMode && Firebase.apps.isNotEmpty` nên không bao giờ đúng và luôn trả `NoOpAnalyticsService`. Tức chưa từng có sự kiện nào rời máy; cái còn lại là hai SDK trong gói phát hành, một `await` fail trên đường khởi động, meta-data trong manifest, và hồ sơ privacy/Data Safety khai một hệ thống thu thập không chạy. Điều kiện cứng của pháp lý vẫn áp nguyên: gỡ nửa vời (để `firebase_core`) là không đạt, bất kể nó có cấu hình để liên lạc hay không.

### 1.2 Firebase chỉ phục vụ analytics

`firebase_core: 5.2.0` + `firebase_analytics: 13.1.0` (pubspec.yaml dòng 47–48, pin cứng). Import duy nhất trong lib/: `lib/main.dart:1` (core) và `lib/services/firebase_analytics_service.dart` (cả hai). Không Crashlytics/Auth/Firestore/Remote Config ở đâu. `pubspec.lock` kéo theo 4 gói transitive nữa (`firebase_analytics_platform_interface`, `firebase_analytics_web`, `firebase_core_platform_interface`, `firebase_core_web`) — tổng 6 mục firebase phải vắng sau gỡ. `GeneratedPluginRegistrant` Android và iOS đều đăng ký hai plugin. iOS không có `Podfile` trong repo. Code không gọi `Purchases.logIn()`/`setUserId`/`setUserProperty` ở đâu (grep lib/ rỗng) — RevenueCat chỉ dùng ID ẩn danh, khớp policy cuối §2.

### 1.3 Hai phương án, đếm thật

| | (a) Gỡ toàn bộ | (b) Gỡ SDK, giữ seam NoOp |
|---|---|---|
| lib/ xóa | 4 file, 374 dòng (`analytics_events.dart` 94, `analytics_service.dart` 167, `analytics_store_decorator.dart` 51, `firebase_analytics_service.dart` 62) | 1 file, 62 dòng |
| `lib/app.dart` | 37 dòng nhắc analytics: 2 import, field+tham số `MyApp`, `_analytics`, decorator quanh store, **10 điểm gọi `log*`** (app_open 1, theme 1, puzzle_start 5, puzzle_complete 2, paywall 1), tham số luồn qua 5 hàm phụ | không đụng |
| `lib/main.dart` | import + try/catch init + `analytics:` | giống (a) trừ `analytics:` thành NoOp tường minh hoặc bỏ |
| Test khóa | xóa 2 file (16 ca, 67 `expect`, 832 dòng) + helper 58 dòng; sửa 4 file khóa (§4.2) | không đụng test analytics |
| Manifest, gradle, cổng tĩnh S4-01/S4-02, cổng AAB, ci.yml dòng 63, 3 file privacy, bundled copy, Data Safety | **giống hệt (b)** | **giống hệt (a)** |
| Binary phát hành | không chuỗi sự kiện, không lớp analytics | còn `app_open`/`theme_selected`/`paywall_view`… và code ghi sự kiện vào NoOp |
| Nợ để lại | không | seam chết có tên + 16 ca test xanh rỗng cho tính năng đã bỏ, phải gỡ ở một bước sau với đúng diff này |

Rủi ro của (a) trước production (~23–24/12) nằm ở `lib/app.dart`, và nó cơ học: hành vi chạy thật hôm nay đã là NoOp nên gỡ điểm gọi không đổi hành vi theo cấu tạo; decorator store chỉ chuyển tiếp outcome nguyên vẹn (đọc code: `purchase`/`restore` trả đúng outcome của inner) nên `_storeService` = inner trực tiếp là tương đương; trình biên dịch bắt mọi tham số sót. Rủi ro thật là **làm yếu test** ở 4 file khóa dùng sự kiện làm bằng chứng hành vi khác — §4.2 ghim assert thay thế cho từng chỗ, không cho xóa lặng lẽ. Coverage cổng là `lib/engine` ≥ 80% (thresholds.yaml) nên xóa test services/app_shell không chạm ngưỡng. Kết luận (a), trình Paul ở §0.1.

### 1.4 Các cổng sẽ đỏ khi gỡ (phải viết lại, không lách)

- `tool/check_e_step.sh` nhánh **S4-01** (dòng ~1648): đòi 9 file analytics tồn tại, ID UNIT-AN/WID-AN, hai pin firebase, 3 meta-data `false`, literal tên sự kiện chỉ ở `analytics_events.dart`, `analytics:` trong `lib/main.dart`.
- Nhánh **S4-02** (~1775): đòi `data_safety.md` liệt kê 7 sự kiện (và đối chiếu `analytics_events.dart`), 6 khóa tham số, 4 loại dữ liệu gồm "Approximate location"/"App interactions", 5 sự kiện tự động của SDK, "App Instance ID"/"Firebase Installation ID", URL web.app đúng 1 lần trong lib/, tiêu đề SA-PP-5 cũ (`## Data we collect`, `## How we use data`, `## Third parties`, `## Advertising`, `## Security`, `## Data retention and deletion`, `## Children`, `## Changes to this policy`, `## Contact`), iOS draft có "Coarse Location".
- `.github/workflows/ci.yml` **dòng 63**: grep 3 meta-data analytics trong manifest merge — gỡ meta-data là grep không khớp và bước CI đỏ. ci.yml sửa qua Chrome của Paul theo lệ (§7), không tự sửa trong PR nào của bước này.
- `tool/check_release_aab.sh`: `expected_meta` đòi 3 meta-data `false`, `expected_perms` đúng 7, thông báo "exactly 7 permissions, 3 analytics meta-data false". `docs/release/build_release.md` dòng 110–111 ghi cùng hai câu.
- Nhánh S4-03 đòi `docs/privacy/privacy_policy.md` còn chữ "Auto Backup" — policy cuối §2 có, giữ nguyên cổng này.
- `test/features/privacy/privacy_policy_test.dart` **không** đọc policy thật: nó render `samplePolicy` cố định trong test (dòng 68–75, có `## Data we collect` và "Anonymous usage data only.") và golden theo mẫu đó. File này không phải bằng chứng về văn bản phát hành và bước này **không sửa nó**; văn bản thật được khóa bằng cổng tĩnh §7. Ghi rõ để không ai tưởng test xanh nghĩa là policy đã sạch.

## §2 — Hành vi sau erratum

### 2.1 Code và gói

- `pubspec.yaml`: bỏ hai dòng firebase + khối comment pin; `pubspec.lock` sinh lại bằng `flutter pub get`, vắng cả 6 mục firebase ở §1.2, không gói nào khác đổi phiên bản (diff lock kê khai từng mục; phát sinh đổi phiên bản là dừng báo, không nhận lặng lẽ).
- Xóa `lib/services/analytics_events.dart`, `analytics_service.dart`, `analytics_store_decorator.dart`, `firebase_analytics_service.dart`.
- `lib/main.dart`: bỏ import firebase + `firebase_analytics_service.dart`, bỏ try/catch `Firebase.initializeApp()`, bỏ `analytics:`, comment đầu file viết lại đúng sự thật. Thứ tự khởi động còn lại không đổi (config → RevenueCat → theme/sound/splash/menu → runApp); không thêm việc gì vào đường khởi động nhân dịp này.
- `lib/app.dart`: bỏ 2 import, field/tham số `analytics` của `MyApp`, `_analytics`, 10 điểm gọi `log*`, tham số analytics của 5 hàm phụ và mọi đối số truyền xuống; `_storeService` là `widget.storeService ?? RevenueCatStoreService(...)` trực tiếp. Comment nhắc S4-01/analytics ở các điểm đó bỏ hoặc viết lại theo hành vi còn lại (vd `_openStore` vẫn là cửa duy nhất vào store, lý do nay là điều hướng, không phải đếm lượt xem).
- Comment sót ngoài shell cũng sạch để cổng §7 grep được một nghĩa: `lib/services/sound_service.dart` (tiền lệ AnalyticsService/NoOpAnalyticsService), `menu_settings_store.dart:51`, `sound_settings_store.dart:30`, `lib/theme/theme_mode_store.dart:29` ("fires no analytics event"). Sau bước, `grep -ri 'analytics\|firebase' lib/` rỗng.
- `lib/main_fake_store.dart` không nhắc analytics (kiểm 18/12) — chỉ biên dịch lại, không sửa trừ khi trình biên dịch đòi.
- `GeneratedPluginRegistrant` Android + iOS sinh lại bằng công cụ Flutter, không sửa tay; cả hai vắng firebase. Nếu công cụ không sinh lại registrant iOS trên máy build hiện có thì ghi rõ trong PR feat và để cổng §7 bắt — không sửa tay file generated để qua cổng.
- `lib/services/external_link_service.dart`: `privacyPolicyUrl` = `https://paperfoxtail.com/privacy/`, vẫn đúng một chỗ trong lib/.

### 2.2 Manifest và gradle

- Giữ 3 remove-node (§0.2), bỏ 3 meta-data, comment manifest viết lại: khóa AD_ID đứng độc lập, không còn nhắc SDK analytics như một thứ đang có. `VIBRATE` và mọi dòng khác không đổi; không `<queries>` mới, không `allowBackup` (SA-RL-4 giữ).
- `android/app/build.gradle.kts`: `minSdk = 24` giữ, comment đổi thành lý do §0.3 (sàn đã test, SNAP-1 native viết cho 24+), không còn "firebase_core requires".
- Không thêm dependency, plugin hay cấu hình build nào khác. Không nâng cấp gói nào nhân dịp này.

### 2.3 Văn bản privacy (đích là bản cuối 18/12, không tự soạn lại)

- `docs/privacy/privacy_policy.md` = **Part A nguyên văn** của bản cuối, với ngày hiệu lực thật thay `[INSERT PUBLICATION DATE]` (§8 ghim cách chốt ngày; placeholder còn trong file là cổng đỏ). `assets/privacy/privacy_policy.md` giống hệt từng byte (SA-PP-1 giữ). Phòng build không sửa chữ pháp lý; lệch giữa văn bản và code phát hiện được thì dừng báo pháp lý, không tự vá một phía.
- Đối chiếu đã làm 18/12, contract ghi để PR feat kiểm lại trên cây sau gỡ: §1/§2 "no analytics or tracking of any kind" + "no analytics, tracking, crash-reporting or diagnostics SDK" (đúng khi §2.1 xong; SDK còn lại là purchases_flutter, drift cục bộ, cupertino_icons, audioplayers, url_launcher); §2 ID ẩn danh RevenueCat + purchase history, không `logIn`; §2 Auto Backup (cổng S4-03); §2 email hỗ trợ điền sẵn phiên bản app/máy/Android (MENU-1, người dùng sửa được trước khi gửi); §6 quyền AD_ID bị gỡ tường minh (§0.2); §9 xóa bằng GPA order ID trong 30 ngày; §11 13+. **Không hứa "no data collected" ở bất kỳ đâu**: RevenueCat vẫn thu ID ẩn danh + lịch sử mua, và mọi văn bản/cổng của bước này phải nói đúng vậy.
- `docs/privacy/data_safety.md` viết lại theo **Part B**: đúng 2 loại (Financial info → Purchase history; Device or other IDs = mã ẩn danh RevenueCat), cả hai Collected không Shared, không ephemeral, Required, mục đích duy nhất App functionality; mã hoá khi truyền Có; không tạo tài khoản, không đăng nhập ngoài; xóa dữ liệu Có với URL `https://paperfoxtail.com/privacy/`; Ads No, Advertising ID No, URL policy mới, 13+; bảng quyền merged là tập đo được §0.4 + 3 quyền đã gỡ. Bỏ hẳn Approximate location, App interactions, bảng sự kiện, FID finding, điều kiện Google signals. File không còn chữ "Firebase".
- `docs/privacy/ios_privacy_manifest.md` (draft, iOS chưa build): `NSPrivacyTracking = false` giữ; bỏ Coarse Location và Product Interaction; còn Purchase History + Device ID (mã ẩn danh RevenueCat), cả hai không linked, không tracking, mục đích App Functionality; ghi rõ bản cuối chốt ở pha iOS đối chiếu privacy manifest của chính RevenueCat. Không tạo `PrivacyInfo.xcprivacy` ở bước này.
- `harness/spec.md` §Analytics và `harness/MUSE_STEPS.md` (dòng "Analytics: Firebase Analytics" + S4-01) thêm ghi chú thay thế trỏ về contract này, không viết lại lịch sử. Contract cũ, `harness/progress.md` cũ giữ nguyên chữ; cổng vắng mặt §7 không quét hồ sơ lịch sử.

### 2.4 Không đổi

Hành vi người dùng nhìn thấy: mọi màn hình, điều hướng, store/mua/khôi phục, tiến độ, âm thanh, rung, splash, theme. Không UI mới, không chữ trong app đổi trừ đích của hàng Privacy. Dữ liệu trên máy và schema không chạm. Giá/product ID/entitlement không chạm.

## §3 — Ngoài phạm vi

Play Console mọi mục (Data Safety, Store settings URL, upload) — §8 chỉ liệt kê và ghim thứ tự; đăng policy lên paperfoxtail.com (phòng ASO/pháp lý); xóa project Firebase/GA4 phía Google hay trang web.app cũ (việc tài khoản của Paul, làm sau khi build sạch đã phát hành); crash reporting hay analytics thay thế dưới bất kỳ tên nào; hạ minSdk; nâng cấp dependency; iOS build; CROP-1/PLAY-1/SHELF-VIS-1 và mọi việc đang xếp hàng khác; sửa `privacy_policy_test.dart` hay golden của nó.

## §4 — Test (viết trước, khóa hash)

### 4.1 Ca mới — vắng mặt, đỏ theo thiết kế

Một file test mới (đề xuất `test/no_analytics/no_analytics_test.dart`, đọc file repo bằng `dart:io` như các test tĩnh hiện có), ID `NA1-T1-01…`, mỗi ca một nghĩa:

1. `pubspec.yaml` và `pubspec.lock` không có `firebase` (không phân biệt hoa thường).
2. `lib/` đệ quy: không `firebase`, không `analytics`; 4 file §2.1 không tồn tại.
3. Manifest nguồn: 3 remove-node đúng 1 lần mỗi quyền; 3 meta-data analytics vắng; `VIBRATE` còn.
4. `privacyPolicyUrl` là URL mới và chuỗi web.app vắng trong lib/ + docs/privacy/.
5. `docs/privacy/privacy_policy.md` == `assets/privacy/privacy_policy.md` từng byte; không `[INSERT`; có các tiêu đề Part A (§7 liệt kê); không `Firebase`, không `Google Analytics`.
6. `data_safety.md`: có 2 loại Part B + URL xóa; không `Firebase`, không "Approximate location", không "App interactions", không "App Instance ID".
7. lib/ không `logIn(` của purchases (khóa ID ẩn danh mà policy hứa).

Ghi rõ trong PR test: test đọc source **không** chứng minh gói phát hành sạch — SDK có thể vào qua transitive native mà source không thấy. Kết quả chỉ cổng AAB/manifest merge §6 quyết (bài học cơ chế-vs-kết quả của SHELF-VIS-1/SNAP-1).

### 4.2 Sửa-khóa kê khai từng file (5 file, ID giữ nguyên)

Xóa khỏi khóa: `test/features/app_shell/analytics_flow_test.dart` (9 ca WID-AN), `test/services/analytics_service_test.dart` (7 ca UNIT-AN), `test/helpers/fake_analytics.dart`. `harness/tests.lock` bỏ 3 dòng đó, khóa lại 5 file dưới + file mới. Không ca nào khác bị xóa; ID của ca sửa giữ nguyên, tên ca đổi theo hành vi còn lại.

1. **`test/features/app_shell/unlock_flow_test.dart` — INT-UL-07** (2 assert `paywall_view`): hành vi thật đã có assert UI (`StoreScreen` đúng một khi chạm thẻ khóa, `ModeSelectScreen` khi chạm thẻ mở). Thay bằng: sau khi quay lại và chạm thẻ mở, `StoreScreen` `findsNothing`. Bỏ tham số analytics của helper pump + 2 import.
2. **`test/features/theme_select/shelf_folio_test.dart` — UI5-T1-22** (phần (i) 6 assert `theme_selected`, phần (iii) 2): đây là chỗ mất phủ thật nếu xóa lặng lẽ, nên (i) viết lại bằng bề mặt nhìn thấy — chạm Animals thì thẻ `a1p1` hiện; chạm Landscapes khi Animals đang mở thì thẻ `landscapes_1_01` hiện **và** thẻ `a1p1` vắng; chạm Landscapes lần nữa (đóng) thì thẻ `landscapes_1_01` vắng. Phần (ii) callback không đụng. Phần (iii) bỏ đếm sự kiện, giữ nguyên 3 assert đường về (Shelf, thẻ đã đóng dấu, đếm folio mới). Bỏ tham số analytics của `_pumpApp` + 2 import.
3. **`test/app_shell/menu_shell_test.dart` — MENU-T1-52** (1 assert `paywall_view`): bỏ assert sự kiện; `MenuStoreScreen` đúng một, mua xong "Owned", đường về mở khóa đã phủ hành vi. Bỏ 2 import.
4. **`test/app_shell/theme_mode_startup_test.dart` — UI2-T4-09** (2 assert sink + 4 chỗ truyền `NoOpAnalyticsService`): ca giữ lại thành đường UI thật Home → Menu → Setting → Dark mode thì app tối; bỏ sink, tham số analytics của helper và 2 import. (Tính "không sự kiện nào" nay là thuộc tính của cả app, khóa ở §4.1/§6, không phải của ca này.)
5. **`test/features/menu/menu_screen_test.dart`** (dòng 479): URL kỳ vọng đổi sang `https://paperfoxtail.com/privacy/`; không gì khác.

Bỏ tham số `analytics:` khỏi lời gọi `MyApp` trong test vẫn biên dịch được trên lib/ cũ (tham số tùy chọn), nên PR test không đỏ vì lỗi biên dịch — đúng §12.3 mà không cần stub. Đỏ theo thiết kế ở PR test, kê khai đủ: **Unit tests** đỏ đúng các ca NA1-T1 + ca URL của `menu_screen_test.dart`, mọi ca khác xanh (kể cả 4 ca sửa ở trên — hành vi chúng assert đang đúng hôm nay); **Static gates** đỏ ở nhánh S4-01 (file analytics test đã xóa) và không chạy tiếp được các nhánh sau trong cùng bước CI, nên PR test phải kèm bằng chứng chạy cục bộ từng nhánh còn lại để Opus thấy không có đỏ nào khác nấp sau S4-01. Đỏ ngoài danh sách này là lỗi của PR test, không phải "đỏ theo thiết kế".

### 4.3 Mutant bắt buộc (§12.2, chạy trước khi nộp feat)

Mỗi mutant phải đỏ đúng ca/cổng nêu tên, hoàn nguyên và đối chiếu hash sau mỗi mutant: (i) thêm lại `firebase_core` vào pubspec.yaml → NA1-T1-01 đỏ; (ii) thêm lại một meta-data analytics vào manifest → ca manifest + cổng AAB đỏ; (iii) bỏ một remove-node AD_ID → ca manifest đỏ (kể cả khi manifest merge vẫn sạch vì không SDK nào kéo nó — khóa phải được test, không phải kết quả hôm nay); (iv) URL cũ web.app → ca URL + `menu_screen_test` đỏ; (v) placeholder `[INSERT PUBLICATION DATE]` trở lại policy → ca policy đỏ; (vi) sửa một byte bundled copy → ca byte-identical + cổng S4-02 đỏ; (vii) `Purchases.logIn(...)` trong lib/ → ca 7 đỏ; (viii) một điểm gọi `log*`/lớp analytics dựng lại trong lib/ → NA1-T1-02 đỏ.

## §5 — Thứ tự chồng và cơ học đẩy

Contract → test → feat như lệ. Hai điểm cơ học ghi trước để không vỡ giữa chừng: (i) connector `push-files` **không xóa file được** — 3 file test xóa ở PR test và 4 file lib xóa ở PR feat đi bằng `delete_file` của connector hoặc đẩy từ PC của Paul, và PR phải kê khai đường đã dùng; nhánh xếp chồng dựng từ diff đầy đủ so với base, đối chiếu cây remote sau mỗi lần đẩy (bài học PR #135/#139). (ii) ci.yml chỉ sửa qua Chrome của Paul trên nhánh feat (§7), sau khi feat đã có cây sạch để CI đo đúng.

## §6 — Nghiệm thu

- **6.1 Gói phát hành thật (cổng kết quả).** Trên `.aab` release của head feat (job Release AAB và/hoặc bản build ký thật nếu có): manifest merge của base module — tập quyền đúng §0.4, 3 quyền đã gỡ vắng, 3 meta-data analytics vắng, không thành phần nào tên chứa `firebase` hay `google_analytics` (provider/service/receiver/meta-data); `libapp.so` cả 3 ABI vắng `paywall_view`, `theme_selected`, `puzzle_start`, `puzzle_complete`, `app_open` và URL web.app, có URL privacy mới; mục trong bundle không có file firebase. Chuỗi `firebase` thô trong dex/binary **không** tự động là đỏ (SDK mua hàng có thể nhắc tên trong chuỗi tích hợp) nhưng phải kê khai từng chỗ khớp kèm nguồn; lớp `com/google/firebase/…` thật trong dex là đỏ. Kích thước tải (`get-size total` MAX) ghi trước/sau cùng phương pháp; khởi động nguội chỉ ghi nếu đo được cùng máy cùng cách, không ghim ngưỡng và không tuyên bố "nhanh hơn" nếu không có số.
- **6.2 Máy thật A23.** Cài bản sau gỡ đè lên dữ liệu hiện có: tiến độ/cài đặt giữ nguyên; mở nguội vào Home; chơi và hoàn thành một puzzle; mở store từ thẻ khóa và từ Menu, trạng thái sở hữu đúng, Restore không lỗi; hàng Privacy mở `https://paperfoxtail.com/privacy/` (chỉ nghiệm thu đích khi trang đã sống, §8); không crash. Không bề mặt UI nào đổi nên không có vòng light/dark hay ba bề rộng mới; spot-check Home + Menu ở mode Paul đang dùng và ghi rõ vậy, không tuyên bố đã test cả hai mode. Bằng chứng đăng lên PR/issue chỉ dòng đã lọc như SNAP-1 §6.2(d): không serial, IMEI, Android ID, tài khoản, MAC, không nguyên logcat.
- **6.3 Suite.** Analyze sạch, toàn bộ suite xanh với số ca kê khai trước/sau (giảm đúng 16 ca analytics, tăng đúng số ca NA1), `verify_tests_lock` OK, coverage engine không tụt dưới ngưỡng, mọi nhánh `check_e_step.sh` trong CI xanh từng nhánh.

## §7 — Phạm vi file + cổng

- Dự kiến feat: `pubspec.yaml`, `pubspec.lock`, `lib/main.dart`, `lib/app.dart`, `lib/services/external_link_service.dart`, 4 file lib xóa, comment ở `sound_service.dart`/`menu_settings_store.dart`/`sound_settings_store.dart`/`theme_mode_store.dart`, `android/app/src/main/AndroidManifest.xml`, `android/app/build.gradle.kts` (comment), `GeneratedPluginRegistrant` Android+iOS, `docs/privacy/` cả 3 file, `assets/privacy/privacy_policy.md`, `docs/release/build_release.md`, `tool/check_release_aab.sh`, `tool/check_e_step.sh`, `harness/spec.md`, `harness/MUSE_STEPS.md`, `harness/progress.md`. Ngoài danh sách này là dừng kê khai trước khi sửa.
- `tool/check_e_step.sh`: nhánh **S4-01** thành ghi chú thay thế (in rõ bị NO-ANALYTICS-1 thay, không assert tính năng đã bỏ — cổng thật nằm ở nhánh mới, không để hai bản sự thật); nhánh **S4-02** viết lại theo §2.3 (3 file docs + màn privacy + bundled byte-identical + URL mới đúng 1 lần trong lib/ + 2 loại dữ liệu + bảng quyền đo được và 3 quyền đã gỡ + tiêu đề Part A + iOS không Coarse Location); nhánh **NO-ANALYTICS-1** mới assert tối thiểu §4.1 ở tầng tĩnh cộng: `minSdk = 24`, không `google-services` trong gradle, ID NA1 khai đúng một lần, 4 file lib + 3 file test đã xóa vắng mặt, registrant vắng firebase. Tiêu đề Part A ghim nguyên văn: `## 1. Who we are`, `## 2. The information we collect and hold`, `## 3. How we collect and hold information`, `## 4. Why we collect, use and disclose information`, `## 5. Who processes information on our behalf (third parties)`, `## 6. Advertising`, `## 7. Disclosure to overseas recipients`, `## 8. Security`, `## 9. Data retention and deletion`, `## 10. Accessing and correcting your information`, `## 11. Children`, `## 12. Complaints`, `## 13. Changes to this policy`, `## 14. Contact us`, kèm `PaperFoxtail`, `PaperFox Jigsaw Puzzles`, `Auto Backup`, `RevenueCat`.
- `tool/check_release_aab.sh`: `expected_perms` = tập đo được §0.4; 3 meta-data analytics chuyển từ "phải có false" thành **phải vắng**; thêm kiểm thành phần manifest chứa `firebase`/`google_analytics` và chuỗi sự kiện/URL trong `libapp.so` theo §6.1; mọi thông báo và comment đầu file viết lại đúng (không còn "exactly 6"/"3 analytics meta-data false" sót).
- **ci.yml qua Chrome của Paul theo lệ, trên nhánh feat:** (i) dòng 63 bỏ grep meta-data kiểu "phải khớp", thay bằng kiểm vắng mặt có đỏ thật (meta-data analytics hay thành phần firebase xuất hiện trong manifest merge debug là `exit 1`, vắng thì in một dòng xác nhận) — không thay bằng `|| true` câm; (ii) thêm `bash tool/check_e_step.sh NO-ANALYTICS-1` vào bước S4 pre-checks. Bản ci.yml soạn sẵn, kiểm YAML + sha256 trước, đọc ngược remote từng byte sau commit như lệ. PR contract và PR test không đụng ci.yml.

## §8 — Điều kiện merge và cổng thứ tự phát hành

Lệ chung: contract Opus OK + Paul duyệt §0 bằng comment của chính Paul trên đúng head; test khóa + Opus OK; feat suite xanh, diff test/lock rỗng trừ kê khai, CI 5/5 trên head cuối (gồm ci.yml qua Chrome), Opus OK + duyệt code-owner đủ 3 khóa → Claude merge (Claude hết usage thì chế độ Opus API theo điều phối, vai merge không tự đổi). Xong bước: Step 9 trên main + §6.1/§6.2.

Thứ tự cứng, không đảo:

1. **Ngày hiệu lực chốt trước head feat cuối.** Ngày đó là ngày policy đăng thật lên `https://paperfoxtail.com/privacy/` (pháp lý: không ghi trước ngày dự kiến). Hoặc trang sống trước rồi feat lấy đúng ngày đó, hoặc điều phối khóa một ngày đăng và trang sống đúng ngày ấy; feat không merge với placeholder và không merge với ngày đoán.
2. **Trang policy sống và kiểm được** (200, văn bản khớp Part A + ngày) trước khi bản build chứa URL mới đi tới người dùng ngoài nội bộ. Policy lên trước build sạch là chấp nhận được theo pháp lý (bản đang chạy không thu gì, chỉ còn SDK chết), chiều ngược lại thì không: app trỏ vào trang chưa có là hỏng thật.
3. **Data Safety 2-loại (Part B) chỉ nộp khi build đã gỡ Firebase là bản phát hành** — không nộp theo lịch, không nộp khi bản trên track phát hành còn SDK. Cùng đợt đó: URL privacy ở Store settings đổi sang `https://paperfoxtail.com/privacy/`, URL xóa dữ liệu cùng địa chỉ, preview kỳ vọng "No data shared with third parties" + Financial info + Device or other IDs + mã hoá khi truyền + xóa được. Bước này không đụng Console; danh sách trên là đầu việc của đợt phát hành, Paul/điều phối thực hiện.
4. **Điều kiện ship production:** không phát hành production với Firebase trong gói, với policy cũ trong app, hay với Data Safety 4-loại đi cùng build sạch. Ba thứ — gói, văn bản, bản khai — phải cùng một sự thật ở thời điểm nộp.

Điểm còn chờ ngoài bước này, ghi để không trôi: dọn project Firebase/GA4 và trang web.app cũ sau phát hành (tài khoản Paul); LAWYER CHECK ba mục của pháp lý (khuyến nghị không chặn ra mắt, quyết định cuối của Paul); số quyền merged thật chỉ biết khi feat build (§0.4 là quy tắc, không phải con số).

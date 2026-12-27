# Build phát hành (.aab) — hướng dẫn cho Paul

Tài liệu của contract S4-03 (SA-RL-9). Bản
phát hành thật ký bằng **upload keystore
của Paul**; CI chỉ build thử bằng keystore
tạm (SA-RL-1) và bản thử đó **không bao
giờ** được upload lên Play.

## 1. Điều kiện tiên quyết

- Máy có **Flutter 3.50.1** và **JDK 21**
  (đúng bộ công cụ CI đang dùng).
- Mã nguồn ở **đúng SHA của main** đã được
  duyệt (build từ commit lạ = bản không
  truy vết được).
- **bundletool**: tải file
  `bundletool-all-1.18.3.jar` từ trang
  phát hành chính thức của Google
  (github.com/google/bundletool, bản
  1.18.3) và đặt đường dẫn vào biến môi
  trường `BUNDLETOOL` khi chạy script
  kiểm ở bước 5.
- **bash và python3** (chỉ để chạy
  script kiểm ở bước 5 trên Windows):
  script là bash và có đoạn python3
  nhúng đọc file ELF. Trên Windows
  dùng **Git Bash** (có sẵn khi cài
  Git for Windows) hoặc **WSL**; python3
  cài từ python.org hoặc Microsoft
  Store. Lưu ý: bản cài python.org trên
  Windows thường chỉ có lệnh `python`
  và `py`, không có `python3` — bản
  Microsoft Store có `python3`, hoặc
  tạo alias `python3` trỏ vào `python`.
  Script gọi đúng tên `python3` nên
  cần lệnh đó chạy được trong Git
  Bash/WSL. Mở Git Bash/WSL tại thư mục
  repo rồi chạy lệnh ở bước 5 y như
  trong tài liệu.

## 2. Tạo upload keystore (làm MỘT lần, ngoài repo)

Chạy `keytool` (có sẵn trong JDK 21),
lưu keystore **ngoài thư mục repo** —
ví dụ `C:\keys\paperfox-upload.jks`:

```
keytool -genkeypair -v ^
  -keystore C:\keys\paperfox-upload.jks ^
  -alias upload -keyalg RSA -keysize 2048 -validity 10000
```

- Mật khẩu: đặt mạnh, lưu trong **trình
  quản lý mật khẩu**. Không dán mật khẩu
  hay file keystore vào issue, PR, chat
  hay bất kỳ đâu trong repo.
- **Sao lưu 2 nơi, trong đó 1 bản
  offline** (USB/ổ cứng rời cất riêng).
- Nhớ kỹ vai trò của file này (§6): đây
  là **upload key** — mất vẫn xin Play
  reset được, nhưng sao lưu tốt thì
  không phải dùng tới thủ tục đó.

## 3. Tạo android/key.properties (ngoài git)

File `android/key.properties` đã được
gitignore; tạo với nội dung (đường
`storeFile` phải là đường **tuyệt đối**,
dùng dấu `/` kể cả trên Windows):

```
storePassword=<mật khẩu kho>
keyPassword=<mật khẩu khóa>
keyAlias=upload
storeFile=C:/keys/paperfox-upload.jks
```

Không có file này, build debug vẫn chạy
bình thường, nhưng mọi lệnh build
release sẽ **fail ngay** với thông báo
trỏ về tài liệu này — đó là cổng an
toàn SA-RL-2, không phải lỗi.

## 4. Build

```
flutter build appbundle --release --obfuscate --split-debug-info=build/symbols
```

Kết quả: `build/app/outputs/bundle/release/app-release.aab`.

**Bản closed track có màn chơi vintage (PR #205):** khi bản tải
lên closed track cần bật màn chơi vintage cho tester, build bằng
lệnh có cờ:

```
flutter build appbundle --release --obfuscate --split-debug-info=build/symbols --dart-define=PAPERFOX_VINTAGE_PLAY=true
```

Cờ mặc định **tắt**: lệnh build thường ở trên (không cờ) cho bản
màn chơi cũ. Chỉ bản closed track được giao đích danh mới dùng
lệnh có cờ; bản production dùng lệnh thường cho tới khi có quyết
riêng. Trước khi upload bản có cờ, mở thử **một ván vintage trên
máy thật** và xác nhận màn chơi vintage hiện đúng (cổng tay, làm
trước và ngoài kiểm chứng ở mục 5).

**Cất symbols:** sao chép cả thư mục
`build/symbols` vào một thư mục **ngoài
repo** đặt tên theo versionCode của bản
đó (ví dụ `paperfox-symbols/1/` cho
versionCode 1). Mỗi versionCode một bộ
symbols riêng — giải mã crash Dart sau
này cần đúng bộ của bản người dùng đang
chạy. versionCode **không bao giờ dùng
lại**: bản upload sau tăng số `+N`
trong `pubspec.yaml` trước khi build.

## 5. Kiểm chứng bản build (bắt buộc trước upload)

```
BUNDLETOOL=C:/tools/bundletool-all-1.18.3.jar bash tool/check_release_aab.sh build/app/outputs/bundle/release/app-release.aab
```

Script kiểm (contract S4-03 SA-RL-5/6/7,
cập nhật NO-ANALYTICS-1 §6.1): tập quyền
merged phải bằng đúng 5 quyền đã ghim trong
`expected_perms` của script (INTERNET,
ACCESS_NETWORK_STATE, VIBRATE, BILLING,
DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION) —
thừa hay thiếu quyền nào cũng đỏ
[manifest-permissions]; 3 quyền đã gỡ
(AD_ID, ACCESS_ADSERVICES_AD_ID,
ACCESS_ADSERVICES_ATTRIBUTION) phải vắng; 3
meta-data analytics cũ phải VẮNG và không
thành phần manifest nào tên firebase/
google_analytics/gms.measurement (manifest
không có ngoại lệ nào); chuỗi sự
kiện đã gỡ + URL web.app cũ = 0 trong
libapp.so, URL privacy mới >= 1;
proguard.map và entry trong bundle: tên gốc
com.google.firebase./gms.measurement. là đỏ,
trừ ngoại lệ hẹp NA1-E-ENC (erratum của
contract NO-ANALYTICS-1 §0.7/§6.1a) — chỉ lớp
có tên gốc bắt đầu đúng
`com.google.firebase.encoders.` (dấu chấm
cuối) và entry khớp toàn chuỗi
`base/root/firebase-encoders(-[a-z0-9]+)*\.properties`
mới được miễn, vì thư viện encoders của
Google datatransport chỉ đến bắc cầu qua Play
Billing (không exclude để bảo vệ mua hàng/
restore); gms.measurement không bao giờ được
miễn. Mọi lần chạy script in các dòng
`ALLOWED (NA1-E-ENC)` kèm toàn bộ danh sách
lớp/entry được miễn, `INFO datatransport`
(số lớp, chỉ thông tin, không ghim) và
`NON-EXEMPT` map/entry (phải bằng 0 mới qua);
package + versionCode khớp
pubspec; minSdk 24; targetSdk ≥ 36; mọi
`.so` 64-bit căn lề PT_LOAD ≥ 16 KB;
kích thước tải ≤ 150 MB; `libapp.so` cả
3 ABI có sentinel Level 1 Pack và không có
"FAKE STORE"; có proguard.map (R8 đã
chạy). Chỉ upload khi script in
`check_release_aab: OK`.

Kiểm thêm chứng thư ký (phải là cert của
upload keystore, không phải khóa debug):

```
keytool -printcert -jarfile build/app/outputs/bundle/release/app-release.aab
```

## 6. Play App Signing — ai giữ khóa nào

- App mới trên Play Console mặc định
  dùng **Play App Signing**: Google giữ
  **khóa ký phát hành cuối** (app
  signing key); keystore ở bước 2 chỉ
  là **upload key** để Play nhận diện
  bản upload là của mình.
- Mất upload key **không** mất app:
  liên hệ Play support, xác minh danh
  tính nhà phát triển và đăng ký upload
  key mới. Mất app signing key mới là
  không cứu được — và khóa đó do Google
  giữ.
- Chỉ upload bản `.aab` đã ký bằng key
  thật ở bước 4 và qua bước 5. Bản CI
  build thử (ký bằng keystore tạm) chỉ
  để kiểm cổng — upload nhầm bản đó sẽ
  đăng ký sai upload key ở lần upload
  đầu.

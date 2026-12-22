#!/usr/bin/env bash
# Release .aab verifier (contract S4-03, SA-RL-5/6/7).
# Usage: tool/check_release_aab.sh <path-to-app.aab>
# bundletool is resolved through $BUNDLETOOL: a path ending in
# .jar is run as `java -jar`, anything else as a command; when
# $BUNDLETOOL is unset, a `bundletool` on PATH is used.
# Checks (any failure exits non-zero with a FAIL message):
#   - manifest (bundletool dump, base module): package,
#     versionCode vs pubspec.yaml, minSdk = 24,
#     targetSdk >= 36, permissions equal to the measured
#     release set expected_perms below (contract
#     NO-ANALYTICS-1 section 0.4: 5 permissions measured
#     19/12/2026 on CI Release of PR #181 head 324c9fa3
#     and on a PC release build; WAKE_LOCK and
#     BIND_GET_INSTALL_REFERRER_SERVICE dropped with the
#     removed SDKs; source library per permission in
#     docs/privacy/data_safety.md from the manifest-merger
#     report; any extra or missing permission fails with
#     [manifest-permissions]),
#     the 3 removed permissions absent, the 3 former
#     tracking meta-data ABSENT, and no manifest
#     component naming firebase / google_analytics /
#     com.google.android.gms.measurement;
#   - every 64-bit .so in the bundle has all PT_LOAD
#     segments aligned >= 16 KB (ELF headers parsed by the
#     embedded python3, no readelf dependency);
#   - download size via build-apks + get-size total:
#     FAIL when MAX > 150 MB;
#   - libapp.so on all 3 ABIs: 'The Level 1 Pack unlocks
#     all remaining prints' >= 1 (sentinel swapped from
#     'No puzzles yet' by the E4(b) ruling, S4-03 §8),
#     'FAKE STORE' == 0, the five removed event strings
#     and the old web.app URL == 0, the new privacy URL
#     >= 1; proguard.map present (R8 ran) with no
#     original class name under com.google.firebase. or
#     com.google.android.gms.measurement., and no bundle
#     entry naming firebase -- with ONE narrow exception
#     (erratum NA1-E-ENC, contract NO-ANALYTICS-1
#     sections 0.7/6.1/6.1a): the Google datatransport
#     encoder library that reaches the bundle only as a
#     transitive dependency of Play Billing
#     (purchases_flutter -> purchases 11.4.3 ->
#     com.android.billingclient:billing 9.1.0 ->
#     datatransport transport-*:3.1.8 ->
#     firebase-encoders{,-json,-proto}; raw
#     dependencyInsight in the feat PR). It is not
#     excluded: it sits on the purchase/restore path and
#     excluding it risks NoClassDefFoundError. The
#     exception is exactly the original-name prefix
#     com.google.firebase.encoders. (trailing dot) and
#     entries fullmatching, case-sensitively,
#     base/root/firebase-encoders(-[a-z0-9]+)*\.properties
#     Every run prints ALLOWED with the full exempt
#     class/entry lists, INFO for the datatransport class
#     count (information only, never pinned), and the
#     NON-EXEMPT map/entry counts; failures carry a
#     reason label ([firebase-in-map],
#     [measurement-in-map], [firebase-entry], manifest).
#     The manifest has NO exception: any firebase /
#     google_analytics / gms.measurement component or
#     meta-data still fails. Positive control for every
#     absence check: the same checks on the pre-removal
#     AAB (main 0d47681a) must count > 0 per item,
#     recorded in the feat PR (section 6.1).
set -u
cd "$(dirname "$0")/.."

fail() {
  echo "FAIL: $1"
  exit 1
}

AAB="${1:-}"
if [ -z "$AAB" ]; then
  fail "usage: tool/check_release_aab.sh <path-to-app.aab>"
fi
if [ ! -f "$AAB" ]; then
  fail "$AAB does not exist"
fi

if [ -n "${BUNDLETOOL:-}" ]; then
  if [ "${BUNDLETOOL%.jar}" != "$BUNDLETOOL" ]; then
    BT_CMD="java -jar $BUNDLETOOL"
  else
    BT_CMD="$BUNDLETOOL"
  fi
elif command -v bundletool >/dev/null 2>&1; then
  BT_CMD="bundletool"
else
  fail "bundletool not found: set BUNDLETOOL to the bundletool .jar (run with java -jar) or a bundletool command"
fi

WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT

# --- manifest checks (SA-RL-5) ---
# shellcheck disable=SC2086
$BT_CMD dump manifest --bundle="$AAB" --module=base > "$WORK/manifest.xml" \
  || fail "bundletool dump manifest failed for $AAB"
MANIFEST_FAILED=0
python3 - "$WORK/manifest.xml" pubspec.yaml << 'PYEOF' \
  || MANIFEST_FAILED=1
import re
import sys
import xml.etree.ElementTree as ET

NS = "{http://schemas.android.com/apk/res/android}"
tree = ET.parse(sys.argv[1])
root = tree.getroot()

errors = []

package = root.get("package")
if package != "com.paperfox.game_puzzle":
    errors.append(f"package is {package!r}, expected 'com.paperfox.game_puzzle'")

with open(sys.argv[2], encoding="utf-8") as fh:
    pubspec = fh.read()
m = re.search(r"^version:\s*\S+\+(\d+)\s*$", pubspec, re.M)
if not m:
    errors.append("pubspec.yaml has no 'version: X.Y.Z+N' line to compare versionCode")
    expected_vc = None
else:
    expected_vc = m.group(1)
version_code = root.get(NS + "versionCode")
if expected_vc is not None and version_code != expected_vc:
    errors.append(f"versionCode is {version_code!r}, expected {expected_vc} from pubspec.yaml")

sdk = root.find("uses-sdk")
if sdk is None:
    errors.append("manifest has no uses-sdk element")
else:
    min_sdk = sdk.get(NS + "minSdkVersion")
    if min_sdk != "24":
        errors.append(f"minSdkVersion is {min_sdk!r}, expected 24")
    target_sdk = sdk.get(NS + "targetSdkVersion")
    if target_sdk is None or int(target_sdk) < 36:
        errors.append(f"targetSdkVersion is {target_sdk!r}, expected >= 36")

expected_perms = {
    "android.permission.INTERNET",
    "android.permission.ACCESS_NETWORK_STATE",
    "android.permission.VIBRATE",
    "com.android.vending.BILLING",
    "com.paperfox.game_puzzle.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION",
}
removed_perms = {
    "com.google.android.gms.permission.AD_ID",
    "android.permission.ACCESS_ADSERVICES_AD_ID",
    "android.permission.ACCESS_ADSERVICES_ATTRIBUTION",
}
actual_perms = set()
# uses-permission-sdk-23 counts too: a permission declared that way
# (even AD_ID) must not slip past the removed/extra checks
# (audit 22/12/2026, goi 5B).
for tag in ("uses-permission", "uses-permission-sdk-23"):
    for el in root.iter(tag):
        name = el.get(NS + "name")
        if name:
            actual_perms.add(name)
for name in sorted(removed_perms & actual_perms):
    errors.append(f"removed permission is present in the manifest: {name}")
print("MEASURED_PERMISSIONS: " + ", ".join(sorted(actual_perms)))
missing = expected_perms - actual_perms
extra = actual_perms - expected_perms
if missing:
    errors.append(f"[manifest-permissions] measured permissions missing from the manifest: {sorted(missing)}")
if extra:
    errors.append(f"[manifest-permissions] permissions outside the measured set (STOP, contract section 0.4): {sorted(extra)}")

removed_meta = {
    "google_analytics_adid_collection_enabled",
    "google_analytics_default_allow_ad_personalization_signals",
    "firebase_analytics_collection_enabled",
}
actual_meta = {}
app = root.find("application")
if app is not None:
    for el in app.iter("meta-data"):
        name = el.get(NS + "name")
        if name:
            actual_meta[name] = el.get(NS + "value")
for name in sorted(removed_meta & set(actual_meta)):
    errors.append(f"removed tracking meta-data is present in the manifest: {name}")
# No component may name the removed SDKs. The Android
# measurement SDK declares components under
# com.google.android.gms.measurement, a name that does
# not contain "firebase" (section 6.1).
for el in root.iter():
    for value in el.attrib.values():
        low = value.lower()
        if ("firebase" in low or "google_analytics" in low
                or "com.google.android.gms.measurement" in low):
            errors.append(f"manifest component names a removed SDK: <{el.tag} ... {value!r}>")

if errors:
    for e in errors:
        print(f"FAIL: {e}")
    sys.exit(1)
print("OK: manifest (package, versionCode, minSdk 24, targetSdk >= 36, exactly 5 permissions equal to the measured expected_perms set, tracking meta-data and components absent)")
PYEOF

# --- bundle content checks (SA-RL-6 alignment, SA-RL-7 strings + R8) ---
BUNDLE_FAILED=0
python3 - "$AAB" << 'PYEOF' || BUNDLE_FAILED=1
import re
import struct
import sys
import zipfile

errors = []
z = zipfile.ZipFile(sys.argv[1])
names = set(z.namelist())

proguard = "BUNDLE-METADATA/com.android.tools.build.obfuscation/proguard.map"
if proguard not in names:
    errors.append(f"{proguard} is missing: R8 minify/shrink did not run (or its map was stripped)")
    print("NON-EXEMPT map: unknown (proguard.map missing)")
else:
    print("OK: proguard.map present (R8 ran)")
    allowed_classes = []
    firebase_bad = []
    measurement_bad = []
    datatransport = []
    for line in z.read(proguard).decode("utf-8", "replace").splitlines():
        # Mapping lines: "original.name -> obfuscated:"
        if " -> " in line and line.rstrip().endswith(":"):
            original = line.split(" -> ", 1)[0].strip()
            # Measurement first, before any exempt branch,
            # so it can never be exempted by mistake
            # (section 6.1). The encoders prefix keeps its
            # trailing dot: com.google.firebase.encodersx.*
            # and a bare com.google.firebase.encoders fail.
            if original.startswith("com.google.android.gms.measurement."):
                measurement_bad.append(original)
            elif original.startswith("com.google.firebase.encoders."):
                allowed_classes.append(original)
            elif original.startswith("com.google.firebase."):
                firebase_bad.append(original)
            if original.startswith("com.google.android.datatransport."):
                datatransport.append(original)
    print(f"ALLOWED (NA1-E-ENC) map classes: {len(allowed_classes)}")
    for c in sorted(allowed_classes):
        print(f"ALLOWED (NA1-E-ENC) map class: {c}")
    print(f"INFO datatransport map classes: {len(datatransport)}")
    print(f"NON-EXEMPT map: {len(firebase_bad) + len(measurement_bad)} "
          f"(firebase {len(firebase_bad)}, measurement {len(measurement_bad)})")
    if firebase_bad:
        errors.append(f"[firebase-in-map] proguard.map still maps non-exempt com.google.firebase. classes: {sorted(firebase_bad)[:10]}")
    if measurement_bad:
        errors.append(f"[measurement-in-map] proguard.map still maps com.google.android.gms.measurement. classes: {sorted(measurement_bad)[:10]}")
    if not firebase_bad and not measurement_bad:
        print("OK: proguard.map has no non-exempt com.google.firebase. / com.google.android.gms.measurement. original")
# Outer selection is case-insensitive (lowered name) so
# Firebase/FIREBASE cannot slip past; the exemption is a
# case-sensitive fullmatch on the original name, so a
# capitalised variant is checked but never exempt (M11).
ENCODERS_ENTRY = re.compile(r"base/root/firebase-encoders(-[a-z0-9]+)*\.properties")
allowed_entries = []
bad_entries = []
for name in sorted(names):
    if "firebase" in name.lower():
        if ENCODERS_ENTRY.fullmatch(name):
            allowed_entries.append(name)
        else:
            bad_entries.append(name)
print(f"ALLOWED (NA1-E-ENC) bundle entries: {len(allowed_entries)}")
for n in allowed_entries:
    print(f"ALLOWED (NA1-E-ENC) bundle entry: {n}")
print(f"NON-EXEMPT entry: {len(bad_entries)}")
for name in bad_entries:
    errors.append(f"[firebase-entry] bundle entry names firebase outside the NA1-E-ENC exemption: {name}")

for abi in ("arm64-v8a", "armeabi-v7a", "x86_64"):
    path = f"base/lib/{abi}/libapp.so"
    if path not in names:
        errors.append(f"{path} is missing from the bundle")
        continue
    data = z.read(path)
    real = data.count(b"The Level 1 Pack unlocks all remaining prints")
    fake = data.count(b"FAKE STORE")
    if real < 1:
        errors.append(f"{path}: 'The Level 1 Pack unlocks all remaining prints' found {real} times, expected >= 1 (wrong app build?)")
    if fake != 0:
        errors.append(f"{path}: 'FAKE STORE' found {fake} times, expected 0 (debug fake store leaked into release)")
    gone_total = 0
    for gone in (b"paywall_view", b"theme_selected", b"puzzle_start",
                 b"puzzle_complete", b"app_open", b"web.app"):
        n = data.count(gone)
        gone_total += n
        if n:
            errors.append(f"{path}: removed string {gone!r} found {n} times, expected 0")
    new_url = data.count(b"https://paperfoxtail.com/privacy/")
    if new_url < 1:
        errors.append(f"{path}: the new privacy URL found {new_url} times, expected >= 1")
    # The OK line used to claim "removed events/old URL x0" without
    # checking the gone strings or the URL count (audit 22/12/2026,
    # goi 5B); only print it when it is actually true.
    if real >= 1 and fake == 0 and gone_total == 0 and new_url >= 1:
        print(f"OK: {path} strings (sentinel x{real}, 'FAKE STORE' x0, removed events/old URL x0, new privacy URL x{new_url})")

for name in sorted(n for n in names if n.endswith(".so")):
    data = z.read(name)
    if len(data) < 64 or data[:4] != b"\x7fELF":
        errors.append(f"{name}: not an ELF file")
        continue
    ei_class = data[4]
    if ei_class != 2:
        # 32-bit .so: listed, but the Play 16 KB rule gates 64-bit only.
        print(f"NOTE: {name} is 32-bit, 16 KB alignment not gated")
        continue
    e_phoff = struct.unpack_from("<Q", data, 0x20)[0]
    e_phentsize = struct.unpack_from("<H", data, 0x36)[0]
    e_phnum = struct.unpack_from("<H", data, 0x38)[0]
    bad = []
    for i in range(e_phnum):
        off = e_phoff + i * e_phentsize
        p_type = struct.unpack_from("<I", data, off)[0]
        if p_type != 1:  # PT_LOAD
            continue
        p_align = struct.unpack_from("<Q", data, off + 0x30)[0]
        if p_align < 16384:
            bad.append(p_align)
    if bad:
        errors.append(f"{name}: PT_LOAD p_align values below 16 KB: {bad}")
    else:
        print(f"OK: {name} 64-bit PT_LOAD alignment >= 16 KB")

if errors:
    for e in errors:
        print(f"FAIL: {e}")
    sys.exit(1)
PYEOF

# Manifest and bundle checks both always run, so a red
# manifest (e.g. the pre-removal positive control, M9)
# still prints the map/entry NON-EXEMPT counts and reason
# labels (section 6.1a). Size is gated only on a clean
# bundle.
if [ "$MANIFEST_FAILED" -ne 0 ] || [ "$BUNDLE_FAILED" -ne 0 ]; then
  fail "release AAB checks failed (manifest_failed=$MANIFEST_FAILED bundle_failed=$BUNDLE_FAILED; see FAIL lines above)"
fi

# --- size check (SA-RL-6) ---
# shellcheck disable=SC2086
$BT_CMD build-apks --bundle="$AAB" --output="$WORK/app.apks" >/dev/null \
  || fail "bundletool build-apks failed for $AAB"
# shellcheck disable=SC2086
SIZE_OUT=$($BT_CMD get-size total --apks="$WORK/app.apks") \
  || fail "bundletool get-size total failed"
SIZE_MAX=$(printf '%s\n' "$SIZE_OUT" | awk -F, 'NR==2 {print $2}' | tr -d ' \r')
case "$SIZE_MAX" in
  ''|*[!0-9]*)
    # A non-numeric value used to fall through the -gt test below
    # and print OK without measuring anything (audit 22/12/2026,
    # goi 5B). Fail closed instead.
    echo "$SIZE_OUT"
    fail "could not parse get-size total output"
    ;;
esac
MAX_BYTES=$((150 * 1024 * 1024))
SIZE_MB=$(python3 -c "print(f'{$SIZE_MAX / 1048576:.1f}')")
echo "Download size (get-size total MAX): $SIZE_MAX bytes ($SIZE_MB MB), limit 150 MB"
# Compare as arbitrary-precision integers via python3: a shell
# -gt silently wraps on values beyond the shell's integer range
# (Fable 7961809459 nit).
if python3 -c "import sys; sys.exit(0 if $SIZE_MAX > $MAX_BYTES else 1)"; then
  fail "download size MAX $SIZE_MAX bytes exceeds the 150 MB limit"
fi
echo "OK: download size within the 150 MB limit"

echo "check_release_aab: OK for $AAB"

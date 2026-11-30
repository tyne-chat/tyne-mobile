#!/usr/bin/env bash
# Builds Tyne for Android (tyne-chat/tyne#993): one script for releases, the Tyne Dev test app and the
# Tyne Test app on Google Play, so all of them come from the same steps wherever they are built (GitHub
# Actions, a maintainer's machine, the agents' sandbox).
#
#   tool/fork_android_build.sh <variant> [--version <name>+<code>] [--out <dir>] [--no-discovery-check]
#
# Variants:
#   release      chat.tyne.app ("Tyne"): an UNSIGNED release APK. The release workflow signs it in a job
#                of its own that runs no repository code; this script never sees Tyne's release key.
#   dev          chat.tyne.app.dev ("Tyne Dev"): a release APK signed with the development key.
#   dev-profile  the same app in Flutter's profile mode (debuggable, for frame timings), development key.
#   test         chat.tyne.app.test ("Tyne Test"): an UNSIGNED App Bundle for Google Play's internal
#                testing track; it is signed with Tyne Test's upload key before the upload.
#
# --version is required for release and test (the code must be above every code that app has used);
# dev and dev-profile default to pubspec's version name and a code counted in minutes since 2026, so
# each build can replace the one before. Outputs go to --out (default build/fork_android/) as
# tyne-<variant>-<name>+<code>.apk or .aab, with a .sha256 file.
#
# Every variant builds the oss profile (tool/configure_build.dart: no Play Billing, no Firebase SDK;
# Google push comes through UnifiedPush's embedded FCM distributor, tyne-chat/tyne#988) in upstream's
# mirror (tool/build_flavor.sh), so the checkout's own profile and pubspec never change.
# android/app/google-services.json must list the variant's application ID: without it the app builds,
# but has no push through Google.
#
# Environment:
#   MEASURE_API_URL, MEASURE_ANDROID_API_KEY_CANARY  crash reports; read for release only (the test
#                     apps send none). Without them a release sends no crash reports, and says so.
#   TYNE_DEV_KEYSTORE, TYNE_DEV_KEYSTORE_PASS_FILE, TYNE_DEV_KEY_ALIAS (default tyne-dev)
#                     the development key, a PKCS12 keystore (dev, dev-profile).
#   PRODUCTION_DISCOVERY_URL  the discovery document a release is checked against (tyne-chat/tyne#459).
# Needs flutter, dart, rustup, rsync, unzip, curl and the Android SDK (ANDROID_HOME).
set -euo pipefail

die() {
  echo "fork_android_build: $*" >&2
  exit 1
}
usage() {
  sed -n '2,/^set -euo/p' "$0" | sed '$d' | sed 's/^# \{0,1\}//' >&2
  exit 2
}

[[ $# -ge 1 ]] || usage
VARIANT="$1"
shift
VERSION=""
OUT_DIR=""
DISCOVERY_CHECK=""
while [[ $# -gt 0 ]]; do
  case "$1" in
    --version) VERSION="${2:-}"; shift 2 ;;
    --out) OUT_DIR="${2:-}"; shift 2 ;;
    --no-discovery-check) DISCOVERY_CHECK=false; shift ;;
    -h | --help) usage ;;
    *) die "unknown argument: $1" ;;
  esac
done

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "${ROOT}"
PROFILE=oss
FLAVOR=canaryUnifiedpush
PROJECT_ARGS=(--android-project-arg=fluxer.fdroid=true) # no signing config: signed after the build
FORMAT=apk
MODE=release
SIGN_DEV=false
case "${VARIANT}" in
  release) APP_ID=chat.tyne.app ;;
  dev) APP_ID=chat.tyne.app.dev; PROJECT_ARGS+=(--android-project-arg=tyneDev=true); SIGN_DEV=true ;;
  dev-profile)
    APP_ID=chat.tyne.app.dev; PROJECT_ARGS+=(--android-project-arg=tyneDev=true); SIGN_DEV=true; MODE=profile ;;
  test) APP_ID=chat.tyne.app.test; PROJECT_ARGS+=(--android-project-arg=tynePlayTest=true); FORMAT=appbundle ;;
  *) usage ;;
esac
[[ -n "${DISCOVERY_CHECK}" ]] || DISCOVERY_CHECK=$([[ "${VARIANT}" = release ]] && echo true || echo false)

# Version name and code.
if [[ -n "${VERSION}" ]]; then
  [[ "${VERSION}" =~ ^([0-9]+\.[0-9]+\.[0-9]+)\+([0-9]+)$ ]] || die "--version must look like 1.2.34+251"
  BUILD_NAME="${BASH_REMATCH[1]}"
  BUILD_NUMBER="${BASH_REMATCH[2]}"
elif [[ "${VARIANT}" = dev || "${VARIANT}" = dev-profile ]]; then
  BUILD_NAME="$(sed -n 's/^version: *\([0-9.]*\).*/\1/p' pubspec.yaml | head -n 1)"
  [[ -n "${BUILD_NAME}" ]] || die "no version in pubspec.yaml"
  BUILD_NUMBER=$((($(date -u +%s) - $(date -u -d 2026-01-01 +%s)) / 60))
else
  die "${VARIANT} needs --version <name>+<code>, above every code ${APP_ID} has used"
fi
(( BUILD_NUMBER > 0 && BUILD_NUMBER <= 2100000000 )) || die "version code ${BUILD_NUMBER} is outside 1..2100000000"

# Preconditions, before the long build.
for tool in flutter dart rustup rsync unzip curl sha256sum; do
  command -v "${tool}" >/dev/null || die "${tool} is not installed"
done
SDK="${ANDROID_HOME:-${ANDROID_SDK_ROOT:-}}"
[[ -n "${SDK}" ]] || die "ANDROID_HOME is not set"
BUILD_TOOLS="$(printf '%s\n' "${SDK}"/build-tools/* | sort -V | tail -n 1)"
[[ -x "${BUILD_TOOLS}/apksigner" ]] || die "no apksigner under ${SDK}/build-tools"
GOOGLE_SERVICES=android/app/google-services.json
[[ -f "${GOOGLE_SERVICES}" ]] || die "${GOOGLE_SERVICES} is missing: the app would have no push through Google"
grep -Eq "\"package_name\"[[:space:]]*:[[:space:]]*\"${APP_ID//./\\.}\"" "${GOOGLE_SERVICES}" ||
  die "${GOOGLE_SERVICES} does not list ${APP_ID} (add the app to the Firebase project, then download it again)"
if [[ "${SIGN_DEV}" = true ]]; then
  [[ -f "${TYNE_DEV_KEYSTORE:-}" ]] || die "TYNE_DEV_KEYSTORE must name the development keystore"
  [[ -f "${TYNE_DEV_KEYSTORE_PASS_FILE:-}" ]] || die "TYNE_DEV_KEYSTORE_PASS_FILE must name its password file"
fi
MEASURE=off
if [[ "${VARIANT}" = release ]]; then
  if [[ -n "${MEASURE_API_URL:-}" && -n "${MEASURE_ANDROID_API_KEY_CANARY:-}" ]]; then
    MEASURE=on
  else
    echo "WARNING: MEASURE_API_URL or MEASURE_ANDROID_API_KEY_CANARY is not set: this release sends no crash reports." >&2
  fi
fi
# Measure settings reach Gradle only through the environment, and only for a release; a measure.properties
# in the checkout (which the mirror copies) is refused rather than silently used.
[[ ! -f android/measure.properties ]] ||
  die "android/measure.properties exists: crash report settings come from the environment (see the header)"
BUILD_ENV=()
if [[ "${MEASURE}" = off ]]; then
  BUILD_ENV=(env -u MEASURE_API_URL -u MEASURE_ANDROID_API_KEY_CANARY -u MEASURE_ANDROID_API_KEY)
fi

echo "==> ${VARIANT}: ${APP_ID} ${BUILD_NAME}+${BUILD_NUMBER}, ${FORMAT}, ${MODE} mode, profile ${PROFILE}, crash reports ${MEASURE}"

# The markdown package's Rust parser builds with the toolchain the fluxer submodule pins.
if [[ -f fluxer/rust-toolchain.toml ]]; then
  (cd fluxer && rustup target add aarch64-linux-android armv7-linux-androideabi x86_64-linux-android >/dev/null)
fi

# The mirror keeps its build folder between runs: clear this variant's outputs, so a failed build can
# never hand on an older one.
MIRROR="${ROOT}/build/flavors/${PROFILE}/src"
FLAVOR_LOWER="$(echo "${FLAVOR}" | tr '[:upper:]' '[:lower:]')"
rm -f "${MIRROR}/build/app/outputs/flutter-apk/app-${FLAVOR_LOWER}-${MODE}.apk"
rm -rf "${MIRROR}/build/app/outputs/bundle"

"${BUILD_ENV[@]}" bash tool/build_flavor.sh "${PROFILE}" build "${FORMAT}" "--${MODE}" --flavor "${FLAVOR}" \
  --target-platform android-arm64 \
  --dart-define-from-file=tool/dart_defines/canary.json --dart-define=PUSH_PROVIDER=unifiedpush \
  --build-name="${BUILD_NAME}" --build-number="${BUILD_NUMBER}" "${PROJECT_ARGS[@]}"

if [[ "${FORMAT}" = apk ]]; then
  BUILT="${MIRROR}/build/app/outputs/flutter-apk/app-${FLAVOR_LOWER}-${MODE}.apk"
else
  BUILT="$(find "${MIRROR}/build/app/outputs/bundle" -name '*.aab' -print -quit 2>/dev/null || true)"
fi
[[ -f "${BUILT}" ]] || die "the build left no output (looked for ${BUILT:-an .aab})"

if [[ "${DISCOVERY_CHECK}" = true ]]; then
  echo "==> Checking this code against production's discovery document (tyne-chat/tyne#459)"
  DISCOVERY_DIR="$(mktemp -d)"
  trap 'rm -rf "${DISCOVERY_DIR}"' EXIT
  DISCOVERY_URL="${PRODUCTION_DISCOVERY_URL:-https://temple.hypersystem.xyz/api/.well-known/fluxer}"
  curl -fsS --max-time 20 -o "${DISCOVERY_DIR}/discovery.json" "${DISCOVERY_URL}" ||
    die "could not fetch ${DISCOVERY_URL}, so this build is not checked"
  (cd "${MIRROR}" && DISCOVERY_DOCUMENT="${DISCOVERY_DIR}/discovery.json" flutter test tool/check_discovery_document.dart) ||
    die "this build cannot parse production's discovery document (tyne-chat/tyne#454)"
fi

OUT_DIR="${OUT_DIR:-${ROOT}/build/fork_android}"
mkdir -p "${OUT_DIR}"
EXT=$([[ "${FORMAT}" = apk ]] && echo apk || echo aab)
OUT="${OUT_DIR}/tyne-${VARIANT}-${BUILD_NAME}+${BUILD_NUMBER}.${EXT}"
cp -f "${BUILT}" "${OUT}"

signature_files() { unzip -Z1 "$1" | grep -c -E '^META-INF/[^/]+\.(RSA|DSA|EC|SF)$' || true; }
if [[ "${SIGN_DEV}" = true ]]; then
  # The same signature scheme as Tyne's releases (v2 only), with the development key.
  "${BUILD_TOOLS}/apksigner" sign --ks "${TYNE_DEV_KEYSTORE}" --ks-pass "file:${TYNE_DEV_KEYSTORE_PASS_FILE}" \
    --ks-key-alias "${TYNE_DEV_KEY_ALIAS:-tyne-dev}" --v1-signing-enabled false --v2-signing-enabled true \
    --v3-signing-enabled false --v4-signing-enabled false "${OUT}"
  "${BUILD_TOOLS}/apksigner" verify "${OUT}" || die "the signed APK does not verify"
  SIGNED="development key, $("${BUILD_TOOLS}/apksigner" verify --print-certs "${OUT}" | sed -n 's/.*certificate SHA-256 digest: //p' | head -n 1)"
elif [[ "${FORMAT}" = apk ]]; then
  # A release must leave here unsigned: only the release workflow's signing job holds the key.
  if "${BUILD_TOOLS}/apksigner" verify "${OUT}" >/dev/null 2>&1 || [[ "$(signature_files "${OUT}")" != 0 ]]; then
    rm -f "${OUT}"
    die "the release APK came out signed; it must be unsigned (is a signing config set?)"
  fi
  SIGNED="unsigned"
else
  [[ "$(signature_files "${OUT}")" = 0 ]] || { rm -f "${OUT}"; die "the App Bundle came out signed; it must be unsigned"; }
  SIGNED="unsigned"
fi

if [[ "${FORMAT}" = apk ]]; then
  BADGING="$("${BUILD_TOOLS}/aapt2" dump badging "${OUT}")"
  grep -q "^package: name='${APP_ID}' versionCode='${BUILD_NUMBER}'" <<<"${BADGING}" ||
    die "the APK is not ${APP_ID} with version code ${BUILD_NUMBER}: $(grep '^package:' <<<"${BADGING}")"
  if "${BUILD_TOOLS}/aapt2" dump xmltree --file AndroidManifest.xml "${OUT}" | grep -q 'InAppBillingService'; then
    die "the APK still queries Play Billing: the ${PROFILE} profile did not take effect"
  fi
  if [[ "${MODE}" = release ]] && grep -q 'application-debuggable' <<<"${BADGING}"; then
    die "a release-mode APK came out debuggable"
  fi
fi

(cd "${OUT_DIR}" && sha256sum "$(basename "${OUT}")" >"$(basename "${OUT}").sha256")
echo "==> ${OUT}"
echo "    ${APP_ID} ${BUILD_NAME}+${BUILD_NUMBER}, ${SIGNED}, crash reports ${MEASURE}, $(du -h "${OUT}" | cut -f1)"
echo "    sha256 $(cut -d' ' -f1 "${OUT}.sha256")"

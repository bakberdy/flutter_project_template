#!/usr/bin/env bash

set -euo pipefail

repository_root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "$repository_root"

# Every run passes the brand values (BrandConfig reads them as defines); a run
# without them sees empty strings. BRAND_FILE picks another brand file, for
# example the dummy brand of test/fixtures/brand/.
brand_file="${BRAND_FILE:-config/brand/brand.production.json}"
if [[ ! -f "$brand_file" ]]; then
  echo "Brand file not found: $brand_file" >&2
  exit 1
fi
brand_file="$(cd -- "$(dirname -- "$brand_file")" && pwd)/$(basename -- "$brand_file")"

# FLUTTER and DART pick the runners. Without them the script uses `flutter` and
# `dart` from the PATH (CI) and falls back to fvm when they are not there.
if command -v flutter >/dev/null 2>&1; then
  FLUTTER="${FLUTTER:-flutter}"
  DART="${DART:-dart}"
else
  FLUTTER="${FLUTTER:-fvm flutter}"
  DART="${DART:-fvm dart}"
fi

flutter_packages=()
dart_packages=()

for package in apps/* modules/* config/brand; do
  if [[ -f "$package/pubspec.yaml" && -d "$package/test" ]]; then
    flutter_packages+=("$package")
  fi
done

for package in packages/*; do
  if [[ -f "$package/pubspec.yaml" && -d "$package/test" ]]; then
    dart_packages+=("$package")
  fi
done

test_suite_count=$((${#flutter_packages[@]} + ${#dart_packages[@]}))
if [[ $test_suite_count -eq 0 ]]; then
  echo "No test suites found."
  exit 0
fi

echo "Running $test_suite_count test suites..."

for package in "${flutter_packages[@]}"; do
  echo
  echo "==> $package"
  # Run inside the package, so only its test/ folder is searched and not the
  # third-party tests that Xcode checks out under build/.
  (
    cd "$package"
    $FLUTTER test --dart-define-from-file="$brand_file"
  )
done

for package in "${dart_packages[@]}"; do
  echo
  echo "==> $package"
  (
    cd "$package"
    $DART pub get
    $DART test
  )
done

echo
echo "All test suites passed."

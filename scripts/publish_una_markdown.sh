#!/usr/bin/env bash
# Publishes packages/una_markdown, or with --dry-run checks that it would.
#
# Pub reads the ignore files of the whole git repository, and una's
# .pubignore leaves packages/ out of una's archive, so una_markdown is
# published from a copy outside the repository.
#
# A dry run builds against the una beside it (pubspec_overrides.yaml), so it
# works before the una it needs is released; a real publish takes una from
# pub.dev, so release una first.
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
stage="$(mktemp -d)/una_markdown"
trap 'rm -rf "$(dirname "$stage")"' EXIT

rsync -a \
  --exclude .dart_tool --exclude build --exclude pubspec.lock \
  --exclude pubspec_overrides.yaml \
  "$root/packages/una_markdown/" "$stage/"

dry_run=false
for arg in "$@"; do
  [[ "$arg" == "--dry-run" ]] && dry_run=true
done
if $dry_run; then
  cat > "$stage/pubspec_overrides.yaml" <<YAML
dependency_overrides:
  una:
    path: $root
YAML
fi

cd "$stage"
flutter pub publish "$@"

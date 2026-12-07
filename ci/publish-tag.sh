#!/bin/sh
# Push the current commit to main together with a new release tag, start the release
# build (build.yml) for that tag and wait for it to finish.
#
# Tags pushed with GITHUB_TOKEN don't trigger other workflows, so build.yml is started
# with workflow_dispatch instead (the calling job needs `actions: write`).
#
# Usage: ci/publish-tag.sh TAG        (needs GH_TOKEN and the usual GITHUB_* variables)
set -eu

tag=$1
repo=$GITHUB_REPOSITORY

git tag -a "$tag" -m "$tag"
# Both refs move or neither does. Fails (and publishes nothing) if main has moved on
# since this run checked it out, or if the tag already exists.
git push --atomic origin HEAD:refs/heads/main "refs/tags/$tag"

gh workflow run build.yml --repo "$repo" --ref "$tag"

run=
for _ in $(seq 36); do
  sleep 5
  run=$(gh run list --repo "$repo" --workflow build.yml --event workflow_dispatch \
          --branch "$tag" --limit 1 --json databaseId --jq '.[0].databaseId // empty')
  [ -n "$run" ] && break
done
[ -n "$run" ] || { echo "::error::The release build for $tag did not start"; exit 1; }

url="$GITHUB_SERVER_URL/$repo/actions/runs/$run"
echo "Release build for $tag: $url"
echo "Release build: [$tag]($url)" >> "${GITHUB_STEP_SUMMARY:-/dev/null}"
gh run watch "$run" --repo "$repo" --exit-status --interval 30 > /dev/null \
  || { echo "::error::The release build for $tag failed: $url"; exit 1; }
echo "Release build for $tag passed"

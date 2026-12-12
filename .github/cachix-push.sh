#!/usr/bin/env bash
# Pushes to the public Cachix cache, except what must not be redistributed: unfree packages and their downloads, the
# Widevine/lacros blobs and Aurora's AVD firmware. Used by CI (the whole store of a fresh runner) and by every host
# (modules/base/nix.nix: the closure of its system profile).
#
# `cachix push` uploads each path's whole closure, so a name filter alone leaks: pushing system-path uploads
# google-chrome with it. Every path that depends on an excluded one is therefore dropped too. Those are aggregates
# (system-path, home-manager files, the toplevel) that build in seconds; the slow builds (niri, fprintd, m1n1, ...)
# don't depend on unfree software and are still pushed. Paths already on cache.nixos.org or noctalia (the cache's
# upstreams) are skipped by Cachix itself. Flake input sources are skipped: public, refetchable, and large.
#
# Usage: cachix-push.sh CACHE [PATH...]   (DRY_RUN=1 lists the paths instead of pushing)
# Without PATHs, pushes every path in the store (CI). With PATHs, only their closures (hosts: never a host's ad-hoc
# builds, which could be private).
set -euo pipefail

cache=$1
shift
exclude='-(claude-code-|claude\.zst$|obsidian-|spotify-|google-chrome|widevine|lacros-|avd-fw-)'

if [ -z "${DRY_RUN:-}" ] && [ -z "${CACHIX_AUTH_TOKEN:-}" ]; then
    echo "No CACHIX_AUTH_TOKEN (e.g. a PR from a fork): not pushing."
    exit 0
fi

if [ $# -gt 0 ]; then
    store=$(nix path-info --recursive "$@")
else
    store=$(nix path-info --all)
fi
store=$(grep -v -e '\.drv$' -e '-source$' <<<"$store" | sort -u)
blocked=$(grep -E -- "$exclude" <<<"$store" || true)
tainted=
if [ -n "$blocked" ]; then
    # shellcheck disable=SC2086 # one path per word
    tainted=$(nix-store --query --referrers-closure $blocked | sort -u)
fi
push=$(comm -23 <(echo "$store") <(echo "$tainted"))

echo "Excluded $(grep -c . <<<"$tainted" || true) paths (unfree or depending on it); pushing from $(grep -c . <<<"$push" || true)."
if [ -n "${DRY_RUN:-}" ]; then
    echo "$push"
else
    echo "$push" | cachix push "$cache"
fi

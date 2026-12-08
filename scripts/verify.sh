#!/usr/bin/env bash
# =============================================================================
# scripts/verify.sh — mechanical acceptance checks for the Nano Banana 3 archive
# =============================================================================
#
# What this script verifies (the archive "contract"):
#
#   README.md            Chinese works list; one "### <title>" heading per post.
#   ARCHIVE.md           Markdown table whose header is exactly
#                        | 帖子 | 项目文件或线索 | 原帖媒体 | 收录情况 |
#   archive-index.json   Machine-readable index. Required top-level keys:
#                        schema_version, collected_at, report_updated_at,
#                        stats, sources, posts
#                        Each posts[] entry carries the 16 fields listed in
#                        REQUIRED_FIELDS below.
#   report.md            Search / research report.
#   media/files/<sha256>.<ext>
#                        Content-addressed blobs. The basename MUST be the
#                        sha256 of the file's own bytes, so corruption or a
#                        renamed/forged file is detectable.
#   previews/<post_id>.gif + previews/<post_id>.webp
#                        Exactly one pair per post that has media.
#
# Design notes:
#   * Plain bash, no network, no package installs.
#   * Written for bash 3.2 (the macOS /bin/bash): no associative arrays,
#     no mapfile, no ${arr[@]} on empty arrays.
#   * JSON is parsed with jq when available; otherwise `python3 -m json.tool`
#     is used to validate syntax only. The per-field checks need jq and will
#     FAIL loudly (not crash) when it is absent.
#   * A missing input file never aborts the run: it produces a FAIL line with
#     a clear reason, so the script is safe to run on an incomplete archive.
#
# Usage:   bash scripts/verify.sh   (or ./scripts/verify.sh after chmod +x)
# Exit:    0 = every check passed, 1 = at least one check failed.
# =============================================================================

set -euo pipefail

# Deterministic sorting / string handling regardless of the user's locale.
export LC_ALL=C

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

FAILED=0
pass() { printf 'PASS: %s\n' "$1"; }
fail() { printf 'FAIL: %s\n' "$1"; FAILED=$((FAILED + 1)); }

# Scratch space for intermediate listings; removed on exit.
TMPD="$(mktemp -d "${TMPDIR:-/tmp}/nb3-verify.XXXXXX")"
trap 'rm -rf "$TMPD"' EXIT

# The 16 fields every posts[] object must contain.
REQUIRED_FIELDS='["post_id","post_url","title","summary","author","group","category","status_zh","media_status","media_reason","media_local","source_archives","web_captures","context_only","external_urls","same_author_reply_links"]'

# The 6 required top-level keys.
REQUIRED_TOPKEYS='["schema_version","collected_at","report_updated_at","stats","sources","posts"]'

HAVE_JQ=0
command -v jq >/dev/null 2>&1 && HAVE_JQ=1
JSON_OK=0

# -----------------------------------------------------------------------------
# Check 1: the four required top-level documents exist and are non-empty.
# -----------------------------------------------------------------------------
missing_docs=""
for f in README.md ARCHIVE.md archive-index.json report.md; do
    if [[ ! -f "$f" ]]; then
        missing_docs="$missing_docs $f(missing)"
    elif [[ ! -s "$f" ]]; then
        missing_docs="$missing_docs $f(empty)"
    fi
done
if [[ -z "$missing_docs" ]]; then
    pass "check 1: README.md, ARCHIVE.md, archive-index.json, report.md all present and non-empty"
else
    fail "check 1: required documents unavailable:$missing_docs"
fi

# -----------------------------------------------------------------------------
# Check 2: archive-index.json parses as JSON.
# -----------------------------------------------------------------------------
if [[ ! -f archive-index.json ]]; then
    fail "check 2: archive-index.json is missing, cannot parse"
elif (( HAVE_JQ )); then
    if jq -e . archive-index.json >/dev/null 2>&1; then
        JSON_OK=1
        pass "check 2: archive-index.json parses as JSON (jq)"
    else
        fail "check 2: archive-index.json is not valid JSON (jq rejected it)"
    fi
elif command -v python3 >/dev/null 2>&1; then
    if python3 -m json.tool archive-index.json >/dev/null 2>&1; then
        JSON_OK=1
        pass "check 2: archive-index.json parses as JSON (python3 fallback)"
    else
        fail "check 2: archive-index.json is not valid JSON (python3 json.tool rejected it)"
    fi
else
    fail "check 2: cannot validate JSON — neither jq nor python3 is installed"
fi

# -----------------------------------------------------------------------------
# Checks 3-8 depend on jq. When jq is absent we still emit one honest FAIL line
# per check instead of crashing, so the RESULT line stays meaningful.
# -----------------------------------------------------------------------------
if (( JSON_OK && HAVE_JQ )); then
    # Normalised views used by several checks.
    # posts.tsv:    post_id <TAB> post_url <TAB> comma-separated-missing-fields
    # media.tsv:    post_id <TAB> media_local entry
    # previews.tsv: post_id <TAB> media_local count
    jq -r --argjson f "$REQUIRED_FIELDS" '
        .posts
        | if type == "array" then .[] else empty end
        | . as $p
        | [ $f[] as $k | select(($p | has($k)) | not) | $k ] as $miss
        | [ ($p.post_id // "" | tostring),
            ($p.post_url // "" | tostring),
            ($miss | join(",")) ]
        | @tsv
    ' archive-index.json > "$TMPD/posts.tsv"

    jq -r '
        .posts
        | if type == "array" then .[] else empty end
        | (.post_id // "" | tostring) as $p
        | (.media_local // []) as $m
        | if ($m | type) == "array"
          then $m[] | [ $p, (. | tostring) ] | @tsv
          else [ $p, "<NOT-ARRAY>" ] | @tsv
          end
    ' archive-index.json > "$TMPD/media.tsv"

    jq -r '
        .posts
        | if type == "array" then .[] else empty end
        | [ (.post_id // "" | tostring),
            ((.media_local // []) | if type == "array" then length else 0 end | tostring) ]
        | @tsv
    ' archive-index.json > "$TMPD/previews.tsv"

    jq -r '
        .posts
        | if type == "array" then .[] else empty end
        | (.post_id // "" | tostring)
    ' archive-index.json | sort -u > "$TMPD/ids.txt"
fi

# -----------------------------------------------------------------------------
# Check 3: required top-level keys present; `posts` is a non-empty array.
# -----------------------------------------------------------------------------
if (( ! JSON_OK )); then
    fail "check 3: cannot evaluate top-level keys (archive-index.json unparseable)"
elif (( ! HAVE_JQ )); then
    fail "check 3: cannot evaluate top-level keys (jq unavailable)"
else
    missing_top="$(jq -r --argjson r "$REQUIRED_TOPKEYS" \
        '[$r[] as $k | select(has($k) | not) | $k] | join(",")' archive-index.json)"
    posts_type="$(jq -r '.posts | type' archive-index.json)"
    posts_count="$(jq -r 'if (.posts | type) == "array" then (.posts | length) else -1 end' archive-index.json)"
    if [[ -z "$missing_top" && "$posts_type" == "array" && "$posts_count" -ge 1 ]]; then
        pass "check 3: all top-level keys present, posts is a non-empty array ($posts_count entries)"
    else
        if [[ -z "$missing_top" ]]; then
            fail "check 3: top-level keys OK but posts is type='$posts_type' / count=$posts_count (need non-empty array)"
        else
            fail "check 3: missing top-level key(s) [$missing_top]; posts type='$posts_type'"
        fi
    fi
fi

# -----------------------------------------------------------------------------
# Check 4: every posts[] object contains every required field.
# -----------------------------------------------------------------------------
if (( ! JSON_OK )); then
    fail "check 4: cannot evaluate post fields (archive-index.json unparseable)"
elif (( ! HAVE_JQ )); then
    fail "check 4: cannot evaluate post fields (jq unavailable)"
else
    bad_post=""
    while IFS=$'\t' read -r pid _purl pmiss; do
        if [[ -n "$pmiss" ]]; then
            bad_post="${pid:-<post with no post_id>} missing [$pmiss]"
            break
        fi
    done < "$TMPD/posts.tsv"
    if [[ -z "$bad_post" ]]; then
        pass "check 4: every post contains all required fields"
    else
        fail "check 4: post $bad_post"
    fi
fi

# -----------------------------------------------------------------------------
# Check 5: post_id unique; post_url starts with https://x.com/ and contains
#          /status/<post_id>.
# -----------------------------------------------------------------------------
if (( ! JSON_OK )); then
    fail "check 5: cannot evaluate post ids/urls (archive-index.json unparseable)"
elif (( ! HAVE_JQ )); then
    fail "check 5: cannot evaluate post ids/urls (jq unavailable)"
else
    dups="$(cut -f1 "$TMPD/posts.tsv" | sort | uniq -d | paste -sd ',' -)"
    # NB: no `head` here — with `pipefail` an early-closed pipe would abort us.
    url_problems="$(awk -F'\t' '
        {
            pid = $1; url = $2;
            if (url !~ /^https:\/\/x\.com\//) {
                print pid " (bad prefix: " url ")";
            } else if (index(url, "/status/" pid) == 0) {
                print pid " (url lacks /status/" pid ": " url ")";
            }
        }
    ' "$TMPD/posts.tsv" | paste -sd '; ' - | cut -c1-300)"
    if [[ -z "$dups" && -z "$url_problems" ]]; then
        pass "check 5: post_id values unique; all post_url are https://x.com/.../status/<post_id>"
    else
        msg=""
        [[ -n "$dups" ]] && msg="duplicate post_id(s): $dups"
        [[ -n "$url_problems" ]] && msg="$msg; url problem(s): $url_problems"
        fail "check 5:${msg}"
    fi
fi

# -----------------------------------------------------------------------------
# Helpers for checks 6/7.
# -----------------------------------------------------------------------------
# A content-addressed basename must look like <64 lowercase hex>.<ext>.
is_content_addressed() {
    local b="$1" hash ext
    [[ "$b" == *.* ]] || return 1
    hash="${b%.*}"
    ext="${b##*.}"
    [[ ${#hash} -eq 64 ]] || return 1
    [[ "$hash" =~ ^[0-9a-f]+$ ]] || return 1
    [[ "$ext" =~ ^[A-Za-z0-9]+$ ]] || return 1
    return 0
}

sha256_of() {
    if command -v shasum >/dev/null 2>&1; then
        shasum -a 256 "$1" | awk '{print $1}'
    elif command -v sha256sum >/dev/null 2>&1; then
        sha256sum "$1" | awk '{print $1}'
    else
        printf '%s\n' "<no-sha256-tool>"
    fi
}

# -----------------------------------------------------------------------------
# Check 6: every media_local path resolves to a non-empty file under the root
#          and is named <64hex>.<ext>.
# -----------------------------------------------------------------------------
if (( ! JSON_OK )); then
    fail "check 6: cannot evaluate media_local (archive-index.json unparseable)"
elif (( ! HAVE_JQ )); then
    fail "check 6: cannot evaluate media_local (jq unavailable)"
else
    bad6=""
    while IFS=$'\t' read -r pid mpath; do
        if [[ -n "$bad6" ]]; then continue; fi
        if [[ "$mpath" == "<NOT-ARRAY>" ]]; then
            bad6="post ${pid}: media_local is not an array"
            continue
        fi
        [[ -z "$mpath" ]] && continue
        case "$mpath" in
            /*|*".."*) bad6="post ${pid}: media_local '$mpath' is not a clean relative path"; continue ;;
        esac
        if [[ ! -f "$ROOT/$mpath" ]]; then
            bad6="post ${pid}: missing file '$mpath'"
            continue
        fi
        if [[ ! -s "$ROOT/$mpath" ]]; then
            bad6="post ${pid}: empty file '$mpath'"
            continue
        fi
        if ! is_content_addressed "$(basename "$mpath")"; then
            bad6="post ${pid}: basename is not <64hex>.<ext>: '$mpath'"
            continue
        fi
    done < "$TMPD/media.tsv"
    if [[ -z "$bad6" ]]; then
        pass "check 6: every media_local path exists, is non-empty and content-addressed"
    else
        fail "check 6: $bad6"
    fi
fi

# -----------------------------------------------------------------------------
# Check 7: the sha256 encoded in each basename equals the file's real sha256.
# -----------------------------------------------------------------------------
if (( ! JSON_OK )); then
    fail "check 7: cannot verify content hashes (archive-index.json unparseable)"
elif (( ! HAVE_JQ )); then
    fail "check 7: cannot verify content hashes (jq unavailable)"
else
    bad7=""
    while IFS=$'\t' read -r pid mpath; do
        if [[ -n "$bad7" ]]; then continue; fi
        [[ -z "$mpath" || "$mpath" == "<NOT-ARRAY>" ]] && continue
        [[ -f "$ROOT/$mpath" && -s "$ROOT/$mpath" ]] || continue
        base="$(basename "$mpath")"
        is_content_addressed "$base" || continue
        expected="${base%.*}"
        actual="$(sha256_of "$ROOT/$mpath")"
        if [[ "$actual" == "<no-sha256-tool>" ]]; then
            bad7="no shasum/sha256sum available to verify '$mpath'"
            continue
        fi
        if [[ "$expected" != "$actual" ]]; then
            bad7="post ${pid}: '$base' claims ${expected:0:12}… but file hashes to ${actual:0:12}…"
            continue
        fi
    done < "$TMPD/media.tsv"
    if [[ -z "$bad7" ]]; then
        pass "check 7: every media_local basename matches the file's real sha256"
    else
        fail "check 7: $bad7"
    fi
fi

# -----------------------------------------------------------------------------
# Check 8: every post with media has a non-empty previews/<post_id>.gif and
#          .webp; no preview exists for a post_id absent from posts[].
# -----------------------------------------------------------------------------
if (( ! JSON_OK )); then
    fail "check 8: cannot evaluate previews (archive-index.json unparseable)"
elif (( ! HAVE_JQ )); then
    fail "check 8: cannot evaluate previews (jq unavailable)"
else
    bad8=""
    while IFS=$'\t' read -r pid mcount; do
        if [[ -n "$bad8" ]]; then continue; fi
        [[ "$mcount" -gt 0 ]] || continue
        [[ -n "$pid" ]] || { bad8="a post with media has no post_id, cannot map preview"; continue; }
        for ext in gif webp; do
            pf="previews/${pid}.${ext}"
            if [[ ! -f "$pf" ]]; then
                bad8="post ${pid} has media but '$pf' is missing"
                break
            fi
            if [[ ! -s "$pf" ]]; then
                bad8="post ${pid} preview '$pf' is empty"
                break
            fi
        done
    done < "$TMPD/previews.tsv"

    # Orphan previews: file stems under previews/ that are not a known post_id.
    if [[ -d previews ]]; then
        find previews -maxdepth 1 -type f \( -name '*.gif' -o -name '*.webp' \) -exec basename {} \; \
            | sed -E 's/\.(gif|webp)$//' | sort -u > "$TMPD/preview_stems.txt"
        orphans="$(comm -23 "$TMPD/preview_stems.txt" "$TMPD/ids.txt" | paste -sd ',' -)"
        if [[ -z "$bad8" && -n "$orphans" ]]; then
            bad8="orphan preview(s) for post_id(s) not in posts[]: $orphans"
        fi
    fi

    if [[ -z "$bad8" ]]; then
        pass "check 8: preview pairs complete for all media posts, no orphans"
    else
        fail "check 8: $bad8"
    fi
fi

# -----------------------------------------------------------------------------
# Check 9: posts[] count == README '### ' headings == ARCHIVE.md data rows.
# -----------------------------------------------------------------------------
readme_count=0
archive_rows=0
if [[ -f README.md ]]; then
    readme_count="$(grep -c '^### ' README.md || true)"
fi
if [[ -f ARCHIVE.md ]]; then
    # Count table body rows: lines starting with '|', excluding the header row
    # (the one containing 帖子) and the | --- | separator rows.
    archive_rows="$(awk '
        /^\|/ {
            if ($0 ~ /^\|[[:space:]]*帖子/) next
            if ($0 ~ /^[|][[:space:]]*:?-+/) next
            n++
        }
        END { print n + 0 }
    ' ARCHIVE.md)"
fi
index_count=0
if (( JSON_OK && HAVE_JQ )); then
    index_count="$(jq -r 'if (.posts | type) == "array" then (.posts | length) else 0 end' archive-index.json)"
fi

if (( readme_count > 0 && archive_rows > 0 && index_count > 0 )) \
   && [[ "$readme_count" -eq "$archive_rows" && "$readme_count" -eq "$index_count" ]]; then
    pass "check 9: post counts agree — index=$index_count README headings=$readme_count ARCHIVE rows=$archive_rows"
else
    fail "check 9: post count mismatch — index=$index_count README '### ' headings=$readme_count ARCHIVE table rows=$archive_rows (all three must be equal and > 0)"
fi

# -----------------------------------------------------------------------------
# Check 10: no file under media/files is unreferenced by any post.
# -----------------------------------------------------------------------------
if [[ ! -d media/files ]]; then
    pass "check 10: media/files absent — nothing to be orphaned"
elif (( ! JSON_OK || ! HAVE_JQ )); then
    fail "check 10: cannot evaluate referenced media (index unparseable or jq unavailable)"
else
    # Basenames referenced by media_local.
    awk -F'\t' '$2 != "" && $2 != "<NOT-ARRAY>" { n = split($2, a, "/"); print a[n] }' \
        "$TMPD/media.tsv" | sort -u > "$TMPD/referenced.txt"
    # Basenames actually present.
    find media/files -maxdepth 1 -type f -exec basename {} \; | sort -u > "$TMPD/present.txt"
    orphan_media="$(comm -23 "$TMPD/present.txt" "$TMPD/referenced.txt" | paste -sd ',' -)"
    if [[ -z "$orphan_media" ]]; then
        pass "check 10: every file in media/files is referenced by some post"
    else
        fail "check 10: unreferenced file(s) in media/files: $orphan_media"
    fi
fi

# -----------------------------------------------------------------------------
# Check 11: report.md documents either the "no X search" limitation or the
#           search keywords it used. Accept either branch.
# -----------------------------------------------------------------------------
if [[ ! -f report.md ]]; then
    fail "check 11: report.md is missing"
elif grep -qF 'OpenCode 无法搜索 X' report.md; then
    pass "check 11: report.md documents the 'OpenCode 无法搜索 X' limitation (literal branch)"
elif grep -qE '^#{1,6}[[:space:]].*(关键词|搜索词|检索词|[Kk]eywords?)' report.md \
     || grep -qF '搜索关键词' report.md; then
    pass "check 11: report.md documents its search keywords in a section (keywords branch)"
else
    fail "check 11: report.md contains neither 'OpenCode 无法搜索 X' nor a documented search-keywords section"
fi

# -----------------------------------------------------------------------------
# Summary
# -----------------------------------------------------------------------------
echo
if (( FAILED == 0 )); then
    echo "RESULT: PASS"
    exit 0
else
    echo "RESULT: FAIL ($FAILED failed)"
    exit 1
fi

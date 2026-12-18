#!/usr/bin/env python3
"""
Fetch official high-resolution album artwork and track metadata via the Apple iTunes Search API.
Zero external dependencies (Python 3 stdlib only).
"""

import argparse
import json
import os
import sys
import urllib.parse
import urllib.request


def score_match(item: dict, title: str, artist: str) -> float:
    t_q = title.strip().lower()
    a_q = artist.strip().lower()
    t_i = (item.get("trackName") or "").strip().lower()
    a_i = (item.get("artistName") or "").strip().lower()

    score = 0.0
    if t_q:
        if t_i == t_q:
            score += 100.0
        elif t_i.startswith(t_q):
            score += 70.0
        elif t_q in t_i:
            score += 45.0
        # Penalize remixes/live/karaoke/instrumental unless explicitly asked
        for penalty_kw in ("remix", "karaoke", "tribute", "instrumental", "live", "cover", "sped up", "slowed", "8-bit"):
            if penalty_kw in t_i and penalty_kw not in t_q:
                score -= 35.0
    if a_q:
        if a_i == a_q:
            score += 80.0
        elif a_q in a_i or a_i in a_q:
            score += 55.0
    return score


def search_track(query: str, title: str = "", artist: str = "", country: str = "US", limit: int = 10) -> dict | None:
    params = urllib.parse.urlencode({
        "term": query,
        "entity": "song",
        "country": country,
        "limit": limit,
    })
    url = f"https://itunes.apple.com/search?{params}"
    req = urllib.request.Request(url, headers={"User-Agent": "LiquidLyricsCover/1.0"})
    with urllib.request.urlopen(req, timeout=12) as resp:
        data = json.loads(resp.read().decode("utf-8"))
    results = data.get("results", [])
    if not results:
        return None
    if title or artist:
        results.sort(key=lambda it: score_match(it, title, artist), reverse=True)
    return results[0]


def main() -> int:
    parser = argparse.ArgumentParser(description="Fetch Apple Music album artwork via iTunes Search API.")
    parser.add_argument("--title", default="", help="Song title")
    parser.add_argument("--artist", default="", help="Artist name")
    parser.add_argument("--query", default="", help="Freeform search query (defaults to '<title> <artist>')")
    parser.add_argument("--country", default="", help="Storefront country code (auto-detects CN/US if omitted)")
    parser.add_argument("--size", type=int, default=1000, help="Square artwork size in pixels (default 1000)")
    parser.add_argument("--out", required=True, help="Output image path (.jpg)")
    args = parser.parse_args()

    query = args.query.strip() or f"{args.title} {args.artist}".strip()
    if not query:
        print(json.dumps({"ok": False, "error": "Provide --title, --artist, or --query"}), file=sys.stderr)
        return 1

    # Detect CJK to prefer CN/TW/JP storefronts first when country is not explicitly provided
    has_cjk = any("\u4e00" <= ch <= "\u9fff" for ch in query)
    has_kana = any("\u3040" <= ch <= "\u30ff" for ch in query)
    has_hangul = any("\uac00" <= ch <= "\ud7af" for ch in query)
    if args.country:
        countries = [args.country.upper()]
    elif has_kana:
        countries = ["JP", "US"]
    elif has_hangul:
        countries = ["KR", "US"]
    elif has_cjk:
        countries = ["CN", "TW", "HK", "US"]
    else:
        countries = ["US", "GB", "CN"]

    best = None
    for c in countries:
        try:
            best = search_track(query, title=args.title, artist=args.artist, country=c)
            if best:
                break
        except Exception:
            continue

    if not best:
        print(json.dumps({"ok": False, "error": f"No track found for query: {query}"}), file=sys.stderr)
        return 2

    art_url = best.get("artworkUrl100") or best.get("artworkUrl60") or ""
    if not art_url:
        print(json.dumps({"ok": False, "error": "Track has no artwork URL"}), file=sys.stderr)
        return 3

    hi_res_url = art_url.replace("100x100bb", f"{args.size}x{args.size}bb").replace("60x60bb", f"{args.size}x{args.size}bb")
    os.makedirs(os.path.dirname(os.path.abspath(args.out)), exist_ok=True)
    req = urllib.request.Request(hi_res_url, headers={"User-Agent": "LiquidLyricsCover/1.0"})
    with urllib.request.urlopen(req, timeout=15) as resp:
        img_bytes = resp.read()
    with open(args.out, "wb") as f:
        f.write(img_bytes)

    duration_sec = round((best.get("trackTimeMillis") or 200000) / 1000.0)
    print(json.dumps({
        "ok": True,
        "out": os.path.abspath(args.out),
        "trackName": best.get("trackName", ""),
        "artistName": best.get("artistName", ""),
        "collectionName": best.get("collectionName", ""),
        "durationSeconds": duration_sec,
        "artworkUrl": hi_res_url,
    }, ensure_ascii=False))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

#!/usr/bin/env python3
"""Update store texts, phone screenshots and feature graphic on Google Play.

Opens a single Google Play Developer API edit, applies updates to all specified
languages (texts, phone screenshots, and feature graphic), and commits.

    # Update all languages, screenshots and feature graphic:
    play_listing.py rs.antonijevic.rig_master --texts marketing/store-listing.json \\
                    --shots-dir marketing/screenshots/out/play \\
                    --feature-graphic marketing/screenshots/out/play/feature_graphic.png \\
                    [--dry-run] [--send-for-review]

    # Update a single language:
    play_listing.py rs.antonijevic.rig_master --texts marketing/store-listing.json \\
                    --language sr --images marketing/screenshots/out/play/sr

By default the edit is committed WITHOUT sending it for review (with Managed
publishing on in Play Console): changes wait in Publishing overview and go out
with your next release. --send-for-review sends them right away.

Credentials are a service account JSON key (PLAY_SERVICE_ACCOUNT_JSON or --key)
that Play Console granted "Manage store presence" for the app.

Needs: pip3 install google-api-python-client google-auth
"""

import argparse
import json
import os
import sys

from google.oauth2 import service_account
from googleapiclient.discovery import build
from googleapiclient.errors import HttpError
from googleapiclient.http import MediaFileUpload

SCOPES = ["https://www.googleapis.com/auth/androidpublisher"]
MAX_IMAGES = 8
EXTENSIONS = (".png", ".jpg", ".jpeg")
MIME = {".png": "image/png", ".jpg": "image/jpeg", ".jpeg": "image/jpeg"}
LIMITS = {"title": 30, "shortDescription": 80, "fullDescription": 4000}

# Mapping short language codes to Play Console listing codes
PLAY_LANGUAGE_MAP = {
    "en": "en-US",
    "de": "de-DE",
    "fr": "fr-FR",
    "es": "es-ES",
    "sr": "sr",
}


def fail(message):
    print(f"play_listing: {message}", file=sys.stderr)
    sys.exit(1)


def api_message(error):
    try:
        return json.loads(error.content)["error"]["message"]
    except (ValueError, KeyError, TypeError):
        return str(error)


def find_files(directory, max_count=MAX_IMAGES):
    if not directory or not os.path.isdir(directory):
        return []
    files = sorted(os.path.join(directory, name) for name in os.listdir(directory)
                   if name.lower().endswith(EXTENSIONS))
    if len(files) > max_count:
        files = files[:max_count]
    return files


def main():
    parser = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    parser.add_argument("package", nargs="?", default="rs.antonijevic.rig_master",
                        help="applicationId, e.g. rs.antonijevic.rig_master")
    parser.add_argument("--texts", required=True, help="store-listing.json")
    parser.add_argument("--language", default="all",
                        help="specific language (e.g. sr, en-US) or 'all' (default: all)")
    parser.add_argument("--shots-dir",
                        help="directory containing subdirs per language with screenshots (e.g. out/play)")
    parser.add_argument("--images",
                        help="screenshots for single language mode, in file name order")
    parser.add_argument("--feature-graphic",
                        help="path to 1024x500 feature graphic PNG")
    parser.add_argument("--key", default=os.environ.get("PLAY_SERVICE_ACCOUNT_JSON"),
                        help="service account JSON key (default: $PLAY_SERVICE_ACCOUNT_JSON)")
    parser.add_argument("--send-for-review", action="store_true",
                        help="send the changes for review now instead of leaving them pending")
    parser.add_argument("--dry-run", action="store_true", help="read only, print the plan")
    args = parser.parse_args()

    if not args.key or not os.path.isfile(args.key):
        fail("no service account key: set PLAY_SERVICE_ACCOUNT_JSON or pass --key")

    with open(args.texts, encoding="utf-8") as f:
        all_texts = json.load(f).get("google_play", {})
    if not all_texts:
        fail(f"{args.texts} has no google_play texts")

    credentials = service_account.Credentials.from_service_account_file(args.key, scopes=SCOPES)
    edits = build("androidpublisher", "v3", credentials=credentials, cache_discovery=False).edits()
    package = args.package
    dry = "(dry run) " if args.dry_run else ""

    try:
        edit_id = edits.insert(packageName=package, body={}).execute()["id"]
        remote_listings = {item["language"]: item for item in
                           edits.listings().list(packageName=package, editId=edit_id).execute()
                           .get("listings", [])}

        target_languages = []
        if args.language == "all":
            target_languages = list(all_texts.keys())
        else:
            lang = PLAY_LANGUAGE_MAP.get(args.language, args.language)
            if lang in all_texts:
                target_languages = [lang]
            elif args.language in all_texts:
                target_languages = [args.language]
            else:
                fail(f"language '{args.language}' not found in {args.texts}")

        print(f"==> Google Play edit for {package} (languages: {', '.join(target_languages)})")

        for lang in target_languages:
            # Match existing language or use target code directly
            remote_lang = lang if lang in remote_listings else (
                PLAY_LANGUAGE_MAP.get(lang) if PLAY_LANGUAGE_MAP.get(lang) in remote_listings else lang
            )
            texts = all_texts[lang]
            listing = remote_listings.get(remote_lang, {})

            print(f"\n  -- Language [{remote_lang}]:")
            for field in LIMITS:
                if field in texts:
                    val = texts[field]
                    if len(val) > LIMITS[field]:
                        fail(f"{field} for {lang} exceeds limit ({len(val)} > {LIMITS[field]})")
                    same = listing.get(field, "").strip() == val.strip()
                    print(f"      {dry}{field}: {'unchanged' if same else 'update'} ({len(val)} chars)")

            # Determine screenshot files for this language
            lang_files = []
            if args.images:
                lang_files = find_files(args.images)
            elif args.shots_dir:
                short_code = lang.split("-")[0]
                possible_dirs = [
                    os.path.join(args.shots_dir, short_code),
                    os.path.join(args.shots_dir, lang),
                ]
                for d in possible_dirs:
                    if os.path.isdir(d):
                        lang_files = find_files(d)
                        break

            if remote_lang in remote_listings:
                current_shots = edits.images().list(packageName=package, editId=edit_id, language=remote_lang,
                                                    imageType="phoneScreenshots").execute().get("images", [])
            else:
                current_shots = []

            if lang_files:
                print(f"      {dry}phoneScreenshots: replace {len(current_shots)} with {len(lang_files)} images:")
                for p in lang_files:
                    print(f"        {os.path.basename(p)} ({os.path.getsize(p) / 1e3:.0f} kB)")
            else:
                print(f"      phoneScreenshots: unchanged (no images for {lang})")

            # Check feature graphic
            fg_file = args.feature_graphic if args.feature_graphic and os.path.isfile(args.feature_graphic) else None
            if fg_file:
                print(f"      {dry}featureGraphic: upload {os.path.basename(fg_file)}")

            if not args.dry_run:
                # Apply text update (update creates or replaces the listing)
                body = {k: texts[k] for k in LIMITS if k in texts}
                edits.listings().update(packageName=package, editId=edit_id, language=remote_lang,
                                        body=body).execute()
                print(f"      ✓ texts updated")

                # Apply screenshot upload
                if lang_files:
                    if current_shots:
                        edits.images().deleteall(packageName=package, editId=edit_id, language=remote_lang,
                                                 imageType="phoneScreenshots").execute()
                    for p in lang_files:
                        media = MediaFileUpload(p, mimetype=MIME.get(os.path.splitext(p)[1].lower(), "image/png"))
                        edits.images().upload(packageName=package, editId=edit_id, language=remote_lang,
                                              imageType="phoneScreenshots", media_body=media).execute()
                    print(f"      ✓ {len(lang_files)} screenshots uploaded")

                # Apply feature graphic upload
                if fg_file:
                    media = MediaFileUpload(fg_file, mimetype="image/png")
                    edits.images().upload(packageName=package, editId=edit_id, language=remote_lang,
                                          imageType="featureGraphic", media_body=media).execute()
                    print(f"      ✓ feature graphic uploaded")

        if args.dry_run:
            edits.delete(packageName=package, editId=edit_id).execute()
            print("\n✓ dry run: verified successfully, nothing was changed")
            return

        if args.send_for_review:
            edits.commit(packageName=package, editId=edit_id).execute()
            print("\n✓ Committed and sent for review")
        else:
            try:
                edits.commit(packageName=package, editId=edit_id,
                             changesNotSentForReview=True).execute()
                print("\n✓ Committed without review: changes wait in Play Console → Publishing overview")
            except HttpError as error:
                if "sent for review automatically" in api_message(error):
                    print("  Note: Managed publishing is off; committing and sending for review automatically...")
                    edits.commit(packageName=package, editId=edit_id).execute()
                    print("\n✓ Committed and sent for review")
                else:
                    fail(f"Play API {error.resp.status}: {api_message(error)}")

    except HttpError as error:
        fail(f"Play API {error.resp.status}: {api_message(error)}")


if __name__ == "__main__":
    main()

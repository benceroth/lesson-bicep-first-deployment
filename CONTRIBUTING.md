# Contributing

Small repo, small rules.

1. **`main.bicep` mirrors the article.** Do not change it casually; if the article's file changes, change both together and update `arm/main.json` (`az bicep build --file main.bicep --outfile arm/main.json`).
2. **Run the offline check before a PR:** `./scripts/00-offline-validate.sh` or `.\scripts\00-offline-validate.ps1`. CI runs the same thing.
3. **Never commit** subscription IDs, tenant IDs, keys, or real resource names. Use placeholders.
4. **Label outputs honestly.** Anything under `samples/` that was not captured from a real run must say it is illustrative/hand-written. Measured numbers must come from the measure scripts.
5. Keep scripts working in both Windows PowerShell 5.1+ and bash.
6. Be kind in issues and reviews.

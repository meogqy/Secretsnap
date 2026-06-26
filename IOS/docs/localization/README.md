# SecretSnap — Localization

Single global app (`com.secretsnap.app`). All **Tier 2** UI strings live in **String Catalog**; **Tier 1** system surfaces rely on iOS localization.

## Product matrix: 12 LTR locales

| Docs code | iOS catalog | Android folder | Language |
|-----------|-------------|----------------|----------|
| `en` | `en` | `values` | English (default / fallback) |
| `zh-rCN` | `zh-Hans` | `values-zh-rCN` | Simplified Chinese |
| `zh-rTW` | `zh-Hant` | `values-zh-rTW` | Traditional Chinese |
| `ja` | `ja` | `values-ja` | Japanese |
| `ko` | `ko` | `values-ko` | Korean |
| `de` | `de` | `values-de` | German |
| `fr` | `fr` | `values-fr` | French |
| `es` | `es` | `values-es` | Spanish |
| `pt` | `pt` | `values-pt-rBR` | Portuguese |
| `it` | `it` | `values-it` | Italian |
| `ru` | `ru` | `values-ru` | Russian |
| `vi` | `vi` | `values-vi` | Vietnamese |

**Removed from both platforms:** RTL (`ar`, `ur`, …) and retired (`th`, `tr`, `nl`, `id`). Android `values-ar` / `values-th` / … folders deleted.

`LocalizationManager.layoutDirection` pins `.leftToRight` at the app root.

## Files

| File | Role |
|------|------|
| `scripts/localization_config.py` | **Single source of truth** — 12 locale codes |
| `SecretSnap/Resources/Localizable.xcstrings` | Tier 2 translations |
| `data/translations/master.csv` | Central translation spreadsheet |
| `scripts/sync_localization_catalog.py` | Import/export + gap report |
| `scripts/prune_locales.py` | One-shot catalog/CSV locale migration |

## Workflow

```bash
cd IOS
./scripts/sync_localization.sh
python3 scripts/export_android_strings.py   # iOS → Android values-*
python3 scripts/translate_master_csv.py --locale zh-Hant  # refine Traditional Chinese
```

After adding L10n keys, run sync and update `LocalizationCoverageTests.criticalKeys` for core-flow strings.

## Simulator smoke test

See [MULTILINGUAL_SIMULATOR_CHECKLIST.md](MULTILINGUAL_SIMULATOR_CHECKLIST.md).

Debug: `-L10nDebug` / `-L10nPseudo` launch arguments.

## zh-Hant note

`zh-Hant` is initially seeded from `zh-Hans` (`needs_review`). Run LLM or human review to convert to Traditional characters (台灣用語) before TW/HK launch.

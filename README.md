# SATP Geocoding

Code, data and paper for locating South Asia Terrorism Portal (SATP) incidents in India's Maoist insurgency: where each event happened, tied to a 2011 Census village, town or subdistrict. It holds the location answer set (a hand-labeled sample of validation and test incidents), the AI-assisted labeling app, the location models and the location-extraction paper.

## Origin

This repository was split from [code-satp](https://github.com/gw-code-satp/code-satp) on 14 December 2026, from its branch `ready-to-resume-ai-assisted-labeling` (last commit `0279fdfe`), with `git filter-repo`. The history of the folders below is kept, so `git log` goes back to their first commits in `code-satp`. Issue numbers in older commit messages (#7 to #27) refer to `code-satp`'s issues.

| Here | From `code-satp` |
|---|---|
| `location-labeling/` | `location-labeling/` |
| `models/location-models/` | `models/location-models/` |
| `papers/location-extraction/` | `papers/location-extraction/` |
| `village-matching/` | `village-matching/` |
| `data/` | the seven `data/` files the code above reads (see `data/SOURCE.md`) |

## Layout

```
location-labeling/            answer set: sample, SATP links, suggestions, labeling app, evaluation
  labels/labels.csv           the hand labels
models/location-models/       location extraction models and experiments
papers/location-extraction/   the paper's figures and results
village-matching/             fuzzy matching of coded villages to SHRUG
presentations/                talks (location-extraction: Peace Science, Pittsburgh, November 2026)
data/                         SATP coded data used here (see SOURCE.md)
```

Run everything from the repository root. The steps for the labeling pipeline and app are in `location-labeling/README.md`.

## Data not in the repository

- `location-labeling/data/`: built by the scripts (SATP pages, suggestions, caches, the OpenStreetMap extract). SATP's pages are cached locally and not redistributed.
- `village-matching/data-large/`: SHRUG 2011 village and subdistrict polygons, from [SHRUG](https://www.devdatalab.org/shrug).
- `data/shrid_loc_names.csv`: SHRUG's 2011 Census place names (see `data/SOURCE.md`).

API keys (`OPENAI_API_KEY` for `suggest.py`) go in a `.env` file at the repository root, which is git-ignored.

## License

- **Code** is released under the [MIT License](LICENSE).
- **Our codings and labels** are released under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/).
- **Incident reports** come from the [South Asia Terrorism Portal](https://www.satp.org). See SATP's [terms of use](https://www.satp.org/disclaimer).
- **SHRUG** data are not included and carry their own license (CC BY-NC-SA 4.0).

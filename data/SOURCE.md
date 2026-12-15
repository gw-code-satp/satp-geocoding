# Data sources

The SATP coded data here are the files the location code reads, kept with their history from `code-satp` (branch `ready-to-resume-ai-assisted-labeling`, commit `0279fdfe`). They include the date corrections of `code-satp` #10. The living version of the coded data is [satp-data](https://github.com/gw-code-satp/satp-data).

| File | Contents |
|---|---|
| `satp_clean.csv` | Cleaned incident-level data, one row per incident, 2005-2016 (dates settled from SATP) |
| `location_info.csv` | Location fields |
| `location_info_augmented.csv` | Location fields with block and other areas combined, used by the current location models |
| `satp_location_matched.csv`, `satp_location_matched_lat_long.csv` | Earlier location training data |
| `date_corrections.csv` | Incidents whose date disagrees with the date in the incident number (written by `check_dates.R` in `satp-data`) |
| `satp_dates.csv` | Dates settled from SATP, written by `location-labeling/satp_dates.py`. It feeds `wrangle_satp.qmd` in `satp-data`: copy it there after a rerun |

## SHRUG place names (not in the repository)

`shrid_loc_names.csv` is SHRUG's list of 2011 Census places (one row per `shrid2`, with state, district, subdistrict, town and village names). It is read by `location-labeling/build_lookup.R` and `village-matching/fuzzy-match-villages.qmd`. Download it from [SHRUG](https://www.devdatalab.org/shrug) and save it here as `data/shrid_loc_names.csv`. The copy used so far was added to `code-satp` on 31 March 2025. Its SHRUG version was not recorded.

SHRUG is released under CC BY-NC-SA 4.0. Cite: Asher, Sam, Tobias Lunt, Ryu Matsuura, and Paul Novosad. 2021. "Development Research at High Geographic Resolution: An Analysis of Night-Lights, Firms, and Poverty in India Using the SHRUG Open Data Platform." *World Bank Economic Review* 35(4).

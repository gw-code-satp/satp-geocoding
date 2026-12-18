# Survey of India vs. SHRUG village polygons

This compares two drawings of the same 2011 Census villages:

- **SHRUG PC11 village polygons** (Development Data Lab, SHRUG 2.0), `pc11_town_village_id`
- **Survey of India (SOI) village polygons**, published on the National Water Data Portal (NWIC, Ministry of Jal Shakti): <https://nwdp.nwic.gov.in/dataset/village-boundary>. `src_agency = "Survey of India (SOI)"`; carries the 2011 Census village code (`vlcode`), subdistrict code (`sdcode`) and Census 2011 Village Directory fields. 36 states/UTs; licence "Other (Open)"; files dated Jan 2025, metadata updated May 2025. Thejesh GN (Datameet) is archiving it.

Questions:
1. For the same village (same Census code), how far apart are the two polygons?
2. Where a named point (an OSM village or hamlet, or a PMGSY habitation) falls in different villages in the two layers, which layer's village carries the point's name?
3. Do the layers at least agree on the **subdistrict**? This tests whether a coarser unit removes the disagreement.

## Data (in `data-large/`, gitignored)

| Path | Source |
|---|---|
| `nwic-soi-villages/<abbr>/vb_soi_<abbr>.GeoJSON` | NWIC CKAN; `package_show.json` lists every state's download URL |
| `shrug-pc11-village-poly-gpkg/village.gpkg` | SHRUG 2.0 open polygons |
| `pmgsy-geosadak/habitation/<State>/Habitation.shp` | <https://github.com/datameet/pmgsy-geosadak> (2022 snapshot) |
| `police-stations/LivingAtlas_PoliceStations.parquet`, `SOI_PoliceStations.parquet` | <https://github.com/ramSeraph/indian_facilities/releases/tag/police-stations> |
| `../location-labeling/data/osm_places.parquet` | built by `location-labeling/build_osm.py` |
| `lgd/villages.parquet`, `lgd/gp_mapping.parquet` | LGD (Local Government Directory) mirror: <https://github.com/ramSeraph/opendata/releases/tag/lgd-parquet-latest> (`metadata.json` lists current files; snapshot 2026-12-08) |
| `soi-direct/<abbr>/` | Survey of India direct download (v4.1, harmonized with the Census office, LGD codes): <https://surveyofindia.gov.in/pages/village-boundary-data-base-of-entire-india>. Credit: "Source: Survey of India, Government of India." Do not re-post the polygons |
| `ramseraph-soi-villages/SOI_villages.parquet` | ramSeraph's older SOI portal snapshot (Mar 2025); messy schema, no codes for Odisha. Reference only |

## Run

From `village-matching/`:

```bash
Rscript soi-vs-shrug/soi_vs_shrug.R cg 22 Chhattisgarh
Rscript soi-vs-shrug/soi_vs_shrug.R jh 20 Jharkhand
Rscript soi-vs-shrug/soi_vs_shrug.R or 21 Odisha
```

LGD crosswalk checks (LGD village code = 2011 Census code for villages that existed in 2011; Tripura end-to-end join):

```bash
Rscript soi-vs-shrug/lgd_same.R
Rscript soi-vs-shrug/lgd_xwalk.R
```

`soi_vs_shrug.R` writes `results/<abbr>_metrics.csv`. It samples 3,000 matched villages for the distance measures and 1,500 for overlap (IoU). The name test uses every eligible point: names of at least 4 letters, similarity ≥ 0.85 (Levenshtein ratio).

## Caveat

Agreement with OSM and PMGSY points is not ground truth. Those points may themselves have been digitized on SOI base maps. Independent checks would be building footprints (are settlements inside the village that bears their name?) and georeferenced cadastral maps (Bhunaksha).

Results and interpretation: `notes/` → `paper/unit-of-analysis.md`, section "A second village layer".

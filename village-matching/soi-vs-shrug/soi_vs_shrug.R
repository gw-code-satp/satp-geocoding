# Compare Survey of India (SOI) village polygons with SHRUG PC11 village polygons for one state.
#
# SOI polygons come from the National Water Data Portal (NWIC); they carry 2011 Census village codes
# (`vlcode`), so they join to SHRUG's `pc11_town_village_id`. See README.md.
#
# Usage (from village-matching/):
#   Rscript soi-vs-shrug/soi_vs_shrug.R cg 22 Chhattisgarh
#   Rscript soi-vs-shrug/soi_vs_shrug.R jh 20 Jharkhand
#   Rscript soi-vs-shrug/soi_vs_shrug.R or 21 Odisha
#
# Writes soi-vs-shrug/results/<abbr>_metrics.csv

suppressMessages({library(sf); library(arrow)})
sf_use_s2(FALSE)
set.seed(17)

args <- commandArgs(TRUE)
abbr <- args[1]; st_id <- as.integer(args[2]); st_name <- args[3]

paths <- list(
  soi   = sprintf("data-large/nwic-soi-villages/%s/vb_soi_%s.GeoJSON", abbr, abbr),
  shrug = "data-large/shrug-pc11-village-poly-gpkg/village.gpkg",
  osm   = "../location-labeling/data/osm_places.parquet",
  hab   = sprintf("data-large/pmgsy-geosadak/habitation/%s/Habitation.shp", st_name)
)
dir.create("soi-vs-shrug/results", showWarnings = FALSE)
out <- list(); put <- function(k, v) { out[[k]] <<- v; cat(sprintf("%-55s %s\n", k, format(v))) }

# ---- Load ----
soi <- st_read(paths$soi, quiet = TRUE); names(soi) <- trimws(names(soi))
soi$vl <- as.integer(trimws(soi$vlcode)); soi$sd <- as.integer(trimws(soi$sdcode))
put("soi_polygons", nrow(soi))
soi <- soi[!is.na(soi$vl) & !duplicated(soi$vl), c("vl", "sd", "village")]
put("soi_distinct_codes", nrow(soi))

shr <- st_read(paths$shrug, quiet = TRUE)
shr <- shr[as.integer(shr$pc11_state_id) == st_id, ]
shr$vl <- as.integer(shr$pc11_town_village_id); shr$sd <- as.integer(shr$pc11_subdistrict_id)
shr <- shr[, c("vl", "sd", "town_village_name")]
put("shrug_polygons", nrow(shr))
m <- intersect(soi$vl, shr$vl)
put("codes_in_both", length(m))

soi <- st_make_valid(st_transform(soi, 7755)); shr <- st_make_valid(st_transform(shr, 7755))

# ---- Same village, two drawings ----
s <- sample(m, min(3000, length(m)))
a <- soi[match(s, soi$vl), ]; b <- shr[match(s, shr$vl), ]
ca <- st_coordinates(st_centroid(st_geometry(a))); cb <- st_coordinates(st_centroid(st_geometry(b)))
dx <- (ca[, 1] - cb[, 1]) / 1000; dy <- (ca[, 2] - cb[, 2]) / 1000; d <- sqrt(dx^2 + dy^2)
put("centroid_km_p25", round(quantile(d, .25), 3)); put("centroid_km_median", round(median(d), 3))
put("centroid_km_p75", round(quantile(d, .75), 3)); put("centroid_km_p90", round(quantile(d, .90), 3))
put("median_dx_km", round(median(dx), 3)); put("median_dy_km", round(median(dy), 3))
put("area_ratio_soi_shrug_median", round(median(as.numeric(st_area(a)) / as.numeric(st_area(b))), 3))
k <- seq_len(min(1500, length(s)))
iou <- mapply(function(x, y) {
  g <- tryCatch(st_intersection(x, y), error = function(e) NULL)
  i <- if (is.null(g) || length(g) == 0) 0 else sum(as.numeric(st_area(g)))
  i / (as.numeric(st_area(x)) + as.numeric(st_area(y)) - i)
}, st_geometry(a)[k], st_geometry(b)[k])
put("iou_median", round(median(iou), 3)); put("share_iou_gt_0.8", round(mean(iou > .8), 3))
put("share_iou_lt_0.5", round(mean(iou < .5), 3))

# ---- Named points: which layer's containing village carries the point's name? ----
norm <- function(x) { x <- gsub("[^a-z]", "", tolower(iconv(x, to = "ASCII//TRANSLIT"))); x[is.na(x)] <- ""; x }
sim <- function(x, y) {
  x <- norm(x); y <- norm(y); ok <- nchar(x) > 0 & nchar(y) > 0; r <- rep(0, length(x))
  r[ok] <- 1 - mapply(function(p, q) adist(p, q)[1, 1], x[ok], y[ok]) / pmax(nchar(x[ok]), nchar(y[ok])); r
}
name_test <- function(pts, nm, tag) {
  pts$pid <- seq_len(nrow(pts)); pts <- st_transform(pts, 7755)
  j1 <- st_join(pts, shr, join = st_within); j1 <- j1[!duplicated(j1$pid), ]
  j2 <- st_join(pts, soi, join = st_within); j2 <- j2[!duplicated(j2$pid), ]
  s1 <- sim(j1[[nm]], j1$town_village_name) >= .85; s2 <- sim(j2[[nm]], j2$village) >= .85
  same_v <- !is.na(j1$vl) & !is.na(j2$vl) & j1$vl == j2$vl
  same_sd <- !is.na(j1$sd) & !is.na(j2$sd) & j1$sd == j2$sd
  dis <- !same_v
  put(paste0(tag, "_n"), nrow(pts))
  put(paste0(tag, "_same_village_both_layers"), round(mean(same_v), 3))
  put(paste0(tag, "_same_subdistrict_both_layers"), round(mean(same_sd), 3))
  put(paste0(tag, "_name_match_shrug"), round(mean(s1), 3))
  put(paste0(tag, "_name_match_soi"), round(mean(s2), 3))
  put(paste0(tag, "_disagree_only_shrug_matches"), sum(s1 & !s2 & dis))
  put(paste0(tag, "_disagree_only_soi_matches"), sum(s2 & !s1 & dis))
}
o <- as.data.frame(read_parquet(paths$osm))
o <- o[as.integer(o$state_id) == st_id & o$kind %in% c("village", "hamlet") & o$name == o$primary, ]
o <- o[!duplicated(o$osm_id) & nchar(norm(o$primary)) >= 4, ]
op <- st_as_sf(o, coords = c("lon", "lat"), crs = 4326)
name_test(op[op$kind == "village", ], "primary", "osm_village")
name_test(op[op$kind == "hamlet", ], "primary", "osm_hamlet")
h <- st_read(paths$hab, quiet = TRUE); h <- h[nchar(norm(h$HAB_NAME)) >= 4, ]
name_test(h, "HAB_NAME", "pmgsy_habitation")

write.csv(data.frame(state = abbr, metric = names(out), value = unlist(out)),
          sprintf("soi-vs-shrug/results/%s_metrics.csv", abbr), row.names = FALSE)

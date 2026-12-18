# LGD -> Census 2011 -> SHRUG coverage for the test states, and a Tripura end-to-end join
# using the Survey of India direct download. Run from village-matching/:
#   Rscript soi-vs-shrug/lgd_xwalk.R
suppressMessages({library(arrow);library(dplyr);library(sf)})
S <- "data-large"
v <- read_parquet(file.path(S,"lgd/villages.parquet"))
cat("rows", nrow(v), " distinct codes", n_distinct(v$village_code), "\n")
print(count(v, village_category, sort=TRUE) |> head(8))
st <- v |> filter(state_name %in% c("CHHATTISGARH","JHARKHAND","ODISHA","TRIPURA") | toupper(state_name) %in% c("CHHATTISGARH","JHARKHAND","ODISHA","TRIPURA")) |>
  distinct(village_code, .keep_all=TRUE) |>
  mutate(c11 = village_census_2011_code, has11 = !is.na(c11) & c11!="" & !grepl("^0+$", c11))
print(st |> group_by(state_name) |> summarise(lgd_villages=n(), with_c11=sum(has11), pct=round(100*mean(has11),1),
   dup_c11 = sum(duplicated(c11[has11])) ))
# Census codes shared by several LGD villages (splits since 2011)
print(st |> filter(has11) |> count(state_name, c11) |> group_by(state_name) |> summarise(codes_shared=sum(n>1), max_share=max(n)))
# SHRUG coverage for CG/JH/OD
g <- st_read(file.path(S,"shrug-pc11-village-poly-gpkg/village.gpkg"), quiet=TRUE, query="select pc11_state_id, pc11_town_village_id from village where pc11_state_id in ('20','21','22','16')") |> st_drop_geometry()
g$c11 <- sprintf("%06d", as.integer(g$pc11_town_village_id))
st$c11p <- ifelse(st$has11, sprintf("%06d", suppressWarnings(as.integer(st$c11))), NA)
for (s in c("20","21","22","16")) {
  gs <- g$c11[g$pc11_state_id==s]
  nm <- c("20"="JHARKHAND","21"="ODISHA","22"="CHHATTISGARH","16"="TRIPURA")[s]
  ls <- st$c11p[toupper(st$state_name)==nm & st$has11]
  cat(nm, ": SHRUG polys", length(gs), " SHRUG codes found in LGD", sum(gs %in% ls), sprintf("(%.1f%%)", 100*mean(gs %in% ls)), "\n")
}
# Tripura: SOI direct -> LGD -> census code
tr <- st_read(file.path(S,"soi-direct/tr/TRIPURA.shp"), quiet=TRUE) |> st_drop_geometry()
cat("SOI Tripura fields:", paste(names(tr), collapse=" "), "\n")
print(head(st$c11[st$has11])); print(head(g$pc11_town_village_id))
print(head(tr))
key <- intersect(c("Vill_LGD","VILL_LGD","vill_lgd"), names(tr))[1]
tr$lgd <- as.character(tr[[key]])
j <- left_join(tr, st |> filter(toupper(state_name)=="TRIPURA") |> select(village_code, village_name, c11p), by=c(lgd="village_code"))
cat("Tripura SOI polys", nrow(j), " LGD code found", sum(!is.na(j$village_name)), " with census code", sum(!is.na(j$c11p)),
    " census code in SHRUG", sum(j$c11p %in% g$c11[g$pc11_state_id=="16"]), "\n")

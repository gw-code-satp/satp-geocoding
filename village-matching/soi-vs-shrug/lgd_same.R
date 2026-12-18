# How often is the LGD village code the same number as the 2011 Census code?
# Run from village-matching/:  Rscript soi-vs-shrug/lgd_same.R
suppressMessages({library(arrow);library(dplyr)})
v <- read_parquet("data-large/lgd/villages.parquet") |> mutate(c11=suppressWarnings(as.integer(village_census_2011_code)), lgd=as.integer(village_code))
v |> filter(toupper(state_name) %in% c("CHHATTISGARH","JHARKHAND","ODISHA","TRIPURA")) |>
  group_by(state_name) |> summarise(n=n(), has_c11=sum(!is.na(c11)&c11>0), lgd_eq_c11=sum(lgd==c11, na.rm=TRUE),
     differ=sum(!is.na(c11)&c11>0&lgd!=c11), no_c11_lgd_gt_640000=sum((is.na(c11)|c11==0)&lgd>=640000)) |> print()
cat("all India: lgd==c11", sum(v$lgd==v$c11,na.rm=TRUE), "of", sum(!is.na(v$c11)&v$c11>0), "\n")
print(v |> filter(toupper(state_name)=="JHARKHAND", !is.na(c11), c11>0, lgd!=c11) |> select(village_code,village_name,village_census_2011_code,subdistrict_name) |> head(8))
print(v |> filter(toupper(state_name)=="ODISHA", is.na(c11)|c11==0) |> select(village_code,village_name,village_census_2011_code,village_category,remark) |> head(8))

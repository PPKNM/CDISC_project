# Example: import raw SAS datasets and CDISC SDTM/ADaM transport (.xpt)
# files into R, inspect their metadata, and cache them as .rds for fast
# reuse during analysis.

source("R/read_sas_xpt.R")

# --- Read a single file ----------------------------------------------------
# dm <- read_sas_xpt("data/sas/dm.sas7bdat")
# adsl <- read_sas_xpt("data/xpt/adsl.xpt")

# --- Read every dataset in a folder at once ---------------------------------
sdtm <- read_domain_data("data/sas")
adam <- read_domain_data("data/xpt")

# --- Inspect variable labels, types and SAS formats --------------------------
metadata <- extract_variable_metadata(c(sdtm, adam))
head(metadata)

# --- Cache as .rds for fast reload during analysis ---------------------------
cache_as_rds(sdtm, "data/processed")
cache_as_rds(adam, "data/processed")

# Subsequent scripts can then just do:
#   dm <- readRDS("data/processed/dm.rds")

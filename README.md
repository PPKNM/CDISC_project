# CDISC Project

R codebase for importing CDISC clinical trial data delivered as SAS
datasets (`.sas7bdat`) and SAS Transport files (`.xpt`, e.g. SDTM/ADaM).

## Project structure

```
CDISC_project/
├── R/
│   ├── 00_setup.R       # installs required packages ({haven})
│   └── read_sas_xpt.R   # functions for reading .sas7bdat / .xpt files
├── scripts/
│   └── 01_import_data.R # example import workflow
└── data/
    ├── sas/             # place raw .sas7bdat files here
    ├── xpt/             # place raw .xpt (transport) files here
    └── processed/       # cached .rds versions for fast reload
```

Raw and cached data files are git-ignored (`.gitignore`), since clinical
data files often contain sensitive subject-level data.

## Setup

```r
source("R/00_setup.R")
```

This installs [{haven}](https://haven.tidyverse.org/), which uses the
ReadStat C library to read both `.sas7bdat` and `.xpt` files quickly
while preserving variable labels, SAS formats, and date/datetime types.

## Usage

```r
source("R/read_sas_xpt.R")

# Read a single file (type is auto-detected from the extension)
dm   <- read_sas_xpt("data/sas/dm.sas7bdat")
adsl <- read_sas_xpt("data/xpt/adsl.xpt")

# Read every .sas7bdat / .xpt file in a folder into a named list
sdtm <- read_domain_data("data/sas")
adam <- read_domain_data("data/xpt")

# Inspect variable labels / types / SAS formats
metadata <- extract_variable_metadata(sdtm)

# Cache as .rds for near-instant reload later
cache_as_rds(sdtm, "data/processed")
```

See `scripts/01_import_data.R` for a complete example.

### Notes

- If a `.sas7bdat` file uses SAS formats defined in a separate catalog
  (`.sas7bcat`), pass it via `catalog_file` to convert formatted values
  to factors:

  ```r
  read_sas_xpt("data/sas/dm.sas7bdat", catalog_file = "data/sas/formats.sas7bcat")
  ```

- If a `.sas7bdat` file fails to read with an encoding error, try
  specifying the source encoding, e.g. `encoding = "latin1"`. The
  `.xpt` transport format is always ASCII, so this option does not
  apply to `.xpt` files.

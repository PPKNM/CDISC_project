# Functions for importing SAS datasets (.sas7bdat) and SAS Transport
# files (.xpt, e.g. CDISC SDTM/ADaM deliverables) into R using {haven}.
#
# {haven} is used because it wraps the ReadStat C library: it is fast,
# works for both .sas7bdat and .xpt (V5/V8 transport), and preserves
# variable labels, SAS formats and date/datetime attributes that other
# pure-R readers (e.g. sas7bdat, SASxport) drop or get wrong.

`%||%` <- function(x, y) if (is.null(x)) y else x

#' Read a single SAS dataset or transport file
#'
#' Detects the file type from its extension and reads it with the
#' appropriate {haven} function, preserving variable labels, formats
#' and SAS date/datetime attributes. Variable names are lower-cased to
#' match SDTM/ADaM naming conventions.
#'
#' @param file_path Path to a `.sas7bdat` or `.xpt` file.
#' @param catalog_file Optional path to a `.sas7bcat` format catalog
#'   (only used for `.sas7bdat` files). When supplied, formatted values
#'   are converted to factors.
#' @param encoding Optional character encoding override, e.g. "latin1".
#'   Only applies to `.sas7bdat` files (the `.xpt` transport format is
#'   always ASCII). Useful if a `.sas7bdat` file errors with an
#'   encoding-related message.
#'
#' @return A [tibble][tibble::tibble], with `label` attributes preserved
#'   on each column.
read_sas_xpt <- function(file_path, catalog_file = NULL, encoding = NULL) {
  if (!file.exists(file_path)) {
    stop("File not found: ", file_path, call. = FALSE)
  }

  ext <- tolower(tools::file_ext(file_path))

  data <- switch(
    ext,
    sas7bdat = haven::read_sas(file_path, catalog_file = catalog_file, encoding = encoding),
    xpt      = haven::read_xpt(file_path),
    stop(
      "Unsupported file extension '.", ext, "' for '", basename(file_path),
      "'. Expected '.sas7bdat' or '.xpt'.",
      call. = FALSE
    )
  )

  names(data) <- tolower(names(data))

  data
}

#' Read every SAS/XPT file in a directory
#'
#' @param dir_path Directory containing `.sas7bdat` and/or `.xpt` files.
#' @param pattern Regex used to find data files. Defaults to both
#'   `.sas7bdat` and `.xpt`.
#' @param recursive Should subdirectories be searched too?
#' @param ... Additional arguments passed to [read_sas_xpt()] (e.g.
#'   `catalog_file`, `encoding`).
#'
#' @return A named list of tibbles, one per file. Names are taken from
#'   the file name (without extension), lower-cased to match SDTM/ADaM
#'   domain naming conventions (e.g. `dm`, `ae`, `adsl`).
read_domain_data <- function(dir_path, pattern = "\\.(sas7bdat|xpt)$", recursive = FALSE, ...) {
  files <- list.files(
    dir_path,
    pattern = pattern,
    full.names = TRUE,
    ignore.case = TRUE,
    recursive = recursive
  )

  if (length(files) == 0) {
    warning("No .sas7bdat or .xpt files found in: ", dir_path, call. = FALSE)
    return(list())
  }

  domain_names <- tolower(tools::file_path_sans_ext(basename(files)))

  data_list <- stats::setNames(
    lapply(files, read_sas_xpt, ...),
    domain_names
  )

  message(sprintf(
    "Imported %d dataset(s) from %s: %s",
    length(data_list), dir_path, paste(names(data_list), collapse = ", ")
  ))

  data_list
}

#' Extract a variable-level metadata table from one or more datasets
#'
#' Quickly summarises labels, R types and SAS formats imported from SAS
#' - handy for sanity-checking an import or sketching a data dictionary.
#'
#' @param data A data frame/tibble, or a named list of them (as returned
#'   by [read_domain_data()]).
#'
#' @return A data frame with one row per variable: `dataset`, `variable`,
#'   `label`, `type`, `sas_format`.
extract_variable_metadata <- function(data) {
  if (is.data.frame(data)) {
    data <- list(data = data)
  }

  rows <- lapply(names(data), function(name) {
    df <- data[[name]]
    data.frame(
      dataset    = name,
      variable   = names(df),
      label      = vapply(df, function(x) attr(x, "label") %||% NA_character_, character(1)),
      type       = vapply(df, function(x) class(x)[1], character(1)),
      sas_format = vapply(df, function(x) attr(x, "format.sas") %||% NA_character_, character(1)),
      stringsAsFactors = FALSE,
      row.names = NULL
    )
  })

  do.call(rbind, rows)
}

#' Cache imported datasets as .rds files for fast re-loading
#'
#' Reading hundreds of MB of `.sas7bdat`/`.xpt` files repeatedly during
#' analysis is slow. Cache the imported tibbles once as `.rds`, which
#' loads back near-instantly and preserves all attributes exactly.
#'
#' @param data_list Named list of data frames, as returned by
#'   [read_domain_data()].
#' @param output_dir Directory to write `.rds` files to. Created if it
#'   doesn't exist.
#'
#' @return `data_list`, invisibly.
cache_as_rds <- function(data_list, output_dir) {
  if (!dir.exists(output_dir)) {
    dir.create(output_dir, recursive = TRUE)
  }

  for (name in names(data_list)) {
    saveRDS(data_list[[name]], file.path(output_dir, paste0(name, ".rds")))
  }

  message(sprintf("Cached %d dataset(s) to %s", length(data_list), output_dir))
  invisible(data_list)
}

# Install any missing packages required to read SAS/XPT files.
#
# {haven} is the only hard dependency: it reads .sas7bdat and .xpt
# (CDISC SDTM/ADaM transport) files via the ReadStat C library.

required_pkgs <- c("haven")

missing_pkgs <- setdiff(required_pkgs, rownames(installed.packages()))

if (length(missing_pkgs) > 0) {
  install.packages(missing_pkgs)
}

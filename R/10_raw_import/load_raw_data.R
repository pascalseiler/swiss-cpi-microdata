# ------------------------------------------------------------------------------
# load_raw_data.R
# ------------------------------------------------------------------------------
# Load yearly CPI microdata files and stack them
# ------------------------------------------------------------------------------

message("Loading yearly CPI microdata")

# Construct list of yearly files
years <- YEAR_START:YEAR_END
files <- paste0(years, ".csv")

# Handle split year 2000 (different file vintages)
files <- ifelse(
  files == "2000.csv",
  ifelse(YEAR_START >= 2000, "2000b.csv", "2000a.csv"),
  files
)

# Read and stack raw files
cpi_microdata <- purrr::map_df(
  file.path(paste0(PATH_INPUT, "/confidential/micro_prices"), files),
  ~ data.table::fread(.x, encoding = "Latin-1") |>
    mutate(
      Pre_period_corr_quantity_NB = as.character(Pre_period_corr_quantity_NB)
    )
)

# Basic sanity check
stopifnot(nrow(cpi_microdata) > 0)

# ------------------------------------------------------------------------------
# clean_raw_data.R
# ------------------------------------------------------------------------------
# Harmonizes CPI date formats across vintages of the Swiss CPI microdata.
# ------------------------------------------------------------------------------

message("Cleaning raw CPI microdata")

# ------------------------------------------------------------------------------
# Drop chain-linking December duplicates
# ------------------------------------------------------------------------------

cpi_microdata <- cpi_microdata %>%
  filter(!endsWith(Datum, "(2)"))

cpi_microdata$Datum <- gsub(" \\(1\\)", "", cpi_microdata$Datum)

# ------------------------------------------------------------------------------
# Fix two-digit year suffixes (FSO vintage issue)
# ------------------------------------------------------------------------------

substr_right <- function(x, n) substr(x, nchar(x) - n + 1, nchar(x))

# Two-digit year suffixes first appear in FSO files for 2018; earlier vintages 
# use four-digit years.
year_suffix_map <- c(
  " 18" = " 2018",
  " 20" = " 2020",
  " 21" = " 2021",
  " 22" = " 2022",
  " 23" = " 2023",
  " 24" = " 2024",
  " 25" = " 2025"
)

for (suf in names(year_suffix_map)) {
  cpi_microdata$Datum <- ifelse(
    substr_right(cpi_microdata$Datum, 3) == suf,
    gsub(suf, year_suffix_map[[suf]], cpi_microdata$Datum),
    cpi_microdata$Datum
  )
}

# ------------------------------------------------------------------------------
# Convert month names to numeric format
# ------------------------------------------------------------------------------

month_map <- c(
  "Jan " = "01-", "Feb " = "02-", "Mrz " = "03-", "Mär " = "03-", "MŠr " = "03-",
  "Apr " = "04-", "Mai " = "05-", "Jun " = "06-", "Jul " = "07-",
  "Aug " = "08-", "Sep " = "09-", "Okt " = "10-", "Nov " = "11-", "Dez " = "12-"
)

for (m in names(month_map)) {
  cpi_microdata$Datum <- gsub(m, month_map[[m]], cpi_microdata$Datum)
}

# ------------------------------------------------------------------------------
# Create Date / Year / Month
# ------------------------------------------------------------------------------

cpi_microdata <- cpi_microdata %>%
  mutate(
    Datum = as.Date(paste0("01-", Datum), format = "%d-%m-%Y"),
    date  = as.Date(Datum),
    year  = lubridate::year(date),
    month = lubridate::month(date)
  )

# ------------------------------------------------------------------------------
# Trim early incomplete sample
# ------------------------------------------------------------------------------

if (YEAR_START >= 2000) {
  cpi_microdata <- cpi_microdata %>%
    filter(date >= as.Date("2000-05-01"))
}

# ------------------------------------------------------------------------------
# Drop empty columns and empty observations
# ------------------------------------------------------------------------------

cpi_microdata <- cpi_microdata %>%
  select(where(~ sum(!is.na(.)) > 0)) %>%
  filter(!is.na(Datum))

# ------------------------------------------------------------------------------
# Initialize Region (not available before 2006)
# ------------------------------------------------------------------------------

if (!("Region" %in% names(cpi_microdata))) {
  cpi_microdata$Region <- NA_character_
}

# ------------------------------------------------------------------------------
# Rename and type-cast core variables
# ------------------------------------------------------------------------------

cpi_microdata <- cpi_microdata %>%
  select(-Datum) %>%
  rename(
    outlet           = PMS_Nummer,
    oid              = Schemapos_OID,
    price_series     = Price_series_NB,
    description      = Description_g_TX,
    price            = Price_NB,
    quantity         = Quantity_NB,
    replacement_code = Processing_CD,
    price_pre        = Pre_period_corr_price_NB,
    quantity_pre     = Pre_period_corr_quantity_NB,
    sales_indicator  = Reduction_FLG,
    region           = Region
  ) %>%
  mutate(
    region       = ifelse(date >= "2006-01-01" & (is.na(region) | region == ""), 
                          "Suisse", region),
    price        = as.numeric(gsub("'", "", price)),
    quantity     = as.numeric(gsub("'", "", quantity)),
    price_pre    = as.numeric(gsub("'", "", price_pre)),
    quantity_pre = as.numeric(gsub("'", "", quantity_pre)),
    year = as.integer(year)
  )

# ------------------------------------------------------------------------------
# Remove HVPI observations (non-Swiss CPI)
# ------------------------------------------------------------------------------

cpi_microdata <- cpi_microdata %>%
  filter(!grepl("HVPI", description))

rm(year_suffix_map)
rm(month_map)
rm(suf)
rm(m)
rm(substr_right)

message("Raw data cleaning completed")
gc()

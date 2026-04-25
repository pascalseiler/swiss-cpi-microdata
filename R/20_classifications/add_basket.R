# ------------------------------------------------------------------------------
# add_basket.R
# ------------------------------------------------------------------------------
# Reads the basket of goods and services, creates the hierarchy, and merges it
# to the microdata
# ------------------------------------------------------------------------------

message("Merging basket hierarchy")

# read basket   
read_excel_allsheets <- function(filename, sheets, tibble = FALSE) {
  x <- lapply(sheets, function(X) readxl::read_excel(filename, sheet = X))
  if(!tibble) x <- lapply(x, as.data.frame)
  names(x) <- sheets
  x
}

basket <- read_excel_allsheets(
  filename = paste0(PATH_INPUT, "/confidential/basket/basket.xlsx"),
  sheets = gsub(".csv","",files)
)
basket <- plyr::ldply(basket, data.frame)

basket %>%
  select(
    year = 1,
    GP = 2,
    oid = Schemapos_oid,
    position = 'Pos.Typ',
    periodicity_code = 'Periodizitaet.Code',
    periodicity_string = 'Periodizitaetsmonat'
  ) -> basket

# (1) in the raw file each hierarchy level is a separate row without repeating 
# parent identifiers, (2) na.locf0 carries the parent ID down to child rows, 
# (3) the subsequent NA reassignment then strips IDs from rows at higher levels 
# than they belong to.
basket %>%
  group_by(year) %>%
  mutate(
    HG = ifelse(position == 2, GP, NA),
    WG = ifelse(position == 3, GP, NA),
    IP = ifelse(position == 4, GP, NA), 
    EP = ifelse(position == 6, GP, NA)
  ) %>%
  mutate(
    HG = na.locf0(HG),
    WG = na.locf0(WG),
    IP = na.locf0(IP)
  ) %>%
  mutate(
    WG = ifelse(position == 1 | position == 2, NA, WG),
    IP = ifelse(position == 1 | position == 2 | position == 3, NA, IP),
    EP = ifelse(position == 1 | position == 2 | position == 3 | position == 4 | position == 5, NA, EP)
  ) %>%
  ungroup() -> basket

# clean basket
basket %>%
  mutate(
    year = ifelse(year == "2000b", "2000", year),
    year = ifelse(year == "2000a", "2000", year),
    year = as.integer(year),
    oid = ifelse(oid == "NOCOLLECT", NA, oid),
    oid = as.integer(oid),
  ) -> basket

# merge micro price data with basket
cpi_microdata %>%
  left_join(
    basket %>%
      select(
        year, GP, oid, 
        periodicity_code, periodicity_string,
        HG, WG, IP, EP
      ),
    by = c("year" = "year", "oid" = "oid")
  ) -> cpi_microdata

rm(basket)
rm(read_excel_allsheets)
gc()

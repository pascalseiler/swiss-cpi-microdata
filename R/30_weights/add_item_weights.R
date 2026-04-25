# ------------------------------------------------------------------------------
# add_item_weights.R
# ------------------------------------------------------------------------------
# Adds expenditure weights at IP level.
# ------------------------------------------------------------------------------

message("Adding item expenditure weights")

# basket LIK 2000
read_xlsx(paste0(PATH_INPUT,"/public/item_weights.xlsx"), sheet="LIK2000", skip=3, .name_repair = "minimal") %>%
  select(GP = 1, `2000`, `2001`, `2002`, `2003`, `2004`, `2005`) %>%
  pivot_longer(-GP, names_to = "year", values_to = "item_weight") %>%
  mutate(across(starts_with("20"), as.numeric)) %>%
  mutate(GP = suppressWarnings(as.integer(GP)), year = as.integer(year), item_weight = as.numeric(item_weight)) %>%

  bind_rows(
    # basket LIK 2005
    read_xlsx(paste0(PATH_INPUT,"/public/item_weights.xlsx"), sheet="LIK2005", skip=3, .name_repair = "minimal") %>%
      select(GP = 1, `2006`, `2007`, `2008`, `2009`, `2010`) %>%
      mutate(across(starts_with("20"), as.numeric)) %>%
      pivot_longer(-GP, names_to = "year", values_to = "item_weight") %>%
      mutate(GP = suppressWarnings(as.integer(GP)), year = as.integer(year), item_weight = as.numeric(item_weight)),
    # basket LIK 2010
    read_xlsx(paste0(PATH_INPUT,"/public/item_weights.xlsx"), sheet="LIK2010", skip=3, .name_repair = "minimal") %>%
      select(GP = 1, `2011`, `2012`, `2013`, `2014`, `2015`) %>%
      mutate(across(starts_with("20"), as.numeric)) %>%
      pivot_longer(-GP, names_to = "year", values_to = "item_weight") %>%
      mutate(GP = suppressWarnings(as.integer(GP)), year = as.integer(year), item_weight = as.numeric(item_weight)),
    # basket LIK 2015
    read_xlsx(paste0(PATH_INPUT,"/public/item_weights.xlsx"), sheet="LIK2015", skip=3, .name_repair = "minimal") %>%
      select(GP = 2, `2016`, `2017`, `2018`, `2019`, `2020`) %>%
      mutate(across(starts_with("20"), as.numeric)) %>%
      pivot_longer(-GP, names_to = "year", values_to = "item_weight") %>%
      mutate(GP = suppressWarnings(as.integer(GP)), year = as.integer(year), item_weight = as.numeric(item_weight)),
    # basket LIK 2020
    read_xlsx(paste0(PATH_INPUT,"/public/item_weights.xlsx"), sheet="LIK2020", skip=3, .name_repair = "minimal") %>%
      select(GP = 2, `2021`, `2022`, `2023`, `2024`, `2025`) %>%
      mutate(across(starts_with("20"), as.numeric)) %>%
      pivot_longer(-GP, names_to = "year", values_to = "item_weight") %>%
      mutate(GP = suppressWarnings(as.integer(GP)), year = as.integer(year), item_weight = as.numeric(item_weight))
  ) -> item_weights

# merge
cpi_microdata %>%
  left_join(item_weights, by = c("IP" = "GP", "year" = "year")) -> cpi_microdata

rm(item_weights)
gc()

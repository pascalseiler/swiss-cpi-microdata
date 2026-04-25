# ------------------------------------------------------------------------------
# add_coicop.R
# ------------------------------------------------------------------------------
# Adds COICOP classification at GP/IP level.
# ------------------------------------------------------------------------------

message("Adding COICOP classification")

# get COICOP
read_xlsx(paste0(PATH_INPUT,"/public/mapping_basket_COICOP.xlsx")) %>%
  mutate(
    COICOP = gsub("'","",COICOP)
  ) -> COICOP

# get COICOP special aggregates
read_xlsx(paste0(PATH_INPUT,
                 "/public/mapping_COICOP_sector.xlsx")) -> sector

cpi_microdata %>%
  left_join(COICOP %>%
              left_join(sector, by = "COICOP"), 
            by = c("IP" = "PosNo")) -> cpi_microdata

rm(COICOP)
rm(sector)
gc()

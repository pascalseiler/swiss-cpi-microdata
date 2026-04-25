# ------------------------------------------------------------------------------
# main.R
# ------------------------------------------------------------------------------
# Orchestrates construction of Swiss CPI micro price datasets.
# ------------------------------------------------------------------------------

source("R/00_config.R")

# --- RAW DATA IMPORT & CLEANING -----------------------------------------------
source("R/10_raw_import/load_raw_data.R")
source("R/10_raw_import/clean_raw_data.R")

# --- BASKET & CLASSIFICATIONS -------------------------------------------------
source("R/20_classifications/add_basket.R")
source("R/20_classifications/add_coicop.R")
source("R/20_classifications/add_item_indicators.R")

# --- EXPENDITURE WEIGHTS ------------------------------------------------------
source("R/30_weights/add_item_weights.R")
source("R/30_weights/add_region_weights.R")

# --- IDENTIFICATION OF PRICE SERIES -------------------------------------------
source("R/40_identification/identify_price_series.R")

# --- PLAUSIBILITY CHECKS ------------------------------------------------------
source("R/50_plausibility/make_quantity_plausible.R")
source("R/50_plausibility/make_price_plausible.R")

# --- TREATMENT OF TEMPORARY SALES ---------------------------------------------
source("R/60_sales/treat_sales.R")

# --- COMPUTATION OF PRICE CHANGES ---------------------------------------------
source("R/70_prices/compute_price_changes.R")

# --- SAMPLING DECISIONS -------------------------------------------------------
source("R/80_sampling/sampling_decisions.R")

# --- SAVE  --------------------------------------------------------
save(cpi_microdata, file = file.path(PATH_OUTPUT, "cpi_microdata.Rda"))

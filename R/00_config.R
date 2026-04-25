# ------------------------------------------------------------------------------
# 00_config.R
# ------------------------------------------------------------------------------
# Global configuration for Swiss CPI micro price pipeline
# This file defines paths, sample years, and global treatment options.
# It does not load or manipulate any data.
# ------------------------------------------------------------------------------

library(tidyverse)
library(data.table)
library(lubridate)
library(zoo)
library(here)
library(readxl)
library(readr)
library(Hmisc)

# Paths
PATH_INPUT  <- here("input")
PATH_OUTPUT <- here("output")
PATH_R      <- here("R")

# Sample period
YEAR_START <- 2008
YEAR_END   <- 2025

# ------------------------------------------------------------------------------
# Treatment switches (used only in sampling stage)
# ------------------------------------------------------------------------------

# TRUE: include
# FALSE: exclude
TREATMENT <- list(
  administered         = FALSE,            
  index                = FALSE,
  sales                = FALSE,            
  substitutions        = FALSE,
  scanner              = TRUE,            
  outlier_quantity     = 10,
  outlier_price_change = 0.01
)

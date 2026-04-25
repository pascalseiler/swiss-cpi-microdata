# ------------------------------------------------------------------------------
# config_case_I.R
# ------------------------------------------------------------------------------
# Global configuration for Case Study I.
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
YEAR_START <- 2000
YEAR_END   <- 2025

# ------------------------------------------------------------------------------
# Treatment switches (used only in sampling stage)
# ------------------------------------------------------------------------------

# TRUE: include
# FALSE: exclude
TREATMENT <- list(
  administered         = TRUE,            
  index                = TRUE,
  sales                = TRUE,            
  substitutions        = TRUE,
  scanner              = TRUE,            
  outlier_quantity     = 10,
  outlier_price_change = 0.01
)

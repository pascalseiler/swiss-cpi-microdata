# ------------------------------------------------------------------------------
# case_study_I.R
# ------------------------------------------------------------------------------
# Case Study I: Reconstruction of CPI inflation
# ------------------------------------------------------------------------------

load(file.path(PATH_OUTPUT, "case_study_I.Rda"))

# ------------------------------------------------------------------------------
# Step 1: Prepare observation-level data
# ------------------------------------------------------------------------------

cpi_microdata <- cpi_microdata %>%
  filter(
    !is.na(price),
    price > 0,
    !is.na(item_weight),
    item_weight > 0
  )
gc()

dta <- cpi_microdata %>%
  arrange(EP, outlet, price_series, date) %>%
  group_by(EP, outlet, price_series) %>%
  mutate(
    price_lag   = lag(price),
    date_lag    = lag(date),
    weeks_diff  = as.numeric(difftime(date, date_lag, units = "weeks"))
  ) %>%
  ungroup() %>%
  # Compute price relative (not log)
  mutate(pc = price / price_lag - 1) %>%
  # Drop missing relatives (first obs of each series)
  filter(!is.na(pc)) %>%
  # Keep only genuine month-on-month changes: gap < 5 weeks
  filter(weeks_diff < 5) %>%
  select(date, IP, pc, item_weight)
gc()

# ------------------------------------------------------------------------------
# Step 2: Trim outliers within each month (2th–98th percentile)
# ------------------------------------------------------------------------------

dta <- dta %>%
  group_by(date) %>%
  mutate(
    qt_upper = quantile(pc, 0.98, na.rm = TRUE),
    qt_lower = quantile(pc, 0.02, na.rm = TRUE)
  ) %>%
  filter(pc > qt_lower, pc < qt_upper) %>%
  select(-qt_upper, -qt_lower) %>%
  ungroup()

# ------------------------------------------------------------------------------
# Step 3: Average within IP x month
# ------------------------------------------------------------------------------

dta <- dta %>%
  group_by(date, IP) %>%
  summarise(
    pc          = mean(pc, na.rm = TRUE),
    item_weight = mean(item_weight, na.rm = TRUE),
    .groups = "drop"
  )

# ------------------------------------------------------------------------------
# Step 4: Weighted mean across IPs within each month
# ------------------------------------------------------------------------------

monthly <- dta %>%
  group_by(date) %>%
  summarise(
    infl_mom = weighted.mean(pc, item_weight, na.rm = TRUE),
    .groups = "drop"
  ) %>%
  arrange(date)

# ------------------------------------------------------------------------------
# Step 5: Chain index and compute YoY
# ------------------------------------------------------------------------------

monthly$cpi <- NA_real_
monthly$cpi[1] <- 1 * (1 + monthly$infl_mom[1])
for (i in 2:nrow(monthly)) {
  monthly$cpi[i] <- monthly$cpi[i - 1] * (1 + monthly$infl_mom[i])
}

monthly <- monthly %>%
  mutate(
    cpi_lag12      = lag(cpi, 12),
    infl_yoy_micro = (cpi / cpi_lag12 - 1) * 100
  ) %>%
  filter(!is.na(infl_yoy_micro))

# ------------------------------------------------------------------------------
# Step 6: Load official CPI
# ------------------------------------------------------------------------------

raw_cpi <- read_xlsx(
  file.path(PATH_INPUT, "public/cpi.xlsx"),
  sheet     = "INDEX_m",
  skip      = 3,
  col_types = "numeric",
  n_max     = 1
) %>% select(-(1:14))

date_seq <- seq.Date(
  from       = as.Date("1982-12-01"),
  by         = "month",
  length.out = ncol(raw_cpi)
)

official_cpi <- raw_cpi %>%
  pivot_longer(everything(), names_to = "col", values_to = "cpi_index") %>%
  mutate(date = date_seq) %>%
  select(date, cpi_index) %>%
  arrange(date) %>%
  mutate(
    infl_yoy_official = (cpi_index / lag(cpi_index, 12) - 1) * 100
  ) %>%
  filter(!is.na(infl_yoy_official))

# ------------------------------------------------------------------------------
# Step 7: Merge and plot
# ------------------------------------------------------------------------------

plot_data <- monthly %>%
  select(date, infl_yoy_micro) %>%
  rename(infl = infl_yoy_micro) %>%
  mutate(series = "Micro CPI") %>%
  bind_rows(
    official_cpi %>%
      select(date, infl = infl_yoy_official) %>%
      mutate(series = "Official CPI")
  ) %>%
  filter(date >= min(monthly$date))

fig_yoy <- ggplot(plot_data, aes(x = date, y = infl,
                                 color = series, group = series)) +
  geom_line(linewidth = 0.6) +
  scale_color_manual(
    values = c("Micro CPI" = "#EB811B", "Official CPI" = "#23373B")
  ) +
  scale_x_date(date_breaks = "2 years", date_labels = "%Y") +
  labs(x = NULL, y = NULL, color = NULL) +
  theme_classic(base_size = 11) +
  theme(
    legend.position  = "bottom",
    axis.text.x      = element_text(angle = 45, hjust = 1),
    panel.grid.major = element_line(color = "grey92", linewidth = 0.3)
  )

ggsave(
  file.path(PATH_OUTPUT, "cpi_comparison_yoy.png"),
  fig_yoy, width = 90*(16/9), height=90, units = "mm"
)

# ------------------------------------------------------------------------------
# Step 8: Summary statistics
# ------------------------------------------------------------------------------

comparison <- monthly %>%
  select(date, infl_yoy_micro) %>%
  left_join(official_cpi %>% select(date, infl_yoy_official), by = "date")

comparison %>%
  filter(date >= "2008-01-01") %>%
  summarise(
    corr = cor(infl_yoy_micro, infl_yoy_official, use = "complete.obs"),
    mae  = mean(abs(infl_yoy_micro - infl_yoy_official), na.rm = TRUE),
    rmse = sqrt(mean((infl_yoy_micro - infl_yoy_official)^2, na.rm = TRUE))
  ) %>%
  print()

# ------------------------------------------------------------------------------
# case_study_II.R
# ------------------------------------------------------------------------------
# Case Study II: Analysis of basic price-setting moments
# ------------------------------------------------------------------------------

load(file.path(PATH_OUTPUT, "case_study_II.Rda"))

# ------------------------------------------------------------------------------
# Calculate price-setting moments
# ------------------------------------------------------------------------------

cpi_microdata %>%
  group_by(date, IP, EP) %>%
  dplyr::summarize(
    # observations
    obs = sum(collection_indicator, na.rm=T),
    # price changes
    pc = sum(price_change_indicator, na.rm=T),
    pc_pos = sum(price_log_diff>0, na.rm=T),
    pc_neg = sum(price_log_diff<0, na.rm=T),
    # size
    s = mean(abs(price_log_diff[!is.na(price_change_indicator)])*100,na.rm=T),
    s_pos = mean(price_log_diff[price_log_diff>0 & !is.na(price_change_indicator)],na.rm=T)*100,
    s_neg = mean(price_log_diff[price_log_diff<0 & !is.na(price_change_indicator)],na.rm=T)*100,
    # weight
    weight = median(item_weight, na.rm=T)
  ) %>%
  mutate(
    # frequency
    f = pc/obs,
    f_pos = pc_pos/obs,
    f_neg = pc_neg/obs
  ) -> moments_EP

# clean
moments_EP %>%
  mutate(
    # frequency
    f = na_if(f, NaN),
    f = na_if(f, Inf),
    f_pos = na_if(f_pos, NaN),
    f_pos = na_if(f_pos, Inf),
    f_neg = na_if(f_neg, NaN),
    f_neg = na_if(f_neg, Inf),
    # size
    s = na_if(s, NaN),
    s_pos = na_if(s_pos, NaN),
    s_neg = na_if(s_neg, NaN)
  ) -> moments_EP

moments_EP %>%
  group_by(date, IP) %>%
  dplyr::summarize(
    f = mean(f, na.rm=T),
    f_pos = mean(f_pos, na.rm=T),
    f_neg = mean(f_neg, na.rm=T),
    s = mean(s, na.rm=T),
    s_pos = mean(s_pos, na.rm=T),
    s_neg = mean(s_neg, na.rm=T),
    weight = median(weight, na.rm=T)
  ) -> moments_IP

# agg: total ----
mindate <- min(moments_IP$date)

moments_IP %>%
  filter(date > mindate) %>%
  group_by(date) %>%
  summarise(
    # frequency: collection (baseline)
    f_m = wtd.mean(x = f, weights = weight, normwt = TRUE, na.rm = T),
    f_md = wtd.quantile(x = f, weights = weight, probs = .5, normwt = TRUE, na.rm=T),
    f_pos_m = wtd.mean(f_pos, weights = weight, normwt = TRUE, na.rm = T),
    f_pos_md = wtd.quantile(f_pos, weights = weight, probs = .5, normwt = TRUE, na.rm=T),
    f_neg_m = wtd.mean(f_neg, weights = weight, normwt = TRUE, na.rm = T),
    f_neg_md = wtd.quantile(f_neg, weights = weight, probs = .5, normwt = TRUE, na.rm=T),
    # size (absolute)
    s_m = wtd.mean(x = s, weights = weight, normwt = TRUE, na.rm = T),
    s_md = tryCatch({wtd.quantile(x = s, weights = weight, probs = .5, normwt = TRUE, na.rm=T)}, error = function(e){NA}),
    # s increases/decreases
    s_pos_m = wtd.mean(s_pos, weights = weight, normwt = TRUE, na.rm = T),
    s_pos_md = tryCatch({wtd.quantile(s_pos, weights = weight, probs = .5, normwt = TRUE, na.rm=T)}, error = function(e){NA}),
    s_neg_m = wtd.mean(s_neg, weights = weight, normwt = TRUE, na.rm = T),
    s_neg_md = tryCatch({wtd.quantile(s_neg, weights = weight, probs = .5, normwt = TRUE, na.rm=T)}, error = function(e){NA})
  ) -> moments_total

# ------------------------------------------------------------------------------
# Plots: Analysis of basic price-setting moments
# ------------------------------------------------------------------------------

# plot: frequency of price changes
g <- ggplot(moments_total) +
  geom_line(mapping = aes(x = date, y = f_md*100, col = "All price changes")) +
  labs(
    y = NULL,
    x = NULL,
    col = NULL
  ) +
  theme_classic(base_size = 11) +
  theme(panel.grid.major = element_line(color = "grey92", linewidth = 0.3)) +
  scale_y_continuous(limits = c(1, 35)) +
  theme(legend.position = "bottom")+
  scale_color_manual(values = "#23373B")
ggsave(g, file= paste0(PATH_OUTPUT, "/f.png"), 
       width = 90, height=90, units = "mm")  

# plot: frequency of price increases/decreases
g <- ggplot(moments_total) +
  geom_line(mapping = aes(x = date, y = f_pos_md*100, col = "Price increases")) +
  geom_line(mapping = aes(x = date, y = f_neg_md*100, col = "Price decreases")) +
  labs(
    y = NULL,
    x = NULL,
    col = NULL
  ) +
  theme_classic(base_size = 11) +
  theme(panel.grid.major = element_line(color = "grey92", linewidth = 0.3)) +
  scale_y_continuous(limits = c(1, 35)) +
  theme(legend.position = "bottom") +
  scale_color_manual(values = c("#EB811B",
                                "#C0D3D8"))
ggsave(g, file= paste0(PATH_OUTPUT, "/f_pos_neg.png"), 
       width = 90, height=90, units = "mm")  

# plot: size of price changes
g <- ggplot(moments_total) +
  geom_line(mapping = aes(x = date, y = s_md, col = "All price changes")) +
  labs(
    y = NULL,
    x = NULL,
    col = NULL
  ) +
  theme_classic(base_size = 11) +
  theme(panel.grid.major = element_line(color = "grey92", linewidth = 0.3)) +
  scale_y_continuous(limits = c(0, 16)) +
  theme(legend.position = "bottom") +
  scale_color_manual(values = "#23373B")
ggsave(g, file= paste0(PATH_OUTPUT, "/s.png"), 
       width = 90, height=90, units = "mm") 

# plot: size of price increases/decreases
g <- ggplot(moments_total) +
  geom_line(mapping = aes(x = date, y = s_pos_md, col = "Price increases")) +
  geom_line(mapping = aes(x = date, y = abs(s_neg_md), col = "Price decreases")) +
  labs(
    y = NULL,
    x = NULL,
    col = NULL
  ) +
  theme_classic(base_size = 11) +
  theme(panel.grid.major = element_line(color = "grey92", linewidth = 0.3)) +
  scale_y_continuous(limits = c(0, 16)) +
  theme(legend.position = "bottom") +
  scale_color_manual(values = c("#EB811B",
                                "#C0D3D8"))
ggsave(g, file= paste0(PATH_OUTPUT, "/s_pos_neg.png"), 
       width = 90, height=90, units = "mm") 

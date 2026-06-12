# 45-degree country scatters (young vs old), arrows trace 2004-06 -> 2016-18:
#   Figure_5.pdf        - college / HS-or-higher shares
#   Figure_6.pdf - within-age wage premia
# Both read sheets from 99_model_moments_full.xlsx (built by load_LISSY_99_model_full.R).

xlsx_moments <- sprintf("%s/99_model_moments_full.xlsx", Temp_folder)

# country groups (paper convention)
RICH <- c("Australia","Austria","Belgium","Canada","Czechia","Denmark","Finland",
          "France","Germany","Ireland","Israel","Italy","Netherlands","Norway",
          "Slovenia","Spain","Sweden","Switzerland","United Kingdom","United States")
POOR <- c("Brazil","Chile","Colombia","Estonia","Mexico","Paraguay","Peru","Poland",
          "Romania","Serbia","Slovakia","Uruguay")
ANCHOR <- c("United States","Italy","Norway","Mexico","Romania","Peru")

COL_RICH <- "#1f4e79"
COL_POOR <- "#c0392b"
GREY     <- "#7a7a7a"

# shared theme/guides for the two figures
common_theme <- theme_minimal(base_size = 11) +
  theme(panel.grid.minor = element_blank(),
        panel.grid.major = element_line(color = "grey88", linewidth = 0.25),
        strip.text       = element_text(size = 12),
        axis.title       = element_text(size = 11),
        axis.text        = element_text(size = 9.5),
        legend.position  = "bottom",
        legend.key.width = unit(14, "pt"),
        panel.spacing.x  = unit(18, "pt"),
        plot.margin      = margin(2, 2, 2, 2))

common_guides <- guides(color = "none",
                        fill = guide_legend(title = NULL,
                                            override.aes = list(shape = 21, color = "white",
                                                                size = 3.2, stroke = 0.4)))

################################################################################
# 1) Education shares: college (panel a) and HS-or-higher (panel b)

sheets_s <- c("educ_lh2","educ_lh4","educ_hs2","educ_hs4","educ_college2","educ_college4")
df_s <- Reduce(function(a, b) full_join(a, b, by = c("Country","year")),
               lapply(sheets_s, function(s) read.xlsx(xlsx_moments, sheet = s)))
df_s %<>% filter(Country != "Total" & Country %in% c(RICH, POOR)) %>% drop_na()

# endpoints: first wave in 2004-06, last wave in 2016-18 (keep countries with both)
w1_s <- df_s %>% filter(year >= 2004 & year <= 2006) %>% group_by(Country) %>% filter(year == min(year)) %>% ungroup()
w5_s <- df_s %>% filter(year >= 2016 & year <= 2018) %>% group_by(Country) %>% filter(year == max(year)) %>% ungroup()

endpoints_s <- inner_join(w1_s, w5_s, by = "Country", suffix = c("_04","_18")) %>%
  transmute(Country,
            group  = factor(ifelse(Country %in% RICH, "Rich", "Poor"), levels = c("Rich","Poor")),
            co_y04 = educ_college2_04, co_o04 = educ_college4_04,
            co_y18 = educ_college2_18, co_o18 = educ_college4_18,
            hh_y04 = 1 - educ_lh2_04,  hh_o04 = 1 - educ_lh4_04,
            hh_y18 = 1 - educ_lh2_18,  hh_o18 = 1 - educ_lh4_18)

long_s <- endpoints_s %>%
  pivot_longer(cols = -c(Country, group),
               names_to = c("bucket","axis","year"), names_pattern = "(co|hh)_(y|o)(04|18)") %>%
  pivot_wider(names_from = c(axis, year), values_from = value) %>%
  rename(x0 = y_04, y0 = o_04, x1 = y_18, y1 = o_18) %>%
  mutate(bucket = factor(bucket, levels = c("co","hh"),
                         labels = c("(a) College or Higher", "(b) High School or Higher")))

ends_s_2004 <- long_s %>% dplyr::select(Country, group, bucket, x = x0, y = y0)
ends_s_2018 <- long_s %>% dplyr::select(Country, group, bucket, x = x1, y = y1) %>%
  mutate(label = ifelse(Country %in% ANCHOR, Country, NA_character_))

ggplot() +
  geom_abline(slope = 1, intercept = 0, color = GREY, linetype = "dashed", linewidth = 0.35) +
  geom_segment(data = long_s, aes(x = x0, y = y0, xend = x1, yend = y1, color = group),
               arrow = arrow(length = unit(0.07, "inches"), type = "closed"),
               linewidth = 0.35, alpha = 0.75, show.legend = FALSE) +
  geom_point(data = ends_s_2004, aes(x = x, y = y, color = group),
             shape = 21, fill = NA, size = 1.6, stroke = 0.55, alpha = 0.9) +
  geom_point(data = ends_s_2018, aes(x = x, y = y, fill = group),
             shape = 21, color = "white", size = 1.9, stroke = 0.25) +
  ggrepel::geom_text_repel(data = subset(ends_s_2018, !is.na(label)),
                           aes(x = x, y = y, label = label, color = group),
                           size = 3, box.padding = 0.45, point.padding = 0.30,
                           min.segment.length = 0.10, segment.size = 0.25, segment.alpha = 0.55,
                           seed = 42, max.overlaps = Inf, show.legend = FALSE) +
  facet_wrap(~ bucket, nrow = 1) +
  scale_x_continuous(limits = c(0, 1), breaks = seq(0, 1, 0.25),
                     labels = scales::label_percent(accuracy = 1), expand = expansion(mult = c(0.01, 0.01))) +
  scale_y_continuous(limits = c(0, 1), breaks = seq(0, 1, 0.25),
                     labels = scales::label_percent(accuracy = 1), expand = expansion(mult = c(0.01, 0.01))) +
  scale_color_manual(values = c(Rich = COL_RICH, Poor = COL_POOR), name = NULL) +
  scale_fill_manual (values = c(Rich = COL_RICH, Poor = COL_POOR), name = NULL) +
  coord_fixed() +
  labs(x = "Share among 25-34 (young)", y = "Share among 55-64 (old)") +
  common_theme + common_guides

ggsave(file.path(Figures_folder, "Figure_5.pdf"), width = 9, height = 5, units = "in", dpi = 300)

################################################################################
# 2) Within-age wage premium: college (panel a) and HS-or-higher (panel b)

sheets_w <- c("l02","l05","l12","l15","l22","l25","educ_hs2","educ_hs5","educ_college2","educ_college5")
df_w <- Reduce(function(a, b) full_join(a, b, by = c("Country","year")),
               lapply(sheets_w, function(s) read.xlsx(xlsx_moments, sheet = s)))

# 99_model_moments_full uses "Czech Republic"; standardise to "Czechia" after grouping
RICH_W <- c(setdiff(RICH, "Czechia"), "Czech Republic")

df_w %<>% filter(Country != "Total" & Country %in% c(RICH_W, POOR)) %>% drop_na() %>%
  mutate(col_young = l02 / l22, col_old = l05 / l25,                      # college premium (denom = <HS)
         hs_young  = l12 / l22, hs_old  = l15 / l25,
         hh_young  = (educ_hs2 * hs_young + educ_college2 * col_young) / (educ_hs2 + educ_college2),
         hh_old    = (educ_hs5 * hs_old   + educ_college5 * col_old)   / (educ_hs5 + educ_college5))

w1_w <- df_w %>% filter(year >= 2004 & year <= 2006) %>% group_by(Country) %>% filter(year == min(year)) %>% ungroup()
w5_w <- df_w %>% filter(year >= 2016 & year <= 2018) %>% group_by(Country) %>% filter(year == max(year)) %>% ungroup()

endpoints_w <- inner_join(w1_w, w5_w, by = "Country", suffix = c("_04","_18")) %>%
  transmute(Country,
            group  = factor(ifelse(Country %in% RICH_W, "Rich", "Poor"), levels = c("Rich","Poor")),
            co_y04 = col_young_04, co_o04 = col_old_04,
            co_y18 = col_young_18, co_o18 = col_old_18,
            hh_y04 = hh_young_04,  hh_o04 = hh_old_04,
            hh_y18 = hh_young_18,  hh_o18 = hh_old_18) %>%
  mutate(Country = dplyr::recode(Country, "Czech Republic" = "Czechia"))

long_w <- endpoints_w %>%
  pivot_longer(cols = -c(Country, group),
               names_to = c("bucket","axis","year"), names_pattern = "(co|hh)_(y|o)(04|18)") %>%
  pivot_wider(names_from = c(axis, year), values_from = value) %>%
  rename(x0 = y_04, y0 = o_04, x1 = y_18, y1 = o_18) %>%
  mutate(bucket = factor(bucket, levels = c("co","hh"),
                         labels = c("(a) College wage premium", "(b) HS-or-higher wage premium")))

ends_w_2004 <- long_w %>% dplyr::select(Country, group, bucket, x = x0, y = y0)
ends_w_2018 <- long_w %>% dplyr::select(Country, group, bucket, x = x1, y = y1) %>%
  mutate(label = ifelse(Country %in% ANCHOR, Country, NA_character_))

# common (log) axis range across both panels
all_w_vals <- c(long_w$x0, long_w$y0, long_w$x1, long_w$y1)
lim_w <- c(min(all_w_vals, na.rm = TRUE) / 1.05, max(all_w_vals, na.rm = TRUE) * 1.05)

ggplot() +
  geom_abline(slope = 1, intercept = 0, color = GREY, linetype = "dashed", linewidth = 0.35) +
  geom_segment(data = long_w, aes(x = x0, y = y0, xend = x1, yend = y1, color = group),
               arrow = arrow(length = unit(0.07, "inches"), type = "closed"),
               linewidth = 0.35, alpha = 0.75, show.legend = FALSE) +
  geom_point(data = ends_w_2004, aes(x = x, y = y, color = group),
             shape = 21, fill = NA, size = 1.6, stroke = 0.55, alpha = 0.9) +
  geom_point(data = ends_w_2018, aes(x = x, y = y, fill = group),
             shape = 21, color = "white", size = 1.9, stroke = 0.25) +
  ggrepel::geom_text_repel(data = subset(ends_w_2018, !is.na(label)),
                           aes(x = x, y = y, label = label, color = group),
                           size = 3, box.padding = 0.45, point.padding = 0.30,
                           min.segment.length = 0.10, segment.size = 0.25, segment.alpha = 0.55,
                           seed = 42, max.overlaps = Inf, show.legend = FALSE) +
  facet_wrap(~ bucket, nrow = 1) +
  scale_x_log10(limits = lim_w, breaks = c(1, 1.5, 2, 3, 5, 7),
                labels = function(b) paste0(formatC(b, format = "g"), "×"), expand = expansion(mult = c(0.01, 0.01))) +
  scale_y_log10(limits = lim_w, breaks = c(1, 1.5, 2, 3, 5, 7),
                labels = function(b) paste0(formatC(b, format = "g"), "×"), expand = expansion(mult = c(0.01, 0.01))) +
  scale_color_manual(values = c(Rich = COL_RICH, Poor = COL_POOR), name = NULL) +
  scale_fill_manual (values = c(Rich = COL_RICH, Poor = COL_POOR), name = NULL) +
  coord_fixed() +
  labs(x = "Premium for 25-34 (young)", y = "Premium for 55-64 (old)") +
  common_theme + common_guides

ggsave(file.path(Figures_folder, "Figure_6.pdf"), width = 9, height = 5, units = "in", dpi = 300)

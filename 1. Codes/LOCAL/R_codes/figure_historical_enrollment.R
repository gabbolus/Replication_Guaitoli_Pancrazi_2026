### PRODUCE A FIGURE OF HISTORICAL COLLEGE ENROLMENT RATE FOR THE COUNTRIES IN OUR SAMPLE
enroll_data <- read.csv(file=sprintf("%s/WorldBank/Education_enrollment/API_SE.TER.ENRR_DS2_en_csv_v2_1423.csv",Data_folder),
                        skip=4)

enroll_data %<>% filter(Country.Name %in% DATA$Country) %>%
  dplyr::select(Country=Country.Name, starts_with("X")) %>%
  pivot_longer(cols = -Country, names_to = "year", values_to = "enrollment_rate") %>%
  mutate(year = suppressWarnings(as.numeric(gsub("X", "", year))))  # any non-year header -> NA expected

enroll_data %<>% mutate(Country_Group = as.logical(FALSE)) %>%
  mutate(Country_Group = case_when(Country=="Australia" ~ TRUE,
                                   Country=="Austria" ~ TRUE,
                                   Country=="Belgium" ~ TRUE,
                                   Country=="Brazil" ~ FALSE,
                                   Country=="Canada" ~ TRUE,
                                   Country=="Chile" ~ FALSE,
                                   Country=="Colombia" ~ FALSE,
                                   Country=="Czechia" ~ TRUE,
                                   Country=="Denmark" ~ TRUE,
                                   Country=="Estonia" ~ FALSE,
                                   Country=="Finland" ~ TRUE,
                                   Country=="France" ~ TRUE,
                                   Country=="Georgia" ~ FALSE,
                                   Country=="Germany" ~ TRUE,
                                   Country=="Ivory Coast" ~ FALSE,
                                   Country=="Ireland" ~ TRUE,
                                   Country=="Italy" ~ TRUE,
                                   Country=="Israel" ~ TRUE,
                                   Country=="Japan" ~ TRUE,
                                   Country=="Lithuania" ~ FALSE,
                                   Country=="Mali" ~ FALSE,
                                   Country=="Mexico" ~ FALSE,
                                   Country=="Netherlands" ~ TRUE,
                                   Country=="Norway" ~ TRUE,
                                   Country=="Panama" ~ FALSE,
                                   Country=="Paraguay" ~ FALSE,
                                   Country=="Peru" ~ FALSE,
                                   Country=="Poland" ~ FALSE,
                                   Country=="Romania" ~ FALSE,
                                   Country=="Russia" ~ FALSE,
                                   Country=="Serbia" ~ FALSE,
                                   Country=="Slovakia" ~ FALSE,
                                   Country=="Slovenia" ~ TRUE,
                                   Country=="South Africa" ~ FALSE,
                                   Country=="Spain" ~ TRUE,
                                   Country=="Sweden" ~ TRUE,
                                   Country=="Switzerland" ~ TRUE,
                                   Country=="United Kingdom" ~ TRUE,
                                   Country=="United States" ~ TRUE,
                                   Country=="Uruguay" ~ FALSE,
                                   Country=="Vietnam" ~ FALSE,
                                   TRUE ~ FALSE))

# impute missing osservations between the first and the last observation of each country for plotting.
# Only interpolate when a country has at least two non-missing observations; otherwise leave the
# series unchanged (zoo::na.approx errors on groups with fewer than two non-NA values).
enroll_data %<>% group_by(Country) %>%
  arrange(year, .by_group = TRUE) %>%
  mutate(enrollment_rate = if (sum(!is.na(enrollment_rate)) >= 2)
                             zoo::na.approx(enrollment_rate, x = year, na.rm = FALSE)
                           else enrollment_rate) %>%
  ungroup()

safe_colorblind_palette <- c("#88CCEE", "#CC6677", "#DDCC77", "#117733", "#332288", "#AA4499",
                             "#44AA99", "#999933", "#882255", "#661100", "#6699CC", "#888888")
scales::show_col(safe_colorblind_palette)

# one label per country, placed at the start (earliest observed year) of its line
labels_enroll <- enroll_data %>% filter(!is.na(enrollment_rate)) %>%
  group_by(Country) %>% filter(year == min(year)) %>% ungroup()

#plot AGIR by country over year
ggplot(enroll_data, aes(x=year, y=enrollment_rate, color=Country)) +
  geom_line(aes(group=Country), alpha=1,
            linewidth=1) +
  geom_point(aes(shape=Country), size=1.5) +
  geom_hline(yintercept=0.5, linetype="dashed", color="black", linewidth=0.5) +
  geom_vline(xintercept=1969, color="black", linewidth=0.5) +
  geom_vline(xintercept=1985, color="black", linewidth=0.5) +
  geom_point(aes(shape=Country),
             stroke=0.3,
             colour="black",
             fill="white") +
  labs(x="Year",
       y="College Enrollment",
       color="Country") +
  theme_minimal()+
  theme(legend.position="bottom",
        legend.direction = "horizontal",
        text=element_text(size=10)) +
  grids(axis = "xy",color = "grey92", size =0.5, linetype = "dashed") +
  #add labels on the image, with the names of the country at the beginning of the lines
  geom_text_repel(data = labels_enroll,
                  aes(label = Country),
                  nudge_x = 1,
                  direction = "y",
                  color='black',
                  hjust = 1,
                  segment.color = NA,
                  size=3)
ggsave(file.path(Figures_folder, "education_enrollment_historical_individualcountries.pdf"), width = 5, height = 5, units="in", dpi = 300)

enroll_data_average <- enroll_data %>% filter(year>=2000 & year<=2018) %>% group_by(Country_Group, year) %>% summarise(enrollment_rate = mean(enrollment_rate, na.rm=TRUE)) %>% ungroup()

enroll_data_average %<>% mutate(Country_Group = case_when(Country_Group == FALSE ~ 'Poorer',
                                                   Country_Group == TRUE ~ 'Richer'))

ggplot(enroll_data_average, aes(x=year, y=enrollment_rate, color=Country_Group)) +
  geom_line(aes(group=Country_Group), alpha=1,
            linewidth=1) +
  geom_point(aes(shape=Country_Group), size=1.5) +
  geom_hline(yintercept=56.7, linetype="dashed", color="black", linewidth=0.5) +
  geom_vline(xintercept=2003, color="black", linewidth=0.5) +
  geom_vline(xintercept=2009, color="black", linewidth=0.5) +
  geom_point(aes(shape=Country_Group),
             stroke=0.3,
             colour="black",
             fill="white") +
  labs(x="Year",
       y="College Enrollment",
       color="Country Group",
       shape="Country Group") +
  scale_color_manual(values=c("red", "darkblue"))+
  theme_minimal()+
  theme(legend.position="bottom",
        legend.direction = "horizontal",
        text=element_text(size=10)) +
  grids(axis = "xy",color = "grey92", size =0.5, linetype = "dashed")
ggsave(file.path(Figures_folder, "education_enrollment_historical.pdf"), width = 5, height = 5, units="in", dpi = 300)

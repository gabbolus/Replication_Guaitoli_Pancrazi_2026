

source("./LOCAL/R_codes/prepare_data.R")

vec_variables1 <- c("income_ratio")

data_agir_historical <- read.xlsx(sprintf("%s/21_AGIR_income_historical.xlsx",Temp_folder), sheet = 'income_ratio') %>% dplyr::select(Country, year)


for (i in vec_variables1){
  temp <- read.xlsx(sprintf("%s/21_AGIR_income_historical.xlsx",Temp_folder), sheet = i)
  data_agir_historical %<>% left_join(temp, by=c('Country','year'))
}


# Assign rich/poor group
data_agir_historical %<>% mutate(Country_Group = as.logical(FALSE)) %>%
  mutate(Country_Group = case_when(Country=="Australia" ~ TRUE,
                                   Country=="Austria" ~ TRUE,
                                   Country=="Belgium" ~ TRUE,
                                   Country=="Brazil" ~ FALSE,
                                   Country=="Canada" ~ TRUE,
                                   Country=="Chile" ~ FALSE,
                                   Country=="Colombia" ~ FALSE,
                                   Country=="Czech Republic" ~ TRUE,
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

#define wave years
data_agir_historical %<>% mutate(wave = (year-2004) %/% 3 +1)

data_agir_historical %<>% rename(AGIR = income_ratio)


data_agir_historical %<>% bind_rows(
  data_agir %>% dplyr::select(Country, year, AGIR, Country_Group, wave)
)

data_agir_historical %<>% filter(Country=="Germany" | 
                                   Country=="Italy" | 
                                   Country=="United States" | 
                                   Country=="Brazil" | 
                                   Country=="Canada" | 
                                   Country=="United Kingdom" | 
                                   Country=="Netherlands" | 
                                   Country=="Spain")

data_agir_historical %<>% filter(!( Country=="Spain" & year<1990)) # change in survey
data_agir_historical %<>% mutate(Country = case_when(Country=="Spain" & year<2004 ~ 'Spain - HBS',
                                                     Country=="Spain" & year>=2004 ~ 'Spain - SILC',
                                                     TRUE ~ Country)) # change in survey

#interpolate missing osservations
data_agir_historical %<>% group_by(Country) %>% arrange(year) %>%
  mutate(AGIR = zoo::na.approx(AGIR, na.rm=FALSE)) %>% ungroup()

safe_colorblind_palette <- c("#88CCEE", "#CC6677", "#DDCC77", "#117733", "#332288", "#AA4499", 
                             "#44AA99", "#999933", "#882255", "#661100", "#6699CC", "#888888")
scales::show_col(safe_colorblind_palette)



#data for labels
labels_data <-data_agir_historical %>% group_by(Country) %>% filter(is.na(AGIR)==FALSE) %>%
  filter( (Country %in% c("Germany",
                          "Netherlands",
                          "United Kingdom",
                          "United States",
                          "Spain - HBS") & year==min(year)) |
          (Country %in% c("Canada",
                          "Italy",
                          "Brazil",
                          "Spain - SILC") & year==max(year)) ) %>% ungroup()

#plot AGIR by country over year
ggplot(data_agir_historical, aes(x=year, y=AGIR, color=Country)) +
  geom_line(aes(group=Country), alpha=1, 
            linewidth=1) +
  geom_point(aes(shape=Country), size=0.7) +
  geom_hline(yintercept=1, linetype="dashed", color="black", linewidth=0.5) +
  geom_vline(xintercept=2004, color="black", linewidth=0.5) +
  geom_point(aes(shape=Country),
             stroke=0.3,
             colour="black",
             fill="white") +
  labs(x="Year",
       y="AGIR",
       color="Country") +
  scale_color_manual(values=safe_colorblind_palette)+
  theme_minimal()+
  theme(legend.position="bottom",
        legend.direction = "horizontal",
        text=element_text(size=10)) +
  grids(axis = "xy",color = "grey92", size =0.5, linetype = "dashed") +
  #add labels on the image, with the names of the country at the beginning of the lines
  geom_text_repel(data = labels_data,
                  aes(label = Country),
                  nudge_x = 1,
                  direction = "y",
                  color='black',
                  hjust = 1,
                  segment.color = NA,
                  size=3)
ggsave(file.path(Figures_folder, "Figure1_years_historical.pdf"), width = 7, height = 5, units="in", dpi = 300) 

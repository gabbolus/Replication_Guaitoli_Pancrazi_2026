# AGIR LEVEL DECOMPOSITION FOR EACH COUNTRY

# read the data
source("./LOCAL/R_codes/load_LISSY_13_model_full.R")
source("./LOCAL/R_codes/prepare_data.R")

#load the data

vec_variables=c("y12", "y02",
                "y23", "y13", "y03",
                "y24", "y14", "y04",
                "y25", "y15", "y05",
                "y26", "y16", "y06",
                "N_2", "N_3", "N_4", "N_5", "N_6",
                "l22", "l12", "l02",
                "l23", "l13", "l03",
                "l24", "l14", "l04",
                "l25", "l15", "l05",
                "l26", "l16", "l06",
                "e22", "e12", "e02",
                "e23", "e13", "e03",
                "e24", "e14", "e04",
                "e25", "e15", "e05",
                "e26", "e16", "e06",
                "yp22", "yp12", "yp02",
                "yp23", "yp13", "yp03",
                "yp24", "yp14", "yp04",
                "yp25", "yp15", "yp05",
                "yp26", "yp16", "yp06",
                "ye22", "ye12", "ye02",
                "ye23", "ye13", "ye03",
                "ye24", "ye14", "ye04",
                "ye25", "ye15", "ye05",
                "ye26", "ye16", "ye06")
vec_variables_2 = c("educ_lh2", "educ_lh3", "educ_lh4", "educ_lh5", "educ_lh6",
                    "educ_hs2", "educ_hs3", "educ_hs4", "educ_hs5", "educ_hs6",
                    "educ_college2", "educ_college3", "educ_college4", "educ_college5", "educ_college6")


data_moments <- read.xlsx(sprintf("%s/99_model_moments_full.xlsx",Temp_folder), sheet = 'y22') %>% dplyr::select(Country, year, y22)

for (i in vec_variables){
  temp <- read.xlsx(sprintf("%s/99_model_moments_full.xlsx",Temp_folder), sheet = i)
  data_moments %<>% left_join(temp, by=c('Country','year'))
}
for (i in vec_variables_2){
  temp <- read.xlsx(sprintf("%s/99_model_moments_full.xlsx",Temp_folder), sheet = i)
  data_moments %<>% left_join(temp, by=c('Country','year'))
}

data_moments %<>% filter(!Country=="Greece" & !Country=="Total")

initial_gdp <- data_agir %>% filter(year==minyear) %>% dplyr::select(Country, GDP_PPP)
initial_gdp <- initial_gdp[order(-initial_gdp$GDP_PPP),]
country_order <- initial_gdp$Country
data_moments %<>% mutate(Country=factor(Country,levels=country_order))

data_moments %<>% mutate(Country_Group = as.logical(FALSE)) %>%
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


# now define the variables that we are going to calibrate the model to:
# 1) relative wage relative to high school (this make the denominator more stable) = w_s/w_L
# 2) employment rates = l
# 3) relative wages of old and young within the same skill = g
# 4) education rates = rho
# 5) add relative outside options for overidentification


data_moments %<>% mutate(w_relative_0 = l02/l22,
                         w_relative_1 = l12/l22,
                         w_relative_2 = l22/l22,
                         transfer_0_2 = (y02 - l02*e02)/l02/(1-e02),
                         transfer_1_2 = (y12 - l12*e12)/l12/(1-e12),
                         transfer_2_2 = (y22 - l22*e22)/l22/(1-e22),
                         transfer_0_3 = (y03 - l03*e03)/l02/(1-e03),
                         transfer_1_3 = (y13 - l13*e13)/l12/(1-e13),
                         transfer_2_3 = (y23 - l23*e23)/l22/(1-e23),
                         transfer_0_4 = (y04 - l04*e04)/l02/(1-e04),
                         transfer_1_4 = (y14 - l14*e14)/l12/(1-e14),
                         transfer_2_4 = (y24 - l24*e24)/l22/(1-e24),
                         transfer_0_5 = (y05 - l05*e05)/l02/(1-e05),
                         transfer_1_5 = (y15 - l15*e15)/l12/(1-e15),
                         transfer_2_5 = (y25 - l25*e25)/l22/(1-e25),
                         transfer_0_6 = (y06 - l06*e06)/l02/(1-e06),
                         transfer_1_6 = (y16 - l16*e16)/l12/(1-e16),
                         transfer_2_6 = (y26 - l26*e26)/l22/(1-e26),
                         w_base = l22,
                         g_0_2 = l02/l02 - 1,
                         g_1_2 = l12/l12 - 1,
                         g_2_2 = l22/l22 - 1,
                         g_0_3 = l03/l02 - 1,
                         g_1_3 = l13/l12 - 1,
                         g_2_3 = l23/l22 - 1,
                         g_0_4 = l04/l02 - 1,
                         g_1_4 = l14/l12 - 1,
                         g_2_4 = l24/l22 - 1,
                         g_0_5 = l05/l02 - 1,
                         g_1_5 = l15/l12 - 1,
                         g_2_5 = l25/l22 - 1,
                         g_0_6 = l06/l02 - 1,
                         g_1_6 = l16/l12 - 1,
                         g_2_6 = l26/l22 - 1,
                         outside_0_2 = yp02/yp06,
                         outside_1_2 = yp12/yp16,
                         outside_2_2 = yp22/yp26,
                         outside_0_3 = yp03/yp06,
                         outside_1_3 = yp13/yp16,
                         outside_2_3 = yp23/yp26,
                         outside_0_4 = yp04/yp06,
                         outside_1_4 = yp14/yp16,
                         outside_2_4 = yp24/yp26,
                         outside_0_5 = yp05/yp06,
                         outside_1_5 = yp15/yp16,
                         outside_2_5 = yp25/yp26)

data_moments %<>% rename(rho_0_2 = educ_college2,
                         rho_0_3 = educ_college3,
                         rho_0_4 = educ_college4,
                         rho_0_5 = educ_college5,
                         rho_0_6 = educ_college6,
                         rho_1_2 = educ_hs2,
                         rho_1_3 = educ_hs3,
                         rho_1_4 = educ_hs4,
                         rho_1_5 = educ_hs5,
                         rho_1_6 = educ_hs6,
                         rho_2_2 = educ_lh2,
                         rho_2_3 = educ_lh3,
                         rho_2_4 = educ_lh4,
                         rho_2_5 = educ_lh5,
                         rho_2_6 = educ_lh6)

data_moments %<>% mutate(w_y = l02*rho_0_2 + l12*rho_1_2 + l22*rho_2_2,
                         w_o = l05*rho_0_5 + l15*rho_1_5 + l25*rho_2_5,
                         w_relative = w_o/w_y,
                         e_y = e02*rho_0_2 + e12*rho_1_2 + e22*rho_2_2,
                         e_o = e05*rho_0_5 + e15*rho_1_5 + e25*rho_2_5,
                         e_relative = e_o/e_y,
                         transfer_0_2 = (y02 - l02*e02),
                         transfer_1_2 = (y12 - l12*e12),
                         transfer_2_2 = (y22 - l22*e22),
                         transfer_0_5 = (y05 - l02*e05),
                         transfer_1_5 = (y15 - l12*e15),
                         transfer_2_5 = (y25 - l22*e25),
                         transfer_y = (transfer_0_2*rho_0_2 + transfer_1_2*rho_1_2 + transfer_2_2*rho_2_2)/(w_y*e_y),
                         transfer_o = (transfer_0_5*rho_0_5 + transfer_1_5*rho_1_5 + transfer_2_5*rho_2_5)/(w_o*e_o),
                         transfer_relative = (1+transfer_o)/(1+transfer_y))


data_moments %<>% dplyr::select(Country, Country_Group, year, w_relative, e_relative, transfer_relative)
data_moments %<>% mutate(AGIR = w_relative * e_relative * transfer_relative)


data_moments %<>% mutate(wave = (year-2004) %/% 3 +1)
data_moments %<>% filter(wave==1 | wave==5)

data_moments %<>% group_by(Country) %>% tidyr::fill(c(4:7), .direction="downup") %>% ungroup()

data_moments %<>% dplyr::select(-year) %>% group_by(Country, wave) %>% summarise(across(everything(), ~ mean(.x, na.rm = TRUE))) %>% ungroup()

data_moments %<>% mutate(A_w_relative = log(w_relative),
                         B_e_relative = log(e_relative),
                         C_transfer_relative = log(transfer_relative))


data_moments %<>% dplyr::select(Country, Country_Group, wave, A_w_relative, B_e_relative, C_transfer_relative)
data_2004 <- data_moments %>% filter(wave==1)

data_2004 %<>% pivot_longer(cols = c("A_w_relative", "B_e_relative", "C_transfer_relative"), names_to = "component", values_to = "value")

data_2004 %<>% filter(is.na(Country)==FALSE)

# The palette with black:
cbbPalette <- c(
  "#000000",  # Black
  "#E69F00",  # Orange (brightness: ~150)
  "#0072B2",  # Blue (brightness: ~70)
  "#009E73",  # Bluish Green (brightness: ~100)
  "#D55E00",  # Vermilion (brightness: ~120)
  "#CC79A7",  # Pink (brightness: ~130)
  "#F0E442",  # Yellow (brightness: ~200)
  "#56B4E9"   # Sky Blue (brightness: ~160)
)


ggplot(data_2004, aes(fill=component, x=Country, y=value)) +
  geom_bar(data = data_2004[data_2004$value>0,],width=.8, position=position_stack(reverse = TRUE), stat = "identity",color='black',linewidth=0.1)  +
  geom_bar(data = data_2004[data_2004$value<0,],width=.8, position=position_stack(reverse = TRUE), stat = "identity",color='black',linewidth=0.1) +
  ylim(-1,1) +
  ylab("log-points deviation from AGIR=1")+
  xlab("") +
  theme_minimal() +
  scale_x_discrete(guide = guide_axis(angle = 45)) +
  theme(panel.border = element_rect(colour = "black", fill=NA, linewidth=0.2),
        plot.margin=grid::unit(c(0,1,0,1), "mm"),
        legend.position="top",
        legend.title=element_blank(),
        legend.key.size = unit(0.7,"line")) +
  scale_fill_manual(values = cbbPalette, drop = FALSE, guide = guide_legend(reverse = FALSE),labels = c("Age-Earnings gap", "Age-Employment gap", "Transfer multiplier"))  +
  scale_y_continuous(breaks=seq(-1, 1, 0.5))

ggsave(file.path(Figures_folder, "Figure_AGIR_level_decomp_2004.pdf"), width = 6.3, height = 3, units="in", dpi = 300)

data_2018 <- data_moments %>% filter(wave==5)

data_2018 %<>% filter(is.na(Country)==FALSE)

data_2018 %<>% pivot_longer(cols = c("A_w_relative", "B_e_relative", "C_transfer_relative"), names_to = "component", values_to = "value")

ggplot(data_2018, aes(fill=component, x=Country, y=value)) +
  geom_bar(data = data_2018[data_2018$value>0,],width=.8, position=position_stack(reverse = TRUE), stat = "identity",color='black',linewidth=0.1)  +
  geom_bar(data = data_2018[data_2018$value<0,],width=.8, position=position_stack(reverse = TRUE), stat = "identity",color='black',linewidth=0.1) +
  ylim(-1,1) +
  ylab("log-points deviation from AGIR=1")+
  xlab("") +
  theme_minimal() +
  scale_x_discrete(guide = guide_axis(angle = 45)) +
  theme(panel.border = element_rect(colour = "black", fill=NA, linewidth=0.2),
        plot.margin=grid::unit(c(0,1,0,1), "mm"),
        legend.position="top",
        legend.title=element_blank(),
        legend.key.size = unit(0.7,"line")) +
  scale_fill_manual(values = cbbPalette, drop = FALSE, guide = guide_legend(reverse = FALSE),labels = c("Age-Earnings gap", "Age-Employment gap", "Transfer multiplier"))  +
  scale_y_continuous(breaks=seq(-1, 1, 0.5))

ggsave(file.path(Figures_folder, "Figure_AGIR_level_decomp_2018.pdf"), width = 6.3, height = 3, units="in", dpi = 300)

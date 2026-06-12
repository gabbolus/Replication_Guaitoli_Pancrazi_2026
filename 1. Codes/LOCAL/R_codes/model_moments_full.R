# read the data
source("./LOCAL/R_codes/load_LISSY_13_model_full.R")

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

data_moments %<>% dplyr::select(Country, Country_Group, year, starts_with("w_relative"), starts_with("g_"), starts_with("e"), starts_with("rho"), starts_with("N_"), w_base, starts_with("transfer"), starts_with("outside"))


# Normalise weights to 1
data_moments %<>% mutate(sum_w = (N_2 + N_3 + N_4 + N_5 + N_6),
                         N_2 = N_2/sum_w,
                         N_3 = N_3/sum_w,
                         N_4 = N_4/sum_w,
                         N_5 = N_5/sum_w,
                         N_6 = N_6/sum_w)
data_moments %<>% dplyr::select(-sum_w)

# for each country, fill the missing data
data_moments %<>% group_by(Country) %>% tidyr::fill(c(4:84), .direction="downup") %>% ungroup()

# normalise the wage of each year by the one in 2004
data_moments %<>% group_by(Country) %>% mutate(w_base = w_base/w_base[year==2004]) %>% ungroup()

# waves: 2004-2006, 2007-2009, 2010-2012, 2013-2015, 2016-2018
data_moments %<>% mutate(wave = (year-2004) %/% 3 +1)
# keep waves 1 (2004) and 2 (2016-2018)
data_moments %<>% filter(wave==1 | wave==5)

data_moments %<>% dplyr::select(-Country,-year) %>% group_by(Country_Group, wave) %>% summarise(across(everything(), ~ mean(.x, na.rm = TRUE))) %>% ungroup()

data_moments %<>% group_by(Country_Group) %>% mutate(w_base = w_base/w_base[wave==1]) %>% ungroup()

data_moments %<>% as.data.frame()

data_moments %<>% mutate(Country_Group = case_when(Country_Group == FALSE ~ 'Poorer',
                                                   Country_Group == TRUE ~ 'Richer'))

write.csv(data_moments, file = sprintf("%s/model_moments_full.csv", Temp_folder), row.names = FALSE)



data_moments %<>% mutate(college_gap = rho_0_5 - rho_0_2,
                         hs_gap = rho_1_5 - rho_1_2,
                         lhs_gap = rho_2_5 - rho_2_2,
                         ltc_gap = rho_1_5 - rho_1_2 + rho_2_5 - rho_2_2)

# plot the college gap by year and country group
ggplot(data_moments, aes(x=wave, y=college_gap, color=Country_Group)) +
  geom_line(size=1.5) +
  labs(x="Year",
       y="College Education Gap",
       color="Country Group") +
  scale_color_manual(values=c("red", "darkblue"))+
  theme_minimal()+
  ylim(-0.25,0)+
  theme(legend.title = element_blank())+
  theme(legend.position = c(0.8,0.55))+
  theme(text=element_text(size=13))+
  grids(axis = "xy",color = "grey92", size =0.5, linetype = "dashed")

ggplot(data_moments, aes(x=wave, y=lhs_gap, color=Country_Group)) +
  geom_line(size=1.5) +
  labs(x="Year",
       y="College Education Gap",
       color="Country Group") +
  scale_color_manual(values=c("red", "darkblue"))+
  theme_minimal()+
  ylim(0,0.25)+
  theme(legend.title = element_blank())+
  theme(legend.position = c(0.8,0.55))+
  theme(text=element_text(size=13))+
  grids(axis = "xy",color = "grey92", size =0.5, linetype = "dashed")


################################################################################
# make latex tables for the moments
# data_moments %<>% mutate(Country_Group = case_when(Country_Group==TRUE ~ "High Income",
#                                                    Country_Group==FALSE ~ "Low Income"))
data_moments %<>% mutate(w_relative_0 = w_relative_0 * w_base,
                         w_relative_1 = w_relative_1 * w_base,
                         w_relative_2 = w_relative_2 * w_base,
                         wave = ifelse(wave==1, "2004", "2018"))

data_moments %<>% rename(e_0_2 = e02,
                         e_1_2 = e12,
                         e_2_2 = e22,
                         e_0_3 = e03,
                         e_1_3 = e13,
                         e_2_3 = e23,
                         e_0_4 = e04,
                         e_1_4 = e14,
                         e_2_4 = e24,
                         e_0_5 = e05,
                         e_1_5 = e15,
                         e_2_5 = e25,
                         e_0_6 = e06,
                         e_1_6 = e16,
                         e_2_6 = e26)

data_moments %<>% pivot_longer(
  cols = matches("^[a-zA-Z]+_\\d+_\\d+$"),
  names_to = c("word", "educ", "age"),
  names_pattern = "([a-zA-Z]+)_(\\d+)_(\\d+)",
  values_to = "value"
)

id_cols <- setdiff(names(data_moments), c("educ", "word", "value"))

data_moments %<>% pivot_wider(
  id_cols = all_of(id_cols),  # Columns to keep as identifiers
  names_from = c(word, educ),  # Columns to use as new column names
  names_sep = "_",  # Separator between values in new column names
  values_from = value  # Column whose values fill the new columns
)

data_moments %<>% mutate(age = as.numeric(age),
                         age = age-1)

data_moments %<>% mutate(N = case_when(age==1 ~ N_2,
                                       age==2 ~ N_3,
                                       age==3 ~ N_4,
                                       age==4 ~ N_5,
                                       age==5 ~ N_6))
data_moments %<>% dplyr::select(-starts_with("N_"))


data_moments %<>% rename( Country = Country_Group,
                          Wave = wave,
                          `w College` = w_relative_0,
                          `w HS` = w_relative_1,
                          `w LHS` = w_relative_2,
                          `g College` = g_0,
                          `g HS` = g_1,
                          `g LHS` = g_2,
                          `$l$ Co` = e_0,
                          `$l$ HS` = e_1,
                          `$l$ LHS` = e_2,
                          `$ \\rho$ Co` = rho_0,
                          `$ \\rho$ HS` = rho_1,
                          `$ \\rho$ LHS` = rho_2,
                          `$\\tau^a$ Co` = transfer_0,
                          `$\\tau^a$ HS` = transfer_1,
                          `$\\tau^a$ LHS` = transfer_2,
                          Age = age
                          )

data_moments %<>% dplyr::select(-starts_with("transfer"), -starts_with("outside"), - w_base)

table1 <- data_moments %>% dplyr::select(Country, Wave, Age, starts_with("g"), starts_with("$\\tau"), contains("N"))

a<-kable(table1, "latex", 
         booktabs = T, 
         escape = FALSE, 
         align = c('l', rep('c', nrow(table1)-1)), 
         digits=2) %>%
  add_header_above(c(' ' = 3, 'Ret. to experience' = 3, 'Transfers' = 3, 'Size' =1 )) %>% 
  kable_styling(latex_options = 'scale_down')

writeLines(a, sprintf('%s/table_moments1.tex', Tables_folder))

tx = readLines( sprintf('%s/table_moments1.tex', Tables_folder))
length_tx <- length(tx)
tx <- tx[3:(length_tx-1)]
write(tx, file=sprintf('%s/table_moments1.tex', Tables_folder))

table1 <- data_moments %>% dplyr::select(Country, Wave, Age, starts_with("w"), contains("$l$"), contains("rho"))

# rename the variables ending in Co with "College"
table1 <- table1 %>% rename_with(~ str_replace(., "Co", "College"), ends_with("Co"))

table1 %<>% dplyr::select(Country, Wave, Age, `w College`, `w HS`, `$l$ College`, `$l$ HS`, `$l$ LHS`, `$ \\rho$ College`, `$ \\rho$ HS`, `$ \\rho$ LHS`)

a<-kable(table1, "latex", 
         booktabs = T, 
         escape = FALSE, 
         align = c('l', rep('c', nrow(table1)-1)), 
         digits=2) %>%
  add_header_above(c(' ' = 3, 'Relative Wage to LHS' = 2, 'Employment Rate' = 3, 'Education Shares' = 3)) %>% 
  kable_styling(latex_options = 'scale_down')

writeLines(a, sprintf('%s/table_moments2.tex', Tables_folder))

tx = readLines( sprintf('%s/table_moments2.tex', Tables_folder))
length_tx <- length(tx)
tx <- tx[3:(length_tx-1)]
write(tx, file=sprintf('%s/table_moments2.tex', Tables_folder))




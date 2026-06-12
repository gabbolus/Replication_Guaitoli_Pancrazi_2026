# table 2: summary of years used in the analysis


source("./LOCAL/R_codes/prepare_data.R")

################################################################################

DATA <- data_agir

obs_table <- read.xlsx(sprintf("%s/2_AGIR_income.xlsx",Temp_folder), sheet = "obs")

DATA %<>% mutate(is_in_dataset = ifelse(is.na(AGIR)==FALSE,"\\checkmark",""))

DATA %<>% mutate(Income = case_when(Country=="Chile"~"Net",
                                    Country=="Italy"~"Net",
                                    Country=="Mexico"~"Net",
                                    Country=="Poland"~"Net",
                                    Country=="Serbia"~"Net",
                                    Country=="Slovenia"~"Net",
                                    Country=="Uruguay"~"Net",
                                    TRUE ~ "Gross"))

DATA %<>% dplyr::select(Country, Country_Group, Income, year, is_in_dataset)
DATA %<>% mutate(Country_Group = ifelse(Country_Group==TRUE, "Rich","Poorer"))
DATA %<>% rename(Group = Country_Group)
DATA %<>% pivot_wider(names_from=year, values_from=is_in_dataset)

DATA %<>% left_join(obs_table, by='Country')

DATA %<>% dplyr::select(Country, Group, Income, obs, starts_with("2"))

#make latex table

a<-kable(DATA, "latex",
         booktabs = T,
         escape = FALSE,
         align = c('l', rep('c', nrow(DATA)-1))) %>%
  add_header_above(c(' ' = 4, 'Wave 1' = 3, 'Wave 2' = 3, 'Wave 3' = 3, 'Wave 4' = 3, 'Wave 5' = 3 )) %>%
  kable_styling(latex_options = 'scale_down')

writeLines(a, sprintf('%s/table_obs.tex', Tables_folder))

tx = readLines( sprintf('%s/table_obs.tex', Tables_folder))
length_tx <- length(tx)
tx <- tx[3:(length_tx-1)]
write(tx, file=sprintf('%s/table_obs.tex', Tables_folder))

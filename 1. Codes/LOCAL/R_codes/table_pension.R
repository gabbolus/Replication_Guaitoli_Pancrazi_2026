# table 4: summary of pension and data sources

source("./LOCAL/R_codes/prepare_data.R")

################################################################################

DATA <- data_agir

DATA %<>% mutate(is_in_dataset = ifelse(is.na(AGIR)==FALSE,"\\checkmark",""))
DATA %<>% dplyr::select(Country) %>% distinct()

DATA %<>% mutate(Males = 0,
                 Females = 0,
                 `Reference Year`= 0,
                 Source = ".")

DATA %<>% mutate(Males = case_when(Country=="Australia" ~ 55,
                                   Country=="Austria" ~ 65,
                                   Country=="Belgium" ~ 60,
                                   Country=="Brazil" ~ 55,
                                   Country=="Canada" ~ 60,
                                   Country=="Chile" ~ 65,
                                   Country=="Colombia" ~ 62,
                                   Country=="Czech Republic" ~ 60,
                                   Country=="Denmark" ~ 65,
                                   Country=="Estonia" ~ 63,
                                   Country=="Finland" ~ 60,
                                   Country=="France"~ 60,
                                   Country=="Germany"~ 65,
                                   Country=="Ireland"~ 65,
                                   Country=="Israel"~ 65,
                                   Country=="Italy"~ 60,
                                   Country=="Mexico"~ 65,
                                   Country=="Netherlands"~ 60,
                                   Country=="Norway"~ 67,
                                   Country=="Paraguay"~ 55,
                                   Country=="Peru"~55,
                                   Country=="Poland"~ 65,
                                   Country=="Romania"~55,
                                   Country=="Serbia"~53,
                                   Country=="Slovakia"~ 62,
                                   Country=="Slovenia"~63,
                                   Country=="Spain"~ 60,
                                   Country=="Sweden"~ 61,
                                   Country=="Switzerland"~ 63,
                                   Country=="United Kingdom"~ 65,
                                   Country=="United States"~ 62,
                                   Country=="Uruguay" ~ 60
                                   ))

DATA %<>% mutate(Females = case_when(Country=="Australia" ~ 55,
                                   Country=="Austria" ~ 60,
                                   Country=="Belgium" ~ 60,
                                   Country=="Brazil" ~ 53,
                                   Country=="Canada" ~ 60,
                                   Country=="Chile" ~ 60,
                                   Country=="Colombia" ~ 57,
                                   Country=="Czech Republic" ~ 58,
                                   Country=="Denmark" ~ 65,
                                   Country=="Estonia" ~59,
                                   Country=="Finland" ~ 60,
                                   Country=="France"~ 60,
                                   Country=="Germany"~ 63,
                                   Country=="Ireland"~ 65,
                                   Country=="Israel"~ 60,
                                   Country=="Italy"~ 60,
                                   Country=="Mexico"~ 60,
                                   Country=="Netherlands"~ 60,
                                   Country=="Norway"~ 67,
                                   Country=="Paraguay"~ 55,
                                   Country=="Peru"~ 53,
                                   Country=="Poland"~ 60,
                                   Country=="Romania"~55,
                                   Country=="Serbia"~ 53,
                                   Country=="Slovakia"~ 62,
                                   Country=="Slovenia"~ 60,
                                   Country=="Spain"~ 60,
                                   Country=="Sweden"~ 61,
                                   Country=="Switzerland"~ 62,
                                   Country=="United Kingdom"~ 65,
                                   Country=="United States"~ 62,
                                   Country=="Uruguay" ~ 60
                                   ))

DATA %<>% mutate(`Reference Year` = case_when(Country=="Australia" ~ 2005,
                                              Country=="Austria" ~ 2005,
                                              Country=="Belgium" ~ 2005,
                                              Country=="Brazil" ~ 2004,
                                              Country=="Canada" ~ 2005,
                                              Country=="Chile" ~ 2008,
                                              Country=="Colombia" ~ 2004,
                                              Country=="Czech Republic" ~ 2005,
                                              Country=="Denmark" ~ 2005,
                                              Country=="Estonia" ~ 2004,
                                              Country=="Finland" ~ 2005,
                                              Country=="France"~ 2005,
                                              Country=="Germany"~ 2005,
                                              Country=="Ireland"~ 2005,
                                              Country=="Israel"~ 2004,
                                              Country=="Italy"~ 2005,
                                              Country=="Mexico"~ 2005,
                                              Country=="Netherlands"~ 2005,
                                              Country=="Norway"~ 2005,
                                              Country=="Paraguay"~ 2005,
                                              Country=="Peru"~ 2005,
                                              Country=="Poland"~ 2005,
                                              Country=="Romania"~ 2004,
                                              Country=="Serbia"~ 2004,
                                              Country=="Slovakia"~ 2005,
                                              Country=="Slovenia"~ 2004,
                                              Country=="Spain"~ 2005,
                                              Country=="Sweden"~ 2005,
                                              Country=="Switzerland"~ 2005,
                                              Country=="United Kingdom"~ 2005,
                                              Country=="United States"~ 2005,
                                              Country=="Uruguay" ~ 2005
                                              ))

DATA %<>% mutate(Source = case_when(Country=="Australia" ~ "\\href{https://doi.org/10.1787/pension_glance-2005-en}{OECD, Pension at a glance 2005}",
                                      Country=="Austria" ~ "\\href{https://doi.org/10.1787/pension_glance-2005-en}{OECD, Pension at a glance 2005}",
                                      Country=="Belgium" ~ "\\href{https://doi.org/10.1787/pension_glance-2005-en}{OECD, Pension at a glance 2005}",
                                      Country=="Brazil" ~ "(a)",
                                      Country=="Canada" ~ "\\href{https://doi.org/10.1787/pension_glance-2005-en}{OECD, Pension at a glance 2005}",
                                      Country=="Chile" ~ "\\href{https://doi.org/10.1787/678055dd-en}{Social Security Administration, SSPTW Americas 2004}",
                                      Country=="Colombia" ~ "\\href{https://doi.org/10.5089/9781451872057.001}{Social Security Administration, SSPTW Americas 2004}",
                                      Country=="Czech Republic" ~ "\\href{https://doi.org/10.1787/pension_glance-2005-en}{OECD, Pension at a glance 2005}",
                                      Country=="Denmark" ~ "\\href{https://doi.org/10.1787/pension_glance-2005-en}{OECD, Pension at a glance 2005}",
                                      Country=="Estonia" ~ "\\href{https://www.ssa.gov/policy/docs/progdesc/ssptw/2004-2005/europe/ssptw04euro.pdf}{Social Security Administration, SSPTW Europe 2004}",
                                      Country=="Finland" ~ "\\href{https://doi.org/10.1787/pension_glance-2005-en}{OECD, Pension at a glance 2005}",
                                      Country=="France"~ "\\href{https://doi.org/10.1787/pension_glance-2005-en}{OECD, Pension at a glance 2005}",
                                      Country=="Germany"~ "\\href{https://doi.org/10.1787/pension_glance-2005-en}{OECD, Pension at a glance 2005}",
                                      Country=="Ireland"~ "\\href{https://doi.org/10.1787/pension_glance-2005-en}{OECD, Pension at a glance 2005}",
                                      Country=="Israel"~ "\\href{https://www.ssa.gov/policy/docs/progdesc/ssptw/2004-2005/asia/israel.pdf}{Social Security Administration, SSPTW Asia 2004}",
                                      Country=="Italy"~ "\\href{https://doi.org/10.1787/pension_glance-2005-en}{OECD, Pension at a glance 2005}",
                                      Country=="Mexico"~ "\\href{https://doi.org/10.1787/pension_glance-2005-en}{OECD, Pension at a glance 2005}",
                                      Country=="Netherlands"~ "\\href{https://doi.org/10.1787/pension_glance-2005-en}{OECD, Pension at a glance 2005}",
                                      Country=="Norway"~ "\\href{https://doi.org/10.1787/pension_glance-2005-en}{OECD, Pension at a glance 2005}",
                                      Country=="Paraguay"~ "\\href{https://www.ssa.gov/policy/docs/progdesc/ssptw/2004-2005/americas/guide.pdf}{Social Security Administration, SSPTW Americas 2005}",
                                      Country=="Peru"~ "\\href{https://www.ssa.gov/policy/docs/progdesc/ssptw/2004-2005/americas/guide.pdf}{Social Security Administration, SSPTW Americas 2005}",
                                      Country=="Poland"~ "\\href{https://doi.org/10.1787/pension_glance-2005-en}{OECD, Pension at a glance 2005}",
                                      Country=="Romania"~"\\href{https://www.ssa.gov/policy/docs/progdesc/ssptw/2004-2005/europe/ssptw04euro.pdf}{Social Security Administration, SSPTW Europe 2004}",
                                      Country=="Serbia"~"\\href{https://www.ssa.gov/policy/docs/progdesc/ssptw/2004-2005/europe/ssptw04euro.pdf}{Social Security Administration, SSPTW Europe 2004}",
                                      Country=="Slovakia"~ "\\href{https://doi.org/10.1787/pension_glance-2005-en}{OECD, Pension at a glance 2005}",
                                      Country=="Slovenia"~"\\href{https://www.ssa.gov/policy/docs/progdesc/ssptw/2004-2005/europe/ssptw04euro.pdf}{Social Security Administration, SSPTW Europe 2004}",
                                      Country=="Spain"~ "\\href{https://doi.org/10.1787/pension_glance-2005-en}{OECD, Pension at a glance 2005}",
                                      Country=="Sweden"~ "\\href{https://doi.org/10.1787/pension_glance-2005-en}{OECD, Pension at a glance 2005}",
                                      Country=="Switzerland"~ "\\href{https://doi.org/10.1787/pension_glance-2005-en}{OECD, Pension at a glance 2005}",
                                      Country=="United Kingdom"~ "\\href{https://doi.org/10.1787/pension_glance-2005-en}{OECD, Pension at a glance 2005}",
                                      Country=="United States"~ "\\href{https://doi.org/10.1787/pension_glance-2005-en}{OECD, Pension at a glance 2005}",
                                      Country=="Uruguay" ~ "\\href{https://www.ssa.gov/policy/docs/progdesc/ssptw/2004-2005/americas/guide.pdf}{Social Security Administration, SSPTW Americas 2005}"
                                    ))


#make latex table

a<-kable(DATA, "latex",
         booktabs = T,
         escape = FALSE,
         align = c('l', rep('c', nrow(DATA)-1))) %>%
  kable_styling(latex_options = 'scale_down')

writeLines(a, sprintf('%s/table_pension.tex', Tables_folder))

tx = readLines( sprintf('%s/table_pension.tex', Tables_folder))
length_tx <- length(tx)
tx <- tx[3:(length_tx-1)]
write(tx, file=sprintf('%s/table_pension.tex', Tables_folder))

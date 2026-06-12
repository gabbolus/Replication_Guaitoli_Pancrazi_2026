# prepares the AGIR data for processing

vec_variables1 <- c("income_ratio",
                    "net_income2",
                    "net_income2_semean",
                    "net_income2_se",
                    "net_income4",
                    "net_income4_semean",
                    "net_income4_se",
                    "income_ratio_all",
                    "net_income_all2",
                    "net_income_all2_semean",
                    "net_income_all2_se",
                    "net_income_all4",
                    "net_income_all4_semean",
                    "net_income_all4_se")

vec_variables2 <- c( "net_income2_wave",
                     "net_income2_semean_wave",
                     "net_income2_se_wave",
                     "net_income4_wave",
                     "net_income4_semean_wave",
                     "net_income4_se_wave",
                     "net_income_all2_wave",
                     "net_income_all2_semean_wave",
                     "net_income_all2_se_wave",
                     "net_income_all4_wave",
                     "net_income_all4_semean_wave",
                     "net_income_all4_se_wave")

################################################################################
# make year file

data_agir <- read.xlsx(sprintf("%s/2_AGIR_income.xlsx",Temp_folder), sheet = 'income_ratio') %>% dplyr::select(Country, year)

for (i in vec_variables1){
  temp <- read.xlsx(sprintf("%s/2_AGIR_income.xlsx",Temp_folder), sheet = i)
  data_agir %<>% left_join(temp, by=c('Country','year'))
}

data_agir %<>% mutate(AGIR = net_income4/net_income2,
                      AGIR_all = net_income_all4/net_income_all2)

# SE of a country's AGIR
data_agir %<>% mutate(SE_agir = sqrt((net_income4/net_income2)^2 * ((net_income2_semean/net_income2)^2 + (net_income4_semean/net_income4)^2)  ),
                      SE_agir_all = sqrt((net_income_all4/net_income_all2)^2 * ((net_income_all2_semean/net_income_all2)^2 + (net_income_all4_semean/net_income_all4)^2)  ))

data_agir %<>% filter(Country!= "Total")

# Assign rich/poor group
data_agir %<>% mutate(Country_Group = as.logical(FALSE)) %>%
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

#define wave years
data_agir %<>% mutate(wave = (year-2004) %/% 3 +1)

################################################################################
# make wave file
data_agir_wave <- read.xlsx(sprintf("%s/2_AGIR_income.xlsx",Temp_folder), sheet = 'net_income2_wave') %>% dplyr::select(Country, year)

for (i in vec_variables2){
  temp <- read.xlsx(sprintf("%s/2_AGIR_income.xlsx",Temp_folder), sheet = i)
  data_agir_wave %<>% left_join(temp, by=c('Country','year'))
}

data_agir_wave %<>% rename(net_income2 = net_income2_wave,
                           net_income2_semean = net_income2_semean_wave,
                           net_income2_se = net_income2_se_wave,
                           net_income4 = net_income4_wave,
                           net_income4_semean = net_income4_semean_wave,
                           net_income4_se = net_income4_se_wave,
                           net_income_all2 = net_income_all2_wave,
                           net_income_all2_semean = net_income_all2_semean_wave,
                           net_income_all2_se = net_income_all2_se_wave,
                           net_income_all4 = net_income_all4_wave,
                           net_income_all4_semean = net_income_all4_semean_wave,
                           net_income_all4_se = net_income_all4_se_wave)
data_agir_wave %<>% mutate(AGIR = net_income4/net_income2,
                           AGIR_all = net_income_all4/net_income_all2)

# SE of a country's AGIR
data_agir_wave %<>% mutate(SE_agir = sqrt((net_income2/net_income4)^2 * ((net_income2_semean/net_income2)^2 + (net_income4_semean/net_income4)^2)  ))

# Assign rich/poor group
data_agir_wave %<>% mutate(Country_Group = as.logical(FALSE)) %>%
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

#define wave years
data_agir_wave %<>% mutate(wave = year,
                      year = (wave-1)*3+2004)

################################################################################

# add World Bank's GDP PPP for each year

GDP_data <- read.csv(file=sprintf("%s/WorldBank/GDP_percapita_PPP.csv", Data_folder),
                     header=TRUE)
GDP_data %<>% filter(Series.Code=='NY.GDP.PCAP.PP.KD')
GDP_data %<>% dplyr::select(-Series.Name,-Series.Code)
GDP_data %<>% rename(Country = Country.Name,
                     Code = Country.Code)
substrRight <- function(x, n){
  substr(x, nchar(x)-n+1, nchar(x)-1)
}

GDP_data %<>% rename_with( ~substrRight(., 6), starts_with("X") )

GDP_data %<>% mutate_at(vars(starts_with("R")), ~ suppressWarnings(as.numeric(.)))  # ".." -> NA expected

GDP_data %<>% pivot_longer(starts_with("R"), names_to = "year", values_to = "GDP_PPP", names_prefix = "R")
GDP_data %<>% mutate(year=as.numeric(year))

GDP_data %<>% mutate(Country=ifelse(Country=='Slovak Republic','Slovakia',Country))

data_agir %<>% left_join(GDP_data, by=c('Country','year'))
data_agir_wave %<>% left_join(GDP_data, by=c('Country','year'))

################################################################################

# add World Bank's GDP for each year

GDP_data <- read.csv(file=sprintf("%s/WorldBank/GDP_percapita.csv", Data_folder),
                     header=TRUE)
GDP_data %<>% filter(Series.Code=='NY.GDP.PCAP.KD')
GDP_data <- GDP_data[,3:ncol(GDP_data)]
GDP_data %<>% rename(Country = Country.Name,
                     Code = Country.Code)
substrRight <- function(x, n){
  substr(x, nchar(x)-n+1, nchar(x)-1)
}

GDP_data %<>% rename_with( ~substrRight(., 6), starts_with("X") )

GDP_data %<>% mutate_at(vars(starts_with("R")), ~ suppressWarnings(as.numeric(.)))  # ".." -> NA expected

GDP_data %<>% pivot_longer(starts_with("R"), names_to = "year", values_to = "GDP", names_prefix = "R")
GDP_data %<>% mutate(year=as.numeric(year))

GDP_data %<>% mutate(Country=ifelse(Country=='Slovak Republic','Slovakia',Country))

data_agir %<>% left_join(GDP_data, by=c('Country','year'))
data_agir_wave %<>% left_join(GDP_data, by=c('Country','year'))

################################################################################

#select only suitable states with correct wave beginning/end

maxminyear <- data_agir %>% group_by(Country) %>% filter(is.na(AGIR)==FALSE)%>%
              mutate(maxyear = max(year, na.rm=TRUE),
              minyear = min(year, na.rm=TRUE)) %>%
              dplyr::select(Country, maxyear, minyear) %>%
              unique()
data_agir %<>% left_join(maxminyear, by='Country') %>%
              filter(minyear<=2006 & maxyear>=2015)
data_agir_wave %<>% left_join(maxminyear, by='Country') %>%
  filter(minyear<=2006 & maxyear>=2015)        

rm(GDP_data,temp)
# only remove the loader leftovers that are actually present (avoids "object not found" warnings)
rm(list = intersect(c("first_col_length","i","other_col_length","OUT",
                      "vec_variables1","vec_variables2","vec_variables3"), ls()))

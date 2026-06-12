# make table to summarise the results of the sub-population accounting

# Load sex AGIR data
DATA_sex <- read.xlsx(sprintf("%s/LISSY_06_statistics_decomposition_sex.xlsx",Temp_folder), sheet = 't1a_male')
DATA_sex %<>% dplyr::select(Country)

vec_var <- c("t1a_male","t2a_male","t3a_male","t31a_male",
             "t1a_female","t2a_female","t3a_female","t31a_female")

for(j in vec_var){
  temp <- read.xlsx(sprintf("%s/LISSY_06_statistics_decomposition_sex.xlsx",Temp_folder), sheet = j)
  str <- sprintf("DATA_sex$%s <- 100 * (temp$`55-64` - temp$`25-34`)",j)
  eval(parse(text=str))
}

# load AGIR calculated only with people below retirement age
DATA_pension <- read.xlsx(sprintf("%s/LISSY_07_grd_pension_minimum_age.xlsx",Temp_folder), sheet = 't1a')
DATA_pension %<>% dplyr::select(Country)

vec_var <- c('t1a','t2a','t3a','t31a')

for(j in vec_var){
  temp <- read.xlsx(sprintf("%s/LISSY_07_grd_pension_minimum_age.xlsx",Temp_folder), sheet = j)
  str <- sprintf("DATA_pension$%s <- 100 * (temp$`55-64` - temp$`25-34`)",j)
  eval(parse(text=str))
}

# load the standard AGIR
DATA_full <- read.xlsx(sprintf("%s/1_All_Statistics.xlsx",Temp_folder), sheet = 't1a')
DATA_full %<>% dplyr::select(Country)

vec_var <- c('t1a','t2a','t3a','t31a')

for(j in vec_var){
  temp <- read.xlsx(sprintf("%s/1_All_Statistics.xlsx",Temp_folder), sheet = j)
  str <- sprintf("DATA_full$%s <- 100 * (temp$`55-64` - temp$`25-34`)",j)
  eval(parse(text=str))
}


# Make the sex table into a long format for male and female and merge with the pension minimum age table and the full sample
DATA_all <- DATA_sex %>% pivot_longer(cols=-Country, names_to = c("component","sex"), names_sep = "_", values_to = "value")
DATA_all %<>% pivot_wider(id_cols= c(Country, sex), names_from = component, values_from = value)
DATA_all %<>% rename(subsample = sex)

DATA_pension %<>% mutate(subsample = "pension")
DATA_full %<>% mutate(subsample = "full")

# append the three datasets, starting from the full sample, then sex, then pension
DATA_all %<>% bind_rows(DATA_full) %>% bind_rows(DATA_pension)

DATA_all %<>% filter(!(is.na(t1a) & is.na(t2a) & is.na(t3a) & is.na(t31a)))

DATA_all %<>% mutate(t1a = ifelse(is.na(t1a),0,t1a),
                 t2a = ifelse(is.na(t2a),0,t2a),
                 t3a = ifelse(is.na(t3a),0,t3a),
                 t31a = ifelse(is.na(t31a),0,t31a))


DATA_all %<>% mutate(GRD_total = t1a + t2a + t3a + t31a)


DATA_all %<>% filter(Country!="Greece" & Country!="Total" & is.na(Country)==FALSE)

DATA_all %<>% mutate(subsample = case_when(subsample=='male' ~ 'Men',
                                           subsample=='female' ~ 'Women',
                                           subsample=='pension' ~ 'Below retirement age',
                                           subsample=='full' ~ 'Full sample'))

DATA_all %<>% rename(`Labour Earnings` = t1a,
                      `Employment` = t2a,
                      `Transfer Income` = t3a,
                      `Transfer Share` = t31a)

DATA_all %<>% left_join(country_group, by='Country') %>%
  group_by(Country_Group, subsample) %>% summarise(`Labour Earnings` = mean(`Labour Earnings`),
            `Employment` = mean(`Employment`),
            `Transfer Income` = mean(`Transfer Income`),
            `Transfer Share` = mean(`Transfer Share`),
            GRD = mean(GRD_total)) %>% ungroup()

# order subsamples as full sample, men, women, below retirement age
DATA_all$subsample <- factor(DATA_all$subsample, levels=c('Full Sample', 'Men', 'Women', 'Below retirement age'))
DATA_all %<>% arrange(subsample)

DATA_all %<>% pivot_wider(id_cols=subsample, names_from = Country_Group, values_from = c(`Labour Earnings`, `Employment`, `Transfer Income`, `Transfer Share`, GRD))

# Write LaTeX table for lifetime incomes
fid <- file(sprintf('%s/table_summary_subpop.tex', Tables_folder), "w")

writeLines("\\begin{tabular}{l ccc ccc}", fid)
writeLines("\\toprule", fid)
writeLines("& \\multicolumn{3}{c}{\\textbf{Rich Countries}} & \\multicolumn{3}{c}{\\textbf{Poor Countries}} \\\\", fid)
writeLines("\\cmidrule(lr){2-4} \\cmidrule(lr){5-7}", fid)
writeLines("& GRD & Employment & Wages & GRD & Employment & Wages    \\\\", fid)
writeLines("\\midrule", fid)

# Write data rows
for (i in 1:4) {
  add_symbol = " "
  if(i==4)
    add_symbol = "$\\dagger$"
  line <- sprintf("%s%s & %.2f & %.2f & %.2f & %.2f & %.2f & %.2f \\\\",
                  as.character(DATA_all[i,'subsample'][[1]]),add_symbol,
                  DATA_all[i, 'GRD_TRUE'],
                  DATA_all[i, 'Labour Earnings_TRUE'],
                  DATA_all[i, 'Employment_TRUE'],
                  DATA_all[i, 'GRD_FALSE'],
                  DATA_all[i, 'Labour Earnings_FALSE'],
                  DATA_all[i, 'Employment_FALSE'])
  writeLines(line, fid)

  # Add midrule after first row
  if (i == 1) {
    writeLines("\\midrule", fid)
  }
}

writeLines("\\bottomrule", fid)
writeLines("\\end{tabular}", fid)

close(fid)

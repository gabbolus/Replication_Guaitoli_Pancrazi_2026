#load ratios for graph

# set the read length for the datasets
first_col_length=19
other_col_length=11

vec_variables1 <- c("income_ratio",
                    "net_income2",
                    "net_income2_semean",
                    "net_income2_se",
                    "net_income4",
                    "net_income4_semean",
                    "net_income4_se",
                    "net_income2_wave",
                    "net_income2_semean_wave",
                    "net_income2_se_wave",
                    "net_income4_wave",
                    "net_income4_semean_wave",
                    "net_income4_se_wave",
                    "income_ratio_all",
                    "net_income_all2",
                    "net_income_all2_semean",
                    "net_income_all2_se",
                    "net_income_all4",
                    "net_income_all4_semean",
                    "net_income_all4_se",
                    "net_income_all2_wave",
                    "net_income_all2_semean_wave",
                    "net_income_all2_se_wave",
                    "net_income_all4_wave",
                    "net_income_all4_semean_wave",
                    "net_income_all4_se_wave")

OUT <- createWorkbook()

temp <- read_table_lissy("START obs table", "END obs table", 
                         20, 12,
                         "LISSY_logs_6groups/LISSY_10_RATIOS_main_historical.txt",
                         pivot_long=TRUE, "obs", 
                         splits=1,
                         Data_folder)
temp %<>% dplyr::select(-year)
temp %<>% filter(obs>100 & Country!="Total")
addWorksheet(OUT, "obs")
writeData(x = temp, wb=OUT, sheet="obs")

for(i in vec_variables1){
  temp <- read_table_lissy(sprintf("START %s table",i), sprintf("END %s table",i), 
                           first_col_length, other_col_length,
                           "LISSY_logs_6groups/LISSY_10_RATIOS_main_historical.txt",
                           pivot_long=TRUE, i, 
                           splits=3,
                           Data_folder)
  addWorksheet(OUT, i)
  writeData(x = temp, wb=OUT, sheet=i)
}

saveWorkbook(OUT, sprintf("%s/21_AGIR_income_historical.xlsx",Temp_folder), overwrite = TRUE)
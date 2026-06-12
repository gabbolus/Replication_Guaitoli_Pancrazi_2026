#load ratios for graph

# set the read length for the datasets
first_col_length=18
other_col_length=11

vec_variables1 <- c("net_income2",
                    "net_income2_semean",
                    "net_income2_se",
                    "net_income4",
                    "net_income4_semean",
                    "net_income4_se",
                    "net_income2_year_group",
                    "net_income2_semean_year_group",
                    "net_income2_se_year_group",
                    "net_income4_year_group",
                    "net_income4_semean_year_group",
                    "net_income4_se_year_group")

OUT <- createWorkbook()

for(i in vec_variables1){
  temp <- read_table_lissy(sprintf("START %s table",i), sprintf("END %s table",i), 
                           first_col_length, other_col_length,
                           "LISSY_logs_6groups/LISSY_05_wagegaps.txt",
                           pivot_long=TRUE, i, 
                           splits=1,
                           Data_folder)
  addWorksheet(OUT, i)
  writeData(x = temp, wb=OUT, sheet=i)
}

saveWorkbook(OUT, sprintf("%s/2_AGIR_wage.xlsx",Temp_folder), overwrite = TRUE)
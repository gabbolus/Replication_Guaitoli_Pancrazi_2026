# loads LISSY_3_decomposition tables into files for further analysis

# set the read length for the datasets
first_col_length=20
other_col_length=12

vec_variables1=c("clean_obs",
                "grd_obs")

vec_variables2=c("yj",
                 "only_enroll_diff",
                 "emp_diff",
                 "t1a","t2a","t3a","t31a","t4a",
                 "total_growth_a", "net_income_growth", "net_income_growth_age")

vec_variables3 = c("yj_se")

OUT <- createWorkbook()

# load datasets from LISSY log files
for(i in vec_variables1){
  temp <- read_table_lissy(sprintf("START %s table",i), sprintf("END %s table",i), 
                             first_col_length, other_col_length,
                             "LISSY_logs_6groups/LISSY_03_statistics_decomposition_main.txt",
                             pivot_long=FALSE, i, 
                             splits=1,
                             Data_folder)
  addWorksheet(OUT, i)
  writeData(x = temp, wb=OUT, sheet=i)
}

first_col_length=18
other_col_length=12
for(i in vec_variables2){
  temp <- read_table_lissy(sprintf("START %s table",i), sprintf("END %s table",i), 
                           first_col_length, other_col_length,
                           "LISSY_logs_6groups/LISSY_03_statistics_decomposition_main.txt",
                           pivot_long=FALSE, i, 
                           splits=1,
                           Data_folder)
  addWorksheet(OUT, i)
  writeData(x = temp, wb=OUT, sheet=i)
}

first_col_length=18
other_col_length=11
for(i in vec_variables3){
  temp <- read_table_lissy(sprintf("START %s table",i), sprintf("END %s table",i), 
                           first_col_length, other_col_length,
                           "LISSY_logs_6groups/LISSY_03_statistics_decomposition_main.txt",
                           pivot_long=FALSE, i, 
                           splits=1,
                           Data_folder)
  addWorksheet(OUT, i)
  writeData(x = temp, wb=OUT, sheet=i)
}

saveWorkbook(OUT, sprintf("%s/1_All_Statistics.xlsx",Temp_folder), overwrite = TRUE)
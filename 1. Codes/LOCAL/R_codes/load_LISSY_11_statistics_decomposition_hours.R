# loads LISSY_3_decomposition tables into files for further analysis

# set the read length for the datasets
first_col_length=20
other_col_length=12

vec_variables1=c("clean_obs",
                 "grd_obs")

vec_variables2=c("yj",
                 "emp_diff",
                 "t1a","t2a","t3a","t31a","t4a","t1b","t1c")

OUT <- createWorkbook()

# load datasets from LISSY log files
for(i in vec_variables1){
  temp <- read_table_lissy(sprintf("START %s table",i), sprintf("END %s table",i), 
                           first_col_length, other_col_length,
                           "LISSY_logs_6groups/LISSY_11_statistics_decomposition_hours.txt",
                           pivot_long=FALSE, i, 
                           splits=1,
                           Data_folder)
  addWorksheet(OUT, i)
  writeData(x = temp, wb=OUT, sheet=i)
}

first_col_length=19
other_col_length=12
for(i in vec_variables2){
  temp <- read_table_lissy(sprintf("START %s table",i), sprintf("END %s table",i), 
                           first_col_length, other_col_length,
                           "LISSY_logs_6groups/LISSY_11_statistics_decomposition_hours.txt",
                           pivot_long=FALSE, i, 
                           splits=1,
                           Data_folder)
  addWorksheet(OUT, i)
  writeData(x = temp, wb=OUT, sheet=i)
}

saveWorkbook(OUT, sprintf("%s/1_All_Statistics_hours.xlsx",Temp_folder), overwrite = TRUE)
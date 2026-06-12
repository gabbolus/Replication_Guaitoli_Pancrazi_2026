# loads LISSY_3_decomposition tables into files for further analysis

# set the read length for the datasets
first_col_length=20
other_col_length=12

vec_variables2=c("t1a_male","t2a_male","t3a_male","t31a_male",
                 "t1a_female","t2a_female","t3a_female","t31a_female")

OUT <- createWorkbook()

first_col_length=18
other_col_length=12
for(i in vec_variables2){
  temp <- read_table_lissy(sprintf("START %s table",i), sprintf("END %s table",i), 
                           first_col_length, other_col_length,
                           "LISSY_logs_6groups/LISSY_06_statistics_decomposition_sex.txt",
                           pivot_long=FALSE, i, 
                           splits=1,
                           Data_folder)
  addWorksheet(OUT, i)
  writeData(x = temp, wb=OUT, sheet=i)
}

saveWorkbook(OUT, sprintf("%s/LISSY_06_statistics_decomposition_sex.xlsx",Temp_folder), overwrite = TRUE)
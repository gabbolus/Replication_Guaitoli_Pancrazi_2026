# loads LISSY_3_decomposition tables into files for further analysis

vec_variables2=c("t1a","t2a","t3a","t31a")
OUT <- createWorkbook()
first_col_length=18
other_col_length=12
for(i in vec_variables2){
  temp <- read_table_lissy(sprintf("START %s table",i), sprintf("END %s table",i), 
                           first_col_length, other_col_length,
                           "LISSY_logs_6groups/LISSY_07_grd_pension_minimum_age.txt",
                           pivot_long=FALSE, i, 
                           splits=1,
                           Data_folder)
  addWorksheet(OUT, i)
  writeData(x = temp, wb=OUT, sheet=i)
}

saveWorkbook(OUT, sprintf("%s/LISSY_07_grd_pension_minimum_age.xlsx",Temp_folder), overwrite = TRUE)
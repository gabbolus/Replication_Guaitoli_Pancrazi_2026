# load datasets for education decomposition

# set the read length for the datasets
first_col_length=18
other_col_length=11

if(educ_n!=3){
  vec_variables=c("y1y", "y0y", "y1o", "y0o",
                  "w1y", "w0y", "w1o", "w0o")
} else {
  vec_variables=c("y2y", "y1y", "y0y", "y2o", "y1o", "y0o",
                  "w2y", "w1y", "w0y", "w2o", "w1o", "w0o")
  vec_variables_2 = c("educ_lh2", "educ_lh4",
                      "educ_hs2", "educ_hs4",
                      "educ_college2", "educ_college4")
  vec_variables_3 = c("l2y", "l1y", "l0y", "l2o", "l1o", "l0o",
                      "e2y", "e1y", "e0y", "e2o", "e1o", "e0o",
                      "yp2y", "yp1y", "yp0y", "yp2o", "yp1o", "yp0o",
                      "ye2y", "ye1y", "ye0y", "ye2o", "ye1o", "ye0o")
}

################################################################################
OUT <- createWorkbook()

for(i in vec_variables_2){
  temp <- read_table_lissy(sprintf("START %s table",i), sprintf("END %s table",i),
                           first_col_length, other_col_length,
                           "LISSY_logs_6groups/LISSY_04_education_decomposition_emp_net.txt",
                           pivot_long=TRUE, i,
                           splits=1,
                           Data_folder)
  addWorksheet(OUT, i)
  writeData(x = temp, wb=OUT, sheet=i)
}

saveWorkbook(OUT, sprintf("%s/4_Education_shares.xlsx",Temp_folder), overwrite = TRUE)

rm(temp)

# set the read length for the datasets
first_col_length=18
other_col_length=11


vec_variables=c("y22", "y12", "y02",
                "y23", "y13", "y03",
                "y24", "y14", "y04",
                "y25", "y15", "y05",
                "y26", "y16", "y06",
                "N_2", "N_3", "N_4", "N_5", "N_6",
                "l22", "l12", "l02",
                "l23", "l13", "l03",
                "l24", "l14", "l04",
                "l25", "l15", "l05",
                "l26", "l16", "l06",
                "e22", "e12", "e02",
                "e23", "e13", "e03",
                "e24", "e14", "e04",
                "e25", "e15", "e05",
                "e26", "e16", "e06",
                "yp22", "yp12", "yp02",
                "yp23", "yp13", "yp03",
                "yp24", "yp14", "yp04",
                "yp25", "yp15", "yp05",
                "yp26", "yp16", "yp06",
                "ye22", "ye12", "ye02",
                "ye23", "ye13", "ye03",
                "ye24", "ye14", "ye04",
                "ye25", "ye15", "ye05",
                "ye26", "ye16", "ye06")
vec_variables_2 = c("educ_lh2", "educ_lh3", "educ_lh4", "educ_lh5", "educ_lh6",
                    "educ_hs2", "educ_hs3", "educ_hs4", "educ_hs5", "educ_hs6",
                    "educ_college2", "educ_college3", "educ_college4", "educ_college5", "educ_college6")


OUT <- createWorkbook()


for(i in vec_variables){
  temp <- read_table_lissy(sprintf("START %s table",i), sprintf("END %s table",i),
                           first_col_length, other_col_length,
                           "LISSY_logs_6groups/LISSY_13_model_full.txt",
                           pivot_long=TRUE, i,
                           splits=1,
                           Data_folder)
  addWorksheet(OUT, i)
  writeData(x = temp, wb=OUT, sheet=i)
}

first_col_length=18
other_col_length=11

for(i in vec_variables_2){
  temp <- read_table_lissy(sprintf("START %s table",i), sprintf("END %s table",i),
                           first_col_length, other_col_length,
                           "LISSY_logs_6groups/LISSY_13_model_full.txt",
                           pivot_long=TRUE, i,
                           splits=1,
                           Data_folder)
  addWorksheet(OUT, i)
  writeData(x = temp, wb=OUT, sheet=i)
}


saveWorkbook(OUT, sprintf("%s/99_model_moments_full.xlsx",Temp_folder), overwrite = TRUE)

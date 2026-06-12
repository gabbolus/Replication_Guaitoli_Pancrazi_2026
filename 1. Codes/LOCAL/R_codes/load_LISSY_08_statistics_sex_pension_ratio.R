# loads LISSY_3_decomposition tables into files for further analysis
#
# !!! DATA FLAG -- ACTION REQUIRED -------------------------------------------
# The source log LISSY_logs/LISSY_14_statistics_sex_pension_ratio.txt is
# tabulated on the 50-64 age bracket. The paper now uses 55-64 throughout, so
# this log MUST be regenerated on the LIS server using the 55-64 bracket and
# this loader re-run, so that LISSY_14_statistics_sex_pension_ratio.xlsx carries
# a "55-64" column. figure_sex_grd_minimum_age.R reads that column.
# ---------------------------------------------------------------------------

# set the read length for the datasets
first_col_length=20
other_col_length=12

vec_variables2=c("t1a_male_pension","t2a_male_pension","t3a_male_pension","t31a_male_pension",
                 "t1a_female_pension","t2a_female_pension","t3a_female_pension","t31a_female_pension")

OUT <- createWorkbook()

first_col_length=16
other_col_length=11
for(i in vec_variables2){
  temp <- read_table_lissy(sprintf("START %s table",i), sprintf("END %s table",i),
                           first_col_length, other_col_length,
                           "LISSY_logs_6groups/LISSY_08_statistics_sex_pension_ratio.txt",
                           pivot_long=FALSE, i,
                           splits=1,
                           Data_folder)
  addWorksheet(OUT, i)
  writeData(x = temp, wb=OUT, sheet=i)
}

saveWorkbook(OUT, sprintf("%s/LISSY_08_statistics_sex_pension_ratio.xlsx",Temp_folder), overwrite = TRUE)

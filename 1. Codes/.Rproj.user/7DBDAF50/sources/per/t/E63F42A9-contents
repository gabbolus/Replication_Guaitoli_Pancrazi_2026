gc()
rm(list = ls(a=T))
#################

#INPUTS

#################

#-------------------
# LIBRARIES
#-------------------

install.packages("pacman")
library("pacman")

# HOUSEKEEPING
p_load(dplyr,
       tidyr,
       magrittr,
       stringr,
       readr,
       openxlsx,
       ggplot2,
       ggrepel,
       ggpubr,
       scales,
       grid,
       zoo,
       fixest,
       car,
       multcomp,
       psych,
       kableExtra,
       knitr)

Data_folder    <- "../Data"
Figures_folder <- "../Output/Figures"
Tables_folder  <- "../Output/Tables"
Temp_folder    <- "../Output/Temp"

# utility: LISSY log parser
source("./LOCAL/R_codes/read_lissy_tables.R")
educ_n=3
################################################################################
# --- LOAD DATA: parse LISSY logs and save intermediate files to Output/Temp/ --

# age-income ratio data: Figure1_wave, Figure1_years, Figure1_wave_benefits
source("./LOCAL/R_codes/load_LISSY_02_RATIOS.R")

# AGIR decomposition data: Figure_3, Figure_AGIR_level_decomp_*, table_agir_summary
source("./LOCAL/R_codes/load_LISSY_03_statistics_decomposition_main.R")

# experience-education decomposition: Figure_3
source("./LOCAL/R_codes/load_LISSY_04_education_decomposition_emp_net.R")

# wage data: Figure_4_1.pdf, Figure_4_2.pdf, Figure19_wave, Figure19_years
source("./LOCAL/R_codes/load_LISSY_05_wagegaps.R")

# sex-disaggregated GRD data: Figure_3_female.pdf, Figure_3_male, Figure_scatter_sex
source("./LOCAL/R_codes/load_LISSY_06_statistics_decomposition_sex.R")

# pension-age decomposition data: Figure_3_pension_minimum_age, Figure_scatter_pensionage
source("./LOCAL/R_codes/load_LISSY_07_grd_pension_minimum_age.R")

# sex-disaggregated GRD (pension filter): Figure_3_female, Figure_3_male
source("./LOCAL/R_codes/load_LISSY_08_statistics_sex_pension_ratio.R")

# historical age-income ratios: Figure1_years_historical, education_enrollment_historical
source("./LOCAL/R_codes/load_LISSY_10_RATIOS_main_historical.R")

# AGIR decomposition with hours: Figure_3_hours, table_hours
source("./LOCAL/R_codes/load_LISSY_11_statistics_decomposition_hours.R")

# AGIR decomposition for 60+: table_60yo
source("./LOCAL/R_codes/load_LISSY_12_statistics_decomposition_60yo.R")

################################################################################
# --- FIGURES AND TABLES FOR THE PAPER ----------------------------------------

# Tables/Table_1.tex (main), Tables/table_1app.tex (appendix)
source("./LOCAL/R_codes/table1.R")


# Figures/Figure_1a.pdf (main), Figures/Figure1_years.pdf (appendix)
source("./LOCAL/R_codes/figure1a.R")

# Figures/Figure_1b.pdf (main), Figures/Figure19_years.pdf (appendix)
source("./LOCAL/R_codes/figure1b.R")

# Tables/Table_2.tex (main), Figures/Figure_2.pdf (main), Figures/Figure_3_employment_individuals.pdf (appendix), Figures/Figure_3_income_individuals.pdf (appendix), Tables/table_agir_summary.tex (appendix)
source("./LOCAL/R_codes/figure2.R")

# Figures/Figure_3a.pdf (main), Figures/Figure_3b.pdf (main)
source("./LOCAL/R_codes/figure3.R")

################################################################################
# --- FIGURES AND TABLES FOR THE APPENDIX --------------------------------------

# Tables/table_obs.tex (appendix)
source("./LOCAL/R_codes/table_obs.R")

# Tables/table_3short.tex (appendix)
source("./LOCAL/R_codes/table_regressions.R")

# Tables/table_pension.tex (appendix)
source("./LOCAL/R_codes/table_pension.R")

# Figures/Figure_3_female.pdf (appendix), Figures/Figure_3_male.pdf (appendix), Figures/Figure_scatter_sex.pdf (appendix)
source("./LOCAL/R_codes/figure_sex_grd.R")

# Figures/Figure_3_pension_minimum_age.pdf (appendix), Figures/Figure_scatter_pensionage.pdf (appendix)
source("./LOCAL/R_codes/figure_pension_minimum_age.R")

# Figures/Figure_3_female_pension.pdf (appendix), Figures/Figure_3_male_pension.pdf (appendix), Figures/Figure_scatter_sex_pension.pdf (appendix)
source("./LOCAL/R_codes/figure_sex_grd_minimum_age.R")

# Figures/Figure1_wave_benefits.pdf (appendix)
source("./LOCAL/R_codes/figure_withbenefits.R")

# Tables/table_summary_subpop.tex (appendix)
source("./LOCAL/R_codes/table_summary_subpop.R")

# Figures/Figure_AGIR_level_decomp_2004.pdf (appendix), Figures/Figure_AGIR_level_decomp_2018.pdf (appendix)
source("./LOCAL/R_codes/AGIR_level_decomposition.R")

# Figures/Figure1_years_historical.pdf (appendix)
source("./LOCAL/R_codes/figure_1_historical.R")

# Figures/Figure_3_hours.pdf (appendix), Tables/table_hours.tex (appendix)
source("./LOCAL/R_codes/figure_3_hours.R")

# Tables/table_60yo.tex (appendix)
source("./LOCAL/R_codes/figure_3_60yo.R")

# Figures/Figure_enroll_old.pdf (appendix), Figures/Figure_enroll_young.pdf (appendix)
source("./LOCAL/R_codes/figure_enroll.R")

# Figures/education_enrollment_historical.pdf (appendix)
source("./LOCAL/R_codes/figure_historical_enrollment.R")

################################################################################
# --- MODEL AND RELATED TABLES AND FIGURES -------------------------------------

# prepares the moments for the model
source("./LOCAL/R_codes/model_moments_full.R")

# Figures/Figure_4a.pdf (main), Figures/Figure_4b.pdf (main)
source("./LOCAL/R_codes/figure4.R")

# Figures/Figure_5.pdf (main), Figures/Figure_6.pdf (main)
# (reads 99_model_moments_full.xlsx produced by model_moments_full.R above)
source("./LOCAL/R_codes/figures_5_6.R")


################################################################################
# --- STAGE 3: run the MATLAB model automatically ------------------------------
################################################################################
# So the whole pipeline runs from this single script, R launches MATLAB at the
# end (it has just written Output/Temp/model_moments_full.csv, the model input).
# Set run_matlab <- FALSE to stop here and run the .m file(s) by hand instead.
run_matlab <- TRUE

if (run_matlab) {

  # MATLAB executable. "matlab" works if MATLAB is on the system PATH; otherwise
  # set the full path here (keep the quotes if it contains spaces), e.g.
  #   Windows: "C:/Program Files/MATLAB/R2023b/bin/matlab.exe"
  #   macOS:   "/Applications/MATLAB_R2023b.app/bin/matlab"
  #   Linux:   "/usr/local/MATLAB/R2023b/bin/matlab"
  matlab_exe     <- "matlab"

  # Script(s) to run, by name (no ".m"). Model_full_matlab is the main model;
  # add more here if you also want them run automatically, e.g.
  #   c("Model_full_matlab", "Multiplicative_model_transfers")
  matlab_scripts <- c("Model_full_matlab")

  matlab_dir <- normalizePath(file.path(getwd(), "Matlab"), winslash = "/", mustWork = TRUE)

  for (s in matlab_scripts) {
    message("\n[Stage 3] Running MATLAB script '", s, "' - this can take a few minutes...")
    status <- tryCatch(
      system2(matlab_exe,
              args = c("-sd", shQuote(matlab_dir), "-batch", s),  # -batch/-sd need MATLAB R2019b+
              wait = TRUE),
      error = function(e) { message("  -> could not start MATLAB: ", conditionMessage(e)); 127L }
    )
    ok <- is.numeric(status) && length(status) == 1 && status == 0
    if (!ok) {
      warning("MATLAB step '", s, "' did not complete (exit code ", status, ").\n",
              "  * Check that MATLAB is installed and that 'matlab_exe' points to it.\n",
              "  * The -batch / -sd options require MATLAB R2019b or newer.\n",
              "  * You can always run 1. Codes/Matlab/", s, ".m manually instead.",
              call. = FALSE)
      break
    }
  }
  message("\n[Stage 3] Finished. Model figures and tables are in ../Output/Figures and ../Output/Tables.")
}

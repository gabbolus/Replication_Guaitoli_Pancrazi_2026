#Make table of regressions

source("./LOCAL/R_codes/prepare_data_wage.R")

vec_variables_2 = c("educ_lh2", "educ_lh4",
                    "educ_hs2", "educ_hs4",
                    "educ_college2", "educ_college4")

for (i in vec_variables_2){
  temp <- read.xlsx(sprintf("%s/4_Education_shares.xlsx",Temp_folder), sheet = i)
  data_wage_gap %<>% left_join(temp, by=c('Country','year'))
}

temp <- data_wage_gap %>% dplyr::select(Country, wave, educ_lh2, educ_lh4, educ_hs2, educ_hs4, educ_college2, educ_college4) %>%
        group_by(Country, wave) %>% summarise(across(starts_with("educ"),\(x) mean(x, na.rm = TRUE))) %>% ungroup()
data_wage_gap_wave %<>% left_join(temp, by=c('Country','wave'))

################################################################################
DATA <- data_wage_gap

DATA %<>% filter(is.na(wage_gap)==FALSE)

#  Create some useful variables

# Create the year starting from zero
DATA$year0<-DATA$year-min(DATA$year)

CountryList<-unique(DATA$Country)

# Create log of GDP and AGIR
DATA$logGDP=log(DATA$GDP_PPP);
DATA$logagir=log(DATA$wage_gap);

# Create first log-GDP (2004, for Serbia 2006)
DATA %<>% group_by(Country) %>% mutate(FIRST_logGDP = ifelse(year==min(year), logGDP, NA)) %>%
          mutate(FIRST_logGDP = max(FIRST_logGDP, na.rm = TRUE)) %>% ungroup()

#Create clusters based on initial GDP
KCLUST<-kmeans((DATA$FIRST_logGDP),2)
DATA$RICH<-KCLUST$cluster

#Determine which cluster is rich/poor
clust_rich <- DATA %>% filter(Country=="United Kingdom") %>% dplyr::select(RICH) %>% unique() %>% as.numeric()
DATA %<>% mutate(Country_Group = case_when(RICH==clust_rich ~ "RICHER",
                                           RICH!=clust_rich ~ "POORER"))

rm(KCLUST)

DATA$year0<-DATA$year-min(DATA$year)
DATA$logGDP0<- DATA$logGDP-DATA$FIRST_logGDP

DATA$logGDP_DEVMEAN<-(DATA$FIRST_logGDP-mean(DATA$FIRST_logGDP,na.rm = "True"))

DATA %<>% mutate(RICHDUM = ifelse(Country_Group=="RICHER",1,0))

# Education difference between young and old - college
DATA$educ_delta <- DATA$educ_college4 - DATA$educ_college2

# First Regression: agir on TimeTrend + GroupDummy + GroupDummyFE
DATA$Trend_Rich<- DATA$year0*DATA$RICHDUM

# SE of log agir
DATA %<>% mutate( SE_logagir = sqrt( ((1/wage_gap)^2) * (SE_wage_gap)^2) )

#weights
DATA$weightsWLS <- 1/(DATA$SE_logagir)

#interaction
DATA$Interaction<- DATA$year0*DATA$logGDP_DEVMEAN

#coefficient of variation
DATA$IGcvR <-  (DATA$net_income4_se/ DATA$net_income4)/(DATA$net_income2_se/ DATA$net_income2)
DATA$logIGcvR <- log(DATA$IGcvR)

#order of countries
a<-DATA %>% dplyr::select(Country, FIRST_logGDP) %>% unique()

DATA %<>% mutate(wave = (wave-1)*3)
DATA %<>% mutate(year = year-2004)

# ------------------------------------------------------------------------------

#matrix to save the output of the hypothesis testing
save_tests <- matrix(nrow = 5, ncol=10)

#objects to test linear hypothesis along the GDP distribution
mean_logGDP_DEVMEAN<-mean(DATA$FIRST_logGDP,na.rm = "True")
min_logGDP_DEVMEAN<-min(DATA$FIRST_logGDP,na.rm="TRUE")
max_logGDP_DEVMEAN<-max(DATA$FIRST_logGDP,na.rm="TRUE")
QQ<- quantile(DATA$logGDP_DEVMEAN, c(.25, .75))

vector_values <- c(min(DATA$logGDP_DEVMEAN), QQ[1], QQ[2], max(DATA$logGDP_DEVMEAN) )

# ------------------------------------------------------------------------------
#  GENERATES COLUMN (6) OF TABLE II
#  First Regression: agir on TimeTrend + GroupDummy + GroupDummyFE
spec1<-as.formula(logagir~year0+Trend_Rich+RICHDUM)
model_1<- feols(spec1, data = DATA, vcov = "hc1")
summary(model_1)
lhyp<-linearHypothesis(model_1,
                       "year0 + Trend_Rich=0",
                       test=c("F"),
                       white.adjust="hc1",
                       error.df = degrees_freedom(model_1,"resid", vcov = "hc1"))
save_tests[1,6] <- sprintf("%.2f",lhyp$F[2])


model_1.lh <- glht(model_1, linfct = c("year0 + Trend_Rich=0"))

# ------------------------------------------------------------------------------
#  GENERATES COLUMN (7) OF TABLE II
#  Second Regression: agir on TimeTrend  + InitialGDP +INTERACTION
DATA$Interaction<- DATA$year0*DATA$logGDP_DEVMEAN

spec2 <- as.formula(paste( "logagir~year0 + logGDP_DEVMEAN + Interaction"))
model_2 <- feols(spec2, data = DATA, vcov="hc1")                     # Estimate model based on formula
summary(model_2)

lhyp<-linearHypothesis(model_2,"year0 + Interaction=0",
                       test=c("F"),
                       white.adjust="hc1",
                       error.df = degrees_freedom(model_1,"resid", vcov = "hc1"))
save_tests[1,7] <- sprintf("%.2f",lhyp$F[2])

for(j in 1:4){
  i<-vector_values[j]
  model_2_MIN.lh <- glht(model_2, linfct = c(sprintf("year0 + Interaction*%s=0",i )))
  a<-summary(model_2_MIN.lh)
  pvalues <- a$test$pvalues[1]
  coeff <-  a$test$coefficients[1]
  save_tests[j+1,7] <- case_when(pvalues>0.05 ~ sprintf("%.3f",coeff),
                                 pvalues<=0.05 & pvalues>0.01 ~ sprintf("%.3f$^{*}$",coeff),
                                 pvalues<=0.01 & pvalues>0.001  ~ sprintf("%.3f$^{**}$",coeff),
                                 pvalues<=0.001 ~ sprintf("%.3f$^{***}$",coeff))
}

# ------------------------------------------------------------------------------
#  GENERATES COLUMN (8) OF TABLE II
#  Third Regression: agir on TimeTrend  + InitialGDP +INTERACTION + SECONDORDER TERMS
DATA$logGDP_DEVMEAN_SQ<- (DATA$logGDP_DEVMEAN)^2
DATA$year0_SQ<- (DATA$year0)^2
spec3 <- as.formula(paste( "logagir~year0 + logGDP_DEVMEAN + Interaction + logGDP_DEVMEAN_SQ + year0_SQ"))
model_3<- feols(spec3, data = DATA, vcov="hc1")                    # Estimate model based on formula
summary(model_3)

lhyp<-linearHypothesis(model_3,"year0 + year0_SQ + Interaction=0",
                       test=c("F"),
                       white.adjust="hc1",
                       error.df = degrees_freedom(model_1,"resid", vcov = "hc1"))
save_tests[1,8] <- sprintf("%.2f",lhyp$F[2])

for(j in 1:4){
  i<-vector_values[j]
  model_3_MIN.lh <- glht(model_3, linfct = c(sprintf("year0 + Interaction*%s + 14* year0_SQ=0",i )))
  a<-summary(model_3_MIN.lh)
  pvalues <- a$test$pvalues[1]
  coeff <-  a$test$coefficients[1]
  save_tests[j+1,8] <- case_when(pvalues>0.05 ~ sprintf("%.3f",coeff),
                                 pvalues<=0.05 & pvalues>0.01 ~ sprintf("%.3f$^{*}$",coeff),
                                 pvalues<=0.01 & pvalues>0.001  ~ sprintf("%.3f$^{**}$",coeff),
                                 pvalues<=0.001 ~ sprintf("%.3f$^{***}$",coeff))
}

# ------------------------------------------------------------------------------
#  GENERATES COLUMN (9) OF TABLE II
#  Second Regression: agir on TimeTrend  + InitialGDP +INTERACTION  - WLS
spec4<- as.formula(paste( "logagir~year0 + logGDP_DEVMEAN + Interaction"))
model_4<- feols(spec4, data = DATA, weights = DATA$weightsWLS, vcov="hc1")                     # Estimate model based on formula
summary(model_4)

lhyp<-linearHypothesis(model_4,"year0 + Interaction=0",
                       test=c("F"),
                       white.adjust="hc1",
                       error.df = degrees_freedom(model_1,"resid", vcov = "hc1"))
save_tests[1,9] <- sprintf("%.2f",lhyp$F[2])

for(j in 1:4){
  i<-vector_values[j]
  model_4_MIN.lh <- glht(model_4, linfct = c(sprintf("year0 + Interaction*%s=0",i )))
  a<-summary(model_4_MIN.lh)
  pvalues <- a$test$pvalues[1]
  coeff <-  a$test$coefficients[1]
  save_tests[j+1,9] <- case_when(pvalues>0.05 ~ sprintf("%.3f",coeff),
                                 pvalues<=0.05 & pvalues>0.01 ~ sprintf("%.3f$^{*}$",coeff),
                                 pvalues<=0.01 & pvalues>0.001  ~ sprintf("%.3f$^{**}$",coeff),
                                 pvalues<=0.001 ~ sprintf("%.3f$^{***}$",coeff))
}

# ------------------------------------------------------------------------------
#  GENERATES COLUMN (10) OF TABLE II
#  Second Regression: agirCV on TimeTrend  + InitialGDP +INTERACTION

spec5<- as.formula(paste( "logIGcvR~year0 + logGDP_DEVMEAN + Interaction"))
model_5<- feols(spec5, data = DATA, vcov="hc1")                    # Estimate model based on formula
summary(model_5)

linearHypothesis(model_5,"year0 + Interaction=0",
                 test=c("F"),
                 white.adjust="hc1",
                 error.df = degrees_freedom(model_1,"resid", vcov = "hc1"))
save_tests[1,10] <- sprintf("%.2f",lhyp$F[2])
for(j in 1:4){
  i<-vector_values[j]
  model_5_MIN.lh <- glht(model_5, linfct = c(sprintf("year0 + Interaction*%s=0",i )))
  a<-summary(model_5_MIN.lh)
  pvalues <- a$test$pvalues[1]
  coeff <-  a$test$coefficients[1]
  save_tests[j+1,10] <- case_when(pvalues>0.05 ~ sprintf("%.3f",coeff),
                                  pvalues<=0.05 & pvalues>0.01 ~ sprintf("%.3f$^{*}$",coeff),
                                  pvalues<=0.01 & pvalues>0.001  ~ sprintf("%.3f$^{**}$",coeff),
                                  pvalues<=0.001 ~ sprintf("%.3f$^{***}$",coeff))
}


################################################################################
DATA <- data_wage_gap_wave

DATA %<>% filter(is.na(wage_gap)==FALSE)

#  Create some useful variables

# Create the year starting from zero
DATA$year0<-DATA$year-min(DATA$year)

CountryList<-unique(DATA$Country)

# Create log of GDP and AGIR
DATA$logGDP=log(DATA$GDP);
DATA$logagir=log(DATA$wage_gap);

# Create first log-GDP (2004, for Serbia 2006)
DATA %<>% group_by(Country) %>% mutate(FIRST_logGDP = ifelse(year==min(year), logGDP, NA)) %>%
  mutate(FIRST_logGDP = max(FIRST_logGDP, na.rm = TRUE)) %>% ungroup()

#Create clusters based on initial GDP
KCLUST<-kmeans((DATA$FIRST_logGDP),2)
DATA$RICH<-KCLUST$cluster
clust_rich <- DATA %>% filter(Country=="United Kingdom") %>% dplyr::select(RICH) %>% unique() %>% as.numeric()
DATA %<>% mutate(Country_Group = case_when(RICH==clust_rich ~ "RICHER",
                                           RICH!=clust_rich ~ "POORER"))

rm(KCLUST)

DATA$year0<-DATA$year-min(DATA$year)
DATA$logGDP0<- DATA$logGDP-DATA$FIRST_logGDP

DATA$logGDP_DEVMEAN<-(DATA$FIRST_logGDP-mean(DATA$FIRST_logGDP,na.rm = "True"))

DATA %<>% mutate(RICHDUM = ifelse(Country_Group=="RICHER",1,0))

# SE of log agir
DATA %<>% mutate( SE_logagir = sqrt( ((1/wage_gap)^2) * (SE_wage_gap)^2) )

#weights
DATA$weightsWLS <- 1/(DATA$SE_logagir)

#interaction
DATA$Trend_Rich<- DATA$year0*DATA$RICHDUM
DATA$Interaction<- DATA$year0*DATA$logGDP_DEVMEAN

#coefficient of variation
DATA$IGcvR <-  (DATA$net_income4_se/ DATA$net_income4)/(DATA$net_income2_se/ DATA$net_income2)
DATA$logIGcvR <- log(DATA$IGcvR)

DATA %<>% mutate(wave = (wave-1)*3)
DATA %<>% mutate(year = year-2004)

# ------------------------------------------------------------------------------
#  GENERATES COLUMN (1) OF TABLE II
#  First Regression: agir on TimeTrend + GroupDummy + GroupDummyFE
spec1<-as.formula(logagir~year0+Trend_Rich+RICHDUM)
model_11<- feols(spec1, data = DATA, vcov="hc1")
summary(model_11)
lhyp<-linearHypothesis(model_11,"year0 + Trend_Rich=0",
                       test=c("F"),
                       white.adjust="hc1",
                       error.df = degrees_freedom(model_1,"resid", vcov = "hc1"))
save_tests[1,1] <- sprintf("%.2f",lhyp$F[2])


model_1.lh <- glht(model_11, linfct = c("year0 + Trend_Rich=0"))

# ------------------------------------------------------------------------------
#  GENERATES COLUMN (2) OF TABLE II
#  Second Regression: agir on TimeTrend  + InitialGDP +INTERACTION
DATA$Interaction<- DATA$year0*DATA$logGDP_DEVMEAN

spec2 <- as.formula(paste( "logagir~year0 + logGDP_DEVMEAN + Interaction"))
model_21 <- feols(spec2, data = DATA, vcov="hc1")                     # Estimate model based on formula
summary(model_21)

DATA$Interaction<- DATA$year0*DATA$logGDP_DEVMEAN

lhyp<-linearHypothesis(model_21,"year0 + Interaction=0",
                       test=c("F"),
                       white.adjust="hc1",
                       error.df = degrees_freedom(model_1,"resid", vcov = "hc1"))
save_tests[1,2] <- sprintf("%.2f",lhyp$F[2])

for(j in 1:4){
  i<-vector_values[j]
  model_21_MIN.lh <- glht(model_21, linfct = c(sprintf("year0 + Interaction*%s=0",i )))
  a<-summary(model_21_MIN.lh)
  pvalues <- a$test$pvalues[1]
  coeff <-  a$test$coefficients[1]
  save_tests[j+1,2] <- case_when(pvalues>0.05 ~ sprintf("%.3f",coeff),
                                 pvalues<=0.05 & pvalues>0.01 ~ sprintf("%.3f$^{*}$",coeff),
                                 pvalues<=0.01 & pvalues>0.001  ~ sprintf("%.3f$^{**}$",coeff),
                                 pvalues<=0.001 ~ sprintf("%.3f$^{***}$",coeff))
}

# ------------------------------------------------------------------------------
#  GENERATES COLUMN (3) OF TABLE II
#  Third Regression: agir on TimeTrend  + InitialGDP +INTERACTION + SECONDORDER TERMS
DATA$logGDP_DEVMEAN_SQ<- (DATA$logGDP_DEVMEAN)^2
DATA$year0_SQ<- (DATA$year0)^2
spec3 <- as.formula(paste( "logagir~year0 + logGDP_DEVMEAN + Interaction + logGDP_DEVMEAN_SQ + year0_SQ"))
model_31<- feols(spec3, data = DATA, vcov="hc1")                     # Estimate model based on formula
summary(model_31)

lhyp<-linearHypothesis(model_3,"year0 + year0_SQ + Interaction=0",
                       test=c("F"),
                       white.adjust="hc1",
                       error.df = degrees_freedom(model_1,"resid", vcov = "hc1"))
save_tests[1,3] <- sprintf("%.2f",lhyp$F[2])

for(j in 1:4){
  i<-vector_values[j]
  model_31_MIN.lh <- glht(model_31, linfct = c(sprintf("year0 + Interaction*%s + 14* year0_SQ=0",i )))
  a<-summary(model_31_MIN.lh)
  pvalues <- a$test$pvalues[1]
  coeff <-  a$test$coefficients[1]
  save_tests[j+1,3] <- case_when(pvalues>0.05 ~ sprintf("%.3f",coeff),
                                 pvalues<=0.05 & pvalues>0.01 ~ sprintf("%.3f$^{*}$",coeff),
                                 pvalues<=0.01 & pvalues>0.001  ~ sprintf("%.3f$^{**}$",coeff),
                                 pvalues<=0.001 ~ sprintf("%.3f$^{***}$",coeff))
}

# ------------------------------------------------------------------------------
#  GENERATES COLUMN (4) OF TABLE II
#  Second Regression: agir on TimeTrend  + InitialGDP +INTERACTION  - WLS
spec4<- as.formula(paste( "logagir~year0 + logGDP_DEVMEAN + Interaction"))
model_41<- feols(spec4, data = DATA, weights = DATA$weightsWLS, vcov="hc1")                     # Estimate model based on formula
summary(model_41)

lhyp<-linearHypothesis(model_41,"year0 + Interaction=0",
                       test=c("F"),
                       white.adjust="hc1",
                       error.df = degrees_freedom(model_1,"resid", vcov = "hc1"))
save_tests[1,4] <- sprintf("%.2f",lhyp$F[2])

for(j in 1:4){
  i<-vector_values[j]
  model_41_MIN.lh <- glht(model_41, linfct = c(sprintf("year0 + Interaction*%s=0",i )))
  a<-summary(model_41_MIN.lh)
  pvalues <- a$test$pvalues[1]
  coeff <-  a$test$coefficients[1]
  save_tests[j+1,4] <- case_when(pvalues>0.05 ~ sprintf("%.3f",coeff),
                                 pvalues<=0.05 & pvalues>0.01 ~ sprintf("%.3f$^{*}$",coeff),
                                 pvalues<=0.01 & pvalues>0.001  ~ sprintf("%.3f$^{**}$",coeff),
                                 pvalues<=0.001 ~ sprintf("%.3f$^{***}$",coeff))
}

# ------------------------------------------------------------------------------
#  GENERATES COLUMN (5) OF TABLE II
#  Second Regression: agirCV on TimeTrend  + InitialGDP +INTERACTION

spec5<- as.formula(paste( "logIGcvR~year0 + logGDP_DEVMEAN + Interaction"))
model_51<- feols(spec5, data = DATA, vcov="hc1")                     # Estimate model based on formula
summary(model_51)

lhyp<-linearHypothesis(model_51,"year0 + Interaction=0",
                       test=c("F"),
                       white.adjust="hc1",
                       error.df = degrees_freedom(model_1,"resid", vcov = "hc1"))
save_tests[1,5] <- sprintf("%.2f",lhyp$F[2])

for(j in 1:4){
  i<-vector_values[j]
  model_51_MIN.lh <- glht(model_51, linfct = c(sprintf("year0 + Interaction*%s=0",i )))
  a<-summary(model_51_MIN.lh)
  pvalues <- a$test$pvalues[1]
  coeff <-  a$test$coefficients[1]
  save_tests[j+1,5] <- case_when(pvalues>0.05 ~ sprintf("%.3f",coeff),
                                  pvalues<=0.05 & pvalues>0.01 ~ sprintf("%.3f$^{*}$",coeff),
                                  pvalues<=0.01 & pvalues>0.001  ~ sprintf("%.3f$^{**}$",coeff),
                                  pvalues<=0.001 ~ sprintf("%.3f$^{***}$",coeff))
}

################################################################################
etable(model_11, model_21, model_31, model_41, model_51, model_1, model_2, model_3, model_4, model_5,
       dict = c(year0="$[1]$ $\\beta$: Trend",
                Trend_Rich = "$[2]$ $\\tilde{\\beta}$: Trend $\\times$ Richer",
                RICHDUM = "$[3]$ $\\tilde{\\alpha}$: Richer",
                Interaction="$[5]$ $\\gamma$: Trend $\\times$ Initial log-GDP(Dev)",
                logGDP_DEVMEAN="$[4]$ $\\theta$: Initial log-GDP (Dev)",
                Constant = "[6] $\\alpha$: Constant",
                logagir="ln(AGIR)",
                logIGcvR="ln(IGcvR)"),
       order = c("\\[1\\]", "\\[2\\]", "\\[3\\]",   # match by the [n] tag in the dict label
                 "\\[4\\]", "\\[5\\]", "\\[6\\]"),  # (etable treats order entries as regex)
       drop = c('logGDP_DEVMEAN_SQ','year0_SQ','Constant'),
       extralines = list("_Weights" = c("No", "No", "No", "Yes", "No", "No", "No", "No", "Yes", "No"),
                         "_2nd order terms" = c("No", "No", "Yes", "No", "No", "No", "No", "Yes", "No", "No"),
                         "_F-Test:[1]+[2]=0 or [1]+[5]=0" = as.character(save_tests[1,]),
                         "_Trend effect at min GDP" = as.character(save_tests[2,]),
                         "_Trend effect at 25\\% GDP" = as.character(save_tests[3,]),
                         "_Trend effect at 75\\% GDP" = as.character(save_tests[4,]),
                         "_Trend effect at max GDP" = as.character(save_tests[5,])),
       tex = TRUE,
       digits = 3,
       digits.stats = 3,
       style.tex = style.tex("aer"),
       fitstat = ~ n + r2,
       headers = list(":_:" = list("Wave" = 5, "Year" = 5),
                      "Dependent" = c("ln(earnings gap)","ln(earnings gap)","ln(earnings gap)","ln(earnings gap)",
                                      "ln(earnings gap)","ln(earnings gap)","ln(earnings gap)","ln(earnings gap)",
                                      "ln(earnings gap)","ln(EGcvR)")),
       depvar=FALSE,
       file=sprintf('%s/table_3.tex', Tables_folder),
       replace=T)

################################################################################
# Short + education table

# Education difference between young and old - college
DATA$educ_delta <- DATA$educ_college4 - DATA$educ_college2
DATA$educ_deltahs <- DATA$educ_hs4 - DATA$educ_hs2
DATA$educ_ratio <- DATA$educ_college4/DATA$educ_college2 - mean(DATA$educ_college4/DATA$educ_college2, na.rm=TRUE)

temp <- DATA %>% filter(wave==0) %>% dplyr::select(Country, educ_delta) %>% rename(educ_delta_initial = educ_delta)
DATA %<>% left_join(temp, by='Country')
DATA$educ_delta_diff = DATA$educ_delta - DATA$educ_delta_initial

save_tests_short = save_tests[,c(1,2,6,7)]

save_tests_short <- cbind(save_tests_short, c(NA,NA,NA,NA,NA))

spec2 <- as.formula(paste( "logagir~ year0 + Interaction + logGDP_DEVMEAN + educ_delta_initial + educ_delta_diff"))
model_6 <- feols(spec2, data = DATA, vcov="hc1")                     # Estimate model based on formula
summary(model_6)

lhyp<-linearHypothesis(model_6,"year0 + Interaction=0",
                       test=c("F"),
                       white.adjust="hc1",
                       error.df = degrees_freedom(model_1,"resid", vcov = "hc1"))
save_tests_short[1,5] <- sprintf("%.2f",lhyp$F[2])

for(j in 1:4){
  i<-vector_values[j]
  model_51_MIN.lh <- glht(model_6, linfct = c(sprintf("year0 + Interaction*%s=0",i )))
  a<-summary(model_51_MIN.lh)
  pvalues <- a$test$pvalues[1]
  coeff <-  a$test$coefficients[1]
  save_tests_short[j+1,5] <- case_when(pvalues>0.05 ~ sprintf("%.3f",coeff),
                                 pvalues<=0.05 & pvalues>0.01 ~ sprintf("%.3f$^{*}$",coeff),
                                 pvalues<=0.01 & pvalues>0.001  ~ sprintf("%.3f$^{**}$",coeff),
                                 pvalues<=0.001 ~ sprintf("%.3f$^{***}$",coeff))
}

# save_tests_short = cbind(save_tests_short[,1:2], save_tests_short[,5], save_tests_short[,3:4])

etable(model_11, model_21, model_1, model_2,
       dict = c(year0="$[1]$ $\\beta$: Trend",
                Trend_Rich = "$[2]$ $\\tilde{\\beta}$: Trend $\\times$ Richer",
                RICHDUM = "$[3]$ $\\tilde{\\alpha}$: Richer",
                Interaction="$[5]$ $\\gamma$: Trend $\\times$ Initial log-GDP(Dev)",
                logGDP_DEVMEAN="$[4]$ $\\theta$: Initial log-GDP (Dev)",
                Constant = "$[6]$ $\\alpha$: Constant",
                logagir="ln(AGIR)",
                logIGcvR="ln(IGcvR)",
                educ_delta_initial = "$[7]$ Initial college gap",
                educ_delta_diff = "$[8]$ $\\Delta$ college gap"),
       order = c("\\[1\\]", "\\[2\\]", "\\[3\\]", "\\[4\\]",   # match by the [n] tag in the dict label
                 "\\[5\\]", "\\[6\\]", "\\[7\\]", "\\[8\\]"),  # (etable treats order entries as regex)
       drop = c('logGDP_DEVMEAN_SQ','year0_SQ','Constant'),
       extralines = list("_F-Test:[1]+[2]=0 or [1]+[5]=0" = as.character(save_tests_short[1,1:4]),
                         "_Trend effect at min GDP" = as.character(save_tests_short[2,1:4]),
                         "_Trend effect at 25\\% GDP" = as.character(save_tests_short[3,1:4]),
                         "_Trend effect at 75\\% GDP" = as.character(save_tests_short[4,1:4]),
                         "_Trend effect at max GDP" = as.character(save_tests_short[5,1:4])),
       tex = TRUE,
       digits = 3,
       digits.stats = 3,
       style.tex = style.tex("aer"),
       fitstat = ~ n + r2,
       headers = list(":_:" = list("Wave" = 2, "Year" = 2),
                      "Dependent" = c("ln(earnings gap)","ln(earnings gap)",
                                      "ln(earnings gap)","ln(earnings gap)")),
       depvar=FALSE,
       file=sprintf('%s/table_3short.tex', Tables_folder),
       replace=T)

################################################################################
# Robustness checks table
save_tests_app = save_tests[,c(3,4,5,8,9,10)]

etable(model_31, model_41, model_51, model_3, model_4, model_5,
       dict = c(year0="$[1]$ $\\beta$: Trend",
                Trend_Rich = "$[2]$ $\\tilde{\\beta}$: Trend $\\times$ Richer",
                RICHDUM = "$[3]$ $\\tilde{\\alpha}$: Richer",
                Interaction="$[5]$ $\\gamma$: Trend $\\times$ Initial log-GDP(Dev)",
                logGDP_DEVMEAN="$[4]$ $\\theta$: Initial log-GDP (Dev)",
                Constant = "[6] $\\alpha$: Constant",
                logagir="ln(AGIR)",
                logIGcvR="ln(IGcvR)"),
       order = c("\\[1\\]", "\\[2\\]", "\\[3\\]",   # match by the [n] tag in the dict label
                 "\\[4\\]", "\\[5\\]", "\\[6\\]"),  # (etable treats order entries as regex)
       drop = c('logGDP_DEVMEAN_SQ','year0_SQ','Constant'),
       extralines = list("_Weights" = c("No", "Yes", "No", "No", "Yes", "No"),
                         "_2nd order terms" = c("Yes", "No", "No", "Yes", "No", "No"),
                         "_F-Test:[1]+[2]=0 or [1]+[5]=0" = as.character(save_tests_app[1,]),
                         "_Trend effect at min GDP" = as.character(save_tests_app[2,]),
                         "_Trend effect at 25\\% GDP" = as.character(save_tests_app[3,]),
                         "_Trend effect at 75\\% GDP" = as.character(save_tests_app[4,]),
                         "_Trend effect at max GDP" = as.character(save_tests_app[5,])),
       tex = TRUE,
       digits = 3,
       digits.stats = 3,
       style.tex = style.tex("aer"),
       fitstat = ~ n + r2,
       headers = list(":_:" = list("Wave" = 3, "Year" = 3),
                      "Dependent" = c("ln(earnings gap)","ln(earnings gap)","ln(EGcvR)",
                                      "ln(earnings gap)","ln(earnings gap)","ln(EGcvR)")),
       depvar=FALSE,
       file=sprintf('%s/table_3app.tex', Tables_folder),
       replace=T)

rm(list=ls(pattern="^model*"))
rm(list=ls(pattern="^specs*"))
rm(lhyp, DATA, save_tests, vector_values, QQ, max_logGDP_DEVMEAN,
   min_logGDP_DEVMEAN,a,i,j,mean_logGDP_DEVMEAN, pvalues, clust_rich, coeff)

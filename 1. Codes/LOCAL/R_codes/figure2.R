# plot of sacked decomposition of AGIR

source("./LOCAL/R_codes/prepare_data.R")

DATA <- read.xlsx(sprintf("%s/1_All_Statistics.xlsx",Temp_folder), sheet = 't1a')
DATA %<>% dplyr::select(Country)

DATA_growth <- DATA

vec_var <- c('t1a','t2a','t3a','t31a')

for(j in vec_var){
  temp <- read.xlsx(sprintf("%s/1_All_Statistics.xlsx",Temp_folder), sheet = j)
  str <- sprintf("DATA$%s <- 100 * (temp$`55-64` - temp$`25-34`)",j)
  eval(parse(text=str))
  str <- sprintf("DATA_growth$%s_young <- 100 * temp$`25-34`",j)
  eval(parse(text=str))
  str <- sprintf("DATA_growth$%s_old <- 100 * temp$`55-64`",j)
  eval(parse(text=str))
}

DATA %<>% filter(Country!="Greece" & Country!="Total")
DATA_growth %<>% filter(Country!="Greece" & Country!="Total")

initial_gdp <- data_agir %>% filter(year==minyear) %>% dplyr::select(Country, GDP_PPP)
initial_gdp <- initial_gdp[order(-initial_gdp$GDP_PPP),]
country_order <- initial_gdp$Country

country_group <- data_agir %>% dplyr::select(Country,Country_Group) %>% distinct()

DATA %<>% mutate(t1a = ifelse(is.na(t1a),0,t1a),
                 t2a = ifelse(is.na(t2a),0,t2a),
                 t3a = ifelse(is.na(t3a),0,t3a),
                 t31a = ifelse(is.na(t31a),0,t31a))

DATA %<>% mutate(Country=factor(Country,levels=country_order))

emp_share <- DATA %>% mutate(total = t1a + t2a + t3a + t31a )
emp_share %<>% left_join(country_group,by='Country')
emp_share %<>% group_by(Country_Group) %>%
                summarise(t2a = mean(t2a),
                          t1a = mean(t1a),
                         total = mean(total)) %>%
                mutate(empshare = t2a/total,
                       wageshare = t1a/total)

DATA %<>% pivot_longer(cols=-Country, names_to = "component", values_to = "value")

DATA %<>% mutate(component = case_when(component=="t1a" ~ "Labour Earnings",
                                       component=="t2a" ~ "Employment",
                                       component=="t3a" ~ "Transfer Income",
                                       component=="t31a" ~ "Transfer Share",
                                       component=="t4a" ~ "Taxes"))
DATA %<>% mutate(component=factor(component,levels=c("Labour Earnings", "Employment", "Transfer Income","Transfer Share")))
DATA %<>% mutate(value=ifelse(is.na(value),0,value))


#### make summary statistics of the components by country group
summary_data <- DATA %>% left_join(country_group, by='Country') %>%
                group_by(Country_Group, component) %>%
                summarise(mean = mean(value,na.rm=TRUE)) %>% ungroup()
summary_data %<>% mutate(Country_Group = ifelse(Country_Group==FALSE,"Poorer","Richer")) %>%
                  pivot_wider(names_from = component, values_from = mean)
agir_summary <- data_agir_wave %>% filter(year==2004 | year==2016) %>% group_by(Country_Group, year) %>% summarise(AGIR = mean(AGIR, na.rm=TRUE)) %>% ungroup() %>%
                pivot_wider(names_from = year, values_from = AGIR, names_prefix = "AGIR_")
agir_summary %<>% mutate(Country_Group = ifelse(Country_Group==FALSE,"Poorer","Richer")) %>%
                  left_join(summary_data, by='Country_Group') %>%
                  mutate(GRD = `Labour Earnings` + `Employment` + `Transfer Income` + `Transfer Share`)
agir_summary %<>% dplyr::select(Country_Group, AGIR_2004, AGIR_2016, GRD, `Labour Earnings`, `Employment`, `Transfer Income`, `Transfer Share`)

colnames(agir_summary) <- c("Country Group", "AGIR 2004", "AGIR 2018", "GRD (\\%)", "Labour Earnings (\\%)", "Employment (\\%)", "Transfer Income (\\%)", "Transfer Share (\\%)")
a<-kable(agir_summary, "latex",
         booktabs = T,
         escape = FALSE,
         align = c('l', rep('c', nrow(DATA)-1)),
         digits=2) %>%
  kable_styling(latex_options = 'scale_down')

a <- add_header_above(a, c(" ", "", "", "", "GRD components" = 4))

writeLines(a, sprintf('%s/Table_2.tex', Tables_folder))

tx = readLines( sprintf('%s/Table_2.tex', Tables_folder))
length_tx <- length(tx)
tx <- tx[3:(length_tx-1)]
write(tx, file=sprintf('%s/Table_2.tex', Tables_folder))


################################################################################
# How much is employment component over all POSITIVE components?
country_group_data <- data_agir %>% dplyr::select(Country, Country_Group) %>% unique()

DATA1 <- DATA %>% filter(value>=0)
DATA1 %<>% left_join(country_group_data, by='Country')
DATA2 <- DATA1 %>% filter(component=="Employment") %>%
  group_by(Country_Group) %>% summarise(employment = mean(value,na.rm=TRUE)) %>% ungroup()
DATA3 <- DATA1 %>% filter(component=="Labour Earnings") %>%
  group_by(Country_Group) %>% summarise(labour = mean(value,na.rm=TRUE)) %>% ungroup()
DATA1 %<>% group_by(Country_Group) %>% summarise(total = mean(value,na.rm=TRUE)) %>% ungroup()
DATA1 %<>% left_join(DATA2, by='Country_Group') %>% mutate(ratio_emp = employment/total)
DATA1 %<>% left_join(DATA3, by='Country_Group') %>% mutate(ratio_lab = labour/total)

DATA1 <- DATA
DATA1 %<>% left_join(country_group_data, by='Country')
DATA2 <- DATA1 %>% filter(component=="Employment") %>%
  group_by(Country_Group) %>% summarise(employment = sum(value,na.rm=TRUE)) %>% ungroup()
DATA3 <- DATA1 %>% filter(component=="Labour Earnings") %>%
  group_by(Country_Group) %>% summarise(labour = sum(value,na.rm=TRUE)) %>% ungroup()
DATA1 %<>% group_by(Country_Group) %>% summarise(total = sum(value,na.rm=TRUE)) %>% ungroup()
DATA1 %<>% left_join(DATA2, by='Country_Group') %>% mutate(ratio_emp = employment/total)
DATA1 %<>% left_join(DATA3, by='Country_Group') %>% mutate(ratio_lab = labour/total)
################################################################################
#PLOT

# The palette with black:
cbbPalette <- c(
  "#000000",  # Black
  "#E69F00",  # Orange (brightness: ~150)
  "#0072B2",  # Blue (brightness: ~70)
  "#009E73",  # Bluish Green (brightness: ~100)
  "#D55E00",  # Vermilion (brightness: ~120)
  "#CC79A7",  # Pink (brightness: ~130)
  "#F0E442",  # Yellow (brightness: ~200)
  "#56B4E9"   # Sky Blue (brightness: ~160)
)

ggplot(DATA, aes(fill=component, x=Country, y=value)) +
  geom_bar(data = DATA[DATA$value>0,],width=.8, position=position_stack(reverse = TRUE), stat = "identity",color='black',linewidth=0.1)  +
  geom_bar(data = DATA[DATA$value<0,],width=.8, position=position_stack(reverse = TRUE), stat = "identity",color='black',linewidth=0.1) +
  ylim(-4.3,4) +
  ylab("Percentage Points")+
  xlab("") +
  theme_minimal() +
  scale_x_discrete(guide = guide_axis(angle = 45)) +
  theme(panel.border = element_rect(colour = "black", fill=NA, linewidth=0.2),
        plot.margin=grid::unit(c(0,1,0,1), "mm"),
        legend.position="top",
        legend.title=element_blank(),
        legend.key.size = unit(0.7,"line")) +
  scale_fill_manual(values = cbbPalette, drop = FALSE, guide = guide_legend(reverse = FALSE))  +
  scale_y_continuous(breaks=seq(-4, 4, 2))

ggsave(file.path(Figures_folder, "Figure_2.pdf"), width = 6.3, height = 3, units="in", dpi = 300)

################################################################################
# GROWTH RATE PLOTS

DATA_growth %<>% mutate(t1a_young = ifelse(is.na(t1a_young),0,t1a_young),
                        t2a_young = ifelse(is.na(t2a_young),0,t2a_young),
                        t3a_young = ifelse(is.na(t3a_young),0,t3a_young),
                        t31a_young = ifelse(is.na(t31a_young),0,t31a_young))

DATA_growth %<>% mutate(t1a_old = ifelse(is.na(t1a_old),0,t1a_old),
                        t2a_old = ifelse(is.na(t2a_old),0,t2a_old),
                        t3a_old = ifelse(is.na(t3a_old),0,t3a_old),
                        t31a_old = ifelse(is.na(t31a_old),0,t31a_old))

DATA_growth %<>% pivot_longer(cols=starts_with("t"), names_pattern = "(.*)_(.*)", values_to = "value", names_to = c('component','Age'))


DATA_growth %<>% mutate(Country=factor(Country,levels=country_order))
DATA_growth %<>% mutate(Age=factor(Age,levels=c('young','old')))

ggplot(DATA_growth %>% filter(component=="t1a"), aes(x=Country, y=value, group=Age, fill=Age))+
  geom_bar(position="dodge", width=.8, stat = "identity",color='black',linewidth=0.1) +
  ylim(-3,13) +
  ylab("Percentage Points")+
  xlab("") +
  theme_minimal() +
  scale_x_discrete(guide = guide_axis(angle = 45)) +
  theme(panel.border = element_rect(colour = "black", fill=NA, linewidth=0.2),
        plot.margin=grid::unit(c(0,1,0,1), "mm"),
        legend.position="top",
        legend.title=element_blank(),
        legend.key.size = unit(0.7,"line")) +
  scale_fill_manual(values = c("#E69F00", "#0072B2"), drop = FALSE, guide = guide_legend(reverse = FALSE),
                    labels=c("Young",  "Old"))

ggsave(file.path(Figures_folder, "Figure_3_income_individuals.pdf"), width = 6.3, height = 3, units="in", dpi = 300)

ggplot(DATA_growth %>% filter(component=="t2a"), aes(x=Country, y=value, group=Age, fill=Age))+
  geom_bar(position="dodge", width=.8, stat = "identity",color='black',linewidth=0.1) +
  ylim(-2,3.5) +
  ylab("Percentage Points")+
  xlab("") +
  theme_minimal() +
  scale_x_discrete(guide = guide_axis(angle = 45)) +
  theme(panel.border = element_rect(colour = "black", fill=NA, linewidth=0.2),
        plot.margin=grid::unit(c(0,1,0,1), "mm"),
        legend.position="top",
        legend.title=element_blank(),
        legend.key.size = unit(0.7,"line")) +
  scale_fill_manual(values = c("#E69F00", "#0072B2"), drop = FALSE, guide = guide_legend(reverse = FALSE),
                    labels=c("Young",  "Old"))

ggsave(file.path(Figures_folder, "Figure_3_employment_individuals.pdf"), width = 6.3, height = 3, units="in", dpi = 300)

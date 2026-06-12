# plot of sacked decomposition of AGIR

source("./LOCAL/R_codes/prepare_data.R")

DATA <- read.xlsx(sprintf("%s/1_All_Statistics_60yo.xlsx",Temp_folder), sheet = 't1a')
DATA %<>% dplyr::select(Country)

DATA_growth <- DATA

vec_var <- c('t1a','t2a','t3a','t31a')

for(j in vec_var){
  temp <- read.xlsx(sprintf("%s/1_All_Statistics_60yo.xlsx",Temp_folder), sheet = j)
  str <- sprintf("DATA$%s <- 100 * (temp$`55-59` - temp$`25-34`)",j)
  eval(parse(text=str))
  str <- sprintf("DATA_growth$%s_young <- 100 * temp$`25-34`",j)
  eval(parse(text=str))
  str <- sprintf("DATA_growth$%s_old <- 100 * temp$`55-59`",j)
  eval(parse(text=str))
}

DATA %<>% filter(Country!="Greece" & Country!="Total")
DATA_growth %<>% filter(Country!="Greece"& Country!="Total")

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

################################################################################
#PLOT

# The palette with black:
cbbPalette <- c("#000000", "#E69F00", "#56B4E9", "#009E73", "#F0E442", "#0072B2", "#D55E00")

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

ggsave(file.path(Figures_folder, "Figure_3_60yo.pdf"), width = 6.3, height = 3, units="in", dpi = 300)

################################################################################

DATA2 <- read.xlsx(sprintf("%s/1_All_Statistics.xlsx",Temp_folder), sheet = 't1a')
DATA2 %<>% dplyr::select(Country)
vec_var <- c('t1a','t2a','t3a','t31a')

for(j in vec_var){
  temp <- read.xlsx(sprintf("%s/1_All_Statistics.xlsx",Temp_folder), sheet = j)
  str <- sprintf("DATA2$%s <- 100 * (temp$`55-64` - temp$`25-34`)",j)
  eval(parse(text=str))
}

DATA2 %<>% filter(Country!="Greece")

DATA2 %<>% mutate(t1a = ifelse(is.na(t1a),0,t1a),
                 t2a = ifelse(is.na(t2a),0,t2a),
                 t3a = ifelse(is.na(t3a),0,t3a),
                 t31a = ifelse(is.na(t31a),0,t31a))

DATA2 %<>% mutate(Country=factor(Country,levels=country_order))

DATA2 %<>% pivot_longer(cols=-Country, names_to = "component", values_to = "value")

DATA2 %<>% mutate(component = case_when(component=="t1a" ~ "Labour Earnings",
                                       component=="t2a" ~ "Employment",
                                       component=="t3a" ~ "Transfer Income",
                                       component=="t31a" ~ "Transfer Share",
                                       component=="t4a" ~ "Taxes"))
DATA2 %<>% mutate(component=factor(component,levels=c("Labour Earnings", "Employment", "Transfer Income","Transfer Share")))
DATA2 %<>% mutate(value=ifelse(is.na(value),0,value))


DATA2 %<>% mutate(`Old Definition` = "Baseline")
DATA %<>% mutate(`Old Definition` = "50-59 y.o.")

DATA %<>% rbind(DATA2)

DATA1 <- DATA %>% left_join(country_group, by='Country') %>%
  group_by(Country_Group, `Old Definition`, component) %>%
  summarise(value = mean(value, na.rm=TRUE)) %>% ungroup() %>%
  pivot_wider(names_from = component, values_from = value) %>%
  mutate(Country_Group = ifelse(Country_Group==TRUE,"Richer","Poorer")) %>%
  mutate(Total = `Labour Earnings` + Employment + `Transfer Income` + `Transfer Share`)

colnames(DATA1) <- c("Country Group", "Old Definition", "Labour Earnings","Employment","Transfer Income","Transfer Share","Total")

a<-kable(DATA1, "latex",
         booktabs = T,
         escape = FALSE,
         digits=3,
         align = c('l','l', rep('c', ncol(DATA1)-2))) %>%
  add_header_above(c(' '=2,'GRD contribution (percentage points)'=5)) %>%
  kable_styling(latex_options = 'scale_down')

writeLines(a, sprintf('%s/table_60yo.tex', Tables_folder))

tx = readLines( sprintf('%s/table_60yo.tex', Tables_folder))
length_tx <- length(tx)
tx <- tx[3:(length_tx-1)]
write(tx, file=sprintf('%s/table_60yo.tex', Tables_folder))

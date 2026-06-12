# plot of sacked decomposition of AGIR

source("./LOCAL/R_codes/prepare_data.R")

DATA <- read.xlsx(sprintf("%s/1_All_Statistics_hours.xlsx",Temp_folder), sheet = 't1b')
DATA %<>% dplyr::select(Country)

DATA_growth <- DATA

vec_var <- c('t1a','t1b','t1c','t2a','t3a','t31a')

for(j in vec_var){
  temp <- read.xlsx(sprintf("%s/1_All_Statistics_hours.xlsx",Temp_folder), sheet = j)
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
                 t1b = ifelse(is.na(t1b),NA,t1b),
                 t1c = ifelse(is.na(t1c),NA,t1c),
                 t2a = ifelse(is.na(t2a),0,t2a),
                 t3a = ifelse(is.na(t3a),0,t3a),
                 t31a = ifelse(is.na(t31a),0,t31a))

DATA %<>% mutate(t1a = ifelse(is.na(t1b),NA,t1a),
                 t2a = ifelse(is.na(t1b),NA,t2a),
                 t3a = ifelse(is.na(t1b),NA,t3a),
                 t31a = ifelse(is.na(t1b),NA,t31a))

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

DATA %<>% filter(component!="t1a")

DATA %<>% mutate(component = case_when(component=="t1b" ~ "Hourly Earnings",
                                       component=="t1c" ~ "Hours",
                                       component=="t2a" ~ "Employment",
                                       component=="t3a" ~ "Transfer Income",
                                       component=="t31a" ~ "Transfer Share",
                                       component=="t4a" ~ "Taxes"))
DATA %<>% mutate(component=factor(component,levels=c("Hourly Earnings","Hours", "Employment", "Transfer Income","Transfer Share")))
DATA %<>% mutate(value=ifelse(is.na(value),0,value))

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

ggsave(file.path(Figures_folder, "Figure_3_hours.pdf"), width = 6.3, height = 3, units="in", dpi = 300) 

################################################################################

DATA1 <- DATA %>% left_join(country_group, by='Country') %>% 
          group_by(Country_Group, component) %>%
          summarise(value = mean(value, na.rm=TRUE)) %>% ungroup() %>%
        pivot_wider(names_from = component, values_from = value) %>%
        mutate(Country_Group = ifelse(Country_Group==TRUE,"Richer","Poorer"))

colnames(DATA1) <- c("Country Group", "Hourly Earnings","Hours","Employment","Transfer Income","Transfer Share")

a<-kable(DATA1, "latex", 
         booktabs = T, 
         escape = FALSE, 
         digits=3,
         align = c('l', rep('c', ncol(DATA1)-1))) %>%
  add_header_above(c(' '=1,'GRD contribution (percentage points)'=5)) %>% 
  kable_styling(latex_options = 'scale_down')

writeLines(a, sprintf('%s/table_hours.tex', Tables_folder))

tx = readLines( sprintf('%s/table_hours.tex', Tables_folder))
length_tx <- length(tx)
tx <- tx[3:(length_tx-1)]
write(tx, file=sprintf('%s/table_hours.tex', Tables_folder))
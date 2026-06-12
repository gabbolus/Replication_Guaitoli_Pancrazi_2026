# plot of sacked decomposition of AGIR

source("./LOCAL/R_codes/prepare_data.R")

DATA <- read.xlsx(sprintf("%s/LISSY_07_grd_pension_minimum_age.xlsx",Temp_folder), sheet = 't1a')
DATA %<>% dplyr::select(Country)

vec_var <- c('t1a','t2a','t3a','t31a')

for(j in vec_var){
  temp <- read.xlsx(sprintf("%s/LISSY_07_grd_pension_minimum_age.xlsx",Temp_folder), sheet = j)
  str <- sprintf("DATA$%s <- 100 * (temp$`55-64` - temp$`25-34`)",j)
  eval(parse(text=str))
}

DATA %<>% filter(Country!="Greece" & Country!="Total" & is.na(Country)==FALSE)

initial_gdp <- data_agir %>% filter(year==minyear) %>% dplyr::select(Country, GDP_PPP)
initial_gdp <- initial_gdp[order(-initial_gdp$GDP_PPP),]
country_order <- initial_gdp$Country

country_group <- data_agir %>% dplyr::select(Country,Country_Group) %>% distinct()

# drop countries for which all components are NA
DATA %<>% filter(if_all(all_of(vec_var), ~ !is.na(.)))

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

DATA %<>% mutate(Country=factor(Country,levels=country_order))
DATA %<>% mutate(compzeros = 0)
DATA %<>% pivot_longer(cols=-Country, names_to = "component", values_to = "value")

DATA %<>% mutate(component = case_when(component=="t1a" ~ "Labour Earnings",
                                       component=="t2a" ~ "Employment",
                                       component=="t3a" ~ "Transfer Income",
                                       component=="t31a" ~ "Transfer Share",
                                       component=="t4a" ~ "Taxes"))
DATA %<>% mutate(component=factor(component,levels=c("Labour Earnings", "Employment", "Transfer Income","Transfer Share")))
DATA %<>% mutate(value=ifelse(is.na(value),0,value))

# The palette with black:
cbbPalette <- c("#000000", "#E69F00", "#56B4E9", "#009E73", "#F0E442", "#0072B2", "#D55E00", "#CC79A7")

ggplot(DATA, aes(fill=component, x=Country, y=value)) +
  geom_bar(data = DATA[DATA$value==0,], aes(x=Country, y=value, fill=NA), stat = "identity", show.legend = FALSE) +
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

ggsave(file.path(Figures_folder, "Figure_3_pension_minimum_age.pdf"), width = 6.3, height = 3, units="in", dpi = 300)

################################################################################
# PREPARE "NORMAL" DATA AND SCATTER

DATA1 <- DATA %>% filter(component=="Employment") %>% rename(filtered_sample = value) %>% dplyr::select(-component)
DATA_pension_summary <- DATA

DATA <- read.xlsx(sprintf("%s/1_All_Statistics.xlsx",Temp_folder), sheet = 't1a')
DATA %<>% dplyr::select(Country)

vec_var <- c('t1a','t2a','t3a','t31a')

for(j in vec_var){
  temp <- read.xlsx(sprintf("%s/1_All_Statistics.xlsx",Temp_folder), sheet = j)
  str <- sprintf("DATA$%s <- 100 * (temp$`55-64` - temp$`25-34`)",j)
  eval(parse(text=str))
}

DATA %<>% filter(Country!="Greece" & Country!="Total" & is.na(Country)==FALSE)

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

DATA2 <- DATA %>% filter(component=="Employment") %>% rename(full_sample = value) %>% dplyr::select(-component)

DATA1 %<>% left_join(DATA2, by=c('Country'))

DATA1 %<>% left_join(country_group, by='Country')
DATA1 %<>% mutate(Country_Group = ifelse(Country_Group==FALSE,"Poorer","Richer"))

# set the countries with retirement age below 55 to NA
DATA1 %<>% mutate(filtered_sample = ifelse(Country %in% c("Italy","Australia","Romania","Serbia","Brazil","Paraguay","Peru"), NA, filtered_sample))

ggplot(DATA1, aes(x=full_sample, y=filtered_sample, fill=Country_Group, group=Country_Group)) +
  geom_point(size=3, color="black",pch=21,alpha=0.8) +
  geom_hline(yintercept = 0,linewidth=0.5)  +
  geom_vline(xintercept = 0,linewidth=0.5)  +
  geom_abline(intercept = 0, slope = 1, size = 0.5, linetype = "dashed") +
  ylim(-2,4.5)+
  xlim(-2,4.5)+
  ylab("Below retirement age (pp.)")+
  xlab("All individuals (Percentage Points)") +
  theme_minimal() +
  scale_fill_manual(values=c("red", "darkblue")) +
  theme(panel.border = element_rect(colour = "black", fill=NA, linewidth=0.2),
        plot.margin=grid::unit(c(0,1,0,1), "mm"),
        legend.title = element_blank(),
        aspect.ratio = 1,
        legend.position = c(0.8,0.1))

ggsave(file.path(Figures_folder, "Figure_scatter_pensionage.pdf"), width = 3, height = 3, units="in", dpi = 300)

DATA_pension_summary <- DATA1 %>% group_by(Country_Group) %>% summarise(below_retirement = mean(filtered_sample, na.rm=TRUE)) %>% ungroup()

# mean
mean_em <- mean(DATA1$filtered_sample)
mean_em1 <- mean(DATA1$full_sample)

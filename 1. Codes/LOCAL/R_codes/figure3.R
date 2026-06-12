#' FIGURE 4: scatterplot of the relationship between labour income and
#' employment to GDP

source("./LOCAL/R_codes/prepare_data.R")

DATA <- read.xlsx(sprintf("%s/1_All_Statistics.xlsx",Temp_folder), sheet = 't1a')
DATA %<>% dplyr::select(Country)

vec_var <- c("t1a","t2a")

for(j in vec_var){
  temp <- read.xlsx(sprintf("%s/1_All_Statistics.xlsx",Temp_folder), sheet = j)

  str <- sprintf("DATA$%s <- 100 * (temp$`55-64` - temp$`25-34`)",j)
  eval(parse(text=str))
}

DATA %<>% filter(Country!="Greece"  & Country!="Total")

initial_gdp <- data_agir %>% filter(year==minyear) %>% dplyr::select(Country, GDP_PPP)
initial_gdp <- initial_gdp[order(-initial_gdp$GDP_PPP),]
country_order <- initial_gdp$Country

DATA %<>% mutate(Country=factor(Country,levels=country_order))

DATA %<>% pivot_longer(cols=-Country, names_to = "component", values_to = "value")

DATA %<>% mutate(component = case_when(component=="t1a" ~ "Labour Earnings",
                                       component=="t2a" ~ "Employment"))
DATA %<>% mutate(component=factor(component,levels=c("Labour Earnings", "Employment")))
DATA %<>% mutate(value=ifelse(is.na(value),0,value))

DATA_gdp <- data_agir %>% filter(year==minyear) %>% dplyr::select(Country, GDP_PPP)
DATA_growth <- data_agir %>%
                filter(year==minyear | year==maxyear) %>%
                mutate(year_diff = maxyear-minyear,
                       year=ifelse(year==minyear,0,1)) %>%
                dplyr::select(Country, year, year_diff, GDP) %>%
              pivot_wider(values_from=GDP, names_from = year, names_prefix = "GDP_") %>%
              mutate(GDP_growth = (GDP_1/GDP_0)^(1/year_diff) -1) %>%
              dplyr::select(Country, GDP_growth)

DATA %<>% left_join(DATA_gdp, by='Country')
DATA %<>% left_join(DATA_growth, by='Country')

DATA %<>% mutate(logGDP_PPP = log(GDP_PPP))

################################################################################

# graph of labour earnings

# calculate correlation coefficients
corr_1 <- DATA %>% filter(component=="Labour Earnings") %>%
          dplyr::select(-Country,-component,-GDP_PPP,-GDP_growth) %>%
          corr.test()
corr_2 <- DATA %>% filter(component=="Labour Earnings") %>%
  dplyr::select(-Country,-component,-GDP_PPP,-GDP_growth) %>%
  corr.test(method = "spearman")

corr1_label <- sprintf("pval. %s", ifelse(corr_1$p.adj >= 0.001,sprintf("= %0.3f", corr_1$p.adj), "< 0.001"))
corr2_label <- sprintf("pval. %s", ifelse(corr_2$p.adj >= 0.001,sprintf("= %0.3f", corr_2$p.adj), "< 0.001"))

ggplot(filter(DATA,component=="Labour Earnings"), aes(x=logGDP_PPP, y=value)) +
  geom_point(size=3, fill=rgb(0, 0.4470, 0.7410), color="black",pch=21,alpha=0.8) +
  geom_hline(yintercept = 0,linewidth=0.5)  +
  geom_smooth(aes(x=logGDP_PPP, y=value, color="Line of Best Fit"), method='lm', formula= y~x, se = FALSE) +
  ylim(-4,4) +
  ylab("Percentage Points")+
  xlab("log of GDP (2017 dollars, PPP)") +
  theme_minimal() +
  theme(panel.border = element_rect(colour = "black", fill=NA, linewidth=0.2),
        plot.margin=grid::unit(c(0,1,0,1), "mm"),
        legend.position = 'inside',
        legend.justification = c("left", "top"),
        legend.box.just = "right",
        legend.margin = margin(3, 3, 3, 3),
        legend.box.background = element_rect(fill = "white", color = "black"),
        aspect.ratio = 1) +
  annotate("rect", xmin = 9.9, xmax = 11.1, ymin = -2.75, ymax = -1.25, fill='white',color='black') +
  annotate("text", label = sprintf("Pearson corr. = %0.2f \nSpearman corr. = %0.2f",
                                   corr_1$r[1,2], corr_2$r[1,2]),
           x=10.5, y=-2, size =2.9) +
  scale_color_manual(name=NULL,values=c("Line of Best Fit" = 'black'))


ggsave(file.path(Figures_folder, "Figure_3b.pdf"), width = 3, height = 3, units="in", dpi = 300)

################################################################################

# graph of employment

corr_1 <- DATA %>% filter(component=="Employment") %>%
  dplyr::select(-Country,-component,-GDP_PPP,-GDP_growth) %>%
  corr.test()
corr_2 <- DATA %>% filter(component=="Employment") %>%
  dplyr::select(-Country,-component,-GDP_PPP,-GDP_growth) %>%
  corr.test(method = "spearman")

corr1_label <- sprintf("pval. %s", ifelse(corr_1$p.adj >= 0.001,sprintf("= %0.3f", corr_1$p.adj), "< 0.001"))
corr2_label <- sprintf("pval. %s", ifelse(corr_2$p.adj >= 0.001,sprintf("= %0.3f", corr_2$p.adj), "< 0.001"))

ggplot(filter(DATA,component=="Employment"), aes(x=logGDP_PPP, y=value)) +
  geom_point(size=3, fill=rgb(0, 0.4470, 0.7410), color="black",pch=21,alpha=0.8) +
  geom_hline(yintercept = 0,linewidth=0.5)  +
  geom_smooth(aes(x=logGDP_PPP, y=value, color="Line of Best Fit"), method='lm', formula= y~x, se = FALSE) +
  ylim(-4,4) +
  ylab("Percentage Points")+
  xlab("log of GDP (2017 dollars, PPP)") +
  theme_minimal() +
  theme(panel.border = element_rect(colour = "black", fill=NA, linewidth=0.2),
        plot.margin=grid::unit(c(0,1,0,1), "mm"),
        legend.position = 'inside',
        legend.justification = c("left", "top"),
        legend.box.just = "right",
        legend.margin = margin(3, 3, 3, 3),
        legend.background = element_blank(),
        legend.box.background = element_rect(fill = "white", color = "black"),
        aspect.ratio = 1) +
  annotate("rect", xmin = 9.9, xmax = 11.1, ymin = -2.75, ymax = -1.25, fill='white',color='black') +
  annotate("text", label = sprintf("Pearson corr. = %0.2f \nSpearman corr. = %0.2f",
                                   corr_1$r[1,2], corr_2$r[1,2]),
           x=10.5, y=-2, size =2.9) +
  scale_color_manual(name=NULL,values=c("Line of Best Fit" = 'black'))

ggsave(file.path(Figures_folder, "Figure_3a.pdf"), width = 3, height = 3, units="in", dpi = 300)

################################################################################
######### Against growth rates
################################################################################

# graph of labour earnings

# calculate correlation coefficients
corr_1 <- DATA %>% filter(component=="Labour Earnings") %>%
  dplyr::select(-Country,-component,-GDP_PPP,-logGDP_PPP) %>%
  corr.test()
corr_2 <- DATA %>% filter(component=="Labour Earnings") %>%
  dplyr::select(-Country,-component,-GDP_PPP,-logGDP_PPP) %>%
  corr.test(method = "spearman")

corr1_label <- sprintf("pval. %s", ifelse(corr_1$p.adj >= 0.001,sprintf("= %0.3f", corr_1$p.adj), "< 0.001"))
corr2_label <- sprintf("pval. %s", ifelse(corr_2$p.adj >= 0.001,sprintf("= %0.3f", corr_2$p.adj), "< 0.001"))

ggplot(filter(DATA,component=="Labour Earnings"), aes(x=GDP_growth*100, y=value)) +
  geom_point(size=3, fill=rgb(0, 0.4470, 0.7410), color="black",pch=21,alpha=0.8) +
  geom_hline(yintercept = 0,linewidth=0.5)  +
  geom_smooth(aes(x=GDP_growth*100, y=value, color="Line of Best Fit"), method='lm', formula= y~x, se = FALSE) +
  ylim(-4,4) +
  ylab("Percentage Points")+
  xlab("Per Capita GDP growth, annualised") +
  theme_minimal() +
  theme(panel.border = element_rect(colour = "black", fill=NA, linewidth=0.2),
        plot.margin=grid::unit(c(0,1,0,1), "mm"),
        legend.position = 'inside',
        legend.justification = c("left", "top"),
        legend.box.just = "right",
        legend.margin = margin(3, 3, 3, 3),
        legend.box.background = element_rect(fill = "white", color = "black"),
        aspect.ratio = 1) +
  annotate("rect", xmin = 1.7, xmax = 4.3, ymin = 2.6, ymax = 3.9, fill='white',color='black') +
  annotate("text", label = sprintf("Pearson corr. = %0.2f \nSpearman corr. = %0.2f",
                                   corr_1$r[1,2], corr_2$r[1,2]),
           x=3, y=3.25, size =2.9) +
  scale_color_manual(name=NULL,values=c("Line of Best Fit" = 'black'))


ggsave(file.path(Figures_folder, "Figure_4_1app.pdf"), width = 3, height = 3, units="in", dpi = 300)

################################################################################

# graph of employment

corr_1 <- DATA %>% filter(component=="Employment") %>%
  dplyr::select(-Country,-component,-GDP_PPP,-logGDP_PPP) %>%
  corr.test()
corr_2 <- DATA %>% filter(component=="Employment") %>%
  dplyr::select(-Country,-component,-GDP_PPP,-logGDP_PPP) %>%
  corr.test(method = "spearman")

corr1_label <- sprintf("pval. %s", ifelse(corr_1$p.adj >= 0.001,sprintf("= %0.3f", corr_1$p.adj), "< 0.001"))
corr2_label <- sprintf("pval. %s", ifelse(corr_2$p.adj >= 0.001,sprintf("= %0.3f", corr_2$p.adj), "< 0.001"))

ggplot(filter(DATA,component=="Employment"), aes(x=GDP_growth*100, y=value)) +
  geom_point(size=3, fill=rgb(0, 0.4470, 0.7410), color="black",pch=21,alpha=0.8) +
  geom_hline(yintercept = 0,linewidth=0.5)  +
  geom_smooth(aes(x=GDP_growth*100, y=value, color="Line of Best Fit"), method='lm', formula= y~x, se = FALSE) +
  ylim(-4,4) +
  ylab("Percentage Points")+
  xlab("Per Capita GDP growth, annualised") +
  theme_minimal() +
  theme(panel.border = element_rect(colour = "black", fill=NA, linewidth=0.2),
        plot.margin=grid::unit(c(0,1,0,1), "mm"),
        legend.position = 'inside',
        legend.justification = c("left", "top"),
        legend.box.just = "right",
        legend.margin = margin(3, 3, 3, 3),
        legend.background = element_blank(),
        legend.box.background = element_rect(fill = "white", color = "black"),
        aspect.ratio = 1) +
  annotate("rect", xmin = 1.7, xmax = 4.3, ymin = 2.6, ymax = 3.9, fill='white',color='black') +
  annotate("text", label = sprintf("Pearson corr. = %0.2f \nSpearman corr. = %0.2f",
                                   corr_1$r[1,2], corr_2$r[1,2]),
           x=3, y=3.25, size =2.9) +
  scale_color_manual(name=NULL,values=c("Line of Best Fit" = 'black'))

ggsave(file.path(Figures_folder, "Figure_4_2app.pdf"), width = 3, height = 3, units="in", dpi = 300)

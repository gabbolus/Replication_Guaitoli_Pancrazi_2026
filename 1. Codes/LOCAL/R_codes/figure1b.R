# Creates figure1 of the paper

source("./LOCAL/R_codes/prepare_data_wage.R")

data_wage_gap %<>% filter(Country != "Greece")

# year version
data_figure1_year <- data_wage_gap

#impute missing

#to get N of obsevations with AGIR
data_figure1_year %<>% mutate(ones=ifelse(is.na(wage_gap),0,1))

#summarise by group
data_figure1_year %<>% group_by(Country_Group, year) %>%
                      summarise(agir = mean(wage_gap, na.rm=TRUE),
                                SD_agir = sqrt(var(wage_gap, na.rm=TRUE)/(sum(ones)-1))/sqrt(sum(ones)),
                                SE_agir = sqrt(sum(SE_wage_gap^2, na.rm=TRUE)/(sum(ones)^2)) ) %>% ungroup()
data_figure1_year %<>% mutate(Country_Group = ifelse(Country_Group==FALSE,"Poorer","Richer"))


  ggplot(data_figure1_year, aes(year, agir, fill = Country_Group))+
  geom_ribbon(aes(ymin = agir - 1.96*SE_agir,
                  ymax = agir + 1.96*SE_agir,
                  group=Country_Group,
                  fill=Country_Group),
              alpha= 0.3)+
  geom_line(aes(linetype = Country_Group,
                color=Country_Group),
            linewidth=1.4)+
  geom_point(aes(shape=Country_Group),
             stroke=3,
             colour="black",
             fill="white")+
  geom_point(aes(shape=Country_Group, colour = Country_Group), size = 3)+
  geom_point(colour = "grey90", size = 1.5)+
  ylim(0.9,1.4) +
  ylab("Age-Earnings gap")+
  scale_color_manual(values=c("red", "darkblue"))+
  theme_minimal()+
  theme(legend.title = element_blank())+
  theme(legend.position = c(0.8,0.55))+
  theme(text=element_text(size=13))+
  grids(axis = "xy",color = "grey92", size =0.5, linetype = "dashed")
ggsave(file.path(Figures_folder, "Figure19_years.pdf"), width = 4, height = 4, units="in", dpi = 300)

################################################################################
#wave version
data_figure1_wave <- data_wage_gap

#to get N of obsevations with AGIR
data_figure1_wave %<>% mutate(ones=ifelse(is.na(wage_gap),0,1))

#summarise by group
data_figure1_wave %<>% group_by(Country, wave) %>%
  summarise(AGIR = mean(wage_gap, na.rm=TRUE),
            Country_Group = max(Country_Group),
            SE_agir = sqrt(sum(SE_wage_gap^2, na.rm=TRUE)/(sum(ones)^2)) ) %>% ungroup()
data_figure1_wave %<>% mutate(Country_Group = ifelse(Country_Group==0,"Poorer","Richer"))
data_figure1_wave %<>% mutate(ones=1) %>% group_by(Country_Group, wave) %>%
            summarise(agir = mean(AGIR, na.rm=TRUE),
                      SD_agir = sqrt(var(AGIR, na.rm=TRUE)/(sum(ones)-1))/sqrt(sum(ones)),
                      SE_agir = sqrt(sum(SE_agir^2, na.rm=TRUE)/(sum(ones)^2)) ) %>% ungroup()

data_figure1_wave %<>% mutate(wave = (wave-1)*3+2004)

  ggplot(data_figure1_wave, aes(wave, agir, fill = Country_Group))+
  geom_ribbon(aes(ymin = agir - 1.96*SE_agir,
                  ymax = agir + 1.96*SE_agir,
                  group=Country_Group,
                  fill=Country_Group),
              alpha= 0.3)+
  geom_line(aes(linetype = Country_Group,
                color=Country_Group),
            linewidth=1.4)+
  geom_point(aes(shape=Country_Group),
             stroke=3,
             colour="black",
             fill="white")+
  geom_point(aes(shape=Country_Group, colour = Country_Group), size = 3)+
  geom_point(colour = "grey90", size = 1.5)+
  ylab("Age-earnings gap")+
  ylim(0.9,1.4) +
  scale_color_manual(values=c("red", "darkblue"))+
  theme_minimal()+
  theme(legend.title = element_blank())+
  theme(legend.position = c(0.8,0.55))+
  theme(text=element_text(size=13))+
  grids(axis = "xy",color = "grey92", size =0.5, linetype = "dashed")
ggsave(file.path(Figures_folder, "Figure_1b.pdf"), width = 4, height = 4, units="in", dpi = 300)

rm(data_figure1_wave, data_figure1_year, maxminyear)

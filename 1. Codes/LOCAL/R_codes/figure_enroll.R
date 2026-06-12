
source("./LOCAL/R_codes/prepare_data.R")

DATA <- read.xlsx(sprintf("%s/1_All_Statistics.xlsx",Temp_folder), sheet = 'only_enroll_diff')
DATA %<>% dplyr::select(Country)

DATA_growth <- DATA

vec_var <- c('only_enroll_diff','emp_diff')

for(j in vec_var){
  temp <- read.xlsx(sprintf("%s/1_All_Statistics.xlsx",Temp_folder), sheet = j)
  str <- sprintf("DATA$%s <- (temp$`55-64` - temp$`25-34`)",j)
  eval(parse(text=str))
  str <- sprintf("DATA_growth$%s_young <- temp$`25-34`",j)
  eval(parse(text=str))
  str <- sprintf("DATA_growth$%s_old <- temp$`55-64`",j)
  eval(parse(text=str))
}

# replace NAs where it is clear that there are no old only enrolled
DATA_growth %<>% mutate(only_enroll_diff_old = ifelse(is.na(only_enroll_diff_old) & !is.na(only_enroll_diff_young), 0, only_enroll_diff_old ))

DATA_growth %<>% filter(Country!="Greece" & Country!="Total")

DATA_growth %<>% mutate(emp_diff_plus_educ_young = emp_diff_young + only_enroll_diff_young,
                        emp_diff_plus_educ_old = emp_diff_old + only_enroll_diff_old)

DATA_growth %<>% filter(is.na(only_enroll_diff_young)==FALSE)

DATA_growth %<>% pivot_longer(cols = !Country, names_to = 'category', values_to = 'growth')

initial_gdp <- data_agir %>% filter(year==minyear) %>% dplyr::select(Country, GDP_PPP)
initial_gdp <- initial_gdp[order(-initial_gdp$GDP_PPP),]
country_order <- initial_gdp$Country





# Define the desired order of categories
desired_order <- c(
  "emp_diff_old",
  "emp_diff_plus_educ_old",
  "only_enroll_diff_old",
  "emp_diff_young",
  "emp_diff_plus_educ_young",
  "only_enroll_diff_young"
)

# Convert 'category' to a factor with the desired order
DATA_growth <- DATA_growth %>%
  mutate(category = factor(category, levels = desired_order))
DATA_growth %<>% mutate(Country=factor(Country,levels=country_order))

ggplot(
  DATA_growth %>%
    filter(category %in% c('emp_diff_old', 'only_enroll_diff_old', 'emp_diff_plus_educ_old')),
  aes(x = Country, y = growth, fill = category)
) +
  geom_bar(
    stat = "identity",
    position = position_dodge(width = 0.8),
    color = 'black',
    linewidth = 0.1
  ) +
  scale_fill_manual(
    name = NULL,  # Removes the legend title
    values = c(
      'emp_diff_old' = rgb(0, 0.4470, 0.7410),
      'only_enroll_diff_old' = rgb(0.8500, 0.3250, 0.0980),
      'emp_diff_plus_educ_old' = rgb(0.4430, 0.6200, 0.8100)
    ),
    labels = c(
      "emp_diff_old" = "Employment Change",
      "emp_diff_plus_educ_old" = "Employment + Education Change",
      "only_enroll_diff_old" = "Education Enrollment Change"
    )
  ) +
  ylim(-1, 2.5) +
  ylab("Percentage Points") +
  xlab("") +
  theme_minimal() +
  scale_x_discrete(guide = guide_axis(angle = 45)) +
  theme(
    panel.border = element_rect(colour = "black", fill = NA, linewidth = 0.2),
    plot.margin = grid::unit(c(0, 1, 0, 1), "mm"),
    legend.position = "bottom"
  )

ggsave(file.path(Figures_folder, "Figure_enroll_old.pdf"), width = 6.3, height = 3, units="in", dpi = 300) 


ggplot(
  DATA_growth %>%
    filter(category %in% c('emp_diff_young', 'only_enroll_diff_young', 'emp_diff_plus_educ_young')),
  aes(x = Country, y = growth, fill = category)
) +
  geom_bar(
    stat = "identity",
    position = position_dodge(width = 0.8),
    color = 'black',
    linewidth = 0.1
  ) +
  scale_fill_manual(
    name = NULL,  # Removes the legend title
    values = c(
      'emp_diff_young' = rgb(0, 0.4470, 0.7410),
      'only_enroll_diff_young' = rgb(0.8500, 0.3250, 0.0980),
      'emp_diff_plus_educ_young' = rgb(0.4430, 0.6200, 0.8100)
    ),
    labels = c(
      "emp_diff_young" = "Employment Change",
      "emp_diff_plus_educ_young" = "Employment + Education Change",
      "only_enroll_diff_young" = "Education Enrollment Change"
    )
  ) +
  ylim(-1, 2.5) +
  ylab("Percentage Points") +
  xlab("") +
  theme_minimal() +
  scale_x_discrete(guide = guide_axis(angle = 45)) +
  theme(
    panel.border = element_rect(colour = "black", fill = NA, linewidth = 0.2),
    plot.margin = grid::unit(c(0, 1, 0, 1), "mm"),
    legend.position = "bottom"
  )


ggsave(file.path(Figures_folder, "Figure_enroll_young.pdf"), width = 6.3, height = 3, units="in", dpi = 300) 

rm(list=ls())
library(tidyverse)

devtools::load_all("D:/06 Coding Projects/01 R/graphdesignR")
graphdesignR(penguins) 

setwd("D:/01 Uni/01 Bachelor/Bachelor Sicherung - Laptop/Bachelorarbeit/05 Finale Daten")
data = read_dta("./Datasets/GLES 2021.dta")
p = graphdesignR(data)        

save(p, file = "p.png")

p <- ggplot(penguins, aes(bill_len, bill_dep, colour = species)) +
  geom_point(size = 3, alpha = 0.6) +
  labs(title = "Penguins") +
  theme_bw(base_size = 13) + theme(legend.position = "bottom")
graphdesignR(p)



# =========== #
# Test mit BA #
# =========== #

setwd("D:/01 Uni/01 Bachelor/Bachelor Sicherung - Laptop/Bachelorarbeit/15 Abgabedatein/Abgabedatei")
library(tidyverse)

load("./Datasets/02 Dataset GLES - Recoded.RData")
load("./Datasets/02 Dataset ANES - Recoded.RData")

data_ANES20 = data_ANES20 %>% 
  mutate(decision_time = as.numeric(decision_time))

data_GLES21 = data_GLES21 %>% 
  mutate(decision_time = as.numeric(decision_time))

data_ANES20$country <- "USA"
data_GLES21$country <- "GER"

data_merged <- rbind(data_ANES20, data_GLES21)

data_ANES20 = data_ANES20 %>% 
  mutate(decision_time = as.factor(decision_time))

data_GLES21 = data_GLES21 %>% 
  mutate(decision_time = as.factor(decision_time))


p=ggplot(data_merged %>%
         filter(country %in% c("GER", "USA"),
                !is.na(decision_time)),
       aes(x = country, y = decision_time, color = country)) +
  geom_jitter(width = 0.45, height = 0.5, alpha = 0.5, size = 1.5,) +
  scale_color_brewer(palette = "Set2") +
  scale_y_continuous(breaks = c(1, 2, 3, 4, 5),
                     labels = c("Long before the election", 
                                "Few months before", 
                                "Last weeks before", 
                                "Last days before", 
                                "On election day")) +
  labs(title = "",
       x = "",
       y = "") +
  coord_flip() +
  theme_minimal() +
  theme(
    plot.title = element_text(family = "Times New Roman", size = 16),  # Schriftgröße für Plot-Titel
    axis.text.x = element_text(angle = 30, hjust = 1, face = "bold", family = "Times", size = 11),  # Schriftgröße für Länderlabels (GER, USA)
    axis.title.x = element_text(face = "bold", size = 12),  # Schriftgröße für X-Achsentitel
    axis.text.y = element_text(family = "Times", size = 12),  # Schriftgröße für Länderlabels (GER, USA)
    axis.title.y = element_text(face = "bold", size = 12),  # Schriftgröße für Y-Achsentitel
    panel.grid.major = element_blank(),
    panel.grid.minor = element_blank(),
    panel.background = element_blank(),
    plot.background = element_blank(),
    legend.position = "none"
  )

graphdesignR(p)   
graphdesignR(data_merged)  
print(p)



# ==================== #
# Test Großes Datenset #
# ==================== #

setwd("C:/Users/Dennis/Downloads/Datafile-subset")
data = read_csv("Datafile-subset.csv")
graphdesignR(data)  


# prop MS x species size


# 
library(here)
library(tidyverse)  
library(patchwork)  
library(glmmTMB)
library(ggeffects)
library(DHARMa)
library(mgcv)
library(ggrepel)

# tree level data

load(here("data", "clean", "serc_analysis.Rdata"))

# remove lianas, keep only the species >20 indiv
sps <- c("LIGUS2", "ROMU",   "LIBE3",  "VIPR",   "ILVE",   "KALA",  
         "ILOP",   "CACA18",  "FAGR",   "FRPE",   "ACRU",  
         "FRAM2",  "PLOC",   "CAGL8",  "LIST2",  "QUPA2",  "ULAM",
         "AIAL",   "ASTR",   "QUFA",   "ULRU",   "LITU",  
         "NYSY",   "QUAL",   "QURU",   "CATO6",  "COFL2",  
         "QUMI",   "QUVE")



# Prop MS per species
propMS <- serc_analysis %>% filter(sp %in% sps) %>% group_by(sp) %>%
  summarise(n.single = sum(architecture== "single"),
            n.multi = sum(architecture == "multi"),
            n.tot = n(),
            propMS = round(100*sum(architecture == "multi")/n()))

# Mean dbh 6 largest individuals
maxsize <-  serc_analysis %>% filter(sp %in% sps) %>% group_by(sp) %>%
  slice_max(dbh, n = 6, with_ties = FALSE) %>%
  summarise(max.dbh = mean(dbh))

data <- propMS %>% left_join(maxsize, "sp")

write_csv(data,     here("output", "tables", "propMS_size_species.csv"))

ggplot(data, aes(x=max.dbh, y=propMS, size=n.tot))+
  geom_point()

ggplot(data, aes(x=max.dbh, y=propMS))+
  geom_point(aes(size=n.tot))+
  geom_smooth()+
  scale_x_log10()


m1 <- glmmTMB(cbind(n.multi,n.single) ~ poly(max.dbh,2), 
              dispformula = ~ max.dbh,
              data=data,family="betabinomial")
summary(m1)
res1 <- simulateResiduals(m1)
plot(res1)
plotResiduals(res1, form = ~.)

plot(ggpredict(m1, terms=c("max.dbh[all]")), show_data = T)

pred1 <- ggpredict(m1, terms=c("max.dbh[all]")) %>% as.data.frame()

ggplot(data, aes(x=max.dbh, y=propMS))+
  geom_point(aes(size=n.tot))+
  geom_line(data=pred1, aes(x=x, y=predicted*100))+
  geom_ribbon(data=pred1, aes(x=x, ymin=conf.low*100, ymax = conf.high*100),
              alpha=0.2, inherit.aes = F)
  


m1log <- glmmTMB(cbind(n.multi,n.single) ~ poly(log(max.dbh),2), 
              dispformula = ~log( max.dbh),
              data=data,family="betabinomial")
summary(m1log)
res1log <- simulateResiduals(m1log)
plot(res1log)
plotResiduals(res1log, form = ~.)

plot(ggpredict(m1log, terms=c("max.dbh[all]")), show_data = T)

pred1log <- ggpredict(m1log, terms=c("max.dbh[all]")) %>% as.data.frame()

write_csv(pred1log, here("output", "tables", "propMS_size_pred.csv"))

#PLOT
# adding species names
sp_info <- tribble(
  ~sp,      ~species,                  ~life_form,
  "ILVE",   "Ilex verticillata",       "Shrub",
  "LIBE3",  "Lindera benzoin",         "Shrub",
  "ROMU",   "Rosa multiflora",         "Shrub",
  "VIPR",   "Viburnum prunifolium",    "Shrub",
  "ACRU",   "Acer rubrum",             "Tree",
  "CACA18", "Carpinus caroliniana",    "Tree",
  "FAGR",   "Fagus grandifolia",       "Tree",
  "FRPE",   "Fraxinus pennsylvanica",  "Tree",
  "LIST2",  "Liquidambar styraciflua", "Tree",
  "LITU",   "Liriodendron tulipifera", "Tree")
sp_info

data <- left_join(data, sp_info, by="sp") %>%
  mutate(highlight = !is.na(species),
         lab_hjust = ifelse(sp %in% c("LITU", "FAGR", "FRPE"), 0.9, 0.5))
#data$sp2 <- NA
#data$sp2[data$sp %in% sps2] <- "in"

ggplot(data, aes(x=max.dbh, y=propMS))+
  geom_point(aes(size=n.tot))+
  geom_point(aes(size=n.tot, fill=life_form),shape=21, show.legend = F)+
  geom_text_repel(data = filter(data, life_form == "Shrub"), 
                  aes(label = species),
                  nudge_x = 100, hjust = 0, direction = "y", box.padding = 0.4,
                  fontface = "italic", size = 3.2, min.segment.length = 0,
                  segment.colour = "grey50", segment.size = 0.3,
                  max.overlaps = Inf, seed = 42) +
  geom_text_repel(data = filter(data, life_form == "Tree"),
                  aes(label = species, hjust = lab_hjust),
                  nudge_y = 18, direction = "y", box.padding = 0.3,
                  xlim = c(NA, 1700),
                  fontface = "italic", size = 3.2, min.segment.length = 0,
                  segment.colour = "grey50", segment.size = 0.3,
                  max.overlaps = Inf, seed = 42) +
  geom_line(data=pred1log, aes(x=x, y=predicted*100))+
  geom_ribbon(data=pred1log, aes(x=x, ymin=conf.low*100, ymax = conf.high*100),
              alpha=0.2, inherit.aes = F) +
  scale_size_area(name = "Individuals (n)",max_size = 7,
                  breaks=c(30,100,1000,3000,6000)) +
  xlab("Species maximum size (dbh)")+
  ylab("Proportion of multi-stem individuals (%)")+
  scale_fill_manual(values = c("darkgreen", "purple"), guide = "none")+
  theme_classic()+
  theme(legend.position=c(0.88, 0.80),
        panel.background = element_rect(color="black"))
ggsave(here("figures", "propMS_size.png"))

ggplot(data, aes(x=max.dbh, y=propMS))+
  geom_point(aes(size=n.tot))+
  geom_point(aes(size=n.tot, fill=life_form),shape=21, show.legend = F)+
  geom_text_repel(data = filter(data, life_form == "Shrub"), 
                  aes(label = species),
                  nudge_x = 0.05, hjust = 0, direction = "y", box.padding = 0.4,
                  fontface = "italic", size = 3.2, min.segment.length = 0,
                  segment.colour = "grey50", segment.size = 0.3,
                  max.overlaps = Inf, seed = 42) +
  geom_text_repel(data = filter(data, life_form == "Tree"),
                  aes(label = species, hjust = lab_hjust),nudge_x = -0.05,
                  nudge_y = 8, direction = "y", box.padding = 0.6,
                  xlim = c(NA, log10(2500)),
                  fontface = "italic", size = 3.2, min.segment.length = 0,
                  segment.colour = "grey50", segment.size = 0.3,
                  max.overlaps = Inf, seed = 42) +
  geom_line(data=pred1log, aes(x=x, y=predicted*100))+
  geom_ribbon(data=pred1log, aes(x=x, ymin=conf.low*100, ymax = conf.high*100),
              alpha=0.2, inherit.aes = F) +
  scale_size_area(name = "Individuals (n)",max_size = 7,
                  breaks=c(30,100,1000,3000,6000)) +
  scale_fill_manual(values = c("darkgreen", "purple"), guide = "none")+
  xlab("Species maximum size (dbh)")+
  ylab("Proportion of multi-stem individuals (%)")+
  scale_x_log10() +
  theme_classic()+
  theme(legend.position=c(0.88, 0.80),
        panel.background = element_rect(color="black"))

ggsave(here("figures", "propMS_size_log.png"))





m2 <- glmmTMB(cbind(n.multi,n.single) ~ s(max.dbh), 
              dispformula = ~ max.dbh,
              data=data,family="betabinomial")
summary(m2)
res2 <- simulateResiduals(m2)
plot(res2)
plotResiduals(res2, form = ~.)

plot(ggpredict(m1, terms=c("max.dbh[all]")), show_data = T)


mg <- gam(cbind(n.multi,n.single) ~ s(max.dbh,k=4), data=data,family="binomial" )

summary(mg)

resmg <- simulateResiduals(mg)
plot(resmg)
plotResiduals(resmg, form = ~.)

plot(ggpredict(mg, terms=c("max.dbh[all]")), show_data = T)

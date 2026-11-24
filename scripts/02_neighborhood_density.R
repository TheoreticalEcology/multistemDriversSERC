# Calculating neighborhood density and Overtopping basal area 
# Oscar Trautner
# October 2026

library(tidyverse)
library(here)
library(forestexplorR) #devtools::install_github("sgraham9319/forestexplorR")

# load tree data
load(here("data", "clean", "serc_tree.Rdata"))
load(here("data", "clean", "serc_stem.Rdata"))

# alive trees with identified species
c1 <- tree %>% filter(status == "A", nostems >= 1, !is.na(sp))

# Adding dbh of the largest stem
max_dbh <- stem %>%
  filter(status == "A") %>%
  group_by(treeID) %>%
  summarise(dbh_max = max(dbh, na.rm = TRUE), .groups = "drop")

c1 <- c1 %>% left_join(max_dbh, by="treeID")


# prepare input for forestexplorR
mapping <- c1 %>%
  transmute(
    tree_id  = as.character(treeID),
    stand_id = "SERC",
    x_coord  = as.numeric(gx),
    y_coord  = as.numeric(gy),
    species  = as.character(sp)
  )

# basal-area-equivalent DBH (from the summed basal area of all living stems)
dbh_data <- c1 %>%
  transmute(
    tree_id = as.character(treeID),
    dbh     = as.numeric(dbh)/10 # mm -> cm (forestexplorR expects cm)
  )

# largest stem DBH
dbh_max_data <- c1 %>%
  transmute(
    tree_id = as.character(treeID),
    dbh = as.numeric(dbh_max)/10  # mm -> cm (forestexplorR expects cm)
  )

# Neighborhoods (radius 10 m)

# needs more than 16 GB RAM
# neighbourhoods with basal-area-equivalent DBH (used for angular density)
neighA <- neighborhoods(mapping = mapping, dbh_data = dbh_data,
                         stand = "SERC", radius = 10)


# Angular density 

ang_co10 <- neighborhood_summary(neighbors = neighA, id_column = "tree_id",
                                 radius = 10, densities = "angular",
                                 edge_correction = TRUE,
                                 x_limit = 400, y_limit = 400)
ang_tot10 <- ang_co10 %>% select(tree_id, all_angle_sum) %>%
  rename(all_angle_sum10 = all_angle_sum)


# Overtopping basal area 
# raw density (basal area in m2/ha) of neighbours larger than the focal tree
# canopy trees (no larger neighbor) are missing from output -> filled with 0 below
# neighbourhoods with largest-stem DBH: used for the size comparison
# (focal vs. neighbour) and for the neighbours' basal area
neighB <- neighborhoods(mapping = mapping, dbh_data = dbh_max_data,
                         stand = "SERC", radius = 10)

over_ba10 <- neighborhood_summary(neighbors = neighB, id_column = "tree_id",
                                  radius = 10, densities = "raw",
                                  neighbors_incl = "larger_only",
                                  edge_correction = TRUE,
                                  x_limit = 400, y_limit = 400) %>%
  select(tree_id, all_density) %>%
  rename(over_ba10 = all_density)


# Combine and save 

neighborhood <- ang_tot10 %>%
  left_join(over_ba10, by = "tree_id")

# canopy trees have no overtopping BA -> set NA to 0
neighborhood[is.na(neighborhood)] <- 0

save(neighborhood, file = here("data", "clean", "neighborhood_census1.Rdata"))

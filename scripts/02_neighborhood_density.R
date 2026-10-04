# Calculating neighborhood density and Overtopping basal area 
# Oscar Trautner
# October 2026

library(tidyverse)
library(here)
library(forestexplorR)

# load tree data
load(here("data", "clean", "serc_tree.Rdata"))

# alive trees with identified species
c1 <- tree %>% filter(status == "A", nostems >= 1, !is.na(sp))

# prepare input for forestexplorR
mapping <- c1 %>%
  transmute(
    tree_id  = as.character(treeID),
    stand_id = "SERC",
    x_coord  = as.numeric(gx),
    y_coord  = as.numeric(gy),
    species  = as.character(sp)
  )

dbh_data <- c1 %>%
  transmute(
    tree_id = as.character(treeID),
    dbh     = as.numeric(dbh)
  )


# Angular density 

# more capacity
#mem.maxVSize(32000)

# radius 10
neigh10 <- neighborhoods(mapping = mapping, dbh_data = dbh_data,
                         stand = "SERC", radius = 10)
ang_co10 <- neighborhood_summary(neighbors = neigh10, id_column = "tree_id",
                                 radius = 10, densities = "angular",
                                 edge_correction = TRUE,
                                 x_limit = 400, y_limit = 400)
ang_tot10 <- ang_co10 %>% select(tree_id, all_angle_sum) %>%
  rename(all_angle_sum10 = all_angle_sum)

# radius 15
neigh15 <- neighborhoods(mapping = mapping, dbh_data = dbh_data,
                         stand = "SERC", radius = 15)
ang_co15 <- neighborhood_summary(neighbors = neigh15, id_column = "tree_id",
                                 radius = 15, densities = "angular",
                                 edge_correction = TRUE,
                                 x_limit = 400, y_limit = 400)
ang_tot15 <- ang_co15 %>% select(tree_id, all_angle_sum) %>%
  rename(all_angle_sum15 = all_angle_sum)

# radius 20
neigh20 <- neighborhoods(mapping = mapping, dbh_data = dbh_data,
                         stand = "SERC", radius = 20)
ang_co20 <- neighborhood_summary(neighbors = neigh20, id_column = "tree_id",
                                 radius = 20, densities = "angular",
                                 edge_correction = TRUE,
                                 x_limit = 400, y_limit = 400)
ang_tot20 <- ang_co20 %>% select(tree_id, all_angle_sum) %>%
  rename(all_angle_sum20 = all_angle_sum)


# Overtopping basal area 
# raw density of trees larger than focal tree
# canopy trees (no larger neighbor) are missing from output -> filled with 0 below

# radius 10
over_ba10 <- neighborhood_summary(neighbors = neigh10, id_column = "tree_id",
                                  radius = 10, densities = "raw",
                                  neighbors_incl = "larger_only",
                                  edge_correction = TRUE,
                                  x_limit = 400, y_limit = 400) %>%
  select(tree_id, all_density) %>%
  rename(over_ba10 = all_density)

# radius 15
over_ba15 <- neighborhood_summary(neighbors = neigh15, id_column = "tree_id",
                                  radius = 15, densities = "raw",
                                  neighbors_incl = "larger_only",
                                  edge_correction = TRUE,
                                  x_limit = 400, y_limit = 400) %>%
  select(tree_id, all_density) %>%
  rename(over_ba15 = all_density)

# radius 20
over_ba20 <- neighborhood_summary(neighbors = neigh20, id_column = "tree_id",
                                  radius = 20, densities = "raw",
                                  neighbors_incl = "larger_only",
                                  edge_correction = TRUE,
                                  x_limit = 400, y_limit = 400) %>%
  select(tree_id, all_density) %>%
  rename(over_ba20 = all_density)


# Combine and save 

neighborhood <- ang_tot10 %>%
  left_join(ang_tot15, by = "tree_id") %>%
  left_join(ang_tot20, by = "tree_id") %>%
  left_join(over_ba10, by = "tree_id") %>%
  left_join(over_ba15, by = "tree_id") %>%
  left_join(over_ba20, by = "tree_id")

# canopy trees have no overtopping BA -> set NA to 0
neighborhood[is.na(neighborhood)] <- 0

save(neighborhood, file = here("data", "clean", "neighborhood_census1.Rdata"))
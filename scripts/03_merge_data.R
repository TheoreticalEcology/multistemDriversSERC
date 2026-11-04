# Merging the data with the different variables
# Oscar Trautner
# October 2026


# Packages
library(dplyr)
library(here)

# loading data
load(here("data", "clean", "serc_tree.Rdata"))
load(here("data", "clean", "serc_stem.Rdata"))
load(here("data", "clean", "neighborhood_census1.Rdata"))
soil_moisture <-  read.csv(here("data", "raw", "soil_moisture_coords_2011.csv"))
species_traits <-  read.csv(here("data", "raw", "species_traits.csv"))

# taking only alive trees with >= 1 stems and with species identification
tree_alive <- tree %>%
  filter(status == "A", nostems >= 1, !is.na(sp))

# adding architecture multi or single
tree_alive <- tree_alive %>%
  mutate(architecture = if_else(nostems == 1, "single", "multi"))

# adding species name
tree_alive <- tree_alive %>%
  left_join(species_traits %>% select(spcode, speciesname),
            by = c("sp" = "spcode")) 

# every individual must now have a life form and a species name, no lianas
stopifnot(!any(is.na(tree_alive$lifeform)))
stopifnot(!any(is.na(tree_alive$speciesname)))
stopifnot(!any(tree_alive$lifeform == "liana"))

# Adding dbh of the largest stem
max_dbh <- stem %>%
  filter(status == "A") %>%
  group_by(treeID) %>%
  summarise(dbh_max = max(dbh, na.rm = TRUE), .groups = "drop")

tree_alive <- tree_alive %>%
  left_join(max_dbh, by = "treeID")

# Adding log dbh and lof_dbh_max
tree_alive <- tree_alive %>%
  mutate(
    log_dbh = log(dbh),
    log_dbh_max = log(dbh_max)
  )

# Adding neighborhood density
neighborhood <- neighborhood %>%
  rename(treeID = tree_id)

tree_alive <- tree_alive %>%
  left_join(neighborhood, by = "treeID")

# Adding soil moisture data
serc_analysis <- tree_alive %>%
  left_join(soil_moisture %>% select(QUADNAME, Mean),
            by = join_by(quadrat == QUADNAME)) %>%
  rename(soil.moist = Mean)

# check: one row per individual (no duplicates created by the joins)
stopifnot(!any(duplicated(serc_analysis$treeID)))

# saving data
save(serc_analysis, file = here("data", "clean", "serc_analysis.Rdata"))



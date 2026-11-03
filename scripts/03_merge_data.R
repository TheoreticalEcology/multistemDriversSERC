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

# adding life_form
tree_alive <- tree_alive %>%
  left_join(species_traits %>% select(spcode, speciesname, growth.form),
            by = c("sp" = "spcode")) %>%
  rename(lifeform = growth.form)

tree_alive %>%
  filter(is.na(lifeform)) %>%
  count(sp, sort = TRUE)
# 6 species have no lifeform in TRY data (CATO6, VITIS, LIGUS2, SANIC4, VACCI, CARYA)

# 6 species have no growth form in species_traits -> classified by us
tree_alive <- tree_alive %>%
  mutate(lifeform = case_when(
    !is.na(lifeform) ~ lifeform,
    sp == "CATO6"  ~ "tree",    # Carya tomentosa
    sp == "CARYA"  ~ "tree",    # Carya sp.
    sp == "VITIS"  ~ "liana",   # Vitis spp.
    sp == "LIGUS2" ~ "shrub",   # Ligustrum sp.
    sp == "SANIC4" ~ "shrub",   # Sambucus nigra spp. canadensis
    sp == "VACCI"  ~ "shrub"))  # Vaccinium spp.

# every individual must now have a life form
stopifnot(!any(is.na(tree_alive$lifeform)))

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

# saving data
save(serc_analysis, file = here("data", "clean", "serc_analysis.Rdata"))



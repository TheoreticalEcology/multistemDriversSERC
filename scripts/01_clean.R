# Preparing SERC data Census 1 for the analysis

# Oscar Trautner
# October 2026

# Setup

## Packages

library(dplyr)
library(tidyr)
library(here)

## Data
stem <- read.csv(here("data", "raw", "SERC_census1_2025.csv"))

## check data

summary(stem)
names(stem)

## changing column types

# change dbh to numeric
stem$dbh <- as.numeric(stem$dbh) # values NULL converted to NA

# change hom to numeric
stem$hom <- as.numeric(stem$hom) # values NULL converted to NA

# change tag to character
stem$tag <- as.character(stem$tag)

# remove columns not needed
stem = select(stem, -StemTag, -StemNum, -codes, -CensusID)

# rename columns 
stem <- stem %>% rename(stemID = "ID", treeID = "tag",
                                status = "DFstatus", date = "ExactDate")

# correct status
table(stem$status, useNA="always") # what is availailable
stem$status[stem$status == "alive"] = "A"
stem$status[stem$status == "dead"] = "D"
stem$status[stem$status == "stem dead"] = "D"
stem$status[stem$status == "broken below"] = "D"
table(stem$status, useNA = "always")

# living individuals in census 1 (before any exclusion)
n_distinct(stem$treeID[stem$status == "A"])

# save date as.Date 
stem$date <- as.Date(stem$date)


# DBH in mm, not cm
stem$dbh <- stem$dbh * 10

# Exclude stems with DBH < 10 mm (census threshold of the ForestGEO protocol)
# and stems with missing DBH (n = 1)
stem <- stem %>% filter(dbh >= 10)
n_distinct(stem$treeID[stem$status == "A"])   # living individuals after DBH filter

# calculate ba
stem$ba <- pi * ((stem$dbh / 1000) / 2)^2

# exclude missing coordinates
stem <- stem %>% filter(!is.na(gx), !is.na(gy))
n_distinct(stem$treeID[stem$status == "A"])   # living individuals after coordinate filter

# stemID and treeID as character
stem <- stem %>% mutate(stemID = as.character(stemID),
                        treeID = as.character(treeID))

# unidentified species to NA
stem$sp[stem$sp %in% c("UNKN", "UNK3")] <- NA

# living species in census 1 (before any exclusion)
n_distinct(stem$sp[stem$status == "A"], na.rm = TRUE)

# Life form 
# life forms from species_traits (TRY, most common classification)

species_traits <- read.csv(here("data", "raw", "species_traits.csv"))

sp_lifeform <- species_traits %>%
  select(sp = spcode, lifeform = growth.form) %>%   
  distinct()

stopifnot(!any(duplicated(sp_lifeform$sp)))

stem <- stem %>% left_join(sp_lifeform, by = "sp")

# 7 species have no growth form in species_traits -> classified by us
stem <- stem %>%
  mutate(lifeform = case_when(
    !is.na(lifeform) ~ lifeform,
    sp == "CATO6"  ~ "tree",    # Carya tomentosa
    sp == "CARYA"  ~ "tree",    # Carya sp.
    sp == "VITIS"  ~ "liana",   # Vitis spp.
    sp == "LIGUS2" ~ "shrub",   # Ligustrum sp.
    sp == "SANIC4" ~ "shrub",   # Sambucus nigra spp. canadensis
    sp == "VACCI"  ~ "shrub",   # Vaccinium spp.
    sp == "QUERC"  ~ "tree"))   # Quercus spp. (only dead stems in census1)

table(stem$lifeform, useNA = "always")

# check: every identified species has a life form
stopifnot(!any(is.na(stem$lifeform[!is.na(stem$sp)])))

# check by eye: which species are lianas?
stem %>% filter(lifeform == "liana") %>% distinct(sp)


#  individuals removed (for Methods)
n_distinct(stem$treeID[stem$lifeform %in% "liana" & stem$status == "A"])   # living liana individuals
n_distinct(stem$treeID[is.na(stem$sp) & stem$status == "A"])              # living unidentified individuals
n_distinct(stem$sp[stem$lifeform %in% "liana"])                            # liana species

# Exclude lianas and individuals not identified to species (see Methods)
stem <- stem %>% filter(!is.na(sp), lifeform != "liana")

# tree data 
# generated out of stem

tree <- stem %>%
  mutate(ba = ifelse(status == "D", NA, ba)) %>%
  group_by(treeID, quadrat) %>%
  summarise(
    sp      = first(sp),
    lifeform = first(lifeform),
    gx      = first(gx[!is.na(gx)]),
    gy      = first(gy[!is.na(gy)]),
    ba      = sum(ba, na.rm = TRUE),
    nostems = sum(status == "A", na.rm = TRUE),
    status  = ifelse(any(status == "A"), "A", "D"),  
    date    = first(date[!is.na(date)]),
    .groups = "drop"
  ) %>%
  mutate(ba  = replace(ba, ba == 0, NA),
         dbh = 2000 * sqrt(ba / pi)) %>%
  select(treeID, sp, lifeform, quadrat, gx, gy, dbh, ba, nostems, status, date) %>%
  as.data.frame()

# saving data
save(stem, file = here("data", "clean", "serc_stem.Rdata"))
save(tree, file = here("data", "clean", "serc_tree.Rdata"))

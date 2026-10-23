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

## changing clumntypes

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

# save date as.Date 
stem$date <- as.Date(stem$date)


# DBH in mm, not cm
stem$dbh <- stem$dbh * 10

# Exclude stems with DBH < 10 mm (census threshold of the ForestGEO protocol)
# and stems with missing DBH (n = 1)
stem <- stem %>% filter(dbh >= 10)

# calculate ba
stem$ba <- pi * ((stem$dbh / 1000) / 2)^2

# exclude missing coordinates
stem <- stem %>% filter(!is.na(gx), !is.na(gy))

# stemID and treeID as character
stem <- stem %>% mutate(stemID = as.character(stemID),
                        treeID = as.character(treeID))

# unidentified species to NA
stem$sp[stem$sp %in% c("UNKN", "UNK3")] <- NA


# tree data 
# generated out of stem

tree <- stem %>%
  mutate(ba = ifelse(status == "D", NA, ba)) %>%
  group_by(treeID, quadrat) %>%
  summarise(
    sp      = first(sp),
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
  select(treeID, sp, quadrat, gx, gy, dbh, ba, nostems, status, date) %>%
  as.data.frame()

# saving data
save(stem, file = here("data", "clean", "serc_stem.Rdata"))
save(tree, file = here("data", "clean", "serc_tree.Rdata"))

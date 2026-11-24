# Kriging of soil moisture to tree locations
# Oscar Trautner
# November 2026

# Soil moisture was measured at one point per 10 x 10 m quadrat
# (2-3 readings at this point; `Mean` in the raw data is the mean of the two
# readings closest to each other, true for 1552 of 1563 points with a value).
# Values are interpolated with ordinary
# kriging using a local neighbourhood (25 nearest measurement points) and
# predicted at the location of each living tree. A grid is predicted
# additionally for the map (Fig. 1).

# Packages
library(dplyr)
library(ggplot2)
library(here)
library(sf)
library(gstat)
library(patchwork)

# loading data
load(here("data", "clean", "serc_tree.Rdata"))
soil_moisture <- read.csv(here("data", "raw", "soil_moisture_coords_2011.csv"))

summary(soil_moisture$Mean)

# Soil moisture points 

# one point per quadrat, located at the documented measurement point (XP, YP):
# usually 1 m from the quadrat corner, 4 points relocated ~2 m because of the road

# visualizing data
ggplot(soil_moisture, aes(x=XP, y=YP, col=Codes, alpha=Mean,
                          size=ifelse(is.na(Mean),"NA","value"))) + 
  geom_point() +
  scale_size_manual(values = c(2,1))
# many NAs around the road and buildings
# many water data - pond and river: 100% soil moisture


# points without value (NA) are removed; trees there get kriged values;
# 100 % values (standing water) are kept
sm <- soil_moisture %>%
  filter(!is.na(Mean)) %>%
  transmute(QUADNAME,
            x  = XP,
            y  = YP,
            sm = Mean)

nrow(soil_moisture) - nrow(sm)      # quadrats without value

hist(sm$sm)

# check: no two measurement points at the same location (kriging would fail)
stopifnot(!any(duplicated(sm[, c("x", "y")])))

sm_sf <- st_as_sf(sm, coords = c("x", "y"))   # plot coordinates in m, no CRS needed



# Empirical variogram 

# fitted up to 100 m only: local kriging uses only nearby points,
# so only the short-distance part of the variogram is needed
v <- variogram(sm ~ 1, data = sm_sf, cutoff = 100, width = 10)
plot(v)


# Variogram model 

vm <- fit.variogram(v, vgm(c("Exp", "Sph")))
vm   # nugget, partial sill, range parameter (Exp: practical range ~ 3 x range)
plot(v, vm)


# Cross-validation (leave-one-out) 

cv <- krige.cv(sm ~ 1, sm_sf, model = vm, nmax = 25)

sqrt(mean(cv$residual^2))            # RMSE of kriging
sd(sm$sm)                            # for comparison: error of predicting the mean everywhere

# benchmark: predicting each point by the nearest measurement (no kriging)
cv_nn <- krige.cv(sm ~ 1, sm_sf, nmax = 1)
sqrt(mean(cv_nn$residual^2))         # RMSE nearest measurement

# Supplement Table A.1: variogram model and cross-validation
dir.create(here("output", "tables", "supplement"), showWarnings = FALSE, recursive = TRUE)

tableA1 <- data.frame(
  n_points       = nrow(sm),
  model          = as.character(vm$model[2]),
  nugget         = vm$psill[1],
  partial_sill   = vm$psill[2],
  range_m        = vm$range[2],
  rmse_kriging   = sqrt(mean(cv$residual^2)),
  rmse_nearest   = sqrt(mean(cv_nn$residual^2)),
  sd_measured    = sd(sm$sm)
)
tableA1
write.csv(tableA1, here("output", "tables", "supplement", "tableA1_kriging_variogram_cv.csv"),
          row.names = FALSE)



# Prediction at tree locations 

# same selection as in the merge script
trees_alive <- tree %>%
  filter(status == "A", nostems >= 1, !is.na(sp))

trees_sf <- st_as_sf(trees_alive, coords = c("gx", "gy"))

pred_trees <- krige(sm ~ 1, sm_sf, newdata = trees_sf, model = vm, nmax = 25)

# krige() keeps the order of newdata -> add treeID
soil_kriged <- data.frame(treeID     = trees_alive$treeID,
                          soil.moist = pred_trees$var1.pred,
                          soil.var   = pred_trees$var1.var)


## ploting krigged values comparing with quadrat values:
trees_sf$soil.moist.k <- pred_trees$var1.pred
trees_sf <- trees_sf %>% left_join(soil_moisture %>% 
                                     select(QUADNAME, Mean), 
                                   by=join_by("quadrat"=="QUADNAME")) %>%
  rename(soil.moist.q = "Mean")

ggplot(trees_sf) +
  geom_sf(aes(colour = soil.moist.q)) +
  scale_color_continuous(limits = c(0, 100),
                         breaks = seq(0, 100, 25))+
ggplot(trees_sf) +
  geom_sf(aes(colour = soil.moist.k))+
  scale_color_continuous(limits = c(0, 100),
                         breaks = seq(0, 100, 25))

# checks
stopifnot(nrow(soil_kriged) == nrow(trees_alive))
stopifnot(!any(is.na(soil_kriged$soil.moist)))
summary(soil_kriged$soil.moist)      


# Prediction on a grid (for the map) 

# 2 x 2 m grid over the plot; finer grid possible but slower
grid <- expand.grid(x = seq(1, 399, by = 2),
                    y = seq(1, 399, by = 2))
grid_sf <- st_as_sf(grid, coords = c("x", "y"))

pred_grid <- krige(sm ~ 1, sm_sf, newdata = grid_sf, model = vm, nmax = 25)

soil_grid <- data.frame(x          = grid$x,
                        y          = grid$y,
                        soil.moist = pred_grid$var1.pred)

ggplot(soil_grid, aes(x=x, y=y, col=soil.moist))+ geom_point()


# saving data
save(soil_kriged, file = here("data", "clean", "soil_moisture_kriged.Rdata"))
save(soil_grid,   file = here("data", "clean", "soil_moisture_grid.Rdata"))

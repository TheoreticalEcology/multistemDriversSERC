# Data

## ForestGEO Census Data

File: `SERC_census1_2025.csv`

Stem-level census data from the Smithsonian Environmental Research Center (SERC)
ForestGEO plot. The principal investigator SERC is Sean McMahon. 

Data is available though the ForestGEO data portal upon request:
https://forestgeo.si.edu/explore-data

A copy of the data is also available at: 
McMahon, S. M., Shue, J. & Parker, G. G. (2023) SERC ForestGEO inventory census data. Figshare https://doi.org/10.25573/serc.24747231.v2

Census 1 was conducted 2008-2011 and is used in this analysis. 
The filename suffix `_2025` refers to the data download/release year.

`SERC_codes.csv` contains Code variable list 
`SERC_species.csv` contains list of species codes used in the census data.  

## Soil Moisture Data

File: `soil_moisture_coords_2011.csv`

Soil moisture measurements with spatial coordinates from 2011, collected at 
SERC. Data provided by the SERC research group (Jessica Shue). 

## Species Trait Classification

File: `species_traitsUSDA.csv`

Growth habit and life form of the species in the SERC plot. One row per species 
code of `SERC_species.csv` (columns `spcode`, `genus`, `species`, `family`, 
`authority`, `idlevel`), with three additional columns:

- `speciesname`: species name used in tables and figures (genus-level codes as "Genus sp." or "Genus spp.").
- `growth.habitsUSDA`: all growth habits listed in the USDA PLANTS Database (https://plants.usda.gov), retrieved by species code. Several habits are separated by commas; their order does not indicate which one is predominant. For genus-level codes, the habits are those of the whole genus.
- `life.form`: life form used in the analysis (tree, shrub or liana).

How `life.form` was assigned:

- **One growth habit in USDA PLANTS** (Tree, Shrub or Vine): `life.form` agrees 
  with the USDA habit (Vine = liana).
- **"Shrub, Tree" in USDA PLANTS** (28 codes): we checked further with the local forest specialist (co-author Jessica Shue) and other sources such as: the Missouri Botanical Garden Plant Finder  (https://www.missouribotanicalgarden.org/PlantFinder/), the NC State Extension Plant Toolbox (https://plants.ces.ncsu.edu) and, where available, the USFS Fire Effects Information System (https://www.fs.usda.gov/database/feis/).
- **Other combinations in USDA PLANTS** (9 codes: "Shrub, Vine", "Subshrub, Vine", 
  "Forb/herb, Shrub, Subshrub, Vine", "Shrub, Subshrub", "Shrub, Subshrub, Tree", 
  "Subshrub", "Forb/herb, Subshrub"): codes including Vine were classified as liana, 
  except *Rosa multiflora* (ROMU; USDA: Subshrub, Vine), which was classified as shrub, 
  as in most of the sources listed above. All other codes were classified as shrub. 
  `RUBUS` (*Rubus* spp.) has no living individuals in census 1 and no `life.form`.
- **No USDA habit** (`UNKN`, `UNK3`): unidentified individuals, excluded from the analysis.

## Basemap

File: `usgs_topo_basemap.tif`

USGS topographic base map tiles (USGSTopo, zoom 14) around the plot, used for Fig. 1B. 
Downloaded by `scripts/09_figures.qmd` if the file is missing. Public domain. 
Credit: Map services and data available from U.S. Geological Survey, National Geospatial Program.

## Licence

Data licence: to be confirmed (pending permission from data owners).


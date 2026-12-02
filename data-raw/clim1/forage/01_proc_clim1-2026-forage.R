#--created: july 2026
#--purpose: process the 2026 cadillac biomass harvest and separation anders and cecilie did

#--last updated: 2 dec 2026, need to add season id


library(tidyverse)
library(readxl)

rm(list = ls())


clim1_plotkey <- read_csv("inst/extdata/clim1_plotkey.csv")

# 0. raw data -------------------------------------------------------------

raw1 <- read_excel("data-raw/clim1/forage/2026-07-21_Climax Forage harvest-manual.xlsx",
                   sheet = "hand",
                   skip = 5) |>
  mutate(sampledate_ymd = "2026-07-21")

raw2 <- read_excel("data-raw/clim1/forage/2026-10-15_Climax Forage harvest-manual.xlsx",
                   sheet = "hand",
                   skip = 5) |>
  mutate(sampledate_ymd = "2026-10-15")


raw <-
  raw1 |>
  bind_rows(raw2)


# 1. clean names ----------------------------------------------------------

d1 <-
  raw |>
  janitor::clean_names()


# 2. look at treatments make sure they match ------------------------------

trts <- clim1_plotkey |> select(plot, trt_name)

trts |>
  filter(plot == 314)

d1 |>
  filter(plot == 314)

#--they match, great

d2 <-
  d1 |>
  select(-name, -trt_name)

# 3. long form ----------------------------------------------------------------

d3 <-
  d2 |>
  left_join(clim1_plotkey) |>
  select(field_id, block, plot, trt_name, sampledate_ymd, perennial_rye, companion_crop, weeds) |>
  pivot_longer(perennial_rye:weeds) |>
  mutate(data_type = "forage_g_m2") |>
  rename(biomass_cat = name)


# 4. NAs are zeros in this case -------------------------------------------

d4 <-
  d3 |>
  mutate(value = ifelse(is.na(value), 0, value),
         sampledate_ymd = ymd(sampledate_ymd))


# 5. explicit zeros -------------------------------------------------------

#--the 26s_pw1 wasn't harvested at the first date
d5 <-
  d4 |>
  complete(
    nesting(field_id, data_type, trt_name, block, plot),  # keeps each plot's real ID
    sampledate_ymd,
    biomass_cat,
    fill = list(value = 0)
  )


# 6. categories need to include perennial wheat ---------------------------

d6 <-
  d5 |>
  mutate(biomass_cat = if_else(biomass_cat == "perennial_rye", "perennial_cereal", biomass_cat))


# 7. change units ---------------------------------------------------------

d7 <-
  d6 |>
  mutate(
    data_type = "py1_forage_kg_ha", #--production year 1 = py1
    value = value * 10)

# 8. add sea_name ---------------------------------------------------------

d8 <-
  d7 |>
  mutate(sea_name = "25/26",
         plot = as.character(plot)) |>
  select(field_id, sea_name, plot, data_type, sampledate_ymd, biomass_cat, value)



# 8. write it -------------------------------------------------------------

clim1_forage <- d8


usethis::use_data(clim1_forage, overwrite = TRUE)

clim1_forage   |>
  write_csv("inst/extdata/clim1_forage.csv")


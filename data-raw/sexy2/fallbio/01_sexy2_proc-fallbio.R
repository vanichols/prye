# created           dec 2026
# purpose:          get fall biomass in order
# last updated:

#--NOTE: Use the north and south plot delineations w +N or not

library(tidyverse)
library(readxl)

rm(list = ls())

#--for ref
load("data/sexy1_fallbio.rda")
sexy1_fallbio

#--pulled from emma's pkg on 4 aug 2026
load("data/sexy2_plotkey.rda")
sexy2_plotkey

#--field_id
#--sea_name
#--trt_name
#--block
#--plot
#--sampledate_ymd2
#--data_type = fallbio_kgha
#--biomass_cat
#--value

read_excel("data-raw/sexy2/fallbio/tidy_biomass_23_november - claude.xlsx")

d <- read_excel("data-raw/sexy2/fallbio/tidy_biomass_23_november - claude.xlsx", skip = 4)


# 1. clean trt ----------------------------------------------------------

d1 <-
  d |>
  mutate(trt_name = str_to_lower(treatment)) |>
  select(-treatment)


# 2. add sample date ------------------------------------------------------

d2 <-
  d1 |>
  mutate(sampledate_ymd2 = ymd("2026-10-22"))



# 3. fix plots ------------------------------------------------------------

d3 <-
  d2 |>
  mutate(plot = ifelse(species == "+N regrowth", paste0(plot, "S"), paste0(plot, "N")),
         trt_name = ifelse(species == "+N regrowth", paste0(trt_name, "+N"), trt_name))

# 3. fix categories -------------------------------------------------------

d3 |>
  pull(species) |>
  unique()

sexy1_fallbio |>
  pull(biomass_cat) |>
  unique()

d4 <-
  d3 |>
  mutate(biomass_cat = case_when(
    species == "Weeds" ~ "weeds",
    species == "Volunteers" ~ "rye vo",
    species == "Oilseed raddish" ~ "oil",
    species == "Phacelia" ~ "pha",
    species == "Regrowth" ~ "rye re",
    species == "+N regrowth" ~ "rye re",
    TRUE ~ "XXXXX"
  ))



# 5. change units ---------------------------------------------------------

d5 <-
  d4 |>
  mutate(data_type = "fallbio_kgha",
         value = weight_g / 1000 / 1 *10000) #--four 0.25 m2 quadrats??

d5 |>
  ggplot(aes(trt_name, value)) +
  geom_point(aes(color = biomass_cat))


# 6. tidy -----------------------------------------------------------------

sexy1_fallbio

d6 <-
  d5 |>
  left_join(sexy2_plotkey |> select(plot, block)) |>
  mutate(field_id = "sexy2",
         sea_name = "25/26") |>
  select(field_id, sea_name, trt_name, block, plot, sampledate_ymd = sampledate_ymd2, data_type, biomass_cat, value)


# write it ----------------------------------------------------------------

sexy2_fallbio <-  d6

usethis::use_data(sexy2_fallbio, overwrite = TRUE)

sexy2_fallbio %>%
  write_csv("inst/extdata/sexy2_fallbio.csv")


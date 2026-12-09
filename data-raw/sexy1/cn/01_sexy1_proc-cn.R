# created           dec 2026
# purpose:          get cn ratios in order
# last updated:


library(tidyverse)
library(readxl)

rm(list = ls())

#--field_id
#--sea_name
#--trt_name
#--block
#--plot
#--sampledate_ymd2
#--data_type = fallbio_kgha
#--biomass_cat
#--value

d <-
  read_excel("data-raw/sexy1/cn/01-sexy1-inseason-CN.xlsx") |>
  janitor::remove_empty() |>
  janitor::clean_names()


# 1. clean sample name ----------------------------------------------------------

d1 <-
  d |>
  select(name, c_n) |>
  mutate(name = as.character(name)) |>
  separate(name,
           into = c("field_idnu", "date_id", "plot", "sample_id"),
           sep = c(2, 4, 7),
           remove = T) |>
  mutate(date_id = as.integer(date_id))


# 2. add sample date ------------------------------------------------------

load("data/sexy1_biomass.rda")

date_key <-
  sexy1_biomass |>
  select(field_id, sea_name, sample_date) |>
  distinct() |>
  arrange(sample_date) |>
  ungroup() |>
  mutate(date_id = 1:n())

d1 |>
  left_join(date_key, by = "date_id")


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
  select(field_id, sea_name, trt_name, block, plot, sampledate_ymd2, data_type, biomass_cat, value)


# write it ----------------------------------------------------------------

sexy2_fallbio <-  d6

usethis::use_data(sexy2_fallbio, overwrite = TRUE)

sexy2_fallbio %>%
  write_csv("inst/extdata/sexy2_fallbio.csv")


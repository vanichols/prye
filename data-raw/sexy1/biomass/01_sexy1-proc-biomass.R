#--reading in Emma's data
#--she was very precise about sampling dates so there are some separate dates that aren't
#--  actually different sampling points

library(tidyverse)

rm(list = ls())

load("data-raw/sexy1/biomass/20261127_bio.rda")

#--doesn't hold it's character for plot, ok...
sexy1_plotkey <-
  read_csv("inst/extdata/sexy1_plotkey.csv") |>
  mutate(plot = as.character(plot)) |>
  filter(sea_name == "24/25")

#--field_id
#--sea_name
#--trt_name
#--block
#--plot
#--data_type (machine_grain_Mgha, machine_straw_Mgha)
#--value



# 0. sxy1 data ------------------------------------------------------------

d0 <-
  bio |>
  select(field_id = trial_loc,
         sea_name = season,
         sample_date,
         plot,
         subsample_id,
         samplearea_m2,
         wholeplant_g,
         stem_g,
         grain_g,
         regrowth_g,
         wholeplant_Mg_ha = wholeplant_t_ha) |>
  filter(field_id == "sexy1")

d0 |>
  left_join(sexy1_plotkey) |>
  arrange(plot) |>
  ggplot(aes(sample_date, wholeplant_Mg_ha)) +
  geom_point(aes(color = trt_name))

#--two subsamples per plot
d0 |>
  left_join(sexy1_plotkey) |>
  arrange(plot) |>
  ggplot(aes(sample_date, wholeplant_Mg_ha)) +
  geom_point(aes(color = trt_name)) +
  facet_wrap(~plot)

#--two subsamples per plot
d0 |>
  left_join(sexy1_plotkey) |>
  arrange(plot) |>
  ggplot(aes(sample_date, wholeplant_Mg_ha)) +
  geom_point(aes(color = trt_name)) +
  facet_wrap(~trt_name)


# 1. fix sampling dates ---------------------------------------------------

#--June 3, 5, and 6 in 2025 are the same sampling period
#--note that if_else preserves the date type

d1 <-
  d0 |>
  mutate(sample_date2 = if_else(
    between(sample_date, as_date("2025-06-03"), as_date("2025-06-12")),
    as_date("2025-06-03"),
    sample_date))


# 2. make stem and grain values pcts --------------------------------------

d2 <-
  d1 |>
  mutate(stem_frac = stem_g/wholeplant_g,
         grain_frac = grain_g/wholeplant_g)


# 3. average over subplots ------------------------------------------------

d3 <-
  d2 |>
  group_by(field_id,
           sea_name,
           sample_date2,
           plot) |>
  summarise(across(c(stem_frac, grain_frac, wholeplant_Mg_ha), ~ mean(.x, na.rm = TRUE))) |>
  mutate(across(where(is.numeric), ~ ifelse(is.nan(.x), NA, .x)))

d3 |>
  left_join(sexy1_plotkey) |>
  arrange(plot) |>
  ggplot(aes(sample_date2, wholeplant_Mg_ha)) +
  geom_point(aes(color = trt_name)) +
  facet_wrap(~trt_name)


# 4. sample_date is official ----------------------------------------------

d4 <-
  d3 |>
  rename(sampledate_ymd = sample_date2)

# write it ----------------------------------------------------------------

sexy1_biomass <- d4

usethis::use_data(sexy1_biomass, overwrite = TRUE)

sexy1_biomass %>%
  write_csv("inst/extdata/sexy1_biomass.csv")

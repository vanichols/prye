#--cecilie's data taken from the o-drive 27 may 2026

#--field_id
#--sea_name
#--trt_name
#--block
#--plot
#--data_type (ergot_XXXXX???)
#--value


rm(list = ls())

library(tidyverse)
library(readxl)



# 1. data from cecilie ----------------------------------------------------

d1 <-
  read_excel("data-raw/sexy1/ergot/odrive/Ergot weight flakkebjerg - SEXY1.xlsx") |>
  janitor::clean_names() |>
  mutate(plot_id = as.character(plot_id))


# 2. rename things --------------------------------------------------------------

d2 <-
  d1 |>
  rename(sea_name = season_id,
         field_id = loc_id,
         plot = plot_id,
         sample_type = sample_desc) |>
  mutate(data_type = "grain_contamination_g")


# 3. do math --------------------------------------------------------------

d3 <-
  d2 |>
  filter(sample_type != "raw") |>
  select(-sample_id) |>
  pivot_wider(names_from = sample_type, values_from = weight_in_g) |>
  janitor::clean_names() |>
  mutate(pct_ergot_by_weight = sep_ergot/(sep_ergot+sep_grain)*100)


# 4. include tkw ----------------------------------------------------------

load("data/sexy1_grain.rda")
sexy1_grain

d4 <-
  d3 |>
  left_join(sexy1_grain |>
              filter(data_type == "tkw_g") |>
              select(-data_type, -block, -trt_name) |>
              rename(tkw_g = value)) |>
  mutate(sep_grain_tk = sep_grain / tkw_g,
         g_ergot_per_1000kernals = sep_ergot / sep_grain_tk)

d4 |>
  ggplot(aes(plot, g_ergot_per_1000kernals)) +
  geom_point()



# 5. keep only what we want -----------------------------------------------

d5 <-
  d4 |>
  select(field_id:plot, pct_ergot_by_weight, g_ergot_per_1000kernals) |>
  pivot_longer(pct_ergot_by_weight:g_ergot_per_1000kernals) |>
  rename(data_type = name)

# 6. add location so it is clear ---------------------------------------------

load("data/prye_fieldkey.rda")
prye_fieldkey

d6 <-
  d5 |>
  left_join(prye_fieldkey |> select(field_id, field_place, field_country))


# 7. arrange cols ---------------------------------------------------------

d7 <-
  d6 |>
  select(field_country, field_place, field_id,
         sea_name, plot, data_type, value)


# write it ----------------------------------------------------------------

sexy1_ergot <- d7

usethis::use_data(sexy1_ergot, overwrite = TRUE)

sexy1_ergot %>%
  write_csv("inst/extdata/sexy1_ergot.csv")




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

# e <-
#   read_excel("data-raw/01_multisite-ergot/Ergot weight flakkebjerg - EUSUN1.xlsx") |>
#   janitor::clean_names()


# 2. rename things --------------------------------------------------------------

d2 <-
  d1 |>
  rename(sea_name = season_id,
         field_id = loc_id,
         plot = plot_id,
         sample_type = sample_desc) |>
  mutate(data_type = "grain_contamination_g")


# 3. add location so it is clear ---------------------------------------------

load("data/prye_fieldkey.rda")
prye_fieldkey

d3 <-
  d2 |>
  left_join(prye_fieldkey |> select(field_id, field_place, field_country))


# 4. arrange cols ---------------------------------------------------------

d4 <-
  d3 |>
  select(field_country, field_place, field_id,
         sea_name, plot, data_type, sample_type, sample_id, weight_in_g)


# write it ----------------------------------------------------------------

sexy1_ergot <- d4

usethis::use_data(sexy1_ergot, overwrite = TRUE)

sexy1_ergot %>%
  write_csv("inst/extdata/sexy1_ergot.csv")



#--this should go in the ghproj_prye code

# d1 <-
#   d |>
#   separate(sample_id, into = c("env_key", "plot_id", "sampletype_id"), sep = "-") |>
#   filter(sampletype_id != "A") |>
#   select(-sample_desc) |>
#   pivot_wider(names_from = sampletype_id, values_from = weight_in_g) |>
#   mutate(pct_ergot_by_weight = B1/(B1+B2)*100)
#
#
# d1 |>
#   ggplot(aes(loc_id, pct_ergot_by_weight)) +
#   geom_point()
#
# #--get treatments for figure
# d1 |>
#   left_join(op_plotkey) |>
#   left_join(op_trtkey) |>
#   ggplot(aes(crop_id, pct_ergot_by_weight)) +
#   geom_point() +
#   facet_wrap(~loc_id)
#
# #--can we look at it as a percentage of kernals? using tkw_?
#
#
# #--so weight of ergot per 1000 kernals is about the same
# #--there are more kernals per unit weight, so as a pct of kernals, ergot will result in a raw value being higher
# d1 |>
#   left_join(op_plotkey) |>
#   left_join(op_trtkey) |>
#   left_join(
#     op_yields |>
#       filter(name == "tkw_g")
#   ) |>
#   mutate(B2_kernals = B2 / value) |>
#   select(B2_kernals, everything()) |>
#   mutate(grams_ergot_per_1000kernals = B1/B2_kernals) |>
#   ggplot(aes(crop_id, grams_ergot_per_1000kernals)) +
#   geom_point() +
#   facet_wrap(~loc_id)
#

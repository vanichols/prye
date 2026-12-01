#--created: 1 dec 2026

# field_id: belg1
# sea_name: 24/25
# block: B1
# plot: 101 (but as a character!)
# trt_name; apmix


library(readxl)
library(tidyverse)

rm(list = ls())



# 1. raw info -------------------------------------------------------------

d1 <-
  read_excel("data-raw/belg/00_keys/Ergot_labels_Fertilisation_Trial_Belgium_Emplit_Anne-Sophie.xlsx",
           sheet = "Labels") |>
  janitor::clean_names() |>
  mutate(trt_name = paste0("T", treatment),
         block = str_replace(repetition, "R", "B")) |>
  select(-weight_g, -treatment, -repetition)

d1


# 2. add info -------------------------------------------------------------

d2 <-
  d1 |>
  mutate(
    field_id = "belg1",
    sea_name = "25/26",
    plot = as.character(plot))


# 3. order cols -----------------------------------------------------------

d3 <-
  d2 |>
  select(field_id, sea_name, block, plot, trt_name)


# done --------------------------------------------------------------------

belg1_plotkey <-d3

usethis::use_data(belg1_plotkey, overwrite = TRUE)

belg1_plotkey %>%
  write_csv("inst/extdata/belg1_plotkey.csv")

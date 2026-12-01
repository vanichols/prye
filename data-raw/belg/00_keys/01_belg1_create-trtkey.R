#--created: 1 dec 2026

# field_id: sexy1
# sea_name: 24/25
# trt_name: T13
# trt_desc: XXX

load("data/sexy1_trtkey.rda")
sexy1_trtkey

library(readxl)
library(tidyverse)

rm(list = ls())


# 1. trt info -------------------------------------------------------------

d1 <-
  read_excel("data-raw/belg/00_keys/Ergot_labels_Fertilisation_Trial_Belgium_Emplit_Anne-Sophie.xlsx",
             sheet = "Protocol", skip = 3) |>
  janitor::clean_names() |>
  select(trt_name = x1,
         trt_totalN = x6,
         trt_desc_short = comment_gina
         )


# 2. add info -------------------------------------------------------------

d2 <-
  d1 |>
  mutate(
    field_id = "belg1",
    sea_name = "25/26",
    trt_desc = "Perennial cereal rye (P), planted 6 May 2025, harvested 20 July 2026, 12.5 cm rows, variable N mineral fertilizer (ammonium nitrate granules)")

# done --------------------------------------------------------------------

belg1_trtkey <- d2

usethis::use_data(belg1_trtkey, overwrite = TRUE)

belg1_trtkey %>%
  write_csv("inst/extdata/belg1_trtkey.csv")

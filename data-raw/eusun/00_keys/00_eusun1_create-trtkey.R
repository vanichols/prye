#--last updated 27 may 2026
#--1 dec 2026 changed to new style to match sexy1

load("data/sexy1_trtkey.rda")

sexy1_trtkey


#--want something simple
#--field_id: eusun1
#--sea_name: 24/25
#--trt_name:
#--trt_desc

#--free form description, but using commas with crop, planting season, relevant treatment descriptions


library(readxl)
library(tidyverse)

rm(list = ls())


# 1. raw data -------------------------------------------------------------

#--eusun1
d1 <-
  read_excel("data-raw/eusun/00_keys/Eusun-treatments-from-Casandra.xlsx", skip = 2) |>
  select(trt_raw = Treatment) |>
  distinct()


# 2. trt names ------------------------------------------------------------

#--the treatment names are nonsense, make new ones

d2 <-
  d1 |>
  mutate(trt_desc = case_when(
    trt_raw == "17_West" ~ "Perennial cereal rye (P), planted fall 2024, 24 cm rows, 1/3 plant density (100 pl m-2), no biomass harvest", #---emailed casandra
    trt_raw == "18_West" ~ "Perennial cereal rye (P), planted fall 2024, 24 cm rows, 1/3 plant density (100 pl m-2), one May biomass harvest",
    trt_raw == "17_East" ~ "Perennial cereal rye (P), planted fall 2024, 24 cm rows, full plant density (300 pl m-2), no biomass harvest",
    trt_raw == "18_East" ~ "Perennial cereal rye (P), planted fall 2024, 24 cm rows, full plant density (300 pl m-2), one May biomass harvest")) |>
  mutate(trt_name = case_when(
    trt_raw == "17_West" ~ "p_lowdens", #---emailed casandra
    trt_raw == "18_West" ~ "p_lowdens_bioharv",
    trt_raw == "17_East" ~ "p_normdens",
    trt_raw == "18_East" ~ "p_normdens_bioharv")
  )


# 3. add sea_name and field_id ---------------------------------------------------------------

d3 <-
  d2 |>
  mutate(
    field_id = "eusun1",
    sea_name = "24/25")



# 4. rearrange ------------------------------------------------------------

d4 <-
  d3 |>
  select(field_id,
         sea_name,
         trt_raw,
         trt_name,
         trt_desc) |>
  arrange(trt_name)


# 5. need to add the four plots we got samples from in 25/26 --------------

###################


# done --------------------------------------------------------------------

eusun1_trtkey <- d4

usethis::use_data(eusun1_trtkey, overwrite = TRUE)

eusun1_trtkey %>%
  write_csv("inst/extdata/eusun1_trtkey.csv")

#--make belg1 ergot weighing sheet

#--field_id
#--sea_name
#--trt_name
#--plot
#--sample_desc
#--sample_id

load("data/prye_fieldkey.rda")

rm(list = ls())

library(tidyverse)
library(readxl)
library(writexl)



# 1. treatments -----------------------------------------------------------

load("data/belg1_plotkey.rda")

d1 <-
  belg1_plotkey |>
  mutate(plot = as.character(plot))


# 2. what types of samples ------------------------------------------------

dum <- tibble(sample_desc = c("raw", "sep-ergot", "sep-grain", "sep-darkgr"),
              sample_letter = c("A", "B1", "B2", "B3"))

d2 <- expand_grid(d1, dum)



# 3. make sample_id -------------------------------------------------------

d3 <-
  d2 |>
  mutate(sample_id = paste("0302", plot, sample_letter, sep = "-")) |>
  select(-sample_letter) |>
  mutate(weight_in_grams = NA)


# write weighing sheet ----------------------------------------------------------------

d3 |>
  write_xlsx("data-raw/belg/ergot/WEIGHING-SHEET_belg1-2026-ergot-samples.xlsx")


# write label sheet ----------------------------------------------------------------

d3 |>
  select(-weight_in_grams) |>
  write_xlsx("data-raw/belg/ergot/LABELS_belg1-2026-ergot-samples-for-WUR.xlsx")



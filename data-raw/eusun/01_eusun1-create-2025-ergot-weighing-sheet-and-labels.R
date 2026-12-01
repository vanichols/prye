#--recreating eusun1 ergot weighing sheet

#--field_id
#--sea_name
#--trt_name
#--plot
#--sample_desc
#--sample_id


rm(list = ls())

library(tidyverse)
library(readxl)
library(writexl)


# 1. cheat and start with data from cecilie ----------------------------------------------------

d1 <-
  read_excel("data-raw/eusun/ergot/Ergot weight flakkebjerg - EUSUN1.xlsx") |>
  janitor::clean_names() |>
  mutate(plot = as.character(plot_id))


# 2. add trt --------------------------------------------------------------

load("data/eusun1_plotkey.rda")

eusun1_plotkey

eusun1_plotkey2 <-
  eusun1_plotkey |>
  filter(sea_name == "24/25")

d2 <-
  d1 |>
  left_join(eusun1_plotkey2 |> select(-block)) |>
  select(field_id, sea_name, trt_name, plot, sample_desc, sample_id) |>
  mutate(weight_in_grams = NA)


# write it ----------------------------------------------------------------

d2 |>
  write_xlsx("data-raw/eusun/ergot/WEIGHING-SHEET_eusun1-ergot-samples-2025.xlsx")

# write label sheet ----------------------------------------------------------------

d2 |>
  mutate(-weight_in_grams) |>
  write_xlsx("data-raw/sexy1/ergot/LABELS_eusun1-ergot-samples-for-WUR-2025.xlsx")




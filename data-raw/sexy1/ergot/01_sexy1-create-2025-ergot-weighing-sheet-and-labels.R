#--recreating sexy1 ergot weighing sheet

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

#--I guess we did all of the treatments in 2025

d1 <-
  read_excel("data-raw/sexy1/ergot/Odrive/Ergot weight flakkebjerg - SEXY1.xlsx") |>
  janitor::clean_names() |>
  mutate(plot = as.character(plot_id))


# 2. add trt --------------------------------------------------------------

load("data/sexy1_plotkey.rda")

sexy1_plotkey2 <-
  sexy1_plotkey |>
  filter(sea_name == "24/25")

d2 <-
  d1 |>
  left_join(sexy1_plotkey2 |> select(-block)) |>
  select(field_id, sea_name, trt_name, plot, sample_desc, sample_id) |>
  mutate(weight_in_grams = NA)



# write it ----------------------------------------------------------------

d2 |>
  write_xlsx("data-raw/sexy1/ergot/WEIGHING-SHEET_sexy1-ergot-samples-2025.xlsx")

# write labels ----------------------------------------------------------------

d2 |>
  select(-weight_in_grams) |>
  write_xlsx("data-raw/sexy1/ergot/LABELS_sexy1-ergot-samples-for-WUR-2025.xlsx")





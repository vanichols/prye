#--recreating sexy2 ergot weighing sheet

#--field_id
#--sea_name
#--trt_name
#--plot
#--sample_desc
#--sample_id


#--field_id = 00 eusun1, 01 sexy1, 02 sexy2, 03 be1
#--sea_name = 01 24/25, 02 25/26

rm(list = ls())

library(tidyverse)
library(readxl)
library(writexl)

#--old one for ref
old <-
  read_excel("data-raw/sexy1/ergot/Odrive/Ergot weight flakkebjerg - SEXY1.xlsx") |>
  janitor::clean_names()


# 1. get the right treatments ---------------------------------------------

load("data/sexy2_plotkey.rda")

d1 <-
  sexy2_plotkey |>
  filter(trt_name %in% c("a", "p", "apmix", "aprows")) |>
  select(-block)

# 2. what types of samples ------------------------------------------------

dum <- tibble(sample_desc = c("raw", "sep-ergot", "sep-grain", "sep-darkgr"),
        sample_letter = c("A", "B1", "B2", "B3"))

d2 <- expand_grid(d1, dum)



# 3. make sample_id -------------------------------------------------------

d3 <-
  d2 |>
  mutate(sample_id = paste("0202", plot, sample_letter, sep = "-")) |>
  select(-sample_letter) |>
  mutate(weight_in_grams = NA)




# write weighing sheet ----------------------------------------------------------------

d3 |>
  write_xlsx("data-raw/sexy2/ergot/WEIGHING-SHEET_sexy2-ergot-samples.xlsx")


# write label sheet ----------------------------------------------------------------

d3 |>
  select(-weight_in_grams) |>
  write_xlsx("data-raw/sexy2/ergot/LABELS_sexy2-ergot-samples-for-WUR.xlsx")



# created           nov 2026
# purpose:          process machine grain and straw yields from sexy2
# last updated:
# notes:            south side of plot 309 is failed, 203 and 212 are failed

library(tidyverse)
library(readxl)
library(lubridate)

rm(list = ls())

#--doesn't hold it's character for plot, ok...
sexy1_plotkey <-
  read_csv("inst/extdata/sexy1_plotkey.csv") |>
  filter(sea_name == "24/25")


#--field_id
#--sea_name
#--trt_name
#--block
#--plot
#--data_type (machine_grain_Mgha, machine_straw_Mgha)
#--value

#--whether it is 2.4 or 2.5 is a bit of a philosophical debate...
plot_size_ha <- 2.4 * 10 / 10000


# 0. emma's data ----------------------------------------------------------

load("data-raw/sexy1/yields_machine/2025_emma-grainyield.rda")
load("data-raw/sexy1/yields_machine/op_yields.rda")
op_yields

#--remove south side of plot 309, remove all 203 and 2012 plots
#--plots 311 and 409 had both sides in this dataset, remove the destructive plot half info
em1 <-
  yield_sexy1 |>
  filter(sheet_name != "20250814_lodging") |>
  filter(!(plot == "309" & plothalf_dir == "s")) |>
  filter(!(plot %in% c("203", "212"))) |> #--failed plots
  filter(!(plot == 311 & plothalf == "a")) |> #--this was the destructive side
  filter(!(plot == 409 & plothalf == "b")) #--this was the destructive side



#--I want it to match sexy2
load("data/sexy2_harvest.rda")
sexy2_harvest



# 1. emma straw --------------------------------------------------------------
names(em1)

#--46 values, perfect as 203 and 212 are failed
s1 <-
  em1 |>
  filter(sheet_name == "20250808_strawyield") |>
  select(trial_loc,
         block,
         season,
         harvest_date,
         plot,
         trt_id,
         contains("straw")) |>
  arrange(plot)

s2 <-
  s1 |>
  mutate(machine_drystraw_Mgha = strawyield_dry_kg / plot_size_ha / 1000)

s3 <-
  s2 |>
  mutate(notes = "Two pass straw removal system",
         name = "machine_drystraw_Mgha") |>
  select(
    field_id = trial_loc,
    sea_name = season,
    harvestdate_ymd = harvest_date,
    block,
    plot,
    name,
    value = machine_drystraw_Mgha,
    notes
  ) |>
  arrange(plot)

s3 |>
  ggplot(aes(as.numeric(plot), value)) +
  geom_col() +
  facet_wrap(~block, scales = "free")


# 2. emma grain yield -----------------------------------------------------

g0 <-
  em1 |>
  filter(sheet_name %in% c("20250808_grainyield"))

g1 <-
  g0 |>
  select(trial_loc,
         season,
         harvest_date,
         plot,
         block,
         trt_id,
         contains("grain"))

g2 <-
  g1 |>
  mutate(machine_drygrain_Mgha = grainyield_dry_ton_ha * 2.5/2.4)

g3 <-
  g2 |>
  mutate(notes = NA,
         name = "machine_drygrain_Mgha") |>
  select(
    field_id = trial_loc,
    sea_name = season,
    harvestdate_ymd = harvest_date,
    plot,
    block,
    name,
    value = machine_drygrain_Mgha,
    notes
  ) |>
  arrange(plot)

#--46 data points, perfect
g3 |>
  ggplot(aes(as.numeric(plot), value)) +
  geom_col() +
  facet_wrap(~block, scales = "free")

# 2. emma tkw, moisture, protein-----------------------------------------------------

t1 <-
  em1 |>
  filter(sheet_name %in% c("20250808_grainyield")) |>
  select(trial_loc,
         season,
         harvest_date,
         plot,
         block,
         trt_id,
         tkv,
         tkw_dry,
         predicted_vand_percent,
         predicted_protein_dry_basis_percent,
         predicted_protein_as_is_percent)

t2 <-
  t1 |>
  mutate(grainmoisture_pct = predicted_vand_percent,
         dryprotein_pct = predicted_protein_dry_basis_percent,
         tkw_g = tkv) |>
  select(field_id = trial_loc,
         sea_name = season,
         harvestdate_ymd = harvest_date,
         plot,
         block,
         tkw_g,
         grainmoisture_pct,
         dryprotein_pct)

t3 <-
  t2 |>
  pivot_longer(tkw_g:dryprotein_pct) |>
  mutate(notes = NA)

#--46x3=138 data points, perfect
t3 |>
  ggplot(aes(as.numeric(plot), value)) +
  geom_col() +
  facet_grid(name~block, scales = "free")


# 4. combine --------------------------------------------------------------

d1 <-
  t3 |>
  bind_rows(g3) |>
  bind_rows(s3) |>
  arrange(plot, name) |>
  select(-block)

#--Make the missing plots NAs explictly
grid <- expand_grid(sexy1_plotkey, name = unique(d1$name))

d2 <-
  grid %>%
  mutate(plot = as.character(plot)) |>
  left_join(d1, by = c("field_id", "sea_name", "plot", "name"))

#--add notes to failed plots
d3 <-
  d2 |>
  mutate(notes = ifelse(plot %in% c("203", "212"), "Failed plot due to no annual rye planted", notes)) |>
  select(-block, -trt_name) |>
  select(field_id, sea_name, harvestdate_ymd, plot, name, value, notes)


# write it ----------------------------------------------------------------

sexy1_harvest <-  d3

usethis::use_data(sexy1_harvest, overwrite = TRUE)

sexy1_harvest %>%
  write_csv("inst/extdata/sexy1_harvest.csv")


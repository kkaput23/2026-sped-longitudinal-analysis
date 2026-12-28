# sped_enrollment_fy20
# last updated by Krista Kaput on 2026-02-18
# updated 2026-12-22: added the preschool adjustment described in the
# "Who Pays for Special Education? Districts, Mostly." post. The FY20 CCD
# idea_count covers ages 3-21; the FY21-FY23 school-age counts start with
# 5-year-olds in kindergarten and leave out younger children.
# sped_enroll_fy20 is now the ADJUSTED count, so every downstream script picks
# it up without changes. The raw count is kept as sped_enroll_fy20_unadjusted.

# This script clean the fy20 special education enrollment data

# load ---------------------------------

options(scipen = 999)

library(tidyverse)

# Which preschool share to remove from the FY20 counts:
#   "share_1920" 2019-20 share of ages 3-5. Reproduces the published tables
#                exactly, but in some states it also removes 5-year-old kindergartners,
#                who ARE counted in FY21-FY23
#   "share_2021" 2020-21 share, ages 3-5 not in kindergarten. Same definition
#                as FY21-FY23, but from the first COVID fall, when preschool
#                counts were probably low
#   "none"       no adjustment (what this script did before 2026-12-22)
preschool_method <- "share_1920"

stopifnot(preschool_method %in% c("share_1920", "share_2021", "none"))

# creates sped_preschool_share (adjust the path if your scripts live elsewhere)
source("sped_preschool_share_by_state.R")

# load the special education FY20 enrollment
sped_enroll_fy20_raw <- read_csv("sped-data/raw/ccd_lea_2_89_1920_l_1a_082120.csv")

# Clean the FY20 data -----
sped_enroll_fy20_clean <- sped_enroll_fy20_raw |>
  rename_with(tolower) |>
  rename(state = "statename",
         district = lea_name,
         dist_id = leaid,
         sped_enroll_fy20_unadjusted = idea_count) |>
  mutate(dist_id = str_pad(dist_id, width = 7, side = "left", pad = "0"),
         # the first two digits of the NCES LEA ID are the state FIPS code
         state_fips = str_sub(dist_id, 1, 2),
         # safeguard: missing counts are blank in this file, but other federal
         # files use negative codes, so never treat a negative as a count
         sped_enroll_fy20_unadjusted = if_else(sped_enroll_fy20_unadjusted < 0, NA_real_,
                                               as.numeric(sped_enroll_fy20_unadjusted))) |>
  left_join(select(sped_preschool_share, state_fips, preschool_share_1920, preschool_share_2021),
            by = "state_fips") |>
  # Outlying areas and BIE/DoD have no state share and come out NA. None are
  # in the analysis.
  # Rounded to whole students, which is what the published tables use
  mutate(sped_enroll_fy20_share_1920 = round(sped_enroll_fy20_unadjusted * (1 - preschool_share_1920)),
         sped_enroll_fy20_share_2021 = round(sped_enroll_fy20_unadjusted * (1 - preschool_share_2021)),
         sped_enroll_fy20 = case_when(
           preschool_method == "share_1920" ~ sped_enroll_fy20_share_1920,
           preschool_method == "share_2021" ~ sped_enroll_fy20_share_2021,
           TRUE ~ sped_enroll_fy20_unadjusted)) |>
  select(state, district, dist_id, sped_enroll_fy20, sped_enroll_fy20_unadjusted,
         sped_enroll_fy20_share_1920, sped_enroll_fy20_share_2021)

message("FY20 preschool adjustment: ", preschool_method)

# Export the data ----
write_csv(sped_enroll_fy20_clean, "sped-data/processed/sped-enroll/sped_enroll_fy20_clean.csv")


# Who Pays for Special Education

R scripts for two related analyses of who pays for special education in U.S. school districts:

| Analysis | Years | Run this | Uses |
|---|---|---|---|
| **Hotdish post:** "Who Pays for Special Education? Districts, Mostly." (*Education Hotdish*, September 8, 2026) | FY20–FY23 | `run_post_tables.R` | School-age IEP counts, as published |
| **Paper A, RQ3:** first-pass district tables | FY20–FY24 | `run_paper_a_tables.R` | Ages 3–21 IEP counts in every year |

The two are separate. Nothing in the Paper A scripts changes the post's numbers.

Last updated: December 28, 2026

## Status

**Post.** The scripts reproduce the published analysis from the raw data: 3,448 districts, 21 states, and all 32 figures in Tables 1 and 2, to the dollar. The scripts were run from start to finish on the raw data on December 22, 2026, and the 12 behind the post were rerun on December 28. A separate rebuild in Python gave the same tables. With the preschool adjustment turned off, the pipeline also reproduces three older summary CSVs (`no_cpi`, `summary` and `consistent21`).

**Paper A.** The scripts ran from start to finish on the raw data on December 28, 2026. A separate rebuild in Python gave the same sample and matched the overall results, the results without California, and the poverty, locale and size figures for FY24. The tables are a first pass, not final results.

**NCES's final FY23 finance file doesn't change the post.** The post uses the provisional file (1a). In the final file (2a), special education spending, state revenue and IDEA revenue are the same for all 3,448 districts.

## How to run

1. Put the scripts in the folder that contains `sped-data/`.
2. Put the raw files listed below in `sped-data/raw/`.
3. Set that folder as the R working directory.
4. For the post, run `source("run_post_tables.R")` and look for `MATCH`. If the tables don't match, the script lists the figures that differ.
5. For Paper A, run `source("run_paper_a_tables.R")`. It doesn't need the post scripts to run first.

Packages needed: `tidyverse` and `readxl`. Both run files create the output folders they need.

## Scripts

**Paper A (new, December 28, 2026)**

| Script | What it does |
|---|---|
| `run_paper_a_tables.R` | Runs the three scripts below, in order |
| `paper_a_panel_fy20_fy24.R` | Builds the FY20–FY24 district panel from the raw finance and IEP files, with CPI-U and BEA multipliers to FY24 dollars |
| `paper_a_district_characteristics.R` | Builds a separate file of child poverty, locale and size, matched by district ID and year |
| `paper_a_tables_fy20_fy24.R` | Picks the sample and builds the tables: overall, by state, leaving states out, and by poverty, locale and size |

**Post**

| Script | What it does |
|---|---|
| `run_post_tables.R` | Runs the 12 scripts the post needs, in order |
| `sped_district_expenditure_fy20.R`, `sped_district_expenditures_fy21.R`, `_fy22.R`, `_fy23.R` | Clean special education spending for each year |
| `sped_dist_revenue_long.R` | Cleans revenue for all four years |
| `sped_enroll_fy20.R`, `_fy21.R`, `_fy22.R`, `_fy23.R` | Clean IEP counts. FY20 applies the preschool adjustment |
| `sped_preschool_share_by_state.R` | Preschool and total IEP counts by state, from NCES Digest Table 204.70 |
| `sped_disproportionality_fy20_fy23.R` | Joins spending, revenue and IEP counts into one panel |
| `sped_cpi_multiplier.R` | CPI-U multipliers to FY23 dollars |
| `sped_post_tables_fy20_fy23.R` | Builds Tables 1 and 2, checks them against the post, and runs the sensitivity checks |

The other scripts are earlier or side analyses. The post's tables don't need them.

**Changed on December 28, 2026:** `run_post_tables.R` now creates missing output folders, and a header comment in `sped_district_expenditures_fy21.R` now lists South Carolina as a seventh missing state. Neither changes a result.

## Raw files needed in `sped-data/raw/`

| File | Used for | Post | Paper A |
|---|---|---|---|
| `sdf20_1a 2.csv`, `sdf21_1a.csv`, `sdf22_1a.csv` | District finance (F-33), FY20–FY22 | Yes | Yes |
| `sdf23_1a.csv` | District finance, FY23 provisional | Yes | |
| `sdf23_2a_2.txt` | District finance, FY23 final | | Yes |
| `sdf24_1a.zip` or `sdf24_1a.txt` | District finance, FY24 provisional | | Yes |
| `ccd_lea_2_89_1920_l_1a_082120.csv` | FY20 IEP counts | Yes | Yes |
| `bchildcountandedenvironmentlea2020-21.csv`, `bchildcountandedenvironmentlea2021-22.csv`, `bchildcountdisabilitycategorylea2022-23.csv` | FY21–FY23 IEP counts | Yes | Yes |
| `bchildcountdisabilitycategorylea2023-24.csv` | FY24 IEP counts | | Yes |
| `fy23 cpi calculation.xlsx` | Inflation (CPI-U) | Yes | Yes |
| `ussd19 1.xls`, `ussd20 1.xls`, `ussd21 1.xls`, `ussd22 1.xls`, `ussd23 2.xls` | Child poverty (Census SAIPE), 2019–2023 | | Yes |
| `EDGE_GEOCODE_PUBLICLEA_1920.xlsx` | District locale (NCES EDGE), 2019–20 | | Yes |

The Paper A scripts find each file by the start of its name and stop if they find two matches. Keep either the zip or the txt version of the FY24 file, not both. All files are public.

## Method: the post

**Local obligation** = special education spending (`SE1`) − dedicated state special education revenue (`C05`) − federal IDEA revenue (`C15`). Per-IEP figures divide total dollars by total students with IEPs.

### Which districts are included

1. Drop non-district agencies, all-charter agencies, districts with fewer than 50 students, and districts with no revenue or no special education spending.
2. Drop the 16 jurisdictions with little or no dedicated state special education revenue or unusable data. The list is in `sped_disproportionality_fy20_fy23.R`.
3. Keep districts with usable data in all four years (3,520).
4. Drop districts with fewer than 10 students with IEPs in any year (68 districts).
5. Drop districts with less than $100 in special education spending per IEP in any year (4 districts: Amador County Unified, CA; Caruthersville 18, MO; Kindred 2, ND; Valley City 2, ND).

Result: **3,448 districts**.

Steps 4 and 5 were not in a saved script. They were worked out from the data because they reproduce the post exactly. Krista agreed on December 22, 2026 that they match what she did. The $100 value is a stand-in: any cutoff from about $45 to $255 drops the same four districts.

There is no high-spending cutoff. One above about $168,500 per IEP would change nothing; a lower one would no longer match the post.

### FY20 preschool adjustment

FY20 counts cover ages 3–21. The FY21–FY23 school-age counts start with 5-year-olds in kindergarten and leave out younger children. Each district's FY20 count is reduced in proportion to its state's preschool share, then rounded:

> adjusted count = raw count × (1 − state preschool share)

`preschool_method`, at the top of `sped_enroll_fy20.R`, sets the share:

| Setting | Share removed |
|---|---|
| `"share_1920"` (default) | 2019-20 share. Reproduces the post. |
| `"share_2021"` | 2020-21 share. Uses the same age definition as FY21–FY23. |
| `"none"` | No adjustment. |

### Inflation

Dollars are converted to FY23 dollars using school-year CPI-U averages: 1.165049 (FY20), 1.138837 (FY21), 1.062620 (FY22) and 1.0 (FY23).

## Post results, as published

Dollars per IEP:

| | FY20 | FY21 | FY22 | FY23 | Change |
|---|---|---|---|---|---|
| **Nominal** | | | | | |
| Total | $15,011 | $15,485 | $16,458 | $17,663 | $2,652 |
| State | $4,233 | $4,250 | $4,556 | $4,920 | $687 |
| Federal | $1,739 | $1,714 | $1,881 | $1,934 | $195 |
| Local | $9,039 | $9,521 | $10,020 | $10,809 | $1,770 |
| **FY23 dollars** | | | | | |
| Total | $17,489 | $17,635 | $17,488 | $17,663 | $174 |
| State | $4,932 | $4,840 | $4,842 | $4,920 | -$12 |
| Federal | $2,026 | $1,952 | $1,999 | $1,934 | -$92 |
| Local | $10,531 | $10,843 | $10,648 | $10,809 | $278 |

Changes are differences between the rounded figures, as in the post. Unrounded, the real federal change is -$93 and the local change is +$279.

## Method: Paper A

These choices differ from the post:

- **Student counts:** ages 3–21 in every year, so FY20 needs no preschool adjustment.
- **Finance data:** FY24 is added, and FY23 uses the final file.
- **Dollars:** FY24 dollars, with both CPI-U and the BEA state and local government deflator. Both use July–June averages. The CPI workbook stops at December 2023, so January–June 2024 is typed into the script from BLS and FRED.
- **Sample:** the same districts in all five years.

| Step | Districts | States |
|---|---|---|
| Usable data in all five years | 4,325 | 19 |
| At least 10 students with IEPs every year | 4,199 | 19 |
| At least $100 in special education spending per IEP every year | **4,192** | **19** |

The sample is larger than the post's because small districts' school-age counts are often suppressed when their ages 3–21 total isn't. The 857 added districts hold about 2% of the students. Two of the post's 21 states drop out: Maine (its FY22 counts are flagged as questionable) and Nevada (its FY24 spending is missing).

**District groups are fixed at FY20,** so a district never changes group:

- **Poverty:** fifths of districts within each state, by 2019 child poverty rate. Nine districts have no rate and are left out of the poverty rows only.
- **Locale:** 2019–20. Many more districts change type in the 2023–24 file than in earlier years, mostly from town to rural, so locale shouldn't vary by year.
- **Size:** FY20 enrollment. The size bands are placeholders.

## Paper A results: first pass

Dollars per IEP, FY24 dollars, CPI-U:

| | FY20 | FY21 | FY22 | FY23 | FY24 | Change |
|---|---|---|---|---|---|---|
| Total | $16,477 | $16,938 | $16,951 | $17,053 | $17,282 | $805 |
| State | $4,650 | $4,651 | $4,530 | $4,605 | $4,773 | $123 |
| Federal | $1,918 | $1,876 | $1,944 | $1,868 | $1,773 | -$145 |
| Local | $9,909 | $10,410 | $10,478 | $10,580 | $10,737 | $828 |
| Local share | 60.1% | 61.5% | 61.8% | 62.0% | 62.1% | |

California is about 31% of the students and changes the answer. Without it, the local obligation falls by $573 per IEP and total spending falls by $648.

Output tables are in `sped-data/processed/paper-a/`.

## Cautions


**The real changes depend on the FY20 adjustment.** In 2019-20, states could report 5-year-old kindergartners as preschool or school-age, so the 2019-20 share probably removes some students who are counted in later years.

| Real change per IEP, FY20–FY23 | 2019-20 share (post) | 2020-21 share | Ages 3–21 every year |
|---|---|---|---|
| Total | $174 | $504 | $532 |
| State | -$12 | $81 | $92 |
| Federal | -$92 | -$55 | -$46 |
| Local | $278 | $477 | $485 |
| Districts / states | 3,448 / 21 | 3,448 / 21 | 3,354 / 20 |

- The ages 3–21 version leaves out Maine, whose FY22 totals are flagged for data quality.
- Preschool counts may have been unusually low in fall 2020 because of COVID, which affects the 2020-21 share.
- Maine's FY20 district counts appear to leave out preschoolers already, so the adjustment probably removes too many students there. Maine is 0.6% of the sample, and skipping its adjustment moves the real changes by $7 or less.
- The district share is about 60–62% in every year under all of these methods.

**California has a large effect.** It has about 30% of the students in the sample. Without it, real total spending per IEP falls instead of rising, and the district share is about 55%.

**Check these states before a state deep dive:**

- **Maryland:** the six largest districts report spending drops of 18–23% in FY21, and all 24 Maryland districts in the sample report a drop. Teacher salaries stay about flat, so this looks like a reporting change, but it hasn't been confirmed.
- **Nevada:** Clark County's reported state aid goes from $146 million in FY21 to $498 million in FY22, while spending rises about 7%. Nevada's Pupil-Centered Funding Plan started in 2021-22 and moved local money into a state account, so money that used to count as local now counts as state.
- **California, state revenue:** the share of sampled districts reporting zero drops from 75% in FY22 to 7% in FY23. The cause isn't known. The new amounts are small (about $67 per enrolled student), but they account for about $53 of the $92 pooled increase in state funding under the ages 3–21 method.
- **California, student counts:** the student counts may not be consistent between FY20 and FY21. The ages 3–21 count rises 4.6%, while it falls in 18 of the other 19 states with data. The cause isn't known: the FY20 count may be low, or the FY21 file may be high (it adds up to about 2% more than the state total NCES reports).

**Added with FY24:**

- **Nevada:** FY24 special education spending is flagged missing for every district, though the file shows $0.
- **Nebraska:** state revenue roughly doubles in FY24. A 2023 law, LB 583, raised state reimbursement for special education.
- **Missouri:** in FY21–FY24, 130 to 146 districts in the Paper A sample show $0 in state special education revenue that is flagged as missing, not reported. Their local obligation is overstated. The panel keeps the flags.
- **Virginia:** reported spending falls in FY24, mostly in Fairfax, Loudoun and Alexandria. The cause hasn't been checked.
- **California:** starting in 2023–24, special education mental health money goes directly to districts instead of through regional agencies.

**Check these districts:** Belcourt 7 (ND) and Palisades Park (NJ) have sudden drops in IEP counts. Buellton Union Elementary (CA) and Lincoln County (NV) have very high spending per IEP in at least one year.

**"Local" is a residual.** It includes anything not reported as dedicated state special education revenue or IDEA revenue, such as general state aid and probably COVID relief.

## What has not been checked

- The 2024 report figures ($8,160, $3,388 and $1,578 per IEP) were not reproduced.
- Whether Maryland changed what it reports, and why California's counts and state revenue move the way they do.
- NCES state counts outside the 21 sample states were not all compared with the source page one by one. All 21 sample states were, and the full list sums to the published U.S. totals.
- Older summary CSVs were made before the preschool adjustment. Rerunning the scripts will change their FY20 per-IEP figures. Some counts in the comments are from before it too: in `sped_district_fy20_fy23_analysis.R`, 3,199 districts with a rising local obligation becomes 2,876.

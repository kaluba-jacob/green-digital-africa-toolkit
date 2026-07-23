# ============================================================
# Step 5.2: Heterogeneity Analysis - Pollution Intensity
# Project: green-digital-africa-toolkit
# Purpose: Test if digitalization effect differs by industry pollution level
# Method: Subsample regression by heavy pollution status
# ============================================================

# --------------------------
# 0. Load required packages
# --------------------------
library(dplyr)
library(fixest)

# --------------------------
# 1. Add heavy pollution indicator to our working dataset
# --------------------------
# We get this variable from the full renamed dataset
data_phase1_pollution <- data_phase1 %>%
  left_join(
    data_renamed %>% select(firm_id, year, heavy_pollution = `是否重污染`),
    by = c("firm_id", "year")
  )

# --------------------------
# 2. Split sample into two groups
# --------------------------
# Group 1: Heavy-polluting industries (heavy_pollution == 1)
data_heavy_poll <- data_phase1_pollution %>% filter(heavy_pollution == 1)

# Group 2: Clean industries (heavy_pollution == 0)
data_clean <- data_phase1_pollution %>% filter(heavy_pollution == 0)

# --------------------------
# 3. Run regression on heavy-polluting subsample
# --------------------------
model_heavy <- feols(
  gtfp ~ dbmi + size + lev + roa + top1_holder | firm_id + year,
  data = data_heavy_poll,
  vcov = "cluster"
)

cat("===== Results: Heavy-Polluting Industries =====\n")
summary(model_heavy)

# --------------------------
# 4. Run regression on clean industry subsample
# --------------------------
model_clean <- feols(
  gtfp ~ dbmi + size + lev + roa + top1_holder | firm_id + year,
  data = data_clean,
  vcov = "cluster"
)

cat("\n===== Results: Clean Industries =====\n")
summary(model_clean)

# --------------------------
# 5. Export side-by-side comparison table
# --------------------------
etable(model_heavy, model_clean,
       title = "Table 7: Heterogeneity - Pollution Intensity",
       file = "output/Table7_Heterogeneity_Pollution.csv",
       replace = TRUE)

cat("\n Pollution heterogeneity table saved to: output/Table7_Heterogeneity_Pollution.csv")
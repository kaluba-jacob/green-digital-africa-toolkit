# ============================================================
# Step 5.1: Heterogeneity Analysis - Ownership Type (SOE vs Private)
# Project: green-digital-africa-toolkit
# Purpose: Test if digitalization effect differs by firm ownership
# Method: Subsample regression by soe (1 = state-owned, 0 = private)
# ============================================================

# --------------------------
# 0. Load required packages first (fixes the %>% error)
# --------------------------
library(dplyr)    # provides the %>% pipe operator and data manipulation
library(fixest)   # for fixed effects regression

# --------------------------
# 1. Split sample into two groups
# --------------------------
# Group 1: State-owned enterprises (soe == 1)
data_soe <- data_phase1 %>% filter(soe == 1)

# Group 2: Private firms (soe == 0)
data_private <- data_phase1 %>% filter(soe == 0)

# --------------------------
# 2. Run baseline regression on SOE subsample
# --------------------------
model_soe <- feols(
  gtfp ~ dbmi + size + lev + roa + top1_holder | firm_id + year,
  data = data_soe,
  vcov = "cluster"
)

# Print SOE group results
cat("===== Results: SOE Subsample =====\n")
summary(model_soe)

# --------------------------
# 3. Run baseline regression on Private subsample
# --------------------------
model_private <- feols(
  gtfp ~ dbmi + size + lev + roa + top1_holder | firm_id + year,
  data = data_private,
  vcov = "cluster"
)

# Print Private group results
cat("\n===== Results: Private Subsample =====\n")
summary(model_private)

# --------------------------
# 4. Export side-by-side comparison table
# --------------------------
etable(model_soe, model_private,
       title = "Table 6: Heterogeneity - SOE vs Private Firms",
       file = "output/Table6_Heterogeneity_SOE.csv",
       replace = TRUE)

cat("\n SOE heterogeneity table saved to: output/Table6_Heterogeneity_SOE.csv")

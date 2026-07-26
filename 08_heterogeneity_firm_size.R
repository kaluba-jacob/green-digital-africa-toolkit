# ============================================================
# Step 5.3: Heterogeneity Analysis - Firm Size (Large vs Small)
# Project: green-digital-africa-toolkit
# Purpose: Test if digitalization effect differs by firm size
# Method: Split sample by median firm size, run separate regressions
# ============================================================

# --------------------------
# 0. Load required packages
# --------------------------
library(dplyr)
library(fixest)

# --------------------------
# 1. Calculate median firm size and split sample
# --------------------------
# Find the median value of firm size in the full sample
size_median <- median(data_phase1$size, na.rm = TRUE)
cat("Median firm size (cutoff):", round(size_median, 3), "\n")

# Create size group indicator
# size_group = 1 for large firms (above median), 0 for small firms (below median)
data_size <- data_phase1 %>%
  mutate(size_group = ifelse(size >= size_median, 1, 0))

# Split into two subsamples
data_large <- data_size %>% filter(size_group == 1)
data_small <- data_size %>% filter(size_group == 0)

# --------------------------
# 2. Run regression on large firm subsample
# --------------------------
model_large <- feols(
  gtfp ~ dbmi + lev + roa + age + soe + top1_holder | firm_id + year,
  data = data_large,
  vcov = "cluster"
)

cat("===== Results: Large Firms (Above Median) =====\n")
summary(model_large)

# --------------------------
# 3. Run regression on small firm subsample
# --------------------------
model_small <- feols(
  gtfp ~ dbmi + lev + roa + age + soe + top1_holder | firm_id + year,
  data = data_small,
  vcov = "cluster"
)

cat("\n===== Results: Small Firms (Below Median) =====\n")
summary(model_small)

# --------------------------
# 4. Export side-by-side comparison table
# --------------------------
etable(model_large, model_small,
       title = "Table 8: Heterogeneity - Firm Size",
       file = "output/Table8_Heterogeneity_FirmSize.csv",
       replace = TRUE)

cat("\n Firm size heterogeneity table saved to: output/Table8_Heterogeneity_FirmSize.csv")

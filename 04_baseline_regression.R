# ============================================================
# Step 3: Baseline Regression - Two-Way Fixed Effects Model
# Project: green-digital-africa-toolkit
# Hypothesis: Digital transformation (dbmi) increases green TFP (gtfp)
# Model: Two-way fixed effects (firm + year) with firm controls
# Standard errors: Clustered at firm level (academic best practice)
# ============================================================

# Load fast fixed effects regression package
library(fixest)
data_phase1 <- readRDS("data/data_phase1.rds")

# --------------------------
# 1. Run the baseline regression
# --------------------------
# Formula rule:
# Dependent variable ~ Core variable + Control variables | Fixed Effects
# | firm_id + year  = add both firm fixed effects AND year fixed effects
model_baseline <- feols(
  gtfp ~ dbmi + size + lev + roa + age + soe + top1_holder | firm_id + year,
  data = data_phase1,
  vcov = "cluster"  # Cluster standard errors by firm to correct for autocorrelation
)

# --------------------------
# 2. View full regression results in console
# --------------------------
summary(model_baseline)

# ============================================================
# Step 3.1: Export baseline regression table (corrected version)
# ============================================================

# Export publication-ready regression table to CSV
etable(model_baseline,
       title = "Table 2: Baseline Regression Results",
       file = "output/Table2_Baseline_Regression.csv",
       replace = TRUE)

# Confirmation message
cat(" Baseline regression table saved to: output/Table2_Baseline_Regression.csv")

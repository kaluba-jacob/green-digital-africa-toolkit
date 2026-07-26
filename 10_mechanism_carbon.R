# ============================================================
# Step 6.2: Mechanism Analysis - Carbon Intensity Reduction Channel
# Project: green-digital-africa-toolkit
# Mediator: Carbon emission intensity
# Logic: Digitalization -> lower carbon intensity -> higher green TFP
# Method: Three-step sequential mediation test
# ============================================================

# --------------------------
# 0. Load required packages
# --------------------------
library(dplyr)
library(fixest)

# --------------------------
# 1. Prepare the carbon intensity mediator variable
# --------------------------
# Raw variable: 碳排放强度 = carbon emission intensity
data_phase1_carbon <- data_phase1 %>%
  left_join(
    data_renamed %>% select(firm_id, year, carbon_intensity = `碳排放强度`),
    by = c("firm_id", "year")
  )

# --------------------------
# 2. Step 1: Total effect (baseline, for reference)
# --------------------------
model_c1 <- feols(
  gtfp ~ dbmi + size + lev + roa + soe + top1_holder | firm_id + year,
  data = data_phase1_carbon,
  vcov = "cluster"
)

cat("===== Step 1: Total Effect (Baseline) =====\n")
summary(model_c1)

# --------------------------
# 3. Step 2: Path a - dbmi -> carbon intensity (mediator)
# --------------------------
# Test: Does digital transformation reduce carbon emission intensity?
# We expect a NEGATIVE coefficient for dbmi
model_c2 <- feols(
  carbon_intensity ~ dbmi + size + lev + roa + soe + top1_holder | firm_id + year,
  data = data_phase1_carbon,
  vcov = "cluster"
)

cat("\n===== Step 2: Path a (dbmi -> Carbon Intensity) =====\n")
summary(model_c2)

# --------------------------
# 4. Step 3: Path b + Direct effect
# --------------------------
# Test: Does lower carbon intensity improve green TFP?
# We expect a NEGATIVE coefficient for carbon_intensity (lower intensity = higher gtfp)
# We also expect the dbmi coefficient to shrink after adding the mediator
model_c3 <- feols(
  gtfp ~ dbmi + carbon_intensity + size + lev + roa + soe + top1_holder | firm_id + year,
  data = data_phase1_carbon,
  vcov = "cluster"
)

cat("\n===== Step 3: Direct Effect + Mediator =====\n")
summary(model_c3)

# --------------------------
# 5. Export mediation results table
# --------------------------
etable(model_c1, model_c2, model_c3,
       title = "Table 10: Mechanism Test - Carbon Intensity Channel",
       file = "output/Table10_Mechanism_Carbon.csv",
       replace = TRUE)

cat("\n Carbon intensity mechanism table saved to: output/Table10_Mechanism_Carbon.csv")
# ============================================================
# Step 4.1: Robustness Check - 1% Winsorization
# Project: green-digital-africa-toolkit
# Purpose: Test if baseline results are driven by extreme outliers
# Standard: 1% winsorization (1st and 99th percentile)
# ============================================================

library(dplyr)
library(fixest)
data_phase1 <- readRDS("data/data_phase1.rds")
# --------------------------
# 1. Create a custom winsorization function
# --------------------------
# This function caps extreme values at the specified percentile
winsor <- function(x, lower = 0.01, upper = 0.99) {
  # Calculate cutoff values
  quantiles <- quantile(x, probs = c(lower, upper), na.rm = TRUE)
  # Replace values below lower cutoff with lower cutoff
  x[x < quantiles[1]] <- quantiles[1]
  # Replace values above upper cutoff with upper cutoff
  x[x > quantiles[2]] <- quantiles[2]
  # Return cleaned variable
  return(x)
}

# --------------------------
# 2. Apply winsorization to all continuous variables
# --------------------------
data_winsor <- data_phase1 %>%
  mutate(
    # Apply winsor function to every continuous numeric variable
    across(c(gtfp, dbmi, size, lev, roa, top1_holder), winsor)
  )

# --------------------------
# 3. Re-run baseline regression on winsorized data
# --------------------------
model_winsor <- feols(
  gtfp ~ dbmi + size + lev + roa + soe + top1_holder | firm_id + year,
  data = data_winsor,
  vcov = "cluster"
)

# Show results in console
summary(model_winsor)

# --------------------------
# 4. Export robustness table
# --------------------------
etable(model_winsor,
       title = "Table 3: Robustness - 1% Winsorization",
       file = "output/Table3_Winsorization_robustness.csv",
       replace = TRUE)

cat(" Winsorization robustness table saved to: output/Table3_Winsorization_robustness.csv")

# ============================================================
# Step 4.2: Robustness Check - Lagged Independent Variable
# Project: green-digital-africa-toolkit
# Purpose: Mitigate reverse causality concern (green TFP -> digitalization)
# Method: Use 1-year lagged dbmi as core explanatory variable
# ============================================================

# --------------------------
# 1. Create 1-year lagged digital transformation variable
# --------------------------
# We lag dbmi within each firm (group by firm_id)
# L_dbmi = digital transformation level from the PREVIOUS year
data_lagged <- data_phase1 %>%
  group_by(firm_id) %>%
  mutate(L_dbmi = lag(dbmi, n = 1)) %>%  # n = 1 means 1-year lag
  ungroup()

# --------------------------
# 2. Re-run baseline regression with lagged dbmi
# --------------------------
model_lagged <- feols(
  gtfp ~ L_dbmi + size + lev + roa + soe + top1_holder | firm_id + year,
  data = data_lagged,
  vcov = "cluster"
)

# Show results in console
summary(model_lagged)

# --------------------------
# 3. Export robustness table
# --------------------------
etable(model_lagged,
       title = "Table 4: Robustness - Lagged Independent Variable",
       file = "output/Table4_Lagged_dbmi_robustness.csv",
       replace = TRUE)

cat(" Lagged variable robustness table saved to: output/Table4_Lagged_dbmi_robustness.csv")

# ============================================================
# Step 4.3: Robustness Check - Industry-Year Fixed Effects
# Project: green-digital-africa-toolkit
# Purpose: Control for all industry-specific annual shocks
# Example: industry-specific environmental rules, sector-wide tech trends
# Model: Firm fixed effects + Industry-by-Year fixed effects
# ============================================================

# --------------------------
# 1. Run regression with industry-year fixed effects
# --------------------------
# Syntax note:
# | firm_id + industry^year
# "industry^year" creates a unique fixed effect for every industry-year pair
# This absorbs ALL factors that change at the industry-year level
model_industry_year <- feols(
  gtfp ~ dbmi + size + lev + roa + soe + top1_holder | firm_id + industry^year,
  data = data_phase1,
  vcov = "cluster"
)

# Show full results in console
summary(model_industry_year)

# --------------------------
# 2. Export robustness table
# --------------------------
etable(model_industry_year,
       title = "Table 5: Robustness - Industry-Year Fixed Effects",
       file = "output/Table5_IndustryYear_FE_robustness.csv",
       replace = TRUE)

cat(" Industry-year FE robustness table saved to: output/Table5_IndustryYear_FE_robustness.csv")
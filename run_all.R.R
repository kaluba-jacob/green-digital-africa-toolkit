# ==============================================================================
# 01_data_preparation.R
# ==============================================================================
# Purpose: Clean raw firm panel data, construct core variables,
#          and output final analysis dataset
# Input:  Raw Excel/CSV files in data-raw/
# Output: Cleaned panel data saved to data/cleaned_panel.rds
# Author: kaluba-jacob
# ==============================================================================

# ============================================================
# Step 1.2: Import raw dataset into R
# Project: green-digital-africa-toolkit
# Purpose: Load the raw Excel data and verify it loaded correctly
# ============================================================

# 1. Load the package that can read Excel files
# (readxl is part of the tidyverse, made for importing .xlsx files)
library(readxl)

# 2. Import the Excel file into R and save it as "data2_full"
# Path: data-raw/data2.xlsx  (folder name / file name)
data2_full <- read_excel("data-raw/data2.xlsx")

# 3. Check if the data loaded successfully ----

# 3.1 Show dimensions: number of rows (observations) and columns (variables)
dim(data2_full)

# 3.2 Show the first 6 rows to preview the data
head(data2_full)

# 3.3 Show all column (variable) names
names(data2_full)

# ============================================================
# Step 1.3: Prepare Phase 1 working dataset (2016-2024)
# Project: green-digital-africa-toolkit
# Purpose: Standardize variable names, filter sample period, calculate controls
# ============================================================

# Load data manipulation package
library(dplyr)

# --------------------------
# 1. Rename Chinese variables to standard English names
# --------------------------
# Mapping reference:
# firm_id      = 证券代码 (unique firm stock code identifier)
# gtfp         = 企业绿色全要素生产率 (dependent variable: green total factor productivity)
# dbmi         = 数字化转型指数 (core independent variable: digital transformation index)
# lev          = 资产负债率 (control: firm leverage ratio)
# roa          = 总资产净利润率ROAA (control: return on assets)
# revenue      = 营业收入 (raw data: operating revenue, for calculating firm size)
# founding_date = 成立日期 (raw data: firm founding date, for calculating firm age)
# soe          = 产权性质 (control: state-owned enterprise status)
# top1_holder  = 股权集中指标1 (control: largest shareholder ownership concentration)
# industry     = 所属行业 (control: industry classification)

data_renamed <- data2_full %>%
  rename(
    firm_id = 证券代码,
    gtfp = 企业绿色全要素生产率,
    dbmi = 数字化转型指数,
    lev = 资产负债率,
    roa = 总资产净利润率ROAA,
    revenue = 营业收入,
    founding_date = 成立日期,
    soe = 产权性质,
    top1_holder = 股权集中指标1,
    industry = 所属行业
  )

# --------------------------
# 2. Filter sample to 2016-2024 & calculate control variables
# --------------------------
data_phase1 <- data_renamed %>%
  # Keep only observations between year 2016 and 2024
  filter(year >= 2016 & year <= 2024) %>%
  # Calculate new control variables for regression
  mutate(
    # Firm size = natural logarithm of operating revenue (standard academic practice)
    size = log(revenue + 1), # +1 avoids calculation error if revenue is 0
    
    # Firm age = current year minus firm founding year
    founding_year = as.numeric(substr(founding_date, 1, 4)), # extract year from date text
    age = year - founding_year
  ) %>%
  # Keep only the core variables we need for Phase 1 analysis
  select(firm_id, year, gtfp, dbmi, size, lev, roa, age, soe, top1_holder, industry)

# --------------------------
# 3. Verify the final clean dataset
# --------------------------
# Check number of rows (observations) and columns (variables)
dim(data_phase1)

# Preview the first 6 rows to confirm all variables look correct
head(data_phase1)

# Show basic descriptive statistics for all variables
summary(data_phase1)

# ============================================================
# Step 2: Descriptive Statistics Table
# Project: green-digital-africa-toolkit
# Purpose: Create Table 1 summary stats for empirical paper
# Output: Saved to output/ folder for Word and GitHub
# ============================================================

# 1. Install package if you don't have it (run once)
# install.packages("psych")

# 2. Load package for professional descriptive statistics
library(psych)

# --------------------------
# 3. Prepare variables for summary
# --------------------------
# We only keep numeric analysis variables (drop ID, year, industry text)
desc_data <- data_phase1 %>%
  select(gtfp, dbmi, size, lev, roa, age, soe, top1_holder)

# --------------------------
# 4. Calculate descriptive statistics
# --------------------------
# vars = number of variables
# n = valid observations
# mean = average value
# sd = standard deviation (dispersion)
# median = middle value
# min / max = minimum / maximum value
desc_table <- describe(desc_data, fast = TRUE)

# Show the table in your console
print(desc_table)

# --------------------------
# 5. Export table to CSV file (for Word / Excel / GitHub)
# --------------------------
# First create output folder if it doesn't exist
if (!dir.exists("output")) {
  dir.create("output")
}

# Save table as CSV file in output folder
write.csv(desc_table, file = "output/Table1_Descriptive_Stats.csv", row.names = TRUE)

# Print confirmation message
cat(" Descriptive statistics table saved to: output/Table1_Descriptive_Stats.csv")

# ============================================================
# Step 3: Baseline Regression - Two-Way Fixed Effects Model
# Project: green-digital-africa-toolkit
# Hypothesis: Digital transformation (dbmi) increases green TFP (gtfp)
# Model: Two-way fixed effects (firm + year) with firm controls
# Standard errors: Clustered at firm level (academic best practice)
# ============================================================

# Load fast fixed effects regression package
library(fixest)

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

# ============================================================
# Step 4.1: Robustness Check - 1% Winsorization
# Project: green-digital-africa-toolkit
# Purpose: Test if baseline results are driven by extreme outliers
# Standard: 1% winsorization (1st and 99th percentile)
# ============================================================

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
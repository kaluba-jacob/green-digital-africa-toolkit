# ============================================================
# Step 1.3: Prepare Phase 1 working dataset (2016-2024)
# Project: green-digital-africa-toolkit
# Purpose: Standardize variable names, filter sample period, calculate controls
# ============================================================

# Load data manipulation package
library(dplyr)
data2_full <- readRDS("data/data2_full.rds")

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

if (!dir.exists("data")) dir.create("data")
saveRDS(data_phase1, file = "data/data_phase1.rds")
cat("Cleaned dataset saved: data/data_phase1.rds")
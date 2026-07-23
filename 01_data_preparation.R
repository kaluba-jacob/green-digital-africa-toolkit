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

if (!dir.exists("data")) dir.create("data")
saveRDS(data2_full, file = "data/data2_full.rds")
cat("Raw imported data saved: data/data2_full.rds")

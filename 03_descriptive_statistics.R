# ============================================================
# Step 2: Descriptive Statistics Table
# Project: green-digital-africa-toolkit
# Purpose: Create Table 1 summary stats for empirical paper
# Output: Saved to output/ folder for Word and GitHub
# ============================================================

# 1. Install package if you don't have it (run once)
# install.packages("psych")

# 2. Load package for professional descriptive statistics
library(dplyr)
library(psych)
data_phase1 <- readRDS("data/data_phase1.rds")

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
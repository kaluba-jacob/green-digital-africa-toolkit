# ============================================================
# Step 6.1: Mechanism Analysis - R&D Innovation Channel
# Project: green-digital-africa-toolkit
# Mediator: R&D investment (log-transformed)
# Method: Three-step sequential mediation test
# ============================================================

# --------------------------
# 0. Load required packages
# --------------------------
library(dplyr)
library(fixest)

# --------------------------
# 1. Prepare the mediator variable
# --------------------------
# Add R&D investment data to our working dataset
# Raw variable: 研发投入金额 = R&D expenditure
data_phase1_mediator <- data_phase1 %>%
  left_join(
    data_renamed %>% select(firm_id, year, rd_input = `研发投入金额`),
    by = c("firm_id", "year")
  ) %>%
  # Calculate log R&D (standard practice for skewed financial variables)
  mutate(rd = log(rd_input + 1))

# --------------------------
# 2. Step 1: Total effect (baseline, for reference)
# --------------------------
model_med1 <- feols(
  gtfp ~ dbmi + size + lev + roa + soe + top1_holder | firm_id + year,
  data = data_phase1_mediator,
  vcov = "cluster"
)

cat("===== Step 1: Total Effect (Baseline) =====\n")
summary(model_med1)

# --------------------------
# 3. Step 2: Path a - dbmi -> R&D (mediator)
# --------------------------
# Test: Does digital transformation increase R&D investment?
model_med2 <- feols(
  rd ~ dbmi + size + lev + roa + soe + top1_holder | firm_id + year,
  data = data_phase1_mediator,
  vcov = "cluster"
)

cat("\n===== Step 2: Path a (dbmi -> R&D) =====\n")
summary(model_med2)

# --------------------------
# 4. Step 3: Path b + Direct effect (dbmi + R&D -> gtfp)
# --------------------------
# Test: Does R&D improve green TFP? Does dbmi coefficient shrink?
model_med3 <- feols(
  gtfp ~ dbmi + rd + size + lev + roa + soe + top1_holder | firm_id + year,
  data = data_phase1_mediator,
  vcov = "cluster"
)

cat("\n===== Step 3: Direct Effect + Mediator =====\n")
summary(model_med3)

# --------------------------
# 5. Export mediation results table
# --------------------------
etable(model_med1, model_med2, model_med3,
       title = "Table 9: Mechanism Test - R&D Innovation Channel",
       file = "output/Table9_Mechanism_RD.csv",
       replace = TRUE)

cat("\n R&D mechanism table saved to: output/Table9_Mechanism_RD.csv")

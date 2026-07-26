# Analysis Plan: Green Digital Africa Toolkit

## Project Objective

Evaluate how digital business model innovation (DBMI) drives green total factor productivity (GTFP) in Chinese listed industrial firms, and derive transferable, actionable strategies for African manufacturing and mining SMEs.

---

## Project Status

| Phase | Status |
| :--- | :--- |
| **Phase 1 – Baseline & Robustness** | ✅ Completed |
| **Phase 2 – Heterogeneity Analysis** | ✅ Completed |
| **Phase 3 – Mechanism Analysis** | ✅ Completed |
| **Phase 4 – Advanced Extensions** | ⏳ Planned for future updates |

---

## Full Analysis Pipeline

### Phase 1: Baseline Empirical Analysis ✅ Completed

#### 1. Data Preparation

**Scripts**: `01_data_preparation.R`, `02_clean_data.R`

- Import raw panel dataset of Chinese listed industrial firms
- Standardize variable names from Chinese to English
- Filter sample to 2016–2024
- Construct core variables:
  - **Dependent**: `gtfp` — Green total factor productivity
  - **Core independent**: `dbmi` — Digital business model innovation index
  - **Controls**: firm size, leverage, ROA, SOE status, ownership concentration, firm age
- Working dataset: `data_phase1` (in memory)

#### 2. Descriptive Statistics

**Script**: `03_descriptive_statistics.R`

- Summary statistics table (N, mean, SD, min, median, max) for all core variables
- **Output**: `output/Table1_Descriptive_Stats.csv`

#### 3. Baseline Regression

**Script**: `04_baseline_regression.R`

- **Model**: Two-way fixed effects (firm FE + year FE)
- **Standard errors**: Clustered at the firm level
- **Output**: `output/Table2_Baseline_Regression.csv`

#### 4. Robustness Checks

**Script**: `05_robustness_checks.R`

Three standard robustness tests:

1. **1% Winsorization** — caps extreme values to rule out outlier bias
2. **Lagged independent variable** — mitigates reverse causality concerns
3. **Industry-year fixed effects** — absorbs all sector-level time-varying shocks

- **Output**: Tables 3, 4, 5 in `output/`

---

### Phase 2: Heterogeneity Analysis ✅ Completed

**Goal**: Identify boundary conditions — for which types of firms does digitalization drive green productivity gains?

**Method**: Subsample regressions with full baseline specification

#### 5.1 Ownership Type

**Script**: `06_heterogeneity_soe.R`

- **Split**: State-owned enterprises vs Private firms
- **Output**: `output/Table6_Heterogeneity_SOE.csv`

#### 5.2 Pollution Intensity

**Script**: `07_heterogeneity_pollution.R`

- **Split**: Heavy-polluting industries vs Clean industries
- **Output**: `output/Table7_Heterogeneity_Pollution.csv`

#### 5.3 Firm Size

**Script**: `08_heterogeneity_firm_size.R`

- **Split**: Above-median size (large) vs Below-median size (small)
- **Output**: `output/Table8_Heterogeneity_FirmSize.csv`

---

### Phase 3: Mechanism (Mediation) Analysis ✅ Completed

**Goal**: Identify causal channels — how does digitalization improve green TFP?

**Method**: Three-step sequential mediation framework

#### 6.1 R&D Innovation Channel

**Script**: `09_mechanism_rd.R`

- **Mediator**: Logarithm of firm R&D expenditure
- **Proposed channel**: Digitalization → higher R&D investment → technological progress → higher green TFP
- **Output**: `output/Table9_Mechanism_RD.csv`

#### 6.2 Carbon Intensity Reduction Channel

**Script**: `10_mechanism_carbon.R`

- **Mediator**: Firm-level carbon emission intensity
- **Proposed channel**: Digitalization → lower carbon intensity → higher measured green TFP
- **Output**: `output/Table10_Mechanism_Carbon.csv`

---

### Phase 4: Advanced Extensions ⏳ Planned

The following modules are planned for future versions of the toolkit:

#### 7. Endogeneity & Advanced Robustness

- Instrumental variable approach for causal identification
- Placebo permutation test
- Alternative GTFP calculation method as replacement dependent variable
- Alternative digitalization measurement

#### 8. Additional Heterogeneity Dimensions

- Regional digital infrastructure level
- Heavy industry vs light industry classification
- Firm life cycle stage

#### 9. Spatial Econometric Analysis

- Geographic and economic distance spatial weight matrices
- Spatial Durbin Model (SDM) for spatial spillover effects
- Local spatial autocorrelation analysis

#### 10. African SME Translation Framework

- Calibration of large-firm results to SME scale
- Tiered digital-green adoption pathways
- Cost-benefit simulation for typical African manufacturing / mining SMEs
- Plain-language implementation guide for practitioners

---

## Reproducibility Notes

- Scripts must be run in numerical order. Scripts 03–10 depend on datasets created by scripts 01 and 02.
- For one-click full reproduction, run `run_all.R`.
- Raw data file (`data2.xlsx`) is not tracked by Git for privacy reasons and must be placed in `data-raw/` locally.
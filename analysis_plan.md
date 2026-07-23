# Analysis Plan: Green Digital Africa Toolkit

## Project Objective
Evaluate how digital business model innovation (DBMI) drives green total factor productivity (GTFP) in Chinese listed industrial firms, and derive transferable, actionable strategies for African manufacturing and mining SMEs.

---

## Full Analysis Pipeline

### 1. Data Preparation
**Script**: `R/01_data_preparation.R`
- Import raw panel dataset of Chinese listed industrial firms
- Standardize variable names and merge financial, patent and digitalization data
- Handle missing values and drop invalid observations
- Winsorize all continuous variables at 1% / 99% level
- Construct core variables:
  - Dependent: Green total factor productivity (GTFP, SBM-ML method)
  - Core independent: Digital business model innovation (DBMI) index
  - Controls: firm size, age, leverage, ROA, ownership type, industry
- Save cleaned final dataset to `data/cleaned_panel.rds`

### 2. Descriptive Statistics & Diagnostics
**Script**: `R/02_descriptive_stats.R`
- Summary statistics table (N, mean, SD, min, median, max)
- Pearson correlation matrix
- VIF test for multicollinearity
- Time trend plots of DBMI and GTFP by industry
- All results exported to `output/tables/` and `output/figures/`

### 3. Baseline Regression
**Script**: `R/03_baseline_regression.R`
- Two-way fixed effects model (firm fixed effects + year fixed effects)
- Benchmark test: impact of DBMI on GTFP
- Standard errors clustered at firm level
- Output formatted publication-style regression table

### 4. Mechanism / Mediation Analysis
**Script**: `R/04_mechanism_analysis.R`
Test three transmission channels:
1.  Green technology innovation (R&D intensity, green patent output)
2.  Energy and carbon efficiency improvement
3.  Resource allocation optimization
- Parallel multiple mediation model with Bootstrap inference

### 5. Heterogeneity Analysis
**Script**: `R/05_heterogeneity.R`
Subsample tests by:
- Firm ownership (SOE vs private)
- Industry type (heavy industry vs light industry)
- Regional digital infrastructure level
- Extract implications for African SME context

### 6. Spatial Econometric Analysis
**Script**: `R/06_spatial_analysis.R`
- Construct geographic and economic distance spatial weight matrices
- Spatial Durbin Model (SDM) to test spatial spillover effects
- Local spatial autocorrelation (LISA) maps of green innovation efficiency
- Implications for industrial cluster policy in Africa

### 7. Robustness & Endogeneity
**Script**: `R/07_robustness.R`
- Replace dependent variable (alternative GTFP calculation)
- Replace core independent variable
- Lagged independent variable for reverse causality
- Instrumental variable approach
- Placebo permutation test

### 8. African SME Translation Framework
**Script**: `R/08_sme_translation.R`
- Calibrate large-firm results to SME scale
- Develop tiered digital-green adoption pathways
- Cost-benefit simulation for typical African manufacturing / mining SMEs
- Output plain-language implementation guide to `docs/sme_implementation_guide.md`
# Green Digital Africa Toolkit

**Author:** kaluba-jacob  
**Date:** July 2026

## 1. Project Overview

This repository contains the complete reproducible econometric analysis code for the **"Green Digital Africa"** empirical research project.

The study investigates the impact of **Digital Business Model Innovation** on **Green Total Factor Productivity (GTFP)** using a panel dataset of Chinese listed firms from 2016 to 2024.

The full analysis pipeline includes three standard phases of empirical research:
- **Phase 1**: Data cleaning, variable construction, baseline regression, and robustness checks
- **Phase 2**: Heterogeneity analysis (boundary conditions of the effect)
- **Phase 3**: Mechanism analysis (mediation channels)

## 2. Project Structure
```
The project follows a modular, beginner-friendly RStudio structure with clear separation of raw data, analysis scripts, and output tables. Scripts are numbered in the order they should be run.
green-digital-africa-toolkit/
│
├── run_all.R # One-click master script: runs full analysis
├── 01_data_preparation.R # Step 1: Import raw data, rename variables
├── 02_clean_data.R # Step 2: Filter sample, build control variables
├── 03_descriptive_statistics.R # Step 3: Table 1 - Descriptive statistics
├── 04_baseline_regression.R # Step 4: Table 2 - Baseline TWFE regression
├── 05_robustness_checks.R # Step 5: Tables 3-5 - Three robustness tests
├── 06_heterogeneity_soe.R # Step 6.1: Table 6 - SOE vs Private heterogeneity
├── 07_heterogeneity_pollution.R # Step 6.2: Table 7 - Pollution intensity heterogeneity
├── 08_heterogeneity_firm_size.R # Step 6.3: Table 8 - Firm size heterogeneity
├── 09_mechanism_rd.R # Step 7.1: Table 9 - R&D innovation mechanism
├── 10_mechanism_carbon.R # Step 7.2: Table 10 - Carbon intensity mechanism
├── analysis_plan.md # Theoretical analysis plan
├── green-digital-africa-toolkit.Rproj
├── .gitignore
├── LICENSE
└── README.md # This file
│
├── data-raw/ # (Input) Raw data - NOT tracked by Git
│ └── data2.xlsx # Original dataset with Chinese variable names
│
├── data/ # (Internal) Intermediate cleaned data
│
├── output/ # (Output) All publication-ready tables
│ ├── Table1_Descriptive_Stats.csv
│ ├── Table2_Baseline_Regression.csv
│ ├── Table3_Winsorization_robustness.csv
│ ├── Table4_Lagged_dbmi_robustness.csv
│ ├── Table5_IndustryYear_FE_robustness.csv
│ ├── Table6_Heterogeneity_SOE.csv
│ ├── Table7_Heterogeneity_Pollution.csv
│ ├── Table8_Heterogeneity_FirmSize.csv
│ ├── Table9_Mechanism_RD.csv
│ └── Table10_Mechanism_Carbon.csv
│
└── docs/ # Documentation and supplementary materials
```

## 3. Setup and Dependencies

To replicate the analysis from scratch, you need **R (version 4.0+)** and **RStudio**.

### 3.1 Install Required Packages

Run this command in the R console to install all required libraries:

```r
install.packages(c("readxl", "dplyr", "psych", "fixest"))
```
Package Descriptions:

Package	Purpose
readxl:	Imports raw Excel (.xlsx) data files
dplyr:	Data manipulation, filtering, mutation, and the pipe operator
psych:	Generates standardized descriptive statistics tables
fixest:	High-performance fixed-effects regression with clustered standard errors


## 4. How to Run the Analysis
**Method 1: One-click full reproduction (Recommended)**
Open green-digital-africa-toolkit.Rproj in RStudio to set the working directory automatically.
Place your raw data file data2.xlsx inside the data-raw/ folder.
Open and run run_all.R. All 10 analysis steps will execute sequentially, and all result tables will be saved to the output/ folder automatically.

**Method 2: Step-by-step execution**
Run the scripts in numerical order from 01_data_preparation.R to 10_mechanism_carbon.R. This is recommended if you want to review and understand each step individually.
Important: Scripts depend on objects created by earlier scripts. Always run scripts 01 and 02 first before running any later analysis script.


## 5. Phase 1: Baseline Results & Robustness Checks
Scripts: 01 – 05 | Output: Tables 1 – 5
**Step 1 – Data Preparation (01_data_preparation.R)**
Imports raw data from data-raw/data2.xlsx
Renames all variables from Chinese to standardized English names
Output: data_renamed full dataset in memory

**Step 2 – Sample Cleaning & Variable Construction (02_clean_data.R)**
Filters sample to 2016–2024
Constructs core control variables:
size: Logarithm of total operating revenue
lev: Leverage ratio (total liabilities / total assets)
roa: Return on assets
soe: State-owned enterprise dummy
top1_holder: Largest shareholder ownership concentration

**Step 3 – Descriptive Statistics (03_descriptive_statistics.R)**
Reports mean, standard deviation, median, min, and max for all core variables
Output: Table1_Descriptive_Stats.csv

**Step 4 – Baseline Regression (04_baseline_regression.R)**
Model: Two-way fixed effects (firm fixed effects + year fixed effects)
Dependent variable: gtfp (Green Total Factor Productivity)
Core independent variable: dbmi (Digital Business Model Innovation index)
Standard errors: Clustered at the firm level
Output: Table2_Baseline_Regression.csv
Output: data_phase1 final analysis dataset

**Step 5 – Robustness Checks (05_robustness_checks.R)**
Three standard robustness tests to validate the baseline result:
Table	    Test	                       Purpose
Table 3	  1% Winsorization	           Caps extreme values at the 1st and 99th percentile to rule out outlier bias
Table 4	  Lagged independent variable	 Uses 1-year lagged dbmi to mitigate reverse causality concerns
Table 5	  Industry-year fixed effects	 Adds industry-by-year FE to absorb all sector-level time-varying shocks


## 6. Phase 1 Key Findings
Digital business model innovation has a consistent positive effect on green total factor productivity.
The positive relationship is not driven by extreme outliers.
Reverse causality is not a major concern: previous-year digitalization significantly predicts current-year green productivity at the 1% statistical level.
The result remains directionally robust even after controlling for all industry-specific annual shocks.


## 7. Phase 2: Heterogeneity Analysis
Scripts: 06 – 08 | Output: Tables 6 – 8
This phase tests whether the digitalization effect differs across firm types, revealing the boundary conditions of the core finding. All tests use subsample regressions with the full baseline model specification.

**Step 6.1 – Ownership Type (06_heterogeneity_soe.R)**
Split: State-owned enterprises (soe == 1) vs Private firms (soe == 0)
Output: Table6_Heterogeneity_SOE.csv

**Step 6.2 – Pollution Intensity (07_heterogeneity_pollution.R)**
Split: Heavy-polluting industries vs clean industries
Output: Table7_Heterogeneity_Pollution.csv

**Step 6.3 – Firm Size (08_heterogeneity_firm_size.R)**
Split: Above-median size (large firms) vs below-median size (small firms)
Output: Table8_Heterogeneity_FirmSize.csv


## 8. Phase 2 Key Findings
The positive green productivity effect of digital transformation is not universal. It is concentrated in:
Private firms (no significant effect found in state-owned enterprises)
Clean industries (no significant effect found in heavy-polluting sectors)
Small firms (no significant effect found in large corporations)
Theoretical implication: Digital transformation delivers stronger marginal green gains for firms with lower baseline operational efficiency, more flexible decision-making, and stronger market incentives. Firms with entrenched bureaucratic or industrial structures do not realize measurable green benefits from general digital investment.


## 9. Phase 3: Mechanism (Mediation) Analysis**
Scripts: 09 – 10 | Output: Tables 9 – 10
This phase tests how digital transformation affects green TFP by identifying underlying causal channels. All tests use the standard three-step sequential mediation framework.

**Step 7.1 – R&D Innovation Channel (09_mechanism_rd.R)**
Mediator: Logarithm of firm R&D expenditure
Proposed logic: Digitalization → higher R&D investment → better green technology → higher green TFP
Step	    Specification	Expected sign
Step 1	  gtfp ~ dbmi + controls | firm_id + year	        dbmi > 0 (total effect)
Step 2	  rd ~ dbmi + controls | firm_id + year	          dbmi > 0 (path a)
Step 3	  gtfp ~ dbmi + rd + controls | firm_id + year	  rd > 0; dbmi shrinks (path b + direct effect)

**Step 7.2 – Carbon Intensity Reduction Channel (10_mechanism_carbon.R)**
Mediator: Firm-level carbon emission intensity
Proposed logic: Digitalization → lower carbon intensity → higher measured green TFP

Step	   Specification	                                               Expected sign
Step 1	 gtfp ~ dbmi + controls | firm_id + year	                     dbmi > 0 (total effect)
Step 2	 carbon_intensity ~ dbmi + controls | firm_id + year	         dbmi < 0 (path a)
Step 3	 gtfp ~ dbmi + carbon_intensity + controls | firm_id + year	   carbon_intensity < 0; dbmi shrinks


## 10. Phase 3 Key Findings
R&D channel (partial support): Digital transformation significantly increases firm R&D investment (path a confirmed). However, general R&D spending does not translate into measurable short-term improvements in green TFP, consistent with the well-known long time lag of R&D productivity effects.
Carbon intensity channel (not supported): Neither the effect of digitalization on carbon intensity nor the effect of carbon intensity on green TFP is statistically significant in this sample.
Research implication: The green productivity gains from digital business model innovation operate primarily through channels other than general R&D and direct carbon reduction — likely through operational optimization, supply chain efficiency, and management quality improvement.


## 11. Reproducibility Notes
Missing data: R&D and carbon emission variables have more missing values than standard financial variables. A drop in observation count in mechanism regressions is normal and expected.
Collinearity warning: The age variable is automatically dropped in two-way fixed effects models. This is mathematically expected and not a bug — firm age is perfectly collinear with firm fixed effects plus year fixed effects.
Singletons: Some observations are automatically removed because they have only one data point per fixed-effect group. This is standard behavior in fixed-effects estimation.


## 12. Summary of All Empirical Phases
Phase	       Research Focus	                                Scripts	   Output Tables
Phase 1	     Baseline regression & robustness checks	      01 – 05	   Tables 1, 2, 3, 4, 5
Phase 2	     Heterogeneity analysis (boundary conditions)	  06 – 08	   Tables 6, 7, 8
Phase 3	     Mechanism tests (mediation channels)	          09 – 10	   Tables 9, 10


## 13. Data Source & Confidentiality
Important: The raw data file data2.xlsx is not included in this public repository.
The data originates from standard Chinese corporate financial databases and contains proprietary firm identifiers.
To replicate the analysis, you must place your own copy of the raw file in the data-raw/ directory, matching the variable format expected by the scripts.
The .gitignore file is configured to prevent accidental upload of raw data files.


## 14. License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.
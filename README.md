# research-project-soas
R source code for my SOAS research project
# Quantitative Micro-Simulation of Pigouvian Animal Product Taxation in the UK

This repository contains the R script pipeline and data architecture for the MSc Economic Policy dissertation: 
**"Corrective Pigouvian Taxation on Animal Products: Environmental Externalities, NHS Health Expenditures, and Revenue Recycling in the UK."**

## Overview & Architecture

The empirical pipeline processes microdata from the UK Living Costs and Food Survey (LCFS, 2022) to estimate optimal statutory Pigouvian taxes across 5 animal commodity groups, simulate behavioral elasticity shifts, and evaluate distributional welfare impacts ($CV_h$) across income deciles under two revenue recycling schemes.

### Execution Order

1. `01_sample_purification.R`: Ingests raw LCFS data (`dvhh` and `dv_set89`), cleans variables, and purifies the baseline animal product demand ledger (`purified_demand_baseline.rds`).
2. `02_tax_engine.R`: Calculates optimal 5-commodity Pigouvian tax vectors ($t^* = MEC_{\text{env}} + MEC_{\text{health}}$) combining DESNZ carbon values and 30-year NHS Markov health externalities.
3. `03_behavioral_cv.R`: Applies baseline retail prices, executes the $5 \times 5$ cross-price Marshallian elasticity matrix ($Q_0 \to Q_1$), and computes Compensating Variation ($CV_h$).
4. `04_revenue_recycling.R`: Simulates Scheme A (Universal Flat Rebate) vs. Scheme B (Targeted Low-Income Rebate for Deciles 1–3) and exports decile welfare summary tables.

## Requirements

- R (v4.3.0 or higher)
- R Packages: `tidyverse`, `haven`, `janitor`

## Data Availability Notice

Due to UK Data Service End User License restrictions, raw `.sav` files (`dvhh_ukanon_2022.sav` and `dv_set89_ukanon_2022.sav`) are not hosted in this repository. Users can access these datasets via the [UK Data Service](https://ukdataservice.ac.uk) and place them in `data/raw/` to replicate the pipeline.

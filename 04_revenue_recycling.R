# ==============================================================================
# SCRIPT 05: REVENUE-RECYCLING REBATE SCHEMES (RQ2 & RQ3)
# ==============================================================================
library(tidyverse)

# 1. LOAD BEHAVIORAL TAX DATA
hh_data <- readRDS("data/processed/behavioral_tax_outcomes.rds")

# 2. DEFINE REBATE PARAMETERS
total_sample_weekly_revenue <- sum(hh_data$total_tax_paid_behavioral)
n_households <- nrow(hh_data)

# Scheme A: Universal Flat Rebate
universal_weekly_rebate <- total_sample_weekly_revenue / n_households

# Scheme B: Targeted Progressive Rebate (Only Deciles 1-4 receive cash)
n_targeted_households <- hh_data %>% filter(income_decile <= 4) %>% nrow()
targeted_weekly_rebate  <- total_sample_weekly_revenue / n_targeted_households

# 3. CALCULATE INDIVIDUAL NET WELFARE IMPACTS
hh_welfare <- hh_data %>%
  mutate(
    # Scheme A Net outcomes
    rebate_universal = universal_weekly_rebate,
    net_tax_universal = total_tax_paid_behavioral - rebate_universal,
    net_pct_universal = (net_tax_universal / gross_income) * 100,
    
    # Scheme B Net outcomes
    rebate_targeted = if_else(income_decile <= 4, targeted_weekly_rebate, 0),
    net_tax_targeted = total_tax_paid_behavioral - rebate_targeted,
    net_pct_targeted = (net_tax_targeted / gross_income) * 100
  )

# 4. EXPORT PROGRESSIVITY SUMMARY FOR EXAMINERS
decile_summary <- hh_welfare %>%
  group_by(income_decile) %>%
  summarize(
    avg_income           = mean(gross_income),
    avg_tax_paid_post_bh = mean(total_tax_paid_behavioral),
    
    # Universal flat results
    net_tax_flat         = mean(net_tax_universal),
    net_pct_flat         = mean(net_pct_universal),
    
    # Targeted results
    net_tax_targeted     = mean(net_tax_targeted),
    net_pct_targeted     = mean(net_pct_targeted)
  )

# 5. SAVE OUTCOMES
saveRDS(hh_welfare, "data/processed/welfare_individual_outcomes.rds")
saveRDS(decile_summary, "data/processed/welfare_decile_summary.rds")

# 6. PRINT RESULTS
cat("\n==================================================================\n")
cat("      SUCCESS: SCRIPT 05 REVENUE-RECYCLING SIMULATION COMPLETE      \n")
cat("==================================================================\n")
cat(sprintf(" Post-Behavioral Sample Weekly Pool:  £%.2f\n", total_sample_weekly_revenue))
cat(sprintf(" Scheme A (Universal Flat Rebate):   £%.2f/week per household\n", universal_weekly_rebate))
cat(sprintf(" Scheme B (Targeted Deciles 1-4):    £%.2f/week per household\n", targeted_weekly_rebate))
cat("==================================================================\n")
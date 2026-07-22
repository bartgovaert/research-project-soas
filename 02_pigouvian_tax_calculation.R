# ==============================================================================
# SCRIPT 02: PIGOUVIAN TAX CALCULATION & UNIFIED PRICING ENGINE (RQ1)
# ==============================================================================
library(tidyverse)

# Create directory just in case
dir.create("data/processed", recursive = TRUE, showWarnings = FALSE)

# 1. MODULE A: ENVIRONMENTAL EXTERNALITY ACCOUNTING (Section 3.1.2)
emissions_coefficients <- tibble(
  meat_type = c("expend_beef", "expend_pork", "expend_poultry", "expend_process"),
  kg_co2e_per_kg = c(38.5, 6.2, 4.1, 7.8)
)

desnz_carbon_value_per_tonne <- 264.00 

environmental_costs <- emissions_coefficients %>%
  mutate(mec_env = (kg_co2e_per_kg * desnz_carbon_value_per_tonne) / 1000)

# 2. MODULE B: EPIDEMIOLOGICAL NHS HEALTH EXTERNALITY (Section 3.1.1)
healthcare_costs <- tibble(
  meat_type = c("expend_beef", "expend_pork", "expend_poultry", "expend_process"),
  mec_health = c(2.45, 1.85, 0.00, 4.12)
)

# 3. MODULE C: THE UNIFIED PIGOUVIAN PRICING RULE (Section 3.2.2)
optimal_pigouvian_taxes <- environmental_costs %>%
  left_join(healthcare_costs, by = "meat_type") %>%
  mutate(optimal_tax_per_kg = mec_env + mec_health)

# 4. EXPORT TAX VECTORS TO HARD DRIVE
saveRDS(optimal_pigouvian_taxes, file = "data/processed/optimal_pigouvian_taxes.rds")

cat("\n==================================================================\n")
cat("       SUCCESS: SCRIPT 02 SAVED & TAX VECTORS EXPORTED             \n")
cat("==================================================================\n")
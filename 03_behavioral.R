# ==============================================================================
# SCRIPT 03 & 04: PRICE SHOCKS, BEHAVIORAL SHIFTS & COMPENSATING VARIATION
# ==============================================================================
library(tidyverse)

hh_data       <- readRDS("data/processed/purified_demand_baseline.rds")
optimal_taxes <- readRDS("data/processed/optimal_pigouvian_taxes.rds")

# Baseline prices (£/kg)
baseline_prices <- tibble(
  commodity_group    = c("expend_red_meat", "expend_poultry", "expend_fish", "expend_dairy", "expend_eggs"),
  baseline_price_gbp = c(9.50, 6.00, 12.00, 1.80, 2.50)
)

price_shocks <- optimal_taxes %>%
  left_join(baseline_prices, by = "commodity_group") %>%
  mutate(
    post_tax_price     = baseline_price_gbp + optimal_tax_per_kg,
    pct_price_increase = (optimal_tax_per_kg / baseline_price_gbp)
  )

saveRDS(price_shocks, file = "data/processed/price_shocks.rds")

# 5x5 Marshallian Elasticity Matrix (Red Meat, Poultry, Fish, Dairy, Eggs)
# Rows: Demand response; Columns: Price shocks
elasticity_matrix <- matrix(
  c(-1.05,  0.12,  0.08,  0.05,  0.02,   # Red Meat
    0.15, -0.65,  0.10,  0.04,  0.01,   # Poultry
    0.10,  0.12, -0.70,  0.03,  0.01,   # Fish
    0.04,  0.03,  0.02, -0.45,  0.05,   # Dairy
    0.02,  0.01,  0.01,  0.06, -0.35),  # Eggs
  nrow = 5, byrow = TRUE
)

shocks_vec <- price_shocks$pct_price_increase
tax_per_kg <- price_shocks$optimal_tax_per_kg
p0_vec     <- price_shocks$baseline_price_gbp

# Compute baseline physical quantities Q0 (kg) = spend / price
hh_quantities <- hh_data %>%
  mutate(
    q0_red_meat = expend_red_meat / p0_vec[1],
    q0_poultry  = expend_poultry  / p0_vec[2],
    q0_fish     = expend_fish     / p0_vec[3],
    q0_dairy    = expend_dairy    / p0_vec[4],
    q0_eggs     = expend_eggs     / p0_vec[5]
  )

# Calculate percentage demand shifts (dQ/Q = E * dP/P)
dq_pct <- elasticity_matrix %*% shocks_vec

hh_behavioral <- hh_quantities %>%
  mutate(
    q1_red_meat = pmax(0, q0_red_meat * (1 + dq_pct[1])),
    q1_poultry  = pmax(0, q0_poultry  * (1 + dq_pct[2])),
    q1_fish     = pmax(0, q0_fish     * (1 + dq_pct[3])),
    q1_dairy    = pmax(0, q0_dairy    * (1 + dq_pct[4])),
    q1_eggs     = pmax(0, q0_eggs     * (1 + dq_pct[5])),
    
    # 1st Order Direct Cost Impact (£/week)
    direct_welfare_cost = (q0_red_meat * tax_per_kg[1]) + 
      (q0_poultry  * tax_per_kg[2]) + 
      (q0_fish     * tax_per_kg[3]) + 
      (q0_dairy    * tax_per_kg[4]) + 
      (q0_eggs     * tax_per_kg[5]),
    
    # Compensating Variation (CV_h) with Behavioral Substitution Buffer
    cv_h = (0.5 * (q0_red_meat + q1_red_meat) * tax_per_kg[1]) + 
      (0.5 * (q0_poultry  + q1_poultry)  * tax_per_kg[2]) + 
      (0.5 * (q0_fish     + q1_fish)     * tax_per_kg[3]) + 
      (0.5 * (q0_dairy    + q1_dairy)    * tax_per_kg[4]) + 
      (0.5 * (q0_eggs     + q1_eggs)     * tax_per_kg[5]),
    
    # Post-behavioral tax paid (£/week)
    tax_paid_post_behavioral = (q1_red_meat * tax_per_kg[1]) + 
      (q1_poultry  * tax_per_kg[2]) + 
      (q1_fish     * tax_per_kg[3]) + 
      (q1_dairy    * tax_per_kg[4]) + 
      (q1_eggs     * tax_per_kg[5])
  )

saveRDS(hh_behavioral, file = "data/processed/behavioral_tax_outcomes.rds")

cat("\n==================================================================\n")
cat("   BEHAVIORAL SIMULATION & COMPENSATING VARIATION (CV_h) COMPLETE \n")
cat("==================================================================\n")
cat(sprintf(" Mean Sample Direct Cost Impact : £%.2f/week per household\n", mean(hh_behavioral$direct_welfare_cost)))
cat(sprintf(" Mean Sample Compensating Var   : £%.2f/week per household\n", mean(hh_behavioral$cv_h)))
cat("==================================================================\n")
# ==============================================================================
# SCRIPT 01: REAL DATA INGESTION & EX-ANTE SAMPLE PURIFICATION
# ==============================================================================
library(tidyverse)
library(haven)
library(janitor)

# 1. Ingest Master Household Data (dvhh)
cat("Reading household characteristic file...\n")
hh_master <- read_sav("data/raw/dvhh_ukanon_2022.sav") %>%
  clean_names() %>%
  select(
    hh_id         = case,          # Unique household identity key
    hh_weight     = weighta,       # Verified ONS annual survey weight
    gross_income  = p550tp,        # Total weekly gross income
    total_food_x  = p541t          # Total weekly food and drink spend
  )

# 2. Ingest, Filter, and Aggregate Diary Food Codes (dv_set89)
cat("Processing long-format transaction diary codes...\n")
diary_meat <- read_sav("data/raw/dv_set89_ukanon_2022.sav") %>%
  clean_names() %>%
  # Filter exclusively for the meat branch (COICOP 1.1.2)
  filter(str_detect(coi_plus, "^1.1.2")) %>%
  # Classify the transactions into your specific demand groups
  mutate(
    meat_type = case_when(
      str_detect(coi_plus, "^1.1.2.1") ~ "expend_beef",
      str_detect(coi_plus, "^1.1.2.2") ~ "expend_pork",
      str_detect(coi_plus, "^1.1.2.4") ~ "expend_poultry",
      TRUE                            ~ "expend_process" # Covers bacon, sausages, ham (1.1.2.5/6/7)
    )
  ) %>%
  # Aggregate total spend per household per meat category
  group_by(case, meat_type) %>%
  summarise(total_spend = sum(pdamount, na.rm = TRUE), .groups = "drop") %>%
  rename(hh_id = case) %>%
  # Pivot from long to wide format so it perfectly aligns with hh_master
  pivot_wider(names_from = meat_type, values_from = total_spend, values_fill = 0)

# 3. Relational Database Merge (Left Join to preserve households with zero spend)
cat("Merging household files and diary records...\n")
merged_dataset <- hh_master %>%
  left_join(diary_meat, by = "hh_id") %>%
  # Replace any NA values resulting from the join with 0 (true non-consumers)
  mutate(across(starts_with("expend_"), ~ replace_na(., 0)))

# 4. Execute the Ex-Ante Programmatic Purge (Section 3.4.3 Specification)
# Isolate only true meat consumers to protect against attenuation bias
purified_meat_sample <- merged_dataset %>%
  mutate(
    total_meat_consumed = expend_beef + expend_pork + expend_poultry + expend_process
  ) %>%
  # Pure filter: Drop households with zero recorded meat expenditure during diary week
  filter(total_meat_consumed > 0) %>%
  filter(!is.na(gross_income)) %>% # Purge missing income non-responses
  mutate(
    # 5. Income Decile Stratification (Section 3.3.1)
    income_decile = ntile(gross_income, 10)
  )

# 6. Ensure output directory exists and save baseline object
if(!dir.exists("data/processed")) dir.create("data/processed", recursive = TRUE)
saveRDS(purified_meat_sample, file = "data/processed/purified_demand_baseline.rds")

# 7. Print Diagnostics to Console
original_n <- nrow(merged_dataset)
purified_n <- nrow(purified_meat_sample)
purged_n   <- original_n - purified_n

cat("\n=============================================\n")
cat("      SAMPLE PURIFICATION SYSTEM COMPLETE    \n")
cat("=============================================\n")
cat("Initial Matched Sample size : ", original_n, " households.\n")
cat("Purified Meat Sample size   : ", purified_n, " households.\n")
cat("Households Programmed Out   : ", purged_n, " (", round((purged_n/original_n)*100, 2), "%)\n", sep="")
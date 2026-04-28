# --------------------------------------------
# Final Project Code
# Authors: Kevin Sigey, Meryem Rafiq
# April 2026
# --------------------------------------------

# --- SETUP AND REPLICABILITY ---
# Note: Note your total script runtime here as per instructions.
# Set a seed for reproducibility of any randomized models (e.g., Random Forest)
set.seed(2)

# Load necessary packages
library(tidyverse)
library(caret)
library(randomForest)
library(xgboost)

# --- LOAD DATA ---
historic_data <- read_csv('historic_property_data.csv')
predict_data  <- read_csv("predict_property_data.csv")
codebook      <- read_csv("codebook.csv")

# --- INITIAL INSPECTION ---
# View the first few rows of the training data and names
head(historic_data)
names(historic_data)
display()

# Check for missing values in every column
na_counts <- colSums(is.na(historic_data))
na_counts[na_counts > 0]

# Check the "Target Variable" (Sale Price)
summary(historic_data$sale_price)

# Drop columns with 10,000+ NAs)
cols_to_remove <- c("char_renovation", "meta_cdu", "char_apts", 
                    "char_tp_plan", "char_tp_dsgn", "char_attic_fnsh", "char_porch")

# Create a clean training set
train_clean <- historic_data %>%
  select(-all_of(cols_to_remove)) %>% # Remove the 'dead weight'
  select(-pid) %>%                   # Remove ID (it doesn't predict price)
  drop_na(sale_price)                 # Ensure target variable has no NAs

# Simple Imputation: Fill remaining NAs with the median for numeric columns
# This prevents the model from crashing
train_clean <- train_clean %>%
  mutate(across(where(is.numeric), ~ifelse(is.na(.), median(., na.rm = TRUE), .)))

# Verify NAs are gone
sum(is.na(train_clean))

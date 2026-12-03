# load packages
library(tidymodels)
library(ranger)
library(readxl)
library(dplyr)
library(plumber)

# import data
superstore <- read_excel(
  "data/superstore_data.xls",
  col_types = c(
    rep("guess", 11),
    "text",
    rep("guess", 9)
  )
)

# select response & predictor variables
superstore_model <- superstore |>
  select(
    Sales, # response 
    Quantity, 
    Discount, 
    `Ship Mode`,
    Segment, 
    Region,
    Category
  )

# create recipe
api_rec <- recipe(
  Sales ~ .,
  data = superstore_train
) |>
  step_novel(all_nominal_predictors())

# create random forest model
api_rf_model <- rand_forest(
  mtry = 1
) |>
  set_engine("ranger") |>
  set_mode("regression")

# create workflow
api_rf_wkf <- workflow() |>
  add_recipe(api_rec) |>
  add_model(api_rf_model)

# Fit the model using the entire dataset
set.seed(18)

final_model <- fit(
  api_rf_wkf,
  data = superstore_model
)


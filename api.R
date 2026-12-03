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
  data = superstore_model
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

# calculate default values (mean of values) for numeric predictors 
default_quantity <- mean(superstore_model$Quantity)
default_discount <- mean(superstore_model$Discount)

# create function to find the most common category by counting how often each category appears and returning the most frequent one
most_common <- function(x) {
  names(
    sort(
      table(x), decreasing = TRUE # largest to smallest counts 
    )
  )[1] # first value = most frequent/common 
}


# calculate default values (most prevalent/common class) for categorical predictors 
default_ship_mode <- most_common(superstore_model$`Ship Mode`)

default_segment <- most_common(superstore_model$Segment)

default_region <- most_common(superstore_model$Region)

default_category <- most_common(superstore_model$Category)

# create prediction endpoint 
# (accepts six predictors & 
# returns predicted Sales value)

#* Predict Sales for a new order
#* @param quantity Quantity of products ordered
#* @param discount Discount applied to order
#* @param ship_mode Shipping method
#* @param segment Type of customer
#* @param region Sales region
#* @param category Product category 
#* @get /pred
function(
    quantity = default_quantity,
    discount = default_discount,
    ship_mode = default_ship_mode,
    segment = default_segment,
    region = default_region,
    category = default_category
) {
  # create new observation
  new_order <- tibble(
    Quantity = as.numeric(quantity),
    Discount = as.numeric(discount),
    `Ship Mode` = as.character(ship_mode),
    Segment = as.character(segment),
    Region = as.character(region),
    Category = as.character(category)
  )
  
  # predict sales
  prediction <- predict(
    final_model,
    new_data = new_order
  )
  
  return(prediction)
}

# create information endpoint 
# (provides info about project)

#* Return project information
#* @get /info
function() {
  list(
    name = "Maya Szymborski",
    github_url = "https://mrszymbo.github.io/FinalProject/"
  )
}

# example API calls: 

# 1. Use all of the default predictor values: 
# http://localhost:8000/pred

# 2. Predict Sales for a Technology order:
# http://127.0.0.1:8000/pred?quantity=5&discount=0.15&ship_mode=Standard%20Class&segment=Consumer&region=South&category=Technology
#
# 3. Predict Sales for a Furniture order:
# http://127.0.0.1:8000/pred?quantity=10&discount=0.50&ship_mode=First%20Class&segment=Corporate&region=South&category=Furniture
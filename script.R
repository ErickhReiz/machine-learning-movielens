if(!require(tidyverse)) install.packages("tidyverse", repos = "http://cran.us.r-project.org")
if(!require(caret)) install.packages("caret", repos = "http://cran.us.r-project.org")

library(tidyverse)
library(caret)

print("Loading data...")
ratings <- read.table("ratings.dat", sep = ":", colClasses = c("integer", "NULL", "integer", "NULL", "numeric", "NULL", "integer"))
colnames(ratings) <- c("userId", "movieId", "rating", "timestamp")

movies <- str_split_fixed(readLines("movies.dat"), "\\::", 3)
colnames(movies) <- c("movieId", "title", "genres")
movies <- as.data.frame(movies, stringsAsFactors = FALSE) %>%
  mutate(movieId = as.integer(movieId))

print("Merging datasets...")
movielens <- left_join(ratings, movies, by = "movieId")

set.seed(1, sample.kind="Rounding") 
test_index <- createDataPartition(y = movielens$rating, times = 1, p = 0.1, list = FALSE)
edx <- movielens[-test_index,]
temp <- movielens[test_index,]

# Make sure userId and movieId in final_holdout_test are also in edx set
final_holdout_test <- temp %>% 
  semi_join(edx, by = "movieId") %>%
  semi_join(edx, by = "userId")

# Add rows removed from final_holdout_test back into edx set
removed <- anti_join(temp, final_holdout_test)
edx <- rbind(edx, removed)

rm(ratings, movies, test_index, temp, movielens, removed)


# Model Development and Evaluation

# We define the RMSE function to evaluate our models
RMSE <- function(true_ratings, predicted_ratings){
  sqrt(mean((true_ratings - predicted_ratings)^2))
}

# Since we cannot use final_holdout_test for training or tuning, we split edx into a training set and validation set
print("Splitting edx into train_set and validation_set...")
set.seed(1, sample.kind="Rounding")
test_index <- createDataPartition(y = edx$rating, times = 1, p = 0.2, list = FALSE)
train_set <- edx[-test_index,]
temp <- edx[test_index,]

# Ensure validation_set users and movies are in train_set
validation_set <- temp %>% 
  semi_join(train_set, by = "movieId") %>%
  semi_join(train_set, by = "userId")

# Add rows removed back to train_set
removed <- anti_join(temp, validation_set)
train_set <- rbind(train_set, removed)
rm(test_index, temp, removed)

# Model 1: Naive Mean
mu_hat <- mean(train_set$rating)
naive_rmse <- RMSE(validation_set$rating, mu_hat)
print(paste("Naive RMSE:", naive_rmse))

# Model 2: Movie Effects
b_i <- train_set %>% 
  group_by(movieId) %>% 
  summarize(b_i = mean(rating - mu_hat))
predicted_ratings_2 <- validation_set %>% 
  left_join(b_i, by='movieId') %>%
  mutate(pred = mu_hat + b_i) %>%
  pull(pred)
model_2_rmse <- RMSE(validation_set$rating, predicted_ratings_2)
print(paste("Movie Effects RMSE:", model_2_rmse))

# Model 3: Movie + User Effects
b_u <- train_set %>% 
  left_join(b_i, by='movieId') %>%
  group_by(userId) %>%
  summarize(b_u = mean(rating - mu_hat - b_i))
predicted_ratings_3 <- validation_set %>% 
  left_join(b_i, by='movieId') %>%
  left_join(b_u, by='userId') %>%
  mutate(pred = mu_hat + b_i + b_u) %>%
  pull(pred)
model_3_rmse <- RMSE(validation_set$rating, predicted_ratings_3)
print(paste("Movie + User Effects RMSE:", model_3_rmse))

# Model 4: Regularized Movie + User Effects
# Tuning lambda
print("Tuning lambda for regularization...")
lambdas <- seq(0, 10, 0.25)
rmses <- sapply(lambdas, function(l){
  mu <- mean(train_set$rating)
  
  b_i <- train_set %>%
    group_by(movieId) %>%
    summarize(b_i = sum(rating - mu)/(n()+l))
  
  b_u <- train_set %>% 
    left_join(b_i, by="movieId") %>%
    group_by(userId) %>%
    summarize(b_u = sum(rating - b_i - mu)/(n()+l))
  
  predicted_ratings <- validation_set %>% 
    left_join(b_i, by = "movieId") %>%
    left_join(b_u, by = "userId") %>%
    mutate(pred = mu + b_i + b_u) %>%
    pull(pred)
  
  return(RMSE(validation_set$rating, predicted_ratings))
})

best_lambda <- lambdas[which.min(rmses)]
print(paste("Best lambda:", best_lambda))
print(paste("Regularized RMSE on validation_set:", min(rmses)))

# Final Evaluation on final_holdout_test
print("Training final model on full edx dataset and evaluating on final_holdout_test...")

# Now we train our best model (Regularized Movie + User Effects) on the entire edx dataset
mu <- mean(edx$rating)

b_i <- edx %>% 
  group_by(movieId) %>%
  summarize(b_i = sum(rating - mu)/(n()+best_lambda))

b_u <- edx %>% 
  left_join(b_i, by="movieId") %>%
  group_by(userId) %>%
  summarize(b_u = sum(rating - b_i - mu)/(n()+best_lambda))

# Predict on final_holdout_test
final_predictions <- final_holdout_test %>% 
  left_join(b_i, by = "movieId") %>%
  left_join(b_u, by = "userId") %>%
  mutate(pred = mu + b_i + b_u) %>%
  pull(pred)

# Bound predictions to [0.5, 5] just in case
final_predictions <- ifelse(final_predictions > 5, 5, final_predictions)
final_predictions <- ifelse(final_predictions < 0.5, 0.5, final_predictions)

# Calculate final RMSE
final_rmse <- RMSE(final_holdout_test$rating, final_predictions)

print(paste("Final Holdout Test RMSE:", final_rmse))

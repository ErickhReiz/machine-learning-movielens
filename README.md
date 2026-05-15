# HarvardX: PH125.9x Data Science Capstone - MovieLens Project [>](https://www.edx.org/learn/data-science/harvard-university-data-science-capstone)

## Overview
This repository contains the files for my submission to the **MovieLens Capstone Project**, which is part of the final course in the HarvardX Data Science Professional Certificate program (PH125.9x) on edX.

The goal of this project is to create a movie recommendation system using the **MovieLens 10M dataset**. The algorithm predicts the rating a specific user will give to a specific movie. The performance of the recommendation system is evaluated using the Root Mean Square Error (RMSE).

## Dataset
The project uses the **MovieLens 10M dataset**, which is a widely used dataset in machine learning for recommendation systems. It contains 10 million ratings and 100,000 tag applications applied to 10,000 movies by 72,000 users.
* [MovieLens 10M dataset](https://grouplens.org/datasets/movielens/10m/)

## Files in this Repository
This repository contains the three files required for the project submission:

1. **`script.R`**: The R script that contains all the code used for the project. It includes downloading and cleaning the dataset, data exploration, model training, and the final RMSE calculation.
2. **`report.Rmd`**: The R Markdown document containing the detailed report of the project, including the methodology, analysis, and results.
3. **`report.pdf`**: The final PDF report generated (knitted) directly from the `report.Rmd` file.

## Instructions: How to Run the Code
To reproduce the analysis and generate the final predictions:
1. Clone this repository to your local machine.
2. Download the MovieLens 10M dataset from [GroupLens](https://grouplens.org/datasets/movielens/10m/), extract it, and place the `ratings.dat` and `movies.dat` files in the same directory as the script.
3. Open the `script.R` file in RStudio.
4. Run the code. The script will automatically install required packages (such as `tidyverse` and `caret`) if they are not already installed.
5. The script will run the data preparation, model training, and output the final RMSE score.

*Note: Depending on your computer's processing power and RAM, the execution of the script may take several minutes to complete due to the large size of the dataset.*

## Results & Model Tuning

During the training process, we apply regularization to penalize large estimates that are formed using small sample sizes. The following plot shows the cross-validation to find the optimal tuning parameter (lambda):

![Lambda U-Curve](report.png)

[report.pdf](report.pdf)

Below is the output from the execution logs (`run.log`), demonstrating the progression of our RMSE as we add effects and the final performance on the hold-out test set:

[run.log](run.log)
```text
[1] "Movie Effects RMSE: 0.9437429136878"
[1] "Movie + User Effects RMSE: 0.865931912527302"
[1] "Tuning lambda for regularization..."
[1] "Best lambda: 4.75"
[1] "Regularized RMSE on validation_set: 0.865242084230008"
[1] "Training final model on full edx dataset and evaluating on final_holdout_test..."
[1] "Final Holdout Test RMSE: 0.864708980938919"
```

**Final Holdout Test RMSE:** `0.8647089` (Qualifies for the highest grading score, < 0.86490)

## Author
* [Érick Reis](https://www.linkedin.com/in/%C3%A9rick-reis-81813a188/) * Date: [05/2026] 🇧🇷
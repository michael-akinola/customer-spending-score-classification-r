# Run from the repository root with Rscript analysis.R
customers <- read.csv("Mall_Customers.csv", stringsAsFactors = FALSE)
folds <- read.csv("folds.csv")
stopifnot(
  nrow(customers) == 200, !anyNA(customers), !anyNA(folds),
  !anyDuplicated(customers$CustomerID),
  !anyDuplicated(folds$CustomerID),
  setequal(customers$CustomerID, folds$CustomerID),
  all(customers$Spending_Score %in% 1:100),
  all(customers$Gender %in% c("Female", "Male"))
)
customers$high <- as.integer(customers$Spending_Score >= 50)
fold <- folds$fold[match(customers$CustomerID, folds$CustomerID)]
y <- customers$high
stopifnot(sum(y) == 102, setequal(fold, 1:5),
          all(table(y, fold) %in% 19:21))

# Each customer receives one held-out prediction per model.
links <- c("logit", "probit")
prob <- matrix(NA_real_, nrow(customers), 3,
               dimnames = list(NULL, c("baseline", links)))
for (k in 1:5) {
  hold <- fold == k
  train <- customers[!hold, ]
  prob[hold, "baseline"] <- mean(train$high)
  for (link in links) {
    fit <- glm(high ~ Age + Annual_Income + Gender,
               data = train, family = binomial(link = link))
    stopifnot(fit$converged, !anyNA(coef(fit)))
    prob[hold, link] <- predict(fit, customers[hold, ], type = "response")
  }
}
stopifnot(all(is.finite(prob)), all(prob >= 0 & prob <= 1))

evaluate <- function(model, cutoff) {
  p <- prob[, model]
  selected <- p >= cutoff
  tp <- sum(selected & y == 1)
  data.frame(model, cutoff, selected = sum(selected), tp,
             fp = sum(selected) - tp, fn = sum(y) - tp,
             accuracy = mean(selected == y),
             precision = if (any(selected)) tp / sum(selected) else NA_real_,
             recall = tp / sum(y), brier = mean((p - y)^2))
}

results <- rbind(evaluate("baseline", 0.5), evaluate("logit", 0.5),
                 evaluate("probit", 0.5), evaluate("logit", 0.4),
                 evaluate("probit", 0.4))
print(results, digits = 4, row.names = FALSE)

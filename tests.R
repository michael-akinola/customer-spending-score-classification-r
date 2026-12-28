source("analysis.R")
# Regression checks against independent maximum-likelihood fits on the same folds.
stopifnot(
  all(results$selected == c(200, 115, 116, 150, 153)),
  all(results$tp == c(102, 75, 75, 84, 84)),
  all(results$tp + results$fn == 102),
  all(abs(results$accuracy - c(.51, .665, .66, .58, .565)) < 1e-8),
  all(abs(results$brier - c(.249914, .237469, .237841, .237469, .237841)) < 1e-5)
)

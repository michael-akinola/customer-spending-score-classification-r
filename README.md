# Customer spending score classification in R

Can age, annual income and recorded gender distinguish customers with a spending score of 50 or higher? Among 200 mall customers, logistic regression identified **75 of 102 high scorers** while selecting 115 people.

[Explore the notebook](Classification%20of%20Customers%20for%20Marketing%20Promo%20using%20Logistic%20Regression%20-%20R.ipynb) · [Review the R analysis](analysis.R) · [Inspect the data](Mall_Customers.csv)

## How much does a longer shortlist help?

| Model | Cutoff | Selected | High scorers found | False positives | Accuracy | Precision | Recall | Brier score |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Training prevalence | 0.50 | 200 | 102 | 98 | 51.0% | 51.0% | 100% | 0.2499 |
| Logistic | 0.50 | 115 | 75 | 40 | 66.5% | 65.2% | 73.5% | 0.2375 |
| Probit | 0.50 | 116 | 75 | 41 | 66.0% | 64.7% | 73.5% | 0.2378 |
| Logistic | 0.40 | 150 | 84 | 66 | 58.0% | 56.0% | 82.4% | 0.2375 |
| Probit | 0.40 | 153 | 84 | 69 | 56.5% | 54.9% | 82.4% | 0.2378 |

Lowering the logistic cutoff adds 35 people to the shortlist. Nine are high scorers and 26 are low scorers. Whether those nine justify the extra outreach depends on costs and actual response rates. The two models differ by just one correct classification at 0.50.

The Brier score measures mean squared probability error. Lower is better. Changing the cutoff leaves the probabilities unchanged.

## Reproduce the analysis

Run from the repository root with base R. The notebook is optional and requires IRkernel.

```sh
Rscript analysis.R
Rscript tests.R
```

- The CSV is sorted by annual income. A row-order split would put the highest incomes in the test set. Instead, [fixed folds](folds.csv) assign customers to five groups by shuffling within each class with NumPy default_rng(42), low first, and cycling through folds 1–5 within each class.
- Each fit uses four folds and scores the fifth. Metrics pool all 200 held-out predictions. The baseline assigns the training fraction of high scorers to everyone in that fold.
- CustomerID joins the folds. Spending_Score defines the label (102 high, 98 low). Neither enters the predictor formula. The score boundary of 50 is a project assumption. The probability cutoffs are illustrative.
- The table uses independent Python fits on the same folds as reference values for the R regression tests.

## Limits and next steps

The CSV contains no offer exposure, purchase outcome or response window. The score construction and sampling process are undocumented. This small sample supports an internal classification exercise. Before using a shortlist, validate on new customers, examine errors across demographic groups and compare a model without gender. To estimate incremental sales, collect purchase outcomes from randomized offer and control groups.

The [original report](Customer%20Segmentation%20Project%20Report.pdf) preserves the earlier analysis. Its 70% figure used a different split and the original notebook contained a thresholding error. Use the cross-validation table above for this version.

The original README credits [eniola-oladele](https://github.com/eniola-oladele). See the [MIT license](LICENSE). Dataset redistribution terms have not been independently verified.

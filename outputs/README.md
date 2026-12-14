# Generated outputs

Running `make all` creates:

- `cfa_fit_indices.csv`
- `standardized_loadings.csv`
- `reliability.csv`
- `measurement_invariance.csv`
- `sem_fit_indices.csv`
- `structural_paths.csv`
- `indirect_effects.csv`
- `r_squared.csv`
- `missingness_summary.csv`
- [Missingness sensitivity](missingness_sensitivity.csv): fully standardized loadings with and without predictors of item nonresponse, plus differences calculated before rounding.
- `residual_variances.csv`
- `modification_indices.csv`

Aggregate results are published; fitted models and record-level inputs are not. The fit tables use `_scaled` for values derived from the scaled test statistic, including CFI, TLI, RMSEA and its limits. SRMR is reported separately. The scripts regenerate the tables in GitHub Actions.

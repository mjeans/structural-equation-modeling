# Analysis plan

## Objective

Evaluate a prespecified three-factor measurement model and estimate structural associations among support, engagement, academic confidence, and follow-up achievement in synthetic student data.

## Sample

The generator produces 2,400 records split evenly between middle- and high-school groups. Eleven continuous survey indicators use a 1–5 bounded response scale. Missingness is introduced as a modest function of baseline performance and grade band so the workflow can demonstrate full-information maximum likelihood.

## Measurement sequence

1. Fit the pooled three-factor CFA.
2. Review scaled CFI, scaled TLI, scaled RMSEA with its 90% interval, and SRMR. The MLR estimator supplies robust standard errors; `lavaan`'s `.scaled` and `.robust` indices are not interchangeable. The fit tables append `_scaled` to the relevant columns, including the chi-square test and changes between invariance steps. SRMR has no such suffix.
3. Inspect standardized loadings, composite reliability, and average variance extracted.
4. Fit configural invariance across grade bands.
5. Constrain loadings for metric invariance.
6. Constrain loadings and intercepts for scalar invariance.
7. Evaluate changes in scaled CFI and scaled RMSEA alongside absolute fit.

The prespecified practical thresholds are |ΔCFI| ≤ 0.010 and ΔRMSEA ≤ 0.015. These are decision aids, not universal laws. Substantive judgment and parameter-level diagnostics remain necessary.

## Missingness sensitivity

The [generator](../R/data_generation.R) makes item nonresponse more likely for high-school students and students below a baseline z score of -0.5. The pooled CFA includes neither predictor. The group models stratify by grade but still omit baseline. Missing at random given the simulated covariates does not automatically imply missing at random for these reduced models.

As a sensitivity analysis, fit a conditional CFA (MIMIC): regress each latent factor on fully observed grade, continuous baseline performance and the below-threshold indicator. The indicator captures the step in missingness risk; continuous performance retains variation related to engagement and confidence. Allow residual factor correlations. Treat these covariates as fixed, reject missing values and verify that both fits use the same cases. The model assumes no direct covariate effects on individual indicators given their factor.

Compare each fully standardized loading before rounding, using the auxiliary fit minus the original pooled fit. Do not compare global fit as a nested-model test: the observed variables differ. [The paired estimates](../outputs/missingness_sensitivity.csv) describe sensitivity to the specification, not a correction for unobserved nonresponse. This exercise does not refit the group or structural models, prove that missingness is ignorable, or isolate the effect of missingness from changes in scale.

## Structural sequence

After establishing acceptable measurement behavior, estimate the prespecified structural model using robust maximum likelihood and FIML. Report:

- unstandardized and fully standardized paths
- model-based standard errors and confidence intervals
- specific indirect effects
- the serial indirect effect
- total indirect and total associations
- R² for endogenous variables
- global fit indices

## Diagnostics

Check convergence, residual variances, standardized loadings, large modification indices, and missingness. Modification indices are diagnostic signals only; they do not authorize post hoc model changes without theoretical justification and independent validation.

## Interpretation

No structural coefficient will be described as causal. The synthetic design is useful for demonstrating estimation and reporting, not for identifying an intervention effect.

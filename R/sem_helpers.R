required_fit_measures <- c(
  "chisq.scaled", "df.scaled", "pvalue.scaled",
  "cfi.scaled", "tli.scaled", "rmsea.scaled",
  "rmsea.ci.lower.scaled", "rmsea.ci.upper.scaled", "srmr"
)

fit_summary_row <- function(fit, model_name) {
  values <- lavaan::fitMeasures(fit, required_fit_measures)
  data.frame(
    model = model_name,
    chisq_scaled = unname(values[["chisq.scaled"]]),
    df_scaled = unname(values[["df.scaled"]]),
    p_value_scaled = unname(values[["pvalue.scaled"]]),
    cfi_scaled = unname(values[["cfi.scaled"]]),
    tli_scaled = unname(values[["tli.scaled"]]),
    rmsea_scaled = unname(values[["rmsea.scaled"]]),
    rmsea_lower_scaled = unname(values[["rmsea.ci.lower.scaled"]]),
    rmsea_upper_scaled = unname(values[["rmsea.ci.upper.scaled"]]),
    srmr = unname(values[["srmr"]]),
    stringsAsFactors = FALSE
  )
}

round_numeric <- function(data, digits = 3L) {
  numeric_columns <- vapply(data, is.numeric, logical(1))
  data[numeric_columns] <- lapply(data[numeric_columns], round, digits = digits)
  data
}

standardized_loadings <- function(fit) {
  estimates <- lavaan::parameterEstimates(fit, standardized = TRUE)
  estimates <- estimates[estimates$op == "=~", , drop = FALSE]
  round_numeric(estimates[c("lhs", "rhs", "est", "se", "pvalue", "std.all")])
}

composite_reliability <- function(fit) {
  standardized <- lavaan::standardizedSolution(fit)
  factors <- unique(standardized$lhs[standardized$op == "=~"])

  rows <- lapply(factors, function(factor_name) {
    loadings <- standardized$est.std[
      standardized$op == "=~" & standardized$lhs == factor_name
    ]
    error_variance <- 1 - loadings^2
    omega <- sum(loadings)^2 / (sum(loadings)^2 + sum(error_variance))
    ave <- sum(loadings^2) / (sum(loadings^2) + sum(error_variance))
    data.frame(
      factor = factor_name,
      indicators = length(loadings),
      composite_reliability = omega,
      average_variance_extracted = ave
    )
  })

  round_numeric(do.call(rbind, rows))
}

measurement_invariance_table <- function(configural, metric, scalar) {
  fits <- list(configural = configural, metric = metric, scalar = scalar)
  table <- do.call(rbind, Map(fit_summary_row, fits, names(fits)))
  table$delta_cfi_scaled <- c(NA_real_, diff(table$cfi_scaled))
  table$delta_rmsea_scaled <- c(NA_real_, diff(table$rmsea_scaled))
  round_numeric(table)
}

# A conditional (MIMIC) sensitivity fit, not a replacement for the pooled CFA.
# Include the actual step in missingness risk as well as continuous baseline.
fit_auxiliary_cfa <- function(data, model) {
  stopifnot(!anyNA(data[c("baseline_z", "high_school")]))
  data$low_baseline <- as.integer(data$baseline_z < -0.5)
  predictors <- "baseline_z + low_baseline + high_school"
  augmented <- paste(model, paste(c("support", "engagement", "confidence"),
                                  "~", predictors, collapse = "\n"), sep = "\n")
  lavaan::cfa(augmented, data = data, estimator = "MLR", missing = "fiml",
              meanstructure = TRUE, std.lv = TRUE, fixed.x = TRUE)
}

compare_cfa_loadings <- function(pooled, auxiliary) {
  extract <- function(fit, name) {
    table <- lavaan::standardizedSolution(fit, type = "std.all", se = FALSE,
                                          zstat = FALSE, pvalue = FALSE, ci = FALSE)
    table <- table[table$op == "=~", c("lhs", "rhs", "est.std")]
    names(table) <- c("factor", "indicator", name)
    stopifnot(!anyDuplicated(table$indicator))
    table
  }
  stopifnot(identical(lavaan::lavInspect(pooled, "case.idx"),
                      lavaan::lavInspect(auxiliary, "case.idx")))
  paired <- merge(extract(pooled, "pooled"), extract(auxiliary, "auxiliary"),
                  by = c("factor", "indicator"), all = TRUE)
  stopifnot(!anyNA(paired), all(is.finite(paired$pooled)), all(is.finite(paired$auxiliary)))
  paired$change <- paired$auxiliary - paired$pooled
  paired
}

missingness_summary <- function(data, variables) {
  data.frame(
    variable = variables,
    n_missing = vapply(data[variables], function(x) sum(is.na(x)), integer(1)),
    percent_missing = vapply(
      data[variables],
      function(x) mean(is.na(x)) * 100,
      numeric(1)
    ),
    row.names = NULL
  ) |>
    round_numeric()
}

model_diagnostics <- function(fit) {
  estimates <- lavaan::parameterEstimates(fit, standardized = TRUE)
  residual_variances <- estimates[
    estimates$op == "~~" & estimates$lhs == estimates$rhs,
    c("lhs", "est", "se", "pvalue", "std.all")
  ]
  residual_variances$negative_variance <- residual_variances$est < 0

  modification_indices <- lavaan::modindices(fit, sort. = TRUE)
  modification_indices <- modification_indices[
    modification_indices$mi >= 10,
    c("lhs", "op", "rhs", "mi", "epc", "sepc.all")
  ]

  list(
    residual_variances = round_numeric(residual_variances),
    modification_indices = round_numeric(head(modification_indices, 20L))
  )
}

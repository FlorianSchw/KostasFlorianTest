#### bot-suggest: step=sensitivity plan=df784975bbad content=34e5a6f70af4
#### Sensitivity analysis
#### Drafted by the datashield-analysis-suggest workflow from config/analysis-plan.yml.
#### Made with datashield-workflows v1.0.1 (1df0731), dsAnalysis 1.1.0 (2974ca2), claude-opus-5.
#### A starting point: check and adapt it. The analysis is your responsibility.
#### Tested with dsBaseClient 6.3.5 (server: dsBase 6.3.5), dsTidyverseClient 1.1.2 (server: dsTidyverse 1.2.1), on mock data in DSLite.

#### Fit the main model without MEDI_LPD, on DEMO_OBIBA_1 and DEMO_OBIBA_2 only
sens_conns <- conns[c("DEMO_OBIBA_1", "DEMO_OBIBA_2")]

sens_formula <- "DIS_DIAB ~ PM_BMI_CONTINUOUS + GENDER + LAB_TSC"

sens_glm <- ds.glm(formula = sens_formula, data = "D_cc", family = "binomial",
                   CI = 0.95, datasources = sens_conns)

#### Write the odds ratios with their 95% confidence limits from the pooled sensitivity model
sens_coefs <- as.data.frame(sens_glm$coefficients)
sens_estimates <- data.frame(
  model = "pooled, without MEDI_LPD",
  term = rownames(sens_coefs),
  OR = sens_coefs[["P_OR"]],
  OR_low = sens_coefs[["low0.95CI.P_OR"]],
  OR_high = sens_coefs[["high0.95CI.P_OR"]],
  p_value = sens_coefs[["p-value"]],
  stringsAsFactors = FALSE
)

write.csv(sens_estimates,
          here::here("results", "tables", "sensitivity_model_estimates.csv"),
          row.names = FALSE)

#### Pool the same model by study-level meta-analysis and write its estimates (log-odds scale)
sens_slma <- ds.glmSLMA(formula = sens_formula, family = "binomial",
                        dataName = "D_cc", datasources = sens_conns)

write.csv(as.data.frame(sens_slma$SLMA.pooled.ests.matrix),
          here::here("results", "tables", "sensitivity_model_slma_estimates.csv"))

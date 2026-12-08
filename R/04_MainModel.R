#### bot-suggest: step=main_model plan=d80a5ca55150 content=5b84af11e23e
#### Main model
#### Drafted by the datashield-analysis-suggest workflow from config/analysis-plan.yml.
#### Made with datashield-workflows v1.0.1 (1df0731), dsAnalysis 1.1.0 (2974ca2), claude-opus-5.
#### A starting point: check and adapt it. The analysis is your responsibility.
#### Tested with dsBaseClient 6.3.5 (server: dsBase 6.3.5), dsTidyverseClient 1.1.2 (server: dsTidyverse 1.2.1), on mock data in DSLite.

#### Fit the pooled logistic model of DIS_DIAB on BMI, adjusted for sex, total cholesterol and lipid-lowering drugs
main_formula <- "DIS_DIAB ~ PM_BMI_CONTINUOUS + GENDER + LAB_TSC + MEDI_LPD"

main_glm <- ds.glm(formula = main_formula, data = "D_cc", family = "binomial",
                   CI = 0.95, datasources = conns)

#### Write the odds ratios with their 95% confidence limits from the pooled model
main_coefs <- as.data.frame(main_glm$coefficients)
main_estimates <- data.frame(
  model = "pooled",
  term = rownames(main_coefs),
  OR = main_coefs[["P_OR"]],
  OR_low = main_coefs[["low0.95CI.P_OR"]],
  OR_high = main_coefs[["high0.95CI.P_OR"]],
  p_value = main_coefs[["p-value"]],
  stringsAsFactors = FALSE
)

write.csv(main_estimates, here::here("results", "tables", "main_model_estimates.csv"),
          row.names = FALSE)

#### Fit the same model per study, pool it by study-level meta-analysis and plot the BMI estimate
main_slma <- ds.glmSLMA(formula = main_formula, family = "binomial",
                        dataName = "D_cc", datasources = conns)

png(here::here("results", "figures", "main_model_bmi_forest.png"),
    width = 1600, height = 1000, res = 150)
ds.forestplot(mod = main_slma, variable = "PM_BMI_CONTINUOUS")
dev.off()

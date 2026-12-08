#### bot-suggest: step=figures plan=fb3e51451423 content=058bdd1d39fb
#### Figures
#### Drafted by the datashield-analysis-suggest workflow from config/analysis-plan.yml.
#### Made with datashield-workflows v1.0.1 (1df0731), dsAnalysis 1.1.0 (2974ca2), claude-opus-5.
#### A starting point: check and adapt it. The analysis is your responsibility.
#### Tested with dsBaseClient 6.3.5 (server: dsBase 6.3.5), dsTidyverseClient 1.1.2 (server: dsTidyverse 1.2.1), on mock data in DSLite.

#### Histogram of BMI, one figure per study
for (study in names(conns)) {
  png(here::here("results", "figures", paste0("bmi_histogram_", study, ".png")),
      width = 1200, height = 900, res = 150)
  ds.histogram(x = "D$PM_BMI_CONTINUOUS", type = "split", num.breaks = 10,
               method = "smallCellsRule", vertical.axis = "Frequency",
               datasources = conns[study])
  dev.off()
}

#### bot-suggest: step=data_management plan=762d576ce6b2 content=6415a7a990a6
#### Data management
#### Drafted by the datashield-analysis-suggest workflow from config/analysis-plan.yml.
#### Made with datashield-workflows v1.0.1 (1df0731), dsAnalysis 1.1.0 (2974ca2), claude-opus-5.
#### A starting point: check and adapt it. The analysis is your responsibility.
#### Tested with dsBaseClient 6.3.5 (server: dsBase 6.3.5), dsTidyverseClient 1.1.2 (server: dsTidyverse 1.2.1), on mock data in DSLite.

#### Derive the BMI category (1 = BMI < 25, 2 = 25 to < 30, 3 = >= 30) as a server-side factor
ds.Boole(V1 = "D$PM_BMI_CONTINUOUS", V2 = "25", Boolean.operator = ">=",
         numeric.output = TRUE, na.assign = "NA", newobj = "bmi_ge25",
         datasources = conns)

ds.Boole(V1 = "D$PM_BMI_CONTINUOUS", V2 = "30", Boolean.operator = ">=",
         numeric.output = TRUE, na.assign = "NA", newobj = "bmi_ge30",
         datasources = conns)

# 1 = BMI < 25, 2 = BMI 25 to < 30, 3 = BMI >= 30; NA where BMI is missing
ds.make(toAssign = "1+bmi_ge25+bmi_ge30", newobj = "bmi_cat_num",
        datasources = conns)

ds.asFactor(input.var.name = "bmi_cat_num", newobj.name = "BMI_CAT",
            forced.factor.levels = c(1, 2, 3), datasources = conns)

ds.rm(x.names = c("bmi_ge25", "bmi_ge30", "bmi_cat_num"), datasources = conns)

#### Build the analysis data frame and restrict it to complete cases of outcome, exposure and confounders
ds.dataFrame(x = c("D$DIS_DIAB", "D$PM_BMI_CONTINUOUS", "BMI_CAT",
                   "D$GENDER", "D$LAB_TSC", "D$MEDI_LPD"),
             stringsAsFactors = FALSE, newobj = "D_analysis",
             datasources = conns)

ds.completeCases(x1 = "D_analysis", newobj = "D_cc", datasources = conns)

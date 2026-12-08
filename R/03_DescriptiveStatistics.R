#### bot-suggest: step=descriptives plan=a46021d46684 content=08d9cd0e428c
#### Descriptive statistics
#### Drafted by the datashield-analysis-suggest workflow from config/analysis-plan.yml.
#### Made with datashield-workflows v1.0.1 (1df0731), dsAnalysis 1.1.0 (2974ca2), claude-opus-5.
#### A starting point: check and adapt it. The analysis is your responsibility.
#### Tested with dsBaseClient 6.3.5 (server: dsBase 6.3.5), dsTidyverseClient 1.1.2 (server: dsTidyverse 1.2.1), on mock data in DSLite.

#### The variables of Table 1, the column layout and one row helper used by every table below
cont_vars <- c(PM_BMI_CONTINUOUS = "D$PM_BMI_CONTINUOUS", LAB_TSC = "D$LAB_TSC",
               LAB_TRIG = "D$LAB_TRIG", LAB_HDL = "D$LAB_HDL",
               LAB_GLUC_ADJUSTED = "D$LAB_GLUC_ADJUSTED")

cat_vars <- c(GENDER = "D$GENDER", MEDI_LPD = "D$MEDI_LPD", DIS_CVA = "D$DIS_CVA",
              DIS_AMI = "D$DIS_AMI", PM_BMI_CATEGORICAL = "D$PM_BMI_CATEGORICAL",
              BMI_CAT = "BMI_CAT")

studies <- names(conns)
value_cols <- c(studies, "Pooled")

# One table row: the label columns, then one value per study and the pooled value
table_row <- function(labels, values) {
  row <- as.data.frame(labels, stringsAsFactors = FALSE)
  row[value_cols] <- as.list(values)
  row
}

#### Group sizes of DIS_DIAB, per study and pooled: the first rows of Table 1
diab_tab <- ds.table(rvar = "D$DIS_DIAB", useNA = "no", datasources = conns)
diab_counts <- diab_tab$output.list$TABLE_rvar.by.study_counts
diab_pooled <- diab_tab$output.list$TABLES.COMBINED_all.sources_counts
diab_levels <- rownames(diab_counts)

n_rows <- table_row(list(variable = "DIS_DIAB", level = "n", group = "Overall"),
                    c(colSums(diab_counts[, studies]), sum(diab_pooled)))
for (lev in diab_levels) {
  n_rows <- rbind(n_rows,
                  table_row(list(variable = "DIS_DIAB", level = "n", group = lev),
                            c(diab_counts[lev, studies], diab_pooled[[lev]])))
}

#### Continuous variables: mean (SD), overall and by DIS_DIAB, per study and pooled
cont_rows <- do.call(rbind, lapply(names(cont_vars), function(v) {
  x <- cont_vars[[v]]
  mn <- ds.mean(x = x, type = "both", datasources = conns)
  vr <- ds.var(x = x, type = "both", datasources = conns)
  gp <- ds.meanSdGp(x = x, y = "D$DIS_DIAB", type = "both", datasources = conns)
  mean_sd <- function(m, s) sprintf("%.2f (%.2f)", m, s)

  rows <- table_row(
    list(variable = v, level = "mean (SD)", group = "Overall"),
    mean_sd(c(mn$Mean.by.Study[studies, "EstimatedMean"], mn$Global.Mean[1, "EstimatedMean"]),
            sqrt(c(vr$Variance.by.Study[studies, "EstimatedVar"],
                   vr$Global.Variance[1, "EstimatedVar"]))))
  # The groups of ds.meanSdGp() come in the level order of DIS_DIAB
  for (i in seq_along(diab_levels)) {
    rows <- rbind(rows, table_row(
      list(variable = v, level = "mean (SD)", group = diab_levels[i]),
      mean_sd(gp$Mean_gp_study[i, c(studies, "COMBINE")],
              gp$StDev_gp_study[i, c(studies, "COMBINE")])))
  }
  rows
}))

#### Categorical variables: n (%) per category, overall and by DIS_DIAB, per study and pooled
cat_rows <- do.call(rbind, lapply(names(cat_vars), function(v) {
  tab <- ds.table(rvar = cat_vars[[v]], cvar = "D$DIS_DIAB", useNA = "no",
                  datasources = conns)
  counts <- c(lapply(studies, function(s) tab$output.list[[paste0("TABLE_STUDY.", s, "_counts")]]),
              list(tab$output.list$TABLES.COMBINED_all.sources_counts))
  n_pct <- function(n, total) sprintf("%.0f (%.1f%%)", n, 100 * n / total)

  do.call(rbind, lapply(rownames(counts[[1]]), function(lev) {
    rows <- table_row(
      list(variable = v, level = lev, group = "Overall"),
      vapply(counts, function(m) n_pct(sum(m[lev, ]), sum(m)), character(1)))
    for (g in diab_levels) {
      rows <- rbind(rows, table_row(
        list(variable = v, level = lev, group = g),
        vapply(counts, function(m) n_pct(m[lev, g], sum(m[, g])), character(1))))
    }
    rows
  }))
}))

#### Write Table 1
table1 <- rbind(n_rows, cont_rows, cat_rows)
write.csv(table1, here::here("results", "tables", "table1.csv"), row.names = FALSE)

#### Number of missing values per variable and study
missing_rows <- do.call(rbind, lapply(c(names(cont_vars), names(cat_vars), "DIS_DIAB"), function(v) {
  x <- c(cont_vars, cat_vars, DIS_DIAB = "D$DIS_DIAB")[[v]]
  n_na <- unlist(ds.numNA(x = x, datasources = conns))[studies]
  table_row(list(variable = v), c(n_na, sum(n_na)))
}))

write.csv(missing_rows, here::here("results", "tables", "missing_by_variable.csv"),
          row.names = FALSE)

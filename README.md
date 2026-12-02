# Religion in Europe, 2036 — Ukraine

**Question:** what will religion in Ukraine look like in 2036 — who will *believe*, who will *belong*, and who will *practise*?

## Files

| File | What it is |
|---|---|
| `MY_FORECAST.md` | My own forecast, written before looking at the data (first commit, not edited) |
| `analysis.R` | The whole system: recoding, tables by wave and birth cohort, forecast models, back-cast, charts |
| `results/` | Tables (`.csv`) and charts (`.png`) produced by `analysis.R` |
| `SCENARIO.md` | One-page scenario for a general reader |
| `AI_log.md` | AI-use log |

## Data

WVS Trend File 1981–2022, v4.1 (`Trends_VS_1981_2022_Rds_v4_1.rds`), downloaded from worldvaluessurvey.org. This is the WVS half of the joint EVS/WVS file (Integrated Values Surveys). The data file is not in the repository because the WVS conditions of use do not allow redistribution. Download it and run:

```
Rscript analysis.R path/to/Trends_VS_1981_2022_Rds_v4_1.rds
```

Ukraine has four WVS waves: **1996, 2006, 2011, 2020** (6,587 adults with known birth year). Survey weights `S017` are used.

## Measures

| Dimension | Variable | Coded as "yes" |
|---|---|---|
| Believing | F050 Believe in God | Yes (not asked in 2006) |
| Belonging | F025 Religious denomination | Any denomination (vs. "do not belong to a denomination") |
| Practice | F028 Attendance at religious services | At least once a month |

Birth cohorts: before 1930, 1930s, …, 1980s, 1990 or later.

**Data problem for belonging:** in 2020 only 3% are coded "no denomination", but 21% are "don't know / no answer" (in earlier waves 1–5%). The Razumkov Centre found 15% not belonging to any religious group in 2020, so the main coding probably overstates belonging. I therefore also report an alternative coding where 2020 "don't know / no answer" = not belonging, and the belonging forecast covers both codings.

## Results by wave (% of adults)

| | 1996 | 2006 | 2011 | 2020 |
|---|---|---|---|---|
| Believing | 76.5 | – | 87.8 | 84.1 |
| Belonging (main) | 66.1 | 72.9 | 84.9 | 97.0 |
| Belonging (alt. 2020) | 62.5 | 69.2 | 84.9 | 76.3 |
| Practice (monthly+) | 17.6 | 21.6 | 24.4 | 34.8 |

Full tables: `results/table_by_wave.csv`, `results/table_by_cohort_wave.csv`.

![cohorts](results/fig2_cohorts.png)

**What the cohort chart shows.** Unlike most of Western Europe, Ukraine became *more* religious after the Soviet period: every cohort's level went up from 1996 to 2011/2020 (period effect). But in 2020 a gap between generations has opened: 92% of people born in the 1940s believe in God compared with 77% of those born in 1990 or later, and 58% vs. 24% attend services monthly. So two forces pull in opposite directions: the period trend pushes up, while generational replacement pushes down.

## Forecast to 2036

Three models (logistic regressions with survey weights), each applied to the 2036 adult population. That population has the age structure of 2020, with birth year = 2036 − age.

- **A. Cohort replacement:** each birth cohort keeps its 2020 level; change comes only from older cohorts being replaced by younger ones.
- **B. Cohort + trend:** cohort differences and the 1996–2020 period trend both continue.
- **C. Aggregate trend:** simple extrapolation of the national trend, ignoring cohorts.

The range combines the bootstrap uncertainty (300 replications, 5th–95th percentile) of all three models. The wider range adds the average back-cast error on both sides.

| Dimension | 2020 | **2036 central** | Model range | Range widened by back-cast error |
|---|---|---|---|---|
| Believing | 84 | **87** | 80–93 | 74–99 |
| Belonging (both codings) | 76–97 | **89** | 70–98 | 58–100 |
| Practice (monthly+) | 35 | **38** | 28–51 | 20–59 |

Per-model results are in `results/forecast_2036_by_model.csv`. For example, practice: A = 30%, B = 47%, C = 47%.

![forecast](results/fig1_trend_forecast.png)

## Self-test (back-cast)

The same models were fitted only on 1996–2011 and used to "predict" 2020.

| Dimension | Actual 2020 | A | B | C |
|---|---|---|---|---|
| Believing | 84.1 | 87.4 (+3.3) | 92.0 (+7.9) | 92.0 (+7.9) |
| Belonging | 97.0 | 83.8 (−13.2) | 89.4 (−7.6) | 89.4 (−7.6) |
| Practice | 34.8 | 22.5 (−12.3) | 28.9 (−5.9) | 29.0 (−5.8) |

![backcast](results/fig3_backcast.png)

The models got the *direction* right but missed the *size* of the change by 3–13 points. They over-predicted believing and under-predicted belonging and practice: between 2011 and 2020 belonging and practice grew faster than the earlier trend suggested. The 2020 figure always lies outside the models' bootstrap intervals, so sampling error alone understates the real uncertainty. This is why the final range is widened by the back-cast error.

## Limitations

- Only four waves, and believing is missing in 2006, so trends rest on few points.
- Age and cohort cannot be fully separated: older people may be more religious because they are older, not because of their generation.
- The 2020 belonging coding problem (see above).
- The data end in 2020. The full-scale war since 2022, emigration and the change in church affiliation (UOC-MP → OCU) are not in the data and could shift all three dimensions.
- The 2036 age structure is assumed to be the same as in 2020. War losses and emigration make this uncertain.

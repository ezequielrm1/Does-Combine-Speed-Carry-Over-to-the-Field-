# Does-Combine-Speed-Carry-Over-to-the-Field-
A GPS multiple linear regression analysis looking at whether combine speed predicts game speed and how much explains

NFL teams put a lot of weight on the 40-yard dash at the Scouting Combine, yet earlier studies find only weak links between combine tests and later NFL success. Those studies measure success through statistics, salary, draft order or snaps, all of which depend on coaching decisions. This project uses the NFL Big Data Bowl 2027 data, which pair combine results with in-game Next Gen Stats player tracking for the same players. That makes it possible to ask a more direct question: does a faster 40-yard dash predict how fast a player actually moves in his rookie NFL games?

## Research question and hypotheses

Does a faster 40-yard dash predict higher rookie game speed after adjusting for body mass, and does the answer differ by position?

| | Hypothesis | Result |
|---|---|---|
| **H1** | Faster 40-yard dash times go with higher rookie game speed, after adjusting for body mass and position | **Supported**: F(2, 170) = 10.48, p < 0.001 |
| **H2** | The strength of this association differs by position group | **Not supported**: F(4, 166) = 0.23, p = 0.92 |
| **H3** | The 10-yard split, vertical jump and broad jump add little once the 40-yard dash is known | **Consistent with the data**: F(3, 148) = 0.72, p = 0.54 |

## Key findings

- **Combine speed does carry over, but modestly.** After accounting for position and body mass, the 40-yard dash explains about 11% of the remaining variation in rookie game speed.
- **The effect is curved, and it's largest for players who are already fast.** A 0.1 s faster 40-yard dash goes with about **0.16 yd/s (0.33 mph)** more game speed for a typical wide receiver. The gain shrinks for slower players and can't be told apart from zero for offensive linemen.
- **The differences between positions come from speed level, not from position itself.** Once a squared 40-yard dash term is in the model, separate slopes for each position add nothing.
- **Other drills are redundant.** The 10-yard split, vertical jump and broad jump are strongly correlated with the 40-yard dash (|r| = 0.74 to 0.94) and add no information about game speed.
- **Position and body mass are the strongest predictors.** Together with the 40-yard dash they explain 96% of the variation in rookie game speed (R² = 0.957).
- **The model holds up on new data.** Built on the 2023 and 2024 draft classes, it predicts the 2025 class well (MSPR = 0.121 vs. MSE = 0.100; predictions explain 96.3% of the variation).

![Rookie game speed against 40-yard dash time by position](figures/fig1_game_speed_by_position.png)
*Figure 1. Rookie game speed against 40-yard dash time for the 178 players in the fit sample, by position. Each line is the final model at that position's mean body mass, with its 95% confidence band.*

![Gain in game speed per 0.1 s faster 40-yard dash](figures/fig2_gain_per_tenth_second.png)
*Figure 2. Estimated gain in rookie game speed for a 0.1 s faster 40-yard dash, with a pointwise 95% confidence band. Points mark each position's median 40-yard dash time.*

### Gain in game speed for a 0.1 s faster 40-yard dash

| Position | Median 40-yard dash (s) | Gain (yd/s) | Bonferroni joint 95% CI |
|---|---:|---:|---:|
| WR | 4.46 | 0.163 | (0.064, 0.262) |
| DB | 4.49 | 0.157 | (0.063, 0.251) |
| TE | 4.69 | 0.117 | (0.050, 0.183) |
| DL | 4.77 | 0.101 | (0.041, 0.160) |
| OL | 5.13 | 0.029 | (−0.046, 0.103) |

---

## Final model

<img width="660" height="33" alt="image" src="https://github.com/user-attachments/assets/43f54ddf-0653-4539-ad8e-4ed2966eec2f" />


where

- $Y$ = rookie game speed (yd/s): the 95th percentile of a player's per-play top speed over his rookie regular-season plays
- $F$ = 40-yard dash time minus 4.705 s (the fit-sample mean)
- $W$ = body mass minus 244.0 lb (the fit-sample mean)
- $P_{TE}, P_{DB}, P_{DL}, P_{OL}$ = position indicators, with wide receivers (WR) as the reference group

n = 178, MSE = 0.100 ($\sqrt{MSE}$ = 0.317 yd/s), R² = 0.957, adjusted R² = 0.955. Every term is significant at α = 0.05.

---

## Data

**Source:** [NFL Big Data Bowl 2027](https://www.kaggle.com/competitions/nfl-big-data-bowl-2027/data) (Kaggle). The release covers 510 prospects from the 2023, 2024 and 2025 draft classes in five position groups: wide receivers (WR), tight ends (TE), defensive backs (DB), defensive linemen (DL) and offensive linemen (OL). Next Gen Stats records each player's location and speed 10 times per second from tags in his shoulder pads.

**The raw competition files are not included in this repository.** To rebuild the analysis file from scratch, download them from Kaggle (you'll need to accept the competition rules first):

| File | Contents |
|---|---|
| `combine_results.csv` | Combine measurements and drill results, one row per prospect |
| `players.csv` | Player, college and draft information, one row per prospect |
| `combine_tracking.csv` | Sensor tracking during combine drills (10 Hz) |
| `game_tracking_2023.csv`, `game_tracking_2024.csv`, `game_tracking_2025.csv` | In-game Next Gen Stats tracking by season (10 Hz) |

### Analysis sample

The unit of analysis is one player in his rookie regular season. Preseason and playoff games are removed. Of the 378 rookies tracked in regular-season games, 303 have at least 50 plays and 256 of those have a recorded 40-yard dash time.

| Sample | Draft classes | WR | TE | DB | DL | OL | Total |
|---|---|---:|---:|---:|---:|---:|---:|
| Fit | 2023, 2024 | 44 | 13 | 45 | 38 | 38 | **178** |
| Validation | 2025 | 16 | 5 | 18 | 20 | 19 | **78** |

---

## Repository contents

```
├── README.md
├── build_rookie_speed_data.R            # Step 1: raw Kaggle files → rookie_speed_analysis.csv
├── rookie_speed_analysis.csv            # Analysis file: one row per rookie (378 rows, 36 columns)
├── NFL_Combine_Speed_Final_Report.Rmd   # Step 2: model building, tests, diagnostics, validation, report
├── NFL_Combine_Speed_Final_Report.html  # Knitted report with every table and figure
└── figures/
    ├── fig1_game_speed_by_position.png
    └── fig2_gain_per_tenth_second.png
```

> **Viewing the report:** GitHub shows `.html` files as source code. Download `NFL_Combine_Speed_Final_Report.html` and open it in a browser, or turn on GitHub Pages for this repository.

### `build_rookie_speed_data.R`

1. Reads the 2023–2025 game tracking files (only `game_id`, `play_id`, `nfl_id` and speed `s`).
2. Keeps regular-season games and each player's rookie season only (`draft_year == season`).
3. Takes the top speed on each play, then summarizes each player's plays as the 95th percentile (`speed_p95`, the response) and the mean (`speed_mean`, used in a sensitivity check).
4. Takes each player's peak sensor speed during his combine 40-yard dash (`peak_speed_40`).
5. Joins the combine and player files and derives `position`, `age`, `draft_tier`, `power_conf` and the `fit`/`validation` split.

### `NFL_Combine_Speed_Final_Report.Rmd`

Reproduces every number, table and figure in the report from `rookie_speed_analysis.csv`. The model-building steps follow Kutner et al. (2005):

- **Screening:** a full first-order model with 15 candidate predictors, then best-subsets regression (`leaps`) with the 40-yard dash and position forced in, compared on adjusted R², Mallows' Cp and BIC.
- **Refinement:** nine candidate models (M0–M8) testing interactions, curved terms, the 10-yard split and draft tier with partial F tests, compared on AIC, BIC, PRESS and MSPR.
- **Inference:** general linear F tests for H1–H3, Bonferroni joint confidence intervals for the gain at each position's median, and confidence and prediction intervals for typical prospects.
- **Diagnostics:** residual plots, Breusch–Pagan and Shapiro–Wilk tests, studentized deleted residuals, leverage, Cook's distance and variance inflation factors.
- **Remedial and sensitivity checks:** weighted least squares by position, Box–Cox, dropping flagged players, a 100-play minimum, mean per-play top speed as the response, and peak combine sensor speed in place of the 40-yard dash time.
- **Validation:** mean squared prediction error (MSPR) on the 2025 class, and a comparison of coefficients refitted on the validation and combined samples.

---

## Reproducing the analysis

**Requirements:** R (the report was knitted with R 4.5.2) and these packages:

```r
install.packages(c("tidyverse", "car", "leaps", "lmtest", "knitr", "rmarkdown"))
# MASS (for Box–Cox) ships with R
```

**Option A: knit the report from the included analysis file**

```r
# from the repository folder
rmarkdown::render("NFL_Combine_Speed_Final_Report.Rmd")
```

**Option B: rebuild everything from the raw Kaggle data**

1. Download the six raw files listed above from Kaggle and put them in the repository folder. They are large, so add them to `.gitignore` rather than committing them.
2. Open `build_rookie_speed_data.R` and change the `setwd()` line at the top to your own folder (or delete it and run the script from the repository folder).
3. Run the script to create `rookie_speed_analysis.csv`.
4. Knit the report as in Option A.

---

## Limitations

- **Observational data.** The results describe associations, not causal effects.
- **Selection.** Rookies with fewer than 50 plays are excluded, and 24 eligible fit-sample rookies have no 40-yard dash time. Those 24 are slightly heavier and more often first-round picks.
- **Role.** Game speed also reflects scheme and assignment, not just athletic ability.
- **Small groups.** Only 13 tight ends are in the fit sample.
- **Effect size.** The 40-yard dash effect is weaker when the model is refitted on the 2025 class, so the true effect may be smaller than the fit-sample estimate.
- **Assumptions about the data.** Tracking speeds are taken to be in yards per second (the NGS convention), and the 2025 regular season is taken to end on January 4, 2026.

A follow-up could measure game speed only on plays where a player runs a route or chases the ball, and model play-level speeds with a mixed model instead of one summary per player.

---

## References

- National Football League (2026). *NFL Big Data Bowl 2027* [Data set]. Kaggle. https://www.kaggle.com/competitions/nfl-big-data-bowl-2027/data
- Clark, K. P., Rieger, R. H., Bruno, R. F., and Stearne, D. J. (2019). The National Football League Combine 40-yd dash: How important is maximum velocity? *Journal of Strength and Conditioning Research*, 33(6), 1542–1550. https://doi.org/10.1519/JSC.0000000000002081
- Kutner, M. H., Nachtsheim, C. J., Neter, J., and Li, W. (2005). *Applied Linear Statistical Models* (5th ed.). McGraw-Hill/Irwin.

The full reference list is in Section V of the report.

## Acknowledgments

Data provided by the NFL through the Big Data Bowl 2027 competition on Kaggle, using NFL Next Gen Stats tracking.

# STAT 840 Final Project: Combine Measures and NFL Rookie Game Speed
# Data: NFL Big Data Bowl 2027 (Kaggle)

library(tidyverse)

combine <- read_csv("combine_results.csv", show_col_types = FALSE)
players <- read_csv("players.csv",         show_col_types = FALSE)

# Y: speed_p95 = 95th percentile of per-play top speed, rookie regular season (yd/s)
# X: forty (s), combine_weight (lb), position (WR, TE, DB, DL, OL)
# Research question: does a faster 40-yard dash predict higher rookie game speed,
# after adjusting for body mass, and does the slope differ by position?


# ---- Game tracking, 2023-2025 seasons ----
game <- bind_rows(
  read_csv("game_tracking_2023.csv", col_select = c(game_id, play_id, nfl_id, s),
           show_col_types = FALSE) |> mutate(season = 2023),
  read_csv("game_tracking_2024.csv", col_select = c(game_id, play_id, nfl_id, s),
           show_col_types = FALSE) |> mutate(season = 2024),
  read_csv("game_tracking_2025.csv", col_select = c(game_id, play_id, nfl_id, s),
           show_col_types = FALSE) |> mutate(season = 2025)
) |>
  mutate(game_date = ymd(substr(as.character(game_id), 1, 8)))

game |>
  distinct(season, game_id, game_date) |>
  filter(month(game_date) == 1) |>
  count(season, game_date)

seasons <- tibble(season    = c(2023, 2024, 2025),
                  reg_start = ymd(c("2023-09-07", "2024-09-05", "2025-09-04")),
                  reg_end   = ymd(c("2024-01-07", "2025-01-05", "2026-01-04")))


# ---- Rookie game speed (regular season, rookie year only) ----
rookies <- game |>
  left_join(seasons, by = "season") |>
  filter(game_date >= reg_start, game_date <= reg_end) |>
  inner_join(select(players, nfl_id, draft_year), by = "nfl_id") |>
  filter(draft_year == season) |>
  group_by(nfl_id, draft_year, game_id, play_id) |>
  summarise(play_max_s = max(s, na.rm = TRUE), .groups = "drop") |>
  group_by(nfl_id, draft_year) |>
  summarise(games      = n_distinct(game_id),
            plays      = n(),
            speed_p95  = unname(quantile(play_max_s, 0.95)),
            speed_mean = mean(play_max_s),
            .groups    = "drop")


# ---- Peak sensor speed in the combine 40-yard dash ----
peak40 <- read_csv("combine_tracking.csv", show_col_types = FALSE) |>
  filter(drill_type == "FORTY_YARD_DASH", entity_type == "PLAYER") |>
  group_by(nfl_id, draft_year) |>
  summarise(peak_speed_40 = max(s), .groups = "drop")


# ---- Analysis file ----
power_conferences <- c("Southeastern Conference", "Big Ten Conference",
                       "Atlantic Coast Conference", "Big Twelve Conference",
                       "Pacific Twelve Conference")

analysis <- rookies |>
  left_join(combine, by = c("nfl_id", "draft_year")) |>
  left_join(players, by = c("nfl_id", "draft_year")) |>
  left_join(peak40,  by = c("nfl_id", "draft_year")) |>
  mutate(position   = factor(combine_position, levels = c("WR", "TE", "DB", "DL", "OL")),
         age        = as.numeric(ymd(paste0(draft_year, "-03-01")) - as.Date(birth_date)) / 365.25,
         draft_tier = factor(case_when(is.na(draft_round) ~ "Undrafted",
                                       draft_round == 1   ~ "Round 1",
                                       draft_round <= 3   ~ "Rounds 2-3",
                                       TRUE               ~ "Rounds 4-7"),
                             levels = c("Round 1", "Rounds 2-3", "Rounds 4-7", "Undrafted")),
         power_conf = college_conference %in% power_conferences,
         sample     = if_else(draft_year == 2025, "validation", "fit"))

write_csv(analysis, "rookie_speed_analysis.csv")


# ---- Sample sizes ----
analysis |>
  group_by(draft_year) |>
  summarise(tracked       = n(),
            plays_50_plus = sum(plays >= 50),
            usable        = sum(plays >= 50 & !is.na(forty)))

usable <- filter(analysis, plays >= 50, !is.na(forty))
table(usable$sample, usable$position)


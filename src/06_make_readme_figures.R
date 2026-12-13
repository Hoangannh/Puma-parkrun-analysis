### 06_make_readme_figures.R: saves the headline charts shown in README.md ###
# Run from the repository root:  Rscript src/06_make_readme_figures.R
# Input : data/clean/clean-data.csv.gz
# Output: images/*.png

suppressPackageStartupMessages({
  library(tidyverse)
})

dir.create("images", showWarnings = FALSE)

parkrun_df <- read_csv("data/clean/clean-data.csv.gz", show_col_types = FALSE) %>%
  mutate(is_unknown = is.na(name_id) | name_id == "UNK")

# Shared style -----------------------------------------------------------------
blue   <- "#257de0"   # main series
orange <- "#f47230"   # second series (female)
ink    <- "#191919"
muted  <- "#666666"

theme_readme <- function() {
  theme_minimal(base_size = 13) +
    theme(
      plot.title         = element_text(face = "bold", colour = ink),
      plot.subtitle      = element_text(colour = muted, margin = margin(b = 10)),
      plot.caption       = element_text(colour = muted, size = 9),
      axis.text          = element_text(colour = muted),
      axis.title         = element_text(colour = muted),
      panel.grid.minor   = element_blank(),
      panel.grid.major.y = element_blank(),
      legend.position    = "top",
      legend.justification = "left",
      plot.background    = element_rect(fill = "white", colour = NA),
      plot.margin        = margin(15, 20, 10, 15)
    )
}

save_fig <- function(plot, file, height = 4.5) {
  ggsave(file.path("images", file), plot, width = 8, height = height, dpi = 150, bg = "white")
}

pretty_park <- function(x) {
  recode(x,
         broadpark = "Broadpark", foster = "Foster", hagley = "Hagley",
         halswellquarry = "Halswell Quarry", pegasus = "Pegasus",
         riverlution = "Riverlution", scarborough = "Scarborough")
}

# Q1: audience size --------------------------------------------------------------
q1 <- parkrun_df %>%
  group_by(parkrun) %>%
  summarise(unique_runners = n_distinct(name_id[!is_unknown]), .groups = "drop") %>%
  mutate(parkrun = pretty_park(parkrun))

p1 <- ggplot(q1, aes(x = unique_runners, y = reorder(parkrun, unique_runners))) +
  geom_col(fill = blue, width = 0.7) +
  geom_text(aes(label = scales::comma(unique_runners)), hjust = -0.2, size = 3.8, colour = ink) +
  scale_x_continuous(expand = expansion(mult = c(0, 0.12)), labels = scales::comma) +
  labs(title = "Hagley reaches the largest audience",
       subtitle = "Unique runners per parkrun over 11 weeks",
       x = "Unique runners", y = NULL,
       caption = "Unidentified (\"Unknown\") finishers excluded") +
  theme_readme()
save_fig(p1, "q1_unique_runners.png")

# Q2: first timers each week ------------------------------------------------------
q2 <- parkrun_df %>%
  group_by(week) %>%
  summarise(first_timers = sum(First_timer, na.rm = TRUE),
            runners      = sum(!is_unknown),
            .groups = "drop") %>%
  mutate(pct_first = first_timers / runners)

p2 <- ggplot(q2, aes(x = week, y = pct_first)) +
  geom_line(colour = blue, linewidth = 1) +
  geom_point(colour = blue, size = 2.8) +
  geom_text(data = filter(q2, week %in% c(1, 11)),
            aes(label = scales::percent(pct_first, accuracy = 1)),
            vjust = -1, size = 3.8, colour = ink) +
  scale_x_continuous(breaks = 1:11) +
  scale_y_continuous(labels = scales::percent, limits = c(0, 0.4)) +
  labs(title = "About 1 in 5 runners each week is a first timer",
       subtitle = "Share of identified runners running a location for the first time",
       x = "Week", y = NULL) +
  theme_readme() +
  theme(panel.grid.major.y = element_line(colour = "#ececec"),
        panel.grid.major.x = element_blank())
save_fig(p2, "q2_first_timers.png")

# Q4: elite runners (age grade >= 70%) by location and gender -------------------
q4 <- parkrun_df %>%
  filter(!is.na(Time_seconds), Time_seconds > 0, !is.na(grade), Gender %in% c("M", "F")) %>%
  group_by(parkrun, Gender) %>%
  summarise(elite = sum(grade >= 70), .groups = "drop") %>%
  mutate(parkrun = pretty_park(parkrun),
         Gender  = factor(recode(Gender, M = "Male", F = "Female"), levels = c("Female", "Male")))

park_order <- q4 %>% group_by(parkrun) %>% summarise(t = sum(elite)) %>% arrange(t) %>% pull(parkrun)

p4 <- ggplot(q4, aes(x = elite, y = factor(parkrun, levels = park_order), fill = Gender)) +
  geom_col(position = position_dodge(width = 0.8), width = 0.75, colour = "white", linewidth = 0.6) +
  geom_text(aes(label = elite), position = position_dodge(width = 0.8),
            hjust = -0.25, size = 3.4, colour = ink) +
  scale_fill_manual(values = c(Male = blue, Female = orange)) +
  guides(fill = guide_legend(reverse = TRUE)) +
  scale_x_continuous(expand = expansion(mult = c(0, 0.12))) +
  labs(title = "Elite runners cluster at Hagley, Scarborough and Pegasus",
       subtitle = "Elite finishes (age grade of 70% or more) by location and gender",
       x = "Elite finishes", y = NULL, fill = NULL) +
  theme_readme()
save_fig(p4, "q4_elite_runners.png", height = 5)

# Q5: consistent runners (5+ weeks attended at one location) ---------------------
q5 <- parkrun_df %>%
  filter(!is.na(Time_seconds), Time_seconds > 0, !is.na(grade)) %>%
  group_by(name_id, parkrun) %>%
  summarise(weeks = n_distinct(week), .groups = "drop") %>%
  group_by(parkrun) %>%
  summarise(pct_highly = mean(weeks >= 5), .groups = "drop") %>%
  mutate(parkrun = pretty_park(parkrun))

p5 <- ggplot(q5, aes(x = pct_highly, y = reorder(parkrun, pct_highly))) +
  geom_col(fill = blue, width = 0.7) +
  geom_text(aes(label = scales::percent(pct_highly, accuracy = 0.1)),
            hjust = -0.2, size = 3.8, colour = ink) +
  scale_x_continuous(labels = scales::percent, expand = expansion(mult = c(0, 0.15))) +
  labs(title = "Pegasus and Foster have the most loyal runner base",
       subtitle = "Share of runners who attended 5 or more of the 11 weeks",
       x = NULL, y = NULL) +
  theme_readme()
save_fig(p5, "q5_consistent_runners.png")

message("Figures written to images/")

### Anonymises the names of every parkrunner ###

# Load Cleaning Script =========================================================

# Execute 00_clean.R and 01_clean_time_pb_first.R
source("src/01_clean_time_pb_first.R")

# Anonymisation ================================================================

# Clean the parkrunner column in parkrun_df dataframe
# ------------------------------------------------------------------------------

# Clean the 'parkrunner' column in 'parkrun_df'
parkrun_df_cleaned <- parkrun_df %>%
  mutate(
    # 1. Extract runner name (everything before the first digit)
    name = str_extract(parkrunner, "^[A-Za-z\\s\\.\\-]+(?=\\d)") %>% str_trim(),
    
    # 2. Extract number of parkruns completed
    parkruns_completed = str_extract(parkrunner, "(?<=[A-Za-z\\s])\\d+(?=\\s*parkruns)") %>%
      as.numeric(),
    
    # 3. Extract race completion milestone
    race_milestone = case_when(
      str_detect(parkrunner, "Member of the 250 Club") ~ "250 Club",
      str_detect(parkrunner, "Member of the 100 Club") ~ "100 Club",
      str_detect(parkrunner, "Member of the 50 Club") ~ "50 Club",
      str_detect(parkrunner, "Member of the 25 Club") ~ "25 Club",
      str_detect(parkrunner, "Member of the 10 Club") ~ "10 Club",
      TRUE ~ "No Milestone"  
    ),
    
    # 4. Extract volunteer milestone
    volunteer_milestone = case_when(
      str_detect(parkrunner, "Member of the Volunteer 100 Club") ~ "Volunteer 100 Club",
      str_detect(parkrunner, "Member of the Volunteer 50 Club") ~ "Volunteer 50 Club",
      str_detect(parkrunner, "Member of the Volunteer 25 Club") ~ "Volunteer 25 Club",
      str_detect(parkrunner, "Member of the Volunteer 10 Club") ~ "Volunteer 10 Club",
      TRUE ~ "No Volunteer Milestone"  
    ),
    
    # Handle "Unknown" runners
    name = ifelse(parkrunner == "Unknown", "Unknown", name),
    parkruns_completed = ifelse(parkrunner == "Unknown", NA_real_, parkruns_completed),
    race_milestone = ifelse(parkrunner == "Unknown", NA_character_, race_milestone),
    volunteer_milestone = ifelse(parkrunner == "Unknown", NA_character_, volunteer_milestone)
    ,
    
    # 5. Build a matching key for each runner (initial + surname, letters only)
    name_key = ifelse(name != "Unknown" & !is.na(name),
                      str_replace_all(name, "[^A-Z]", ""),
                      NA_character_)
  )

# Anonymise: map every runner key to an opaque random ID ----------------------
# The coursework version used a Caesar cipher, which is reversible.
# Random IDs keep exactly the same grouping but cannot be decoded back to names.
runner_keys <- unique(na.omit(parkrun_df_cleaned$name_key))
set.seed(422)
id_lookup <- setNames(sprintf("R%05d", sample(length(runner_keys))), runner_keys)

parkrun_df_cleaned <- parkrun_df_cleaned %>%
  mutate(name_id = ifelse(is.na(name_key), "UNK", unname(id_lookup[name_key])))

# remove column 'parkrunner' and 'name' and 'week_num'

parkrun_df_cleaned <- parkrun_df_cleaned %>% 
  select(-parkrunner, 
         -name, 
         -race_milestone, 
         -volunteer_milestone,
         -name_key,
         -parkruns_completed,
         -Time)



# rearranging column order, this need to update when the data is totally cleaned
parkrun_df_cleaned <- parkrun_df_cleaned %>% 
  select(name_id, everything())


#export csv file, and gzip it
write.csv(parkrun_df_cleaned, "data/clean/clean-data.csv", row.names = FALSE)

gzip("data/clean/clean-data.csv", overwrite = TRUE)
print ('CSV created Successfully :)')


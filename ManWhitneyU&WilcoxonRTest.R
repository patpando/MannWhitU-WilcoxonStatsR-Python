# =============================================================================
# === SCRIPT TO PERFORM MANN-WHITNEY U-TESTS ON STRAIN DATA FROM EXCEL      ===
# =============================================================================
#
# INSTRUCTIONS FOR USE:
# 1. Make sure your R environment has the required packages (the script will
#    try to install them for you if they are missing).
# 2. Update the "USER CONFIGURATION" section below.
#    - Set the 'file_path' to your Excel file.
#    - Define your 'baseline_strain'. This is the control group.
#    - Fill in the 'strain_metadata' table with the name of each strain,
#      the sheet it's on, and its cell range.
# 3. Run the entire script (Ctrl + Alt + R in RStudio).
# 4. The results and a plot will be generated in the console and plot pane.
#
# =============================================================================


# --- 1. SETUP: Load required packages (will install if missing) ---
if (!require(tidyverse)) install.packages("tidyverse")
if (!require(readxl)) install.packages("readxl")
if (!require(broom)) install.packages("broom")

library(tidyverse)
library(readxl)
library(broom)


# =============================================================================
# === 2. USER CONFIGURATION (EDIT THIS SECTION) ===============================
# =============================================================================

# Set the path to your working directory and Excel file
setwd("C:/Users/Patrick/Documents/Grad/FIJIDTA/Stats")
file_path <- 'Summary of Galati vs FIJIDTA 20240125 (SRL).xlsx'

# Define your baseline/control strain (must match a 'strain_name' below)
baseline_strain <- "SB210"

# Define the significance level
alpha <- 0.05

# --- Strain Metadata ---
# List all strains (including the baseline) and their locations in the Excel file.
# The script will read and analyze everything in this table.
strain_metadata <- tribble(
  ~strain_name, ~sheet_name, ~cell_range,
  # ----------------------------------------------------
  "SB210",    "Sheet1",    "F933:F1469",
  "N2KO",     "Sheet1",    "F36:F929",
  "1",     "Sheet1",    "F1793:F1849",
  "2",     "Sheet1",    "F1472:F1790",
  "3",   "Sheet1",    "F1852:F2121"
  # Add new strains here, for example:
  # "NewStrain", "Sheet2", "A1:A100"
)

# =============================================================================
# === 3. DATA LOADING & PREPARATION (DO NOT EDIT BELOW THIS LINE) ===========
# =============================================================================

# Function to read, clean, and format data for one strain
read_and_prep_data <- function(strain, sheet, range, file) {
  # Suppress messages for cleaner output
  suppressMessages(
    # Read the specified range from the excel file
    data <- read_excel(path = file, sheet = sheet, range = range, col_names = FALSE)
  )
  
  # Convert to a numeric vector, removing any non-numeric values and zeros
  values <- data %>%
    pull(1) %>%
    as.numeric() %>%
    na.omit() %>%
    .[. != 0]
  
  # Return a tibble (a modern data frame)
  tibble(strain = strain, value = values)
}

# Use the 'strain_metadata' table to load all data into a single long-format table
cat("--- Loading and Preparing Data ---\n")
data_long <- strain_metadata %>%
  mutate(data = pmap(list(strain_name, sheet_name, cell_range), 
                     read_and_prep_data, 
                     file = file_path)) %>%
  unnest(data)

# Print a summary of the loaded data
cat("Data loaded successfully. Sample counts:\n")
print(data_long %>% count(strain, name = "sample_count"))
cat("\n")


# =============================================================================
# === 4. STATISTICAL ANALYSIS =================================================
# =============================================================================

cat(paste0("--- Running Mann-Whitney U Tests (comparing all to '", baseline_strain, "') ---\n"))

# Extract the baseline data vector
baseline_data_vec <- data_long %>%
  filter(strain == baseline_strain) %>%
  pull(value)

# Perform the test for each comparison group against the baseline
results <- data_long %>%
  filter(strain != baseline_strain) %>%
  group_by(strain) %>%
  summarise(
    # Perform the test and keep it in a list-column
    test_result = list(wilcox.test(value, baseline_data_vec, alternative = "two.sided")),
    .groups = "drop"
  ) %>%
  mutate(
    # Use broom::tidy to extract results into clean columns
    tidied = map(test_result, tidy)
  ) %>%
  unnest(tidied) %>%
  # Select and rename final columns for clarity
  select(
    comparison_strain = strain,
    statistic,
    p.value
  ) %>%
  # Add a conclusion based on the alpha level
  mutate(
    conclusion = if_else(p.value < alpha,
                         "Statistically Significant",
                         "NOT Statistically Significant")
  )

# Print the clean results table
print(results)
cat("\n")


# --- Optional: All Pairwise Comparisons ---
# This compares every strain against every other strain.
cat("--- Running All Pairwise Comparisons (Bonferroni corrected) ---\n")
pairwise_results <- pairwise.wilcox.test(data_long$value, data_long$strain, p.adjust.method = "bonferroni")
print(pairwise_results)
cat("\n")


# =============================================================================
# === 5. VISUALIZATION ========================================================
# =============================================================================

cat("--- Generating Plot ---\n")

# Reorder factor levels so the baseline strain is first on the plot
plot_data <- data_long %>%
  mutate(strain = fct_relevel(strain, baseline_strain))

# Create the boxplot with individual data points
strain_plot <- ggplot(plot_data, aes(x = strain, y = value)) +
  # Use an aesthetic to highlight the baseline strain
  geom_boxplot(aes(fill = (strain == baseline_strain)), alpha = 0.7) +
  geom_jitter(width = 0.2, alpha = 0.3, height = 0) +
  # Manually set the fill colors
  scale_fill_manual(values = c("TRUE" = "#00BFC4", "FALSE" = "grey80"), 
                    guide = "none") + # Hide the legend for fill
  labs(
    title = "Distribution of Values by Strain",
    subtitle = paste("All groups compared against the '", baseline_strain, "' baseline", sep=""),
    x = "Strain",
    y = "Value"
  ) +
  theme_minimal(base_size = 14) +
  theme(
    plot.title = element_text(face = "bold"),
    axis.text.x = element_text(angle = 45, hjust = 1)
  )

# Print the plot to the plot pane
print(strain_plot)

# To save the plot, uncomment the line below
# ggsave("strain_comparison_plot.png", plot = strain_plot, width = 10, height = 7)

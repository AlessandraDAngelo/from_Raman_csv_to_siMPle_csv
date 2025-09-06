# Title: Prepare Raman Spectra CSV files for siMPle software
# Author: Alessandra D'Angelo, URI GSO
# Date: 11/08/2024
# Description:
#   This script processes multiple Raman spectra CSV files by:
#     1. Removing spaces from all columns.
#     2. Splitting the first column into two separate columns:
#        "wavenumber" and "absorbance".
#     3. Converting both columns to numeric.
#     4. Saving the cleaned data as a new "_processed.csv" file.
#
# Usage:
#   1. Place all your raw CSV files into a single folder.
#   2. Update the "directory_path" variable below.
#   3. Run the script.
#
# Output:
#   For each input file, a new CSV file with "_processed" suffix
#   will be saved in the same directory.

# -------------------------
# Load required libraries
# -------------------------
library(dplyr)
library(stringr)

# -------------------------
# Set your working directory
# -------------------------
# Change this path to the folder containing your Raman CSV files
directory_path <- "path/to/your/csv/files"

files <- list.files(
  path = directory_path,
  pattern = "*.csv",
  full.names = TRUE,
  recursive = FALSE
)

# Define the CSV processing function

process_csv_file <- function(file_path) {
  # Read the CSV file
  df <- read.csv(file_path, stringsAsFactors = FALSE)
  
  # Remove leading and trailing spaces from all columns
  df_cleaned <- df %>%
    mutate(across(everything(), ~ trimws(.)))
  
  # Get the name of the first column
  first_column_name <- colnames(df_cleaned)[1]
  
  # Split the first column into two columns: "wavenumber" and "absorbance"
  df_split <- str_split_fixed(df_cleaned[[first_column_name]], "\\s+", 2)
  df_processed <- as.data.frame(df_split, stringsAsFactors = FALSE)
  
  # Rename the columns
  colnames(df_processed) <- c("wavenumber", "absorbance")
  
  # Convert to numeric and handle scientific notation automatically
  df_processed$wavenumber <- as.numeric(df_processed$wavenumber)
  df_processed$absorbance <- as.numeric(df_processed$absorbance)
  
  # Define output file name
  output_file <- paste0(sub(".csv$", "", file_path), "_processed.csv")
  
  # Save the processed CSV
  write.csv(df_processed, output_file, row.names = FALSE)
  
  # Print progress
  cat("Processed and saved:", basename(output_file), "\n")
}

# Apply the function to all files

lapply(files, process_csv_file)

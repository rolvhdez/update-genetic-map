# Author(s): Roberto Olvera Hernandez / Siqi Wang
# Date: 2025-09-30
#
# Description:
# This script updates the genetic mapping of a .bim file
# into an interpolated version from the coding from
# https://github.com/AlexTISYoung/snipar/tree/v0.0.22/snipar/util_data/decode_map
#
# Usage:
# Rscript update-genetic-map.R decode_map_snipar bim_files output

suppressPackageStartupMessages(library(cli))
suppressPackageStartupMessages(library(tibble))
suppressPackageStartupMessages(library(dplyr))
suppressPackageStartupMessages(library(R.utils))
suppressPackageStartupMessages(library(data.table))
suppressPackageStartupMessages(library(rlang))

args <- commandArgs(trailingOnly = TRUE)
"%&%" <- function(a, b) paste0(a, b)

# Merge the files from `snipar`
map_dir <- args[1]

cli_alert_info("Reading decoded map files...")
map_files <- list.files(path = map_dir, pattern = '\\.gz$', full.names = TRUE)
map <- data.frame()
chr = 1
for(file in map_files){
  df <- data.table::fread(file, header = TRUE)
  df$Chr <- 'chr' %&% chr
  map <- rbind(map, df)
  chr = chr + 1
}

# Create a new mapping using our .bim files
bim_dir <- args[2]

cli_alert_info("Interpolating genetic positions...")
bim <- data.frame()
for (i in 1:22){
  m <- dplyr::filter(map, Chr == paste0("chr", i))
  b <- data.table::fread(bim_dir %&% paste0("chr_", i, ".bim"))
  begin <- as.numeric(m[1,2])
  m <- m %>% add_row(Chr = paste0("chr", i), Begin = 0, End = begin, cM = 0, .before = 1)
  b <- mutate(b, V3=approx(m$End, m$cM, xout = V4, rule=2)$y) # Interpolate
  bim <- rbind(bim, b)
}
update <- select(bim, V2, V3)

# Write the updated coordinates
out_dir <- args[3]
out_file <- out_dir %&% 'update-gp.txt'
write.table(
  update, 
  out_file, 
  quote = FALSE, 
  col.names = FALSE, 
  row.names = FALSE, 
  sep = " "
)
cli_alert_success('Succesfully exported: ' %&% out_file)
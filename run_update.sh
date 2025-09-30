#!/bin/bash
# Author(s): Roberto Olvera Hernandez / Siqi Wang
# Date: 2025-09-30
#
# Description:
# This script updates the genetic mapping of a .bim file
# into an interpolated version from the coding from
# https://github.com/AlexTISYoung/snipar/tree/v0.0.22/snipar/util_data/decode_map
# 
#
# Usage:
# ./run_update.sh <dir> <dir> <dir>
# 
# 1. Directory with PLINK files to be updated
# 2. Directory containing the new decode files (.gz)
# 3. Output directory for the updated files

set -e

bed="$1"
decode="$2"
out_dir="$3"

# 1. Segment the genotype data into chromosomes 
segments="/tmp/segments/"
mkdir -p $segments
for i in {1..22}; do
    plink --bfile $bed \
        --chr $i \
        --threads 4 --maf 0.05 --hwe 1e-4 --geno 0.01 \
        --make-bed --snps-only just-acgt \
        --out "${segments%/}/chr_$i"
done

# 2. Interpolate genotype positions
Rscript interpolate.R $decode $segments $out_dir

# 3. Update the `.bim` file
plink --bfile $bed \
    --update-cm "${out_dir}update-gp.txt" \
    --make-just-bim --threads 4 \
    --out "${out_dir}$(basename ${bed}).interpolated"
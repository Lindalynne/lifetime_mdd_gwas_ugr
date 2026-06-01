#!/bin/bash

# Script to generate Principal Components from subset PLINK data
# Direct PCA calculation without LD pruning

WORK_DIR="/home/intuneadmin/PlinkFiles_From_Chris/trial2/subset"
INPUT_PREFIX="UGR_subset_980"
OUTPUT_PREFIX="UGR_subset_980_pca"

cd $WORK_DIR

echo "=========================================="
echo "Calculating PCA"
echo "=========================================="
echo ""

# Calculate PCs directly from full dataset
plink --bfile $INPUT_PREFIX \
      --pca 10 \
      --out $OUTPUT_PREFIX

echo ""
echo "=========================================="
echo "PCA Calculation Complete!"
echo "=========================================="

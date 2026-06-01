#!/bin/bash

# Subset PLINK files to 980 individuals with QC filters

echo "=========================================="
echo "Subsetting and QC of PLINK files"
echo "=========================================="
echo ""

# Run PLINK subsetting with QC filters
plink --bfile ../UGR \
      --keep individuals_to_keep.txt \
      --geno 0.1 \
      --mind 0.1 \
      --maf 0.01 \
      --hwe 1e-6 \
      --make-bed \
      --out UGR_subset_980

echo ""
echo "=========================================="
echo "Done!"
echo "=========================================="
echo ""
echo "QC filters applied:"
echo "  --geno 0.1   : Remove SNPs with >10% missing rate"
echo "  --mind 0.1   : Remove individuals with >10% missing rate"
echo "  --maf 0.01   : Remove SNPs with MAF < 1%"
echo "  --hwe 1e-6   : Remove SNPs failing HWE test (p < 1e-6)"
echo ""
echo "Check the output .log file for details:"
echo "  UGR_subset_980.log"

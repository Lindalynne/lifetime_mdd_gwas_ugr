#!/bin/bash

# ============================================
# REGENIE Step 1
# Ridge Regression for Prediction Modeling
# ============================================

# Full path to REGENIE binary
REGENIE_PATH="/home/intuneadmin/miniconda3/envs/regenie_env/bin/regenie"

# Set working directory
WORK_DIR="/home/intuneadmin/PlinkFiles_From_Chris/trial2/subset"
cd $WORK_DIR

# ----------- Define Paths and Variables -----------
DATA_DIR="$WORK_DIR/regenie_prep"
BED_PREFIX="$DATA_DIR/UGR_pruned"
PHENO="$WORK_DIR/pheno.txt"
COVAR="$WORK_DIR/covariates.txt"
QC_DIR="$DATA_DIR/qc"
EXTRACT="$QC_DIR/qc_pass.snplist"
KEEP="$QC_DIR/qc_pass.id"
OUT_DIR="$WORK_DIR/step1_output"
OUT_PREFIX="$OUT_DIR/regenie_step1"

echo "=========================================="
echo "REGENIE Step 1 - Prediction Modeling"
echo "Started: $(date)"
echo "=========================================="
echo ""

# Check if required files exist
echo "Checking input files..."
for file in "$BED_PREFIX.bed" "$PHENO" "$COVAR" "$EXTRACT" "$KEEP"; do
    if [ ! -f "$file" ]; then
        echo "ERROR: Required file not found: $file"
        exit 1
    fi
done
echo "All input files found!"
echo ""

# ----------- Create Output Directory -----------
mkdir -p "$OUT_DIR"

# Display parameters
echo "Input Parameters:"
echo "  Genotype data: $BED_PREFIX"
echo "  Phenotype file: $PHENO"
echo "  Covariate file: $COVAR"
echo "  SNP list: $EXTRACT"
echo "  Sample list: $KEEP"
echo "  Phenotype: MDD"
echo "  Covariates: sex, age, PC1-PC10"
echo "  Block size: 1000"
echo "  Threads: 8"
echo ""

# ----------- Run REGENIE Step 1 -----------
echo "Running REGENIE Step 1..."
echo ""

$REGENIE_PATH \
  --step 1 \
  --bed "$BED_PREFIX" \
  --extract "$EXTRACT" \
  --keep "$KEEP" \
  --phenoFile "$PHENO" \
  --phenoColList MDD \
  --covarFile "$COVAR" \
  --covarColList sex,age,PC1,PC2,PC3,PC4,PC5,PC6,PC7,PC8,PC9,PC10 \
  --bt \
  --bsize 1000 \
  --lowmem \
  --threads 8 \
  --gz \
  --out "$OUT_PREFIX"

# Check if step completed successfully
if [ $? -eq 0 ]; then
    echo ""
    echo "=========================================="
    echo "REGENIE Step 1 Complete!"
    echo "=========================================="
    echo "Output files created in: $OUT_DIR"
    echo ""
    echo "Key output files:"
    echo "  - ${OUT_PREFIX}_pred.list (prediction list for Step 2)"
    echo "  - ${OUT_PREFIX}.log (detailed log file)"
    echo ""
    echo "Next step: Run REGENIE Step 2"
    echo "Finished: $(date)"
    echo "=========================================="
else
    echo ""
    echo "ERROR: REGENIE Step 1 failed!"
    echo "Check log file: ${OUT_PREFIX}.log"
    exit 1
fi

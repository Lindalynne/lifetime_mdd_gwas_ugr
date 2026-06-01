#!/bin/bash

# ============================================
# REGENIE Step 2
# Association Testing with Full Dataset
# ============================================

# Full path to REGENIE binary
REGENIE_PATH="/home/intuneadmin/miniconda3/envs/regenie_env/bin/regenie"

# Set working directory
WORK_DIR="/home/intuneadmin/PlinkFiles_From_Chris/trial2/subset"
cd $WORK_DIR

# ----------- Define Paths and Variables -----------
BED_PREFIX="$WORK_DIR/UGR_subset_980"                        # Full unpruned subset
PHENO="$WORK_DIR/pheno.txt"
COVAR="$WORK_DIR/covariates.txt"
PRED_LIST="$WORK_DIR/step1_output/regenie_step1_pred.list"  # From Step 1
OUT_DIR="$WORK_DIR/step2_output"
OUT_PREFIX="$OUT_DIR/regenie_step2"

echo "=========================================="
echo "REGENIE Step 2 - Association Testing"
echo "Started: $(date)"
echo "=========================================="
echo ""

# Check if required files exist
echo "Checking input files..."
for file in "$BED_PREFIX.bed" "$PHENO" "$COVAR" "$PRED_LIST"; do
    if [ ! -f "$file" ]; then
        echo "ERROR: Required file not found: $file"
        echo "Make sure REGENIE Step 1 completed successfully!"
        exit 1
    fi
done
echo "All input files found!"
echo ""

# ----------- Create Output Directory -----------
mkdir -p "$OUT_DIR"

# Display parameters
echo "Input Parameters:"
echo "  Genotype data: $BED_PREFIX (full unpruned dataset)"
echo "  Phenotype file: $PHENO"
echo "  Covariate file: $COVAR"
echo "  Prediction list: $PRED_LIST"
echo "  Phenotype: MDD"
echo "  Covariates: sex, age, PC1-PC10"
echo "  Method: Firth logistic regression (approximate)"
echo "  Block size: 400"
echo "  Threads: 8"
echo ""

# Count variants to be tested
N_VARIANTS=$(wc -l < $BED_PREFIX.bim)
echo "Number of variants to test: $N_VARIANTS"
echo ""

# ----------- Run REGENIE Step 2 -----------
echo "Running REGENIE Step 2..."
echo "This may take a while depending on number of variants..."
echo ""

$REGENIE_PATH \
  --step 2 \
  --bed "$BED_PREFIX" \
  --phenoFile "$PHENO" \
  --phenoColList MDD \
  --covarFile "$COVAR" \
  --covarColList sex,age,PC1,PC2,PC3,PC4,PC5,PC6,PC7,PC8,PC9,PC10 \
  --bt \
  --firth --approx \
  --pred "$PRED_LIST" \
  --bsize 400 \
  --threads 8 \
  --gz \
  --out "$OUT_PREFIX"

# Check if step completed successfully
if [ $? -eq 0 ]; then
    echo ""
    echo "=========================================="
    echo "REGENIE Step 2 Complete!"
    echo "=========================================="
    echo "Output files created in: $OUT_DIR"
    echo ""
    echo "Key output files:"
    echo "  - ${OUT_PREFIX}_MDD.regenie.gz (association results)"
    echo "  - ${OUT_PREFIX}.log (detailed log file)"
    echo ""
    
    # Display first few results
    echo "First few lines of results:"
    zcat ${OUT_PREFIX}_MDD.regenie.gz | head -n 5
    echo ""
    
    # Count genome-wide significant hits (p < 5e-8)
    echo "Checking for genome-wide significant associations (p < 5e-8)..."
    N_SIG=$(zcat ${OUT_PREFIX}_MDD.regenie.gz | awk 'NR>1 && $12<5e-8 {count++} END {print count+0}')
    echo "Number of genome-wide significant variants: $N_SIG"
    echo ""
    
    echo "GWAS Analysis Complete!"
    echo "Finished: $(date)"
    echo "=========================================="
else
    echo ""
    echo "ERROR: REGENIE Step 2 failed!"
    echo "Check log file: ${OUT_PREFIX}.log"
    exit 1
fi

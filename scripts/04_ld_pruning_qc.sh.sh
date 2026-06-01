#!/bin/bash

# ============================================
# REGENIE Step 1 Preparation
# LD Pruning and Quality Control
# ============================================

# Set working directory
WORK_DIR="/home/intuneadmin/PlinkFiles_From_Chris/trial2/subset"
cd $WORK_DIR

# Input files
INPUT_PREFIX="UGR_subset_980_preimputated"
OUTPUT_DIR="$WORK_DIR/regenie_prep"
mkdir -p $OUTPUT_DIR

echo "=========================================="
echo "REGENIE Step 1 Preparation Pipeline"
echo "Started: $(date)"
echo "=========================================="
echo ""

# ============================================
# Step 1.1: LD Pruning
# ============================================
echo "Step 1.1: Performing LD Pruning..."
echo "Parameters: Window=1500kb, Step=150, r²=0.2"
echo ""

plink --bfile $INPUT_PREFIX \
      --indep-pairwise 1500 150 0.2 \
      --out ${OUTPUT_DIR}/UGR_indep_markers

# Number of SNPs retained
N_PRUNED=$(wc -l < ${OUTPUT_DIR}/UGR_indep_markers.prune.in)
echo ""
echo "SNPs retained after LD pruning: $N_PRUNED"
echo ""

# ============================================
# Step 1.2: Create Pruned BED Files
# ============================================
echo "Step 1.2: Creating pruned BED files..."
echo ""

plink --bfile $INPUT_PREFIX \
      --extract ${OUTPUT_DIR}/UGR_indep_markers.prune.in \
      --make-bed \
      --out ${OUTPUT_DIR}/UGR_pruned

echo ""
echo "Pruned dataset created: ${OUTPUT_DIR}/UGR_pruned"
echo ""

# ============================================
# Step 1.3: Quality Control
# ============================================
echo "Step 1.3: Performing Quality Control..."
echo "QC Parameters:"
echo "  - Genotype missingness: < 0.1"
echo "  - HWE p-value: > 1e-15"
echo "  - MAC: > 100"
echo "  - MAF: > 0.05"
echo "  - Individual missingness: < 0.1"
echo ""

QC_DIR="${OUTPUT_DIR}/qc"
mkdir -p $QC_DIR

plink2 \
  --bfile ${OUTPUT_DIR}/UGR_pruned \
  --geno 0.1 \
  --hwe 1e-15 \
  --mac 100 \
  --maf 0.05 \
  --mind 0.1 \
  --out $QC_DIR/qc_pass \
  --no-id-header \
  --write-samples \
  --write-snplist

# Summary statistics
N_QC_SNPS=$(wc -l < $QC_DIR/qc_pass.snplist 2>/dev/null || echo "0")
N_QC_IND=$(wc -l < $QC_DIR/qc_pass.id 2>/dev/null || echo "0")

echo ""
echo "=========================================="
echo "QC Complete!"
echo "=========================================="
echo "SNPs passing QC: $N_QC_SNPS"
echo "Individuals passing QC: $N_QC_IND"
echo ""
echo "Output files created:"
echo "  - ${OUTPUT_DIR}/UGR_indep_markers.prune.in"
echo "  - ${OUTPUT_DIR}/UGR_pruned.bed/bim/fam"
echo "  - $QC_DIR/qc_pass.snplist"
echo "  - $QC_DIR/qc_pass.id"
echo ""
echo "Ready for REGENIE Step 1!"
echo "Finished: $(date)"
echo "=========================================="

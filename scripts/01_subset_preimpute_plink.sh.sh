#!/bin/bash

# Subset PLINK files to 980 individuals

# Run PLINK subsetting
plink --bfile ../ugr_pre_imputation_qc/ugrmerged_updated_qc \
      --keep individuals_to_keep.txt \
      --make-bed \
      --out UGR_subset_980_preimputated

echo "Done!."

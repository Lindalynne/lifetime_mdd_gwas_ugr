# MDD GWAS Pipeline (UGR Cohort)

This repository contains the analysis scripts used for the genome-wide association study (GWAS) of lifetime Major Depressive Disorder (MDD) in the Uganda Genome Resource (UGR) cohort, as reported in the accompanying manuscript. The scripts included perform sample subsetting, quality control (QC), principal component analysis (PCA), linkage disequilibrium (LD) pruning, and association testing using PLINK and REGENIE tools.

## Study summary

- **Cohort:** Uganda Genome Resource (UGR), part of the General Population Cohort (GPC), Kyamulibwa, Kalungu district, Southwestern Uganda.
- **Phenotype:** Lifetime Major Depressive Disorder (MDD), binary, assesed using the depression module of the Mini-International Neuropsychiatric Interview (MINI) v5.0.0.
- **Source dataset:** 6,407 participants and 36,284,956 autosomal SNPs (5,000 samples genotyped on Illumina HumanOmni 2.5M BeadChip + 2,000 samples sequenced at 4× whole-genome coverage).
- **Analytic sample:** 980 individuals (227 cases, 753 controls), obtained from the 1,004 UGR participants assessed for lifetime MDD (23 excluded due to missing IDs that could not be linked to the genetic data).
- **Variants tested in association analysis:** 14,670,819 (post-QC, imputed).
- **Covariates:** sex, age, PC1–PC10.
- **Association method:** REGENIE v4.0, two-step approach with approximate Firth logistic regression in Step 2.
- **Significance threshold:** *P* < 5×10⁻⁸ (genome-wide); no SNP reached this threshold.

## Software

| Tool | Version |
|------|---------|
| PLINK | v1.90b7 (16 Jan 2023) |
| PLINK2 | v2.0.0-a.6.4LM (6 Dec 2024) |
| REGENIE | v4.0 |

## Repository layout

```
mdd-gwas-ugr/
├── README.md
├── scripts/
│   ├── 01_subset_preimpute_plink.sh   # Subset pre-imputation data to 980 IDs
│   ├── 02_subset_plink.sh             # Subset + QC of imputed data
│   ├── 03_pc_generation.sh            # PCA (10 PCs) for population structure
│   ├── 04_ld_pruning_qc.sh            # LD pruning + QC for REGENIE Step 1
│   ├── 05_regenie_step1.sh            # REGENIE Step 1 (null model)
│   └── 06_regenie_step2.sh            # REGENIE Step 2 (association testing)
└── logs/
    ├── ld_qc_output.log
    ├── regenie_step1_output.log
    └── regenie_step2_output.log
```

The numeric prefix on each script reflects the order of execution.

## Pipeline overview

### Step 1: Subset pre-imputation data (`01_subset_preimpute_plink.sh`)
Subsets the pre-imputation PLINK files (`ugrmerged_updated_qc`; 6,412 individuals × 1,680,203 SNPs) to the 980 individuals listed in `individuals_to_keep.txt`. Output: `UGR_subset_980_preimputated`. This pre-imputation, LD-friendly subset is the input for REGENIE Step 1 preparation (LD pruning).

### Step 2: Subset and QC the imputed data (`02_subset_plink.sh`)
Subsets the merged imputed UGR PLINK files (6,407 individuals × 36,284,956 SNPs) to the 980 individuals and applies QC filters:
- `--geno 0.1` (SNP missingness < 10%; 8 SNPs excluded)
- `--mind 0.1` (sample missingness < 10%; 0 individuals excluded)
- `--maf 0.01` (minor allele frequency > 1%; 21,613,988 variants excluded)
- `--hwe 1e-6` (HWE *P* > 1×10⁻⁶; 141 SNPs excluded)

Output: `UGR_subset_980` — 980 individuals × 14,670,819 SNPs. This is the imputed, QC'd dataset used as input to REGENIE Step 2 and for PCA.

### Step 3:  Principal component analysis (`03_pc_generation.sh`)
Runs `plink --pca 10` on `UGR_subset_980` to generate the first ten PCs used as covariates in the association model. Outputs `*.eigenval` and `*.eigenvec`.

### Step 4: LD pruning and QC for Step 1 (`04_ld_pruning_qc.sh`)
Performs LD pruning on the pre-imputation subset (`UGR_subset_980_preimputated`) with `--indep-pairwise 1500 150 0.2` (1.5 Mb window, step 150 SNPs, r² 0.2). Then applies QC filtering for the null-model SNP set:
- `--geno 0.1`, `--mind 0.1`
- `--mac 100`, `--maf 0.05`
- `--hwe 1e-15` (135 SNPs removed)

Variant counts: 1,680,203 → 409,041 (after LD pruning) → 298,485 (after QC). These 298,485 independent variants are passed to REGENIE Step 1.

### Step 5: REGENIE Step 1 (`05_regenie_step1.sh`)
Fits the whole-genome ridge regression null model on the pruned, QC'd SNPs using `--bt --bsize 1000 --lowmem --threads 8`. Produces `regenie_step1_pred.list` and per-chromosome Leave-One-Chromosome-Out (LOCO) predictions that capture the polygenic component of lifetime MDD.

### Step 6: REGENIE Step 2 (`06_regenie_step2.sh`)
Runs SNP association testing on the full imputed dataset (`UGR_subset_980`; 14,670,819 variants) using approximate Firth logistic regression (`--firth --approx`) with the LOCO predictions from Step 1. 

## Required input files (not included)

These files are referenced by the scripts and must be supplied locally. They are not committed because they contain individual-level genotype/phenotype data:

- `UGR.{bed,bim,fam}` - merged, imputed UGR PLINK fileset
- `ugrmerged_updated_qc.{bed,bim,fam}` - merged, pre-imputation, QC'd fileset
- `individuals_to_keep.txt` - list of the 980 sample IDs (FID IID per line)
- `pheno.txt` - REGENIE phenotype file (header: `FID IID MDD`)
- `covariates.txt` - REGENIE covariate file (header: `FID IID sex age PC1 … PC10`)

## Reproducing the analysis

1. Edit the `WORK_DIR` variable at the top of each script to point at your data directory.
2. Run the scripts in numeric order (`01_…` through `06_…`).
3. Inspect the corresponding log in `logs/` after each step.

```bash
bash scripts/01_subset_preimpute_plink.sh
bash scripts/02_subset_plink.sh
bash scripts/03_pc_generation.sh
bash scripts/04_ld_pruning_qc.sh
nohup bash scripts/05_regenie_step1.sh > logs/regenie_step1_output.log 2>&1 &
nohup bash scripts/06_regenie_step2.sh > logs/regenie_step2_output.log 2>&1 &
```

## Data availability

Individual-level genotype and phenotype data are not publicly available due to participant confidentiality restrictions. Requests for access to the UGR genotype and lifetime MDD phenotype data should be directed to the UGR Data Access Committee (UGR@mrcuganda.org), following the MRC/UVRI and LSHTM Uganda research unit data sharing policy at https://apps.mrcuganda.org/mrcdatavisibility/. The GWAS summary statistics generated in this study will be made available in the GWAS Catalog.


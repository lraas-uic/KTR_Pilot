#!/bin/bash -l
#SBATCH --job-name=hu4_Lr_2_2
#SBATCH --time=5-00:00:00
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=6
#SBATCH --mem=100G
#SBATCH --partition=com_shared
#SBATCH --output=/home/lraas/bioe_penalver_chi_link/lraas/KTR_metagenomics/logs/humann4_batch2_2.txt

module load SRA-Toolkit/3.0.3-gompi-2022a
module load Bowtie2/2.5.1-GCC-12.2.0
module unload Mamba
module load Anaconda3/2023.09-0

conda init bash
source ~/.bashrc

conda activate /scratch/network/lraas/envs/biobakery4

echo "humann: $(which humann)"
echo "metaphlan: $(which metaphlan)"
echo "python: $(which python)"
echo "threads: ${SLURM_CPUS_PER_TASK}" 


# =========================
# User inputs / configuration
# =========================

INPUT_DIR="/home/lraas/bioe_penalver_chi_link/lraas/KTR_metagenomics/raw_fastq/Batch2"          # Directory containing *_non>
THREADS=6                                # Number of threads to use

# HUMAnN4 database paths
HUMANN_NUC_DB="/scratch/network/lraas/dbs/chocophlan"
HUMANN_PROT_DB="/scratch/network/lraas/dbs/uniref"
METAPHLAN_DB="/scratch/network/lraas/dbs/MetaPhlAn4"
UTILITY_DB="/scratch/network/lraas/dbs/utility_mapping"

#Update humann default directories

# Nucleotide DB (ChocoPhlAn)
humann_config --update database_folders nucleotide "$HUMANN_NUC_DB"

# Protein DB (UniRef90)
humann_config --update database_folders protein "$HUMANN_PROT_DB"

# Utility mapping DB
humann_config --update database_folders utility_mapping "$UTILITY_DB"

# Create output directory if it doesn't existx
OUTPUT_DIR="/scratch/network/lraas/humann4_outputs/Batch2"
mkdir -p "${OUTPUT_DIR}"

export METAPHLAN_DB=/scratch/network/lraas/dbs/MetaPhlAn4
export METAPHLAN_INDEX=mpa_vOct22_CHOCOPhlAnSGB_202403
echo "MetaPhlAn DB = $METAPHLAN_DB"
echo "MetaPhlAn Index = $METAPHLAN_INDEX"

export PATH=/scratch/network/lraas/envs/biobakery4/bin:$PATH

# =========================
# Loop over paired-end files
# =========================
cd "${INPUT_DIR}" || { echo "Input directory not found"; exit 1; }

for R1 in *_cleaned.fastq.1.gz; do
    # Extract the sample prefix before the paired-end suffix
    PREFIX="${R1%_cleaned.fastq.1.gz}"
    R2="${PREFIX}_cleaned.fastq.2.gz"

    # Skip samples that already completed
    if [[ -f "${OUTPUT_DIR}/${PREFIX}_4_pathabundance.tsv" ]]; then
		echo "Skipping completed sample: $PREFIX"
		continue
    fi

    # Check that R2 exists
    if [[ ! -f "$R2" ]]; then
        echo "Warning: paired file not found for $R1, skipping"
        continue
    fi

    echo "Processing sample: $PREFIX"

    # Concatenate paired reads into a single temp file
    TMP_FILE="${OUTPUT_DIR}/${PREFIX}_combined.fastq.gz"
    zcat "$R1" "$R2" | gzip > "$TMP_FILE"


    # Run HUMAnN4  
  humann \
        --input "$TMP_FILE" \
        --output "${OUTPUT_DIR}" \
        --threads "${THREADS}" \
        --nucleotide-database "${HUMANN_NUC_DB}" \
        --protein-database "${HUMANN_PROT_DB}" \
        --utility-database "$UTILITY_DB" \
        --output-basename "${PREFIX}"\
        --metaphlan-options "--index $METAPHLAN_INDEX --bowtie2db $METAPHLAN_DB --offline -t rel_ab_w_read_stats"\
        --metaphlan "/scratch/network/lraas/envs/biobakery4/bin/metaphlan"\
        --remove-temp-output 

    # Optionally, remove the temporary concatenated file to save space
    rm "$TMP_FILE"

done

echo "All samples processed!"

#!/bin/bash -l
#SBATCH --job-name=Dump_QC_Decontam
#SBATCH --time=5-00:00:00
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=2
#SBATCH --mem=32G
#SBATCH --partition=batch
#SBATCH --output=Dump_QC_OAT.txt

set -euo pipefail

# --- micromamba env with fastp + bowtie2 + samtools ---

echo "fastp: $(which fastp)"
echo "bowtie2: $(which bowtie2)"
echo "samtools: $(which samtools)"

source ~/bioe_penalver_chi_link/lraas/KTR_metagenomics/envs/bioinfo/bin/activate


FASTQ_DIR="/home/lraas/bioe_penalver_chi_link/lraas/KTR_metagenomics/raw_fastq/Batch1"
BOWTIE2_INDEX="/home/lraas/bioe_penalver_chi_link/lraas/KTR_metagenomics/AnnotationFiles/chm13.draft_v1.0_plusY/chm13.draft_v1.0_plusY"

#CHANGE TO FOR LOOP - FOR EACH READ (
for R1 in "$FASTQ_DIR"/*_R1.fastq.gz; do
ACCESSION=$(basename "$R1" _R1.fastq.gz)
TEMP_DIR="$FASTQ_DIR/tmp_$ACCESSION"
rm -rf "$TEMP_DIR"
mkdir -p "$TEMP_DIR"
R2="$FASTQ_DIR/${ACCESSION}_R2.fastq.gz"
BASE="$ACCESSION"

# sanity check (optional but recommended)
if [[ ! -f "$R2" ]]; then
echo "Missing pair for $ACCESSION, skipping"
continue
fi
echo "Processing $ACCESSION"

# your commands here

# Step 3: Run fastp
fastp \
-i "$R1" -I "$R2" \
-o "${FASTQ_DIR}/${BASE}_fastp_R1.fastq.gz" \
-O "${FASTQ_DIR}/${BASE}_fastp_R2.fastq.gz" \
-h "${FASTQ_DIR}/${BASE}_fastp.html"


# Optional: remove raw FASTQ files after QC
# rm -f "$R1" "$R2"

# Step 4: Remove human reads with bowtie2
bowtie2 -x "$BOWTIE2_INDEX" \
-1 "${FASTQ_DIR}/${BASE}_fastp_R1.fastq.gz" \
-2 "${FASTQ_DIR}/${BASE}_fastp_R2.fastq.gz" \
--un-conc-gz "${FASTQ_DIR}/${BASE}_cleaned.fastq.gz" \
-p 2 -S /dev/null 2> "${FASTQ_DIR}/${BASE}_bowtieReport.txt"

# Optional: remove fastp output
#rm -f "${FASTQ_DIR}/${BASE}_fastp_R1.fastq.gz" "${FASTQ_DIR}/${BASE}_fastp_R2.fastq.gz"
#rm -rf "$TEMP_DIR"
echo "Finished processing $ACCESSION"
done











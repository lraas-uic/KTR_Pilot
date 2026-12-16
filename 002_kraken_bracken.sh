#!/bin/bash -l
#SBATCH --job-name=Batch1
#SBATCH --time=7-00:00:00
#SBATCH --ntasks=1
#SBATCH --partition=batch
#SBATCH --output=/home/lraas/bioe_penalver_chi_link/lraas/KTR_metagenomics/logs/Braken_output1.txt
#SBATCH --mem=160G
#SBATCH --cpus-per-task=4

#Navigate to folder containing fastq files:
inputDir="/home/lraas/bioe_penalver_chi_link/lraas/KTR_metagenomics/raw_fastq/Batch1"
krakenDB="/home/lraas/bioe_penalver_chi_link/dclayp2/forLauren/krackenDB_preBuilt_plusPF_Modern"

mkdir -p /scratch/network/lraas/Batch1_kraken
mkdir -p /scratch/network/lraas/Batch1_bracken

outKraken="/scratch/network/lraas/Batch1_kraken"
outBracken="/scratch/network/lraas/Batch1_bracken"

mkdir -p "$outKraken"/{k2_outputs,k2_reports,mapped_reads}
mkdir -p "$outBracken"/{species,genus}

cd $inputDir

#Load kraken and bracken modules

module load Kraken2/2.1.2-gompi-2022a
module load Bracken/2.7-GCCcore-11.2.0

echo "kraken2: $(which kraken2)"
echo "bracken: $(which bracken)"


#Classify reads with kraken2

for i in *_cleaned.fastq.1.gz
do
  filename=$(basename "$i")
  fname="${filename%_cleaned.fastq.1.gz}"

echo "=== Running Kraken2 on: $fname ==="

  kraken2 --db $krakenDB \
    --threads $SLURM_CPUS_PER_TASK \
    --use-names \
    --output "$outKraken/k2_outputs/${fname}_output.txt" \
    --report "$outKraken/k2_reports/${fname}_report.txt" \
    --paired ${fname}_cleaned.fastq.1.gz ${fname}_cleaned.fastq.2.gz \
    --classified-out mapped_reads/${fname}_classified#.fastq

  # Using Kraken2 output file to get read IDs
  awk 'NR%4==1 {header=$0} NR%4==2 {seq=$0} NR%4==3 {plus=$0} NR%4==0 {qual=$0; if(header ~ /kraken:taxid\|9606/) {print header; print seq; print plus; print qual}}' \
      mapped_reads/${fname}_classified_1.fastq > mapped_reads/${fname}_human_1.fastq

  awk 'NR%4==1 {header=$0} NR%4==2 {seq=$0} NR%4==3 {plus=$0} NR%4==0 {qual=$0; if(header ~ /kraken:taxid\|9606/) {print header; print seq; print plus; print qual}}' \
      mapped_reads/${fname}_classified_2.fastq > mapped_reads/${fname}_human_2.fastq

  # Optionally, remove original classified FASTQ files
  rm mapped_reads/${fname}_classified_1.fastq mapped_reads/${fname}_classified_2.fastq

done

#Abundance estimation with bracken (species)
cd "$outKraken/k2_reports"

mkdir -p bracken/species
mkdir -p bracken/genus

for i in *_report.txt
do
  filename=$(basename "$i")
  fname="${filename%_report.txt}"

  # Species-level abundance
  bracken -d "$krakenDB" -i "$i" -r 150 -l S -o "$outBracken/species/${fname}_bracken_species.txt"

  # Genus-level abundance
  bracken -d "$krakenDB" -i "$i" -r 150 -l G -o "$outBracken/genus/${fname}_bracken_genus.txt"
done

echo "=== DONE Batch1 Kraken/Bracken ==="


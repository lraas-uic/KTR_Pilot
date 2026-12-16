# KTR microbiome–pain: cleaned analysis scripts

Run in order. Each .rmd script can start from a fresh R session; it only needs the files written by earlier scripts.

| # | Script | Figures / outputs | Needs |
|---|---|---|---|
| 001 | `001_qc_decontam.sh` | dehosts reads using bowtie2 and QC using fastp | raw fastq files
| 002 | `002_kraken_bracken.sh` | Kraken maps dehosted reads to RefSeq_PlusPF database - taxonomic profiling. Bracken re-estimates species level abundance | 001 dehosted fastq files.
| 003 | `003_humann4.sh` | functionally characterizes dehosted reads with ChocoPhlan | 001 dehosted fastq files
| 01 | `01_Metadata.Rmd` | Fig 1B, Table 1 CSV, univariate logistic regression, `metadata_grouped.rds`, `delta_pain_df.rds` | raw EMR / KDQOL / PROMIS xlsx |
| 02 | `02_Taxonomic_Processing.Rmd` | `KTR_ps.rds`, `KTR_ps_css_mmuphin.rds`, `phyloseq_metadata3.csv` | 01, Kraken2/Bracken, Bowtie2 depth files |
| 03 | `03_Microbiome_Analysis.Rmd` | Fig 2A, Fig 2B, Fig S2 | 02 |
| 04 | `04_Functional_Prep.Rmd` | `pathways_table_filt.csv` (+ archived enzyme MMUPHin check) | 02, HUMAnN CPM tables |
| 05 | `05_Enzyme_Pathway_Analysis.Rmd` | Fig 3 | 02, 04, HUMAnN unstratified EC tables |
| 06 | `06_GO_Analysis.Rmd` | Fig S3, `humann_barplot_metadata_header.tsv` | 02, HUMAnN GO tables |
| 07 | `07_Humann_Stratified_Fig4.Rmd` | Fig 4 input table + genus Fisher stats | 02, 06 (header), stratified P2 tables |
| 08 | `08_Metabolite_Analysis.Rmd` | metabolite analyses (not in paper) | 02 |

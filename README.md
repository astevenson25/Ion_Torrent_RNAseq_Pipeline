# RNA-seq Analysis Pipeline for Ion Torrent Data (Nextflow)

# Overview

This repository contains a Nextflow DSL2 RNA-seq analysis pipeline designed for Ion Torrent sequencing data. The pipeline performs standard RNA-seq processing steps including quality control, read trimming, alignment to a reference genome, and feature-level read counting. Metrics from each step in the preprocessing pipeline are summarized using MultiQC.

The primary goal of this project is to demonstrate:
- Reproducible workflow development using Nextflow
- Modular pipeline design with DSL2
- RNA-seq analysis designed with platform-specific awareness

This pipeline was developed as a portfolio project and is intended to demonstrate skills rather than to serve as a fully generalized production pipeline; more robust pipelines are available through nf-core.

# Pipeline Workflow

This pipeline consists of the following stages:
1. Quality Control of Raw Reads
    - FastQC is run on FASTQ files to assess base quality, read length distribution, and GC content. Since FastQC is primarily designed for Illumina data, Ion Torrent–specific adapter content is not explicitly evaluated.

2. Read Trimming
    - Reads are trimmed to remove low-quality bases and Ion Torrent-specific adapters prior to alignment.

3. Quality Control of Trimmed Reads
    - FastQC is rerun on trimmed reads to confirm improvements in read quality.

4. Read Alignment
    - Trimmed reads are aligned to a reference genome using HISAT2, a splice-aware aligner suitable for RNA-seq data.

5. Feature-Level Read Counting
    - Aligned reads are assigned to genomic features using featureCounts, which generates a count matrix for each sample that can be used for downstream differential expression analysis.

6. Aggregate Reporting
    - Outputs from FastQC, HISAT2, and featureCounts are summarized into a single MultiQC report for streamlined quality assessment.

# Inputs

- FASTQ files (single-end Ion Torrent)
- HISAT2 genome index directory
- Reference genome annotation (GTF)
- Strandness parameters (configurable)

# Outputs

- FastQC reports (raw and trimmed reads)
- Trimmed FASTQ files
- Aligned BAM files
- Feature-level count matrices
- Final MultiQC report that summarizes QC and alignment metrics

# Design Decisions

This pipeline was designed specifically for single-end Ion Torrent RNA-seq data. Ion Torrent sequencing is known to exhibit higher indel error rates in homopolymer regions compared to Illumina platforms, which can impact alignment accuracy [1, 2]. Therefore, conservative trimming and alignment strategies were chosen.

An alignment-based quantification approach was selected to maintain transparency and interpretability during pipeline development and validation.

# Limitations and Future Improvements

The scope of this pipeline is intentionally limited to demonstrate core workflow development using Nextflow and Docker containers for reproducibility. 

Recognized limitations:
- Not optimized for Illumina RNA-seq data (more common)
- No transcript-level quantification
- Alignment-based rather than pseudoalignment-based quantification
- Differential expression analysis not tightly coupled to the pipeline

Future improvements could include optimizing this pipeline for Illumina data (paired-end read input), implementing STAR, and perhaps adding a Nextflow module for differential expression analysis if a routine/standard analysis was needed.

# Downstream Analysis

The count matrices produced by this pipeline can be used for downstream differential expression analysis in R (using DESeq2, for example). In the accompanying analysis for this project, pipeline-generated count matrices were used for differential expression analysis and compared to GEO2R results for the same dataset to assess consistency and reproducibility.

A detailed validation of the pipeline results is available in [`analysis.md`](analysis.md).

# Summary

This project is meant to demonstrate practical experience with RNA-seq data processing, workflow management using Nextflow, and thoughtful consideration for methodological tradeoffs. This pipeline is intended as a transparent, reproducible example of an RNA-seq processing pipeline rather than as a comprehensive framework.


# Data

Raw FASTQ files and reference genomes are not included due to size constraints.
The dataset (GSE176153) can be downloaded from [GEO](https://www.ncbi.nlm.nih.gov/geo/query/acc.cgi?acc=GSE176153).


# References

1. Slatko BE, Gardner AF, Ausubel FM. Overview of Next-Generation Sequencing Technologies. Curr Protoc Mol Biol. 2018 Apr;122(1):e59. doi: 10.1002/cpmb.59. PMID: 29851291; PMCID: PMC6020069.

2. Shin S, Kim Y, Chul Oh S, Yu N, Lee ST, Rak Choi J, Lee KA. Validation and optimization of the Ion Torrent S5 XL sequencer and Oncomine workflow for BRCA1 and BRCA2 genetic testing. Oncotarget. 2017 May 23;8(21):34858-34866. doi: 10.18632/oncotarget.16799. PMID: 28422718; PMCID: PMC5471017.
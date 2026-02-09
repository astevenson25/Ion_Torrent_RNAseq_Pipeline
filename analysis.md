# Objective

The goal of this analysis is to evaluate whether the custom Nextflow RNA-seq pipeline designed here produces count data and differential expression results that are consistent with GEO2R. The dataset used to test this pipeline was GSE176153 from the Gene Expression Omnibus (GEO) [1]. 

This dataset was chosen for its small size, which is normally a statistical disadvantage, but in this instance it proved helpful for pipeline development on a personal computer with limited memory resources. The RNA-seq data in this study was curated from whole-blood samples from patients with and without hypothyroidism and sequenced using single-end RNA-seq technology on the Ion Torrent platform.

While Ion Torrent is typically considered a more affordable technique, this technology struggles with higher error rates in homopolymer regions relative to the Illumina platform, which can lead to indel errors that may impact alignment [2, 3]. The pipeline was designed with Ion Torrent-specific considerations in mind. 

FastQC and MultiQC reports indicated improved per-base quality scores following trimming, consistent with the expected effect of adapter and quality trimming (see below).

Before trimming:
![before_trimming](/analysis_screenshots/before%20_trimming.png)

After trimming:
![after_trimming](/analysis_screenshots/after_trimming.png)

Alignment rates ranged from 84.2-88.6%, which is consistent with expectations for Ion Torrent RNA-seq data. 
 
![alignment_rate](/analysis_screenshots/alignment_rates.png)

Feature-level counts showed broadly comparable library sizes across samples, with the exception of control sample 1, which had a higher number of assigned reads. Most samples contained approximately 3.5 – 6 million assigned reads following low-count filtering.

![assigned_reads](/analysis_screenshots/assigned_reads_fc.png)

Per sample GC content ranged from 52-56% with average read lengths of 108-113 base pairs. This range is consistent with reported Ion Torrent RNA-seq datasets and suggests no extreme GC bias.

![gc_content](/analysis_screenshots/gc_content.png)


# Differential Expression Analysis
Differential expression analysis was performed using DESeq2, identifying 1 gene (HLA-DRB1, ENSG00000196126) as significantly differentially expressed (absolute log2FC > 1, BH adjusted p-value < 0.05). The limited number of differentially expressed genes could be attributed to the small size of the study. With only four biological replicates per condition, DESeq2 applies conservative dispersion estimates, reducing statistical power to detect more subtle expression differences.

The significantly differentially expressed gene my analysis picked up on was HLA-DRB1, which is a MHC class II protein that plays a role in immune activation [4]. This makes contextual sense, considering hypothyroidism is an autoimmune disease and it is reasonable to expect differences in immune activation between hypothyroidism patients and control patients. 

I compared my results with the publicly available analysis of this data on GEO2R. As you can see from the volcano plots below, both the volcano plots are very similar between my analysis and the publicly available GEO2R analysis. The GEO2R analysis also picked up on the same significantly differentially expressed gene (HLA-DRB1) as my pipeline/differential gene expression analysis. 

Custom Pipeline Volcano Plot:

![pipeline_volcano](/analysis_screenshots/pipeline_volcano.png)

GEO2R Volcano Plot:

![geo_volcano](/analysis_screenshots/geo_volcano.png)

![HLA_DRB1](/analysis_screenshots/HLA_DRB1.png)


While exact agreement isn't expected due to differences in preprocessing, alignment, and statistical modeling, there was clearly concordance in both direction and magnitude of differential expression for the top-ranked gene.

The discrepancies between the custom pipeline and GEO2R results likely reflect methodological differences rather than fundamental analytical errors. This comparison provides validation that the RNA-seq preprocessing pipeline is functioning as intended.

# Summary
Overall, the results demonstrate that the custom Nextflow pipeline produces results that are consistent with results generated from publicly available platforms. This analysis serves to validate the pipeline's core functionality while also highlighting areas for future improvement.

## Limitations
- Small sample size limits statistical power
- Single-end sequencing
- Platform-specific biases associated with Ion Torrent data
- Validation performed on a single dataset

# References:
1. https://www.ncbi.nlm.nih.gov/geo/query/acc.cgi?acc=GSE176153

2. Slatko BE, Gardner AF, Ausubel FM. Overview of Next-Generation Sequencing Technologies. Curr Protoc Mol Biol. 2018 Apr;122(1):e59. doi: 10.1002/cpmb.59. PMID: 29851291; PMCID: PMC6020069.

3. Shin S, Kim Y, Chul Oh S, Yu N, Lee ST, Rak Choi J, Lee KA. Validation and optimization of the Ion Torrent S5 XL sequencer and Oncomine workflow for BRCA1 and BRCA2 genetic testing. Oncotarget. 2017 May 23;8(21):34858-34866. doi: 10.18632/oncotarget.16799. PMID: 28422718; PMCID: PMC5471017.

4. Zantut-Wittmann DE, Persoli L, Tambascia MA, Fischer E, Franco Maldonado D, Costa AM, João Pavin E. HLA-DRB1*04 and HLA-DQB1*03 association with the atrophic but not with the goitrous form of chronic autoimmune thyroiditis in a Brazilian population. Horm Metab Res. 2004 Jul;36(7):492-500. doi: 10.1055/s-2004-825732. PMID: 15305234.

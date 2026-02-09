nextflow.enable.dsl=2

// import required processes
include { FASTQC_RAW } from './fastqc_raw.nf'
include { FASTQC_TRIMMED } from './fastqc_trimmed.nf'
include { MULTIQC_FINAL } from './multiqc_final.nf'
include { TRIM } from './trim.nf'
include { ALIGN_HISAT2 } from './align_hisat2.nf'
include { FEATURE_COUNTS } from './count.nf'

workflow {
    /*
    1. FASTQC on Raw Reads
    */ 
    raw_fastq_ch = Channel.fromPath(params.input)
        .map {file -> [ [id: "${file.baseName}", subdir: 'raw', prefix: "${file.baseName}_raw"], file ] }
    fastqc_raw = FASTQC_RAW(raw_fastq_ch)

    /*
    2. FASTQC on Trimmed Reads
    */ 
    trimmed_ch = TRIM(raw_fastq_ch)
        .map { meta, reads ->
            def new_meta = meta.clone()
            new_meta.subdir = "trimmed"
            new_meta.prefix = "${meta.id}_trimmed"
            return [ new_meta, reads ]
        }
    fastqc_trimmed = FASTQC_TRIMMED(trimmed_ch)
    
    /*
    3. Align reads using HISAT2 
    */
    aligned_ch = ALIGN_HISAT2(
        trimmed_ch, 
        params.genome_index_dir, 
        params.strand_hisat2
    )

    /*
    4. Count reads using FeatureCount
    */
    counts_ch = FEATURE_COUNTS(
        aligned_ch.bam,
        params.genome_gtf,
        params.strand_featurecount
    )

    /*
    Generate Final Master MultiQC Report
    */
    
    // Mix all raw channels
    def mixed_reports_ch = Channel.empty()
        .mix(
            fastqc_raw.zip,
            fastqc_trimmed.zip,
            aligned_ch.log,
            counts_ch.summary
        )

    // Filter the mixed channel to extract only the file paths, regardless of tuple status
    def final_reports_list_VAR = mixed_reports_ch
        .map { item -> 
            if (item instanceof java.nio.file.Path) return item
            else if (item instanceof List && item.size() == 2 && item[1] instanceof java.nio.file.Path) return item[1]
            else throw new Exception("Unexpected data structure in final reports collection")
        }
        // Collect into a single list value
        .collect()

    MULTIQC_FINAL("final", final_reports_list_VAR, file('multiqc_config.yaml'))
    
}
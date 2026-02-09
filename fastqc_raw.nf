process FASTQC_RAW { 
    tag "${meta.id}"
    
    publishDir "${params.outdir}/fastqc/raw", mode: 'copy'

    container 'biocontainers/fastqc:v0.11.9_cv8'
    
    // input tuple: allows process to access meta info for naming, and reads for the analysis
    input:
    tuple val(meta), path(reads)
    
    // outputs a zip and html file, creates output directory
    output:
    path "${meta.id}_raw_fastqc.zip", emit: zip
    path "${meta.id}_raw_fastqc.html", emit: html
    
    script:
    """
    # perform fastqc on reads, output to current working directory
    fastqc $reads --outdir .
    
    # Use the baseName property for renaming the default output file
    mv ${reads.baseName}_fastqc.zip ${meta.id}_raw_fastqc.zip
    mv ${reads.baseName}_fastqc.html ${meta.id}_raw_fastqc.html
    """
}
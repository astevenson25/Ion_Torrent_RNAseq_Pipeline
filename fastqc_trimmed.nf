process FASTQC_TRIMMED {
    
    tag "${meta.id}"

    publishDir "${params.outdir}/fastqc/trimmed", mode: 'copy'
    
    container 'biocontainers/fastqc:v0.11.9_cv8'
    
    // input tuple: allows process to access meta info for naming, and reads for the analysis
    input:
    tuple val(meta), path(reads)
    
    // outputs a zip and html file, creates output directory
    output:
    path "${meta.prefix}_fastqc.zip", emit: zip 
    path "${meta.prefix}_fastqc.html", emit: html 
    
    script:
    """
    fastqc $reads
    """
}
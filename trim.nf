process TRIM {

    tag { "${meta.id}" }

    publishDir "${params.outdir}/trimmed", mode: 'copy'

    container 'quay.io/biocontainers/cutadapt:5.2--py310h1fe012e_0'

    // specify resources
    cpus 4

    // input tuple: allows process to access meta info for naming, and reads for the analysis
    input:
    tuple val(meta), path(reads)

    // outputs a tuple
    output:
    tuple val(meta), path("${reads.baseName}_trimmed.fastq.gz"), emit: reads
    
    script:
    """
    cutadapt \
      -a CCATCTCATCCCTGCGTGTCTCCGACTCAG \
      -a CCTCTCTATGGGCAGTCGGTGAT \
      -a A{10} \
      -a T{10} \
      -q 15 \
      --trim-n \
      -m 25 \
      -j "${task.cpus}" \
      -o ${reads.baseName}_trimmed.fastq.gz \
      $reads 
      """
}
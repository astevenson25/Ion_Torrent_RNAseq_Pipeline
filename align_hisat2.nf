process ALIGN_HISAT2 {
    tag { "${meta.id}" }

    publishDir "${params.outdir}/alignment", mode : 'copy'

    //this container has hisat2 and samtools
    container 'quay.io/biocontainers/mulled-v2-b570fc8a7b25c6a733660cda7e105007b53ac501:f7f35d8f4102a5de392cc02fbba2d8fb67efcd8d-0'

    // specify resources
    cpus 4
    memory '10 GB'

    // input tuple: allows process to access meta info for naming, and reads for the analysis
    input:
    tuple val(meta), path(reads)
    path index_dir // Local name for the genome directory
    val strand // Local name for the strand value

    output:
    tuple val (meta), path("${meta.id}.bam"), emit: bam
    path "${meta.id}_hisat2.log", emit: log

    script:
    //define the strandedness flag logic inside script block
    def strandedness = strand != "none" ? "--rna-strandness $strand" : ""
    """
   hisat2 -q \
        -x ${index_dir}/genome \
        -U $reads \
        $strandedness \
        --threads ${task.cpus} \
        2> ${meta.id}_hisat2.log | \
    samtools sort \
        -@ ${task.cpus} \
        -o ${meta.id}.bam -
    """
}
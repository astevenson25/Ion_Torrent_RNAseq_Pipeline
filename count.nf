process FEATURE_COUNTS {
    tag "${meta.id}"

    publishDir "${params.outdir}/counts", mode : 'copy'

    container 'quay.io/biocontainers/subread:2.1.1--h577a1d6_0'

    // input tuple: allows process to access meta info for naming, and reads for the analysis
    input:
    tuple val(meta), path(bam)
    path gtf // path to GTF annotation file
    val strand_fc // strand for feature count

    output:
    tuple val(meta), path("${meta.id}_counts.txt"), emit: counts
    tuple val(meta), path("${meta.id}_counts.txt.summary"), emit: summary

    script:
    """
    featureCounts \
        -s $strand_fc \
        -a $gtf \
        -o ${meta.id}_counts.txt \
        $bam
    """
}
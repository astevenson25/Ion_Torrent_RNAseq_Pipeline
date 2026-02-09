process MULTIQC_FINAL {

    publishDir "${params.outdir}/multiqc", mode: 'copy'

    container 'multiqc/multiqc:v1.33'

    input:
    val report_name
    path qc_reports // takes the collected list of files
    path multiqc_config // specifications for configuring FastQC sections in yaml file

    // outputs html and data files
    output:
    path "${report_name}_multiqc_report.html", emit: html
    path "${report_name}_multiqc_report_data", emit: data 

    script:
    """
    multiqc . -f --title "$report_name" --config "$multiqc_config"
    """
}
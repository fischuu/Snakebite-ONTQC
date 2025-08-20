RUN_FOLDER = Path(features["run_folder"])
SUMMARY_FILE = RUN_FOLDER / features["summary_filename"]
TELEMETRY_FILE = RUN_FOLDER / features["telemetry_filename"]

rule toulliqc__run:
    input:
        summary = SUMMARY_FILE,
        telemetry = TELEMETRY_FILE,
    output:
        report = TOULLIQC / "report.html",
    log:
        TOULLIQC / "toulliqc.log",
    benchmark:
        TOULLIQC / "benchmark/toulliqc.tsv"
    container: docker["toulliqc"]
    threads: config["resources"]["cpu_per_task"]["single_thread"]
    resources:
        cpu_per_task = config["resources"]["cpu_per_task"]["single_thread"],
        mem_per_cpu  = config["resources"]["mem_per_cpu"]["highmem"],
        time         = config["resources"]["time"]["longrun"]
    shell:
        r"""
        toulligqc --report-name summary_only \
                  --sequencing-summary-source {input.summary} \
                  --telemetry-source {input.telemetry} \
                  --html-report-path {output.report} \
                  2>> {log} 1>&2
        """

rule toulliqc:
    """Get all files from toulligqc"""
    input:
        TOULLIQC / "report.html",

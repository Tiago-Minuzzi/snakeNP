configfile: "config.yml"

FASTQ = config["fastq"]
OUTDIR = config["output_directory"]
REFERENCE = config["reference"]
THREADS = config.get("threads", {})

rule all:
    input:
        "LR_out.bam.bai"

rule faidx:
    input:
        REFERENCE
    output:
        REFERENCE + ".fai",
        REFERENCE + ".gzi"
    shell:
        """
        samtools faidx -@ {THREADS} {input}
        """

rule mapping:
    input:
        REFERENCE + ".fai",
        REFERENCE + ".gzi",
        FASTQ
    output:
        B1 = "LR_out.bam"
    shell:
        """
        minimap2 -t {THREADS} -ax map-ont {REFERENCE} {FASTQ} | samtools sort - -@ {THREADS} -o {output.B1}
        """

rule bam_indexing:
    input:
       "LR_out.bam"
    output:
       "LR_out.bam.bai"
    shell:
        """
        samtools index -@ {THREADS} {input}
        """

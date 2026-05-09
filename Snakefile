from pathlib import Path

configfile: "config.yml"

FASTQS = config["fastq_dir"]
SAMPLES_FILE = config["samples_file"]
OUTDIR = config["output_dir"]
REFERENCE = config["reference"]
THREADS = config.get("threads", 8)

CONDA_ENV = "envs/tools.yml"

CLAIR3_MODEL = "/opt/models/r1041_e82_400bps_sup_v500"

FASTQ_EXTS = [".fastq.gz", ".fq.gz", ".fastq", ".fq"]


def resolve_fastq(wildcards):
    sample = wildcards.sample

    for ext in FASTQ_EXTS:
        path = Path(FASTQS) / f"{sample}{ext}"
        if path.exists():
            return str(path)

    raise FileNotFoundError(f"No FASTQ file found for sample '{sample}' in {FASTQS}")


with open(SAMPLES_FILE) as f:
    SAMPLES=[ line.strip() for line in f if line.strip() ]

rule all:
    input:
        expand(f"{OUTDIR}/{{sample}}_clair3_output/merge_output.vcf.gz", sample=SAMPLES)

rule faidx:
    input:
        REFERENCE
    output:
        REFERENCE + ".fai",
        REFERENCE + ".gzi"
    conda:
        CONDA_ENV
    log:
        "logs/faidx.log"
    shell:
        """
        samtools faidx -@ {THREADS} {input}
        """

rule mapping:
    input:
        REFERENCE + ".fai",
        REFERENCE + ".gzi",
        FQ = resolve_fastq
    output:
        B1 = f"{OUTDIR}/{{sample}}.bam"
    conda:
        CONDA_ENV
    log:
        "logs/{sample}.mapping.log"
    benchmark:
        "benchmarks/mapping/{sample}.tsv"
    shell:
        """
        minimap2 -t {THREADS} -ax map-ont {REFERENCE} {input.FQ} | samtools sort - -@ {THREADS} -o {output.B1}
        """

rule bam_indexing:
    input:
       bam = f"{OUTDIR}/{{sample}}.bam"
    output:
       bai = f"{OUTDIR}/{{sample}}.bam.bai"
    conda:
        CONDA_ENV
    log:
        "logs/{sample}.indexing.log"
    shell:
        """
        samtools index -@ {THREADS} {input.bam}
        """

rule mosdepth:
    input:
        bam_file = f"{OUTDIR}/{{sample}}.bam",
        bai_file = f"{OUTDIR}/{{sample}}.bam.bai"
    output:
        f"{OUTDIR}/{{sample}}.mosdepth.summary.txt"
    log:
        "logs/{sample}.mosdepth.log"
    conda:
        CONDA_ENV
    threads:
        THREADS
    shell:
        """
            mosdepth -t {threads} {OUTDIR}/{wildcards.sample} {input.bam_file}
        """

rule sniffles:
    input:
        bam_file = f"{OUTDIR}/{{sample}}.bam",
        bai_file = f"{OUTDIR}/{{sample}}.bam.bai"
    output:
        f"{OUTDIR}/{{sample}}.sniffles_sv.vcf"
    threads:
        THREADS
    conda:
        CONDA_ENV
    shell:
        """
        sniffles \
          --input {input.bam_file} \
          --vcf {output} \
          --threads {threads}
        """

rule clair3:
    input:
        bam_file = f"{OUTDIR}/{{sample}}.bam",
        bai_file = f"{OUTDIR}/{{sample}}.bam.bai",
        ref = REFERENCE,
        ref_fai = REFERENCE + ".fai"
    output:
        vcf = f"{OUTDIR}/{{sample}}_clair3_output/merge_output.vcf.gz"
    params:
        model = CLAIR3_MODEL,
        outdir = f"{Path(OUTDIR).resolve()}/{{sample}}_clair3_output",
        inpdir = f"{Path(OUTDIR).resolve()}",
        ref_dir = f"{Path(REFERENCE).parent}"

    threads:
        THREADS
    shell:
        r"""
        BAM=$(realpath {input.bam_file})
        BAI=$(realpath {input.bai_file})
        REF=$(realpath {input.ref})

        docker run --rm \
        -u $(id -u):$(id -g) \
        -v {params.inpdir}:{params.inpdir} \
        -v {params.ref_dir}:{params.ref_dir} \
        hkubal/clair3:latest \
        run_clair3.sh \
          --bam_fn="$BAM" \
          --ref_fn="$REF" \
          --threads="{threads}" \
          --platform=ont \
          --model_path="{params.model}" \
          --output="{params.outdir}"
        """

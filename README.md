# snakeNP pipeline

A snakemake pipeline for processing reads from Oxford Nanopore from mapping to variant calling.

It's a WIP, but it's already functional.

The pipeline uses minimap2 for read mapping, clair3 and sniffles for variant calling and mosdepth for mapping metrics.

## Usage

Edit the `config.yml` and add the FASTQ file samples prefix in the file `samples.txt`. Then, on the pipeline directory, run:

  `snakemake --cores all`

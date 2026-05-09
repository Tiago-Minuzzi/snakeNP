# snakeNP pipeline

A snakemake pipeline for processing reads from Oxford Nanopore from mapping to variant calling.

It's a WIP, but it's already functional.

The pipeline uses minimap2 for read mapping, clair3 and sniffles for variant calling and mosdepth for mapping metrics.

## Usage

## Install snakemake

First, you need to install snakemake on your system.

  `pip install snakemake`

Edit the `config.yml` and add the FASTQ file samples prefix in the file `samples.txt`. Then, on the pipeline directory, run:

  `snakemake --cores all`

Make sure you have downloaded a [human reference genome](https://ont-open-data.s3.amazonaws.com/references/human/GRCh38/GCA_000001405.15_GRCh38_no_alt_analysis_set.fna.gz). On the `config.yml` file, use the absolute path for the reference genome.

### Use built-in conda environment

Having snakemake installed, you can use the conda environment configured in `envs/tools.yml` as follows:

  `snakemake --cores all --use-conda `

### Custom config file

You can use a custom configuration YAML file running:

  `snakemake --cores all --configfile my_custom_config.yml`

## List of clair3 models

  - hifi
  
  - hifi_revio

  - hifi_sequel2

  - ilmn

  - ont

  - ont_guppy5

  - r1041_e82_400bps_hac_v410

  - r1041_e82_400bps_hac_v500

  - r1041_e82_400bps_hac_v520_with_mv

  - r1041_e82_400bps_hac_with_mv

  - r1041_e82_400bps_sup_v410

  - r1041_e82_400bps_sup_v430_bacteria_finetuned

  - r1041_e82_400bps_sup_v500

  - r1041_e82_400bps_sup_v520_with_mv

  - r1041_e82_400bps_sup_with_mv

  - r941_prom_hac_g360+g422

  - r941_prom_sup_g5014

# Kanban D - pipeline entry point (owner: infra). Each stage lives in its own file and owner's branch:
#   Snakefile     FASTQ -> BAM -> gVCF       (bam branch: Abbagail; haplotype_caller: Alice)
#   vcf.smk       gVCFs -> final trio VCF    (vcf branch: Alice)
#   clinical.smk  pedigree check + candidates (ped branch)
# Run from the repo root (~/GM5_family/mdt):
#   snakemake -s pipeline/main.smk --configfile pipeline/config.yaml --directory results --cores 2

FAMILY = config["family"]

rule kanban_d_all:            # first rule = default target
    input:
        "qc/multiqc_report.html",
        f"vcf/{FAMILY}.final.vcf.gz.tbi",
        f"qc/{FAMILY}.bcftools_stats.txt",
        f"qc/{FAMILY}.mendelian.txt",
        "clinical/candidates.tsv"

include: "Snakefile"
include: "vcf.smk"
include: "clinical.smk"

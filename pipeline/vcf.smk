# Kanban E - BAM -> VCF (vcf branch, owner: Alice)
# Joint genotyping of the trio, normalise, rsIDs, low-quality flags, VEP, stats.
# Included by pipeline/main.smk; uses SAMPLES, REF, REGIONS from pipeline/Snakefile.
# Final handoff: vcf/{family}.final.vcf.gz (+ .tbi), relative to results/.


rule combine_gvcfs:
    input:
        expand("gvcf/{sample}.g.vcf.gz", sample=SAMPLES)
    output:
        "gvcf/{family}.combined.g.vcf.gz"
    params:
        ref=REF, regions=REGIONS,
        gvcfs=lambda wildcards, input: " ".join(f"-V {g}" for g in input)
    log:
        "logs/{family}.combinegvcfs.log"
    shell:
        "gatk CombineGVCFs -R {params.ref} -L {params.regions} {params.gvcfs} -O {output} 2> {log}"


rule genotype_gvcfs:
    input:
        "gvcf/{family}.combined.g.vcf.gz"
    output:
        "vcf/{family}.raw.vcf.gz"
    params:
        ref=REF, regions=REGIONS
    log:
        "logs/{family}.genotypegvcfs.log"
    shell:
        "gatk GenotypeGVCFs -R {params.ref} -L {params.regions} -V {input} -O {output} 2> {log}"


rule normalise:
    # split multi-allelic sites into one line per allele, left-align indels
    input:
        "vcf/{family}.raw.vcf.gz"
    output:
        vcf="vcf/{family}.norm.vcf.gz",
        tbi="vcf/{family}.norm.vcf.gz.tbi"
    params:
        ref=REF
    log:
        "logs/{family}.norm.log"
    shell:
        "bcftools norm -m -any -f {params.ref} -Oz -o {output.vcf} {input} 2> {log} && bcftools index -t {output.vcf}"


rule add_rsids:
    input:
        vcf="vcf/{family}.norm.vcf.gz",
        tbi="vcf/{family}.norm.vcf.gz.tbi"
    output:
        "vcf/{family}.rsid.vcf.gz"
    params:
        dbsnp=config["dbsnp"]
    log:
        "logs/{family}.rsid.log"
    shell:
        "bcftools annotate -a {params.dbsnp} -c ID -Oz -o {output} {input.vcf} 2> {log}"


rule flag_low_quality:
    # sites where any family member has GQ < min_gq or DP < min_dp get FILTER=LowGQDP (flagged, not removed)
    input:
        "vcf/{family}.rsid.vcf.gz"
    output:
        "vcf/{family}.flagged.vcf.gz"
    params:
        gq=config["min_gq"], dp=config["min_dp"]
    log:
        "logs/{family}.flag.log"
    shell:
        "bcftools filter -m + -s LowGQDP "
        "-e 'MIN(FMT/GQ)<{params.gq} || MIN(FMT/DP)<{params.dp}' -Oz -o {output} {input} 2> {log}"


rule vep:
    # offline VEP: gene, HGVS, consequence, gnomAD, ClinVar, SIFT/PolyPhen.
    # --flag_pick marks one consequence per variant (PICK=1), MANE Select first.
    input:
        "vcf/{family}.flagged.vcf.gz"
    output:
        vcf="vcf/{family}.final.vcf.gz",
        stats="qc/{family}.vep_summary.html"
    params:
        ref=REF, cache=config["vep_cache"]
    threads: 2
    log:
        "logs/{family}.vep.log"
    shell:
        "vep --offline --cache --dir_cache {params.cache} --assembly GRCh38 --fasta {params.ref} "
        "--input_file {input} --output_file {output.vcf} --vcf --compress_output bgzip "
        "--everything --flag_pick --pick_order mane_select,canonical,appris,tsl,biotype,ccds,rank,length "
        "--fork {threads} --force_overwrite --stats_file {output.stats} 2> {log}"


rule index_final:
    input:
        "vcf/{family}.final.vcf.gz"
    output:
        "vcf/{family}.final.vcf.gz.tbi"
    shell:
        "bcftools index -t {input}"


rule vcf_stats:
    input:
        "vcf/{family}.final.vcf.gz"
    output:
        "qc/{family}.bcftools_stats.txt"
    params:
        ref=REF
    shell:
        "bcftools stats -s - -F {params.ref} {input} > {output}"

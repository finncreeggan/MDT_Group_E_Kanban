# Kanban E - pedigree check and candidate table (ped branch, owner: infra/me)
# Included by pipeline/main.smk. Handoff 3 to the clinical team: clinical/candidates.tsv (+ PED copy).

PED = config["ped"]
TRIO = config["trio"]          # proband / father / mother sample names


rule mendelian_check:
    # Mendelian errors on good-quality (PASS) sites confirm the pedigree
    input:
        f"vcf/{FAMILY}.final.vcf.gz"
    output:
        "qc/{family}.mendelian.txt"
    params:
        ped=PED
    shell:
        "bcftools +mendelian2 -P {params.ped} -m c -i 'FILTER=\"PASS\"' {input} > {output}"


rule variant_table:
    # one row per variant on the VEP PICK transcript (MANE Select first), genotypes proband/father/mother
    input:
        f"vcf/{FAMILY}.final.vcf.gz"
    output:
        "clinical/{family}.variants.tsv"
    params:
        order=f"{TRIO['proband']},{TRIO['father']},{TRIO['mother']}",
        fields="%CHROM\\t%POS\\t%ID\\t%REF\\t%ALT\\t%FILTER\\t%SYMBOL\\t%Consequence\\t%IMPACT\\t%HGVSc\\t%HGVSp"
               "\\t%MANE_SELECT\\t%EXON\\t%gnomADe_AF\\t%gnomADg_AF\\t%MAX_AF\\t%CLIN_SIG\\t%SIFT\\t%PolyPhen"
               "[\\t%GT:%DP:%GQ]\\n",
        header="CHROM\\tPOS\\tID\\tREF\\tALT\\tFILTER\\tSYMBOL\\tConsequence\\tIMPACT\\tHGVSc\\tHGVSp"
               "\\tMANE_SELECT\\tEXON\\tgnomADe_AF\\tgnomADg_AF\\tMAX_AF\\tCLIN_SIG\\tSIFT\\tPolyPhen"
               "\\tproband\\tfather\\tmother"
    shell:
        "(printf '{params.header}\\n'; "
        "bcftools view -s {params.order} {input} | bcftools +split-vep -s pick -f '{params.fields}') > {output}"


rule candidates:
    input:
        table=f"clinical/{FAMILY}.variants.tsv",
        script=workflow.source_path("../scripts/make_candidates.py")
    output:
        rare=f"clinical/{FAMILY}.rare_coding.tsv",
        cand="clinical/candidates.tsv",
        ped=f"clinical/{FAMILY}.ped"
    params:
        genes=config["pah_genes"], max_af=config["max_af"], ped=PED
    shell:
        "python {input.script} {input.table} {params.genes} {params.max_af} {output.rare} {output.cand} "
        "&& cp {params.ped} {output.ped}"

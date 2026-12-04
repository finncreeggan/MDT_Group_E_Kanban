#!/usr/bin/env python3
"""Turn the VEP variant table for the trio into candidate-variant tables.

Input : TSV from `bcftools +split-vep` (one row per variant, VEP PICK transcript = MANE Select first),
        with genotype columns for proband, father, mother (in that order).
Output: rare_coding.tsv  - rare, protein-changing/splice variants the proband carries, any gene
        candidates.tsv   - the same, restricted to PAH genes (PanelApp green list)

Usage : make_candidates.py variants.tsv pah_genes.txt max_af rare_coding.tsv candidates.tsv
"""
import csv
import sys
from urllib.parse import unquote

variants, gene_file, max_af, out_rare, out_cand = sys.argv[1:6]
max_af = float(max_af)
pah_genes = {g.strip() for g in open(gene_file) if g.strip()}
SPLICE = ("splice_acceptor", "splice_donor", "splice_region")


def af(value):
    """gnomAD frequency as a float; missing ('.' or '') means not seen = 0."""
    try:
        return float(value)
    except ValueError:
        return 0.0


def has_alt(gt):
    return any(a not in ("0", ".") for a in gt.replace("|", "/").split("/"))


def inheritance(proband, father, mother):
    if not has_alt(proband):
        return None
    f, m = has_alt(father), has_alt(mother)
    if f and m:
        return "both parents"
    if f:
        return "paternal"
    if m:
        return "maternal"
    if "." in father or "." in mother:
        return "unknown (parent not called)"
    return "de novo"


columns = ["gene", "HGVSc", "HGVSp", "consequence", "impact", "chrom", "pos", "ref", "alt", "rsID",
           "gnomAD_AF", "max_pop_AF", "ClinVar", "SIFT", "PolyPhen", "exon", "MANE_Select",
           "proband_GT:DP:GQ", "father_GT:DP:GQ", "mother_GT:DP:GQ", "inheritance", "QC"]
rare = []
with open(variants) as fh:
    for r in csv.DictReader(fh, delimiter="\t"):
        gt = {who: r[who].split(":")[0] for who in ("proband", "father", "mother")}
        inh = inheritance(gt["proband"], gt["father"], gt["mother"])
        if inh is None:
            continue                                  # proband does not carry it
        gnomad = max(af(r["gnomADe_AF"]), af(r["gnomADg_AF"]))
        protein = r["IMPACT"] in ("HIGH", "MODERATE") or any(s in r["Consequence"] for s in SPLICE)
        if gnomad >= max_af or not protein:
            continue
        rare.append({
            "gene": r["SYMBOL"], "HGVSc": r["HGVSc"], "HGVSp": unquote(r["HGVSp"]),
            "consequence": r["Consequence"], "impact": r["IMPACT"], "chrom": r["CHROM"], "pos": r["POS"],
            "ref": r["REF"], "alt": r["ALT"], "rsID": r["ID"], "gnomAD_AF": f"{gnomad:.2e}" if gnomad else "absent",
            "max_pop_AF": r["MAX_AF"], "ClinVar": r["CLIN_SIG"], "SIFT": r["SIFT"], "PolyPhen": r["PolyPhen"],
            "exon": r["EXON"], "MANE_Select": r["MANE_SELECT"],
            "proband_GT:DP:GQ": r["proband"], "father_GT:DP:GQ": r["father"], "mother_GT:DP:GQ": r["mother"],
            "inheritance": inh, "QC": r["FILTER"],
        })

for path, rows in ((out_rare, rare), (out_cand, [v for v in rare if v["gene"] in pah_genes])):
    with open(path, "w", newline="") as fh:
        w = csv.DictWriter(fh, fieldnames=columns, delimiter="\t")
        w.writeheader()
        w.writerows(rows)
    print(f"{path}: {len(rows)} variants")

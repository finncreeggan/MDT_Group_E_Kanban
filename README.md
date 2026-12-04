# Kanban E: TRIO-E, MDT simulation (Voyage to planet Jupyter)

GM5 Bioinformatics hackathon, 4 Dec 2026. From the TRIO-E family's raw exome reads to a QC'd VCF and a candidate-variant table for the PAH proband.

## Quick start

```bash
conda activate gm5
cd ~/GM5_family && git clone https://github.com/finncreeggan/MDT_Group_E_Kanban.git mdt
cd mdt && jupyter lab        # open Kanban_E_TRIO-E.ipynb → Restart Kernel and Run All Cells
```

The notebook downloads the reads, runs `pipeline/main.smk` (which includes `Snakefile` → `vcf.smk` → `clinical.smk`), and ends with the candidate table in `results/clinical/candidates.tsv`.

## Team

| Subgroup | Who | Task | Delivers |
|---|---|---|---|
| Bioinformatics | me | Code and data infrastructure, then PED + summary files | repo, `pipeline/config.yaml`, `pipeline/TRIO-E.ped`, candidate table |
| Bioinformatics | Abbagail | FASTQ → sorted, QC'd BAM and CRAM | `results/bam/`, `results/cram/` |
| Bioinformatics | Alice | BAM → QC'd VCF | `results/vcf/TRIO-E.final.vcf.gz` |
| Clinical | … | Variant interpretation (ACGS 2024) and MDT | MDT presentation |

## Docs

- [Workshop summary](docs/WORKSHOP.md)
- [Code management plan](docs/CODE_MANAGEMENT.md): how we use git and GitHub
- [Data management plan](docs/DATA_MANAGEMENT.md): where data lives, handoffs, QC gates

## Rules on one card

Own branch · edit only your files · small PRs into `main` · clear notebook outputs before committing · **never commit data**.

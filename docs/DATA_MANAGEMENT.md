# Data management plan

**Family:** TRIO-E · **Team:** Kanban E · **Working folder:** `~/GM5_family/mdt`

## 1. What data we have

Downloaded with:

```bash
cd ~/GM5_family/mdt
wget -nc https://comparativechrono.github.io/PAH-trio/TRIO-E.tar.gz
tar -xzf TRIO-E.tar.gz
cd TRIO-E && md5sum -c md5sums.txt     # all six must say OK
```

```
TRIO-E/
├── README.md        case notes + read details
├── md5sums.txt      checksums for the six FASTQs
└── data/
    ├── parents/  TRIO-E_1-1_R1/R2.fastq.gz   mother, 61, well     (~24k read pairs)
    │             TRIO-E_1-2_R1/R2.fastq.gz   father, 64, well     (~22k read pairs)
    └── proband/  TRIO-E_2-1_R1/R2.fastq.gz   proband, F, 34, PAH  (~26k read pairs)
```

| Fact | Value | Why it matters |
|---|---|---|
| Assay | Whole exome, Illumina HiSeq 2500, 2 × 126 bp paired-end | Coverage clusters on exons, so restrict calling to the regions BED |
| Regions | Only the six course regions, ~110x over coding exons | Use the course files in `~/GM5_family/resources` (not per-trio ones) |
| Quality encoding | Phred+33, mean Q ≈ 36 | `trimmomatic -phred33` is correct |
| Flowcell / lane | **All three:** `CBE2MANXX`, lane 7 | Read-group IDs must still be **unique per sample** (see config) |
| Reference | `~/GM5_family/reference/GRCh38_GM5.fa` (chr2, 3, 4, 8, 17, already indexed) | Use the same reference for every step, CRAM included |
| Size | 12 MB tarball | Small. Keep it on the VM, no need to compress further |
| Origin | Public, consented volunteer data, altered for teaching | Not real patients, but handle it **as if it were** patient data (see §6) |

**Gotcha:** the parents and the proband are in *different* folders, but the Practical 7 Snakefile expects a single `reads_dir`. The download step therefore links all six files into `TRIO-E/fastq/`:

```bash
mkdir -p TRIO-E/fastq && cd TRIO-E/fastq && ln -sf ../data/*/*.fastq.gz . && cd ../..
```

## 2. Where everything goes

Everything the notebook makes lives in `~/GM5_family/mdt`. Generated folders are **not** in git.

| Folder | Contents | Made by | In git? |
|---|---|---|---|
| `TRIO-E/` | Raw reads. **Read-only, never edit** | download cell | No |
| `results/qc/` | FastQC, MultiQC, duplicate metrics, flagstat, depth | Abbagail | No (copy the MultiQC summary into the notebook) |
| `results/trimmed/` | Trimmed FASTQ (intermediate, deletable) | Abbagail | No |
| `results/bam/` | `{sample}.recal.bam` + `.bai` (**handoff 1**) | Abbagail | No |
| `results/cram/` | `{sample}.cram` + `.crai` (**handoff 1**) | Abbagail | No |
| `results/gvcf/` | `{sample}.g.vcf.gz` + `.tbi` | Alice | No |
| `results/vcf/` | `TRIO-E.final.vcf.gz` + `.tbi` (**handoff 2**) | Alice | No |
| `results/clinical/` | Candidate table (TSV), PED copy, summary (**handoff 3**) | Me | No (the table is shown in the notebook) |
| `logs/` | One log per tool per sample | all | No |
| `pipeline/`, `scripts/`, `docs/`, `*.ipynb` | Code and documentation | all | **Yes** |

## 3. Naming

- Sample IDs exactly as given: `TRIO-E_1-1` (mother), `TRIO-E_1-2` (father), `TRIO-E_2-1` (proband). **No renaming**, because the same ID is used in the read group `SM`, the VCF columns and the PED file.
- Files: `{sample}.{step}.{ext}`, e.g. `TRIO-E_2-1.recal.bam`. Family-level files: `TRIO-E.{step}.vcf.gz`.
- No spaces, no dates in file names (git records the history).

## 4. Handoffs and their QC gates

Each handoff is a **file contract**: the next person can trust the files once the checks pass. Record the numbers in the notebook.

| Handoff | Files | Must pass before handing over |
|---|---|---|
| **1. Abbagail → Alice** | `results/bam/{sample}.recal.bam(.bai)`, `results/cram/{sample}.cram(.crai)` | FastQC/MultiQC reviewed · `samtools quickcheck` passes · `samtools flagstat` mapped ≥ 95% and properly paired high · duplicate rate noted · mean depth over coding exons ≈ 100x (`samtools depth -b regions` or mosdepth) · read group shows the right `SM` (`samtools view -H \| grep @RG`) · CRAM made with `-T` the course reference |
| **2. Alice → clinical team (via me)** | `results/vcf/TRIO-E.final.vcf.gz(.tbi)` | Joint-genotyped trio · normalised (`bcftools norm -m -both -f ref`) · rsIDs + VEP added · low-quality genotypes flagged (e.g. GQ < 20, DP < 10) · `bcftools stats` reviewed (Ti/Tv ~2.8–3.3 for exome) · three samples present with correct names |
| **3. Me → clinical team** | `pipeline/TRIO-E.ped`, `results/clinical/candidates.tsv` | Pedigree confirmed by a Mendelian check (`bcftools +mendelian2 -P TRIO-E.ped`, low error rate). Sex checked if possible. The table has gene, HGVS c./p. (MANE Select), consequence, gnomAD AF, genotype in each person, inheritance (de novo / maternal / paternal) |

**Deadline:** if handoff 2 isn't ready by **14:45**, the clinical team takes the demonstrators' VCF while we keep the pipeline going.

## 5. Provenance (so it can be re-run)

- The notebook prints every tool's version and the md5 check result.
- Everything is driven from `pipeline/config.yaml`. No hard-coded paths inside rules.
- One log file per step in `logs/`. Snakemake keeps track of what was run.
- The git tag `v1.0-handin` marks the exact code that was handed in.

## 6. Security and ethics

- Treat the data as patient data: keep it on the course VM, **don't upload reads, BAMs or VCFs to GitHub, chat tools or web services**. Look variants up by their coordinates or HGVS on gnomAD/ClinVar, rather than uploading files.
- If the GitHub repo is public, it holds code and documentation only. `.gitignore` enforces this.
- Discuss secondary or incidental findings with the team before putting them in the report (the debrief asks about consent).

## 7. After the workshop

- `results/trimmed/` and other intermediates can be deleted. Everything can be regenerated from `TRIO-E.tar.gz` + the repo.
- Keep: the repo (code, docs, notebook), the final VCF, the candidate table, and the MDT slides.

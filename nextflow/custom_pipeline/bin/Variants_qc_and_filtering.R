#!/usr/bin/env Rscript
################################################################################
# Title: Variants QC and filtering
# Author: Sofia Gamino-Estrada 
# Input: A csv with the variants of the whole canine family, and a separated csv
# for each family member
# Output: Two graphs for variant type distribution, one table for each sample 
# with variant counts and one for all samples 
# and a filtered file with variants that are not synonymous and have a MAF > 0.02.
################################################################################
library(data.table)
library(ggplot2)
library(gt)

args = commandArgs(trailingOnly = TRUE)
Family_metadata     = read.csv(args[1])
joint_csv_annotated = read.csv(args[2])
individual_ann_files = list.files(path = ".", pattern = "^fam.*_multianno\\.csv$")
individual_avi_file = list.files(path = ".", pattern = "^fam.*\\.avinput$")
ref_build           = args[length(args)]

#all_variants = read.csv("/home/sgamino/Downloads/Dog_epilepsy/output/annovar_output/complete_family_ann_withGT.canFam6_multianno.csv")

exonic_variants = joint_csv_annotated[joint_csv_annotated$Func.refGene == "exonic",]

AllvariantType_hist = ggplot(joint_csv_annotated, aes(x = Func.refGene, fill = Func.refGene)) +
  geom_bar() +
  theme_minimal() +
  theme(
    axis.text.x = element_text(angle = 45, hjust = 1)
  ) +
  labs(
    title = "Functional Variant Distribution",
    x = "Type of variant",
    y = "Number of variants"
  ) +
  guides(fill = "none")
ggsave("AllVariantType_hist.png", AllvariantType_hist)

Exonic_Variants_hist = ggplot(exonic_variants, aes(x = ExonicFunc.refGene, fill = ExonicFunc.refGene)) +
  geom_bar() +
  theme_minimal() +
  theme(
    axis.text.x = element_text(angle = 45, hjust = 1)
  ) +
  labs(
    title = "Exonic Variant Distribution",
    x = "Type of variant",
    y = "Number of variants"
  ) +
  guides(fill = "none")

ggsave("ExonicVariants_hist.png", Exonic_Variants_hist)

all_variants_qc_table = data.frame(row.names = c("Exonic", "Intronic", 
                                                 "Intergenic", "Downstream", 
                                                 "Upstream", "UTR5", "UTR3", 
                                                 "Splicing", "Total variants", "Mean DP",
                                                 "Median DP", "1Q DP", "3Q DP",
                                                 "Max DP", "Mean QUAL", "Median QUAL", 
                                                 "1Q QUAL", "3Q QUAL", "Max QUAL"))

n_fams = unique(Family_metadata$FAM_ID)

print(colnames(Family_metadata))
print(unique(Family_metadata$FAM_ID))
print(ref_build)
print(individual_ann_files)

for (f in (1:n_fams)) {
  fam_ann_files = grep(paste0("^fam", f, "\\."), individual_ann_files, value = TRUE)
  for (ind in seq_along(fam_ann_files)) {
    print(fam_ann_files)
    name = basename(fam_ann_files[ind])
    name_split = strsplit(name, ".", fixed = TRUE)[[1]]
    dog_role = name_split[2]
    av_filename = paste0("fam", f, ".", dog_role, ".avinput")
    ann_filename = paste0("fam", f, ".", dog_role, ".", ref_build, "_multianno.csv")
    ann_file = read.csv(ann_filename)
    av_file = read.table(av_filename)
    n_exonic = sum(ann_file$Func.refGene == "exonic")
    n_intronic = sum(ann_file$Func.refGene == "intronic")
    n_interg = sum(ann_file$Func.refGene == "intergenic")
    n_downstr = sum(ann_file$Func.refGene == "downstream")
    n_upstr = sum(ann_file$Func.refGene == "upstream")
    n_utr5 = sum(ann_file$Func.refGene == "UTR5")
    n_utr3 = sum(ann_file$Func.refGene == "UTR3")
    n_spl = sum(ann_file$Func.refGene == "splicing")
    smpl_dp_sum = summary(av_file$V8)
    smpl_qual_sum = summary(av_file$V7)
    sample = paste0("P", ind)
    all_variants_qc_table[[sample]] = c(n_exonic, n_intronic, n_interg, n_downstr, 
                                        n_upstr, n_utr5, n_utr3, n_spl, nrow(ann_file),
                                        round(smpl_dp_sum[4]), round(smpl_dp_sum[3]), 
                                        round(smpl_dp_sum[2]), round(smpl_dp_sum[5]),
                                        round(smpl_dp_sum[6]), round(smpl_qual_sum[4]),
                                        round(smpl_qual_sum[3]), round(smpl_qual_sum[2]),
                                        round(smpl_qual_sum[5]), round(smpl_qual_sum[6]))
  }
}

all_variants_qc_gt = all_variants_qc_table |>
  tibble::rownames_to_column(var = "Metrica") |>
  gt(rowname_col = "Metrica") |>
  tab_header(title = "QC de variantes por muestra") |>
  tab_row_group(label = "Anotación funcional", rows = 1:8) |>
  tab_row_group(label = "Profundidad (DP)", rows = 10:14) |>
  tab_row_group(label = "Calidad (QUAL)", rows = 15:19) |>
  fmt_number(columns = everything(), decimals = 0)

gtsave(all_variants_qc_gt, "qc_table.html")

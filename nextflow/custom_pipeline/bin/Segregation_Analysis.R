#!/usr/bin/env Rscript
################################################################################
# Title: Segregation analysis (optimized version by Claude AI)
# Author: Sofia Gamino-Estrada
# Input: Family metadata and a CSV with all the variants from the family.
# Output: Three CSVs: one for the recessive model, other one for the dominant model
# and a last one for the de Novo variants.
################################################################################
args = commandArgs(trailingOnly = TRUE)
Family_metadata           = read.csv(args[1])
Family_variants           = read.csv(args[2])
fam                       = args[3]

# Primer filtro ---------------------------------------------------------------
nonsyn_MAF_filtered_variants = Family_variants[(Family_variants$Func.refGene == "exonic" | Family_variants$Func.refGene == "splicing") & Family_variants$ExonicFunc.refGene != "synonymous SNV" & Family_variants$Dog10k_AF < 0.01,]

# Genotipos -------------------------------------------------------------------
hom_ref      = c("0/0", "0|0")
het          = c("0/1", "1/0", "0|1", "1|0")
phased_het   = c("0|1", "1|0")
unphased_het = setdiff(het, phased_het)
hom_alt      = c("1/1", "1|1")
missing_gt   = "./."   # los hermanos sin dato no excluyen la variante

# Reglas de genotipo permitido ------------------------------------------------
# SEX == 1: hembra; SEX == 0: macho. STATUS == 1: afectado.
# Los machos hemicigotos en chrX se codifican como 0|1 / 1|0.

proband_gt = function(model, male, on_x) {
  if (model == "compound_het") {
    het
  } else if (model == "recessive") {
    if (male && on_x) c(hom_alt, phased_het) else hom_alt
  } else {
    c(hom_alt, het)
  }
}

parent_gt = function(affected, model, hemizygous = FALSE) {
  if (model == "compound_het") {
    if (affected) c(hom_ref, het, hom_alt) else c(hom_ref, het)
  } else if (model == "recessive") {
    if (!affected) c(hom_ref, het)
    else if (hemizygous) c(hom_alt, phased_het)   # padre afectado en chrX
    else hom_alt
  } else {
    if (model == "dominant"){
      if (affected) c(hom_alt, het) else hom_ref
    } else if (model == "deNovo") hom_ref
  }
}

sibling_gt = function(affected, male, model, on_x) {
  gt = if (model == "compound_het") {
    if (affected) het else c(hom_ref, het)
  } else if (model == "recessive") {
    if (affected) {
      if (male && on_x) c(hom_alt, phased_het) else hom_alt
    } else {
      if (!male) c(het, hom_ref)
      else if (on_x) c(hom_ref, unphased_het)
      else c(hom_ref, het)
    }
  } else if (model == "dominant"){
    if (affected) c(hom_alt, het) else hom_ref
  } else if (model == "deNovo") hom_ref
  c(gt, missing_gt)
}

# Función principal -----------------------------------------------------------
# Todo se calcula con máscaras lógicas y se subsetea una sola vez al final.

find_candidates = function(df, model, proband, mother, father, siblings) {
  is_x   = df$Chr == "chrX"          # ajusta a "X" si tu anotación lo usa
  male_p = proband$SEX == 0
  m_aff  = mother$STATUS == 1
  f_aff  = father$STATUS == 1
  
  p_gt = df[[gt_col(proband)]]
  m_gt = df[[gt_col(mother)]]
  f_gt = df[[gt_col(father)]]
  
  # Autosomas (on_x = FALSE) y chrX (on_x = TRUE)
  ok = Reduce(`|`, lapply(c(FALSE, TRUE), function(on_x) {
    region = if (on_x) is_x else !is_x
    region &
      p_gt %in% proband_gt(model, male_p, on_x) &
      m_gt %in% parent_gt(m_aff, model) &
      f_gt %in% parent_gt(f_aff, model, hemizygous = on_x)
  }))
  
  # Hermanos: se combinan con AND
  for (i in seq_len(nrow(siblings))) {
    sib    = siblings[i, ]
    s_gt   = df[[gt_col(sib)]]
    aff    = sib$STATUS == 1
    male   = sib$SEX == 0
    ok = ok & (
      (is_x  & s_gt %in% sibling_gt(aff, male, model, TRUE)) |
        (!is_x & s_gt %in% sibling_gt(aff, male, model, FALSE))
    )
  }
  df[which(ok), ]
}

# Heterocigotos compuestos (autosomas) ----------------------------------------
# Mismo gen: al menos una variante heredada de la madre y otra del padre.
find_compound_hets = function(df, proband, mother, father, siblings) {
  df = find_candidates(df[df$Chr != "chrX", ], "compound_het", proband, mother, father, siblings)
  alt = c(het, hom_alt)
  mat = df[[gt_col(mother)]] %in% alt & df[[gt_col(father)]] %in% hom_ref
  pat = df[[gt_col(father)]] %in% alt & df[[gt_col(mother)]] %in% hom_ref
  healthy = siblings[siblings$STATUS != 1, ]
  keep = logical(nrow(df))

  for (gene in unique(df$Gene.refGene)) {
    g = which(df$Gene.refGene == gene)
    pairs = expand.grid(m = g[mat[g]], p = g[pat[g]])
    # un hermano sano no puede llevar las dos variantes del par
    for (i in seq_len(nrow(healthy))) {
      s_gt  = df[[gt_col(healthy[i, ])]]
      pairs = pairs[!(s_gt[pairs$m] %in% het & s_gt[pairs$p] %in% het), ]
    }
    keep[c(pairs$m, pairs$p)] = TRUE
  }
  df[which(keep), ]
}

gt_col = function(member) paste0(member$ID, "_", member$KINSHIP, "_GT")

# Busqueda por familia -----------------------------------------------------------

members = Family_metadata[Family_metadata$FAM_ID == fam, ]
  
if (!all(members$SEXUAL_CHR_COUNT == 2)) {
  warning("Familia ", fam, ": SEXUAL_CHR_COUNT != 2, se omite.")
  next
}
  
proband  = members[members$KINSHIP == "proband", ]
mother   = members[members$KINSHIP == "mother", ]
father   = members[members$KINSHIP == "father", ]
siblings = members[members$KINSHIP == "sibling", ]

#needed = vapply(list(proband, mother, father), gt_col, character(1))
#if (nrow(siblings) > 0) needed = c(needed, vapply(split(siblings, seq_len(nrow(siblings))), gt_col, character(1)))
#missing_cols = setdiff(needed, colnames(nonsyn_MAF_filtered_variants))
#if (length(missing_cols) > 0) {
#  stop("Para la familia ", fam, ": faltan estos individuos en los metadatos: ", paste(missing_cols, collapse = ", "))
#}
  
recessive = find_candidates(nonsyn_MAF_filtered_variants, "recessive", proband, mother, father, siblings)
comphet   = find_compound_hets(nonsyn_MAF_filtered_variants, proband, mother, father, siblings)
dominant  = find_candidates(nonsyn_MAF_filtered_variants, "dominant",  proband, mother, father, siblings)
deNovo    = find_candidates(nonsyn_MAF_filtered_variants, "deNovo", proband, mother, father, siblings)

# Finalmente escribimos cada df en un csv para mandarlo al output --------------

write.csv(recessive, paste0("family_", fam, "_recessive.csv"), row.names = FALSE)
write.csv(comphet,   paste0("family_", fam, "_compound_het.csv"), row.names = FALSE)
write.csv(dominant,  paste0("family_", fam, "_dominant.csv"),  row.names = FALSE)
write.csv(deNovo,    paste0("family_", fam, "_deNovo.csv"),    row.names = FALSE)

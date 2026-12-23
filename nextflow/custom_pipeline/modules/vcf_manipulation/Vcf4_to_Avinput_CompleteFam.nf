process Vcf4_to_Avinput_CompleteFam {
        input:
        path(annovar_dir)
        tuple val(fam), path(norm_filtered_fam_gVCF), path(norm_filtered_fam_gVCF_idx)

        output:
        tuple val(fam), path("${norm_filtered_fam_gVCF.baseName}.avinput")

        script:
        """
        ${annovar_dir}/convert2annovar.pl -format vcf4old -withzyg ${norm_filtered_fam_gVCF} > ${norm_filtered_fam_gVCF.baseName}.avinput
        """
}

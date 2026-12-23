process Vcf4_to_Avinput_AllDogs {
        input:
        path(annovar_dir)
        tuple path(norm_filtered_gVCF), path(norm_filtered_gVCF_idx)

        output:
        path("${norm_filtered_gVCF.baseName}.avinput")

        script:
        """
        ${annovar_dir}/convert2annovar.pl -format vcf4old -withzyg ${norm_filtered_gVCF} > ${norm_filtered_gVCF.baseName}.avinput
        """
}

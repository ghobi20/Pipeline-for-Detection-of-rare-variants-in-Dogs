
process Vcf4_to_Avinput_Individual {
        input:
        path(annovar_dir)
        tuple val(fam), path(norm_filtered_fam_gVCF), path(norm_filtered_fam_gVCF_idx)

        output:
        tuple val(fam), path("*.avinput"), emit:complete_out                        
	path ("*.avinput"), emit: avinput_only

        script:
        """
        ${annovar_dir}/convert2annovar.pl -format vcf4old -allsample -withzyg -outfile ${fam} ${norm_filtered_GVcf}
        """
}

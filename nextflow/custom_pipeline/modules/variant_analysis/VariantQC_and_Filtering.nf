process VariantQC_and_Filtering {
        input:
        path(Family_metadata)
        path(Anno_variants_complete)
        path(ind_ann_files)
        path(ind_av_files)
        val(ref_build)

        output:
        tuple path("AllVariantType_hist.png"), path("ExonicVariants_hist.png"), path("qc_table.html"), emit: VariantType_Distribution_plots

        script:
        """
        /mnt/data/cgonzaga/sgamino/Dog_epilepsy_project/scripts/nextflow/custom_pipeline/bin/Variants_qc_and_filtering.R ${Family_metadata} ${Anno_variants_complete} ${ind_ann_files} ${ind_av_files} ${ref_build}
        """
}

process SegregationAnalysis {
        input:
        path(Family_Metadata)
        tuple path(Fam_Ann_variants), val(fam)

        output:
        tuple path("family_${fam}_recessive.csv"), path("family_${fam}_dominant.csv"), path("family_${fam}_deNovo.csv"), path("family_${fam}_compound_het.csv"), val(fam), 
emit: candidate_variant_lists

        script:
        """
        /mnt/data/cgonzaga/sgamino/Dog_epilepsy_project/scripts/nextflow/custom_pipeline/bin/Segregation_Analysis.R ${Family_Metadata} ${Fam_Ann_variants} ${fam}
        """
}

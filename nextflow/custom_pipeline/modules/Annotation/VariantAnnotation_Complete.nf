process VariantAnnotation_Complete {
        input:
        path(annovar_dir)
        val(refBuild)
        path(dog_ann_db)
        tuple val(fam), path(complete_avinput)

        output:
        tuple val(fam), path("*.${refBuild}_multianno.csv"), emit: complete_output
	path("*.${refBuild}_multianno.csv"), emit: csv_only

        script:
        def has_fam = fam && fam != 'NO_FAM'
        def prefix = has_fam ? "complete_family_${fam}"	: "AllDogs"
        """
        if [[ "${refBuild}" == "canFam4" ]]; then
                ${annovar_dir}/table_annovar.pl ${complete_avinput} ${dog_ann_db} \
                -buildver "${refBuild}" \
                -out ${prefix} \
                -remove \
                -protocol refGene,Dog10k_AF,canVAS_backbone_minorAllele,canVAS_backbone_MAF,canVAS_IMP_minorAllele,canVAS_IMP_MAF \
                -operation g,f,f,f,f,f \
                -nastring . \
                -csvout
        elif [[ "${refBuild}" == "canFam6" ]]; then
                ${annovar_dir}/table_annovar.pl ${complete_avinput} ${dog_ann_db} \
                -buildver "${refBuild}" \
                -out ${prefix} \
                -remove \
                -protocol refGene,Dog10k_AF \
                -operation g,f \
                -nastring . \
                -csvout
        fi
        """
}

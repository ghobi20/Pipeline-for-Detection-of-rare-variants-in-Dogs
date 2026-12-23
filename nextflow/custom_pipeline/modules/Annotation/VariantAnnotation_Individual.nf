process VariantAnnotation_Individual {
        input:
        path(annovar_dir)
        val(refBuild)
        path(dog_ann_db)
        tuple val(fam), path(individual_avinput)

        output:
        tuple val(fam), path("${individual_avinput.baseName}.${refBuild}_multianno.csv"), emit: complete_out
        path ("${individual_avinput.baseName}.${refBuild}_multianno.csv"), emit: csv_only

        script:
        """
        if [[ "${refBuild}" == "canFam4" ]]; then
                ${annovar_dir}/table_annovar.pl ${individual_avinput} ${dog_ann_db} \
                -buildver "${refBuild}" \
                -out "${individual_avinput.baseName}" \
                -remove \
                -protocol refGene,Dog10k_AF,canVAS_backbone_minorAllele,canVAS_backbone_MAF,canVAS_IMP_minorAllele,canVAS_IMP_MAF \
                -operation g,f,f,f,f,f \
                -nastring . \
                -csvout
        elif [[ "${refBuild}" == "canFam6" ]]; then
                ${annovar_dir}/table_annovar.pl ${individual_avinput} ${dog_ann_db} \
                -buildver "${refBuild}" \
                -out "${individual_avinput.baseName}" \
                -remove \
                -protocol refGene,Dog10k_AF \
                -operation g,f \
                -nastring . \
                -csvout
        fi
        """
}

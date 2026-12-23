process gVCF_Split {
        input:
        tuple val(fam), val(members)
        tuple path(filt_norm_vcf), path(filt_norm_vcf_idx)

        output:
        tuple val(fam), path("fam_${fam}.vcf.gz"), path("fam_${fam}.vcf.gz.csi"), emit: complete
        path("fam_${fam}.vcf.gz"), emit: fam_gVCF

        script:
        def samples = members.collect { "${it.ID}_${it.KINSHIP}" }.join(',')
        """
        module load bcftools/1.22
        bcftools view -s ${samples} ${filt_norm_vcf} -Ou | \
        bcftools view -i 'AC>0' -Oz -o fam_${fam}.vcf.gz
        bcftools index fam_${fam}.vcf.gz
        """
}

process Bcftools_Normalization {
        input:
        path(RefGenomeFile)
        path(RefGenomeFile_idx)
        path(joined_GVcf)
        path(joined_GVcf_idx)   

        output:
        tuple path("${joined_GVcf.simpleName}_norm.vcf.gz"), path("${joined_GVcf.simpleName}_norm.vcf.gz.csi")

        script:
        """
        module load bcftools/1.22       

        echo -e "[\$(date)] El llamado de variantes ha sido exitoso. Normalizando GVcf"

        bcftools norm -m -any -f ${RefGenomeFile} ${joined_GVcf} -o ${joined_GVcf.simpleName}_norm.vcf.gz -Oz
        bcftools index ${joined_GVcf.simpleName}_norm.vcf.gz
        """
}

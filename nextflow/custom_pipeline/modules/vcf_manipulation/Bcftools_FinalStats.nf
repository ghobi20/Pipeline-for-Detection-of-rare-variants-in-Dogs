process Bcftools_FinalStats {
        input:
        tuple path(norm_filtered_GVcf), path(norm_filtered_GVcf_idx)

        output:
        path("${norm_filtered_GVcf.simpleName}.metrics.txt")

        script:
        """
        module load bcftools/1.22

        bcftools stats ${norm_filtered_GVcf} > ${norm_filtered_GVcf.simpleName}.metrics.txt
        """
}

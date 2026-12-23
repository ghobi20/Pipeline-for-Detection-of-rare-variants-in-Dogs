process Bcftools_Filtration {
        input:
        tuple path(norm_GVcf), path(norm_GVcf_idx)

        output:
        tuple path("${norm_GVcf.simpleName}_filtered.vcf.gz"), path("${norm_GVcf.simpleName}_filtered.vcf.gz.csi")

        script:
        """
	module load bcftools/1.22
        bcftools filter -S . -i "QUAL>30 & FMT/GQ>30 & FMT/DP>10 & ((GT=='RR' & FMT/AD[:1]<=1) | (GT=='AA' & FMT/AD[:0]<=1) | (GT=='het' & FMT/AD[:1]/(FMT/AD[:0]+FMT/AD[:1])>0.2 & FMT/AD[:1]/(FMT/AD[:0]+FMT/AD[:1])<0.8))" new_joint_germline_norm.vcf.gz -Oz -o new_joint_germline_norm_filtered.vcf.gz
        bcftools index ${norm_GVcf.simpleName}_filtered.vcf.gz
        """
}



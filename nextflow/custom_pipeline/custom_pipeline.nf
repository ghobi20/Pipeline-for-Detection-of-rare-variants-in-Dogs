include { AnnDatabaseDownload as AnnDatabaseDownload }                   from '/mnt/data/cgonzaga/sgamino/Dog_epilepsy_project/scripts/nextflow/custom_pipeline/modules/Data_Download/AnnDatabaseDownload.nf'
include { VariantAnnotation_Individual as VariantAnnotation_Individual } from '/mnt/data/cgonzaga/sgamino/Dog_epilepsy_project/scripts/nextflow/custom_pipeline/modules/Annotation/VariantAnnotation_Individual.nf'
include { Bcftools_Normalization as Bcftools_Normalization }             from '/mnt/data/cgonzaga/sgamino/Dog_epilepsy_project/scripts/nextflow/custom_pipeline/modules/vcf_manipulation/Bcftools_Normalization.nf'
include { Bcftools_Filtration as Bcftools_Filtration }                   from '/mnt/data/cgonzaga/sgamino/Dog_epilepsy_project/scripts/nextflow/custom_pipeline/modules/vcf_manipulation/Bcftools_Filtration.nf'
include { Bcftools_FinalStats as Bcftools_FinalStats }                   from '/mnt/data/cgonzaga/sgamino/Dog_epilepsy_project/scripts/nextflow/custom_pipeline/modules/vcf_manipulation/Bcftools_FinalStats.nf'
include { Vcf4_to_Avinput_AllDogs as Vcf4_to_Avinput_AllDogs }           from '/mnt/data/cgonzaga/sgamino/Dog_epilepsy_project/scripts/nextflow/custom_pipeline/modules/vcf_manipulation/Vcf4_to_Avinput_AllDogs.nf'
include { Vcf4_to_Avinput_CompleteFam as Vcf4_to_Avinput_CompleteFam }   from '/mnt/data/cgonzaga/sgamino/Dog_epilepsy_project/scripts/nextflow/custom_pipeline/modules/vcf_manipulation/Vcf4_to_Avinput_CompleteFam'
include { Vcf4_to_Avinput_Individual as Vcf4_to_Avinput_Individual }     from '/mnt/data/cgonzaga/sgamino/Dog_epilepsy_project/scripts/nextflow/custom_pipeline/modules/vcf_manipulation/Vcf4_to_Avinput_Individual.nf'
include { VariantQC_and_Filtering as VariantQC_and_Filtering }           from '/mnt/data/cgonzaga/sgamino/Dog_epilepsy_project/scripts/nextflow/custom_pipeline/modules/variant_analysis/VariantQC_and_Filtering.nf'
include { SegregationAnalysis as SegregationAnalysis }                   from '/mnt/data/cgonzaga/sgamino/Dog_epilepsy_project/scripts/nextflow/custom_pipeline/modules/variant_analysis/SegregationAnalysis.nf'
include { gVCF_Split as gVCF_Split }                                     from '/mnt/data/cgonzaga/sgamino/Dog_epilepsy_project/scripts/nextflow/custom_pipeline/modules/vcf_manipulation/gVCF_Split.nf'
include { VariantAnnotation_Complete as VariantAnnotation_Family  }      from '/mnt/data/cgonzaga/sgamino/Dog_epilepsy_project/scripts/nextflow/custom_pipeline/modules/Annotation/VariantAnnotation_Complete.nf'
include { VariantAnnotation_Complete as VariantAnnotation_AllDogs }      from '/mnt/data/cgonzaga/sgamino/Dog_epilepsy_project/scripts/nextflow/custom_pipeline/modules/Annotation/VariantAnnotation_Complete.nf'
include { GT_Assignment_to_AnnVariants as GT_Assignment_to_AnnVariants } from '/mnt/data/cgonzaga/sgamino/Dog_epilepsy_project/scripts/nextflow/custom_pipeline/modules/Annotation/GT_Assignment_to_AnnVariants'

workflow {

	// Variant annotation starts here

	family_metadata_ch = channel.fromPath(params.Family_metadata)

	family_metadata_map = channel.fromPath(params.Family_metadata)
				.splitCsv(header:true)
				.map { row -> tuple(row.FAM_ID, row) }
				.groupTuple()		

        Bcftools_Normalization(channel.fromPath(params.refGenomePath), channel.fromPath(params.refGenomeIdxPath), channel.fromPath(params.GVcf_joint_path), channel.fromPath(params.GVcf_joint_idx_path))   

        Bcftools_Filtration(Bcftools_Normalization.out)

	Bcftools_FinalStats(Bcftools_Filtration.out)

	gVCF_Split(family_metadata_map, Bcftools_Filtration.out.first())

        annovar_dir_ch = channel.value(file(params.annovar_dir))

	Vcf4_to_Avinput_AllDogs(annovar_dir_ch, Bcftools_Filtration.out)

	Vcf4_to_Avinput_CompleteFam(annovar_dir_ch, gVCF_Split.out.complete)

        Vcf4_to_Avinput_Individual(annovar_dir_ch, gVCF_Split.out.complete)

	if (params.annDatabaseDir == null){
	        Ann_database_dir_ch = AnnDatabaseDownload(channel.value(params.refGenomeBuild))
	} else {
		Ann_database_dir_ch = channel.value(file(params.annDatabaseDir))
	}

	no_fam_vcf4 = Vcf4_to_Avinput_AllDogs.out.map { avinput -> ['NO_FAM', avinput]}

        VariantAnnotation_AllDogs(annovar_dir_ch, channel.value(params.refGenomeBuild), Ann_database_dir_ch, no_fam_vcf4)
        VariantAnnotation_Family(annovar_dir_ch, channel.value(params.refGenomeBuild), Ann_database_dir_ch, Vcf4_to_Avinput_CompleteFam.out)
        VariantAnnotation_Individual(annovar_dir_ch, channel.value(params.refGenomeBuild), Ann_database_dir_ch, Vcf4_to_Avinput_Individual.out.complete_out.transpose())

        GT_Assignment_to_AnnVariants(VariantAnnotation_Family.out.complete_output.join(gVCF_Split.out.complete), channel.value(params.refGenomeBuild))

	VariantQC_and_Filtering(channel.fromPath(params.Family_metadata), VariantAnnotation_AllDogs.out.csv_only, VariantAnnotation_Individual.out.csv_only.collect(), Vcf4_to_Avinput_Individual.out.avinput_only.collect(), channel.value(params.refGenomeBuild))

	SegregationAnalysis(file(params.Family_metadata), GT_Assignment_to_AnnVariants.out)

	publish:
	bcftools_normalization_out       = Bcftools_Normalization.out
	bcftools_filtration_out          = Bcftools_Filtration.out
	bcftools_finalstats_out          = Bcftools_FinalStats.out
        vcf4_to_avinput_alldogs          = Vcf4_to_Avinput_AllDogs.out
	vcf4_to_avinput_complete_fam     = Vcf4_to_Avinput_CompleteFam.out
	vcf4_to_avinput_individual       = Vcf4_to_Avinput_Individual.out.complete_out
        variant_annotation_alldogs       = VariantAnnotation_AllDogs.out.csv_only
        variant_annotation_family        = VariantAnnotation_Family.out.csv_only
	variant_annotation_individual    = VariantAnnotation_Individual.out.complete_out
	gt_assignment_to_annvariants_out = GT_Assignment_to_AnnVariants.out
	gVCF_fam_split                   = gVCF_Split.out.complete
	variantQC_and_filtering          = VariantQC_and_Filtering.out.VariantType_Distribution_plots
	segregation_analysis             = SegregationAnalysis.out.candidate_variant_lists
}

output {

	bcftools_normalization_out {
		path 'VariantCalling/Normalized/'
	}

	bcftools_filtration_out {
		path 'VariantCalling/Filtered/'
	}

	bcftools_finalstats_out {
		path 'VariantCalling/Filtered/Metrics'
	}

	vcf4_to_avinput_alldogs {
		path 'Annotation/Vcf4_2_Avinput/Complete'
	}

	vcf4_to_avinput_complete_fam {
		path 'Annotation/Vcf4_2_Avinput/Complete/Families/'
	}

        vcf4_to_avinput_individual {
                path {fam, avinput -> "Annotation/Vcf4_2_Avinput/Individual/Fam_${fam}"}
        }

        variant_annotation_alldogs {
                path 'Annotation/Complete'
        }

	variant_annotation_family {
                path 'Annotation/Complete/Families'
        }

        variant_annotation_individual {
                path {fam, ann -> "Annotation/Individual/Fam_${fam}"}
        }

        gt_assignment_to_annvariants_out {
                path 'Annotation/with_GT'
        }

	gVCF_fam_split {
		path 'VariantCalling/Filtered/Families'
	}

	variantQC_and_filtering {
		path 'Annotation/QCPlots'
	}

	segregation_analysis {
		path {recessive, dominant, deNovo, compound_het, fam -> "Candidate_variants/Fam_${fam}"}
	}
}

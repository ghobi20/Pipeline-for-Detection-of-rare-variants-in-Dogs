process AnnDatabaseDownload{
        input:
        val(RefGenome)

        output:
        path("dog_ann_db")

        when:
        parms.annDir = null

        script: 
        def Dog10k_AF
        def ncbiRefSeqLink
        def refGene
        def refGeneMrna
        def refSeq
        def canVAS_backbone_MAF
        def canVAS_backbone_minorAllele
        def canVAS_IMP_MAF
        def canVAS_IMP_minorAllele
        def key

        key = "--header='Authorization: Bearer *'"

        if (RefGenome == "canFam4"){
                Dog10k_AF = "${key} 'https://zenodo.org/api/records/23021088/draft/files/canFam4_Dog10k_AF.txt/content'"
                ncbiRefSeqLink = "${key} 'https://zenodo.org/api/records/23021088/draft/files/canFam4_ncbiRefSeqLink.txt/content'"
                refGene = "${key} 'https://zenodo.org/api/records/23021088/draft/files/canFam4_refGene.txt/content'"
                refGeneMrna = "${key} 'https://zenodo.org/api/records/23021088/draft/files/canFam4_refGeneMrna.fa/content'"
                refSeq = "${key} 'https://zenodo.org/api/records/23021088/draft/files/canFam4.fa/content'"
                canVAS_backbone_MAF = "${key} 'https://zenodo.org/api/records/23021088/draft/files/canFam4_canVAS_backbone_MAF.txt/content'"
                canVAS_backbone_minorAllele = "${key} 'https://zenodo.org/api/records/23021088/draft/files/canFam4_canVAS_backbone_minorAllele.txt/content'"
                canVAS_IMP_MAF = "${key} 'https://zenodo.org/api/records/23021088/draft/files/canFam4_canVAS_IMP_MAF.txt/content'"
                canVAS_IMP_minorAllele = "${key} 'https://zenodo.org/api/records/23021088/draft/files/canFam4_canVAS_IMP_minorAllele.txt/content'"      

        } else if (RefGenome == "canFam6"){
                Dog10k_AF = "${key} 'https://zenodo.org/api/records/23021088/draft/files/canFam6_Dog10k_AF.txt/content'"
                ncbiRefSeqLink = "${key} 'https://zenodo.org/api/records/23021088/draft/files/canFam6_ncbiRefSeqLink.txt/content'"
                refGene = "${key} 'https://zenodo.org/api/records/23021088/draft/files/canFam6_refGene.txt/content'"
                refGeneMrna = "${key} 'https://zenodo.org/api/records/23021088/draft/files/canFam6_refGeneMrna.fa/content'"
                refSeq = "${key} 'https://zenodo.org/api/records/23021088/draft/files/canFam6.fa/content'"
        }       

        """
        mkdir -p dog_ann_db/${RefGenome}_seq

        wget -O ${RefGenome}_Dog10k_AF.txt ${Dog10k_AF}
        mv ${RefGenome}_Dog10k_AF.txt dog_ann_db
        wget -O ${RefGenome}_ncbiRefSeqLink.txt ${ncbiRefSeqLink}
        mv ${RefGenome}_ncbiRefSeqLink.txt dog_ann_db
        wget -O ${RefGenome}_refGene.txt ${refGene}
        mv ${RefGenome}_refGene.txt dog_ann_db
        wget -O ${RefGenome}_refGeneMrna.fa ${refGeneMrna}
        mv ${RefGenome}_refGeneMrna.fa dog_ann_db
        wget -O ${RefGenome}.fa ${refSeq}
        mv ${RefGenome}.fa dog_ann_db/${RefGenome}_seq

        if [[ "${RefGenome}" == "canFam4" ]]; then
                wget -O ${RefGenome}_canVAS_backbone_MAF.txt ${canVAS_backbone_MAF}
                mv ${RefGenome}_canVAS_backbone_MAF.txt dog_ann_db
                wget -O ${RefGenome}_canVAS_backbone_minorAllele.txt ${canVAS_backbone_minorAllele}
                mv ${RefGenome}_canVAS_backbone_minorAllele.txt dog_ann_db
        tuple val(fam), path(complete_avinput)
                wget -O ${RefGenome}_canVAS_IMP_MAF.txt ${canVAS_IMP_MAF}
                mv ${RefGenome}_canVAS_IMP_MAF.txt dog_ann_db
                wget -O ${RefGenome}_canVAS_IMP_minorAllele.txt ${canVAS_IMP_minorAllele}
                mv ${RefGenome}_canVAS_IMP_minorAllele.txt dog_ann_db
        fi
        """
}

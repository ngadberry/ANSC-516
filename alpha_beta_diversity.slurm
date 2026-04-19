#!/bin/sh -l

#SBATCH --nodes=1                    ##number of requested nodes (a node is a group of CPUs)
#SBATCH -n 24		             ##number of requested CPUs
#SBATCH -p cpu                       ##requesting CPUs not GPUs
#SBATCH --time=24:00:00              ##time requested
#SBATCH --job-name diversity       ##name of job
#SBATCH -A microbiome                ##name of the queue you are using. Could be scholar or microbiome if you are on snyder

#########################################################################

echo "Start time"
date +"%d %B %Y %H:%M:%S"

#step 1, cd into the proper directory. This directory must already exist

cd /depot/microbiome/data/ANSC516/nduvanen/nduvanen/sorghum_project/seqs

pwd

#step 2, Load modules to get the software
module load biocontainers
module load qiime2

#step 3, Run the code you want


#Statistical testing biotypeK
qiime diversity alpha-group-significance \
  --i-alpha-diversity core-metrics-biotypeK/faith_pd_vector.qza \
  --m-metadata-file metadata.tsv \
  --o-visualization core-metrics-biotypeK/faith-pd-group-significance.qzv

#Statistical testing biotypeE
qiime diversity alpha-group-significance \
  --i-alpha-diversity core-metrics-biotypeE/faith_pd_vector.qza \
  --m-metadata-file metadata.tsv \
  --o-visualization core-metrics-biotypeE/faith-pd-group-significance.qzv

#biotypeK
qiime diversity alpha-group-significance \
  --i-alpha-diversity core-metrics-biotypeK/evenness_vector.qza \
  --m-metadata-file metadata.tsv \
  --o-visualization core-metrics-biotypeK/evenness-group-significance.qzv

#biotypeE
qiime diversity alpha-group-significance \
  --i-alpha-diversity core-metrics-biotypeE/evenness_vector.qza \
  --m-metadata-file metadata.tsv \
  --o-visualization core-metrics-biotypeE/evenness-group-significance.qzv

#biotypeK
qiime diversity alpha-group-significance \
  --i-alpha-diversity core-metrics-biotypeK/shannon_vector.qza \
  --m-metadata-file metadata.tsv \
  --o-visualization core-metrics-biotypeK/shannon-group-significance.qzv

#biotypeE
qiime diversity alpha-group-significance \
  --i-alpha-diversity core-metrics-biotypeE/shannon_vector.qza \
  --m-metadata-file metadata.tsv \
  --o-visualization core-metrics-biotypeE/shannon-group-significance.qzv

#biotypeK
qiime diversity alpha-group-significance \
  --i-alpha-diversity core-metrics-biotypeK/observed_features_vector.qza \
  --m-metadata-file metadata.tsv \
  --o-visualization core-metrics-biotypeK/observed_features-group-significance.qzv

#biotypeE
qiime diversity alpha-group-significance \
  --i-alpha-diversity core-metrics-biotypeE/observed_features_vector.qza \
  --m-metadata-file metadata.tsv \
  --o-visualization core-metrics-biotypeE/observed_features-group-significance.qzv

#biotypeK
qiime diversity beta-group-significance \
  --i-distance-matrix core-metrics-biotypeK/unweighted_unifrac_distance_matrix.qza \
  --m-metadata-file metadata.tsv \
  --m-metadata-column Sorghum_Cultivar \
  --o-visualization core-metrics-biotypeK/unweighted-unifrac-body-site-significance.qzv \
  --p-pairwise

#biotypeE
qiime diversity beta-group-significance \
  --i-distance-matrix core-metrics-biotypeE/unweighted_unifrac_distance_matrix.qza \
  --m-metadata-file metadata.tsv \
  --m-metadata-column Sorghum_Cultivar \
  --o-visualization core-metrics-biotypeE/unweighted-unifrac-body-site-significance.qzv \
  --p-pairwise

#Make ordination
#biotypeK
qiime emperor plot \
  --i-pcoa core-metrics-biotypeK/unweighted_unifrac_pcoa_results.qza \
  --m-metadata-file metadata.tsv \
  --p-custom-axes Collection_Date \
  --o-visualization core-metrics-biotypeK/unweighted-unifrac-emperor-days-since-experiment-start.qzv
#biotypeE
qiime emperor plot \
  --i-pcoa core-metrics-biotypeE/unweighted_unifrac_pcoa_results.qza \
  --m-metadata-file metadata.tsv \
  --p-custom-axes Collection_Date \
  --o-visualization core-metrics-biotypeE/unweighted-unifrac-emperor-days-since-experiment-start.qzv

#biotypeK
qiime emperor plot \
  --i-pcoa core-metrics-biotypeK/bray_curtis_pcoa_results.qza \
  --m-metadata-file metadata.tsv \
  --p-custom-axes Collection_Date \
  --o-visualization core-metrics-biotypeK/bray-curtis-emperor-days-since-experiment-start.qzv
#biotypeE
qiime emperor plot \
  --i-pcoa core-metrics-biotypeE/bray_curtis_pcoa_results.qza \
  --m-metadata-file metadata.tsv \
  --p-custom-axes Collection_Date \
  --o-visualization core-metrics-biotypeE/bray-curtis-emperor-days-since-experiment-start.qzv

#step4 will have ANCOM-BC in it!

echo "End time"
date +"%d %B %Y %H:%M:%S"

#to run: sbatch step3.slurm

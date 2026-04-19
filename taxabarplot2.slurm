#!/bin/sh -l

#SBATCH --nodes=1                    ##number of requested nodes (a node is a group of CPUs)
#SBATCH -n 24		             ##number of requested CPUs
#SBATCH -p cpu                       ##requesting CPUs not GPUs
#SBATCH --time=24:00:00              ##time requested
#SBATCH --job-name taxabarplots       ##name of job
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
echo "Export"
qiime tools export \
  --input-path taxonomy.qza \
  --output-path exported-taxonomy

echo "filter"
qiime feature-table filter-features \
  --i-table table.qza \
  --m-metadata-file exported-taxonomy/taxonomy.tsv \
  --o-filtered-table table_with_taxonomy.qza


echo "Make Barplot"
qiime taxa barplot \
  --i-table table_with_taxonomy.qza \
  --i-taxonomy taxonomy.qza \
  --m-metadata-file metadata.tsv \
  --o-visualization taxa-bar-plots.qzv


#step4 will have ANCOM-BC in it!

echo "End time"
date +"%d %B %Y %H:%M:%S"

#to run: sbatch step3.slurm

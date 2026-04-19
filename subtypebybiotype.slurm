#!/bin/sh -l

#SBATCH --nodes=1                    ##number of requested nodes (a node is a group of CPUs)
#SBATCH -n 24		             ##number of requested CPUs
#SBATCH -p cpu                       ##requesting CPUs not GPUs
#SBATCH --time=20:00:00              ##time requested
#SBATCH --job-name MP-pipeline       ##name of job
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

##reanalysis based on feedback from Project Assignment 5:Diversity

echo "subset Biotype K"

qiime feature-table filter-samples \
  --i-table table.qza \
  --m-metadata-file metadata.tsv \
  --p-where "[Host_Genotype]='biotype K'" \
  --o-filtered-table table-biotypeK.qza

echo "subset Biotype E"
qiime feature-table filter-samples \
  --i-table table.qza \
  --m-metadata-file metadata.tsv \
  --p-where "[Host_Genotype]='biotype E'" \
  --o-filtered-table table-biotypeE.qza

echo "Filter representative sequences biotype K"
qiime feature-table filter-seqs \
  --i-data rep-seqs.qza \
  --i-table table-biotypeK.qza \
  --o-filtered-data rep-seqs-biotypeK.qza


echo "Filter representative sequences biotype E"
qiime feature-table filter-seqs \
  --i-data rep-seqs.qza \
  --i-table table-biotypeE.qza \
  --o-filtered-data rep-seqs-biotypeE.qza

echo "Rebuild phylogeny biotype K"
qiime phylogeny align-to-tree-mafft-fasttree \
  --i-sequences rep-seqs-biotypeK.qza \
  --o-alignment aligned-biotypeK.qza \
  --o-masked-alignment masked-aligned-biotypeK.qza \
  --o-tree unrooted-tree-biotypeK.qza \
  --o-rooted-tree rooted-tree-biotypeK.qza

echo "Rebuild phylogeny biotype E"
qiime phylogeny align-to-tree-mafft-fasttree \
  --i-sequences rep-seqs-biotypeE.qza \
  --o-alignment aligned-biotypeE.qza \
  --o-masked-alignment masked-aligned-biotypeE.qza \
  --o-tree unrooted-tree-biotypeE.qza \
  --o-rooted-tree rooted-tree-biotypeE.qza

echo "Rerun core metrics biotype K"
qiime diversity core-metrics-phylogenetic \
  --i-phylogeny rooted-tree-biotypeK.qza \
  --i-table table-biotypeK.qza \
  --p-sampling-depth 271000 \
  --m-metadata-file metadata.tsv \
  --output-dir core-metrics-biotypeK

echo "Rerun core metrics biotype E"
qiime diversity core-metrics-phylogenetic \
  --i-phylogeny rooted-tree-biotypeE.qza \
  --i-table table-biotypeE.qza \
  --p-sampling-depth 271000 \
  --m-metadata-file metadata.tsv \
  --output-dir core-metrics-biotypeE


echo "End time"
date +"%d %B %Y %H:%M:%S"

#to run: sbatch reanalysis.slurm

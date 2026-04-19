#!/bin/sh -l

#SBATCH --nodes=1                    ##number of requested nodes (a node is a group of CPUs)
#SBATCH -n 10		             ##number of requested CPUs
#SBATCH -p cpu                       ##requesting CPUs not GPUs
#SBATCH --time=04:00:00              ##time requested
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


echo "Collapse to good level (Family = Level 5)"
qiime taxa collapse \
  --i-table table-no-mito-no-chloro.qza \
  --i-taxonomy taxonomy.qza \
  --p-level 7 \
  --o-collapsed-table table-nomito-nochloro-lvl7.qza

echo "Filter low-abundance taxa"
qiime feature-table filter-features \
  --i-table table-nomito-nochloro-lvl7.qza \
  --p-min-frequency 10 \
  --o-filtered-table table-nomito-nochloro-lvl7-filtered.qza

echo "add pseducounts for ANCOM-BC"
qiime composition add-pseudocount \
  --i-table table-nomito-nochloro-lvl7-filtered.qza \
  --o-composition-table comp--nomito-nochloro-lvl7-filtered.qza

echo "Run ANCOM-BC for Host_Genotype (biotype)"
qiime composition ancombc \
  --i-table table-nomito-nochloro-lvl7-filtered.qza \
  --m-metadata-file metadata.tsv \
  --p-formula 'Host_Genotype' \
  --o-differentials ancombc-genotype-nomito-nochloro-lvl7-filtered.qza

qiime composition da-barplot \
  --i-data ancombc-genotype-nomito-nochloro-lvl7-filtered.qza \
  --p-significance-threshold 0.05 \
  --p-level-delimiter ';' \
  --o-visualization da-barplot-genotype-nomito-nochloro-lvl7-filtered.qzv

echo "Run ANCOM-BC for Sorghum_Cultivar"
qiime composition ancombc \
  --i-table table-nomito-nochloro-lvl7-filtered.qza \
  --m-metadata-file metadata.tsv \
  --p-formula 'Sorghum_Cultivar' \
  --o-differentials ancombc-cultivar-nomito-nochloro-lvl7-filtered.qza

qiime composition da-barplot \
  --i-data ancombc-cultivar-nomito-nochloro-lvl7-filtered.qza \
  --p-significance-threshold 0.05 \
  --p-level-delimiter ';' \
  --o-visualization da-barplot-cultivar-nomito-nochloro-lvl7-filtered.qzv

echo "Run ANCOM-BC with both variables"
qiime composition ancombc \
  --i-table table-nomito-nochloro-lvl7-filtered.qza \
  --m-metadata-file metadata.tsv \
  --p-formula 'Host_Genotype + Sorghum_Cultivar' \
  --o-differentials ancombc-combined-nomito-nochloro-lvl7-filtered.qza

qiime composition da-barplot \
  --i-data ancombc-combined-nomito-nochloro-lvl7-filtered.qza \
  --p-significance-threshold 0.05 \
  --p-level-delimiter ';' \
  --o-visualization da-barplot-combined-nomito-nochloro-lvl7-filtered.qzv

#####################################
#OLD SCRIPT

#echo "Filter away some sample types and do ancom"
#qiime feature-table filter-samples \
 # --i-table table.qza \
  #--m-metadata-file sample-metadata.tsv \
  #--p-where "[body-site]='gut'" \
  #--o-filtered-table gut-table.qza

#qiime composition add-pseudocount \
 # --i-table gut-table.qza \
 # --o-composition-table comp-gut-table.qza

#qiime composition ancombc \
 # --i-table gut-table.qza \
 # --m-metadata-file sample-metadata.tsv \
 # --p-formula 'subject' \
 # --o-differentials ancombc-subject.qza

#qiime composition da-barplot \
 # --i-data ancombc-subject.qza \
 # --p-significance-threshold 0.001 \
 # --o-visualization da-barplot-subject.qzv

#echo "Collapse levels and ancom-bc again."

#qiime taxa collapse \
 # --i-table gut-table.qza \
 # --i-taxonomy taxonomy.qza \
 # --p-level 6 \
 # --o-collapsed-table gut-table-l6.qza

#qiime composition ancombc \
 # --i-table gut-table-l6.qza \
 # --m-metadata-file sample-metadata.tsv \
 # --p-formula 'subject' \
 # --o-differentials l6-ancombc-subject.qza

#qiime composition da-barplot \
 # --i-data l6-ancombc-subject.qza \
 # --p-significance-threshold 0.001 \
 # --p-level-delimiter ';' \
 # --o-visualization l6-da-barplot-subject.qzv


echo "End time"
date +"%d %B %Y %H:%M:%S"

#to run: sbatch ancombc.slurm

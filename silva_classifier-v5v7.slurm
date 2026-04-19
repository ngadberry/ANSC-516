#!/bin/sh -l

#SBATCH --nodes=1
#SBATCH --cpus-per-task=24
#SBATCH --time=20:00:00
#SBATCH --mem-per-cpu=6G
#SBATCH -A microbiome
#SBATCH --partition=cpu

#########################################################################

echo "Start time"
date +"%d %B %Y %H:%M:%S"

#step 1, cd into the proper directory. This directory must already exist

cd /depot/microbiome/data/ANSC516/nduvanen/classifier

pwd

#step 2, load the environment

module load biocontainers
module load qiime2

#step 3, retrieve the database

echo "download the database files"

wget https://data.qiime2.org/2024.10/common/silva-138-99-seqs.qza
wget https://data.qiime2.org/2024.10/common/silva-138-99-tax.qza

echo "finished downloading the database files"

echo "trim the ref seqs"
date +"%d %B %Y %H:%M:%S"

##YOU need to enter YOUR primers in this command. For learnings sake
##use this example below. For your own project, use the primers used
##in your project.
qiime feature-classifier extract-reads \
--i-sequences silva-138-99-seqs.qza \
--p-f-primer AACMGGATTAGATACCCKG  \
--p-r-primer ACGTCATCCCACCTTCC  \
--p-min-length 244  \
--p-max-length 544 \
--p-n-jobs 12 \
--o-reads ref-seqs-v5v7.qza 

date +"%d %B %Y %H:%M:%S"
echo "Train the classifier"

qiime feature-classifier fit-classifier-naive-bayes \
--i-reference-reads ref-seqs-v5v7.qza \
--i-reference-taxonomy silva-138-99-tax.qza \
--o-classifier silva-classifier-v5v7.qza


echo "Copy a practice set of sequences (moving pictures	dataset)"
date +"%d %B %Y %H:%M:%S"

wget https://docs.qiime2.org/2024.10/data/tutorials/moving-pictures/rep-seqs.qza

qiime feature-classifier classify-sklearn \
  --i-classifier silva-classifier-v5v7.qza \
  --i-reads rep-seqs.qza \
  --p-n-jobs 10 \
  --o-classification taxonomy.qza

qiime metadata tabulate \
  --m-input-file taxonomy.qza \
  --o-visualization taxonomy.qzv  ##Convert to .qzv

echo "End time"
date +"%d %B %Y %H:%M:%S"

#to run: 
#module load biocontainers
#module load qiime2
#sbatch silva_classifier-v5v7.slurm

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

cd /scratch/bell/nduvanen/sorghum_project/seqs

pwd

#step 2, Load modules to get the software
module load biocontainers
module load qiime2

#step 3, Run the code you want

##De-noise. Error corrections.

echo "dada2"
qiime dada2 denoise-paired \
  --i-demultiplexed-seqs demux.qza \
  --p-trim-left-f 15 \
  --p-trim-left-r 25 \
  --p-trunc-len-f 230 \
  --p-trunc-len-r 230 \
  --o-table table.qza \
  --o-representative-sequences rep-seqs.qza \
  --o-denoising-stats stats-dada2.qza

#Convert .qza to .qzv format

qiime metadata tabulate \
  --m-input-file stats-dada2.qza \
  --o-visualization stats-dada2.qzv

#Create a .qzv from the output of denoise
qiime feature-table summarize \
  --i-table table.qza \
  --o-visualization table.qzv \
  --m-sample-metadata-file SRA_Metadata_SorghumONLY.tsv

qiime feature-table tabulate-seqs \
  --i-data rep-seqs.qza \
  --o-visualization rep-seqs.qzv


echo "End time"
date +"%d %B %Y %H:%M:%S"

#to run: sbatch tt1.slurm

#!/bin/bash
#SBATCH --job-name=copfm-1.0_full
#SBATCH --output=/nfs/home/sician/cris/logs/1.0-output_%j.txt
#SBATCH --error=/nfs/home/sician/cris/logs/1.0-error_%j.txt
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=8
#SBATCH --mem=64G
#SBATCH --gpus=1
#SBATCH --time=08:00:00
##SBATCH --partition=<gpu partition>
#SBATCH --mail-type=ALL
#SBATCH --mail-user=telegram:952732529,telegram:137311879

C=/nfs/home/sician/cris
source $C/AQP/bin/activate

export UP2030_ROOT=/nfs/home/sician/up2030_sample                # the database (full, despite the name)
export ADSP_OUT=$C/outputs                                        # results go to $ADSP_OUT/copfm_1.0/
export CFM_DIR=$C/libs/Copernicus-FM/Copernicus-FM               # code + weights/
unset ADSP_STAGES ADSP_SMOKE_TEST                                 # all four stages, real weights

echo "node: $(hostname) | start: $(date)"; nvidia-smi -L
jupyter nbconvert --to notebook --execute $C/notebooks/CopFM-1.0_full_pipeline.ipynb \
    --output-dir $C/runs --output run_full_$SLURM_JOB_ID.ipynb \
    --ExecutePreprocessor.timeout=-1 --ExecutePreprocessor.kernel_name=aqp
echo "end: $(date)"

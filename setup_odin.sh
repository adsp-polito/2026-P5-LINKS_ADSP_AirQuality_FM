#!/bin/bash
# One-time setup on odin for CopFM-1.0.
# Run it inside an interactive job (HPC rule: no compute on the login node), e.g.
#   srun --pty --ntasks=1 --cpus-per-task=4 --mem=8G --time=01:00:00 --gres=shard:1 bash
#   bash /nfs/home/sician/cris/setup_odin.sh
set -e
C=/nfs/home/sician/cris            # working folder
VENV=$C/AQP                        # existing virtual environment (change if it lives elsewhere)
mkdir -p $C/notebooks $C/runs $C/logs $C/outputs $C/libs

# 1) Packages, in the existing venv (list in requirements.txt)
source $VENV/bin/activate
uv pip install -r $C/requirements.txt                    # copy requirements.txt into $C first
python -m ipykernel install --user --name aqp --display-name "AQP (venv)"

# 2) Atmospheric-data-pipeline library (copy atmospheric-data-pipeline-main.zip from Drive into $C/libs first)
cd $C/libs && python -m zipfile -e atmospheric-data-pipeline-main.zip .
uv pip install --no-deps -e $C/libs/atmospheric-data-pipeline-main

# 3) Copernicus-FM code and weights
cd $C/libs && [ -d Copernicus-FM ] || git clone https://github.com/zhu-xlab/Copernicus-FM.git
mkdir -p $C/libs/Copernicus-FM/Copernicus-FM/weights && cd $C/libs/Copernicus-FM/Copernicus-FM/weights
wget -nc https://huggingface.co/wangyi111/Copernicus-FM/resolve/main/CopernicusFM_ViT_base_varlang_e100.pth
wget -nc https://huggingface.co/wangyi111/Copernicus-FM/resolve/main/varname_embed/varname_embed_llama3.2_1B.pt

# 4) Quick check (on a GPU or shard node it should print CUDA: True)
# Given that this runs as a srun job, CUDA will come False, but the notebook will run fine on a GPU node.
python -c "import torch, atmospheric_data_pipeline; print('torch', torch.__version__, '| CUDA:', torch.cuda.is_available())"
ls -la $C/libs/Copernicus-FM/Copernicus-FM/weights

echo "Setup done. Put CopFM-1.0_full_pipeline.ipynb in $C/notebooks/ and submit run_pipeline.sh"

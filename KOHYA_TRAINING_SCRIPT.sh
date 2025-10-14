#!/bin/bash
set -e

echo "========================================="
echo "TREINAMENTO LORA SDXL - KOHYA SS"
echo "========================================="

# Configurações
export FOLDER_ID="${FOLDER_ID}"
export HF_TOKEN="${HF_TOKEN}"
export WORKDIR="/workspace/lora_training"

# Criar diretórios
mkdir -p "$WORKDIR"/{data,output,models}
cd "$WORKDIR"

echo "[1/6] Baixando fotos do Google Drive..."
pip install -q gdown
gdown --folder --id "$FOLDER_ID" -O "$WORKDIR/data/training_images" --quiet

# Remover arquivos não-imagem
find "$WORKDIR/data/training_images" -type f ! \( -iname "*.jpg" -o -iname "*.jpeg" -o -iname "*.png" \) -delete

PHOTO_COUNT=$(find "$WORKDIR/data/training_images" -type f \( -iname "*.jpg" -o -iname "*.jpeg" -o -iname "*.png" \) | wc -l)
echo "✅ $PHOTO_COUNT fotos prontas"

echo "[2/6] Preparando ambiente Kohya SS..."
cd /workspace/kohya_ss || cd /workspace/stable-diffusion-webui/extensions/sd-webui-kohya-ss || echo "Kohya SS não encontrado no caminho padrão"

# Ativar ambiente virtual se existir
if [ -f "venv/bin/activate" ]; then
    source venv/bin/activate
fi

echo "[3/6] Login Hugging Face..."
pip install -q huggingface_hub
huggingface-cli login --token "$HF_TOKEN" --add-to-git-credential

echo "[4/6] Baixando modelo SDXL base..."
python -c "from huggingface_hub import snapshot_download; snapshot_download('stabilityai/stable-diffusion-xl-base-1.0', local_dir='$WORKDIR/models/sdxl-base', allow_patterns=['*.safetensors', '*.json'])"

echo "[5/6] TREINANDO LORA..."
accelerate launch --num_cpu_threads_per_process=2 train_network.py \
  --pretrained_model_name_or_path="$WORKDIR/models/sdxl-base" \
  --train_data_dir="$WORKDIR/data/training_images" \
  --output_dir="$WORKDIR/output/gui4_lora_sdxl" \
  --output_name="gui4_lora" \
  --save_model_as=safetensors \
  --prior_loss_weight=1.0 \
  --max_train_steps=500 \
  --learning_rate=1e-4 \
  --optimizer_type="AdamW8bit" \
  --xformers \
  --mixed_precision="fp16" \
  --cache_latents \
  --gradient_checkpointing \
  --save_every_n_epochs=1 \
  --network_module=networks.lora \
  --network_dim=32 \
  --network_alpha=16 \
  --train_batch_size=2 \
  --resolution=768,768 \
  --enable_bucket \
  --min_bucket_reso=256 \
  --max_bucket_reso=1024 \
  --caption_extension=".txt" \
  --shuffle_caption \
  --keep_tokens=1 \
  --seed=42

echo "[6/6] Treinamento concluído!"
echo "========================================="
echo "✅ Modelo LoRA salvo em:"
echo "   $WORKDIR/output/gui4_lora_sdxl/"
echo "========================================="

# Listar arquivos gerados
ls -lh "$WORKDIR/output/gui4_lora_sdxl/"


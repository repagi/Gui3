#!/bin/bash

# Script para rodar em background no RunPod
# Continua executando mesmo se a conexão cair

nohup bash -c '
set -e

# Redirecionar output para log
exec > /workspace/training_complete.log 2>&1

echo "========================================="
echo "INICIO: $(date)"
echo "========================================="

# Configurações
export FOLDER_ID="${FOLDER_ID}"
export HF_TOKEN="${HF_TOKEN}"
export WORKDIR="/workspace/lora_training"

mkdir -p "$WORKDIR"/{data,output}
cd "$WORKDIR"

echo "[1/7] Instalando dependências..."
pip install -q gdown huggingface_hub

echo "[2/7] Baixando fotos do Google Drive..."
gdown --folder --id "$FOLDER_ID" -O "$WORKDIR/data/training_images" --quiet
find "$WORKDIR/data/training_images" -type f ! \( -iname "*.jpg" -o -iname "*.jpeg" -o -iname "*.png" \) -delete
PHOTO_COUNT=$(find "$WORKDIR/data/training_images" -type f \( -iname "*.jpg" -o -iname "*.jpeg" -o -iname "*.png" \) | wc -l)
echo "✅ $PHOTO_COUNT fotos prontas"

echo "[3/7] Login Hugging Face..."
huggingface-cli login --token "$HF_TOKEN" --add-to-git-credential

echo "[4/7] Instalando diffusers..."
pip install -q diffusers==0.30.0 transformers accelerate peft bitsandbytes safetensors torch torchvision

echo "[5/7] Clonando repositório diffusers..."
if [ ! -d "/workspace/diffusers" ]; then
    git clone -q https://github.com/huggingface/diffusers.git /workspace/diffusers
    cd /workspace/diffusers && git checkout -q tags/v0.30.0
fi

echo "[6/7] TREINANDO LORA SDXL..."
cd /workspace/diffusers/examples/dreambooth

python train_dreambooth_lora_sdxl.py \
  --pretrained_model_name_or_path="stabilityai/stable-diffusion-xl-base-1.0" \
  --instance_data_dir="$WORKDIR/data/training_images" \
  --output_dir="$WORKDIR/output/gui4_lora_sdxl" \
  --instance_prompt="photo of gui4 person" \
  --resolution=768 \
  --train_batch_size=2 \
  --gradient_accumulation_steps=2 \
  --learning_rate=1e-4 \
  --lr_scheduler="constant" \
  --max_train_steps=500 \
  --checkpointing_steps=100 \
  --seed=42 \
  --mixed_precision="fp16"

echo "[7/7] Gerando vídeo..."
cd "$WORKDIR"

python << PYEOF
import torch
from diffusers import StableDiffusionXLPipeline
from pathlib import Path
from tqdm import tqdm
import gc

print("Carregando pipeline...")
pipe = StableDiffusionXLPipeline.from_pretrained(
    "stabilityai/stable-diffusion-xl-base-1.0",
    torch_dtype=torch.float16,
    variant="fp16",
    use_safetensors=True
).to("cuda")

pipe.load_lora_weights("$WORKDIR/output/gui4_lora_sdxl")
pipe.fuse_lora()

frames_dir = Path("$WORKDIR/output/frames")
frames_dir.mkdir(parents=True, exist_ok=True)

prompts = [
    "photo of gui4 person, professional portrait, studio lighting",
    "photo of gui4 person, smiling, natural lighting",
    "photo of gui4 person, serious expression, dramatic lighting",
    "photo of gui4 person, casual pose, soft lighting",
    "photo of gui4 person, confident look, professional setting"
]

print("Gerando 900 frames...")
for i in tqdm(range(900), desc="Frames"):
    prompt = prompts[i % len(prompts)]
    image = pipe(
        prompt=prompt,
        num_inference_steps=25,
        guidance_scale=7.5,
        height=1080,
        width=1920
    ).images[0]
    
    image.save(frames_dir / f"frame_{i:04d}.png")
    
    if (i + 1) % 100 == 0:
        gc.collect()
        torch.cuda.empty_cache()

print("Frames gerados!")
PYEOF

echo "Criando vídeo MP4..."
ffmpeg -y -framerate 30 -i "$WORKDIR/output/frames/frame_%04d.png" \
  -c:v libx264 -pix_fmt yuv420p -crf 18 -preset slow \
  "$WORKDIR/output/video_30s_1080p.mp4"

echo "Empacotando arquivos..."
cd /workspace
zip -r lora_training_complete.zip lora_training/output/

echo "========================================="
echo "FIM: $(date)"
echo "========================================="
echo "✅ CONCLUÍDO COM SUCESSO!"
echo ""
echo "Arquivos gerados:"
echo "  - Modelo LoRA: $WORKDIR/output/gui4_lora_sdxl/"
echo "  - Vídeo: $WORKDIR/output/video_30s_1080p.mp4"
echo "  - Zip: /workspace/lora_training_complete.zip"
echo "========================================="

# Criar arquivo de conclusão
touch /workspace/TRAINING_COMPLETE

' > /dev/null 2>&1 &

echo "========================================="
echo "✅ Script iniciado em background!"
echo "========================================="
echo ""
echo "PID: $!"
echo ""
echo "📊 Para ver o progresso:"
echo "   tail -f /workspace/training_complete.log"
echo ""
echo "🔍 Para verificar se terminou:"
echo "   ls -lh /workspace/TRAINING_COMPLETE"
echo ""
echo "📁 Arquivos finais:"
echo "   /workspace/lora_training/output/video_30s_1080p.mp4"
echo "   /workspace/lora_training_complete.zip"
echo ""
echo "========================================="


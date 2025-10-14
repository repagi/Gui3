# 🎯 INSTRUÇÕES - TREINAR LORA NO KOHYA SS (RUNPOD)

## ✅ POD CRIADO:
- **Nome:** LoRA_Training_Kohya
- **ID:** 4rjrbhacn9luwz
- **GPU:** A100 80GB PCIe
- **Template:** ULTIMATE SD Kohya ComfyUI

---

## 🚀 OPÇÃO 1: USAR INTERFACE KOHYA SS (RECOMENDADO)

### 1. Acessar Kohya SS:
1. Vá em: https://www.runpod.io/console/pods
2. Encontre o pod "LoRA_Training_Kohya"
3. Clique em **"Connect" → "Kohya SS"** (porta 3000)

### 2. Configurar Treinamento na Interface:

#### Aba "Source model":
- **Model:** `stabilityai/stable-diffusion-xl-base-1.0`
- **Model type:** SDXL

#### Aba "Folders":
- **Image folder:** `/workspace/training_images`
- **Output folder:** `/workspace/output/gui4_lora_sdxl`
- **Logging folder:** `/workspace/logs`

#### Aba "Training parameters":
- **LoRA type:** Standard
- **Network Rank (Dimension):** 32
- **Network Alpha:** 16
- **Training steps:** 500
- **Learning rate:** 0.0001
- **Batch size:** 2
- **Resolution:** 768

#### Aba "Advanced":
- **Mixed precision:** fp16
- **Optimizer:** AdamW8bit
- **Enable xformers:** ✅
- **Cache latents:** ✅
- **Gradient checkpointing:** ✅

### 3. Baixar Fotos:
Antes de treinar, execute no terminal do pod:
```bash
cd /workspace
pip install gdown
gdown --folder --id "1tYGc99OjiSCpUTg4QgB-sQc0GErJ3arN" -O /workspace/training_images
find /workspace/training_images -type f ! \( -iname "*.jpg" -o -iname "*.jpeg" -o -iname "*.png" \) -delete
```

### 4. Iniciar Treinamento:
- Clique em **"Train model"**
- Aguarde 1-2 horas

---

## 🚀 OPÇÃO 2: USAR SCRIPT AUTOMÁTICO (TERMINAL)

### 1. Acessar Terminal:
1. Vá em: https://www.runpod.io/console/pods
2. Encontre o pod "LoRA_Training_Kohya"
3. Clique em **"Connect" → "Start Web Terminal"**

### 2. Executar Script:
Cole este comando no terminal:

```bash
curl -sL https://raw.githubusercontent.com/seu-repo/KOHYA_TRAINING_SCRIPT.sh | bash
```

**OU** cole o script completo (arquivo KOHYA_TRAINING_SCRIPT.sh)

---

## ⏱️ TEMPO ESTIMADO:
- Download fotos: 2-3 min
- Treinamento: 1-2 horas (A100)
- **TOTAL: ~1.5-2 horas**

---

## 📁 ARQUIVOS FINAIS:
- `/workspace/output/gui4_lora_sdxl/gui4_lora.safetensors` - Modelo LoRA

---

## 💰 CUSTO ESTIMADO:
- A100 80GB: ~$1.50/hora × 2h = **~$3**

---

## 🎬 PRÓXIMO PASSO: GERAR VÍDEO

Após o treinamento, use o ComfyUI (incluído no template) para gerar vídeo:

1. Clique em **"Connect" → "ComfyUI"**
2. Carregue o LoRA: `/workspace/output/gui4_lora_sdxl/gui4_lora.safetensors`
3. Use workflow de geração de vídeo

---

## 🆘 PROBLEMAS COMUNS:

### Kohya SS não abre:
- Aguarde 2-3 minutos após o pod iniciar
- Verifique se a porta 3000 está ativa

### Erro "No training images":
- Execute o comando de download das fotos primeiro

### Erro "CUDA out of memory":
- Reduza batch_size para 1
- Reduza resolution para 512

---

## 📞 VERIFICAR STATUS DO POD:

```bash
nvidia-smi  # Ver uso da GPU
ps aux | grep python  # Ver processos rodando
```


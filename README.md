# Gui3 - Treinamento LoRA SDXL

Repositório com scripts e notebooks para treinar modelo LoRA SDXL personalizado.

## 📦 Arquivos Disponíveis

- **`FaceSwapFamilia_Windows_Pacote.zip`** - Pacote pronto para download/uso no Windows

#### 📁 Passo a passo para chegar nessa pasta (Windows)

1. Abra o **Explorador de Arquivos**.
2. Vá para a pasta onde você baixou/clonou este repositório (ex.: `Downloads\Gui3`).
3. Dentro da pasta `Gui3`, localize o arquivo **`FaceSwapFamilia_Windows_Pacote.zip`**.
4. Se quiser abrir via terminal, na barra de endereço digite `cmd` e pressione Enter.
5. No terminal, use `dir` para listar os arquivos e confirmar que o `.zip` está na pasta.

### 🚀 Para RunPod:
- **`RUNPOD_BACKGROUND_COMPLETE.sh`** - Script completo que roda em background
- **`KOHYA_TRAINING_SCRIPT.sh`** - Script para Kohya SS
- **`COMANDOS_RUNPOD_FINAL.txt`** - Comandos passo a passo
- **`INSTRUCOES_KOHYA_RUNPOD.md`** - Guia completo Kohya SS

### 📓 Para Google Colab:
- **`TREINAR_LORA_AUTOMATICO.ipynb`** - Notebook completo (grátis)

---

## 🎯 Como Usar

### Opção 1: RunPod (Mais Rápido)

1. Crie um pod com GPU A100
2. Acesse o terminal
3. Execute:
```bash
curl -sL https://raw.githubusercontent.com/repagi/Gui3/main/RUNPOD_BACKGROUND_COMPLETE.sh | bash
```

**Tempo:** 1.5-2 horas  
**Custo:** ~$3

---

### Opção 2: Google Colab (Grátis)

1. Faça upload do `TREINAR_LORA_AUTOMATICO.ipynb`
2. Runtime → Change runtime type → GPU T4
3. Runtime → Run All
4. Aguarde 2-3 horas

**Tempo:** 2-3 horas  
**Custo:** Grátis

---

## ⚙️ Configuração

### 1. Obter credenciais:

- **Google Drive Folder ID:** ID da pasta com suas fotos
- **Hugging Face Token:** https://huggingface.co/settings/tokens

### 2. Configurar variáveis:

```bash
export FOLDER_ID="seu_folder_id_aqui"
export HF_TOKEN="seu_token_aqui"
```

---

## 📋 Requisitos

- **Fotos:** 20-30 imagens da pessoa
- **GPU:** T4 (mínimo) ou A100 (recomendado)
- **Espaço:** 60GB+

---

## 🎬 Resultado

- **Modelo LoRA:** `.safetensors` file
- **Vídeo:** 30s em 1080p (opcional)

---

## 📞 Suporte

Para dúvidas ou problemas, abra uma issue neste repositório.

---

## 📄 Licença

MIT License

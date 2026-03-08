#!/usr/bin/env python3
import http.server
import socketserver
import os
import cgi
from pathlib import Path

PORT = 8080
MAX_FILE_SIZE = 10 * 1024 * 1024  # 10MB por imagem
ALLOWED_EXTENSIONS = {"jpg", "jpeg", "png"}


def _build_unique_path(base_dir: Path, filename: str) -> Path:
    """Gera um caminho seguro e único para não sobrescrever uploads existentes."""
    candidate = base_dir / filename
    if not candidate.exists():
        return candidate

    stem = candidate.stem
    suffix = candidate.suffix
    counter = 1

    while True:
        candidate = base_dir / f"{stem}_{counter}{suffix}"
        if not candidate.exists():
            return candidate
        counter += 1

class UploadHandler(http.server.SimpleHTTPRequestHandler):
    def do_GET(self):
        self.send_response(200)
        self.send_header('Content-type', 'text/html; charset=utf-8')
        self.end_headers()
        html = '''<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Upload Fotos - LoRA Training</title>
    <style>
        body { font-family: Arial; max-width: 600px; margin: 50px auto; padding: 20px; }
        h1 { color: #333; }
        input[type="file"] { margin: 20px 0; }
        button { background: #4CAF50; color: white; padding: 10px 20px; border: none; cursor: pointer; font-size: 16px; }
        button:hover { background: #45a049; }
        .info { background: #e7f3fe; padding: 15px; border-left: 4px solid #2196F3; margin: 20px 0; }
    </style>
</head>
<body>
    <h1>📤 Upload de Fotos para Treinamento LoRA</h1>
    <div class="info">
        <p><strong>Instruções:</strong></p>
        <ul>
            <li>Selecione todas as fotos (Ctrl+A ou Cmd+A)</li>
            <li>Apenas JPG, JPEG e PNG são aceitos</li>
            <li>Clique em "Enviar Fotos"</li>
        </ul>
    </div>
    <form method="POST" enctype="multipart/form-data">
        <input type="file" name="files" multiple accept="image/jpeg,image/jpg,image/png" required />
        <br><br>
        <button type="submit">📤 Enviar Fotos</button>
    </form>
</body>
</html>'''
        self.wfile.write(html.encode('utf-8'))
    
    def do_POST(self):
        try:
            content_type = self.headers.get('Content-Type', '')
            if 'multipart/form-data' not in content_type:
                self.send_error(400, "Bad Request")
                return
            
            form = cgi.FieldStorage(
                fp=self.rfile,
                headers=self.headers,
                environ={
                    'REQUEST_METHOD': 'POST',
                    'CONTENT_TYPE': content_type
                }
            )
            
            uploaded = 0
            skipped = 0
            oversized = 0
            
            training_dir = Path('training_images')
            training_dir.mkdir(exist_ok=True)
            
            if 'files' in form:
                fileitem = form['files']
                items = fileitem if isinstance(fileitem, list) else [fileitem]
                
                for item in items:
                    if item.filename:
                        filename = os.path.basename(item.filename)
                        ext = filename.lower().split('.')[-1]
                        
                        if ext in ALLOWED_EXTENSIONS:
                            content = item.file.read()

                            if len(content) > MAX_FILE_SIZE:
                                oversized += 1
                                continue

                            filepath = _build_unique_path(training_dir, filename)
                            with open(filepath, 'wb') as f:
                                f.write(content)
                            uploaded += 1
                        else:
                            skipped += 1
            
            self.send_response(200)
            self.send_header('Content-type', 'text/html; charset=utf-8')
            self.end_headers()
            
            result_html = f'''<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Upload Concluído</title>
    <style>
        body {{ font-family: Arial; max-width: 600px; margin: 50px auto; padding: 20px; text-align: center; }}
        .success {{ color: #4CAF50; font-size: 24px; margin: 20px 0; }}
        .warning {{ color: #ff9800; }}
        .info {{ background: #e7f3fe; padding: 15px; margin: 20px 0; }}
        a {{ display: inline-block; margin-top: 20px; padding: 10px 20px; background: #2196F3; color: white; text-decoration: none; }}
    </style>
</head>
<body>
    <h1>✅ Upload Concluído!</h1>
    <div class="success">
        <p>{uploaded} fotos enviadas com sucesso!</p>
        {f'<p class="warning">{skipped} arquivos ignorados (não são imagens)</p>' if skipped > 0 else ''}
        {f'<p class="warning">{oversized} arquivos ignorados (maiores que {MAX_FILE_SIZE // (1024 * 1024)}MB)</p>' if oversized > 0 else ''}
    </div>
    <div class="info">
        <p><strong>Próximo passo:</strong></p>
        <p>Volte ao terminal e pressione Ctrl+C para parar o servidor.</p>
        <p>Depois execute o comando de treinamento!</p>
    </div>
    <a href="/">← Voltar</a>
</body>
</html>'''
            self.wfile.write(result_html.encode('utf-8'))
            
        except Exception as e:
            print(f"Erro no upload: {e}")
            self.send_error(500, f"Internal Server Error: {e}")

if __name__ == "__main__":
    with socketserver.TCPServer(("0.0.0.0", PORT), UploadHandler) as httpd:
        print("=" * 60)
        print("🚀 SERVIDOR DE UPLOAD INICIADO!")
        print("=" * 60)
        print(f"\n📍 Acesse no navegador:")
        print(f"   http://localhost:{PORT}")
        print(f"\n⚠️  Para parar o servidor: Ctrl+C")
        print("=" * 60)
        httpd.serve_forever()

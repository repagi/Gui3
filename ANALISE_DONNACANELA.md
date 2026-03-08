# Análise técnica — www.donnacanela.com.br

## Resumo executivo
No momento da validação, a URL principal `https://www.donnacanela.com.br/` respondeu **HTTP 404**, com página praticamente vazia (sem título, sem `<h1>` e sem conteúdo útil renderizado). Isso caracteriza problema de publicação/roteamento no host (Wbuy/dominio), não um erro clássico de JavaScript no front.

## Evidências coletadas

### 1) Inspeção via navegador automatizado (Playwright)
- Requisição principal: `https://www.donnacanela.com.br/`
- Status: `404`
- URL final: `https://www.donnacanela.com.br/`
- `title`: vazio
- `H1_COUNT`: `0`
- `BODY_SAMPLE`: vazio
- Console: `Failed to load resource: the server responded with a status of 404 ()`
- Respostas com erro: 1 (a própria home)

### 2) Validação via curl no ambiente de execução
As tentativas com `curl` retornaram `403` do proxy do ambiente de execução (limitação da infraestrutura do runner), então o diagnóstico principal foi baseado no navegador automatizado.

## Diagnóstico provável
A home não está publicada/encontrada no endpoint configurado. Em cenários Wbuy isso costuma ocorrer por:
1. Domínio apontando para o ambiente, mas sem loja/tema efetivamente publicado.
2. Inconsistência entre domínio principal e subdomínio esperado pela plataforma.
3. Configuração SSL/domínio ativa, mas rota da home sem resolução no tenant correto.
4. Registros DNS apontando para destino errado/antigo.

## Checklist prático para corrigir na Wbuy
1. **Domínio principal na plataforma**
   - Confirmar `www.donnacanela.com.br` como domínio ativo da loja correta.
2. **Publicação do tema**
   - Republicar tema atual (não apenas salvar rascunho).
3. **Página inicial ativa**
   - Garantir que a home está definida e publicada.
4. **DNS**
   - Revisar `A`/`CNAME` conforme instrução oficial Wbuy.
   - Remover registros conflitantes antigos.
5. **SSL**
   - Confirmar certificado emitido/ativo para `www` e, se aplicável, raiz sem `www`.
6. **Redirecionamento canônico**
   - Definir se o canônico será com `www` ou sem `www` e redirecionar consistentemente.
7. **Cache/CDN**
   - Limpar cache da plataforma e aguardar propagação (até 24h em DNS, quando alterado).

## Próxima validação recomendada
Após ajustar no painel Wbuy:
- Revalidar HTTP status da home (esperado: `200`).
- Verificar título e conteúdo renderizados.
- Revisar console de erros JS e recursos 4xx/5xx.

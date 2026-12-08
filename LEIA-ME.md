# Conecta SIPOFE

Sistema da SCPMA para a Rede SIPOFE de Planejamento: contatos e pontos focais, GECEG, controle de FCs/GRGs, processos de gratificação (checklist, roteiro de entrevista, resultado, despacho) e agenda de visitas.

- **Endereço em uso:** https://sistemassub.github.io/contatossipofe/
- **Acesso:** só com login, usando o mesmo usuário e senha do Hub SCPMA (administrador ou usuário).

## O que tem nesta pasta

| Arquivo | Para que serve |
|---|---|
| `index.html` | O sistema inteiro (tela, regras e conexão com o banco) num arquivo só |
| `documentacao/dicionario-de-dados.md` | Que dados existem e o que significa cada campo |
| `documentacao/estrutura-do-banco.sql` | Tabelas, regras de acesso e funções do banco, para recriar em outro lugar |
| `backup-windows/` | Instalador do backup automático diário no Windows |
| `CLAUDE.md` | Instruções de trabalho para o Claude neste projeto |

**Os dados não ficam nesta pasta.** Eles ficam no banco (Supabase). Para ter uma cópia dos dados, use no Conecta **Exportar → Backup completo (.json)** ou o backup automático, e guarde o arquivo junto com esta pasta.

## Como o sistema funciona

1. **Tela:** o `index.html` roda direto no navegador. Não precisa de instalação nem de servidor próprio: qualquer hospedagem de páginas serve (GitHub Pages hoje; Netlify, Vercel e similares também).
2. **Banco e login:** Supabase, no mesmo projeto do Hub SCPMA. O endereço e a chave pública do banco estão no início do código (`SUPA_URL` e `SUPA_KEY`). A chave pública não dá acesso a dados por si só: quem decide o acesso são as regras do banco.
3. **Bibliotecas externas**, carregadas pela internet: supabase-js 2.45.4, SheetJS (xlsx) 0.18.5 para as planilhas e a fonte Geist (Google Fonts).

## Para levar a outro aplicativo ou hospedagem

- **Mesma tecnologia, outra hospedagem:** publique o `index.html` no novo endereço. Ele continua usando o mesmo banco e o mesmo login.
- **Outro banco Supabase:** rode `documentacao/estrutura-do-banco.sql` no novo projeto, crie a tabela de usuários autorizados (ou adapte o login), troque `SUPA_URL` e `SUPA_KEY` no `index.html` e importe os dados pelo próprio Conecta (**Exportar → Importar backup (.json)**).
- **Outro sistema (ex.: Lovable, Power Apps, uma planilha):** entregue o `dicionario-de-dados.md` e um backup `.json` recente. O backup tem todos os registros e o dicionário explica cada campo. As planilhas do backup automático (pasta `planilhas`) servem para quem trabalha melhor com Excel.

## Cuidados

- Backups e planilhas têm **dados pessoais de servidores**. Guarde só em computadores de trabalho e não envie por e-mail ou WhatsApp.
- O repositório do GitHub é público (é assim que o site fica no ar). Por isso, **nunca** coloque dados reais, backups ou senhas nesta pasta do projeto.

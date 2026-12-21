# Conecta SIPOFE · dicionário de dados

Todos os dados ficam na tabela `sipofe_docs`. Cada linha é um item: a **coleção** diz o tipo e o campo `dados` (JSON) guarda o conteúdo. O arquivo de **backup completo (.json)** tem o mesmo formato:

```json
{ "app": "Conecta SIPOFE", "gerado": "2026-12-08T13:00:00Z",
  "rows": [ { "colecao": "entrevista", "id": 1412, "ordem": 0, "dados": { ... } } ] }
```

Campos comuns a quase todos os itens: `id` (número), `upd` (última edição, data ISO) e `hist` (histórico de alterações, ver o fim deste documento).

## `orgao` · Contatos SIPOFE
| Campo | O que é |
|---|---|
| `sigla`, `ent` | Sigla e nome da entidade (`ent0`: nome como veio da planilha original) |
| `tipo` | Tipo de entidade (secretaria, autarquia…) |
| `sei` | Unidade(s) SEI, uma por linha |
| `pessoas[]` | Contatos do órgão: `id`, `nome`, `cargo`, `funcao`, `lot` (lotação), `email`, `cel`, `focal` (ponto focal, sim/não), `fc` (nível da gratificação), `esc` (escolaridade), `upd`, `hist` |

## `eixo` · Pontos focais GECEG
| Campo | O que é |
|---|---|
| `rn`, `nome`, `eixo` | Número romano, nome e rótulo completo do eixo |
| `coord` | Coordenação do eixo |
| `mon` | Monitoria SCPMA: `resp` (responsável), `sub` (substituto), `orgs[]` (siglas monitoradas) |
| `orgaos[]` | Órgãos do eixo: `id`, `cod`, `org`, `gestor`, `reps[]` (representantes: `nome`, `papel` Titular/Suplente, `email`, `tel`), `mails[]` (outros e-mails) |

## `fc` · Controle de FCs e GRGs
`nome`, `cod` (código do vínculo), `vinc` (tipo de vínculo), `org` (sigla), `ent` (entidade), `cargo`, `lot`, `fc` (nível, ex.: "FCRG-2 / GRG-2"), `valor` (R$ mensal), `email`, `cel`, `origem` (ex.: "Entrevista · SEI …"), `semContato` (não sugerir nos contatos).

## `entrevista` · Processos de gratificação (FCs e GRGs)
| Grupo | Campos |
|---|---|
| Processo recebido | `nome`, `org`, `uni` (unidade), `sei`, `grau`, `env` (data de envio), `esc`, `docs[]` (`tipo`, `sei`, `desc`, `link`) |
| Checklist | `chk`: `ok` (itens conferidos, por id do item), `obs` (observações), `em`, `por` |
| Entrevista e resultado | `ent` (data da entrevista), `exp`, `hab` (habilitação de documentos), `apr` (aprovação), `res` (Deferido / Indeferido / Cancelado; vazio = em andamento), `obs` |
| Despacho | `desp`: campos do rascunho (`curr`, `plano`, `banca`, `assinatura`, `reqs`…) e `salvoEm` |
| Controle de FCs | `fcAuto` (incluir ao deferir), `valor`, `vinc`, `cargo`, `lot`, `email`, `cel`, `fcId` (ligação com o item `fc`) |
| Ligações e datas | `regId` (registro do roteiro), `criadoEm`, `criadoPor` |

Regra: **uma pessoa, um cadastro**. Um pedido novo da mesma pessoa entra no cadastro existente e os dados do pedido anterior vão para `hist`.

## `etapa` · Etapas do roteiro de entrevista
`t` (texto da etapa), `det[]` (itens de apoio), `rot` (id do roteiro; ausente = roteiro 1). A ordem vem do campo `ordem` da linha.

## `registro` · Registros do roteiro (anotações de cada entrevista)
`nome`, `org`, `data`, `proc` (SEI), `resp[]` (uma anotação por etapa, na ordem das etapas do roteiro), `rot` (roteiro usado; ausente = 1).

## `visita` · Agenda de visitas
`iso` (data AAAA-MM-DD), `hor`, `org`, `stA` (situação da agenda), `stV` (situação da visita), `sei`, `ct` (contato no órgão), `pauta`, `enc` (encaminhamentos), `orgPart[]` e `scpma[]` (participantes: `nome`, `cargo`).

## `funcao` · Funções setoriais (um item por órgão; `id` = código do órgão)
| Campo | O que é |
|---|---|
| `cod`, `sigla`, `org` | Código, sigla e nome do órgão |
| `mon` | Monitoria SCPMA: `resp` e `respEmail` (monitor responsável), `sub` e `subEmail` (substituto) |
| `tit[]`, `sup[]`, `ger[]`, `sut[]` | Titular, suplente(s), gerente(s) e superintendente: lista de `{ nome, email }`; gerentes e superintendente também têm `whats` (WhatsApp) |
| `conferir` | `true` quando o código, o vínculo ou o e-mail ainda precisam ser conferidos |
| `obs`, `origem` | Observação e de onde veio o cadastro (ex.: planilha importada) |

A situação (Completo, Sem titular, Titular sem e-mail, Conferir vínculo) não é gravada: o sistema calcula a partir dos campos acima.

Ligação com `orgao` (Contatos SIPOFE): a mesma pessoa é reconhecida pelo e-mail ou pelo nome no mesmo órgão (sigla). Corrigir o e-mail num lugar atualiza o outro.

## `config` (id 1) · Configurações
`redeStats` (órgãos integrantes / não integrantes), `gecegTitulo`, `roteiroTitulo`, `roteiros[]` (`id`, `titulo`, `criadoEm`, `criadoPor`), `rotAtivo` (roteiro usado nas novas entrevistas), `checklist[]` (itens: `id`, `t`).

## Histórico de alterações (`hist`)
Lista de registros `{ em, por, acao?, mud: [ { c: campo, de: valor anterior, para: valor novo } ] }`, os 40 mais recentes de cada item.

## Outras tabelas
- `sipofe_log`: últimas alterações (`quando`, `quem`, `o_que`).
- `sipofe_admins`: usuários que são administradores só do Conecta.
- `usuarios_autorizados` (do Hub SCPMA): quem pode entrar e o nível de acesso.

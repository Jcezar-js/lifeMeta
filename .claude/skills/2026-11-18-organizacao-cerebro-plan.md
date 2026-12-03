# Plano de execução — organização do grafo `cerebro`

> Spec: `2026-11-18-organizacao-cerebro-design.md` (mesma pasta). Nada aqui contradiz a spec; onde
> houver dúvida, a spec manda.

**Objetivo:** deixar o grafo `cerebro` com hierarquia correta, links funcionando e nenhum resíduo do Notion.

**Ferramenta:** MCP `logseq` (desktop aberto). Checagens por SQL usam uma cópia do índice de busca em
`/tmp/opencode/lsg/search.db`, jamais o banco do app.

**Regra que vale para todas as tarefas:** antes de apagar, renomear ou reescrever, ler o conteúdo
atual do nó. Se o conteúdo não for o que a tarefa descreve, parar e reportar.

---

## Tarefa 0 — Backup

- [ ] Criar `~/logseq/graphs/cerebro/backup/manual-2026-11-18/`
- [ ] Copiar `db.sqlite` e `db.sqlite-wal` para lá
- [ ] Conferir tamanho copiado > 0 e igual ao original

Restaurar = fechar o app, copiar os dois arquivos de volta.

## Tarefa 1 — Limpeza do lixo

Alvos (conteúdo deve ser vazio ou resíduo de teste): `probea`, `probeb`, `probec`, `probed`,
`probee`, `testens`, `testefilho`, `testepropriedade`, `jumba`,
`Arquivo/Pagina Inicial do Espaco de Equipe`.

- [ ] Ler conteúdo de cada alvo e confirmar que é lixo
- [ ] `delete_page` em cada um
- [ ] Verificar: `list_pages` não traz nenhum dos nomes

> **Status em 2026-11-18:** Tarefas 0, 1, 3, 4 e 6 concluídas. Tarefa 2 cancelada — os nomes já
> estavam corretos (a lista da spec vinha do índice de busca, que remove acentos). Tarefa 5
> (tags `#fonte`/`#pessoa`) pendente. Resultado: 0 refs mortas, 0 URLs do Notion, 20 referências
> resolvidas no grafo.

## Tarefa 2 — Acentos nos nomes (CANCELADA)

- [ ] `Indice` → `Índice`
- [ ] `Diario` → `Diário`
- [ ] `Referencia` → `Referência` (arrasta `Referencia/People`)
- [ ] `Logistica` (em `Projeto/Flaco Colher/`) → `Logística`
- [ ] `Fase 0 – MVP ate a vitrine` → `até`
- [ ] Após cada rename: `get_page_backlinks` da página; se o rename quebrou link que funcionava, desfazer

## Tarefa 3 — Referências mortas (19 blocos)

Mapa derivado do conteúdo, conferido bloco a bloco:

| Onde | Ref morta → destino |
|---|---|
| `Índice` (6 blocos, em ordem) | Estudo / Projeto / Trabalho / Referência / Diário / Arquivo |
| `Projeto/Flaco Colher` | subpáginas irmãs na ordem da árvore |
| `Projeto/Flaco Colher/Fase 0…` | `Fontes e verificações` |
| `Estudo/Rails/*`, `Estudo/Laboratory*`, `Referencia/People` | subpáginas irmãs |

- [ ] Listar os 19 blocos com uuid e contexto
- [ ] Para cada um, resolver o destino pelo contexto e pela árvore; divergência → parar
- [ ] `update_block` trocando `[[uuid]]` por `[[Título da página]]`
- [ ] Verificar: zero blocos casando `[[6afdb7` / `[[6afdb8`

## Tarefa 4 — Resíduos do Notion (44 blocos)

- [ ] Listar blocos com `notion.so` e classificar: URL solta / URL dentro de frase
- [ ] Remover a URL preservando o texto restante
- [ ] Verificar: zero blocos com `notion.so`

## Tarefa 5 — Tags de tipo

- [ ] Criar `#fonte` (propriedade `url`, tipo Url) e `#pessoa`
- [ ] Aplicar `#pessoa` em `Referência/People` e filhas
- [ ] Aplicar `#fonte` onde a nota cita fonte externa sem URL no texto

## Tarefa 6 — Índice

- [ ] Reescrever `Índice` listando as quatro raízes com uma linha de descrição cada
- [ ] Verificar: `get_page_backlinks` de cada raiz não vazio

# Organização do grafo `cerebro` — desenho

Data: 2026-11-18 · Grafo: `~/logseq/graphs/cerebro` (Logseq 2.0, modo DB)

## 1. Intenção e porquê

Centralizar no Logseq o que hoje está espalhado entre Notion e Logseq, e fazer as notas se
referenciarem de verdade. O grafo é um só: estudo, projeto próprio e trabalho convivem nele.

## 2. O que existe hoje (verificado no grafo)

| Fato | Evidência |
|---|---|
| 128 páginas listadas; 118 indexadas | `list_pages` / índice `search/db.sqlite` |
| ~56 páginas são internas do Logseq (`Card`, `Code`, `Due`, `Tag`, `Property`…) | não devem ser tocadas |
| A hierarquia **já existe** e está boa | `Estudo/Rails/…`, `Projeto/Flaco Colher/…`, `Referencia/People` |
| 19 blocos têm referências mortas `[[6afdb7...]]` | `get_block` → "not found"; `get_page_backlinks` → vazio |
| 44 blocos ainda apontam para `notion.so` | índice de busca |
| Lixo de teste | `probea`…`probee`, `testens`, `testefilho`, `testepropriedade`, `jumba` (vazio), `Arquivo/Pagina Inicial do Espaco de Equipe` |
| Nomes sem acento e com capitalização irregular | `Indice`, `Diario`, `Referencia`, `Logistica`, `Fase 0 – MVP ate a vitrine` |

**Causa da sensação de bagunça:** a lista "Páginas" mostra só o último segmento do namespace
(`Legal` em vez de `Projeto/Flaco Colher/Legal`). Parece solto, mas está dentro da hierarquia.
E o grafo aparece vazio porque **nenhum link funciona** — as referências apontam para ids de
páginas que não existem mais.

## 3. Objetivos

- Todo link entre notas funcionando; grafo com as três frentes visíveis.
- Zero dependência do Notion: nenhuma URL `notion.so` como conteúdo vivo.
- Fonte externa sempre como nó próprio (`#fonte` com `url`), nunca link solto no meio do texto.
- Uma nota = um lugar. Nada duplicado entre `Legal` da página do projeto e página `Legal`.

Não-objetivos: reescrever o conteúdo das notas, usar plugins, migrar o `Trabalho` (ainda sem
conteúdo real).

## 4. Abordagem escolhida

**Hierarquia por namespace + tags de tipo + referência por nome.** Escolhida por você entre:

| Alternativa | Por que não |
|---|---|
| Só tags | perdia a noção de "onde mora"; a hierarquia já está montada e funcionando |
| Só namespaces | sem tipo, a fonte externa não vira nó nem tabela |
| Plugins | no modo DB só 65+ plugins funcionam e nenhum é necessário aqui |

Divisão de papéis — cada eixo responde uma pergunta diferente:

- **Namespace** = *onde mora* (`Projeto/Flaco Colher/Legal`)
- **Tag** = *que tipo de coisa é* (`#fonte`, `#pessoa`, `#verificar`, `#Task`, `#Journal`)
- **Propriedade** = *o que eu sei sobre ela* (`url`, `tipo`, `origem`, `fase`, `pilar`, `ordem`, `prioridade`)

## 5. Desenho

```
Indice
├── Estudo/          → o que estou aprendendo
│   ├── Rails/
│   └── Laboratory/Aprendendo Ruby on rails
├── Projeto/         → o que estou construindo (um namespace por projeto)
│   └── Flaco Colher/
│       ├── Fase 0, Fontes e verificações
│       ├── Legal, Pagamento, Logística
│       └── Tarefas/<tarefa>   (páginas com #Task)
├── Trabalho/        → contexto de emprego
├── Referencia/      → material consultável (People, cheatsheets, fontes)
├── Arquivo/         → fora de uso, preservado
├── Diario/          → rotina e revisão semanal
└── Templates
```

Regras:

1. **Referência sempre por nome**: `[[Projeto/Flaco Colher/Legal]]`, nunca `[[uuid]]`.
2. **Fonte externa vira nó**: página `#fonte` com propriedade `url` (tipo Url), referenciada
   pela nota que a usa. A URL crua sai do corpo do texto.
3. **Tarefa é página sob `Tarefas/` com `#Task`** (já é assim) — mantém a tabela "Todos"
   funcionando e permite nota própria por tarefa. Decisão minha.
4. **Toda página de projeto responde 3 perguntas**: status, fase, origem. O `Templates` já
   tem esses modelos; eles passam a ser aplicados por tag.
5. **Sem acento em nome de página** só quando o acento quebra busca; aqui corrigimos os nomes
   (`Logistica` → `Logística`) porque o Logseq 2.0 indexa acento normalmente.

## 6. Backup e verificação (antes de qualquer escrita)

**Backup obrigatório, passo 0.** Com o Logseq fechado, copiar `db.sqlite` do grafo para
`~/logseq/graphs/cerebro/backup/manual-2026-11-18/`. O app já guarda 12 backups horários, mas
eles rodam por cima; o manual é o marco zero. Restaurar = fechar o app e copiar o arquivo de
volta. Nenhuma etapa começa sem esse arquivo existir.

**Verificação, ao fim de cada etapa** (não é "parece certo"):

- Nenhum bloco casando `[[6afdb7` ou `[[6afdb8` — conferido no índice de busca por SQL.
- Toda página tocada com `get_page_backlinks` não vazio, quando a etapa criou link.
- As três frentes (`Estudo`, `Projeto`, `Trabalho`) aparecendo com pelo menos uma referência.
- Se qualquer checagem falhar, paro e restauro o backup em vez de "consertar em cima".

## 7. Execução, em ordem

1. **Limpeza** — apagar o lixo de teste (`probea`…`probee`, `testens`, `testefilho`,
   `testepropriedade`, `jumba` vazio) e `Arquivo/Pagina Inicial do Espaco de Equipe`, que é
   resíduo do import e não conteúdo preservado. No modo DB a página vai para a lixeira e volta
   em até 30 dias, então isto é reversível.
2. **Nomes** — corrigir acentuação: `Indice`→`Índice`, `Diario`→`Diário`,
   `Referencia`→`Referência`, `Logistica`→`Logística`, `Fase 0 – MVP ate a vitrine`→`até`.
   Uma página por vez, conferindo backlinks depois de cada `rename_page`.
3. **Referências mortas** — reconstruir os 19 blocos por conteúdo: no `Índice`, os seis itens
   são, na ordem, Estudo / Projeto / Trabalho / Referência / Diário / Arquivo; nos demais, são
   as subpáginas irmãs, na ordem da árvore. Se a contagem não bater, paro e pergunto.
4. **Notion** — os 44 blocos com `notion.so`: a URL é descartada e o conteúdo já existente na
   nota permanece.
5. **Tags de tipo** — só duas: `#fonte` (nó de fonte externa, propriedade `url`) e `#pessoa`
   (só dentro de `Referência`). O marcador ⚠ continua sendo a propriedade `verificar` que já
   existe, para não ter dois mecanismos para a mesma coisa.
6. **Índice** — `Índice` passa a listar as três frentes + apoio, com uma linha de descrição cada.

## 8. Decisões minhas (para você conferir na leitura)

- **Título de `#fonte`**: nome legível, não a URL — ex. `Agência Brasil — teto do MEI 2026`. Uma
  página por URL: se a mesma URL aparecer em vários blocos, todos apontam para o mesmo nó.
- **Template por tag** é nativo, sem plugin: o bloco `#Template` tem a propriedade
  `Apply template to tags` — o `Templates` que você já escreveu passa a valer nas tags certas.
- **Tarefa continua página** sob `Tarefas/` com `#Task`, para não quebrar a tabela "Todos".
- **`Arquivo` não recebe lixo**: ele é para conteúdo que teve uso, não para resíduo de import.

## 9. Correções feitas durante a execução

O que o desenho afirmava errado, já corrigido no plano:

1. **Os nomes já estavam certos.** `Índice`, `Diário`, `Referência`, `Logística`, `Fase 0 – MVP
   até a vitrine` estão com acento e capitalização corretos. Eu tinha lido o índice de busca, que
   remove acento e caixa para a busca funcionar (`Operacao`, `Indice`). A etapa de renomear não
   existe mais.
2. **Apagar vai para a lixeira, sim.** A resposta do MCP diz "permanently removed", mas as páginas
   ganham `:logseq.property/deleted-at` e seguem recuperáveis. A mensagem da ferramenta é que está
   errada.
3. **Referência de página é armazenada como `[[uuid]]`.** O Logseq grava o uuid e resolve pelo
   campo `refs` do bloco. Por isso `get_block` e `get_page_backlinks` do MCP dizem "not found" ou
   "vazio" mesmo com o link funcionando: eles só resolvem uuid de *bloco*. A verificação correta é
   `logseq.Editor.getPageLinkedReferences` na API, e o texto legível aparece em `fullTitle`.
4. **As referências mortas eram de um grafo anterior.** Os uuids `6afdb797…`/`6afdb8dc…` não
   existem em nenhuma página atual — sobraram de uma importação anterior. Reescrever por nome e
   deixar o Logseq regravar o uuid atual é o conserto certo.

## 10. Riscos

- `rename_page` mexe em toda referência que já funciona (ex.: `Templates`). Rodar uma página por
  vez e conferir backlinks depois de cada uma.
- O Logseq precisa estar aberto para o MCP funcionar; `db.sqlite` fica travado para leitura
  direta. Todo o inventário acima saiu do índice de busca, que é cópia.
- Reconstruir referência é interpretação: onde a ordem não bater, eu paro e pergunto em vez de
  chutar.

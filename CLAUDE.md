# lifeMeta — guia do projeto

## O que é este sistema

Controle financeiro pessoal com suporte a objetivos de vida (OKR).
A ideia central: **objetivos influenciam o orçamento**. O sistema responde
"para atingir X até Y, quanto preciso guardar por mês? Dá com meu histórico atual?"

Não é mais um app genérico de finanças. A diferença está na ponte entre
o que você gasta hoje e o que você quer conquistar.

---

## Domínio — os conceitos que importam

### Financeiro

| Conceito | Responsabilidade |
|---|---|
| `Account` | Conta bancária ou cartão. Origem dos extratos. |
| `Transaction` | Linha importada do extrato: valor, data, descrição bruta. Imutável após importação. |
| `Category` | Rótulo aplicado a uma transação (Alimentação, Moradia, Lazer…). |
| `Budget` | Limite de gasto por categoria em um período (mês/semana). |

### Objetivos

| Conceito | Responsabilidade |
|---|---|
| `Objective` | Meta grande de vida. **Sempre tem custo financeiro** — sem custo não é objetivo aqui. |
| `KeyResult` | Resultado mensurável ligado a um Objective. Tem prazo e valor parcial ou total. |

### Listas

| Conceito | Responsabilidade |
|---|---|
| `ShoppingList` | Lista de itens a comprar em um período. Ligada a uma Category (ex: Supermercado). |
| `ShoppingItem` | Item da lista com preço opcional. Pode ser preenchido por importação de nota fiscal. |

### Projeção

| Conceito | Responsabilidade |
|---|---|
| `FinancialProjection` | Calculado: dado um Objective (custo + prazo), quanto guardar por mês? É viável pelo histórico? |

---

## Regras de negócio que definem o sistema

1. **Objective sem custo não existe** — o campo é obrigatório.
2. **Transação é imutável** — só a categoria pode ser alterada depois da importação.
3. **Importação é por fonte** — cada banco/cartão tem seu próprio adaptador. Não existe parser universal.
4. **ShoppingItem pode ter preço zerado** — é um item planejado, não comprado ainda.
5. **FinancialProjection é derivada** — nunca persistida, sempre calculada a partir de Objective + histórico de Budget.
6. **Período padrão é mensal** — Budget e Projection operam em mês calendário, a menos que especificado.

---

## O que NÃO entra (YAGNI)

- ❌ Múltiplos usuários / autenticação (por enquanto é pessoal)
- ❌ Sincronização automática com banco (importação manual por arquivo)
- ❌ IA / sugestões automáticas (infraestrutura preparada, lógica fora do escopo inicial)
- ❌ Investimentos e patrimônio (fluxo de caixa apenas por ora)
- ❌ Notificações e alertas

---

## Stack decidida

| Camada | Tecnologia |
|---|---|
| Backend | Java (versão a confirmar) |
| Frontend | TypeScript (framework a decidir) |
| Persistência | A definir |

---

## Princípios de código

### Clean Code
- Nomes revelam intenção: `calculateMonthlySavingsNeeded`, não `calc` ou `process`.
- Função com responsabilidade única. Se precisar de "e" na descrição, divide.
- Sem comentários explicando o quê — o nome já diz. Comentário só para o porquê não óbvio.

### SOLID aplicado aqui
- **SRP**: cada classe do domínio representa um único conceito.
- **OCP / DIP**: importadores de extrato implementam uma interface (`StatementImporter`). Adicionar Nubank ou MercadoPago não altera o núcleo.
- **LSP**: subtipos de importador são intercambiáveis.
- **ISP**: interfaces pequenas e focadas; evitar `FinanceService` que faz tudo.

### DRY
- Lógica de período (mês atual, intervalo) vive em um único lugar.
- Cálculo de projeção não é duplicado no frontend — vem do backend.

### YAGNI
- Não abstrair antes de ter dois casos concretos.
- Não criar configuração para valor que nunca vai mudar.

---

## Importadores de extrato (fontes conhecidas)

| Fonte | Formato esperado | Status |
|---|---|---|
| Nubank | CSV | A implementar |
| MercadoPago | A confirmar | A investigar |

Interface que todos devem implementar:
```
StatementImporter
  parse(file) → List<Transaction>
```

---

## Preparação para IA (sem implementar ainda)

A `FinancialProjection` hoje é determinística (aritmética simples).
Quando a IA entrar, ela substitui ou enriquece esse cálculo — sugerindo
cortes de categoria, redistribuindo orçamento, estimando variação sazonal.

A interface não muda. A implementação troca.

---

## Convenções de commit

```
tipo(escopo): descrição em português
corpo opcional em até 2 linhas adicionais
```

Tipos: `feat`, `fix`, `refactor`, `test`, `docs`, `chore`, `ci`, `perf`  
Exemplo:
```
feat(importacao): adiciona parser de CSV do Nubank

Lê arquivo exportado pelo app, normaliza encoding e retorna
List<Transaction> sem persistir — adaptador stateless.
```

Regras:
- Máximo 3 linhas no total (título + 2 de corpo).
- Título em português, imperativo, sem ponto final.
- Corpo só quando o título não for suficiente para o motivo da mudança.
- Um commit = uma mudança lógica. Nunca commitar segredo ou arquivo de máquina.

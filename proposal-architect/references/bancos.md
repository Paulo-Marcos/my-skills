# Seleção de banco de dados

Referência para o passo 5 do fluxo. Regra-mãe: **default = PostgreSQL**; só saia dele
quando houver dor medida que justifique outro tipo. Cada banco extra é um prêmio
operacional (polyglot persistence só quando justificado).

## Tabela de seleção por tipo de carga

| Tipo de carga / dado | Banco indicado | Driver principal |
|---|---|---|
| OLTP transacional, dados relacionados, forte consistência (ACID), joins | **Relacional** (PostgreSQL, MySQL) | Integridade + transações. Default seguro. |
| Semiestruturado/evolutivo, schema flexível, agregados por documento | **Documento** (MongoDB) | Schema variável, iteração rápida |
| Cache, sessões, contadores, filas leves, acesso sub-ms por chave | **Chave-valor** (Redis) | Latência mínima, acesso por chave |
| Analítico OLAP, agregações sobre grandes volumes, BI | **Colunar** (ClickHouse, BigQuery) | Varredura analítica massiva |
| Métricas/eventos com timestamp (IoT, logs, monitoramento, trading) | **Time-series** (InfluxDB, TimescaleDB) | Escrita append ordenada no tempo + retention |
| Relacionamentos densos, travessias multi-hop (social, fraude, recomendação) | **Grafo** (Neo4j) | Consultas de relacionamento que explodem em joins |

## Por que Postgres é o default
É o "monólito" dos bancos: relacional e transacional, mas cobre muitos casos sem trocar
de engine — **JSONB** (documento), extensões **time-series** (TimescaleDB), busca
full-text, e **vetores** (pgvector). Adiar a diversificação de bancos reduce custo
operacional até a dor aparecer.

## CAP / PACELC como filtro
- Todo sistema distribuído tolera partição (P); a escolha real é **C (consistência) vs
  A (disponibilidade)** durante uma partição.
- **PACELC** acrescenta: mesmo **sem** partição (Else), há trade-off **L (latência) vs
  C (consistência)**.
- Relacional clássico ≈ **PC/EC** (prioriza consistência).
- NoSQL "AP" ≈ **PA/EL** (prioriza disponibilidade + baixa latência; consistência
  eventual).

Use isto para decidir: o sistema **pode** conviver com dado momentaneamente
desatualizado? Se não (ex.: saldo financeiro, estoque com reserva), priorize
consistência forte e relacional. Se sim (ex.: feed, contadores, catálogo), abre-se
espaço para NoSQL AP.

## Padrão de acesso manda mais que volume
Antes do volume, pergunte **como** os dados são lidos:
- Por chave simples → chave-valor/documento.
- Relacional com joins e integridade → relacional.
- Agregação analítica sobre colunas → colunar.
- Série temporal → time-series.
- Travessia de relacionamentos → grafo.

## Sinais de over/under-engineering em dados
- **Over:** adotar 3 bancos diferentes num MVP; Kafka + data lake para milhares de
  registros; sharding antes de a tabela passar de alguns GB.
- **Under:** rodar relatório analítico pesado no mesmo Postgres transacional sem réplica
  de leitura; guardar série temporal de alto volume em tabela relacional comum sem
  particionamento.

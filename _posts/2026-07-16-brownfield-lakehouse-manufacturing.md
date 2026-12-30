---
title: "Brownfield Lakehouse: When You Cannot Turn Off the Nightly Batch"
date: 2026-07-16
topic: systems-and-architecture
format: Essay
description: "Three hundred tables still run on nightly batch while CDC incubates on-prem. Warehouse and finance data reach billions of rows. Chief IT Architecture in manufacturing means parallel paths — Iceberg, Delta, and PostgreSQL for legacy SSRS."
summary: "Three hundred tables still run on nightly batch while CDC incubates on-prem. Warehouse and finance data reach billions of rows. Chief IT Architecture in manufacturing means parallel paths — Iceberg, Delta, and PostgreSQL for legacy SSRS."
kicker: "Hybrid lakehouse series, part 2 of 3"
hero: essays/brownfield-lakehouse-manufacturing/hero
cover: essays/brownfield-lakehouse-manufacturing/cover
cover_alt: "Three parallel rows of coloured blocks run side by side across an amber background."
card: essays/brownfield-lakehouse-manufacturing/card
og_image: essays/brownfield-lakehouse-manufacturing/og
tags: [lakehouse, cdc, delta-lake, postgresql, ssrs]
published: true
originally_published: "Originally published on windyfarm.pl on 16 July 2026."
series:
  name: "Hybrid lakehouse architecture for manufacturing"
  part: 2
  total: 3
---

*Second in a series on hybrid lakehouse architecture for manufacturing. The [first essay](/writing/2026/iceberg-catalog-architecture-decision/) framed the catalog decision and production tiering. This one describes the brownfield reality behind that diagram — the constraints a Chief IT Architect cannot wish away.*

## Scale and source domains

Enterprise manufacturing ERP landscapes are not small pilots. A typical production platform loads **more than three hundred operational tables** into analytics every night. In the source database, row counts reach **tens of billions** across the full schema. The domains that dominate volume and operational risk are predictable:

Architecture that ignores this scale produces elegant slides and painful production incidents.

<figure class="essay-figure essay-diagram">
  <div class="essay-diagram-desktop"><a class="essay-diagram-link" href="/assets/images/essays/brownfield-lakehouse-manufacturing/diagram-1.png"><img src="/assets/images/essays/brownfield-lakehouse-manufacturing/diagram-1.png" alt="Data volume by domain maps to different consumer tiers" width="784" height="486" style="max-width:784px" loading="lazy" decoding="async"></a></div>
  <div class="essay-diagram-mobile" role="img" aria-label="Data volume by domain maps to different consumer tiers"><div class="essay-flow-group"><p class="essay-flow-group-title">High-volume domains</p><p class="essay-flow-node">Production orders tens of millions of rows</p><p class="essay-flow-arrow" aria-hidden="true">↓</p><p class="essay-flow-node">Warehouse transactions hundreds of millions to billions</p><p class="essay-flow-arrow" aria-hidden="true">↓</p><p class="essay-flow-node">Finance and ledger billions of rows</p></div><p class="essay-flow-arrow" aria-hidden="true">↓</p><div class="essay-flow-group"><p class="essay-flow-group-title">Ingest and serve</p><p class="essay-flow-node">CDC sub-minute on hot tables</p><p class="essay-flow-arrow" aria-hidden="true">↓</p><p class="essay-flow-node">Nightly batch T plus 1</p></div><div class="essay-flow-group"><p class="essay-flow-group-title">Who reads what</p><p class="essay-flow-node">PostgreSQL hot tier SSRS</p><p class="essay-flow-node">Trino ops and planning</p><p class="essay-flow-node">Delta cloud BI and finance at scale</p></div><p class="essay-flow-edge">from CDC sub-minute on hot tables → Iceberg</p><p class="essay-flow-edge">from Iceberg → Trino ops and planning</p><p class="essay-flow-edge">from CDC sub-minute on hot tables → PostgreSQL hot tier SSRS</p><p class="essay-flow-edge">from Nightly batch T plus 1 → Delta cloud BI and finance at scale</p><p class="essay-flow-edge essay-flow-edge--dashed">Iceberg ⇢ sync → Delta cloud BI and finance at scale</p></div>
  <figcaption>Data volume by domain maps to different consumer tiers <a class="essay-diagram-open" href="/assets/images/essays/brownfield-lakehouse-manufacturing/diagram-1.png">Open full-size diagram</a></figcaption>
</figure>

## Batch still dominates — and you cannot switch it off

The production ingest path today is overwhelmingly **nightly JDBC batch**: hundreds of tables, a multi-hour window, landing in **Delta Lake** under Unity Catalog for Databricks consumers. Change Data Capture is real — often piloted on shop orders and a handful of hot tables — but it is **incubation**, not replacement.

Why not cut over? Because SSRS report suites, Power BI datasets, dbt models, and years of business logic sit on the batch path. Turning it off to "simplify architecture" would stop finance close reports and production KPIs the business runs every morning. As Chief IT Architect, my mandate is **parallel operation** until consumer migration is proven, not parallel promises.

<figure class="essay-figure essay-diagram">
  <div class="essay-diagram-desktop"><a class="essay-diagram-link" href="/assets/images/essays/brownfield-lakehouse-manufacturing/diagram-2.png"><img src="/assets/images/essays/brownfield-lakehouse-manufacturing/diagram-2.png" alt="Brownfield reality: three consumer paths run in parallel during incubation" width="784" height="512" style="max-width:784px" loading="lazy" decoding="async"></a></div>
  <div class="essay-diagram-mobile" role="img" aria-label="Brownfield reality: three consumer paths run in parallel during incubation"><p class="essay-flow-node">ERP Oracle operational database</p><div class="essay-flow-branch"><p class="essay-flow-branch-label">Batch path</p><p class="essay-flow-arrow" aria-hidden="true">↓</p><p class="essay-flow-node">Nightly JDBC batch 300 plus tables</p><p class="essay-flow-arrow" aria-hidden="true">↓</p><p class="essay-flow-node">Delta Lake in cloud</p><p class="essay-flow-arrow" aria-hidden="true">↓</p><p class="essay-flow-node">Databricks analytics</p></div><div class="essay-flow-branch"><p class="essay-flow-branch-label">CDC lake path</p><p class="essay-flow-arrow" aria-hidden="true">↓</p><p class="essay-flow-node">CDC streaming pilot</p><p class="essay-flow-arrow" aria-hidden="true">↓</p><p class="essay-flow-node">Iceberg on-prem</p><p class="essay-flow-arrow" aria-hidden="true">↓</p><p class="essay-flow-node">Trino SQL serving</p><p class="essay-flow-arrow" aria-hidden="true">↓</p><p class="essay-flow-node">Production and warehouse supervision</p><p class="essay-flow-edge essay-flow-edge--dashed">Iceberg on-prem ⇢ object sync → Delta Lake in cloud</p></div><div class="essay-flow-branch"><p class="essay-flow-branch-label">Legacy reporting path</p><p class="essay-flow-edge">from CDC streaming pilot → JDBC sink to PostgreSQL</p><p class="essay-flow-arrow" aria-hidden="true">↓</p><p class="essay-flow-node">JDBC sink to PostgreSQL</p><p class="essay-flow-arrow" aria-hidden="true">↓</p><p class="essay-flow-node">Legacy SSRS reporting</p></div></div>
  <figcaption>Brownfield reality: three consumer paths run in parallel during incubation <a class="essay-diagram-open" href="/assets/images/essays/brownfield-lakehouse-manufacturing/diagram-2.png">Open full-size diagram</a></figcaption>
</figure>

## Two lakehouse formats and three consumption paths

Brownfield hybrid architecture is messier than a single-format diagram suggests:

PostgreSQL is not a duplicate lakehouse for fun. It is a **relational serving tier** for legacy reporting that expects sub-second point queries on a hot working set. Tables in the billions of rows do not belong on that tier — they stay in Delta for cloud BI. Architecture explicitly **scopes** PostgreSQL to hot CDC tables; ultra-large financial and warehouse facts remain cloud-served. That scoping decision is architectural, not a performance tweak.

Warm and cold report tiers may later route through Databricks SQL Warehouse with ODBC instead of PostgreSQL — another branch in the consumer map, governed by freshness requirements rather than technology fashion.

<div class="essay-table-scroll" markdown="1">

<p class="essay-block-title">BROWNFIELD CONSTRAINTS</p>

| | | |
|---|---|---|
| **TABLES IN DAILY BATCH** | 300+ | Dominant ingest today |
| **BATCH WINDOW** | 6+ hours | Cannot suspend during incubation |
| **WAREHOUSE AND FINANCE** | Billions of rows | Ultra-hot tables drive redo and cost |
| **ON-PREM FORMAT** | Iceberg plus CDC | Incubating alongside legacy |
| **CLOUD FORMAT** | Delta Lake | Existing Databricks consumers |
| **LEGACY REPORTING** | PostgreSQL to SSRS | Adds relational branch to architecture |
| **PG HOT TIER SCOPE** | Selected tables only | Ultra-large facts stay in Delta |

</div>
## Incubation mechanics

Initial load for high-volume tables cannot always ride the streaming bus: Oracle archive log retention and snapshot volume force **bootstrap via batch extract with SCN capture**, then CDC takes over incrementally. Supplemental logging rollout requires DBA windows. VPN or private link capacity becomes a single point of failure for the legacy cloud batch path. Every heavy hitter table needs its own ingest strategy — hash partitioning, date-range extraction, or CDC — because a full-table JDBC scan on billions of rows is last resort, not policy.

Delivery views (DLV) must present a **single logical surface** so consumers do not need to know whether today's row arrived via CDC, OData polling, or last night's batch. That abstraction is expensive to maintain during incubation. It is still cheaper than asking two hundred report owners to re-platform simultaneously.

<figure class="essay-figure essay-terminal" markdown="1">
<figcaption class="essay-terminal-title">platform@manufacturing-lakehouse — parallel pipelines during incubation</figcaption>
{% raw %}
```text
$ kubectl get cronworkflows -n workflows 2>/dev/null | grep -E 'dbt|batch|pg'
dbt-silver-refresh          */2 * * * *     Active
dbt-gold-refresh            */5 * * * *     Active
nightly-batch-extract       0 23 * * *      Active
dlv-pg-sync                 */15 * * * *    Suspended

$ trino --execute "SELECT COUNT(*) FROM iceberg.information_schema.tables WHERE table_schema='dlv'"
 42
[WARN] CDC plus dbt path growing — batch still feeds 300+ sibling tables

$ echo "Consumers: SSRS ODBC | Trino JDBC | Databricks SQL"
Consumers: SSRS ODBC | Trino JDBC | Databricks SQL
[OK] three native consumption paths — architecture must tier, not unify by decree
```
{% endraw %}
</figure>

## Architecture as stewardship

Greenfield projects choose platforms. Brownfield manufacturing IT **inherits** them — then must tier consumers, document decisions in ADRs, and phase migration without halting the plant. The catalog decision from the first essay is what eventually binds these parallel paths under one governance model. Getting there is a programme, not a sprint.

## Continue the series

Next: why silver materialization is the expensive middle — and how dual-track SLAs plus Tor C consumption beat a second MERGE factory in Azure.

<div class="essay-series-card" markdown="1">
<p class="essay-series-eyebrow">PART 3 · SILVER</p>
<p class="essay-series-title"><a href="/writing/2026/why-silver-is-hard/">Why Nobody Tells You the Hard Part: CDC Lakes, Silver Layers, and the Azure Bridge</a></p>
<p>Bronze is easy. Silver MERGE is the bill for current state — and Azure should consume it, not rebuild it.</p>
<p><a href="/writing/2026/why-silver-is-hard/">Read essay</a></p>
</div>

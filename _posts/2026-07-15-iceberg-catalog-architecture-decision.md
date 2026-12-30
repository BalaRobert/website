---
title: "Iceberg Won. Your Catalog Choice Is Now the Real Architecture Decision"
date: 2026-07-15
topic: systems-and-architecture
format: Essay
description: "Open table formats made multi-engine lakehouses possible. In manufacturing IT, the catalog — not the format — defines governance, hybrid SLA, and whether production planning can survive without a single cloud path."
summary: "Open table formats made multi-engine lakehouses possible. In manufacturing IT, the catalog — not the format — defines governance, hybrid SLA, and whether production planning can survive without a single cloud path."
kicker: "Hybrid lakehouse series, part 1 of 3"
hero: essays/iceberg-catalog-architecture-decision/hero
cover: essays/iceberg-catalog-architecture-decision/cover
cover_alt: "A cream catalog panel stands between a small stack of data tables and a taller stack, linked by pale connector lines."
card: essays/iceberg-catalog-architecture-decision/card
og_image: essays/iceberg-catalog-architecture-decision/og
tags: [lakehouse, iceberg, data-catalog, unity-catalog, metadata]
published: true
originally_published: "Originally published on windyfarm.pl on 15 July 2026."
series:
  name: "Hybrid lakehouse architecture for manufacturing"
  part: 1
  total: 3
---

*As Chief IT Architect, I design enterprise data platforms where factory operations cannot wait for the cloud. This essay is the first in a short series on hybrid lakehouse decisions in manufacturing — not greenfield theory, but architecture under real constraints.*

## The problem is not the table format

In manufacturing enterprises, planning and production supervision depend on the same operational backbone as warehouse logistics and financial close: an ERP that records shop orders, inventory movements, and accounting entries in one transactional core. Shift planners ask whether a line will finish its order. Warehouse supervisors ask whether stock covers the next forty-eight hours. Finance asks whether ledger entries reconcile before period close. None of these questions tolerate a twenty-four-hour batch delay — and increasingly, none tolerate a multi-second round trip to a distant cloud region either.

At the same time, four structural pressures reshape what IT must deliver:

<figure class="essay-figure essay-diagram">
  <a class="essay-diagram-link" href="/assets/images/essays/iceberg-catalog-architecture-decision/diagram-1.png"><picture><source media="(max-width: 700px)" srcset="/assets/images/essays/iceberg-catalog-architecture-decision/diagram-1-mobile.png" width="346" height="350"><img src="/assets/images/essays/iceberg-catalog-architecture-decision/diagram-1.png" alt="Four business pressures that push manufacturing IT toward hybrid architecture" width="543" height="626" style="--w:543px" decoding="async"></picture></a>
  <figcaption>Four business pressures that push manufacturing IT toward hybrid architecture <a class="essay-diagram-open" href="/assets/images/essays/iceberg-catalog-architecture-decision/diagram-1.png">Open full-size diagram</a></figcaption>
</figure>

These forces do not argue against cloud analytics. They argue against *depending* on a single cloud path for everything that keeps a factory running.

## Production planning needs a local path

When I map architecture for a production-heavy ERP landscape, the operational tier is non-negotiable. Change capture from the transactional database must feed a stream that lands in object storage close to the plant. SQL serving on-prem — through a federated query engine — gives planners and shift supervisors dashboards and ad-hoc queries within operational SLAs.

Cloud analytics remains valuable for forecasting, multi-site consolidation, and machine-learning features. The design principle is **tiering**: latency-sensitive supervision stays local; scale-sensitive intelligence syncs selectively upward. The catalog is what makes both tiers governable under one policy model instead of two siloed stacks.

<figure class="essay-figure essay-diagram">
  <a class="essay-diagram-link" href="/assets/images/essays/iceberg-catalog-architecture-decision/diagram-2.png"><picture><source media="(max-width: 700px)" srcset="/assets/images/essays/iceberg-catalog-architecture-decision/diagram-2-mobile.png" width="346" height="658"><img src="/assets/images/essays/iceberg-catalog-architecture-decision/diagram-2.png" alt="Hybrid lakehouse: local path for production control, cloud path for scale" width="677" height="626" style="--w:677px" decoding="async"></picture></a>
  <figcaption>Hybrid lakehouse: local path for production control, cloud path for scale <a class="essay-diagram-open" href="/assets/images/essays/iceberg-catalog-architecture-decision/diagram-2.png">Open full-size diagram</a></figcaption>
</figure>

## Why the catalog — not Iceberg — is the architecture decision

Industry conversation in 2026 has largely settled the open table format question. Apache Iceberg interoperability across engines is real; vendor platforms increasingly expose REST catalog APIs. The decision that still defines enterprise outcomes is **who owns the catalog layer**: credential vending, attribute-based access control, audit attribution, and cross-engine consistency.

For a hybrid manufacturing platform, I evaluate three catalog patterns:

The hybrid pattern does not eliminate complexity. It *contains* it: operations teams get predictable local latency; enterprise analytics keeps Databricks or equivalent scale; security officers get one place to prove who accessed production data and when.

<figure class="essay-figure essay-diagram">
  <a class="essay-diagram-link" href="/assets/images/essays/iceberg-catalog-architecture-decision/diagram-3.png"><picture><source media="(max-width: 700px)" srcset="/assets/images/essays/iceberg-catalog-architecture-decision/diagram-3-mobile.png" width="346" height="321"><img src="/assets/images/essays/iceberg-catalog-architecture-decision/diagram-3.png" alt="Catalog as control plane across on-prem serving and cloud analytics" width="962" height="441" style="--w:962px" decoding="async"></picture></a>
  <figcaption>Catalog as control plane across on-prem serving and cloud analytics <a class="essay-diagram-open" href="/assets/images/essays/iceberg-catalog-architecture-decision/diagram-3.png">Open full-size diagram</a></figcaption>
</figure>

<div class="essay-table-scroll" markdown="1">

<p class="essay-block-title">CATALOG DECISION MATRIX</p>

| | | |
|---|---|---|
| **CLOUD-MANAGED CATALOG** | Low ops overhead | High platform gravity |
| **OPEN REST CATALOG** | Engine portability | Higher operational cost |
| **FEDERATED HYBRID** | On-prem plus cloud unity | Best fit for hybrid SLA |
| **CREDENTIAL VENDING** | Cross-engine ABAC | Audit-critical in EU context |
| **PRODUCTION PLANNING SLA** | Local SQL serving | Shift supervisors cannot wait on cloud round-trip |

</div>
The matrix above is how I frame the conversation with CIO and plant leadership: not feature checklists, but trade-offs that survive production.

## What this looks like in operation

A healthy hybrid deployment exposes the catalog as an API — engines request scoped credentials rather than sharing long-lived secrets. Local queries against Iceberg-served DLV views should sit comfortably under half-second to low-second p95 for operational dashboards. Cloud tables may number in the hundreds for enterprise BI; that path can remain authoritative for finance consolidation while incubation proceeds on-stream.

<figure class="essay-figure essay-terminal" markdown="1">
<figcaption class="essay-terminal-title">platform@hybrid-lakehouse — catalog and latency check</figcaption>
{% raw %}
```text
$ curl -s https://catalog.local/api/2.1/unity-catalog/tables/ops.production_orders
[OK] format=iceberg  engine=trino  policy=shift_read_only

$ trino --execute "SELECT approx_percentile(query_latency_ms, 0.95) FROM system.runtime.queries WHERE catalog='iceberg'"
 p95_latency_ms
----------------
            380
[OK] within ops SLA target under 500ms

$ databricks tables list analytics.production --output json | jq 'length'
327
[WARN] cloud path remains authoritative for enterprise BI during incubation
```
{% endraw %}
</figure>

## Chief IT architecture is a continuity mandate

My role is not to deliver a diagram that wins a workshop. It is to keep production planning, warehouse supervision, and financial reporting continuous while the organisation moves from batch-first ingestion toward event-driven serving — without a big-bang cutover that factory leadership would rightly reject.

The next essays in this series cover what that move looks like in practice: first [brownfield reality](/writing/2026/brownfield-lakehouse-manufacturing/) — hundreds of tables still on nightly batch, Delta consumers in the cloud, PostgreSQL feeding legacy SSRS, CDC incubating in parallel — then [why silver is the hard part](/writing/2026/why-silver-is-hard/): MERGE cost, delay-after-T0 metrics, and treating Azure as a consumer of state rather than a second materialization factory.

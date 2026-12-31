---
title: "Brownfield Lakehouse: When You Cannot Turn Off the Nightly Batch"
date: 2026-07-16
topic: systems-and-architecture
format: Essay
description: "Most operational tables still load overnight while change capture runs as a pilot. The warehouse and finance tables are too large for full scans, so the old and new paths run side by side."
summary: "Most operational tables still load overnight while change capture runs as a pilot. The warehouse and finance tables are too large for full scans, so the old and new paths run side by side."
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

*Second in a series on hybrid lakehouse architecture for manufacturing. The [first essay](/writing/2026/iceberg-catalog-architecture-decision/) framed the catalog decision and production tiering. This one describes the brownfield reality behind that diagram: the constraints a chief IT architect cannot wish away.*

## Scale and source domains

Enterprise manufacturing ERP landscapes are not small pilots. Manufacturing companies often copy a large number of operational tables into analytics every night, and some of those tables are too large to reload from scratch. The domains that dominate volume and operational risk are predictable:

Architecture that ignores this scale produces elegant slides and painful production incidents.

<figure class="essay-figure essay-diagram">
  <a class="essay-diagram-link" href="/assets/images/essays/brownfield-lakehouse-manufacturing/diagram-1.png"><picture><source media="(max-width: 700px)" srcset="/assets/images/essays/brownfield-lakehouse-manufacturing/diagram-1-mobile.png" width="346" height="660"><img src="/assets/images/essays/brownfield-lakehouse-manufacturing/diagram-1.png" alt="Data volume by domain maps to different consumer tiers" width="784" height="486" style="--w:784px" decoding="async"></picture></a>
  <figcaption>Data volume by domain maps to different consumer tiers <a class="essay-diagram-open" href="/assets/images/essays/brownfield-lakehouse-manufacturing/diagram-1.png">Open full-size diagram</a></figcaption>
</figure>

## Batch still dominates, and you cannot switch it off

Today, most production data still arrives in an overnight load. Change capture runs as a pilot for orders and a few frequently changing tables. We cannot simply switch off the overnight load, because existing reports and transformation jobs depend on it, including the reports used for finance close and daily production figures.

Why not cut over? Because years of business logic sit on the batch path. Turning it off to "simplify architecture" would stop finance close reports and production KPIs the business runs every morning. As a chief IT architect, my mandate is **parallel operation** until consumer migration is proven.

<figure class="essay-figure essay-diagram">
  <a class="essay-diagram-link" href="/assets/images/essays/brownfield-lakehouse-manufacturing/diagram-2.png"><picture><source media="(max-width: 700px)" srcset="/assets/images/essays/brownfield-lakehouse-manufacturing/diagram-2-mobile.png" width="346" height="611"><img src="/assets/images/essays/brownfield-lakehouse-manufacturing/diagram-2.png" alt="Brownfield reality: three consumer paths run in parallel during incubation" width="784" height="512" style="--w:784px" decoding="async"></picture></a>
  <figcaption>Brownfield reality: three consumer paths run in parallel during incubation <a class="essay-diagram-open" href="/assets/images/essays/brownfield-lakehouse-manufacturing/diagram-2.png">Open full-size diagram</a></figcaption>
</figure>

## Two lakehouse formats and three consumption paths

Brownfield hybrid architecture is messier than a single-format diagram suggests:

We keep a small set of frequently read data in a local relational database for existing reports. Very large warehouse and finance tables stay in the lake, where analytical queries are a better fit. Which path a report uses depends on how fresh its data needs to be.

Warm and cold report tiers may later route through a cloud SQL endpoint instead of the local relational store, another branch in the consumer map, governed by freshness requirements rather than technology fashion.

<div class="essay-table-scroll" markdown="1">

<p class="essay-block-title">BROWNFIELD CONSTRAINTS</p>

| | | |
|---|---|---|
| **DAILY LOAD** | Most operational tables | Still the main source of data |
| **LOAD WINDOW** | Several hours overnight | Cannot suspend during incubation |
| **WAREHOUSE AND FINANCE** | Very large facts | Drive redo and cost |
| **ON-PREM FORMAT** | Open tables plus CDC | Incubating alongside legacy |
| **CLOUD FORMAT** | Cloud lake tables | Existing cloud analytics consumers |
| **EXISTING REPORTING** | Local relational serving | Continues on the old load until users migrate |
| **LOCAL HOT TIER** | Selected tables only | Very large facts stay in the lake |

</div>
## Incubation mechanics

For large tables, we load an initial copy in one batch and record a consistent starting point. Change capture then applies everything that happened after that point. Supplemental logging rollout requires DBA windows. Moving large batches between environments also depends on the capacity and availability of the connection between them, so that connection needs its own failure plan. Every heavy hitter table needs its own ingest strategy (hash partitioning, date-range extraction, or CDC), because a full-table scan on billions of rows is last resort, not policy.

Consumers read from a common set of views, so they do not need to know whether a row arrived through change capture, an API, or last night's load. Maintaining that layer takes work, but it lets report owners migrate gradually.

During the pilot, several processes ran side by side. The overnight load continued to serve existing reports, while change capture supplied a smaller set of tables. We left the overnight load running until the people using those reports had moved to the new data.

## Architecture as stewardship

Greenfield projects choose platforms. Brownfield manufacturing IT **inherits** them, then must tier consumers, document decisions in ADRs, and phase migration without halting the plant. The catalog decision from the first essay is what eventually binds these parallel paths under one governance model. Getting there requires a programme.

## Continue the series

Next: why building current state is expensive, and why the cloud should read data that has already been prepared.

<div class="essay-series-card" markdown="1">
<p class="essay-series-eyebrow">PART 3 · SILVER</p>
<p class="essay-series-title"><a href="/writing/2026/why-silver-is-hard/">Why Nobody Tells You the Hard Part: CDC Lakes, Silver Layers, and the Azure Bridge</a></p>
<p>Bronze is easy. Silver MERGE is the bill for current state, and Azure should consume it, not rebuild it.</p>
<p><a href="/writing/2026/why-silver-is-hard/">Read essay</a></p>
</div>

Next: [The Data Platform Starts Before the Database](/writing/2026/data-platform-starts-before-the-database/), on designing a data foundation for disconnected devices and independent applications.
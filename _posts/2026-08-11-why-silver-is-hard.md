---
title: "Why Nobody Tells You the Hard Part: CDC Lakes, Silver Layers, and the Azure Bridge"
date: 2026-08-11
topic: systems-and-architecture
format: Essay
description: "We thought the hard part was getting CDC into the lake. The hard part turned out to be silver materialization, delay after T0, and what Azure should actually consume."
summary: "We thought the hard part was getting CDC into the lake. The hard part turned out to be silver materialization, delay after T0, and what Azure should actually consume."
kicker: "Hybrid lakehouse series, part 3 of 3"
hero: essays/why-silver-is-hard/hero
cover: essays/why-silver-is-hard/cover
cover_alt: "Small cream tiles flow into a dense green middle band and continue as an orderly cream table, with a thin amber line underneath."
card: essays/why-silver-is-hard/card
og_image: essays/why-silver-is-hard/og
tags: [lakehouse, cdc, iceberg, databricks, silver-layer]
published: true
originally_published: "Originally published on windyfarm.pl on 11 August 2026."
series:
  name: "Hybrid lakehouse architecture for manufacturing"
  part: 3
  total: 3
---

We thought the hard part was getting CDC into the lake.

It wasn't.

Changes from the ERP were arriving in the event stream, and the raw layer of the local lake was catching up almost immediately. The pipeline was alive, the events were there, and the lake was doing exactly what we expected it to do.

And yet people were still waiting for the table.

This is the third essay in a series on hybrid lakehouse architecture for manufacturing. The first was about [the catalog decision](/writing/2026/iceberg-catalog-architecture-decision/). The second was about [what happens when you have to build a lakehouse around a brownfield estate that cannot simply be switched off](/writing/2026/brownfield-lakehouse-manufacturing/).

This one sits between those two: current state, silver materialization, different freshness requirements, and the slightly uncomfortable question of what Azure should actually consume.

## The setup

Manufacturing environments are often awkward enough to expose the gaps between architecture diagrams and production.

We capture changes from our ERP database and send them through an event stream into a local lake. Raw changes are stored first, scheduled jobs build the current state, and reporting tables use that state. Some reports read the data locally, while cloud analytics reads the prepared current state.

We had three paths. The first wrote changes directly to a local reporting database. The second built current state in the local lake. The third gave cloud analytics access to that prepared state. An earlier design document used the name of the third path for something different, so we had to be careful with shorthand in meetings.

The distinction matters because these tracks do not pay the same price for freshness.

## Bronze was never the problem

The public version of this architecture is wonderfully simple:

> CDC into Kafka → land it in the lake → expose it to Databricks → build dashboards.

And, to be fair, a lot of that works.

Debezium + Kafka is a good change log. Lakehouse medallion language is useful. Auto Loader and AUTO CDC make state management easier if Databricks owns the state. Iceberg keeps getting better at MERGE and DELETE. Catalog federation and sharing mechanisms keep improving.

None of that changes the uncomfortable bit.

Bronze is a log. It tells you what changed. It does not tell you what the current ERP row looks like.

That sounds obvious. It becomes considerably less obvious when someone looks at a bronze table that is effectively caught up and asks:

> Why isn't the report fresh?

Because the report is not reading the log. It is reading state, and state has to be materialized somewhere.

## Then we started trying to make Azure simple

The first idea was obvious:

> Let's just read Iceberg from Databricks.

Protocol support exists. Turning that into a routine integration took more work than the diagram suggested.

The file format was readable, but the cloud still needed permission to read the local storage. We also considered copying the lake files to cloud storage. That would have given us another copy to maintain, and it still meant moving many small files between environments.

So:

> Fine. Let's copy the lake to cloud storage.

That solves a different problem.

Then:

> Let's just read Kafka in Databricks and rebuild it with Auto Loader / AUTO CDC.

That works. It also creates a second silver fleet.

Kafka is transport. Making Azure another owner of current state is a product decision, not a shortcut.

Then we tried something much less ambitious:

> What about Trino JDBC from a Databricks notebook?

We then tried querying the local data through the existing query engine. A count on a table with several million rows returned in a few seconds. It was useful as an interim solution, but the cloud catalog still had no table of its own.

And somewhere along the way the Azure question became almost secondary:

> OK, forget Azure for a moment. Why is silver still slow?

This is where engine tourism begins.

## The expensive middle

Our pilot job rebuilt current state once an hour and usually ran for about half an hour. That number sounds terrible until you look at what it actually means.

For many tables, a change reached the current state within a few minutes, though some took longer. Those are different metrics. A long-running job does not mean every row is equally stale.

The important question is not:

> How long did the silver job run?

It is:

> How long after T0 did this particular change become visible in current state?

That distinction matters because a quiet table can look stale forever if you measure freshness by the timestamp of its last change. So we started measuring propagation rather than wall-clock age.

### What the pilot showed

<div class="essay-table-scroll" markdown="1">

<p class="essay-block-title">PILOT SNAPSHOT (ROUNDED)</p>

| | |
|---|---|
| **Event stream to bronze** | Delay after T0 ~ 0 |
| **Silver MERGE fleet** | ~30 min wall-clock (hourly schedule) |
| **Bronze to silver** | Minutes for many tables |
| **Fast local path vs silver** | Fast path often ~10 min ahead |
| **Busy tables sharing one job** | Can fall behind by 1-3 hours |
| **Dedicated job for one hot table** | ~3-4 min bronze to silver |

</div>
One frequently updated inventory table was given its own run, and changes to it started appearing in the current state within a few minutes.

That was a useful result. We stopped treating every table as if it deserved the same SLA. The silver problem was starting to look less like a SQL problem and more like an operations problem: how do you keep a batch state factory honest when hundreds of tables are sharing it?

## Why Track A is faster

There is a simple mechanical difference between the two paths.

<figure class="essay-figure essay-ascii essay-ascii--fit" markdown="1">
{% raw %}
```text
Fast path:  change event -> write current row to reporting database
              (at ingest)

Lake path:  change event -> append to raw storage
                              (bronze)

                         ...wait for cron...

                         -> scheduled MERGE
                              (silver)
```
{% endraw %}
<figcaption>Fast path builds current state at ingest; the lake path builds it later</figcaption>
</figure>

The fast path builds current state at ingest. The lake path records the event at ingest and builds current state later.

People sometimes describe this as:

> PostgreSQL is faster than Iceberg.

That is the wrong framing. The difference is when we choose to pay for state.

With the fast path, one change becomes one upsert by primary key. With the lake path, a bronze window becomes a MERGE over many keys. The fast path has a continuously running JDBC sink. The lake path has a Spark job that has to start, scan, merge, commit, and then do it again.

The model is actually the same.

Fast-path tables are current-state heaps, roughly SCD1 plus soft-delete: INSERT/UPDATE upsert by PK; a DELETE in the source leaves the row with `__deleted = true`; history remains in the event stream and raw storage.

SCD1 is not why this is faster. SCD1 is why continuous upsert is a sane model here.

Could the lake path do the same? Conceptually, yes. Our current-state tables could have served the same reads. The connector we used could not write current state in the way we needed, so downstream dedup stayed mandatory.

That leaves a few possible paths:

<div class="essay-table-scroll" markdown="1">

<p class="essay-block-title">PATHS TOWARD FAST-PATH FRESHNESS</p>

| | |
|---|---|
| **A: TODAY** | Append bronze + batch silver MERGE |
| **B** | Continuous micro-batch MERGE |
| **C** | Flink / Paimon upsert tables |
| **D** | True Iceberg Connect upsert + deletion vectors |
| **E: RECOMMENDED** | Near-RT on fast path; lake as log + batch |

</div>
The last one is less exciting than introducing another engine. It is also much easier to operate.

## Silver is a cost map

Once you look at the architecture this way, the layers stop being fashionable names and become a map of where state is paid for.

<div class="essay-table-scroll" markdown="1">

<p class="essay-block-title">LAYER JOBS</p>

| | |
|---|---|
| **BRONZE** | Durable change log |
| **SILVER** | Materialized current state |
| **GOLD** | Joins, marts, report shapes |
| **FAST PATH** | Low-latency SCD1 mirrors |
| **CLOUD PATH** | Consumer of already-materialized state |

</div>
You cannot honestly claim to materialize useful gold views straight from an event stream without holding the necessary dimension state somewhere. You need the initial load. You need continuous upsert or MERGE. Or you accept wrong answers for quiet keys forever.

Streaming joins without hydrated state are a demo. ERP reporting is not a demo.

That was another useful realization: there is no engine that magically removes the bill for current state. It can move the bill, make it cheaper or make it easier to operate, but it cannot make the bill disappear.

## Engine tourism

We did what most architecture teams eventually do: we looked at engines.

Earlier this year we compared several analytical engines. One looked best on paper, but we chose not to introduce another platform. We reviewed that decision later and reached the same conclusion. Checking whether a service could see the catalog was not enough. We also had to check that the chosen integration could read the data itself.

<div class="essay-table-scroll" markdown="1">

<p class="essay-block-title">ENGINE FIT FOR MUTABLE ERP CDC</p>

| | | |
|---|---|---|
| **STARROCKS** | Strong classical fit | Rejected: ops + new platform |
| **APACHE DORIS** | Similar class | No decisive win |
| **CLICKHOUSE** | Weak default for entities | ReplacingMergeTree + FINAL pain |
| **APACHE PINOT** | Upsert exists | PK metadata OOM risk at scale |
| **APACHE DRUID** | Wrong use case | Time-series rollup ≠ PK mirror |
| **PAIMON + FLINK** | Better write physics | Deliberate platform change |
| **RISINGWAVE / MATERIALIZE** | Closest to gold-from-stream | State still in the engine |
| **DATABRICKS AUTO CDC** | Better DX for Delta MERGE | Does not skip hydrate |

</div>
Asking which OLAP engine removes silver is a little like asking which database removes indexes. You can move the index. You cannot abolish the need for one if you need to query current state.

So engine tourism was useful. It showed us that the problem was not waiting for the right logo.

## And then there is the cloud consumer path

Databricks is still a real requirement. The simplest-looking path is often harder to operate than it looks.

The cloud could discover the local tables, but getting access to the files was a separate problem. Reading many small files across the connection between the two environments was also slow, and we preferred to keep preparing current state in one place.

Compaction is mandatory for cloud file I/O, but it is not free of risk. During the pilot, a compaction job rewrote one current-state table and left a corrupted primary-key column. The reporting tables built from it failed. We checked the columns after compaction from then on and reverted the change automatically if the check failed.

After compaction, check the primary key and a few other columns before downstream jobs use the new files.

Some reports needed updates within a few minutes, and those reads ran on a separate local path. For the cloud, we preferred to expose only the data needed through the existing query layer, without adding direct connections to the reporting database.

Reading through a local query engine worked well enough for an interim solution. Copying the prepared current state to cloud storage remained our fallback. We postponed other sharing options because storage credentials and data access rules were not yet ready.

For now, we kept reading current state through the existing query layer. We would copy prepared data to the cloud if that stopped being sufficient. Rebuilding current state in the cloud stayed a small experiment.

The important part is what we do **not** want to do:

> Do not make Azure rebuild silver just because it is easier to connect to Kafka than to the existing state.

That would turn one state owner into two. We would have escaped the problem by duplicating it.

## The useful automation was not another engine

At some point we built a small lineage-lag probe because we needed to see what was actually happening.

<figure class="essay-figure essay-terminal" markdown="1">
<figcaption class="essay-terminal-title">Example monitoring output (illustrative data)</figcaption>
{% raw %}
```text
$ lineage_lag --view=propagation --sample latest

table          local fast path   current state
orders         1 min             4 min
inventory      1 min             3 min
cost data      9 min             about 2 hours

$ echo "job wall != row staleness"

job wall != row staleness

[OK] report delay after T0 (not wall age on quiet keys)
[WARN] hot tables in shared silver job skew p50; split before buying another engine
```
{% endraw %}
</figure>

This turned out to be more useful than another architecture slide. We could see which tables were actually hurting; when a table was delayed because of its own workload and when it was simply waiting behind everything else; and the difference between a slow state factory and a stale row.

Silver fails as an operations problem long before it fails as a SQL problem.

## So what do we actually do?

We stop looking for one silver SLA. The estate has different requirements: some tables need a few minutes; some are perfectly fine with an hourly refresh; some are rarely queried; some consumers do not need current state at all. Azure does not need to own the state just because it happens to be the next place where someone wants to query it.

The resulting matrix is deliberately boring:

<div class="essay-table-scroll" markdown="1">

<p class="essay-block-title">SLA to TRACK MATRIX</p>

| | | |
|---|---|---|
| **Under ~15 min** | Fast path | JDBC to reporting DB. Continuous SCD1 upsert |
| **~15-60 min** | Lake path | Silver on a schedule. Batch MERGE to gold |
| **Overnight / rare** | Occasional silver job | Periodic extract |
| **Event-level** | Bronze / stream / log queries | No current-state materialization |
| **Cloud analytics** | Consumer path | Read prepared current state (query layer or copy) |

</div>
Run the fast path and the lake path in parallel on purpose. Accept that the lake has a silver plus cron SLA. Keep near-RT where it actually matters. Split hot tables out of the shared silver job. Measure wall-clock time and delay-after-T0 before and after. Advance the cloud consumer path independently: there is no reason to wait for silver to become perfect before proving whether a query bridge or a cloud copy is the right fit.

Build the SLA to track matrix for five or ten pilot tables. Assign each one to a lane. Change one operations decision. Measure the wall-clock delta.

That is progress. Engine tourism is not.

## The questions I would ask before buying anything else

- Have we separated event landing from current-state materialization in stakeholder language?
- Do we report delay after T0 rather than the wall age of quiet tables?
- Do we know the silver job wall and per-table propagation delay as two different numbers?
- Is near-RT an explicit track, or are we hoping batch MERGE becomes magic?
- If Azure is the goal, are we asking Databricks to consume silver or rebuild it?
- Have we tested how long reading the actual files takes, rather than only checking the catalog?
- Did the "upsert" flag we flipped actually write equality deletes / deletion vectors?
- Is the proposed OLAP engine solving entity mirrors or event aggregates?
- Are we about to add a platform we cannot operate at 3 a.m.?
- Can we name the one table we will split from the shared silver job this month?
- If the cloud must see near-RT reporting state, are we federating through the query layer instead of opening extra network paths?
- After compaction, did we probe PK columns end-to-end, or only celebrate file-count reduction?

## The part nobody tells you

The silver layer is not a failure of Iceberg, Spark, or Databricks, nor of the team building the platform. It is the bill for current state.

Bronze is a log. Gold is a join over state. Azure is a geography problem wrapped around a governance problem. Near-real-time is an upsert rhythm, not a lake format.

Partition the estate by SLA. Materialize state where the SLA demands it. Share silver; don't rebuild it. Measure delay after T0. Compact carefully before you hand files to a remote consumer, and probe the output after compaction.

That is the article we wished we had found before the frustration peaked. It still ends with work: matrices, crons, sharing proofs, Trino notebooks.

*Updated 2026-08-11 with notes on cloud access and compaction from a pilot.*

## In this series

Hybrid lakehouse essays: [catalog](/writing/2026/iceberg-catalog-architecture-decision/), [brownfield reality](/writing/2026/brownfield-lakehouse-manufacturing/), then the silver bill.

<div class="essay-series-card" markdown="1">
<p class="essay-series-eyebrow">PART 1 · CATALOG</p>
<p class="essay-series-title"><a href="/writing/2026/iceberg-catalog-architecture-decision/">Iceberg Won. Your Catalog Choice Is Now the Real Architecture Decision</a></p>
<p>Open table formats made multi-engine lakehouses possible. In manufacturing IT, the catalog, not the format, defines governance, hybrid SLA, and whether production planning can survive without a single cloud path.</p>
<p><a href="/writing/2026/iceberg-catalog-architecture-decision/">Read essay</a></p>
</div>

<div class="essay-series-card" markdown="1">
<p class="essay-series-eyebrow">PART 2 · BROWNFIELD</p>
<p class="essay-series-title"><a href="/writing/2026/brownfield-lakehouse-manufacturing/">Brownfield Lakehouse: When You Cannot Turn Off the Nightly Batch</a></p>
<p>Most operational tables still load overnight while change capture runs as a pilot. The warehouse and finance tables are too large for full scans, so the old and new paths run side by side.</p>
<p><a href="/writing/2026/brownfield-lakehouse-manufacturing/">Read essay</a></p>
</div>

Next: [The Data Platform Starts Before the Database](/writing/2026/data-platform-starts-before-the-database/), on designing a data foundation for disconnected devices and independent applications.
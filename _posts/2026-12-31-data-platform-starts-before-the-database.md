---
title: "The Data Platform Starts Before the Database"
date: 2026-12-31
topic: systems-and-architecture
format: Essay
description: "Designing a data foundation for offline-first mobile apps and field devices: store-and-forward sync, data provenance and verifiable integrity."
summary: "Designing a common data foundation for mobile applications, field systems and disconnected environments."
kicker: Portable data infrastructure
hero: essays/data-platform-starts-before-the-database/hero
cover: essays/data-platform-starts-before-the-database/cover
cover_alt: "Cream and green geometric blocks connect across a warm amber field, with the essay title in neutral type."
card: essays/data-platform-starts-before-the-database/card
og_image: essays/data-platform-starts-before-the-database/og
tags: [offline-first, data-platform, sync, provenance]
published: true
---

## It started with a data lake

I initially approached this work as a private data lake project. The idea was to create a place where information from different applications could be stored, organized and made available for further processing.

This project is separate from the lakehouse work in manufacturing that I described in [earlier essays](/writing/2026/brownfield-lakehouse-manufacturing/). I started it on my own initiative, and it is still at a very early stage. Some of the experience from that work carries over, but the goals and constraints here are different.

We already had applications producing documents, structured records, images and other types of data. Each application had its own storage mechanisms, its own assumptions about data ownership and its own limitations when information needed to move elsewhere.

The more I looked at the problem, the less convinced I became that storage was the most important part of it.

These environments do not share the same assumptions about connectivity, availability, data structures or processing capabilities. A mobile device may need to collect information and remain useful for hours or days without a reliable connection. A drone or another field system may produce large amounts of imagery, telemetry and location data that cannot be transferred immediately. A business application may work with structured records originating from several independent systems, each with its own identifiers and update mechanisms.

Different as they are, they lead to surprisingly similar questions.

Where does the original information live? Can its integrity be verified? Can another application use it without depending on the internal implementation of the original application? What happens when two devices change information independently? Can we reconstruct the provenance of a particular piece of information and what happened to it?

At that point, the original data lake idea started to look too narrow, and the subject was becoming a much broader problem of designing portable data infrastructure.

## Different data needs different representations

I wanted to avoid the assumption that all information should eventually fit into one database or one universal data model.

A PDF document is not a financial transaction. A photograph is not a telemetry stream. A geographic observation is not an ordinary database record. A collection of measurements may be better represented as a time series or an analytical dataset than as thousands of individual objects.

The infrastructure needs to accommodate these differences without requiring every application to understand every possible data format. I see this as a separation between the representation of information and the meaning assigned to it by an application.

The same underlying information may have several useful representations. An original document can be accompanied by extracted text, structured metadata and an interpretation produced by an automated process. A photograph can have a thumbnail, geographic information, detected objects and a description. These representations are related, but each keeps its own role, and one should not quietly stand in for another.

I would like to preserve the original material as an independent source and treat normalization, extraction and enrichment as separate operations. Each derived result should retain a reference to the exact source revision from which it was produced.

When data comes from multiple sources, a location estimate, an OCR confidence value and a source reliability assessment may all describe some form of uncertainty, but they do not measure the same thing. Converting them into one generic confidence score would hide information rather than make it more useful.

The same applies to time. The moment an observation was made, the moment it was recorded, the moment it reached another device and the moment it was processed are different events. In disconnected environments, the differences can be significant, and a useful data foundation needs to preserve these distinctions.

## Data provenance: context is as important as content

Storing a collection of files and records is relatively straightforward. Understanding how they relate to each other is much harder.

Imagine a system collecting information about a particular place, asset or device. There may be photographs, measurements, sensor observations, maintenance records, documents and events originating from several independent applications. Some information may describe the same physical object using different identifiers. Some observations may contradict each other. Others may be incomplete or uncertain.

A shared infrastructure should make these relationships discoverable without forcing all applications to adopt the same internal business model. I am exploring a small set of common concepts that could help describe this information: entities, observations, events, objects, datasets, relationships, locations and time. The goal is to provide enough common context to connect information that would otherwise remain isolated inside individual applications, without introducing another universal ontology.

Identity resolution deserves particular attention. Two records may refer to the same person, device or physical asset, and they may still be better kept apart for a while. A match can be uncertain, and a wrong decision can affect many subsequent interpretations. I would rather retain the original identities, record the evidence for a proposed relationship and make that relationship reversible than silently combine two histories. This matters whenever data from mobile devices, business applications, sensors and other field systems needs to be considered together.

## A device does not have to be a server

Participating devices will have very different capabilities. A phone, an older laptop, a small NAS, a modern workstation and a remote server should not be expected to run identical software or provide identical services. A small device may only need to capture information, store it reliably, maintain basic metadata and verify integrity. A more capable node may provide indexing, search, analytical processing or more advanced data services.

Some nodes may primarily collect data. Others may store it, relay it, process it or provide access to other applications. These roles do not necessarily require separate machines or permanently running services.

I am interested in describing nodes through their actual capabilities rather than their product categories. Available memory, storage, CPU, connectivity, supported data formats and software compatibility are more useful indicators than simply calling something a server or a client.

This also changes how I think about legacy hardware. An older computer or a small home server may be a poor fit for analytics or AI and still provide valuable storage, verification, import and export capabilities. There is no reason to make a modern server a prerequisite for preserving and accessing data. The minimum useful configuration matters just as much as the high-performance configuration.

## Offline-first: when synchronization stops being copying

Offline-first design is often presented as a way to keep an application responsive when the network is unavailable. That is part of the problem, and the implications go much further.

When devices can remain disconnected for extended periods, synchronization is no longer simply a matter of copying the latest state from one server to another. A device may collect information, modify local records and produce new versions while another device is doing exactly the same thing. Neither knows about the other's changes until they meet again. The system must be able to explain what happened during that period.

It also needs to distinguish different kinds of information exchange. Immutable content can often be transferred and verified using its identity and integrity information. Metadata and relationships may require revision history and explicit conflict handling. Application-specific records may need entirely different rules for reconciliation.

Backup introduces another responsibility. It protects against loss, while replication copies the current state, including mistakes. A replicated deletion can be just as dangerous as a replicated update if there is no recovery policy.

I am particularly interested in store-and-forward communication patterns. Data should be able to wait safely on a device until an appropriate transfer opportunity appears. That opportunity could be a local network connection, a direct peer connection, a home node, an external relay or even removable storage. A permanent central coordinator should not be a fundamental requirement for every operation.

## Store-and-forward: sending data is not storing it

In a conventional application, it is easy to treat a successful HTTP response as evidence that an operation has completed. In a distributed environment, that assumption is dangerous. Consider a device sending a file to another node. The transfer may complete, but the destination still needs to verify the content, check authorization and commit the information to durable storage. A relay may accept responsibility for forwarding the data without being its final destination. These are separate stages, and the system should be able to represent them explicitly.

A useful exchange model needs to distinguish a locally queued operation, an attempted transfer, transport acceptance, destination receipt, integrity verification, authorization, durable commitment and acceptance for further forwarding.

The practical consequences are significant. They affect what an application can safely tell its user. They also determine when a local copy can be removed, when a transfer can be considered complete and how interrupted operations should resume. I would rather have an explicit unknown or incomplete state than report success based on an acknowledgement that proves much less than the application assumes.

## Applications should not have to share their internal models

A common data infrastructure creates another risk. It is tempting to introduce shared domain models so that every application can use exactly the same definitions of documents, transactions, locations or devices. Sometimes that is useful. Making it mandatory, however, can create dependencies that become increasingly expensive to maintain.

The applications should own their domain logic. The common infrastructure should provide stable ways to identify, store, describe, verify and exchange data.

This distinction also matters when considering how people and external applications access stored information. Some consumers will use native APIs. Others will need command-line tools or a language-neutral service interface. Ordinary file access through Finder, Files or Android document providers may be important as well.

These access methods should not become independent storage systems with their own competing ideas of document identity and version history. A mounted network directory can be useful for interoperability, but it should not automatically become the authority for deciding which revision is current.

If two devices edit the same document while disconnected, both versions should remain identifiable. A later synchronization must not silently overwrite one with the other. The application should decide how a conflict is resolved, using the meaning of the underlying data rather than relying on a global last-write-wins rule.

## Processing should not become a prerequisite for preserving data

There are obvious opportunities for full-text search, geospatial processing, image analysis, OCR, semantic search and AI-assisted access to information. These capabilities have very different resource requirements, though. A small field device may only have enough resources to collect and preserve source material. A workstation or a more capable server can process it later.

That suggests keeping durable acquisition separate from expensive processing. The platform should remain useful even when there is no GPU, no AI model, no cloud service and no permanent internet connection.

When processing is available, the results should become additional information linked to the original material. An AI-generated description, a detected object or an automatically extracted transaction should never silently replace the source. It should be possible to identify the input, the processing method, the model version and the verification status of the result.

This is especially important when data from different sources is combined to produce a broader interpretation. The distinction between an observation, an imported claim, a user-confirmed fact and a machine-generated inference needs to remain visible.

## Security is more than encryption

Portability and independent operation also raise difficult security questions. A system with several devices, optional servers and intermittent connectivity cannot assume that one central service is always available to authenticate every operation. Nodes need their own identities and credentials. Access rights need to be understandable locally. Revocation must eventually reach disconnected devices. Keys need a recovery strategy, and losing a device must not automatically mean losing the only ability to access archived information.

Integrity and authenticity also need to be treated separately. A content hash can help determine whether bytes have changed. It does not prove who created them or whether the original information was accurate. Those are different questions and require different evidence.

These issues need attention from the beginning of the project, because they influence data identity, replication, storage, sharing and recovery.

## An architecture that is still taking shape

There is no finished product behind this work yet, and I have not selected a universal database, programming language, replication protocol or deployment topology. The architecture is still being explored, and some of the most important questions concern boundaries and responsibilities rather than individual technologies.

I also do not want to turn existing applications into mandatory modules of a new platform. They have their own purposes, histories and roadmaps. They may eventually provide useful examples of how a shared data foundation can be consumed, but they should remain independent.

Mobile applications, business systems, personal archives, property and environmental monitoring, geospatial information and civilian drone or robotic systems all present different challenges. They are useful design cases, and none of them is a promise that one implementation will support everything.

For now, the most valuable part of the work is the attempt to identify what should remain consistent across these environments. Data should remain accessible even when an application changes. Its origin should remain understandable after processing. Its integrity should be independently verifiable. Disconnected devices should be able to exchange information without assuming that every operation succeeds immediately. More capable infrastructure should add useful capabilities without making less capable devices dependent on it. These are the properties I would like to preserve before committing to any particular implementation.

The original question was how to build a private data lake. The question I am working on now is broader: how do we design a data foundation that allows independent systems to work with information without losing control over its meaning, history and integrity?

## What comes next

This text is the starting point for a series of notes on Bala Research about this work. As the design develops, I plan to write about individual parts of it in more detail: how nodes with different capabilities can share data, how information moves between devices that are often disconnected, what an acknowledgement should actually confirm, and how origin and integrity can stay verifiable along the way. The project does not have a name yet, and for now I will describe it simply as a portable data platform.
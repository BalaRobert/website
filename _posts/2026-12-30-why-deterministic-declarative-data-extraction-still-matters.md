---
title: "Why Deterministic, Declarative Data Extraction Still Matters"
date: 2026-12-30
updated:
topic: data-and-automation
format: Essay
description: "Language models make it easy to extract data from unfamiliar pages. For recurring jobs, I still want explicit rules I can read, test and rerun."
summary: "Language models make it easy to extract data from unfamiliar pages. For jobs that run again and again, I still want explicit rules that I can read, test and rerun."
kicker: Rules over guesswork
hero: hero
cover: article-cover
cover_alt: Scattered paper pieces pass through three amber frames and become an orderly table.
pull_quote: A visible error would have been annoying. A silent change is worse, because incorrect data can look just like correct data.
tags: [webharvest]
hypothetical: true
published: true
essay_sections:
  - id: what-repeatable-pipelines-give-us
    title: What repeatable pipelines give us
    summary: Given the same saved input and the same rules, the engine produces the same output.
    image: repeatable
  - id: where-fixed-rules-struggle
    title: Where fixed rules struggle
    summary: Writing selectors takes time, a redesigned page can break them, and some information is simply written as prose.
    image: struggle
  - id: a-hybrid-approach
    title: A hybrid approach
    summary: My working hypothesis is that a language model could also help maintain the extraction rules themselves.
    image: hybrid
---

Consider a hypothetical scenario. Every week, a job collects public data from the same set of pages, such as a list of municipal projects with their names, locations and status. One week, one of the sites changes its layout. The job still finishes, and the table still fills up, but the status column now contains text from a neighbouring element. Nobody notices until someone makes a decision based on it.

A visible error would have been annoying. A silent change is worse, because incorrect data can look just like correct data.

Language models have made extracting information from an unfamiliar page much easier, and I find that genuinely useful. Still, when the same job runs every week, I want extraction rules that are explicit, repeatable and testable.

## Describing what to extract

My main point of reference is [WebHarvest](https://webharvest.org), an open-source Java framework for web scraping and data extraction. Vladimir Nikic started it in 2006. I first contributed to it in 2012 and now lead its renewed development.

WebHarvest uses a declarative approach. In an XML configuration, you describe which pages to fetch, which parts to select and how to transform the selected content. The engine takes care of executing those steps. A configuration can fetch a page over HTTP, turn its HTML into XML, select elements with XPath and transform the result with XSLT. The same configuration can run from the command line, inside a Java application, or interactively in the Web IDE while you are working on it. The details are in the [WebHarvest architecture documentation](https://webharvest.org/documentation/architecture.html).

The idea is not specific to WebHarvest. What matters is that another person can open the definition and understand what the pipeline is supposed to do.

## What repeatable pipelines give us

The web itself changes, so downloading the same page twice may not return the same content. By deterministic extraction, I mean something narrower: given the same saved input and the same rules, the engine produces the same output. That property makes several other things easier.

- **Reproducibility.** If you keep a copy of the input, you can rerun an earlier extraction and compare the results. This helps distinguish a change on the website from a change in your own processing.
- **Version control and review.** An extraction definition stored as text can live in Git. A reviewer can see that a selector changed and ask why.
- **Testing.** You can save representative pages and check that the pipeline extracts the expected fields from them, without relying on the live website.
- **Clear failures.** If a required field is missing or has the wrong type, the pipeline can stop or mark the record as invalid. These checks have to be written explicitly; repeatability alone does not make the rules correct.

These benefits matter more as a pipeline ages and passes to someone else to maintain. WebHarvest itself went quiet for years before development picked up again. A configuration written down in a readable form gives the next person something concrete to start from.

## Where fixed rules struggle

Explicit rules also have costs. Writing selectors takes time, a redesigned page can break them, and some information is simply written as prose.

In the hypothetical scenario above, a municipal project might be described in a paragraph: the work started in spring, but one part was delayed. A selector can retrieve that paragraph. Turning it into a structured status is much harder to express as a fixed rule.

This is where language models help. They can interpret varied layouts and unstructured text, and they can give you a first result from a new source quickly. The trade-off is that their output can vary between runs or model versions, and a plausible answer is not always a correct one.

## A hybrid approach

When recurring extraction is combined with AI, I think a deterministic layer is useful for keeping the input and processing predictable. My working hypothesis is that a language model could also help maintain the extraction rules themselves.

One possible flow, in pseudocode rather than WebHarvest syntax:

```text
new or changed page
    -> language model proposes extraction rules
    -> tests run the proposed rules on saved pages
    -> a person reviews the change
    -> engine runs the approved rules
    -> approved rules check and store the output
```

In the first step, the model could suggest rules for a new source. Later, when checks show that a page has changed, it could propose a repair. Either way, its output would be a readable definition, not values that go straight into the database.

The second step would run that definition against saved examples, including pages from before the change. If a repaired rule fixes today's page but breaks data that previously worked, the tests should reveal it.

The third step is approval. I would have a person review the proposed change together with the test results, as with any other change to the configuration. Passing tests help, but they don't prove that the extracted data are right. Each stored record should also identify which version of the rules produced it.

Some tasks would still use a model during regular execution, particularly interpreting free text. I would keep those steps separate and label their output as model-derived. The deterministic parts of the pipeline could then check the format, reject values outside an allowed range and send uncertain records for review. A check like that cannot prove that an interpretation is right, but it limits how far an error can travel.

## Where WebHarvest fits

The latest published release of WebHarvest is v2.2.0. Development of v2.3 is underway on [GitHub](https://github.com/web-harvest/web-harvest), moving the project to JDK 17+ and introducing a Plugin SPI, an interface for connecting extensions to the core engine.

The current WebHarvest code already includes optional integration modules for databases, FTP, mail, browser automation and archives. The work on the Plugin SPI aims to make the boundary between the core engine and these extensions clearer, so that a plugin can be built independently of the core. My personal hypothesis is that the same boundary could support a connection to a language model. For example, one plugin might pass selected text to a model, while the core engine would remain responsible for running the overall workflow.

I would consider this idea supported if a small prototype showed that independent plugins can exchange clear inputs and outputs without making configurations harder to read, and if tests could verify the whole workflow with saved inputs. I would reconsider it if plugin boundaries added too much complexity, or if maintainers found it easier to connect these tools outside the engine.

## Questions for readers

I'd be interested to hear how you handle this in your own systems:

- Which of your extraction tasks still need exact repeatability, and which can tolerate some variation?
- How do you detect errors, especially the ones that don't stop the job?
- If you use language models for extraction, do they produce the data directly, or do they help you write and maintain rules?

If you have a counterexample, where a less rigid approach worked better for a recurring job, I'd be glad to hear about that too.
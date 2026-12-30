---
layout: page
title: About
description: Robert Bala writes about software architecture, data integration and useful ideas from Kraków and the Polish countryside.
permalink: /about/
page_class: about-page
kicker: About the author
---

I'm Robert Bala. I live between Kraków and the countryside in Poland, and I'm interested in how to build software, how to keep it useful and how to organize the work around it.

In my day job I work on software architecture and on connecting systems so that data can move between them. Before that, I worked as a developer and a consultant. Outside my job, I build my own applications and work on open-source software. I value practical experience. When I consider an idea, I want to know whether it helps with a real task and whether the result will remain understandable to the people who maintain it.

I first contributed to [WebHarvest](https://webharvest.org), an open-source Java framework for web scraping and data extraction, in 2012. I later became its project admin and lead developer, and I'm now leading its renewed development. Vladimir Nikic started WebHarvest in 2006. A project with such a long history reminds me that software can outlive many of the assumptions under which it was first written.

I'm also building the other projects described [here](/projects/): the local-first app for Windy Farm, a family farm in Poland's Pogórze region; FinanceFlow, my private finance app; and Bill Capture, an offline-first archive for receipts and bills on iOS. When I work on the house, the garden, the fields and other parts of the farm, new practical needs come up, and the Windy Farm app grows out of them.

## What I'm curious about

I'm interested in how to make data useful without making systems unnecessarily complicated, and in how applications can keep working when the network is unavailable. I'm also curious about how people can organize their work with AI agents while keeping clear responsibility for decisions. Bala Research is where I put these thoughts in writing, including ideas that are still only sketches.

<p><strong>Bala Research</strong> is where I write about useful solutions, software architecture and the way we organize our work. I care most about whether an idea holds up in practice, so I write about questions as well as conclusions, and some of what you read here will be unfinished.</p>

## A note about what you read here

Everything I write here expresses my personal views and ideas. Early ideas may change, and posts about my projects are not official announcements or product roadmaps. For official information about a project, please go to that project's own website or public repository. If I change my mind or find a significant error, I intend to note it in an update to the original post.

## Contact

If you'd like to discuss something I've written, or tell me about a different approach that worked for you, you can find me here:

- **X:** [x.com/BalaRobert](https://x.com/BalaRobert)
- **GitHub:** [github.com/BalaRobert](https://github.com/BalaRobert)
- **LinkedIn:** [linkedin.com/in/rbala](https://www.linkedin.com/in/rbala)

{% assign contact_email = site.contact_email | default: "" | strip %}{% if contact_email != "" %}
<p><strong>Email:</strong> <a class="contact-email" href="mailto:{{ contact_email | escape }}">{{ contact_email | escape }}</a></p>
{% endif %}
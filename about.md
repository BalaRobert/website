---
layout: page
title: About
description: Robert Bala writes about software architecture, data platforms, integration, and engineering decisions.
permalink: /about/
page_class: about-page
kicker: About the author
---

<figure class="about-portrait">
  <img src="{{ '/assets/images/robert-bala-360.jpg' | relative_url }}" alt="Robert Bala" width="360" height="360" decoding="async">
</figure>

I'm Robert Bala. I live between Kraków and the countryside in Poland, and I am interested in how to build software, how to keep it useful, and how to organize the work around it. Part of my life happens on a small [farm](https://www.windyfarm.pl) in the hills, where I handle an axe and a scythe as naturally as a laptop and a dataset. That is where my interest in energy self-sufficiency and a common-sense approach to ecology comes from: solutions that work in practice, cost what they should, and can be repaired by the people who depend on them. I am not afraid of hard work, or of life away from the screen.

Most technical problems become more interesting at the boundaries between layers. Application code, integration flows, data platforms, and the underlying infrastructure shape one another every day. Architecture has little value on paper if the resulting system is painful to provision, fragile to deploy, or hard to understand for the people who have to operate it years later. In practice, this means working with Azure and Databricks environments, Kubernetes clusters, Terraform and Infrastructure as Code, as well as the DevOps and GitOps practices involved in deploying and operating these systems.

In my current role, I set the long-term technical direction for software, integration, data platforms and their underlying infrastructure. I remain directly involved in the engineering work and in the decisions that shape how these systems are deployed and operated. I specialize in hybrid solutions spanning Azure and on-premises infrastructure, and we are currently working on dynamically scaling or migrating services between the two. The questions I keep returning to are practical ones. Who will provision this, and how? What happens on the day a deployment fails? Which decision made today will be expensive to undo in five years? Most of what I write here starts from one of those questions.

My perspective also comes from years spent earlier in software development, leading product and engineering teams, working in technical consulting, and taking business responsibility in a consulting organization. Consulting shaped me the most. As a consulting manager, I was responsible for the business and for a team, and I kept doing advisory work for key clients myself. That work starts with someone else's problem and ends only when the solution holds up in their organization. I still approach challenges the way an independent consultant does, starting from the problem and saying plainly what I see. Those roles left me with a straightforward filter for technology decisions: whether a solution addresses a real problem, whether the engineering trade-offs make sense, and whether the organization can maintain the result over time.

Outside my day job, I continue to write code and build software on my own terms. I lead the renewed development of [WebHarvest](https://webharvest.org/), an open-source Java framework for web scraping and data extraction that I have worked on since 2012. I also build smaller independent applications, including offline-first and local-first tools, which you can see on the [projects page](/projects/). Building software from scratch without a large team around it shows me quickly where the complexity in a design really is.

Bala Research is where I write about these experiences, explore ideas, and share observations from practical work across software, data, infrastructure, and engineering decisions. Some pieces in [Writing](/writing/) are worked-through arguments; others are notes on problems I am still figuring out. In both cases I try to show the reasoning and the trade-offs, so you can judge where they apply to your own situation.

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
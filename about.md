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

I'm Robert Bala. I live between Kraków and the countryside in Poland. Most of my career has been spent building software, leading teams, and making architectural decisions that have to hold up in everyday business.

Bala Research is my personal space for essays and notes on software architecture, systems, data platforms, integration, and engineering decisions. Most of what I write grows out of practical work. When I evaluate an architecture or a new tool, I want to know whether it solves a real business problem and whether the result will stay understandable and maintainable for the people who operate it years later.

Today, I lead enterprise architecture and data integration for a large company. I set the long-term technical direction for company systems, guide decisions on cloud and data platforms, and oversee the integration layer connecting internal systems with external partners. Alongside that leadership work, I stay hands-on with Kubernetes, batch and streaming pipelines, and change data capture.

Earlier in my career, I worked across engineering, product, and consulting leadership. I started out leading the Information Systems department at an independent service center within the Sony and Aiwa authorized service networks, while also working as a programmer and analyst. Later, at hurra.com, I led product and engineering teams building digital products while continuing to write code in Java and Python. Before my current role, I spent nearly five years at OPITZ CONSULTING Polska, moving from Senior Consultant to Consulting Manager, where I combined responsibility for the business with leading a team of consultants and developers on enterprise integration projects.

Outside my day job, I still enjoy building things. I am Project Admin and Lead Developer of [WebHarvest](https://webharvest.org/), an open-source Java framework for web scraping and data extraction that Vladimir Nikic started in 2006. I first contributed in 2012 and am now leading its modernization. I also build my own applications, which you can see on the [projects page](/projects/).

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
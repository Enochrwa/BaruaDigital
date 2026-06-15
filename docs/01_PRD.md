# 1. Product Requirements Document (PRD)

## 1.1 Product name
**BaruaDigital** ("Barua" = "letter" in Kiswahili/Kinyarwanda) — a digital document and
letter generation platform.

## 1.2 Vision

Ordinary citizens, students, job seekers, tenants, and small business owners across
Rwanda (and later, Africa) regularly need professional documents — job applications,
rental agreements, complaint letters, contracts — but lack access to a lawyer,
professional writer, or expensive software.

BaruaDigital lets anyone produce a polished, print-ready document in minutes by
filling out a short, guided form. It is **not** a chatbot or general AI assistant —
it is a structured, template-driven document factory that feels intelligent through
good UX, not through large language models.

## 1.3 Problem statement

- Most people do not know how to structure a formal letter or contract.
- Hiring a professional to draft a document is expensive and slow.
- Free templates online are generic, poorly formatted, not localized, and not
  tailored to Rwandan/East African conventions (addresses, government bodies,
  language register).
- Existing AI tools (ChatGPT, etc.) require internet-heavy LLM calls, cost money at
  scale, and produce inconsistent formatting.

## 1.4 Goals

1. Allow a user to generate a correctly formatted document in under 3 minutes.
2. Cover the 20 most-requested document types at launch (see list below).
3. Run entirely on free-tier infrastructure with near-zero marginal cost per user.
4. Support English, Kinyarwanda, and French from day one; architecture must allow
   adding more languages without code changes to the rendering engine.
5. Build a foundation for a freemium subscription model (5 free docs/month, unlimited
   for premium) without requiring a payment integration in v1.

## 1.5 Non-goals

- This is **not** a general-purpose AI writing assistant.
- No reliance on paid LLM APIs (OpenAI, Claude, Gemini) for core functionality.
- No file storage in S3 or other paid object storage in v1 — documents are stored as
  structured data and rendered on demand, with PDFs generated on the fly (and
  optionally cached) rather than persisted as large binaries by default.

## 1.6 Target users

| Persona | Need |
|---|---|
| University student | Internship/scholarship application, academic appeal |
| Job seeker | Job application letter, CV cover letter, reference request |
| Tenant | Landlord complaint, rental agreement |
| Small business owner | Business registration request, business proposal, contracts |
| Civil servant / citizen | Government request letters, legal notices |
| Community organizations | Sponsorship requests, invitation letters, community documents |

## 1.7 Supported document types (v1 catalogue)

1. Job Application Letter
2. Internship Application Letter
3. Scholarship Request Letter
4. Loan Request Letter
5. Landlord Complaint Letter
6. Employment Contract
7. Rental Agreement
8. Recommendation Letter
9. Business Proposal
10. Government Request Letter
11. Leave Request Letter
12. Reference Letter
13. Resignation Letter
14. Business Registration Request Letter
15. School Transfer Request
16. Academic Appeal Letter
17. Sponsorship Request
18. Invitation Letter
19. Legal Notice
20. Community Organization Document

Each is defined declaratively as a **template** (JSON metadata + placeholder body),
so new document types can be added without touching application code.

## 1.8 Core feature summary

| Feature | Summary |
|---|---|
| Template Engine | Declarative JSON templates with typed fields and `{{placeholder}}` bodies |
| Dynamic Form Builder | Frontend renders forms purely from template metadata — no hardcoded forms |
| PDF Generation | WeasyPrint (HTML/CSS to PDF) with ReportLab fallback for simple layouts |
| Multi-language | `en` / `fr` / `rw` template variants, extensible language table |
| Document History | List, duplicate, edit, delete, re-download generated documents |
| Voice Input | Web Speech API dictation into form fields (no paid service) |
| Smart Template Matching | Rule/keyword-based classifier suggests the right template |
| Premium Model | Quota system (5 docs/month free) + subscription schema, no payment gateway yet |
| Admin Panel | CRUD for templates, translations, analytics on usage and popular documents |

## 1.9 Success metrics (MVP)

- Time-to-first-document under 3 minutes for a new user.
- 20 working templates across all 3 languages (60 template variants).
- 100% of templates render to a print-ready PDF on mobile and desktop.
- Core stack runs entirely within Vercel/Render/Railway/Neon/Supabase free tiers
  for the first cohort of users (target: under 1,000 monthly active users).
- Free quota enforcement (5 docs/month) works without a payment provider.

## 1.10 Constraints

- **Budget**: $0. No paid APIs, no GPU, no paid hosting.
- **Hosting**: Vercel (frontend), Render or Railway (backend), Neon or Supabase
  (PostgreSQL).
- **No LLMs**: Template matching and "intelligence" come from rule-based keyword
  classification, not generative AI.
- **Connectivity**: Designed with Rwandan users in mind; forms should be resilient
  to slow networks and avoid heavy payloads.

## 1.11 Risks and mitigations

| Risk | Mitigation |
|---|---|
| Free-tier services sleep/spin down (Render free web services) | Keep backend stateless and fast to cold-start; document this in the deployment guide; consider a lightweight keep-alive job in post-MVP |
| Free database storage limits (Neon/Supabase) | Store structured data and small metadata only; avoid persisting large PDF binaries by default — regenerate on demand |
| Template quality and localization | Native Kinyarwanda and French review pass before launch; admin panel allows iterative correction |
| Keyword matching accuracy | Maintain a curated keyword/category dictionary per template, versioned in `app/templates/definitions`, easy to extend |

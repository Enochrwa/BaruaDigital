# 10. MVP Scope

## 10.1 In scope for MVP (v1)

- **Authentication**: register, login, JWT + refresh tokens, logout.
- **Template catalogue**: all 20 document types, English content complete;
  Kinyarwanda and French for at least the top 8 highest-demand templates
  (job application, internship application, scholarship request, landlord
  complaint, rental agreement, leave request, recommendation letter, business
  proposal) — remaining 12 templates can ship English-only initially and gain
  translations iteratively (architecture supports this without redeploy).
- **Dynamic form builder**: fully metadata-driven, no hardcoded forms.
- **Document generation**: create, preview, download PDF (WeasyPrint).
- **Document history**: list, view, edit (versioned), duplicate, delete.
- **Quota enforcement**: 5 documents/month for free users, tracked via
  `usage_logs`.
- **Smart template matching**: keyword-based suggestions on the landing page.
- **Voice input**: dictation into text/textarea fields via Web Speech API.
- **Admin panel (basic)**: template CRUD, enable/disable, view popular
  templates and basic usage analytics.
- **Responsive, mobile-first UI** using Shadcn UI + Tailwind.
- **Deployment**: live on Vercel + Render/Railway + Neon, free tier.

## 10.2 Explicitly out of scope for MVP

- Payment integration (subscription schema exists, but plan changes are
  admin-managed, not self-serve checkout).
- Premium PDF branding/themes beyond a clean default template (placeholder in
  schema via `templates.is_premium`, UI gating only).
- Full translation coverage for all 20 templates in `fr`/`rw` (top 8 only,
  see above).
- Email notifications (verification emails, password reset via email) — can be
  stubbed with a console/log-based "verification link" in development;
  real email delivery (e.g., via a free transactional email tier) is post-MVP.
- Offline/PWA support.
- Collaborative/shared documents (multi-user editing of the same document).
- Native mobile apps (the responsive web app covers mobile browsers).

## 10.3 Definition of done (per template)

A template is "MVP-complete" when:

1. JSON definition exists in `app/templates/definitions/` with all fields,
   validation rules, and `keywords` for smart matching.
2. English `body` is written and reviewed.
3. It renders correctly through the appropriate PDF layout
   (`letter`/`contract`/`formal_notice`) on both desktop and mobile preview.
4. It appears in the template catalogue under the correct `category`.
5. At least one integration test exercises "fill form → generate → download
   PDF" for the template.

# 11. Post-MVP Features

Ordered roughly by expected value, not commitment — re-prioritize based on user
feedback after MVP launch.

## 11.1 Payments and self-serve premium

- Integrate a free/low-fee-for-low-volume payment provider suited to Rwanda
  (e.g., mobile money aggregators, or a provider with a generous free
  developer tier). Wire `subscriptions.plan` updates to successful payments.
- Self-serve upgrade/downgrade flow in the UI.

## 11.2 Full localization

- Complete `fr`/`rw` translations for all 20 templates.
- Add additional African languages (Swahili, Luganda, etc.) — purely a data
  addition (`languages` table + `template_translations` rows), no engine
  changes required by design.

## 11.3 Premium PDF branding

- Letterhead/logo upload for organizations (stored as small images in
  PostgreSQL `bytea` or a free object-storage tier if usage grows).
- Multiple PDF themes (color accents, fonts) selectable per document.

## 11.4 Notifications

- Transactional email for verification and password reset (free-tier email
  provider, e.g., a service with a free monthly send allowance).
- In-app notifications for quota resets, new template availability.

## 11.5 Collaboration

- Share a document via a read-only link.
- Organization accounts: multiple users sharing a template library
  (e.g., a small business's HR team generating contracts).

## 11.6 Advanced smart matching

- Expand the keyword/category rule engine with synonym lists and basic
  stemming per language.
- Optional: a small, self-hosted, non-LLM classical ML classifier
  (e.g., TF-IDF + logistic regression) trained on logged
  `(free_text, chosen_template)` pairs from `usage_logs` — still no external
  AI API, runs on CPU.

## 11.7 PWA / offline drafts

- Service worker caching of the template catalogue and form definitions so
  users on unreliable connections can start filling forms offline and sync
  when back online.

## 11.8 Expanded document categories

- Community organization documents (constitutions, meeting minutes,
  resolutions).
- Additional government request templates per district/sector naming
  conventions, contributed via the admin panel.

## 11.9 Analytics and growth

- Cohort/retention dashboards in the admin panel.
- A/B testing for landing page copy and template ordering.

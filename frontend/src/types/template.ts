/**
 * Types mirroring the template metadata returned by
 * `GET /api/v1/templates/{slug}` (see docs/04_API_SPECIFICATION.md).
 *
 * The dynamic form renderer (`src/forms/`) consumes `TemplateField[]` to
 * build forms with no hardcoded, per-document-type components.
 */

export type FieldType =
  | "text"
  | "textarea"
  | "date"
  | "number"
  | "select"
  | "checkbox"
  | "email"
  | "phone";

export interface FieldOption {
  label: string;
  value: string;
}

export interface FieldValidation {
  minLength?: number;
  maxLength?: number;
  pattern?: string;
  min?: number;
  max?: number;
}

export interface TemplateField {
  name: string;
  label: string;
  type: FieldType;
  required: boolean;
  placeholder?: string;
  defaultValue?: string;
  options?: FieldOption[];
  validation?: FieldValidation;
}

export interface TemplateSummary {
  id: string;
  slug: string;
  name: string;
  category: string;
  isPremium: boolean;
}

export interface Template extends TemplateSummary {
  description?: string;
  fields: TemplateField[];
  body: string;
}

export interface TemplateMatchSuggestion {
  slug: string;
  name: string;
  score: number;
}

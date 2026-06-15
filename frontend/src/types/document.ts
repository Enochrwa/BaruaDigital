/**
 * Types mirroring the document resources returned by the
 * `/api/v1/documents` endpoints (see docs/04_API_SPECIFICATION.md).
 */

export type LanguageCode = "en" | "fr" | "rw";

export type DocumentStatus = "draft" | "final";

export interface GeneratedDocument {
  id: string;
  templateId: string;
  language: LanguageCode;
  title: string;
  fieldValues: Record<string, string>;
  renderedBody: string;
  status: DocumentStatus;
  createdAt: string;
  updatedAt: string;
}

export interface DocumentVersion {
  id: string;
  documentId: string;
  versionNumber: number;
  fieldValues: Record<string, string>;
  renderedBody: string;
  createdAt: string;
}

export interface CreateDocumentInput {
  templateId: string;
  language: LanguageCode;
  title: string;
  fieldValues: Record<string, string>;
}

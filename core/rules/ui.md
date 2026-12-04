---
paths:
{{UI_PATHS}}
---

# UI rules

- Never use loose native dialogs ({{NATIVE_DIALOGS}}). Use {{DIALOG_COMPONENT}}, which respects theme, accessibility and translations.
- Every new piece of text is born in all supported languages: {{UI_LANGUAGES}}.
- Every new screen or component is checked in light and dark themes, with large text and with a screen reader.

**Why:** native dialogs ignore the theme and the translations, and text added in one language only ships untranslated.

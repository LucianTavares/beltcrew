---
paths:
{{UI_PATHS}}
---

# UI rules

Each rule has an ID. The Tech Lead's review cites the IDs it finds broken (`AGENTS.md` section 19).

## Components
- **U1. One component, one job.** A component either shows data (presentational: props in, events out) or connects data and behavior (container, screen, page). Split a component when it mixes both, grows past what fits on one screen, or is copied a second time.
- **U2. Logic out of the markup.** Data fetching, business rules, formatting and validation live in hooks, services or view models that can be tested without rendering. Components call them; they do not reimplement them.
- **U3. Reuse the design system.** Use the project's existing components and design tokens (colors, spacing, typography). No hardcoded colors, sizes or duplicated variants of a component that already exists.

## State
- **U4. Smallest scope that works.** Keep state local; lift it only to the nearest common parent; global state only for what is truly app-wide (session, theme, language).
- **U5. One source of truth.** Never store what can be derived from other state or props. Server data comes from the project's data layer or cache, not copied into local state and kept in sync by hand.
- **U6. Every async view has loading, empty, error and success states**, and the error state lets the user recover.

## Accessibility
- **U7. Semantic first.** Use native semantic elements or the platform's accessible components (buttons are buttons, links are links, headings in order); every input has a label; images have a text alternative or are marked decorative.
- **U8. Usable without a pointer.** Everything works with the keyboard or the screen reader, focus is visible and moves sensibly (dialogs trap and return it), and contrast meets WCAG 2.2 AA.
- **U9. Every new screen or component is checked** in light and dark themes, with large text and with a screen reader.

## Text and dialogs
- **U10. Never use loose native dialogs** ({{NATIVE_DIALOGS}}). Use {{DIALOG_COMPONENT}}, which respects theme, accessibility and translations.
- **U11. Every new piece of text is born in all supported languages:** {{UI_LANGUAGES}}. No user-facing text hardcoded in components.

## Performance
- **U12. Render only what changed.** No new objects or functions created on every render when they break memoization of children that need it; long lists are virtualized or paginated; heavy screens and libraries load lazily; images have explicit size and an appropriate format. Measure before adding memoization everywhere: it is a fix for a measured problem, not a default.

## Seen running
- **U13. Nobody approves a screen they have not seen.** A changed screen is opened running, at two sizes, and compared with the design (`AGENTS.md` section 7). Text cut, content behind a bar, a control out of reach and an image out of proportion are bugs, not details.

**Why:** native dialogs ignore the theme and the translations, and text added in one language only ships untranslated. Components that fetch, decide and render at once cannot be tested or reused, and duplicated state drifts until the screen shows two truths. Accessibility added at the end is rarely added at all.

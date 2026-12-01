---
name: primereact-ui-basics
description: Usability, accessibility and consistency checklist for React UIs built with PrimeReact (v10) - Button, InputText, Dropdown, DataTable, Dialog, Toast, forms and validation, sizing, spacing, contrast, keyboard access. Use when building or reviewing PrimeReact screens, forms, dialogs or tables (e.g. the pon project).
origin: chang-pong
version: 3.0
---

# PrimeReact UI basics

Target: PrimeReact 10.x (pon resolves `primereact` 10.9.7). Check `node_modules/primereact/<component>/<component>.d.ts` when unsure of a prop.

## Use the library, not raw HTML

- Use `Button`, `InputText`, `Dropdown`, `Checkbox`, `Calendar`, `DataTable`, `Dialog`, `Toast`, `Message` instead of hand-styled `<button>` / `<input>`.
- Prefer props over custom CSS:
  - `Button`: `size="small" | "large"`, `severity="secondary" | "success" | "info" | "warning" | "danger" | "help" | "contrast"`, `loading`, `outlined`, `text`.
  - Inputs (`InputText`, `Dropdown`, ...): `invalid` for error styling, `variant="filled"`.
- Utility classes such as `w-full md:w-auto` come from PrimeFlex or Tailwind, not PrimeReact. Confirm the project loads one; pon's apps don't list `primeflex` as a dependency.
- Default control height comes from the theme. Lara pads buttons `0.75rem 1.25rem` (about 44-46px tall), Saga `0.5rem 1rem` (about 37px). Keep one theme per app and don't override heights ad hoc.

## Sizes and spacing

- Targets: WCAG 2.2 AA (2.5.8) requires at least 24×24px. Aim for 44×44px (WCAG 2.5.5 AAA, Apple HIG) or 48px (Material) for primary or touch controls. Avoid controls under 32px tall and `padding: 0`.
- Text: body 16px (1rem). Below 14px only in dense tables. Line height around 1.5; layouts must not break when users raise it (WCAG 1.4.12).
- Spacing on an 8px grid: label to control 4-8px, between fields 12-16px, between sections 24-32px, at least 8px between adjacent interactive elements, container padding 16px or more.
- Controls in the same row share one height. Don't mix `size="small"` buttons with default inputs.

## Accessibility (WCAG 2.1/2.2 AA)

- Every input has a visible `<label htmlFor>` (or `aria-label` when there is no visual label). Placeholders are hints, not labels.
- Contrast is at least 4.5:1 for text and 3:1 for UI components and focus indicators.
- Everything works with Tab, Enter, Space and Esc, with a visible focus ring. Don't remove theme outlines.
- Icon-only `Button`s need `aria-label`.
- PrimeReact components ship ARIA roles. Custom widgets need their own.

## Forms and feedback

- Show errors next to the field (`invalid` prop plus `<small className="p-error">` or `<Message severity="error">`), and say what is wrong ("Email format is invalid", not "Error").
- On submit, disable the button or set `loading` so it can't be pressed twice. Report the result with `Toast`.
- Group related fields under a heading, `Card`, `Panel` or `Fieldset`.
- Keep the primary action's position consistent across dialogs and forms. Use `severity="danger"` for destructive actions, and confirm them (`ConfirmDialog`).
- Empty `DataTable`: set `emptyMessage` and, where it makes sense, offer a create action.

## Responsive

- Check at 320, 768, 1024 and 1440px widths. Stack form columns on narrow screens.
- `Dialog`: give it a `breakpoints` prop (e.g. `{'960px': '75vw', '641px': '95vw'}`) so it fits phones.
- `DataTable`: use `scrollable` (plus `scrollHeight`) on small screens. `responsiveLayout` is deprecated since 9.2.

## Example

```tsx
<div style={{ display: "flex", flexDirection: "column", gap: "0.5rem" }}>
  <label htmlFor="email">Email</label>
  <InputText id="email" value={email} onChange={e => setEmail(e.target.value)}
             invalid={!!error} aria-describedby="email-error" />
  {error && <small id="email-error" className="p-error">{error}</small>}
</div>
<Button label="Save" loading={saving} />
<Button icon="pi pi-trash" severity="danger" aria-label="Delete" />
```

## Self-check

- [ ] Controls are at least 24px and ideally 44px, and controls in a row share a height
- [ ] Body text 16px, spacing on the 8px grid
- [ ] Every field has a visible label, and errors appear inline with specific text
- [ ] Contrast at least 4.5:1 for text and 3:1 for UI, focus visible, everything works by keyboard
- [ ] Submit disables or shows `loading`, and destructive actions are confirmed
- [ ] Layout works at 320px

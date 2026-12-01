---
name: api-design
description: REST API design conventions — resource naming, HTTP methods and status codes, response/error envelope, pagination, filtering/sorting, versioning, rate limiting. Use when designing or reviewing API endpoints.
---

# API Design Conventions

Defaults for new REST APIs. If the project already has a convention (envelope shape, field case, error format), follow it instead.

## URLs

- Plural nouns, lowercase, kebab-case: `/api/v1/team-members`, `/api/v1/users/:id/orders`.
- No verbs except for non-CRUD actions: `POST /api/v1/orders/:id/cancel`.
- Filtering/sorting/search via query params, not path segments.

## Status codes

- `200` read/update with body · `201` create + `Location` header · `204` no body.
- `400` malformed request (unparsable JSON, wrong types) · `422` well-formed but fails validation (field-level details) — pick one rule per project and keep it.
- `401` unauthenticated · `403` authenticated but not allowed · `404` not found (also use for resources the caller must not know exist) · `409` conflict/duplicate · `429` rate limited (+ `Retry-After`).
- `500` never leaks stack traces/SQL · `503` + `Retry-After` for temporary unavailability.
- Never `200` with `"success": false`.

## Response shape

```json
{ "data": { ... }, "meta": { ... } }
{ "error": { "code": "validation_error", "message": "...", "details": [{ "field": "email", "code": "invalid_format", "message": "..." }] } }
```

Field case (snake_case vs camelCase) must be consistent across the whole API.

## Pagination

- Offset (`?page=&per_page=`; meta: `total`, `page`, `per_page`, `total_pages`): admin screens, small data, "jump to page N".
- Cursor (`?cursor=&limit=`; meta: `next_cursor`, `has_next`; fetch `limit+1` to detect next): feeds, infinite scroll, large or frequently-inserted tables. Cursor must be opaque and based on a unique, ordered key.

## Filtering / sorting

`?status=active`, ranges `?price[gte]=10&price[lte]=100`, multi-value `?category=a,b`, sort `?sort=-created_at,price`, search `?q=`, sparse fields `?fields=id,name`. Whitelist filterable/sortable fields.

## Versioning

- URL path `/api/v1/`. Additive changes (new fields, optional params, endpoints) don't need a new version; removing/renaming/retyping fields or changing auth does.
- Deprecate with notice + `Deprecation`/`Sunset` headers; `410 Gone` after sunset.

## Checklist

- [ ] Schema validation at the boundary (Zod / Pydantic / FormRequest, etc.)
- [ ] Auth required unless explicitly public; ownership/role checked per resource (IDOR)
- [ ] List endpoints paginated with a max page size
- [ ] Rate limiting on public and auth endpoints
- [ ] Consistent error envelope and field case
- [ ] OpenAPI/spec updated if the project has one

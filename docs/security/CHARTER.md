# Security Hardening — Snippets

## Objective
Close the concrete code-level gaps found in the Snippets hardening audit
(2026-08-19): pin the exact `supabase-js` version with a Subresource Integrity hash
(supply-chain risk — currently a floating `@2` CDN import with no integrity check),
add a `.gitignore`, and add Netlify security headers. The two checklist items that are
**not** code (disabling public sign-up, auth rate limiting) are Supabase dashboard
toggles — they're tracked here for completeness but must be verified by Kevin directly,
not built here.

## Problems solved
Part of the cross-repo **Security Hardening initiative** (Notion, 2026-08-19; SEC-#
ids shared across Portfolio/Career Radar/Snippets):
- **SEC-6** (Kevin) — RLS + auth per `user_id`. ✅ Already correct (verified:
  `supabase_setup.sql` has RLS enabled with a `using (auth.uid() = user_id) with check
  (auth.uid() = user_id)` policy covering all operations). No action needed.
- **SEC-7** (Kevin) — disable public/self-serve sign-up; only Kevin creates/invites
  users. **Not verifiable from code** — the frontend only calls
  `signInWithPassword`, never `signUp()`, but the `anon` key is public by design, so
  anyone with the URL could call `signUp()` manually from devtools if the Supabase
  project itself allows it. This is a toggle in the Supabase dashboard
  (Authentication → Settings), not a code change — **Kevin must verify/disable it
  directly**, this cannot be done from the repo.
- **SEC-8** (Kevin) — review/configure Supabase auth rate limiting. Same as SEC-7:
  dashboard config, not code — **Kevin verifies directly**.
- **SEC-9** (Kevin) — Netlify security headers.
- **SEC-10** (Kevin) — pin an exact `supabase-js` version instead of the generic `@2`.
- **SEC-11** (Kevin) — never put `service_role`/secret key in the frontend. ✅ Already
  correct (verified: only the `anon`/publishable key appears in `snippets.html`, which
  is intentional and documented in the repo's own README).
- **SEC-16** (AI) — the CDN `<script src=".../supabase-js@2">` has no `integrity`
  attribute; combined with the floating `@2` pin, this is a supply-chain risk: if
  jsdelivr ever served a different or compromised build, that JS would run with full
  access to the logged-in user's Supabase session.
- **SEC-17** (AI) — the repo has no `.gitignore` at all.
- **SEC-18** (AI, shared with Portfolio) — see `docs/adr/0001-csp-strategy-static-sites.md`.

## Context to load  (read ONLY these this session)
| File | Why |
|------|-----|
| `docs/adr/0001-csp-strategy-static-sites.md` | CSP tradeoff this project must follow. |
| `snippets.html` | Line 10: the CDN `<script>` tag to pin + add SRI to. Also where inline styles live (drives ADR-0001's `style-src` decision) and where `SUPABASE_URL`/`SUPABASE_ANON_KEY` are set (~line 568) — confirm no `service_role` key was introduced since the audit. |
| `supabase_setup.sql` | Confirms current RLS policy — already correct, don't change without a reason. |
| `README.md` | "Notas de seguridad" section — the existing, correct rationale for why the anon key is public; keep this consistent with any new docs you add. |

## Dependencies
- **Projects:** none.
- **Libraries:** none new — pinning `supabase-js` to an exact version is a version-
  string change to the existing CDN `<script>` tag, not a new dependency.

## Scope
**In:**
- Pin `supabase-js` to a specific released version (check the current stable release
  on npm/jsdelivr — don't just freeze whatever `@2` currently resolves to without
  checking it's a sane pin) and add a matching `integrity="sha384-..."` attribute plus
  `crossorigin="anonymous"` on the `<script>` tag.
- Add a `.gitignore` (at minimum: OS cruft, editor files, any local `.env`/config if
  one is ever introduced — there isn't one today, but the file should exist before
  there is).
- Netlify security headers (CSP per ADR-0001, `X-Content-Type-Options`,
  `Referrer-Policy`, `Permissions-Policy`, `frame-ancestors`). CSP must allow the
  jsdelivr CDN origin for `script-src` (this is the one exception to ADR-0001's default
  `script-src 'self'` — document it inline in the CSP comment or in this charter's
  notes when built).
- Document SEC-7 and SEC-8 clearly in the session's plan as "para verificar tú
  directamente en el dashboard de Supabase" — do not mark them done without Kevin's
  explicit confirmation.

**Out:**
- Any change to the RLS policy or auth flow — already correct, don't touch without a
  reason.
- Migrating away from a CDN-loaded `supabase-js` to a bundled/npm build — out of scope
  (would need a build step this project deliberately doesn't have, per the README's
  "sin build" design).

## Key design decisions & constraints
- Follow ADR-0001 for `style-src`; add `script-src`'s one necessary exception
  (jsdelivr) explicitly, don't loosen it further than that one origin.
- Don't touch the `anon` key or how it's used — that's correct as-is per the repo's own
  documented design.

## Definition of Done
- [ ] `supabase-js` pinned to an exact version with a correct SRI hash + `crossorigin`;
      app still logs in and loads/saves snippets after the change (live-verified).
- [ ] `.gitignore` added.
- [ ] Netlify headers live and verified; app still works (login, RLS-scoped read/write)
      after CSP is applied.
- [ ] SEC-7 and SEC-8 explicitly flagged to Kevin as pending his manual Supabase
      dashboard verification — not silently marked done.
- [ ] Checklist ticked, time logged.
- [ ] Session notes written.
- [ ] Committed to git.

## Estimated time
~45–75 min.

## Open questions for Kevin
- Cuando termine este proyecto, ¿puedes entrar a Supabase (Authentication → Settings)
  y confirmar/desactivar el registro público, y revisar el rate limiting de auth? Son
  las dos únicas tareas de la checklist original que no puedo resolver desde el código.

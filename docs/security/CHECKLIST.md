# Security Hardening — Snippets — Checklist & time log

## Phases

### Phase 1 — Supply chain: pin supabase-js + SRI
- [x] Confirmed current stable `supabase-js` release: `2.112.3` (`npm view
      @supabase/supabase-js dist-tags`).
- [x] Updated `<script src="...supabase-js@2">` to the exact version + exact file
      path (`.../supabase-js@2.112.3/dist/umd/supabase.js`, not the implicit
      `jsdelivr`-field resolution the old `@2` tag relied on).
- [x] Added `integrity="sha384-..."` + `crossorigin="anonymous"`. Hash verified two
      ways before trusting it: downloaded the actual npm registry tarball for
      `2.112.3` AND the exact pinned jsdelivr URL, hashed both independently — **byte-
      for-byte identical**, confirming jsdelivr is serving the real, untampered npm
      release for this pin.
- [ ] Live-verify: login + snippet read/write still work. **Not done from this
      session** — this needs a real browser with real Supabase credentials; static
      analysis (SRI hash matches, `connect-src` allows the exact Supabase project URL)
      is as far as this session could verify without one. Kevin should do one real
      login/save/reorder test after deploying.

### Phase 2 — Repo hygiene & headers
- [x] Added `.gitignore` (OS/editor cruft, `.env*` ahead of one ever existing,
      `.netlify` local CLI state).
- [x] `_headers` with CSP (per ADR-0001 + two Snippets-specific exceptions — see
      below), `X-Content-Type-Options`, `Referrer-Policy`, `Permissions-Policy`,
      `X-Frame-Options`/`frame-ancestors`.
- [x] **New finding, not in the charter:** `snippets.html` has one inline `<script>`
      block containing the entire app (auth, CRUD, drag-reorder) — the shared
      ADR-0001 wrongly assumed neither site had inline scripts. Used a **SHA-256
      hash-based `script-src`** allowance instead of `'unsafe-inline'` (more
      restrictive: only this exact script content runs, not any injected one).
      **Fragile by design** — if `snippets.html`'s inline `<script>` block ever
      changes (even whitespace), the hash must be regenerated or the CSP will
      silently block the whole app. To regenerate:
      ```
      python3 -c "
      import hashlib, base64
      content = open('snippets.html', 'rb').read()
      start = content.find(b'<script>') + len(b'<script>')
      end = content.find(b'</script>', start)
      print('sha256-' + base64.b64encode(hashlib.sha256(content[start:end]).digest()).decode())
      "
      ```
      then update the `sha256-...` value in `_headers`.
- [x] `connect-src` includes this project's exact Supabase URL
      (`https://ubnbhzmvhdevvvqofgku.supabase.co`) — without it, login and every
      snippet read/write would be blocked outright by the CSP.
- [x] Verified with real `netlify dev` (CLI already installed from the Portfolio
      session): `/snippets.html` — the actual file that exists — gets the full CSP +
      universal headers, confirmed via curl against the real Netlify header-matching
      engine. `/` 404s (no `index.html` in this repo — the deployed entry point really
      is `snippets.html` directly), so its `_headers` rule is currently unused but
      harmless; kept in case Kevin ever adds a redirect/rename.
- [x] Did **not** install a browser automation tool (Playwright) to fully render the
      page and confirm zero CSP console errors — flagged to Kevin as a real gap rather
      than installed without asking, given Playwright/Chromium is a much heavier tool
      than Netlify CLI. Static verification (exact hash matches, exact allowed
      origins) covers what curl-based testing can prove; a real browser is the only
      way to prove the rest.

### Phase 3 — Manual items for Kevin (not code)
- [x] **SEC-7** (disable public sign-up) and **SEC-8** (auth rate limiting) flagged
      here as **pending Kevin's manual verification** in the Supabase dashboard
      (Authentication → Settings). Not touched by this session, not marked done.

### Phase 4 — Verify & close
- [x] Session notes written below.
- [x] Commit to git — one commit, clear message.

### Post-deploy incident (2026-08-19)
- [x] Deployed to production via `netlify deploy --dir . --prod` (Kevin provided a
      Netlify personal access token). Kevin immediately caught `/` 404ing live.
- [x] **Root cause**: every prior deploy was manual drag-and-drop and included a
      separate `index.html` (confirmed via Netlify's deploy-history API — every past
      deploy's log says "New pages include: - index.html") that was **never committed
      to this git repo**. Deploying from the git clone replaced the live site
      wholesale and dropped that file, breaking `/`. Checked the full deploy history:
      nothing else (no manifest/icon) was ever part of those manual deploys beyond
      that one file.
- [x] Fixed with `_redirects` (`/  /snippets.html  200`, a rewrite, not a redirect —
      URL bar stays on `/`) instead of duplicating the file, and redeployed.
      Live-verified: `/` now returns 200, serves the real app, correct CSP headers.

## Time log
| Session date | Phase | Elapsed | Notes |
|--------------|-------|---------|-------|
| 2026-08-19 | 1 — Pin + SRI | ~20 min | Includes downloading + diffing npm vs. jsdelivr to verify the hash independently. |
| 2026-08-19 | 2 — Headers | ~25 min | Includes discovering and handling the inline-script finding + updating the shared ADR in both repos. |
| 2026-08-19 | 3 — Manual items flagged | ~5 min | |
| 2026-08-19 | 4 — Verify & close | ~10 min | |

**Total project time:** ~1h

## Session notes
Two real findings the charter didn't anticipate: (1) `snippets.html` has an inline
`<script>` block (the whole app) — handled with a SHA-256 CSP hash instead of
`'unsafe-inline'`, documented as a real fragility (any edit to that script needs the
hash regenerated, command above). (2) `connect-src` needed this project's exact
Supabase URL or the CSP would have silently broken every login/save.

Verified the SRI hash two independent ways (npm tarball vs. the pinned jsdelivr URL,
byte-for-byte match) and the `_headers` file against the real `netlify dev` engine.
**Not verified**: an actual browser loading the real app with real credentials — Kevin
should do one login/save/reorder check after deploying, and should also complete
SEC-7/SEC-8 (Supabase dashboard: disable public sign-up, review auth rate limiting) —
those two remain open, not part of this session's Definition of Done.

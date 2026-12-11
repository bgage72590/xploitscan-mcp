---
name: xploitscan-security
description: XploitScan security rules for AI-generated code. Use when writing, modifying or reviewing backend, API, auth, payment, or config code, and before telling the user code is ready to ship.
---

# XploitScan Security Rules

These rules cover common security mistakes XploitScan finds in AI-generated code (Cursor, Bolt, Lovable, Replit). Follow them when generating new code or modifying existing code. Source: https://xploitscan.com

## 1. Never trust webhook bodies without verifying signatures

When implementing a webhook handler for Stripe, Clerk, GitHub, Resend, SendGrid, or any other provider:

- ALWAYS read the raw request body, not parsed JSON. In Express that means `express.raw({ type: "application/json" })`, not `express.json()`.
- ALWAYS verify the provider's signature header before using any body fields.
- For Stripe specifically: use `stripe.webhooks.constructEvent(rawBody, signature, secret)`. Do NOT just `JSON.parse(req.body)` and trust `event.type`. An attacker can send any payload they want.
- Throw / return 400 if verification fails. Never fall through to processing.

## 2. Never hardcode secrets in source

- Never write API keys, tokens, passwords, JWT secrets, database URLs, or webhook secrets as string literals in any committed file.
- Never put real secret values in `.env.example` or any committed `.env*` file. Use placeholder values like `your_api_key_here`.
- All secrets must be read from `process.env.X` (Node) / `os.environ["X"]` (Python) / equivalent at runtime.
- Service-account keys, Firebase config with API keys, and OAuth client secrets count as secrets.

## 3. Every API route needs an explicit auth check

When generating any HTTP route handler that touches user data, billing, admin, or write operations:

- Verify the caller's identity at the top of the handler (Clerk `auth()`, Supabase `getUser()`, NextAuth `getServerSession()`, etc).
- Check permissions / role / ownership BEFORE the database query, not after.
- Routes named `/admin/*`, `/api/internal/*`, `/api/users/[id]/...`, or anything dealing with billing must reject unauthenticated requests with 401.
- For object access (getting user 123's data), verify `caller.id === resource.userId` — IDOR is a common vibe-coded vulnerability.

## 4. Never build SQL with string concatenation or template literals

- ALWAYS use parameterized queries / prepared statements / an ORM with bind parameters.
- Forbidden: `` `SELECT * FROM users WHERE id = ${req.params.id}` ``
- Required: `db.query('SELECT * FROM users WHERE id = $1', [req.params.id])` or equivalent ORM method.
- Same rule applies to LIKE patterns, ORDER BY clauses, and column names — escape or whitelist, never interpolate.

## 5. CORS must be specific, never wildcard with credentials

- `Access-Control-Allow-Origin: *` combined with `Access-Control-Allow-Credentials: true` is rejected by browsers but signals you don't understand CORS.
- Set `origin` to the exact domain(s) your frontend runs on, or use a function that allowlists known domains.
- For Next.js API routes: never set `Access-Control-Allow-Origin: *` on routes that read cookies or session tokens.

## 6. User-controlled URLs must be validated before fetch / redirect

When implementing a "preview link" feature, "import from URL", "OAuth callback", or any handler that takes a URL parameter and either fetches it or redirects to it:

- Reject any URL whose hostname is in a private CIDR (`10.0.0.0/8`, `172.16.0.0/12`, `192.168.0.0/16`, `127.0.0.0/8`, `169.254.169.254` AWS metadata).
- For redirect handlers, allowlist the destination domains. Never blindly redirect to a user-supplied URL.
- For server-side fetch handlers (SSRF protection), use a library like `ssrf-req-filter` or implement DNS-based validation.

## 7. Never put session tokens or PII in localStorage

- `localStorage.setItem('token', ...)` and `localStorage.setItem('access_token', ...)` are forbidden — XSS can read it.
- Use HttpOnly secure cookies for session tokens. The browser sends them automatically.
- The same rule applies to React Native `AsyncStorage` for tokens.

## 8. Never use eval, new Function, or child_process.exec with user input

- `eval(req.body.expr)` is RCE.
- `new Function(userInput)()` is RCE.
- `exec("convert " + req.body.filename)` is command injection — use `execFile("convert", [req.body.filename])` or escape with `shell-quote`.

## 9. Set the standard security headers on every response

When generating Express, Next.js, or Hono setup code, include security headers:

- `Content-Security-Policy: default-src 'self'` (and progressively relax for needed sources)
- `Strict-Transport-Security: max-age=63072000; includeSubDomains; preload`
- `X-Content-Type-Options: nosniff`
- `X-Frame-Options: DENY`
- `Referrer-Policy: strict-origin-when-cross-origin`

For Next.js, set these in `next.config.js` `headers()`. For Express, use `helmet()`.

## 10. dangerouslySetInnerHTML and v-html require sanitization

- Never pass user content to `dangerouslySetInnerHTML` (React) or `v-html` (Vue) without sanitizing.
- Use `DOMPurify.sanitize(userContent)` first.
- Better: render markdown via `react-markdown` with default sanitization instead of converting to HTML.

## 11. JWT verification must check signature, not just decode

- `jwt.decode()` does NOT verify the signature — it just parses the payload. Never trust it.
- Use `jwt.verify(token, secret, { algorithms: ['HS256'] })` and always pin the algorithm. Without `algorithms`, `alg: none` attacks become possible.

## 12. Don't log secrets, tokens, or PII

- `console.log({ user, token })` may leak credentials into Vercel/CloudWatch logs.
- Strip `password`, `token`, `secret`, `apiKey`, `creditCard`, `ssn`, `authorization` headers, etc., before logging.
- Same for error messages returned to the client — don't echo back the request body.

---

If you're unsure whether something is safe, check it with the XploitScan `scan_code` tool from this plugin.
Full ruleset and explanations: https://xploitscan.com/docs

## Check your work

When you finish writing or changing code, use the XploitScan MCP tools that this plugin provides: `scan_code` to list findings with fixes, `grade_code` for an A+ to F grade, and `explain_rule` to look up a rule ID. They run the 30 free rules on your machine. All 223 rules need a paid plan's API key; see https://www.npmjs.com/package/xploitscan-mcp for setup.

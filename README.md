# TRIVA

TRIVA is a Vue 3 storefront for iPhone 16 product discovery, purchase quote requests, customer accounts and sales administration.

## Current application

- Public iPhone 16 catalogue and subscription-tier presentation.
- Customer registration and sign-in using Supabase Auth.
- Customer quote requests and a private customer dashboard.
- Administrator quote management, draft sales-order creation, payment verification ledger and instalment schedule.
- GitHub Pages deployment with the custom domain https://triva.khattah.com.

## Backend

The application uses Supabase Auth and PostgreSQL. Database schema and Row Level Security policies are in:

- \`supabase/migrations/202612170001_commerce_core.sql\`

Backend setup and go-live checklist:

- \`docs/GO_LIVE.md\`

Copy \`.env.example\` to \`.env.local\` for local development. Add the two public Supabase settings as GitHub Actions repository variables for the Pages build:

- \`VITE_SUPABASE_URL\`
- \`VITE_SUPABASE_PUBLISHABLE_KEY\`

Never put a Supabase service-role key in the browser or any \`VITE_\` variable.

## Local development

~~~bash
npm ci
npm run dev
~~~

Build:

~~~bash
npm run build
~~~

## Scope and launch requirements

This version is for direct product sales. It does not implement recruitment rewards or network-marketing logic.

Customer accounts and database-backed requests become active after the Supabase project is created, the SQL migration is run, and the GitHub Actions variables are configured.

Payment collection is intentionally not enabled. A payment provider merchant account, server-side credentials, payment webhook verification, approved contract terms and end-to-end testing are required before accepting money.

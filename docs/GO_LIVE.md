# TRIVA backend and go-live checklist

## Business-model boundary

This version is configured for ordinary iPhone sales and customer purchase requests.
It does not include recruitment rewards, paid referral trees, or a "bring five buyers to earn a phone" flow.

Oman's Ministerial Decision 105/2021 prohibits network or pyramid marketing. The official text describes inviting consumers to buy in return for a benefit to the inviter and prohibits selling or promoting goods through that marketing method. Obtain written Oman legal advice before introducing any referral incentive or instalment-credit offer.

## Backend stack

- Frontend: Vue 3 + Vite on GitHub Pages.
- Authentication and database: Supabase Auth + PostgreSQL.
- Database security: Row Level Security; customer data is scoped to the signed-in user.
- Payment collection: intentionally not active. A merchant account, approved checkout terms and server-side payment credentials are required.

## 1. Create a Supabase project

1. Create a project at https://database.new.
2. Choose a strong database password and save it in a password manager.
3. In Project Settings, copy the Project URL and the publishable key.
4. Do not copy the service_role secret into the Vue application or any VITE_ variable.

Official Vue quickstart: https://supabase.com/docs/guides/getting-started/quickstarts/vue

## 2. Create the database

1. Open the Supabase project.
2. Open SQL Editor.
3. Open supabase/migrations/202612170001_commerce_core.sql from this repository.
4. Run the complete SQL migration.
5. Open Authentication settings and enable email confirmation.
6. Set the Site URL to https://triva.khattah.com.
7. Add these Redirect URLs:
   - https://triva.khattah.com/**
   - http://localhost:5173/**

The migration creates profiles, purchase requests, sales orders, payment records, and instalment schedule tables with Row Level Security.

## 3. Configure the first administrator

Create or invite your administrator account from Supabase Dashboard → Authentication → Users, then confirm the email. The profile trigger creates a matching profile. Since public registration is intentionally gated until legal review, do not enable the public gate just to create an administrator. Then run this SQL in Supabase SQL Editor, replacing the email with the administrator email you created:

~~~sql
update public.profiles
set role = 'admin'
where id = (
  select id from auth.users
  where lower(email) = lower('YOUR_ADMIN_EMAIL')
);
~~~

Only promote an account you control. The browser cannot change its own role.

## 4. Add GitHub Pages build variables

In GitHub, open Settings → Secrets and variables → Actions → Variables and add:

- VITE_SUPABASE_URL = your Supabase Project URL
- VITE_SUPABASE_PUBLISHABLE_KEY = your Supabase publishable key
- VITE_LEGAL_APPROVED = keep `false` until local counsel has approved the sales terms, privacy notice, and business model for every market where TRIVA will operate; only then set to `true`
- VITE_TERMS_VERSION = the exact approved document version (for example, `TRIVA-TERMS-2027-01-01`); do not use `unreleased`

The publishable key is designed to be used in a browser; database access is still limited by RLS. Never add the service_role key to the frontend.

For local development, create .env.local from .env.example and enter the Supabase settings. Keep legal approval false and the terms version as `unreleased` until formal approval.

## 5. Legal review gate

The public registration form checks both `VITE_LEGAL_APPROVED` and `VITE_TERMS_VERSION`. GitHub Pages builds with the values of GitHub Actions repository variables of the same names. The gate remains closed unless approval is exactly `true` and a non-empty approved version is supplied. Leave it unset or set it to `false` until a qualified lawyer has reviewed and approved the customer terms, privacy notice, consumer-credit/instalment disclosures, product warranty/returns terms, and marketing model in the target jurisdiction.

The Terms & Privacy page in the application is only a draft checklist. It is not a final privacy policy or a substitute for legal advice. Replace that draft with the approved text before setting the legal approval variable and terms version.

Oman's Ministerial Decision 105/2021 prohibits network and pyramid marketing. Article 1 describes a method where a consumer invites other consumers to buy in return for a benefit to the first consumer, and Article 2 prohibits promotion through that method. TRIVA's former "invite five paying customers and receive a phone" mechanism therefore must not be re-enabled for Oman without written legal advice. The present build is for direct product sales only.

Official legislation: https://www.mjla.gov.om/decisions/ar/1088/show/1454

## 6. Payment onboarding

OMPAY advertises a REST payment gateway for Oman and documents a bank-hosted flow. Its documentation says the merchant obtains a Client ID and Client Secret from the merchant portal and stores both securely in the backend. OMPAY production integration requires merchant onboarding.

Important currency precision check: the current bank-hosted order API documentation describes the amount as numeric with up to 2 decimal places, while TRIVA's OMR catalogue and database use 3 decimal places. Do not round OMR prices silently. Obtain written confirmation from OMPAY of OMR support and accepted precision, or use a merchant-approved settlement/rounding policy before building the live checkout.

Do not enter payment credentials into the frontend. Payment collection must remain disabled until:
- the merchant legal entity is approved by the payment provider;
- the sales and instalment contracts have been reviewed for the target market;
- webhook signature verification and payment status verification are implemented server-side;
- refunds, cancellations, failed payments and reconciliation have been tested.

OMPAY: https://ompay.om/gateway
OMPAY API docs: https://docs.ompay.om/intro/
Bank-hosted create order: https://docs.ompay.om/bank-hosted/create-an-order/
Payment status verification: https://docs.ompay.om/bank-hosted/payment-status/

## 7. Test before opening to customers

- Register a test account and verify its email.
- Sign in, sign out and verify expired sessions refresh correctly.
- Create a purchase request and confirm it appears only for that customer.
- Promote one trusted account to admin and verify it can see all requests.
- Confirm ordinary customers cannot change prices, status, payment records or roles.
- Check the app on mobile and desktop.
- Do not accept live money until checkout, webhook verification, order fulfilment and the legal terms are complete.

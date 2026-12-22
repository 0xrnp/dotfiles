---
name: homes-js-ts
description: TypeScript/JavaScript conventions for ASBL Homes API (Node), Angular web app, and Node lambdas. Use when editing homes-api-app, homes-web-app, or Homes lambdas. Not for the homes-ecosystem React Native app; use js-ts-engineering and that repo's rules there.
paths: "**/*.{ts,js},**/package.json,**/angular.json"
---

# Homes JS/TS

If this is `homes-ecosystem` (Expo / React Native), this skill does not apply.
Use `js-ts-engineering` with that repo's `.cursor/rules/`.

Also read `js-ts-engineering` for shared language and runtime guidance. Repository
instructions and the Homes conventions below take precedence for architecture,
commands, and supported versions.

Match the repo you are in. API and Angular are different codebases. Do not copy Flutter patterns here. Do not add NgRx, a new ORM, or a new folder tree.

`any` is the enemy. Inferred types are the friend. Adapt to change at the boundary instead of rewriting every caller. Avoid one-line functions that only cast. Touch least code; match the file's style.

If this is `homes-api-app`, also follow that repo's `.cursor/skills` and `.cursor/rules` (tenant, verification, logging). They are the project source of truth.

## API (`homes-api-app`)

- Controllers thin. Business logic in `src/services/`. Models/enums/interfaces stay where the repo already puts them.
- Mobile vs web: `src/controllers/mobile` and `src/controllers/web` (and matching services). Do not mix.
- **Tenant:** non-public data is scoped by `project` (usually `req.headers.project`). Do not add a query or write that skips it. A client object spread after `project` deletes the tenant scope. The one exception is a query whose sole purpose is finding duplicate groups across projects: group by `project` and return only project IDs, record IDs, and non-sensitive fields needed for remediation.
- TypeScript: the API sets `"strict": true` but turns off `strictNullChecks`, `noImplicitAny`, and `useUnknownInCatchVariables`. Do not flip those flags unless the task asks; write touched code as if they were on.
- Models live in `src/models/`; neighbor models are the spec. Do not add a collection for data that belongs on an existing document.
- Background work uses BullMQ/Redis, SQS, Razorpay webhooks, and Socket.IO; detect which one a flow uses before changing it.
- Auth/permission middleware stays on. Do not suggest bypasses.
- Errors: keep the existing status codes and body shape. No silent `catch` that returns success.
- Tests: Mocha, focused, next to the existing `test/` layout. Not endless smoke. High-risk (auth, payments, tenant) needs an explicit risk note if you cannot run tests.
- Do not add dependencies. Prefer stdlib + what is already in `package.json`.

## Angular (`homes-web-app`)

- Angular 19. Feature folders under `src/app/layouts/dashboard/modules/<area>/` with `components/`, `services/`, `models/` (`*.interface.ts`, `*.enum.ts`) as neighbors do.
- Services hold HTTP. Components stay presentational enough to match the module you are in.
- No NgRx. No new global store. RxJS as the module already uses it.
- Shared bits go in `src/app/shared/` only when two modules already share that way.
- Templates: match existing Material / dialog / table patterns. Do not restyle the design system.
- User-visible copy: match existing i18n/string style in that module. Do not invent a new i18n framework.

## Lambdas / small Node (`homes-razorpay-webhooks-lambda`, similar)

- Smallest change. Payments = blast radius: name it before touching.
- Keep the existing handler/error contract.

## Verify

- API: targeted Mocha or `lint:check` on touched files when that is what the task needs. Quote the command you ran.
- Web: targeted test or `ng`/existing script if the module has it. Otherwise say exactly what you could not run.
- Do not claim production or staging deploy unless the user asked and you ran it.

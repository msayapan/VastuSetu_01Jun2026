# VastuSetu — Website

The customer-facing marketing + product website for VastuSetu (vastusetu.com).

## Stack

- **Next.js 14** (App Router) + **TypeScript** strict mode
- **Tailwind CSS 3.4** with VastuSetu brand theme
- **TanStack Query v5** for server state
- **Zustand** for client/auth state
- **React Hook Form** + **Zod** for forms
- **Lucide React** for icons

## Prerequisites

- Node.js 20+
- npm 10+ (or pnpm / yarn — pick one)

## Quick start

```bash
cp .env.example .env.local            # set NEXT_PUBLIC_API_BASE_URL etc.
npm install
npm run dev                           # http://localhost:3000
```

## Available scripts

| Command | Purpose |
|---|---|
| `npm run dev` | Local dev server with HMR |
| `npm run build` | Production build (output: `.next/`) |
| `npm run start` | Run production build locally |
| `npm run lint` | ESLint |
| `npm run typecheck` | TypeScript strict check (no emit) |
| `npm run test` | Jest unit tests |
| `npm run format` | Prettier write |

## Folder layout

```
src/
├── app/                       # Next.js App Router (file = route)
│   ├── layout.tsx             # Root layout (header, footer, fonts)
│   ├── page.tsx               # Landing page  ← fully implemented
│   ├── search/page.tsx        # Property search ← fully implemented
│   ├── property/[id]/page.tsx # Property detail ← fully implemented
│   ├── login/page.tsx         # Login form    ← fully implemented
│   ├── register/page.tsx      # Register form ← fully implemented
│   ├── about, dashboard, sell, sell/dashboard, pricing, invoice/[id],
│   │   support, builder/[id], admin/                     ← stubs (Phase 4 fill-in)
│   └── globals.css
├── components/
│   ├── layout/                # Header, Footer, Container, StubPage
│   ├── property/              # PropertyCard, RERABadge, StarRating
│   └── ui/                    # Button, Input, Card, Badge
├── lib/
│   ├── api/                   # Backend API client (calls vs-*-gateway)
│   ├── auth/                  # Zustand store for current user + token
│   ├── mock/                  # MOCK data for pages without live backend
│   └── utils/                 # cn(), formatPrice, formatDate
├── hooks/                     # useAuth, useProperties
└── types/                     # API + domain types
```

## Branding

- **Primary**: warm orange-brown `#D2691E` → Tailwind `brand-500`
- **Accent**: gold `#FFD700` → `accent-500`
- **"Vastu" text**: `brand-500`. **"Setu" text**: `ink` (`#363636`)
- **Background**: off-white linen `#FAF7F2` → `canvas`
- **Fonts**: Inter (UI), Lora (display headings) — both via `next/font/google`

## Auth flow (high level)

1. User lands on `/login` or `/register`.
2. Form submits to `vs-authentication-gateway` (or `vs-user-gateway` for register).
3. On success, JWT access token stored in Zustand + localStorage as `vs.auth`.
4. `lib/api/client.ts` adds `Authorization: Bearer <token>` to every request.
5. 401 responses → clear token → redirect to `/login`.

## API integration

All API calls go through `lib/api/client.ts`. Each gateway has a typed module:

```ts
import { propertiesApi } from '@/lib/api/properties';
const { data } = await propertiesApi.search({ city: 'Bengaluru', priceMax: 20000000 });
```

Currently every API method falls back to mock data (`lib/mock/`) when no `NEXT_PUBLIC_API_BASE_URL` is set, so you can develop and demo without a live backend.

## Build for production

```bash
npm run build
# Output goes to .next/standalone (configured in next.config.mjs).
```

## Docker

```bash
docker build -t vastusetu/website:dev .
docker run -p 3000:3000 -e NEXT_PUBLIC_API_BASE_URL=https://api.vastusetu.com vastusetu/website:dev
```

CI builds and pushes to ECR via `.github/workflows/release-website.yml` (tag pattern `vweb-X.Y.Z`).

## What's stubbed vs implemented

| Page | Status | Notes |
|---|---|---|
| Landing (`/`) | ✓ Implemented | Hero, trust pillars, featured listings, CTA |
| Search (`/search`) | ✓ Implemented | Live filtering against mock data; ready for backend swap |
| Property detail (`/property/[id]`) | ✓ Implemented | Photos, overview, amenities, RERA, builder card |
| Login (`/login`) | ✓ Implemented | Zod validation, mock auth |
| Register (`/register`) | ✓ Implemented | Zod validation, mock submit |
| Dashboard | Stub | Awaiting Phase 4 fill-in |
| Sell / Seller dashboard | Stub | Awaiting Phase 4 fill-in |
| Pricing | Stub | Awaiting Phase 4 fill-in |
| Support | Stub | Chatbot widget integration in Phase 4 |
| Admin | Stub | Auth-gated; Phase 4 |
| Builder profile, Invoice | Stub | Phase 4 |

## Code conventions

- Server Components by default; `'use client'` only when interactive.
- No `any` without inline justification.
- Use `next/image` for all images (never `<img>`).
- Component files under ~150 LOC. Extract reusable pieces.
- ESLint + Prettier are required to pass in CI.

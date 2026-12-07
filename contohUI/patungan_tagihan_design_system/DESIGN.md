---
name: Patungan Tagihan Design System
colors:
  surface: '#f8f9ff'
  surface-dim: '#cbdbf5'
  surface-bright: '#f8f9ff'
  surface-container-lowest: '#ffffff'
  surface-container-low: '#eff4ff'
  surface-container: '#e5eeff'
  surface-container-high: '#dce9ff'
  surface-container-highest: '#d3e4fe'
  on-surface: '#0b1c30'
  on-surface-variant: '#3d4a42'
  inverse-surface: '#213145'
  inverse-on-surface: '#eaf1ff'
  outline: '#6d7a72'
  outline-variant: '#bccac0'
  surface-tint: '#006c4a'
  primary: '#006948'
  on-primary: '#ffffff'
  primary-container: '#00855d'
  on-primary-container: '#f5fff7'
  inverse-primary: '#68dba9'
  secondary: '#006c49'
  on-secondary: '#ffffff'
  secondary-container: '#6cf8bb'
  on-secondary-container: '#00714d'
  tertiary: '#b61722'
  on-tertiary: '#ffffff'
  tertiary-container: '#da3437'
  on-tertiary-container: '#fffbff'
  error: '#ba1a1a'
  on-error: '#ffffff'
  error-container: '#ffdad6'
  on-error-container: '#93000a'
  primary-fixed: '#85f8c4'
  primary-fixed-dim: '#68dba9'
  on-primary-fixed: '#002114'
  on-primary-fixed-variant: '#005137'
  secondary-fixed: '#6ffbbe'
  secondary-fixed-dim: '#4edea3'
  on-secondary-fixed: '#002113'
  on-secondary-fixed-variant: '#005236'
  tertiary-fixed: '#ffdad7'
  tertiary-fixed-dim: '#ffb3ad'
  on-tertiary-fixed: '#410004'
  on-tertiary-fixed-variant: '#930013'
  background: '#f8f9ff'
  on-background: '#0b1c30'
  surface-variant: '#d3e4fe'
typography:
  display-lg:
    fontFamily: Plus Jakarta Sans
    fontSize: 32px
    fontWeight: '700'
    lineHeight: 40px
    letterSpacing: -0.02em
  display-lg-mobile:
    fontFamily: Plus Jakarta Sans
    fontSize: 28px
    fontWeight: '700'
    lineHeight: 36px
    letterSpacing: -0.02em
  headline-lg:
    fontFamily: Plus Jakarta Sans
    fontSize: 24px
    fontWeight: '700'
    lineHeight: 32px
    letterSpacing: -0.015em
  headline-md:
    fontFamily: Plus Jakarta Sans
    fontSize: 20px
    fontWeight: '600'
    lineHeight: 28px
    letterSpacing: -0.01em
  headline-sm:
    fontFamily: Plus Jakarta Sans
    fontSize: 18px
    fontWeight: '600'
    lineHeight: 24px
    letterSpacing: -0.005em
  body-lg:
    fontFamily: Plus Jakarta Sans
    fontSize: 16px
    fontWeight: '400'
    lineHeight: 24px
  body-md:
    fontFamily: Plus Jakarta Sans
    fontSize: 14px
    fontWeight: '400'
    lineHeight: 20px
  body-sm:
    fontFamily: Plus Jakarta Sans
    fontSize: 12px
    fontWeight: '400'
    lineHeight: 16px
  label-lg:
    fontFamily: Plus Jakarta Sans
    fontSize: 14px
    fontWeight: '600'
    lineHeight: 20px
    letterSpacing: 0.01em
  label-md:
    fontFamily: Plus Jakarta Sans
    fontSize: 12px
    fontWeight: '600'
    lineHeight: 16px
    letterSpacing: 0.02em
  label-sm:
    fontFamily: Plus Jakarta Sans
    fontSize: 11px
    fontWeight: '700'
    lineHeight: 14px
    letterSpacing: 0.04em
  currency-display:
    fontFamily: Plus Jakarta Sans
    fontSize: 28px
    fontWeight: '700'
    lineHeight: 36px
    letterSpacing: -0.02em
  currency-md:
    fontFamily: Plus Jakarta Sans
    fontSize: 16px
    fontWeight: '600'
    lineHeight: 22px
rounded:
  sm: 0.25rem
  DEFAULT: 0.5rem
  md: 0.75rem
  lg: 1rem
  xl: 1.5rem
  full: 9999px
spacing:
  gutter: 1rem
  margin: 1rem
  margin-sm: 0.75rem
  margin-lg: 1.25rem
  space-xs: 0.25rem
  space-sm: 0.5rem
  space-md: 1rem
  space-lg: 1.5rem
  space-xl: 2rem
---

## Brand & Style
The design system establishes a high-trust, friction-free financial utility engineered specifically for Indonesian social finance—group bill splitting (*patungan*), shared expenses, and debt tracking (*utang-piutang*). The core ethos balances cultural warmth and communal sharing with mathematical precision, absolute clarity, and financial transparency. 

The aesthetic is Modern Functional Minimalism. It strips away visual clutter, decorative gradients, and gamified flourishes in favor of crisp whitespace, tactile structure, and unambiguous data hierarchy. The emotional response is one of relief, mutual trust, and immediate comprehension: users must instantly discern who owes what, settle debts in seconds via QRIS or Indonesian virtual accounts, and feel zero awkwardness around money reconciliation.

## Colors
The palette balances operational calm with high-visibility financial indicators:

- **Canvas & Backgrounds:** The base canvas operates on pure white (`#FFFFFF`) with secondary screen wells in crisp pale slate (`#F8FAFC`). Surface cards and interactive containers rely on soft neutral fill (`#F1F5F9`) structured with hairline boundaries (`#E2E8F0`).
- **Primary & Secondary (Credit / Settle / Growth):** Emerald green (`#059669` as primary, `#10B981` as interactive highlight) anchors the interface. It evokes liquidity, positive balance (*piutang*), prompt settlements, and verified states.
- **Tertiary & Danger (Debt / Outstanding / Owed):** Soft crimson (`#EF4444`) paired with background tint (`#FEE2E2`) denotes outbound debt obligations (*utang*), unverified shares, and destructive actions.
- **Neutrals & Text:** Deep charcoal (`#0F172A`) commands primary headings and balance totals. Slate (`#475569`) carries secondary labels, while `#64748B` handles metadata and timestamps. High-contrast legibility is strictly preserved across all daylight and glare conditions.

## Typography
**Plus Jakarta Sans** serves as the primary typographic voice across all tiers. Developed with contemporary digital readability in mind, its open apertures and sturdy proportions fit Indonesian banking ergonomics effortlessly.

- **Tabular Figures Requirement:** All numerical interfaces, receipt breakdowns, split values, and Rupiah currency amounts must enforce `font-variant-numeric: tabular-nums` (or OpenType feature `"tnum"`). This prevents jittering totals across animated counters and aligns decimal digits precisely in column layouts.
- **Indonesian Rupiah Formatting:** Currency formatting strictly uses the `Rp` prefix with a non-breaking space followed by period-separated thousands (e.g., `Rp 150.000`). Currency labels apply a medium weight to the prefix (`Rp`) while setting the numerical amount in bold.

## Layout & Spacing
The layout model is tailored for modern handheld form factors, targeted around a 390px baseline viewport (iPhone 14/15/16 and standard modern Android devices).

- **Grid Architecture:** 4-column fluid mobile grid with `1rem` (16px) gutters and `1rem` (16px) outer edge margins. On narrower displays (≤360px), margins reduce to `0.75rem` (12px). On tablet breakpoints (≥768px), maximum readable content wells clamp at 540px centered width to preserve single-thumb ergonomics.
- **Rhythm & Safe Areas:** Vertical spacing follows an 8px architectural scale. Top app bars honor hardware safe areas with 12px vertical internal padding. Primary interactive buttons maintain minimum 48px touch heights anchored to the bottom sticky bar with 16px lateral padding and safe area padding underneath.

## Elevation & Depth
The design system avoids heavy skeuomorphism and loud multi-tiered drops in favor of structural tonal layering and ultra-subtle ambient depth:

- **Surface Layer 0 (Base Canvas):** `#FFFFFF` or `#F8FAFC`. Zero elevation.
- **Surface Layer 1 (Card & Section Containers):** `#F1F5F9` background fill with a crisp `1px solid #E2E8F0` border. No drop shadow; separation is achieved purely through hairline value contrast.
- **Surface Layer 2 (Raised Cards / Floating Modals):** Pure white background (`#FFFFFF`) with `1px solid #E2E8F0` coupled with an ambient shadow: `box-shadow: 0 4px 20px -2px rgba(15, 23, 42, 0.05), 0 2px 6px -1px rgba(15, 23, 42, 0.02)`.
- **Surface Layer 3 (Bottom Sheets & Action Drawers):** `#FFFFFF` container with `box-shadow: 0 -8px 30px rgba(15, 23, 42, 0.08)`, framed by a softened dark overlay (`rgba(15, 23, 42, 0.4)`).

## Shapes
Geometry uses soft, modern curvature that projects friendliness without sacrificing utility:

- **Micro Components (Badges, Chips, Quick Filters):** `rounded-lg` (0.5rem / 8px) or complete capsule pills (`rounded-full`) for categorical statuses.
- **Standard Controls (Inputs, List Rows, Action Buttons):** `rounded-xl` (1rem / 16px) to maximize tactile appeal and clear thumb targeting.
- **Major Surfaces (Cards, Summary Panels, Bill Containers):** `rounded-2xl` (1.25rem to 1.5rem / 20px to 24px) for distinct structural grouping.
- **Bottom Action Sheets:** Top corners styled with `rounded-t-3xl` (1.75rem / 28px), complete with an intentional horizontal pill grabber (`36px × 4px`, `#CBD5E1`).

## Components

### Buttons
- **Primary Action (Settle, Bayar, Buat Patungan):** Solid `#059669` fill with pure white label, `rounded-xl`, height 50px, active press transform scale (0.98), font weight 600.
- **Secondary Action:** `#F1F5F9` fill with `#0F172A` text, border `1px solid #E2E8F0`.
- **Destructive / Debt Action:** `#FEE2E2` fill with `#EF4444` label for soft alerts; solid `#EF4444` fill for irreversible debt deletions.

### Cards & Bill Containers
- **Summary Balance Card:** Highlights total *piutang* (you are owed) in an emerald-tinted container (`#ECFDF5`, border `#A7F3D0`) and total *utang* (you owe) in a crimson-tinted container (`#FEF2F2`, border `#FECACA`).
- **Bill Item Card:** White `#FFFFFF` card, `rounded-2xl`, bordered with `#E2E8F0`. Contains split member avatars, item breakdown list with tabular pricing, tax/service charge toggles, and status badges.

### Lists & Split Rows
- **Member Split Row:** 64px height, avatar circle on the left (36px), member name and phone/bank handle, followed by trailing amount with dynamic coloring (`#059669` with `+` prefix for receivable; `#EF4444` with `-` prefix for payable).
- **Dividers:** Hairline `1px` lines tinted in `#F1F5F9` or `#E2E8F0`, inset by avatar width (56px) to prevent visual edge cuts.

### Chips & Badges
- **Status Pills:** Compact 24px height, uppercase `label-sm`.
  - *Lunas (Settled):* `#D1FAE5` background, `#065F46` label.
  - *Belum Lunas (Unpaid):* `#FEE2E2` background, `#991B1B` label.
  - *Menunggu Konfirmasi (Pending Verification):* `#FEF3C7` background, `#92400E` label.

### Form Inputs & Currency Fields
- **Rupiah Input Field:** Height 56px, `rounded-xl`, `border: 1.5px solid #E2E8F0`, background `#FFFFFF`. Focus ring transitions to `#059669` with 3px subtle halo (`rgba(5, 150, 105, 0.15)`). Leading slot features a bold fixed `Rp` label in `#64748B`. Inputs enforce `tabular-nums` formatting as the user types.

### Checkboxes & Toggle Controls
- **Split Selection Checkbox:** 22px square, `rounded-md` (6px). Checked state: `#059669` background with white sharp checkmark icon. Unchecked: `1.5px solid #CBD5E1`.
- **Equal Split vs. Custom Toggle:** Segmented tab control with `#F1F5F9` base track and an animated white card pill indicator with a micro shadow (`0 2px 4px rgba(0,0,0,0.06)`).

### Indonesian Payment Integration Elements
- **QRIS Bottom Sheet:** High-contrast presentation with a white container framing the central QR code, merchant name, total split bill value formatted in `currency-display`, and a dynamic countdown timer for transaction expiration.
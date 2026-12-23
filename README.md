# MS PANTRY — Campus Canteen Web Project

A clean, responsive college canteen website for **M. S. Engineering College, Bengaluru**, built strictly with **pure HTML5 and CSS3** (zero JavaScript, zero frameworks, zero external CDNs, and zero `<img>` files).

## Objective
Reduce break-time congestion by letting students and faculty browse daily breakfast, snacks, beverages, lunch specials, and Xerox & print services, check peak rush timings, and submit a multi-item pre-order request for pickup at the Canteen Desk / Xerox Desk or on-campus delivery.

## Tech Stack & Constraints
- **HTML5**: Semantic landmarks (`<header>`, `<main>`, `<section>`, `<aside>`, `<footer>`), accessible forms (`<fieldset>`, `<legend>`, `<label for="...">`, `autocomplete`), and `scope="col"` data tables.
- **CSS3**: Custom properties (`:root` design tokens), CSS Grid & Flexbox, inline `<svg>` stroke icons (`aria-hidden="true"`), `:focus-visible` keyboard outlines, and `@media (prefers-reduced-motion: reduce)`.
- **Zero Dependencies**: No `<script>` tags, no `<img>` tags, and no external URLs.

## File Structure
```text
ms-pantry/
├── index.html   # Main canteen portal (Hero, Menu, Specials, Multi-Item Pre-Order, Footer)
├── token.html   # Sample printable pickup token receipt (#MS-042)
├── style.css    # Complete stylesheet including responsive & print rules
└── README.md    # Project documentation
```

## Key CSS3 Techniques Demonstrated
1. **Pure CSS Category Filtering (`:checked ~`)**: Hidden radio inputs (`#filter-all`, `#filter-breakfast`, `#filter-snacks`, `#filter-beverages`) filter `.menu-card` items using general sibling selectors without JavaScript.
2. **Cross-Section Add-to-Cart Sync (`:has()`)**: `+ Add to Cart` labels on Menu cards, `+ Add` labels in Today's Lunch Specials, and pre-loaded faculty subject handouts (`ON FILE` badges + walk-in fallback) in Xerox Desk target matching checkboxes inside the Pre-Order form. Checked state automatically switches labels to `Added ✓`, highlights order rows, and hides `.empty-cart-hint`.
3. **Live CSS Counter Badge (`counter-increment`)**: `body` initializes `counter-reset: cart;`, each checked `input[name="items[]"]:checked` increments `cart` (strictly food items, excluding Xerox handouts), and the sticky header's `.cart-badge::after` displays `counter(cart)` (`0`–`11`) live.
4. **Responsive & Print-Ready Layouts**: Mobile breakpoints at `768px` and `480px` stack grids and multi-item rows cleanly (`360px–390px` friendly). `@media print` hides navigation/buttons and formats black-on-white receipts without mid-card page breaks.

## Planned Phase 2 Scope
- **JavaScript Enhancements**: Live `₹` subtotal/total calculation based on selected items and quantities, plus dynamic population of `token.html` from submitted query parameters.
- **Backend Persistence**: Server-side order storage, real-time token queue updates, and canteen counter dashboard integration.

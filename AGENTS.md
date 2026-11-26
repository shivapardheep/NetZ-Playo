# NET Z working context

- Read `brain.md` first for project status, confirmed decisions, open items and document locations.
- Use targeted searches and section reads for the current task; do not routinely reread all planning documents.
- Keep `brain.md` compact and current after material decisions or changes. Update affected detailed documents when their specifications change; do not duplicate whole documents into memory.
- Current user instructions take precedence. Distinguish confirmed choices, proposals, external research and implementation/test evidence. If memory conflicts with a detailed source, inspect the relevant section and resolve the discrepancy before relying on it.
- Follow the latest visual reference in NET_Z_UI_Design_Direction.md. Deleted design-prompt files must not be recreated. Development guidance and proposed tools are not evidence of installed skills, provisioned services, implemented applications or passed runtime tests. Follow subsequent user direction.

- For all future mobile UI, reuse `MobileSize` and shared components in `netz-mobile-prototype/lib/design.dart`, following UI direction §14. Maintain the 24 September Home/Venues/Store reference proportions; do not reintroduce oversized cards or one-off spacing. Preserve the modern animated dock; ignore navigation drawn in those references. Verify 360/390/430px and larger-text reflow when changing shared sizing.

- Use `NetzIcon` for app icons (UI direction §15). Badminton symbols must use the custom shuttle/racket vectors, never a tennis racket-and-ball glyph.

- Home service icons must match their meaning: court markings for Book a Court, coach with whistle for Coaching (UI direction §16); do not replace both with generic shuttle icons.

- Visible branding is **Net Z**, with a space. Shared brand lockup: text Net, gap, original Z symbol on the right; never logo-before-Netz. See UI direction §19. Keep technical identifiers separate from visible copy.

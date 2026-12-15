# Candidate registry

Publisher pages reviewed on 2026-12-11. Links are sources for the adjacent claims. **Verified** covers the named source and described reading use. **Partial** means publisher evidence exists but adoption details or compatibility remain unchecked. **Unverified** means identity or primary evidence was insufficient. No installation, license audit or agent compatibility test was performed.

Read-only web guides need a browser and no agent or installation. For other entries a dash means unknown, including permission to reuse. Agent names are publisher examples only. Setup describes a route to evaluate after [review and pinning](README.md). Repository licenses cover the identified code only. Check the selected revision and any separate asset or service terms.

## Discovery, review and learning

| Source and status | Category and recommended use | Platform, agent and setup | License and caution |
| --- | --- | --- | --- |
| [GOV.UK user research](https://www.gov.uk/service-manual/user-research) · Verified | Product discovery, plan interviews and consent | Web guide | OGL v3.0 with exceptions. Keep raw notes private. |
| [C4 model](https://c4model.com/) · Verified | Architecture, clarify system ownership | Web guide | Site and example diagrams CC BY 4.0. Remove internal topology from public examples. |
| [OWASP ASVS](https://owasp.org/www-project-application-security-verification-standard/) · Verified | Security, select applicable web verification requirements | Web guide | —. Record selected edition and protect findings. |
| [Vercel Web Interface Guidelines](https://vercel.com/design/guidelines) · Verified | Accessibility and UI review, check focus and feedback | Web guide | —. Adapt conventions to platform and verify manually. |
| [Mobbin](https://mobbin.com/) · Partial | Visual discovery, compare mobile and web screens | Browser, manual | —. Link restricted screens only. |
| [Refero](https://refero.design/) · Partial | Visual discovery, compare layout treatments | Browser, manual | —. Study relationships without redistributing captures. |
| [Uizze](https://uizze.com/) · Partial | UI references and visual discovery | Web and iOS references, manual or review publisher MCP docs for clients such as Cursor | —. Review remote access and query contents. |
| Inspora · Unverified | Candidate visual inspiration | — | —. Confirm publisher before use. |
| Page Flows · Unverified | Candidate journey references | — | —. Could not verify primary page. Use an original walkthrough. |
| AI for UI Polish · Unverified | Candidate polish guidance | — | —. Exact standalone resource unclear. Do not substitute a similarly named skill. |

## Skills and tools

| Source and status | Category and use | Platform, agent and setup route | License and caution |
| --- | --- | --- | --- |
| [extract-taste](https://github.com/ibelick/skills) · Partial | Visual discovery, identify type and color relationships | Site or media analysis, agent —. Review local checkout installation via Skills CLI | MIT. Use authorized media and avoid recreating protected content. |
| [taste-skill](https://github.com/Leonxlnx/taste-skill) · Partial | Art direction and visual QA | Frontend, Claude Code or Codex. Review repository plugin setup | MIT. Inspect installer links, browser scope and style overrides. |
| [Impeccable](https://github.com/pbakaus/impeccable) · Partial | UI anti-pattern detection, critique an existing screen | UI work, Codex CLI, Claude Code or Gemini CLI. Review Impeccable installer and initialization | Apache-2.0. Inspect generated configuration and challenge generic advice. |
| [Emil Kowalski’s skills](https://github.com/emilkowalski/skills) · Partial | [Design engineering and animation](https://aiforui.dev/skills), review gestures and interruption | Web and Expo examples, Claude Code plugin or Skills CLI | MIT. Inspect scripts and retain reduced-motion behavior. |
| [make-interfaces-feel-better](https://github.com/jakubkrehel/make-interfaces-feel-better) · Partial | Interface polish, review detailed interactions | UI, agent —. Review Skills CLI add instructions | MIT. Check suggestions against approved direction. |
| [Transitions.dev](https://transitions.dev/) · Partial | Animation, compare transition timing | Web catalog, agent —. Browse manually or review transitions-agent setup | —. Inspect executable and data access before adoption. |
| [Playwright](https://github.com/microsoft/playwright) · Partial | Browser automation, testing and visual QA | Chromium, Firefox and WebKit, agent —. Follow project test setup and browser installation | Apache-2.0. Isolate accounts, traces and browser downloads. |
| [axe-core](https://github.com/dequelabs/axe-core) · Partial | Accessibility testing, supplement manual checks | Web, agent —. Review package setup in an isolated test harness | MPL-2.0. Protect DOM contents. Automated checks miss contextual barriers. |

## Flutter assessment

Miudoo screening, 2026-12-14. No candidate below has demonstrated native Flutter execution in this project. Retain the publisher and license caveats above. No installation is approved.

- extract-taste and taste-skill could help analyze permitted references. The existing visual DNA process covers that need without browser access or media transfer. Confirm the exact skill and revision before considering either.
- Impeccable offers critique vocabulary. Prefer the independent rendered rubric until a missed defect demonstrates additional value. Review any generated configuration before use.
- Emil Kowalski’s skills, make-interfaces-feel-better and Transitions.dev can inform motion comparisons. Browser examples cannot verify Flutter gesture handling or reduced motion. Avoid installers and executable agents for this comparison.
- Playwright and axe-core target browsers and web content. Neither establishes native accessibility or mobile rendering. Prefer Flutter widget, semantics and integration tests with real target captures and screen readers. Web component candidates below add no demonstrated native implementation value.

Reopen only for a concrete gap with publisher, pinned source, rights including assets, script and data access review, a controlled Flutter comparison and owner authorization before installation.

## Component candidates

All are web candidates with agent compatibility unverified. Review imports, dependencies, licensing, keyboard behavior and rendered fit before adopting a component.

| Source and status | Suggested evaluation and setup | License and specific concern |
| --- | --- | --- |
| [shadcn/ui](https://ui.shadcn.com/docs) · Partial | Evaluate editable components using the documented installation path for the selected framework | [MIT repository](https://github.com/shadcn-ui/ui). Inspect copied source and registry origin. |
| [Beautiful UI](https://beautiful-ui.dev/components) · Partial | Compare React charts through individual component instructions | —. Test text alternatives and chart data handling. |
| [Rare UI](https://www.rareui.com/) · Partial | Review animated React examples and the selected component installer | —. Check interaction cost and motion alternatives. |
| [Panelo UI](https://www.paneloui.com/) · Partial | Evaluate React dashboard layouts through the shadcn CLI route | —. Replace sample metrics and inspect broad page imports. |
| [Affect UI](https://www.affectui.com/) · Partial | Inspect React source for tool calls and approvals before manual integration | —. Keep authorization in trusted application logic. |

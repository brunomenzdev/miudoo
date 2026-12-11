# Visual quality assurance

Every interface change requires rendered review. Size the matrix to affected paths and explain exclusions. If execution, capture or inspection is unavailable, identify exactly what remains unverified, who can run it and how. Leave missing required checks open. A build or source review cannot establish a visual pass.

1. Run the application. Record revision, environment, fixture, theme and platform. Capture safe screenshots before and after the change when available. Inspect the actual renders.
2. On web inspect narrow mobile and desktop widths where applicable, including intermediate breakpoints. Browser automation such as Playwright can reproduce states and compare screenshots. On mobile use simulator or emulator captures, integration tests and platform snapshot comparisons. Check physical devices for device-specific risks.
3. Exercise loading, empty, partial, error, retry and success. Include long text, unexpected data, localization, enlarged type, keyboard overlays and the relevant [interaction states](interaction-design.md).
4. Verify [accessibility](accessibility.md), content priority, alignment, token consistency, clipping and scroll. Watch layout shifts as fonts and data arrive. Review transitions, interruption and reduced motion in real time.
5. Review [common visual faults](ai-design-anti-patterns.md). Record reproduction steps and severity. Correct visual defects and repeat affected checks before completion. Mark unresolved items incomplete.
6. Compare stable captures using controlled fonts, time and fixtures. Inspect meaningful differences manually before approving a new baseline. Link evidence with sensitive details removed.

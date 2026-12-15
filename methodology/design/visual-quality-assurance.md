# Visual quality assurance

Every interface change requires rendered review. Size the matrix to affected paths and explain exclusions. If execution, capture or inspection is unavailable, identify exactly what remains unverified, who can run it and how. Leave missing required checks open. A build or source review cannot establish a visual pass.

1. Run the application. Record revision, environment, fixture, theme and platform. Capture safe screenshots before and after the change when available. Inspect the actual renders.
2. On web inspect narrow mobile and desktop widths where applicable, including intermediate breakpoints. Browser automation such as Playwright can reproduce states and compare screenshots. On mobile use simulator or emulator captures, integration tests and platform snapshot comparisons. Check physical devices for device-specific risks.
3. Exercise loading, empty, partial, error, retry and success. Include long text, unexpected data, localization, enlarged type, keyboard overlays and the relevant [interaction states](interaction-design.md).
4. Verify [accessibility](accessibility.md), content priority, alignment, token consistency, clipping and scroll. Watch layout shifts as fonts and data arrive. Review transitions, interruption and reduced motion in real time.
5. Review [common visual faults](ai-design-anti-patterns.md). Record reproduction steps and severity. Correct visual defects and repeat affected checks before completion. Mark unresolved items incomplete.
6. Compare stable captures using controlled fonts, time and fixtures. Inspect meaningful differences manually before approving a new baseline. Link evidence with sensitive details removed.

## Independent visual review

Give a reviewer other than the implementer the approved [direction](visual-dna-and-art-direction.md), state matrix and reproducible build. Inspect actual mobile captures at native size and exercise interactions or inspect a recording. In the [design review](../../templates/design/design-review.template.md) cite the screenshot and region for each visible finding, plus a recording time or execution observation for behavior. Include conditions, expected and observed result, severity, fix and matching retest evidence. Paper, source and golden comparisons alone cannot establish a rendered pass.

| Dimension | Weight | Observable check |
| --- | ---: | --- |
| Brand identity and originality | 20% | Identify original type, imagery and voice choices that express the approved character without copying references. |
| Typography and hierarchy | 15% | Verify reading order, emphasis and legibility with long localized labels and enlarged text. |
| Composition and spacing | 15% | Trace alignment, grouping, whitespace and overflow at the narrowest supported size. |
| Experience clarity | 15% | Locate the primary action, care cues, exit and recovery without guessing or relying on color. |
| Consistency | 10% | Compare equivalent states across screens with semantic tokens and shared components. |
| Accessibility | 10% | Check contrast, targets, focus order, spoken labels and reduced motion on target. |
| Avoidance of generic AI aesthetics | 10% | Identify redundant nested cards, repetitive panels, ornamental effects and competing emphasis. |
| Polish and microinteractions | 5% | Observe feedback, interruption, layout stability and transition completion. |

Rate each dimension from 0 (absent or unusable) through 5 (material gaps) to 10 (fully demonstrated across the matrix). Cite evidence for each rating. Sum rating × weight / 100 using percentage points. With missing evidence leave the total open. Below the initial qualitative target of 8.5/10, prioritize corrections and reassess. Mandatory accessibility, safety and functional failures block completion at any score. The score cannot approve art direction or replace judgment.

# Design systems

Derive conventions from representative tasks. Define primitive values, semantic aliases and component overrides only where reuse warrants them. Example chain — base ink → text.primary → list title. Map aliases across themes, forced colors and disabled states. Avoid encoding a hue as a business meaning.

- Type — specify family rights, fallback, role, size, weight, line height, measure and scaling. Try long translations and missing glyphs.
- Space — choose a rhythm tied to type and control size. Use proximity for groups and larger intervals for sections. Distinguish touch targets from visible icons.
- Color — specify foreground and surface pairs, focus, action, status and non-color equivalents. Measure each rendered combination.
- Layout — set reading order and content limits. Change composition where content collides. Define wrapping, pane collapse, safe areas and keyboard insets.
- Components — document anatomy, variants, events, supported input, states and examples. Use a shared focus treatment and motion policy.

Review new tokens against existing roles. For a breaking change inventory consumers, migrate representative screens, compare rendered results and deprecate old names explicitly.

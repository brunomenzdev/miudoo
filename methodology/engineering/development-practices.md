# Development practices

Follow the existing layout. For new code group files by product capability, keep tests discoverable and isolate external I/O behind small boundaries where it aids testing. Document entry points, supported commands and ownership. A new directory should reflect an actual responsibility.

Use domain names, short explicit control flow and consistent formatting. Comment constraints and reasons. Keep validation at boundaries and business invariants close to mutation. Avoid parallel implementations of the same rule. Extract a shared abstraction after comparing real callers and change patterns.

Deliver one observable behavior at a time. Read neighboring tests, add an example of the intended behavior, implement the minimum change and inspect the diff. Update contracts, setup and operational notes in the same change.

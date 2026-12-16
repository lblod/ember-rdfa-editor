---
'@lblod/say-ar-design-plugin': minor
---

The design list no longer fetches the measure designs of every design it lists.
`ArDesign.measureDesigns` is now an accessor, `() => Promise<MeasureDesign[]>`,
which fetches the measure designs of that one design (from
`/ar-designs/:id/measure-designs`, under the same base URL as the list) when the
design is previewed or inserted, and caches them. This affects both the legacy
(measure version 1) and the modern (measure version 2) sidebar widget.

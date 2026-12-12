# Proposal

## Issue

<!-- #<N> — the Issue owns Goal / Why now / Done when. Link only; do not restate them.
     Add the design doc Stage when the Issue references one, e.g.
     docs/design/2026-12-06-spawn-placement-control.md — Phase 2 -->
- Issue: #<N>
- Design doc: <path> — <Stage>

## What Changes

<!-- What will change. Be specific about new capabilities, modifications, or removals.
     Mark breaking changes with **BREAKING**. -->

## Capabilities

### New Capabilities
<!-- Capabilities being introduced. Name each capability for a cohesive system
     behavior that can own related requirements as the system evolves. Do not name
     implementation tasks or proposal sections. Avoid broad catch-all names. Use
     kebab-case for path segments you introduce. Each creates
     specs/<capability-path>/spec.md. -->
- `<capability-path>`: <brief description of what this capability covers>

### Modified Capabilities
<!-- Existing capabilities whose REQUIREMENTS are changing (not just implementation).
     Use the exact existing path under openspec/specs/. Leave empty if no requirement
     changes. A change with no capabilities at all (pure refactor, tooling, docs)
     must set `skip_specs: true` in its .openspec.yaml. -->
- `<existing-capability-path>`: <what requirement is changing>

## Impact

<!-- Affected code, APIs, dependencies, systems, derived from the code.
     Include negative scope: places that look affected but are not, and why. -->

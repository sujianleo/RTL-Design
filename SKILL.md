---
name: rtl-design
description: Design, debug, review, or refactor non-trivial synthesizable SystemVerilog RTL involving cycle timing, FSMs, ready/valid or req/ack handshakes, CDC/RDC, FIFOs, CSR/IRQ, counters, pipelines, protocol control, functional-block decomposition, or reusable component selection. Also use to review or clean up RTL naming, section organization, or module wiring while preserving behavior. Skip whitespace-only edits, trivial one-line datapath expressions, and testbench-only requests.
---

# RTL Design

Write readable, concise RTL that makes the circuit structure clear. Simplify
only when it removes redundancy or makes the circuit easier to understand.
Keep the signals and module boundaries that make combinational paths, register
stages, state ownership, and connections easy to trace.

Follow the user request and the repository's `AGENTS.md`, coding guide, public
interface, and verification flow. These defaults apply where project rules are
silent. Preserve user changes and keep edits scoped to the named module and
supporting tests. In a behavior-preserving refactor, retain ports, reset style
and values, latency, qualifier and status alignment, protocol behavior,
same-cycle priority, and parameter behavior.

## Reference Routing

Read each applicable reference in full before editing RTL.

- [Naming](references/naming.md) for naming, renaming, and the final name audit.
- [Event structure](references/event-structure.md) for multi-step event chains,
  parallel paths, and packed event structs.
- [Decomposition and components](references/decomposition-components.md) for
  splitting a design into functional blocks, choosing components, or extracting
  a submodule.
- [Control correctness](references/control-correctness.md) for handshakes,
  pipeline context, FSM coverage, widths, and parameter boundaries.
- [CDC, RDC, and async FIFO](references/cdc-fifo-rdc.md) for crossings,
  synchronizers, and interactions between reset domains.
- [CSR, reset, and direction](references/csr-reset-direction.md) for status, IRQ,
  functional clear, and physical-to-logical direction mapping.

## Timing Contract

For naming and section cleanup, identify the affected references and preserve
the existing timing contract. For changes to logic or connectivity, define the
contract before coding.

1. Define what the module accepts, remembers, and drives. Identify owners,
   clock and reset domains, the acceptance edge, captured context, first and
   last active cycles, and completion latency.
2. Derive meaningful current-cycle events from qualified inputs. Keep only the
   state, pending facts, sticky bits, and context that must survive an edge.
   Trace each output back to its owner and valid cycle. Distinguish same-cycle
   encoding, registered facts, sustained levels, and one-cycle pulses.
3. Define the winner for each state or register group when events coincide.
   A starting order is reset, then disable/abort/clear/kill, then
   consume/complete, then new event, then hold. Follow the actual contract
   for each group. For each pending or sticky fact, specify set-versus-clear
   dominance. Let set win when a simultaneous new event must survive. When
   completion and a new request coincide, specify whether the new request is
   accepted and what remains pending after the edge.
4. Resolve uncertain boundaries with a cycle table or waveform. Cover relevant
   busy, stall, timeout, abort, disable, simultaneous set/clear, reset release,
   skew, duplicate events, and counter limits.

## RTL Structure

Split large designs into testable functional blocks inside the owning module
by default.
Search approved repository components and reuse only when the contract matches.

Declare one signal per line in port lists and internal declarations, including
signals with the same type and width. Align fields in related declarations
and operators in related assignments.

Use `` `timescale 1ns/1ps `` in each standalone RTL example file. Follow the
project's time unit and precision when working in an existing design. Put the
directive after any header waveform. Leave one blank line between the
directive and the module declaration.

Use this source order for a typical control or datapath module.

```systemverilog
//! 0. Local Declarations
//! ---------------------

//! 1. Input Decode
//! ---------------

//! 2. Register Update
//! ------------------

//! 3. Output Generation
//! --------------------
```

- **Local Declarations** contains all module-scope internal declarations,
  constants, types, helper functions, and tables. Omit the section when there
  is nothing to declare.
- **Input Decode** contains minimal input-boundary capture or filtering followed
  by qualifications, events, and candidates in dependency order.
- **Register Update** contains functional state, transaction context, counters,
  sticky facts, and registered outputs. Group registers that share an owner,
  lifetime, update events, clear/hold rules, and priority. Keep priority
  branches expanded. Place the state `always_ff` and next-state `always_comb`
  next to each other, register first. Default next state to current state.
- **Output Generation** shows the observable source and combinational encoding.
  Keep state transitions and unrelated updates in their owning blocks. Put a
  standalone output pipeline here only when it owns that boundary and has no
  hidden update priority in an earlier block.

Use title-case stage names that identify the action and its object. Adapt the
stages to the actual flow. Before finishing, check that the stages are ordered,
consecutive, and nonempty, with Local Declarations at 0 and runtime stages from
1. Use adjacent `//!` title and divider lines, extend the divider through the
title, and leave one blank line after it. Separate independent blocks with one
blank line.

For a top-level module that only connects submodules, use this source order.

```systemverilog
//! 0. Local Declarations
//! ---------------------

//! 1. Module Instances
//! -------------------
```

Use Local Declarations for internal interconnect and parameters. Add functional
sections only where the top level implements local logic. In every submodule
instance, group named connections under `// input` and `// output`. Align
formal pin names, opening parentheses, connection expressions, closing
parentheses, and trailing commas within that instance. Its two groups share
column widths sized to its own pin names and expressions. Align the standalone
`);` with the start of its instance or module declaration. Follow the
[port naming rules](references/naming.md#port-and-instance-boundaries) for both
sides of each connection.

Name a shared event or cleanup condition once. Split complex expressions at
meaningful waveform checkpoints. Keep simple comparisons, muxes, packing,
and function calls on one line when clear. Use `always_comb` for procedural
combinational logic. Give each signal one owner, assign it on every path,
and set defaults before overrides. Avoid combinational feedback. Use
`always_latch` only for an intentional latch.

Limit RTL comments to the module header, port declarations, and useful section
or port-group labels. Reserve port comments for timing, validity, units, or
protocol details left implicit by the port name and declaration. Align inline
comments to one column within the port list. Include a module header only
when showing timing. Start directly with aligned edge markers and compact
high and low waveform traces, omitting an introductory title or blank comment
line. Include only the signals and edges needed to show the timing relationship.
Keep other module descriptions and implementation rationale in the design
notes or review response.

Use clock enables or project-approved integrated clock-gating cells. Ordinary
combinational logic must never gate a clock. Follow the cell's enable-latching,
test-enable, reset, and CDC contract. Keep assertions, `SYNTHESIS` guards,
and simulation-only checks in a testbench or formal harness unless requested
in the design.

## Verification

Run the project's syntax and lint checks, or the closest available equivalent,
on the affected hierarchy, including the parent and each new submodule.

- **Naming and section cleanup.** Review the diff and compile the affected
  hierarchy. Check that declarations, references, and instance connections
  still resolve.
- **Behavior-preserving refactors.** Compare changed logic and connectivity
  against the original RTL, including logic moved into a reused or extracted
  module. Use a miter or formal equivalence where supported, or compare cycle
  by cycle. Check payload, qualifiers, status, and latency under the same
  stimulus, including relevant reset, stall, and simultaneous-event cases.
- **Behavior changes.** Exercise changed contracts through directed tests at
  the parent interface and run the relevant regression. For same-cycle
  conflicts, check the observable result and the state after the edge.

Unit-test newly extracted submodules at legal parameters and component-specific
corners. Keep assertions and corner stimulus intact. Report the checks run and
their coverage. Identify any blocked check and the behavior it leaves
unverified.

Check names introduced or changed by the task and their affected uses against
the naming reference. Preserve unrelated existing names during local fixes.
Review or rename existing names across the module when the task calls for that
scope. Review-only work reports findings and verification gaps without editing
RTL.

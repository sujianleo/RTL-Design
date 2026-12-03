# CSR, IRQ, Reset, and Direction Mapping

## Software-Visible State

Classify each CSR status as live, sticky, write-one-to-clear, read-clear, or
IRQ pending. Define its owner, set/clear/hold rules, reset value, domain, and
priority when a software clear and a hardware event coincide. Use
[CDC-safe transfers](cdc-fifo-rdc.md) for status in another domain, such as
a coherent snapshot or separately meaningful single-bit facts.

Keep the IRQ source event separate from any pending or sticky state and from
the externally visible encoding. Derive pulse, pending level, sticky status,
or masked level from the interface. Specify masking, clear, re-arm, and
same-cycle event handling. Document how a sustained IRQ is cleared.

## Clock and Reset Names

Use `clk`, `rst` for an active-high reset, and `rstn` for an active-low reset
in a single-clock-domain module. In a multi-clock-domain module, qualify
every clock and reset with its domain suffix, for example `clk_1m`, `rstn_1m`,
`clk_25m`, and `rstn_25m`. Distinguish domains with the same frequency by
their roles, as in `clk_rx_25m` and `clk_tx_25m`. When both power and clock
ownership are relevant, combine the prefix and suffix, as in `aon_clk_1m`
and `pdn_rstn_25m`.

## Functional Clear

Keep the asynchronous reset branch dedicated to reset values. Put functional
clear, abort, disable, phase or context cleanup, and software clear in
synchronous branches after the reset condition, with explicit priority.
For example, in an asynchronous-reset `always_ff`, use `if (!rstn)`
followed by `else if (flow_kill)`. Never combine reset and functional clear
in one reset condition. Use the [RDC rules](cdc-fifo-rdc.md) for release and
reset-domain interactions.

## Direction Mapping

When physical side and logical flow differ, express the mapping at the
interface or where the event is decoded. Verify ownership against the
protocol topology and keep symmetric mappings visible. Identify the observing
RX from the protocol and source connection.

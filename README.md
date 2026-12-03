<h1 align="center">RTL Design</h1>

```text
 ____    _____   _          ____    _____   ____    ___    ____   _   _
|  _ \  |_   _| | |        |  _ \  | ____| / ___|  |_ _|  / ___| | \ | |
| |_) |   | |   | |        | | | | |  _|   \___ \   | |  | |  _  |  \| |
|  _ <    | |   | |___     | |_| | | |___   ___) |  | |  | |_| | | |\  |
|_| \_\   |_|   |_____|    |____/  |_____| |____/  |___|  \____| |_| \_|

          ____             ____             ____
_________|    |___________|    |___________|    |____________________
```

<p align="center"><strong>RTL 是用文字绘制电路</strong></p>

<p align="center">
  <a href="#use">Use</a> ·
  <a href="references/naming.md">Naming</a> ·
  <a href="#reference-example">Reference example</a>
</p>

`rtl-design` is a Codex skill for designing, debugging, reviewing, and
refactoring synthesizable SystemVerilog RTL. It favors readable code that
shows combinational paths, register stages, state ownership, and module wiring.

## Covers

- FSMs, counters, pipelines, and protocol control
- Ready/valid and request/acknowledge handshakes
- CDC, RDC, synchronizers, and asynchronous FIFOs
- CSR, IRQ, reset, sticky status, and power-domain naming
- Behavior-preserving naming, section, and wiring cleanup

## Use

Invoke the skill when working on SystemVerilog RTL:

```text
Use $rtl-design to review this SystemVerilog module.
```

[SKILL.md](SKILL.md) describes the workflow. The [naming reference](references/naming.md)
covers register stages, instance connections, and the example wiring.

## Reference Example

[pad_monitor_top](examples/pad_monitor_top.sv) connects a five-cycle pad delay,
a two-stage synchronizer, and an event capture bridge. The example uses one
power domain and two clocks, 1 MHz and 25 MHz. The top-level waveform shows
the edge pulse, the delayed level, and the synchronized level.

```mermaid
flowchart LR
    Pad["pad_a"] --> Monitor["Pad monitor"]
    Monitor --> Pulse["pad_a_pos"]
    Monitor -->|"pad_a_lvl_1m"| Sync["Two-stage synchronizer"]
    Sync --> Level["pad_a_lvl_25m"]
```

Run the example through lint from the repository root:

```sh
verilator --lint-only -Wall -f examples/rtl.f
```

<h1 align="center">
  <img src="assets/rtl-design-banner.png" alt="RTL Design" width="960">
</h1>

<p align="center"><strong>RTL 是用文字绘制电路</strong></p>

<p align="center">
  <a href="#quick-start">Quick start</a> ·
  <a href="SKILL.md">Design guide</a> ·
  <a href="references/naming.md">Naming rules</a>
</p>

`rtl-design` is a Codex skill for designing, debugging, reviewing, and
refactoring synthesizable SystemVerilog. It keeps signal paths, register stages,
state ownership, and module connections visible in the code.

## Quick start

```text
Use $rtl-design to review this SystemVerilog module.
```

## Scope

| Area | Design patterns |
| --- | --- |
| Control and datapath | FSMs, counters, pipelines, and protocol control |
| Interfaces | Ready/valid and request/acknowledge handshakes |
| Clock and reset crossings | CDC, RDC, synchronizers, and asynchronous FIFOs |
| Status, reset, and power domains | CSR, IRQ, reset, sticky status, and power-domain naming |
| Behavior-preserving refactoring | Signal naming, section layout, and module wiring |

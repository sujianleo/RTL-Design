# RTL Naming

Use the shortest unambiguous name. Apply these defaults to new or internally
owned names and follow the project's public interface conventions.

| Form | Meaning | Example |
|---|---|---|
| `cfg_<name>` | Configuration that controls normal operation | `cfg_en`, `cfg_mode` |
| `dbg_<name>` | Debug, trace, observability, or debug-only override | `dbg_force`, `dbg_state` |
| No register suffix | Ordinary internal fact or register | `busy`, `baud_cnt` |
| `c_st/n_st` | Current and next state of one FSM | `c_st`, `n_st` |
| `<scope>_c_st/<scope>_n_st` | Current and next state of a named FSM | `rx_c_st`, `rx_n_st` |
| `_nxt` | Candidate next value outside an FSM | `ptr_nxt` |
| `_pos/_neg` | Sampled edges named from the original signal | `pad_a_pos`, `pad_a_neg` |
| `_evt` | Qualified current-cycle event | `accept_evt` |
| `_pnd` | Captured event awaiting consumption | `req_pnd` |
| `_q/_q2/_q3` | First, second, and third stages of a short register chain | `pad_a_q`, `pad_a_q2`, `pad_a_q3` |
| `_dly` | Delay chain of four or more cycles | `pad_a_dly[5:1]` |
| `_vld/_rdy` | Valid and ready | `data_vld`, `data_rdy` |
| `_lvl/_pls` | Sustained level and one-cycle pulse | `busy_lvl`, `done_pls` |
| `_det` | Detection indication (short for detect) | `rx_lfps_det` |
| `_sty` | Sticky fact with a defined clear | `timeout_sty` |
| `_err` | Error with a contract-defined lifetime | `frame_err` |
| `_req/_ack` | Request and acknowledgement | `read_req`, `read_ack` |

Name ordinary ports by signal meaning, as in `pad_a` and `pad_a_pos`. Leave
direction to the port declaration. Reserve `cfg_` and `dbg_` for their actual
roles, and show timing in the name when relevant, as in `dbg_timeout_pls`.
Use the explicit power and interaction prefixes below where applicable.

## Signal Origin and Register Stages

Keep the source name through direct capture, delay, and edge detection. For
`pad_a`, use `pad_a_q`, `pad_a_q2`, and `pad_a_q3` for a chain of up to three
stages. Start with `_q`. Use `_dly` for the entire chain when the defined
delay exceeds three cycles. For an indexed chain, make the index the elapsed
cycle count, as in `pad_a_dly[5:1]`. Form `pad_a_pos` and `pad_a_neg` from
the original name regardless of which samples feed the edge detector.

Use stage names at their points of consumption. Never use an internal
`assign` solely to rename a signal ending in `_q`, `_q2`, or `_q3`. Prefer
the original name for other direct connections, including `_dly` signals.
Give a new name to a genuine decode, qualification, or other transformation.
At a module boundary, map the interface name through a named port connection
or assign the stage directly to a formal output port.

## Port and Instance Boundaries

Use semantic port names without `_q`, `_q2`, or `_q3`. At a submodule input,
the connected parent signal may carry its actual register-stage suffix, as in
`.start_req(a2pdn_start_req_q2)`. At a submodule output, both the formal port
and its connected parent signal use semantic names without stage suffixes, as
in `.status(pdn2a_status)`. Keep any internal source stage visible where it is
defined, for example `assign status = status_q2;` at the output boundary.

## Power and Clock Domains

Use power-domain prefixes only when the design has distinct power domains.
In multi-power-domain wiring, use `aon_` for always-on ownership and `pdn_`
for switchable-domain ownership or power-down control. Use directional names
for inter-block exchange, with the source to the left of `2` and the destination
to the right. `a` is the project-defined peer endpoint.

| Prefix | Direction |
|---|---|
| `aon2a_` | AON to A |
| `pdn2a_` | PDN to A |
| `a2pdn_` | A to PDN |
| `a2aon_` | A to AON |

Apply [clock and reset names](csr-reset-direction.md#clock-and-reset-names)
based on the module's clock domains. For a single supply, use semantic signal
names and retain clock-domain suffixes where the module has multiple clocks.

## Example Constraints

Use [pad_monitor_top](../examples/pad_monitor_top.sv) as the single top for
the [RTL file list](../examples/rtl.f). This RTL-only example uses one power
domain and two clocks. Add UPF for explicitly requested power-intent work.
Each top-level instance aligns its input and output pins using its own
columns. The header waveform shows the rising-edge pulse at S2-S3, the
delayed level at S5, and the synchronized level at D2.

| Instance | Rules demonstrated |
|---|---|
| `u_pad_monitor` | [Five-cycle delay](../examples/pad_delay_monitor.sv) uses `pad_a_dly[5:1]`. Edge names retain the source name as `pad_a_pos` and `pad_a_neg`. |
| `u_pad_a_sync` | [Two synchronizer stages](../examples/pad_level_sync.sv) transfer `pad_a_lvl_1m` into `clk_25m`. |
| `u_capture_bridge` | [Capture and transfer](../examples/pad_capture_bridge.sv) use both clocks. The child synchronizer takes `.pad_a(pad_a_q3)` directly. `capture_evt` sets `capture_pnd` until acknowledgement. |

Both edge detectors use zero as their reset sample, so an initial high is
observed as a rising edge. A new capture coincident with `capture_ack`
leaves the request pending.

Prefer `clr`, `en`, and `grp`. Avoid `_prev`, `reg_`, `r_`, `wire_`,
`w_`, and needless stacked suffixes. Keep symmetric paths parallel. Use the
table's short forms without forcing a fixed abbreviation length.

Match the IRQ name to the specified lifetime. Use `*_irq_pls` for a one-cycle
event, `*_irq_pnd` for an unserviced interrupt, and `*_irq_sty` for a
sticky software-visible fact. Use the project's name for a sustained IRQ line.

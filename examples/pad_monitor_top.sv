// Rising edge           S1    S2    S3    S4    S5      D1    D2
//                       │     │     │     │     │       │     │
// pad_a            __/‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾
// pad_a_pos        ___________/‾‾‾‾‾\_______________________________
// pad_a_lvl_1m     _____________________________/‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾
// pad_a_lvl_25m    ___________________________________________/‾‾‾‾‾
//
// S1-S5: clk_1m. D1-D2: first two clk_25m rising edges after S5.

`timescale 1ns/1ps

module pad_monitor_top (
    input  logic clk_1m,
    input  logic rstn_1m,
    input  logic clk_25m,
    input  logic rstn_25m,
    input  logic pad_a,
    input  logic capture_pad_a,
    input  logic capture_en,  // Sampled on clk_1m
    input  logic capture_ack, // One clk_1m cycle
    output logic pad_a_lvl_1m,
    output logic pad_a_pos,
    output logic pad_a_neg,
    output logic pad_a_lvl_25m,
    output logic capture_req, // Held until acknowledgement on clk_1m
    output logic capture_pad_a_lvl_25m
);

    //! 1. Module Instances
    //! -------------------

    pad_delay_monitor u_pad_monitor (
        // input
        .clk       (clk_1m      ),
        .rstn      (rstn_1m     ),
        .pad_a     (pad_a       ),
        // output
        .pad_a_lvl (pad_a_lvl_1m),
        .pad_a_pos (pad_a_pos   ),
        .pad_a_neg (pad_a_neg   )
    );

    pad_level_sync u_pad_a_sync (
        // input
        .clk       (clk_25m      ),
        .rstn      (rstn_25m     ),
        .pad_a     (pad_a_lvl_1m ),
        // output
        .pad_a_lvl (pad_a_lvl_25m)
    );

    pad_capture_bridge u_capture_bridge (
        // input
        .clk_1m        (clk_1m               ),
        .rstn_1m       (rstn_1m              ),
        .clk_25m       (clk_25m              ),
        .rstn_25m      (rstn_25m             ),
        .pad_a         (capture_pad_a        ),
        .capture_en    (capture_en           ),
        .capture_ack   (capture_ack          ),
        // output
        .capture_req   (capture_req          ),
        .pad_a_lvl_25m (capture_pad_a_lvl_25m)
    );
endmodule

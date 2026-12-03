`timescale 1ns/1ps

module pad_capture_bridge (
    input  logic clk_1m,
    input  logic rstn_1m,
    input  logic clk_25m,
    input  logic rstn_25m,
    input  logic pad_a,
    input  logic capture_en,  // Sampled on clk_1m
    input  logic capture_ack, // One clk_1m cycle
    output logic capture_req, // Held until acknowledgement on clk_1m
    output logic pad_a_lvl_25m
);

    //! 0. Local Declarations
    //! ---------------------

    logic pad_a_q;
    logic pad_a_q2;
    logic pad_a_q3;
    logic pad_a_pos;
    logic capture_evt;
    logic capture_pnd;

    //! 1. Input Decode
    //! ---------------

    always_ff @(posedge clk_1m or negedge rstn_1m) begin
        if (!rstn_1m) begin
            pad_a_q  <= 1'b0;
            pad_a_q2 <= 1'b0;
            pad_a_q3 <= 1'b0;
        end else begin
            pad_a_q  <= pad_a;
            pad_a_q2 <= pad_a_q;
            pad_a_q3 <= pad_a_q2;
        end
    end

    assign pad_a_pos   = pad_a_q2 & ~pad_a_q3;
    assign capture_evt = capture_en & pad_a_pos;

    //! 2. Register Update
    //! ------------------

    always_ff @(posedge clk_1m or negedge rstn_1m) begin
        if (!rstn_1m) begin
            capture_pnd <= 1'b0;
        end else if (capture_evt) begin
            capture_pnd <= 1'b1;
        end else if (capture_ack) begin
            capture_pnd <= 1'b0;
        end
    end

    //! 3. Output Generation
    //! --------------------

    assign capture_req = capture_pnd;

    //! 4. Module Instances
    //! -------------------

    pad_level_sync u_pad_sync (
        // input
        .clk       (clk_25m      ),
        .rstn      (rstn_25m     ),
        .pad_a     (pad_a_q3     ),
        // output
        .pad_a_lvl (pad_a_lvl_25m)
    );
endmodule

`timescale 1ns/1ps

module pad_delay_monitor (
    input  logic clk,
    input  logic rstn,
    input  logic pad_a,
    output logic pad_a_lvl,
    output logic pad_a_pos,
    output logic pad_a_neg
);

    //! 0. Local Declarations
    //! ---------------------

    logic [5:1] pad_a_dly;

    //! 1. Register Update
    //! ------------------

    always_ff @(posedge clk or negedge rstn) begin
        if (!rstn) begin
            pad_a_dly <= '0;
        end else begin
            pad_a_dly <= {pad_a_dly[4:1], pad_a};
        end
    end

    //! 2. Output Generation
    //! --------------------

    assign pad_a_lvl =  pad_a_dly[5];
    assign pad_a_pos =  pad_a_dly[2] & ~pad_a_dly[3];
    assign pad_a_neg = ~pad_a_dly[2] &  pad_a_dly[3];
endmodule

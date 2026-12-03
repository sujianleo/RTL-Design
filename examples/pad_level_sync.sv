`timescale 1ns/1ps

module pad_level_sync (
    input  logic clk,
    input  logic rstn,
    input  logic pad_a,
    output logic pad_a_lvl
);

    //! 0. Local Declarations
    //! ---------------------

    logic pad_a_q;
    logic pad_a_q2;

    //! 1. Register Update
    //! ------------------

    always_ff @(posedge clk or negedge rstn) begin
        if (!rstn) begin
            pad_a_q  <= 1'b0;
            pad_a_q2 <= 1'b0;
        end else begin
            pad_a_q  <= pad_a;
            pad_a_q2 <= pad_a_q;
        end
    end

    //! 2. Output Generation
    //! --------------------

    assign pad_a_lvl = pad_a_q2;
endmodule

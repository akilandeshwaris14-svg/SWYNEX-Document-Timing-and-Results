// NEGATIVE CONTROL (intentionally wrong) - used only to show the testbench detects a bug.
// Bug: reset does NOT override the other inputs.
`timescale 1ns/1ps
module controller (
    input  wire clk,
    input  wire reset,
    input  wire enable,
    input  wire input_a,
    input  wire input_b,
    output reg  out
);
    always @(posedge clk) begin
        out <= enable & input_a & input_b;   // reset ignored (bug)
    end
endmodule

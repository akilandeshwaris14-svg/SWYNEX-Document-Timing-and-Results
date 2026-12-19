// Digital controller (simulated) - Task 2: Write Verilog
// Spec from Task 1: output = (~reset) & enable & input_a & input_b
// Assumptions: synchronous, active-high reset with priority; output registered on rising clk edge.
`timescale 1ns/1ps
module controller (
    input  wire clk,
    input  wire reset,      // active-high, synchronous, highest priority
    input  wire enable,
    input  wire input_a,
    input  wire input_b,
    output reg  out         // registered output
);
    always @(posedge clk) begin
        if (reset)
            out <= 1'b0;
        else
            out <= enable & input_a & input_b;
    end
endmodule

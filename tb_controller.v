// Testbench - Task 3: Simulate testbench (digital controller, simulated)
// Compares expected_output from practice-data.csv with the observed DUT output.
// Synthetic data only. Rows T01-T16 come from practice-data.csv; X01-X04 are extra labelled synthetic cases.
`timescale 1ns/1ps
module tb_controller;
    reg clk = 0;
    reg reset, enable, input_a, input_b;
    wire out;
    integer total = 0, passed = 0, failed = 0;

    controller dut (.clk(clk), .reset(reset), .enable(enable),
                    .input_a(input_a), .input_b(input_b), .out(out));

    always #5 clk = ~clk;   // 10 ns clock period

    // Apply inputs, wait for the rising clock edge, then compare observed vs expected.
    task run_case(input [8*12-1:0] id, input r, input e, input a, input b, input exp);
        begin
            reset = r; enable = e; input_a = a; input_b = b;
            @(posedge clk); #1;
            total = total + 1;
            if (out === exp) begin
                passed = passed + 1;
                $display("PASS %0s reset=%b en=%b a=%b b=%b expected=%b observed=%b", id, r, e, a, b, exp, out);
            end else begin
                failed = failed + 1;
                $display("FAIL %0s reset=%b en=%b a=%b b=%b expected=%b observed=%b", id, r, e, a, b, exp, out);
            end
        end
    endtask

    initial begin
        $dumpfile("controller.vcd");
        $dumpvars(0, tb_controller);

        // ---- Rows from practice-data.csv ----
        run_case("T01", 1'b0, 1'b0, 1'b0, 1'b0, 1'b0);
        run_case("T02", 1'b0, 1'b0, 1'b0, 1'b1, 1'b0);
        run_case("T03", 1'b0, 1'b0, 1'b1, 1'b0, 1'b0);
        run_case("T04", 1'b0, 1'b0, 1'b1, 1'b1, 1'b0);
        run_case("T05", 1'b0, 1'b1, 1'b0, 1'b0, 1'b0);
        run_case("T06", 1'b0, 1'b1, 1'b0, 1'b1, 1'b0);
        run_case("T07", 1'b0, 1'b1, 1'b1, 1'b0, 1'b0);
        run_case("T08", 1'b0, 1'b1, 1'b1, 1'b1, 1'b1);
        run_case("T09", 1'b1, 1'b0, 1'b0, 1'b0, 1'b0);
        run_case("T10", 1'b1, 1'b0, 1'b0, 1'b1, 1'b0);
        run_case("T11", 1'b1, 1'b0, 1'b1, 1'b0, 1'b0);
        run_case("T12", 1'b1, 1'b0, 1'b1, 1'b1, 1'b0);
        run_case("T13", 1'b1, 1'b1, 1'b0, 1'b0, 1'b0);
        run_case("T14", 1'b1, 1'b1, 1'b0, 1'b1, 1'b0);
        run_case("T15", 1'b1, 1'b1, 1'b1, 1'b0, 1'b0);
        run_case("T16", 1'b1, 1'b1, 1'b1, 1'b1, 1'b0);

        // ---- Extra synthetic cases (not in practice-data.csv) ----
        // X01: missing input (unknown x on input_b) must not be silently treated as 0 or 1
        run_case("X01_MISSING", 1'b0, 1'b1, 1'b1, 1'bx, 1'bx);
        // X02: output goes high, then enable drops -> output must return to 0
        run_case("X02_ON",      1'b0, 1'b1, 1'b1, 1'b1, 1'b1);
        run_case("X02_ENDROP",  1'b0, 1'b0, 1'b1, 1'b1, 1'b0);
        // X03: reset asserted while all inputs are 1 after output was 1 -> output must be 0
        run_case("X03_ON",      1'b0, 1'b1, 1'b1, 1'b1, 1'b1);
        run_case("X03_RESET",   1'b1, 1'b1, 1'b1, 1'b1, 1'b0);

        $display("SUMMARY total=%0d passed=%0d failed=%0d", total, passed, failed);
        if (failed == 0) $display("ALL TESTS PASSED");
        else             $display("SOME TESTS FAILED");
        $finish;
    end
endmodule

`timescale 1ns/1ps

// v3 - pipelined
// Balanced adder tree as in v2, plus a pipeline register after the
// multipliers. Stage 1 = multiply, stage 2 = add.
// Latency: 3 clock edges from input to y (one more than v1/v2).

module mac_v3 (
    input  logic        clk,
    input  logic [7:0]  a, b, c, d, e, f, g, h,
    output logic [17:0] y
);
    logic [7:0]  ra, rb, rc, rd, re, rf, rg, rh;
    logic [15:0] p0, p1, p2, p3;      // pipeline registers
    logic [16:0] s0, s1;

    always_ff @(posedge clk) begin
        {ra, rb, rc, rd, re, rf, rg, rh} <= {a, b, c, d, e, f, g, h};
        // stage 1: multiply
        p0 <= ra * rb;
        p1 <= rc * rd;
        p2 <= re * rf;
        p3 <= rg * rh;
        // stage 2: add
        y  <= s0 + s1;
    end

    assign s0 = p0 + p1;
    assign s1 = p2 + p3;
endmodule

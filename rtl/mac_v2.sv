`timescale 1ns/1ps

// v2 - logic restructuring
// Same function as v1, but the additions form a balanced tree:
// (p0 + p1) + (p2 + p3), so the critical path is multiplier + 2 adders.
// Latency: 2 clock edges from input to y.

module mac_v2 (
    input  logic        clk,
    input  logic [7:0]  a, b, c, d, e, f, g, h,
    output logic [17:0] y
);
    logic [7:0]  ra, rb, rc, rd, re, rf, rg, rh;
    logic [15:0] p0, p1, p2, p3;
    logic [16:0] s0, s1;

    assign p0 = ra * rb;
    assign p1 = rc * rd;
    assign p2 = re * rf;
    assign p3 = rg * rh;
    assign s0 = p0 + p1;          // these two adders run in parallel
    assign s1 = p2 + p3;

    always_ff @(posedge clk) begin
        {ra, rb, rc, rd, re, rf, rg, rh} <= {a, b, c, d, e, f, g, h};
        y <= s0 + s1;
    end
endmodule

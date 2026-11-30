`timescale 1ns/1ps

// v1 - baseline
// y = a*b + c*d + e*f + g*h, inputs and output registered.
// The three additions form a chain: ((p0 + p1) + p2) + p3,
// so the critical path is multiplier + 3 adders in series.
// Latency: 2 clock edges from input to y.

module mac_v1 (
    input  logic        clk,
    input  logic [7:0]  a, b, c, d, e, f, g, h,
    output logic [17:0] y
);
    logic [7:0]  ra, rb, rc, rd, re, rf, rg, rh;
    logic [15:0] p0, p1, p2, p3;

    assign p0 = ra * rb;
    assign p1 = rc * rd;
    assign p2 = re * rf;
    assign p3 = rg * rh;

    always_ff @(posedge clk) begin
        {ra, rb, rc, rd, re, rf, rg, rh} <= {a, b, c, d, e, f, g, h};
        y <= ((18'(p0) + p1) + p2) + p3;
    end
endmodule

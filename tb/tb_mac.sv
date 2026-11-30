// Self-checking testbench: drives random inputs every cycle into all three
// versions and compares each output with a*b + c*d + e*f + g*h computed in
// the testbench. Checked just after each clock edge, y of v1/v2 belongs to the
// input applied 1 cycle earlier, and y of v3 to the input 2 cycles earlier
// (v3 has one extra pipeline stage).

`timescale 1ns/1ps

module tb_mac;
    logic clk = 0;
    always #5 clk = ~clk;

    logic [7:0]  a, b, c, d, e, f, g, h;
    logic [17:0] y1, y2, y3;

    mac_v1 u1 (.clk, .a, .b, .c, .d, .e, .f, .g, .h, .y(y1));
    mac_v2 u2 (.clk, .a, .b, .c, .d, .e, .f, .g, .h, .y(y2));
    mac_v3 u3 (.clk, .a, .b, .c, .d, .e, .f, .g, .h, .y(y3));

    logic [17:0] expected [$];            // expected[0] = result for newest input
    int errors = 0, checks = 0;

    initial begin
        for (int i = 0; i < 2000; i++) begin
            @(negedge clk);
            // a few all-ones vectors to hit the maximum value
            if (i % 100 == 0) {a, b, c, d, e, f, g, h} = '1;
            else              {a, b, c, d, e, f, g, h} = {$urandom, $urandom};
            expected.push_front(a*b + c*d + e*f + g*h);   // 18-bit context

            @(posedge clk); #1;
            if (i >= 3) begin
                if (y1 !== expected[1]) begin errors++; $display("ERROR v1: %h != %h", y1, expected[1]); end
                if (y2 !== expected[1]) begin errors++; $display("ERROR v2: %h != %h", y2, expected[1]); end
                if (y3 !== expected[2]) begin errors++; $display("ERROR v3: %h != %h", y3, expected[2]); end
                checks++;
            end
            if (expected.size() > 3) void'(expected.pop_back());
        end
        $display("checked %0d cycles, errors=%0d", checks, errors);
        if (errors == 0) $display("TEST PASSED");
        else             $display("TEST FAILED");
        $finish;
    end
endmodule

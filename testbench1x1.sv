`timescale 1ns / 1ps

module MUX1x1_tb;

    parameter N = 1;
    parameter SUM_WIDTH = 16 + $clog2(N);

    reg        CLK;
    reg        R;
    reg  [7:0] X1;
    reg  [7:0] Y1;
    wire [7:0] X2;
    wire [7:0] Y2;
    wire [7:0] OUT1;

    reg [SUM_WIDTH-1:0] TESTSUM1;
    int error;
    int loop;

    MUX #(
        .N(N)
    ) uut1 (
        .CLK (CLK),
        .R   (R),
        .Xin (X1),
        .Yin (Y1),
        .Xout(X2),
        .Yout(Y2),
        .OUT (OUT1)
    );

    always #5 CLK = ~CLK;

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, MUX1x1_tb);

        CLK   = 0;
        R     = 0;
        X1    = 8'd0;
        Y1    = 8'd0;
        error = 0;
        loop  = 0;

        for (int x = 0; x < 256; x++) begin
            for (int y = 0; y < 256; y++) begin
                loop++;
                TESTSUM1 = x * y;

                @(negedge CLK);
                R  = 0;
                X1 = x;
                Y1 = y;

                @(negedge CLK);
                R = 1;

                if (OUT1 != TESTSUM1[SUM_WIDTH-1 : SUM_WIDTH-8]) begin
                    error++;
                    $display("x=%0d, y=%0d | TEST: %0d, OUT: %0d",
                             x, y, TESTSUM1[SUM_WIDTH-1 : SUM_WIDTH-8], OUT1);
                end
            end
        end

        $display("end loops=%0d, errors=%0d", loop, error);
        $finish;
    end

endmodule

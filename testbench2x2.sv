`timescale 1ns / 1ps

module MUX2x2_tb;

    parameter N = 2;
    parameter SUM_WIDTH = 16 + $clog2(N);

    reg        CLK;
    reg        R;
    reg  [7:0] X00;
    reg  [7:0] X01;
    wire [7:0] X10;
    wire [7:0] X11;
    wire [7:0] X20;
    wire [7:0] X21;
    reg  [7:0] Y00;
    reg  [7:0] Y01;
    wire [7:0] Y10;
    wire [7:0] Y11;
    wire [7:0] Y20;
    wire [7:0] Y21;
    wire [7:0] OUT00;
    wire [7:0] OUT01;
    wire [7:0] OUT10;
    wire [7:0] OUT11;

    reg [N-1:0][N-1:0][SUM_WIDTH-1:0] TESTSUM;
    int error;
    int loop;

    int x[2*N-1:0][N-1:0];
    int y[2*N-1:0][N-1:0];

    MUX #(
        .N(N)
    ) uut00 (
        .CLK (CLK),
        .R   (R),
        .Xin (X00),
        .Yin (Y00),
        .Xout(X10),
        .Yout(Y10),
        .OUT (OUT00)
    );

    MUX #(
        .N(N)
    ) uut01 (
        .CLK (CLK),
        .R   (R),
        .Xin (X10),
        .Yin (Y01),
        .Xout(X20),
        .Yout(Y11),
        .OUT (OUT01)
    );

    MUX #(
        .N(N)
    ) uut10 (
        .CLK (CLK),
        .R   (R),
        .Xin (X01),
        .Yin (Y10),
        .Xout(X11),
        .Yout(Y20),
        .OUT (OUT10)
    );

    MUX #(
        .N(N)
    ) uut11 (
        .CLK (CLK),
        .R   (R),
        .Xin (X11),
        .Yin (Y11),
        .Xout(X21),
        .Yout(Y21),
        .OUT (OUT11)
    );

    always #5 CLK = ~CLK;

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, MUX2x2_tb);

        CLK   = 0;
        R     = 0;
        X00   = 8'd0;
        X01   = 8'd0;
        Y00   = 8'd0;
        Y01   = 8'd0;
        error = 0;
        loop  = 0;

        for (int i = 0; i < 1000; i++) begin
            loop++;

            x[0][0] = $urandom_range(0, 255);
            x[1][0] = $urandom_range(0, 255);
            x[1][1] = $urandom_range(0, 255);
            x[2][1] = $urandom_range(0, 255);

            y[0][0] = $urandom_range(0, 255);
            y[1][0] = $urandom_range(0, 255);
            y[1][1] = $urandom_range(0, 255);
            y[2][1] = $urandom_range(0, 255);

            TESTSUM[0][0] = (x[0][0] * y[0][0]) + (x[1][0] * y[1][0]);
            TESTSUM[0][1] = (x[0][0] * y[1][1]) + (x[1][0] * y[2][1]);
            TESTSUM[1][0] = (x[1][1] * y[0][0]) + (x[2][1] * y[1][0]);
            TESTSUM[1][1] = (x[1][1] * y[1][1]) + (x[2][1] * y[2][1]);

            for (int k = 0; k < 2*N; k++) begin
                @(negedge CLK);
                R   = 0;
                X00 = x[k][0];
                X01 = x[k][1];
                Y00 = y[k][0];
                Y01 = y[k][1];
            end

            @(negedge CLK);
            R = 1;

            if (OUT00 != TESTSUM[0][0][SUM_WIDTH-1 : SUM_WIDTH-8]) begin
                error++;
                $display("TEST: %0d, OUT00: %0d",
                         TESTSUM[0][0][SUM_WIDTH-1 : SUM_WIDTH-8], OUT00);
            end
            if (OUT01 != TESTSUM[0][1][SUM_WIDTH-1 : SUM_WIDTH-8]) begin
                error++;
                $display("TEST: %0d, OUT01: %0d",
                         TESTSUM[0][1][SUM_WIDTH-1 : SUM_WIDTH-8], OUT01);
            end
            if (OUT10 != TESTSUM[1][0][SUM_WIDTH-1 : SUM_WIDTH-8]) begin
                error++;
                $display("TEST: %0d, OUT10: %0d",
                         TESTSUM[1][0][SUM_WIDTH-1 : SUM_WIDTH-8], OUT10);
            end
            if (OUT11 != TESTSUM[1][1][SUM_WIDTH-1 : SUM_WIDTH-8]) begin
                error++;
                $display("TEST: %0d, OUT11: %0d",
                         TESTSUM[1][1][SUM_WIDTH-1 : SUM_WIDTH-8], OUT11);
            end
        end

        $display("end loops=%0d, errors=%0d", loop, error);
        $finish;
    end

endmodule

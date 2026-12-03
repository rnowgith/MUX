`timescale 1ns / 1ps

module MUXNxN_tb;

    parameter N = 8;
    parameter SUM_WIDTH = 16 + $clog2(N);
    localparam STEPS = 3*N - 2;

    reg                      CLK;
    reg                      R;
    reg  [N-1:0][7:0]        X0;
    wire [N-1:0][7:0]        X1;
    reg  [N-1:0][7:0]        Y0;
    wire [N-1:0][7:0]        Y1;
    wire [7:0]               OUT [N-1:0][N-1:0];

    reg [SUM_WIDTH-1:0] TESTSUM [0:N-1][0:N-1];
    int error;
    int loop;

    int x [3*N-3:0][N-1:0];
    int y [3*N-3:0][N-1:0];

    MUXN #(
        .N(N)
    ) uut (
        .CLK (CLK),
        .R   (R),
        .Xin (X0),
        .Yin (Y0),
        .Xout(X1),
        .Yout(Y1),
        .OUT (OUT)
    );

    always #5 CLK = ~CLK;

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, MUXNxN_tb);

        CLK   = 0;
        R     = 0;
        X0    = 0;
        Y0    = 0;
        error = 0;
        loop  = 0;

        for (int i = 0; i < 10; i++) begin
            loop++;

            for (int k = 0; k < N; k++) begin
                for (int j = 0; j < N; j++) begin
                    x[k+j][j] = $urandom_range(0, 255);
                    y[k+j][j] = $urandom_range(0, 255);
                end
            end

            for (int k = 0; k < N; k++) begin
                for (int j = 0; j < N; j++) begin
                    TESTSUM[k][j] = 0;
                    for (int m = 0; m < N; m++) begin
                        TESTSUM[k][j] = TESTSUM[k][j] + (x[m+k][k] * y[m+j][j]);
                    end
                end
            end

            for (int t = 0; t < STEPS; t++) begin
                @(negedge CLK);
                R = 0;
                for (int n = 0; n < N; n++) begin
                    X0[n] = x[t][n];
                    Y0[n] = y[t][n];
                end
            end

            @(negedge CLK);
            R = 1;

            for (int k = 0; k < N; k++) begin
                for (int j = 0; j < N; j++) begin
                    if (OUT[k][j] !== TESTSUM[k][j][SUM_WIDTH-1 : SUM_WIDTH-8]) begin
                        error++;

                        $display("r=%0d, c=%0d | TEST: %0d, OUT: %0d",
                                 k, j,
                                 TESTSUM[k][j][SUM_WIDTH-1 : SUM_WIDTH-8],
                                 OUT[k][j]);
                    end
                end
            end
        end

        $display("end loops=%0d, errors=%0d",
                 loop, error);

        #10;
        $finish;
    end

endmodule

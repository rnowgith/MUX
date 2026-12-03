// Code your design here
`timescale 1ns / 1ps

module MUX #(
    parameter N = 2
)(
    input  wire       CLK,
    input  wire       R,
    input  wire [7:0] Xin,
    input  wire [7:0] Yin,
    output reg  [7:0] Xout,
    output reg  [7:0] Yout,
    output wire [7:0] OUT
);
  
  localparam SUM_WIDTH = 16 + $clog2(N);
  reg [SUM_WIDTH-1:0] SUM;
  
  initial
    begin
    SUM = 0;
    Xout = 8'h00;
    Yout = 8'h00;
    end
  
  always @(posedge CLK)
    begin
      if (R)
        begin
        SUM <= 0;
        Xout <= 8'h00;
        Yout <= 8'h00;
        end
	  else
        begin
        SUM <= SUM + (Xin * Yin);
        Xout <= Xin;
        Yout <= Yin;
        end
    end
  
  assign OUT = SUM[SUM_WIDTH-1:SUM_WIDTH-8];
  
endmodule

module MUXN #(
    parameter N = 2
)(
    input  wire       		 CLK,
    input  wire       		 R,
  	input  wire [N-1:0][7:0] Xin,
    input  wire [N-1:0][7:0] Yin,
    output wire [N-1:0][7:0] Xout,
    output wire [N-1:0][7:0] Yout,
  	output wire [7:0] OUT [N-1:0][N-1:0]
);
  
  wire [N:0][N-1:0][7:0] X;
  wire [N:0][N-1:0][7:0] Y;
  
  genvar i, j;
  
  generate
    assign X[0] = Xin;
    assign Y[0] = Yin;
    assign Xout = X[N];
    assign Yout = Y[N];
  endgenerate
      
  generate
    for(i=0;i<N;i++)begin
      for(j=0;j<N;j++)begin
        MUX #(
          .N(N)
        ) cell_inst (
          .CLK (CLK),
          .R   (R),
          .Xin (X[i][j]),
          .Yin (Y[j][i]),
          .Xout(X[i+1][j]),
          .Yout(Y[j+1][i]),
          .OUT (OUT[j][i])
        );
      end
    end
  endgenerate
      
endmodule
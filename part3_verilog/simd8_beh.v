// behavioural simd adder (reference)
`timescale 1ns/1ps

module simd8_beh (
  input  [7:0] a, b,
  input        cin,
  input        simd_mode,
  output [7:0] s,
  output       cout_lo,
  output       cout
);
  wire [4:0] lo = a[3:0] + b[3:0] + cin;
  wire [4:0] hi = a[7:4] + b[7:4] + (simd_mode ? 1'b0 : lo[4]);
  assign s       = {hi[3:0], lo[3:0]};
  assign cout_lo = lo[4];
  assign cout    = hi[4];
endmodule

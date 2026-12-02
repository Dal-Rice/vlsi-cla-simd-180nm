// behavioural 4-bit adders (references for the testbench)
`timescale 1ns/1ps


module cla4_beh (
  input  [3:0] a, b,
  input        cin,
  output [3:0] s,
  output       cout
);
  assign {cout, s} = a + b + cin;
endmodule

module cla4_eq (
  input  [3:0] a, b,
  input        cin,
  output [3:0] s,
  output       cout
);
  wire [3:0] p = a ^ b;
  wire [3:0] g = a & b;
  wire c0 = cin;
  wire c1 = g[0] | (p[0] & c0);
  wire c2 = g[1] | (p[1] & g[0]) | (p[1] & p[0] & c0);
  wire c3 = g[2] | (p[2] & g[1]) | (p[2] & p[1] & g[0]) | (p[2] & p[1] & p[0] & c0);
  wire c4 = g[3] | (p[3] & g[2]) | (p[3] & p[2] & g[1]) | (p[3] & p[2] & p[1] & g[0])
          | (p[3] & p[2] & p[1] & p[0] & c0);
  assign s    = p ^ {c3, c2, c1, c0};
  assign cout = c4;
endmodule


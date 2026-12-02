// simd 8-bit adder from two cla4_b3 halves
// mode 0: one 8-bit add, mode 1: two 4-bit adds (no carry into the upper half)
// cla4_b3 takes cin inverted, so the gate is one nand2: cin_b_hi = ~(c4_lo & mode_b)
`include "cla4_top.v"
`timescale 1ns/1ps

// carry gate (output = upper carry-in, inverted)
module carry_gate (input c4_lo, input mode_b, output cin_b_hi);
  nand2 Xgate (.a(c4_lo), .b(mode_b), .y(cin_b_hi));
endmodule

// core: GATED=1 simd gate, GATED=0 plain inverter = baseline 8-bit adder
module simd8_core #(parameter GATED = 1) (
  input [7:0] a, a_b, b, b_b,
  input cin_b,
  input mode_b,
  output [7:0] s,
  output c4_lo, c4_hi
);
  wire cin_b_hi;

  cla4_b3 Xcla0 (.a(a[3:0]), .a_b(a_b[3:0]), .b(b[3:0]), .b_b(b_b[3:0]),
    .cin_b(cin_b), .s(s[3:0]), .c4(c4_lo));

  generate
    if (GATED) begin : g_simd
      carry_gate Xcg (.c4_lo(c4_lo), .mode_b(mode_b), .cin_b_hi(cin_b_hi));
    end else begin : g_base
      inv Xcinv (.in(c4_lo), .out(cin_b_hi));
    end
  endgenerate

  cla4_b3 Xcla1 (.a(a[7:4]), .a_b(a_b[7:4]), .b(b[7:4]), .b_b(b_b[7:4]),
    .cin_b(cin_b_hi), .s(s[7:4]), .c4(c4_hi));
endmodule

// registered top: 8 a + 8 b + c0 + mode + 8 sum + 2 carry flops
// cout_lo = lower half carry (used in mode 1), cout = upper half carry
module simd8_top #(parameter GATED = 1) (
  input clk,
  input [7:0] a, b,
  input cin,
  input simd_mode,
  output [7:0] s,
  output cout_lo,
  output cout
);
  wire [7:0] qa, qa_b, qb, qb_b;
  wire dc0n, c0n, dmodeb, modeb;
  wire [7:0] sum;
  wire c4_lo, c4_hi;

  genvar k;
  generate
    for (k = 0; k < 8; k = k + 1) begin : g_in
      dff Xfa (.clk(clk), .d(a[k]), .q(qa[k]), .qn(qa_b[k]));
      dff Xfb (.clk(clk), .d(b[k]), .q(qb[k]), .qn(qb_b[k]));
    end
  endgenerate

  inv Xc0din (.in(cin), .out(dc0n));
  dff Xfc0 (.clk(clk), .d(dc0n), .q(c0n), .qn());

  generate
    if (GATED) begin : g_mode
      inv Xmdin (.in(simd_mode), .out(dmodeb));
      dff Xfmd (.clk(clk), .d(dmodeb), .q(modeb), .qn());
    end else begin : g_nomode
      assign modeb = 1'b1;      // baseline: always 8-bit, no mode flop
    end
  endgenerate

  simd8_core #(.GATED(GATED)) Xcore (.a(qa), .a_b(qa_b), .b(qb), .b_b(qb_b),
    .cin_b(c0n), .mode_b(modeb), .s(sum), .c4_lo(c4_lo), .c4_hi(c4_hi));

  generate
    for (k = 0; k < 8; k = k + 1) begin : g_out
      dff Xfs (.clk(clk), .d(sum[k]), .q(s[k]), .qn());
    end
  endgenerate
  dff Xfc4l (.clk(clk), .d(c4_lo), .q(cout_lo), .qn());
  dff Xfc4h (.clk(clk), .d(c4_hi), .q(cout), .qn());
endmodule

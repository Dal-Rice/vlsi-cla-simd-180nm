// structural 4-bit cla (b3): gates, p/g, carry tree, sums, flops
`timescale 1ns/1ps

// gates (behavioural, one per cell)
module inv (input in, output out);
  assign out = ~in;
endmodule

module nand2 (input a, input b, output y);
  assign y = ~(a & b);
endmodule

module nor2 (input a, input b, output y);
  assign y = ~(a | b);
endmodule

module aoi21 (input a, input b, input c, output y);
  assign y = ~((a & b) | c);
endmodule

module oai21 (input a, input b, input c, output y);
  assign y = ~((a | b) & c);
endmodule

module tgmux (input s, input sb, input d1, input d0, output y);
  assign y = s ? d1 : d0;
endmodule

// p/g: g' = nand, t' = nor, p from a tg-mux xnor
module pg_block (
  input a0, a1, a2, a3, a0b, a1b, a2b, a3b,
  input b0, b1, b2, b3, b0b, b1b, b2b, b3b,
  output g0b, g1b, g2b, g3b, g2,
  output t0b, t1b, t2b, t3b, t2,
  output p0, p1, p2, p3, p0b, p1b, p2b, p3b
);
  nand2 Xgn0 (.a(a0), .b(b0), .y(g0b));
  nor2 Xtn0 (.a(a0), .b(b0), .y(t0b));
  tgmux Xpt0 (.s(a0), .sb(a0b), .d1(b0), .d0(b0b), .y(p0b));
  inv Xpi0 (.in(p0b), .out(p0));
  nand2 Xgn1 (.a(a1), .b(b1), .y(g1b));
  nor2 Xtn1 (.a(a1), .b(b1), .y(t1b));
  tgmux Xpt1 (.s(a1), .sb(a1b), .d1(b1), .d0(b1b), .y(p1b));
  inv Xpi1 (.in(p1b), .out(p1));
  nand2 Xgn2 (.a(a2), .b(b2), .y(g2b));
  nor2 Xtn2 (.a(a2), .b(b2), .y(t2b));
  tgmux Xpt2 (.s(a2), .sb(a2b), .d1(b2), .d0(b2b), .y(p2b));
  inv Xpi2 (.in(p2b), .out(p2));
  nand2 Xgn3 (.a(a3), .b(b3), .y(g3b));
  nor2 Xtn3 (.a(a3), .b(b3), .y(t3b));
  tgmux Xpt3 (.s(a3), .sb(a3b), .d1(b3), .d0(b3b), .y(p3b));
  inv Xpi3 (.in(p3b), .out(p3));
  inv Xgi2 (.in(g2b), .out(g2));
  inv Xti2 (.in(t2b), .out(t2));
endmodule

// carry tree (2 levels) + carries, cin comes in inverted (cin_b)
module cla_block (
  input g0b, g1b, g2b, g3b, g2,
  input t0b, t1b, t2b, t3b, t2,
  input cin_b,
  output c1, c2, c3, c4, c1b, c2b, c3b
);
  wire G10, T10, G32, T32, G10b, T10b, G20b, T20b, G30b, T30b;
  oai21 Xg10 (.a(g0b), .b(t1b), .c(g1b), .y(G10));
  nor2 Xt10 (.a(t1b), .b(t0b), .y(T10));
  oai21 Xg32 (.a(g2b), .b(t3b), .c(g3b), .y(G32));
  nor2 Xt32 (.a(t3b), .b(t2b), .y(T32));
  inv Xig10 (.in(G10), .out(G10b));
  inv Xit10 (.in(T10), .out(T10b));
  aoi21 Xg20 (.a(G10), .b(t2), .c(g2), .y(G20b));
  nand2 Xt20 (.a(T10), .b(t2), .y(T20b));
  aoi21 Xg30 (.a(G10), .b(T32), .c(G32), .y(G30b));
  nand2 Xt30 (.a(T32), .b(T10), .y(T30b));
  oai21 Xc1 (.a(cin_b), .b(t0b), .c(g0b), .y(c1));
  oai21 Xc2 (.a(cin_b), .b(T10b), .c(G10b), .y(c2));
  oai21 Xc3 (.a(cin_b), .b(T20b), .c(G20b), .y(c3));
  oai21 Xc4 (.a(cin_b), .b(T30b), .c(G30b), .y(c4));
  inv Xic1 (.in(c1), .out(c1b));
  inv Xic2 (.in(c2), .out(c2b));
  inv Xic3 (.in(c3), .out(c3b));
endmodule

// sums: si = pi ? ci' : ci
module sum_block (
  input p0, p1, p2, p3, p0b, p1b, p2b, p3b,
  input cin_b, c1, c2, c3, c1b, c2b, c3b,
  output s0, s1, s2, s3
);
  wire c0;
  inv Xic0 (.in(cin_b), .out(c0));
  tgmux Xs0 (.s(p0), .sb(p0b), .d1(cin_b), .d0(c0), .y(s0));
  tgmux Xs1 (.s(p1), .sb(p1b), .d1(c1b), .d0(c1), .y(s1));
  tgmux Xs2 (.s(p2), .sb(p2b), .d1(c2b), .d0(c2), .y(s2));
  tgmux Xs3 (.s(p3), .sb(p3b), .d1(c3b), .d0(c3), .y(s3));
endmodule

// one 4-bit adder: p/g -> carry tree -> sums
module cla4_b3 (
  input [3:0] a, a_b, b, b_b,
  input cin_b,
  output [3:0] s,
  output c4
);
  wire g0b, g1b, g2b, g3b, g2, t0b, t1b, t2b, t3b, t2;
  wire p0, p1, p2, p3, p0b, p1b, p2b, p3b;
  wire c1, c2, c3, c1b, c2b, c3b;

  pg_block Xpg (
    .a0(a[0]), .a1(a[1]), .a2(a[2]), .a3(a[3]), .a0b(a_b[0]), .a1b(a_b[1]), .a2b(a_b[2]), .a3b(a_b[3]),
    .b0(b[0]), .b1(b[1]), .b2(b[2]), .b3(b[3]), .b0b(b_b[0]), .b1b(b_b[1]), .b2b(b_b[2]), .b3b(b_b[3]),
    .g0b(g0b), .g1b(g1b), .g2b(g2b), .g3b(g3b), .g2(g2),
    .t0b(t0b), .t1b(t1b), .t2b(t2b), .t3b(t3b), .t2(t2),
    .p0(p0), .p1(p1), .p2(p2), .p3(p3), .p0b(p0b), .p1b(p1b), .p2b(p2b), .p3b(p3b));

  cla_block Xcla (
    .g0b(g0b), .g1b(g1b), .g2b(g2b), .g3b(g3b), .g2(g2),
    .t0b(t0b), .t1b(t1b), .t2b(t2b), .t3b(t3b), .t2(t2),
    .cin_b(cin_b), .c1(c1), .c2(c2), .c3(c3), .c4(c4), .c1b(c1b), .c2b(c2b), .c3b(c3b));

  sum_block Xsum (
    .p0(p0), .p1(p1), .p2(p2), .p3(p3), .p0b(p0b), .p1b(p1b), .p2b(p2b), .p3b(p3b),
    .cin_b(cin_b), .c1(c1), .c2(c2), .c3(c3), .c1b(c1b), .c2b(c2b), .c3b(c3b),
    .s0(s[0]), .s1(s[1]), .s2(s[2]), .s3(s[3]));
endmodule

// positive-edge flop (stands in for the tspc flop)
module dff (
  input clk,
  input d,
  output reg q,
  output qn
);
  always @(posedge clk)
    q <= d;
  assign qn = ~q;
endmodule

// registered adder: 8 input flops + c0 flop (stores c0 inverted) + 5 output flops
module cla4_top (
  input clk,
  input [3:0] a, b,
  input cin,
  output [3:0] s,
  output cout
);
  wire [3:0] qa, qa_b, qb, qb_b;
  wire dc0n, c0n;
  wire [3:0] sum;
  wire c4;

  dff Xfa0 (.clk(clk), .d(a[0]), .q(qa[0]), .qn(qa_b[0]));
  dff Xfb0 (.clk(clk), .d(b[0]), .q(qb[0]), .qn(qb_b[0]));
  dff Xfa1 (.clk(clk), .d(a[1]), .q(qa[1]), .qn(qa_b[1]));
  dff Xfb1 (.clk(clk), .d(b[1]), .q(qb[1]), .qn(qb_b[1]));
  dff Xfa2 (.clk(clk), .d(a[2]), .q(qa[2]), .qn(qa_b[2]));
  dff Xfb2 (.clk(clk), .d(b[2]), .q(qb[2]), .qn(qb_b[2]));
  dff Xfa3 (.clk(clk), .d(a[3]), .q(qa[3]), .qn(qa_b[3]));
  dff Xfb3 (.clk(clk), .d(b[3]), .q(qb[3]), .qn(qb_b[3]));

  inv Xc0din (.in(cin), .out(dc0n));
  dff Xfc0 (.clk(clk), .d(dc0n), .q(c0n), .qn());

  cla4_b3 Xcore (.a(qa), .a_b(qa_b), .b(qb), .b_b(qb_b),
    .cin_b(c0n), .s(sum), .c4(c4));

  dff Xfs0 (.clk(clk), .d(sum[0]), .q(s[0]), .qn());
  dff Xfs1 (.clk(clk), .d(sum[1]), .q(s[1]), .qn());
  dff Xfs2 (.clk(clk), .d(sum[2]), .q(s[2]), .qn());
  dff Xfs3 (.clk(clk), .d(sum[3]), .q(s[3]), .qn());
  dff Xfc4 (.clk(clk), .d(c4), .q(cout), .qn());
endmodule


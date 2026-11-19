`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Module Name: wallace_8x8_new   -- low-power approximate variant B, hand-diagram naming
//
//  Gate numbering follows the hand diagram (same as the exact baseline):
//    Stage 1 : HA1  .. HA16     Stage 2 : HA17 .. HA32
//    Stage 3 : HA33 .. HA42     Stage 4 : HA43 .. HA53
//  Gate N produces sN (sum) and cN (carry).
//
//  Approximation:
//    P[3:0]    : constant 10 (1010b)
//    P[5:4]    : OR of the partial products in that column (no carries)
//    cols >= 6 : exact, using the diagram's own gates. Every gate that only works
//                on cols 1..5 is removed (gates 1-7, 17-20, 33-35, 43-44), so the
//                carries they would push into col 6 (c6, c7, c20, c35, c44) are 0.
//  Because of those missing carries:
//    gate 22 disappears : s22 = a6b0, c22 = 0
//    gate 45 disappears : s45 = s36,  c45 = 0
//    FA21 -> HA21 (c6 gone), FA36 -> HA36 (c20 gone), FA46 -> HA46 (c22 gone)
//  Final adder: 10-bit block CLA over cols 6..15 (fb[1:0] = 0 since c44 = c45 = 0).
//
//  Add ONLY ONE variant file to the project (they all define wallace_8x8_new).
//  Needs your existing full_adder(a,b,cin,s,cout) and half_adder(a,b,s,c) modules.
//////////////////////////////////////////////////////////////////////////////////
module wallace_8x8_new(
    input  [7:0]  A,
    input  [7:0]  B,
    output [15:0] P
);
    // ---------------- partial products (cols 4..14) ----------------
    wire a0b4 = A[0] & B[4];
    wire a1b3 = A[1] & B[3];
    wire a2b2 = A[2] & B[2];
    wire a3b1 = A[3] & B[1];
    wire a4b0 = A[4] & B[0];
    wire a0b5 = A[0] & B[5];
    wire a1b4 = A[1] & B[4];
    wire a2b3 = A[2] & B[3];
    wire a3b2 = A[3] & B[2];
    wire a4b1 = A[4] & B[1];
    wire a5b0 = A[5] & B[0];
    wire a0b6 = A[0] & B[6];
    wire a1b5 = A[1] & B[5];
    wire a2b4 = A[2] & B[4];
    wire a3b3 = A[3] & B[3];
    wire a4b2 = A[4] & B[2];
    wire a5b1 = A[5] & B[1];
    wire a6b0 = A[6] & B[0];
    wire a0b7 = A[0] & B[7];
    wire a1b6 = A[1] & B[6];
    wire a2b5 = A[2] & B[5];
    wire a3b4 = A[3] & B[4];
    wire a4b3 = A[4] & B[3];
    wire a5b2 = A[5] & B[2];
    wire a6b1 = A[6] & B[1];
    wire a7b0 = A[7] & B[0];
    wire a1b7 = A[1] & B[7];
    wire a2b6 = A[2] & B[6];
    wire a3b5 = A[3] & B[5];
    wire a4b4 = A[4] & B[4];
    wire a5b3 = A[5] & B[3];
    wire a6b2 = A[6] & B[2];
    wire a7b1 = A[7] & B[1];
    wire a2b7 = A[2] & B[7];
    wire a3b6 = A[3] & B[6];
    wire a4b5 = A[4] & B[5];
    wire a5b4 = A[5] & B[4];
    wire a6b3 = A[6] & B[3];
    wire a7b2 = A[7] & B[2];
    wire a3b7 = A[3] & B[7];
    wire a4b6 = A[4] & B[6];
    wire a5b5 = A[5] & B[5];
    wire a6b4 = A[6] & B[4];
    wire a7b3 = A[7] & B[3];
    wire a4b7 = A[4] & B[7];
    wire a5b6 = A[5] & B[6];
    wire a6b5 = A[6] & B[5];
    wire a7b4 = A[7] & B[4];
    wire a5b7 = A[5] & B[7];
    wire a6b6 = A[6] & B[6];
    wire a7b5 = A[7] & B[5];
    wire a6b7 = A[6] & B[7];
    wire a7b6 = A[7] & B[6];
    wire a7b7 = A[7] & B[7];

    // ---------------- low columns (approximate) ----------------
    assign P[0] = 1'b0;
    assign P[1] = 1'b1;
    assign P[2] = 1'b0;
    assign P[3] = 1'b1;
    assign P[4] = a0b4 | a1b3 | a2b2 | a3b1 | a4b0;
    assign P[5] = a0b5 | a1b4 | a2b3 | a3b2 | a4b1 | a5b0;

    // ---------------- sum / carry wires (gate N -> sN, cN) ----------------
    wire s8,  s9,  s10, s11, s12, s13, s14, s15, s16;
    wire s21, s23, s24, s25, s26, s27, s28, s29, s30, s31, s32;
    wire s36, s37, s38, s39, s40, s41, s42;
    wire s46, s47, s48, s49, s50, s51, s52, s53;

    wire c8,  c9,  c10, c11, c12, c13, c14, c15, c16;
    wire c21, c23, c24, c25, c26, c27, c28, c29, c30, c31, c32;
    wire c36, c37, c38, c39, c40, c41, c42;
    wire c46, c47, c48, c49, c50, c51, c52, c53;

    // gates that disappeared (see header)
    wire s22 = a6b0;   // gate 22 removed
    wire s45 = s36;    // gate 45 removed

    // ---------------- Stage 1 ----------------
    //full_adder FA8 (a0b6, a1b5, a2b4, s8,  c8 );  // col 6
    //dpg FA8(.A(a0b6),.B(a1b5),.C(0),.D(a1b4),.R(s8),.S(c8));
    mkg FA8(.A(a0b6),.B(0),.C(a1b5),.D(a1b4),.S(s8),.R(c8));
    
    //full_adder FA9 (a3b3, a4b2, a5b1, s9,  c9 );  // col 6
    //dpg FA9(.A(a3b3),.B(a4b2),.C(0),.D(a5b1),.R(s9),.S(c9));
    mkg FA9(.A(a3b3),.B(0),.C(a4b2),.D(a5b1),.S(s9),.R(c9));
    
    //full_adder FA10(a0b7, a1b6, a2b5, s10, c10);  // col 7
   // dpg FA10(.A(a0b7),.B(a1b6),.C(0),.D(a2b5),.R(s10),.S(c10));
   mkg FA10(.A(a0b7),.B(0),.C(a1b6),.D(a2b5),.S(s10),.R(c10));
    
    //full_adder FA11(a3b4, a4b3, a5b2, s11, c11);  // col 7
    //dpg FA11(.A(a3b4),.B(a4b3),.C(0),.D(a5b2),.R(s11),.S(c11));
    mkg FA11(.A(a3b4),.B(0),.C(a4b3),.D(a5b2),.S(s11),.R(c11));
    
    half_adder HA12(a1b7, a2b6,       s12, c12);  // col 8
    full_adder FA13(a3b5, a4b4, a5b3, s13, c13);  // col 8
    full_adder FA14(a3b6, a4b5, a5b4, s14, c14);  // col 9
    full_adder FA15(a3b7, a4b6, a5b5, s15, c15);  // col 10
    half_adder HA16(a4b7, a5b6,       s16, c16);  // col 11

    // ---------------- Stage 2 ----------------
   // half_adder HA21(s8,   s9,      s21, c21);  // col 6   (FA21 in the photo, c6 dropped)
    dpg HA21(.A(s8),.B(s9),.C(0),.D(0),.Q(s21),.S(c21));
    
    //full_adder FA23(s10,  c8,   s11,  s23, c23);  // col 7
   // dpg FA23(.A(s10),.B(c8),.C(0),.D(s11),.R(s23),.S(c23));
    mkg FA23(.A(s10),.B(0),.C(c8),.D(s11),.S(s23),.R(c23));
    
    //full_adder FA24(c9,   a6b1, a7b0, s24, c24);  // col 7
   // dpg FA24(.A(c9),.B(a6b1),.C(0),.D(a7b0),.R(s24),.S(c24));
    mkg FA24(.A(c9),.B(0),.C(a6b1),.D(a7b0),.S(s24),.R(c24));
    
    full_adder FA25(s12,  c10,  s13,  s25, c25);  // col 8
    full_adder FA26(c11,  a6b2, a7b1, s26, c26);  // col 8
    full_adder FA27(a2b7, s14,  c12,  s27, c27);  // col 9
    full_adder FA28(c13,  a6b3, a7b2, s28, c28);  // col 9
    full_adder FA29(c14,  a6b4, a7b3, s29, c29);  // col 10
    full_adder FA30(c15,  a6b5, a7b4, s30, c30);  // col 11
    full_adder FA31(a5b7, a6b6, a7b5, s31, c31);  // col 12
    half_adder HA32(a6b7, a7b6,       s32, c32);  // col 13

    // ---------------- Stage 3 ----------------
    //half_adder HA36(s21,  s22,        s36, c36);  // col 6   (FA36 in the photo, c20 dropped)
   dpg HA36(.A(s21),.B(s22),.C(0),.D(0),.Q(s36),.S(c36));
   
    //full_adder FA37(s23,  c21,  s24,  s37, c37);  // col 7
   mkg FA37(.A(s23),.B(0),.C(c21),.D(s24),.S(s37),.R(c37));
   
    full_adder FA38(s25,  c23,  s26,  s38, c38);  // col 8
    full_adder FA39(s27,  c25,  s28,  s39, c39);  // col 9
    full_adder FA40(s29,  c27,  s15,  s40, c40);  // col 10
    half_adder HA41(s30,  s16,        s41, c41);  // col 11
    half_adder HA42(s31,  c16,        s42, c42);  // col 12

    // ---------------- Stage 4 ----------------
    half_adder HA46(s37,  c36,        s46, c46);  // col 7   (FA46 in the photo, c22 = 0)
    full_adder FA47(s38,  c37,  c24,  s47, c47);  // col 8
    full_adder FA48(s39,  c38,  c26,  s48, c48);  // col 9
    full_adder FA49(s40,  c39,  c28,  s49, c49);  // col 10
    full_adder FA50(s41,  c40,  c29,  s50, c50);  // col 11
    full_adder FA51(s42,  c41,  c30,  s51, c51);  // col 12
    full_adder FA52(s32,  c31,  c42,  s52, c52);  // col 13
    half_adder HA53(a7b7, c32,        s53, c53);  // col 14

    // ---------------- final two rows, cols 6..15 ----------------
    // col 6: s45 only, col 7: s46 only (c44 = c45 = 0)
    wire [9:0] fa = {1'b0, s53, s52, s51, s50, s49, s48, s47, s46, s45};
    wire [9:0] fb = {c53, c52, c51, c50, c49, c48, c47, c46, 2'b00};
    wire cin = 1'b0;
    wire [9:0] p = fa[9:0] ^ fb[9:0];
    wire [9:0] g = fa[9:0] & fb[9:0];
    wire [10:0] c;
    assign c[0] = cin;
    assign c[1] = (g[0]);
    assign c[2] = (g[1]) | (p[1] & g[0]);
    assign c[3] = (g[2]) | (p[2] & g[1]) | (p[2] & p[1] & g[0]);
    assign c[4] = (g[3]) | (p[3] & g[2]) | (p[3] & p[2] & g[1]) | (p[3] & p[2] & p[1] & g[0]);
    assign c[5] = (g[4]) | (c[4] & p[4]);
    assign c[6] = (g[5]) | (p[5] & g[4]) | (c[4] & p[4] & p[5]);
    assign c[7] = (g[6]) | (p[6] & g[5]) | (p[6] & p[5] & g[4]) | (c[4] & p[4] & p[5] & p[6]);
    assign c[8] = (g[7]) | (p[7] & g[6]) | (p[7] & p[6] & g[5]) | (p[7] & p[6] & p[5] & g[4]) | (c[4] & p[4] & p[5] & p[6] & p[7]);
    assign c[9] = (g[8]) | (c[8] & p[8]);
    assign P[15:6] = p ^ c[9:0];
endmodule

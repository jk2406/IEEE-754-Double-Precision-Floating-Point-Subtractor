`timescale 1ns/1ps
module tb;

logic [10:0] exp_a, exp_b;
logic [52:0] man_a, man_b;
logic [52:0] res_man;
logic [10:0] res_exp;
logic [52:0] exp_res_man;
logic [10:0] exp_res_exp;

floating_subtractor DUT (
    .exp_a(exp_a), .exp_b(exp_b),
    .man_a(man_a), .man_b(man_b),
    .res_man(res_man), .res_exp(res_exp)
);

initial begin
    $display("Test | exp_a man_a | exp_b man_b || res_exp res_man || expected_exp expected_man");

    // T0: a - 0 = a (man_b=0 means the operand is zero, result = man_a)
    exp_a=5;  man_a=53'd6755399441055744;
    exp_b=0;  man_b=0;
    exp_res_exp=5; exp_res_man=53'd6755399441055744;
    #10; $display("T0:  %d %d | %d %d || %d %d || %d %d",exp_a,man_a,exp_b,man_b,res_exp,res_man,exp_res_exp,exp_res_man);

    // T1: 1.5×2^5 - 1.0×2^5 = 0.5×2^5 = 1.0×2^4
    exp_a=5;  man_a=53'd6755399441055744;   // 1.5
    exp_b=5;  man_b=53'd4503599627370496;   // 1.0
    exp_res_exp=4; exp_res_man=53'd4503599627370496;  // 1.0
    #10; $display("T1:  %d %d | %d %d || %d %d || %d %d",exp_a,man_a,exp_b,man_b,res_exp,res_man,exp_res_exp,exp_res_man);

    // T2: 1.75×2^6 - 1.25×2^6 = 0.5×2^6 = 1.0×2^5
    exp_a=6;  man_a=53'd7881299347898368;   // 1.75
    exp_b=6;  man_b=53'd5629499534213120;   // 1.25
    exp_res_exp=5; exp_res_man=53'd4503599627370496;  // 1.0
    #10; $display("T2:  %d %d | %d %d || %d %d || %d %d",exp_a,man_a,exp_b,man_b,res_exp,res_man,exp_res_exp,exp_res_man);

    // T3: 1.5×2^8 - 1.5×2^7 = 1.5×2^8 - 0.75×2^8 = 0.75×2^8 = 1.5×2^7
    exp_a=8;  man_a=53'd6755399441055744;   // 1.5
    exp_b=7;  man_b=53'd6755399441055744;   // 1.5
    exp_res_exp=7; exp_res_man=53'd6755399441055744;  // 1.5
    #10; $display("T3:  %d %d | %d %d || %d %d || %d %d",exp_a,man_a,exp_b,man_b,res_exp,res_man,exp_res_exp,exp_res_man);

    // T4: 1.25×2^10 - 1.0×2^9 = 1.25×2^10 - 0.5×2^10 = 0.75×2^10 = 1.5×2^9
    exp_a=10; man_a=53'd5629499534213120;   // 1.25
    exp_b=9;  man_b=53'd4503599627370496;   // 1.0
    exp_res_exp=9; exp_res_man=53'd6755399441055744;  // 1.5
    #10; $display("T4:  %d %d | %d %d || %d %d || %d %d",exp_a,man_a,exp_b,man_b,res_exp,res_man,exp_res_exp,exp_res_man);

    // T5: equal operands → zero
    exp_a=12; man_a=53'd4503599627370496;
    exp_b=12; man_b=53'd4503599627370496;
    exp_res_exp=0; exp_res_man=0;
    #10; $display("T5:  %d %d | %d %d || %d %d || %d %d",exp_a,man_a,exp_b,man_b,res_exp,res_man,exp_res_exp,exp_res_man);

    // T6: 2.0×2^7 - 1.0×2^7 = 1.0×2^7  (man_a=9007199254740992=2.0, unnormalized input edge case)
    exp_a=7;  man_a=53'd9007199254740992;
    exp_b=7;  man_b=53'd4503599627370496;
    exp_res_exp=7; exp_res_man=53'd4503599627370496;
    #10; $display("T6:  %d %d | %d %d || %d %d || %d %d",exp_a,man_a,exp_b,man_b,res_exp,res_man,exp_res_exp,exp_res_man);

    // T7: difference of 1 ULP — tiny subnormal, flush to 0 in this design
    // man_a - man_b = 1, which after 52 left-shifts has no normalized form
    // → design flushes subnormals to zero
    exp_a=6;  man_a=53'd4503599627370497;
    exp_b=6;  man_b=53'd4503599627370496;
    exp_res_exp=0; exp_res_man=0;
    #10; $display("T7:  %d %d | %d %d || %d %d || %d %d",exp_a,man_a,exp_b,man_b,res_exp,res_man,exp_res_exp,exp_res_man);

    // T8: 1.5×2^10 - 1.5×2^5 ≈ 1.5×2^10 (small subtrahend, negligible after alignment)
    // man_b >> 5 = 6755399441055744>>5 = 211106232532992 → too small to affect bit 52
    // result mantissa = 6755399441055744 - 211106232532992 = 6544293208522752
    // leading 1 still at bit 52 → no normalization, exp stays 10
    exp_a=10; man_a=53'd6755399441055744;
    exp_b=5;  man_b=53'd6755399441055744;
    exp_res_exp=10; exp_res_man=53'd6544293208522752;
    #10; $display("T8:  %d %d | %d %d || %d %d || %d %d",exp_a,man_a,exp_b,man_b,res_exp,res_man,exp_res_exp,exp_res_man);

    // T9: difference of 1024 ULPs — still subnormal after full normalization, flush to 0
    exp_a=8;  man_a=53'd4503599627370496 + 1024;
    exp_b=8;  man_b=53'd4503599627370496;
    exp_res_exp=0; exp_res_man=0;
    #10; $display("T9:  %d %d | %d %d || %d %d || %d %d",exp_a,man_a,exp_b,man_b,res_exp,res_man,exp_res_exp,exp_res_man);

    // T10: 1.5×2^9 - 1.0×2^7 = 1.5×2^9 - 0.25×2^9 = 1.25×2^9
    // man_b>>2 = 1125899906842624; 6755399441055744-1125899906842624 = 5629499534213120
    // leading 1 at bit 52 → no shift, exp=9
    exp_a=9;  man_a=53'd6755399441055744;
    exp_b=7;  man_b=53'd4503599627370496;
    exp_res_exp=9; exp_res_man=53'd5629499534213120;
    #10; $display("T10: %d %d | %d %d || %d %d || %d %d",exp_a,man_a,exp_b,man_b,res_exp,res_man,exp_res_exp,exp_res_man);

    // T11: 2.0×2^9 - 1.0×2^9 = 1.0×2^9
    exp_a=9;  man_a=53'd9007199254740992;   // 2.0 (unnormalized)
    exp_b=9;  man_b=53'd4503599627370496;   // 1.0
    exp_res_exp=9; exp_res_man=53'd4503599627370496;
    #10; $display("T11: %d %d | %d %d || %d %d || %d %d",exp_a,man_a,exp_b,man_b,res_exp,res_man,exp_res_exp,exp_res_man);

    // T12: 1.0×2^10 - 1.0×2^8 = 1.0×2^10 - 0.25×2^10 = 0.75×2^10 = 1.5×2^9
    // man_b>>2 = 1125899906842624; 4503599627370496-1125899906842624 = 3377699720527872
    // leading 1 at bit 51 → lz_count=1, shift left 1: 6755399441055744, exp=10-1=9
    exp_a=10; man_a=53'd4503599627370496;
    exp_b=8;  man_b=53'd4503599627370496;
    exp_res_exp=9; exp_res_man=53'd6755399441055744;  // was WRONG in original TB
    #10; $display("T12: %d %d | %d %d || %d %d || %d %d",exp_a,man_a,exp_b,man_b,res_exp,res_man,exp_res_exp,exp_res_man);

    // T13: difference of 4 ULPs — subnormal, flush to 0
    exp_a=6;  man_a=53'd4503599627370500;
    exp_b=6;  man_b=53'd4503599627370496;
    exp_res_exp=0; exp_res_man=0;
    #10; $display("T13: %d %d | %d %d || %d %d || %d %d",exp_a,man_a,exp_b,man_b,res_exp,res_man,exp_res_exp,exp_res_man);

    // T14: 6e15×2^7 - 5e15×2^7 = 1e15×2^7
    // 1000000000000000 = 0x38D7EA4C68000 → leading 1 at bit 49 → lz_count=3
    // shift left 3: 8000000000000000, exp=7-3=4
    exp_a=7;  man_a=53'd6000000000000000;
    exp_b=7;  man_b=53'd5000000000000000;
    exp_res_exp=4; exp_res_man=53'd8000000000000000;  // was WRONG in original TB
    #10; $display("T14: %d %d | %d %d || %d %d || %d %d",exp_a,man_a,exp_b,man_b,res_exp,res_man,exp_res_exp,exp_res_man);

    // T15: 7e15×2^11 - 5e15×2^10 = 7e15×2^11 - 2.5e15×2^11 = 4.5e15×2^11
    // 4500000000000000 → leading 1 at bit 52 → no shift, exp=11
    exp_a=11; man_a=53'd7000000000000000;
    exp_b=10; man_b=53'd5000000000000000;
    exp_res_exp=10; exp_res_man=53'd9000000000000000; 
    #10; $display("T15: %d %d | %d %d || %d %d || %d %d",exp_a,man_a,exp_b,man_b,res_exp,res_man,exp_res_exp,exp_res_man);

    // T16: difference of 4 ULPs — subnormal, flush to 0
    exp_a=8;  man_a=53'd4503599627370500;
    exp_b=8;  man_b=53'd4503599627370496;
    exp_res_exp=0; exp_res_man=0;
    #10; $display("T16: %d %d | %d %d || %d %d || %d %d",exp_a,man_a,exp_b,man_b,res_exp,res_man,exp_res_exp,exp_res_man);

    // T17: 1.5×2^12 - 1.0×2^6 ≈ 1.5×2^12 (exp diff=6, man_b becomes negligible)
    // man_b>>6 = 70368744177664; 6755399441055744-70368744177664 = 6685030696878080
    // leading 1 still at bit 52, exp=12
    exp_a=12; man_a=53'd6755399441055744;
    exp_b=6;  man_b=53'd4503599627370496;
    exp_res_exp=12; exp_res_man=53'd6685030696878080;  // was WRONG in original TB
    #10; $display("T17: %d %d | %d %d || %d %d || %d %d",exp_a,man_a,exp_b,man_b,res_exp,res_man,exp_res_exp,exp_res_man);

    // T18: equal operands → zero
    exp_a=9;  man_a=53'd6000000000000000;
    exp_b=9;  man_b=53'd6000000000000000;
    exp_res_exp=0; exp_res_man=0;
    #10; $display("T18: %d %d | %d %d || %d %d || %d %d",exp_a,man_a,exp_b,man_b,res_exp,res_man,exp_res_exp,exp_res_man);

    // T19: 1.5×2^7 - 1.25×2^7 = 0.25×2^7 = 1.0×2^5
    // diff=1125899906842624 → leading 1 at bit 50 → lz_count=2, shift left 2
    // 4503599627370496, exp=7-2=5
    exp_a=7;  man_a=53'd6755399441055744;
    exp_b=7;  man_b=53'd5629499534213120;
    exp_res_exp=5; exp_res_man=53'd4503599627370496;  // was WRONG (exp=6) in original TB
    #10; $display("T19: %d %d | %d %d || %d %d || %d %d",exp_a,man_a,exp_b,man_b,res_exp,res_man,exp_res_exp,exp_res_man);

    // T20: 1.5×2^10 - (1.5-1ulp)×2^9
    // man_b=6755399441055743, after >>1 with truncation = 3377699720527871
    // 6755399441055744 - 3377699720527871 = 3377699720527873
    // leading 1 at bit 51 → lz_count=1, shift left 1: 6755399441055746, exp=9
    exp_a=10; man_a=53'd6755399441055744;
    exp_b=9;  man_b=53'd6755399441055743;
    exp_res_exp=9; exp_res_man=53'd6755399441055746;  // was WRONG in original TB
    #10; $display("T20: %d %d | %d %d || %d %d || %d %d",exp_a,man_a,exp_b,man_b,res_exp,res_man,exp_res_exp,exp_res_man);

    // T21: difference of 2048 ULPs — subnormal, flush to 0
    exp_a=10; man_a=53'd4503599627370496 + 2048;
    exp_b=10; man_b=53'd4503599627370496;
    exp_res_exp=0; exp_res_man=0;
    #10; $display("T21: %d %d | %d %d || %d %d || %d %d",exp_a,man_a,exp_b,man_b,res_exp,res_man,exp_res_exp,exp_res_man);

    // T22: 7e15×2^9 - 6e15×2^8 = 7e15×2^9 - 3e15×2^9 = 4e15×2^9
    // 4000000000000000 → leading 1 at bit 51 → lz_count=1
    // shift left 1: 8000000000000000, exp=9-1=8
    exp_a=9;  man_a=53'd7000000000000000;
    exp_b=8;  man_b=53'd6000000000000000;
    exp_res_exp=8; exp_res_man=53'd8000000000000000;  // was WRONG in original TB
    #10; $display("T22: %d %d | %d %d || %d %d || %d %d",exp_a,man_a,exp_b,man_b,res_exp,res_man,exp_res_exp,exp_res_man);

    // T23: difference of 2 ULPs — subnormal, flush to 0
    exp_a=6;  man_a=53'd4503599627370497;
    exp_b=6;  man_b=53'd4503599627370495;
    exp_res_exp=0; exp_res_man=0;
    #10; $display("T23: %d %d | %d %d || %d %d || %d %d",exp_a,man_a,exp_b,man_b,res_exp,res_man,exp_res_exp,exp_res_man);

    // T24: 8e15×2^12 - 7e15×2^11 = 8e15×2^12 - 3.5e15×2^12 = 4.5e15×2^12
    // 4500000000000000 → leading 1 at bit 52 → no shift, exp=12
    exp_a=12; man_a=53'd8000000000000000;
    exp_b=11; man_b=53'd7000000000000000;
    exp_res_exp=11; exp_res_man=53'd9000000000000000;
    #10; $display("T24: %d %d | %d %d || %d %d || %d %d",exp_a,man_a,exp_b,man_b,res_exp,res_man,exp_res_exp,exp_res_man);

    // T25: difference of 1 ULP — subnormal, flush to 0
    exp_a=8;  man_a=53'd6755399441055744;
    exp_b=8;  man_b=53'd6755399441055743;
    exp_res_exp=0; exp_res_man=0;
    #10; $display("T25: %d %d | %d %d || %d %d || %d %d",exp_a,man_a,exp_b,man_b,res_exp,res_man,exp_res_exp,exp_res_man);
    // -------------------------------------------------------
    // T26: same exp, result is exactly 1.0
    // 1.5 x 2^3 - 0.5 x 2^3 = 1.0 x 2^3
    // man_a=1.5=6755399441055744, man_b=0.5->not normalized
    // Use: 1.5 x 2^3 - 1.0 x 2^2 = aligned: man_b>>1=2251799813685248
    // diff = 6755399441055744 - 2251799813685248 = 4503599627370496
    // leading 1 at bit 52 -> lz_count=0, exp=3
    // -------------------------------------------------------
    exp_a=3;  man_a=53'd6755399441055744;   // 1.5
    exp_b=2;  man_b=53'd4503599627370496;   // 1.0
    exp_res_exp=3; exp_res_man=53'd4503599627370496;
    #10; $display("T26: %d %d | %d %d || %d %d || %d %d",
        exp_a,man_a,exp_b,man_b,res_exp,res_man,exp_res_exp,exp_res_man);

    // -------------------------------------------------------
    // T27: result needs exactly 3-bit left shift
    // 1.125 x 2^5 - 1.0 x 2^5 = 0.125 x 2^5 = 1.0 x 2^2
    // 1.125 x 2^52 = 2^52 + 2^49 = 4503599627370496 + 562949953421312
    //              = 5066549580791808
    // diff = 5066549580791808 - 4503599627370496 = 562949953421312
    // 562949953421312 = 2^49 -> leading 1 at bit 49 -> lz_count=3
    // shift left 3: 2^52 = 4503599627370496, exp=5-3=2
    // -------------------------------------------------------
    exp_a=5;  man_a=53'd5066549580791808;
    exp_b=5;  man_b=53'd4503599627370496;
    exp_res_exp=2; exp_res_man=53'd4503599627370496;
    #10; $display("T27: %d %d | %d %d || %d %d || %d %d",
        exp_a,man_a,exp_b,man_b,res_exp,res_man,exp_res_exp,exp_res_man);

    // -------------------------------------------------------
    // T28: result needs exactly 4-bit left shift
    // diff = 2^48 = 281474976710656 -> lz_count=4
    // man_a = 2^52 + 2^48 = 4503599627370496 + 281474976710656 = 4785074604081152
    // man_b = 2^52
    // shift left 4: 2^52, exp = 6-4=2
    // -------------------------------------------------------
    exp_a=6;  man_a=53'd4785074604081152;
    exp_b=6;  man_b=53'd4503599627370496;
    exp_res_exp=2; exp_res_man=53'd4503599627370496;
    #10; $display("T28: %d %d | %d %d || %d %d || %d %d",
        exp_a,man_a,exp_b,man_b,res_exp,res_man,exp_res_exp,exp_res_man);

    // -------------------------------------------------------
    // T29: result needs exactly 8-bit left shift
    // diff = 2^44 -> lz_count=8
    // man_a = 2^52 + 2^44 = 4503599627370496 + 17592186044416 = 4521191813414912
    // shift left 8: 2^52, exp=9-8=1
    // -------------------------------------------------------
    exp_a=9;  man_a=53'd4521191813414912;
    exp_b=9;  man_b=53'd4503599627370496;
    exp_res_exp=1; exp_res_man=53'd4503599627370496;
    #10; $display("T29: %d %d | %d %d || %d %d || %d %d",
        exp_a,man_a,exp_b,man_b,res_exp,res_man,exp_res_exp,exp_res_man);

    // -------------------------------------------------------
    // T30: large exponent difference (diff=10), subtrahend ~= 0 after shift
    // man_a=1.5 x 2^20, man_b=1.5 x 2^10
    // man_b >> 10 = 6755399441055744>>10 = 6597069766656 (negligible)
    // diff = 6755399441055744 - 6597069766656 = 6748802371289088
    // leading 1 at bit 52 -> lz_count=0, exp=20
    // 6748802371289088: bit52=1 (>=2^52=4503599627370496) confirmed
    // -------------------------------------------------------
    exp_a=20; man_a=53'd6755399441055744;
    exp_b=10; man_b=53'd6755399441055744;
    exp_res_exp=20; exp_res_man=53'd6748802371289088;
    #10; $display("T30: %d %d | %d %d || %d %d || %d %d",
        exp_a,man_a,exp_b,man_b,res_exp,res_man,exp_res_exp,exp_res_man);

    // -------------------------------------------------------
    // T31: result = 1.5 (common normalized result)
    // 1.75 x 2^10 - 1.25 x 2^9
    // aligned: man_b>>1 = 5629499534213120>>1 = 2819749767106560
    // diff = 7881299347898368 - 2819749767106560 = 5061549580791808
    // 5061549580791808 = 0x0011F80000000000
    // bit52=1, bit51=0, bit50=0, bit49=1... leading 1 at bit52 -> lz_count=0
    // exp=10
    // -------------------------------------------------------
    exp_a=10; man_a=53'd7881299347898368;   // 1.75
    exp_b=9;  man_b=53'd5629499534213120;   // 1.25
    exp_res_exp=10; exp_res_man=53'd5061549580791808;
    #10; $display("T31: %d %d | %d %d || %d %d || %d %d",
        exp_a,man_a,exp_b,man_b,res_exp,res_man,exp_res_exp,exp_res_man);

    // -------------------------------------------------------
    // T32: both operands same, different exponent=1 apart
    // 1.0 x 2^5 - 1.0 x 2^4 = 0.5 x 2^5 = 1.0 x 2^4
    // aligned: man_b>>1 = 4503599627370496>>1 = 2251799813685248
    // diff = 4503599627370496 - 2251799813685248 = 2251799813685248
    // 2251799813685248 = 2^51 -> lz_count=1, exp=5-1=4
    // shifted: 2^52 = 4503599627370496
    // -------------------------------------------------------
    exp_a=5;  man_a=53'd4503599627370496;   // 1.0
    exp_b=4;  man_b=53'd4503599627370496;   // 1.0
    exp_res_exp=4; exp_res_man=53'd4503599627370496;
    #10; $display("T32: %d %d | %d %d || %d %d || %d %d",
        exp_a,man_a,exp_b,man_b,res_exp,res_man,exp_res_exp,exp_res_man);

    // -------------------------------------------------------
    // T33: exponent diff=3, result normalized without shift
    // 1.0 x 2^10 - 1.0 x 2^7
    // man_b>>3 = 4503599627370496>>3 = 562949953421312
    // diff = 4503599627370496 - 562949953421312 = 3940649673949184
    // 3940649673949184 = 0x000E000000000000
    // bit52=0, bit51=1 -> lz_count=1, exp=10-1=9
    // shifted left 1: 7881299347898368 = 0x001C000000000000
    // -------------------------------------------------------
    exp_a=10; man_a=53'd4503599627370496;
    exp_b=7;  man_b=53'd4503599627370496;
    exp_res_exp=9; exp_res_man=53'd7881299347898368;
    #10; $display("T33: %d %d | %d %d || %d %d || %d %d",
        exp_a,man_a,exp_b,man_b,res_exp,res_man,exp_res_exp,exp_res_man);

    // -------------------------------------------------------
    // T34: 1.75 - 1.5 = 0.25, needs 2-bit shift
    // same exp=8
    // diff = 7881299347898368 - 6755399441055744 = 1125899906842624
    // 1125899906842624 = 2^50 -> lz_count=2, exp=8-2=6
    // shifted: 2^52 = 4503599627370496
    // -------------------------------------------------------
    exp_a=8;  man_a=53'd7881299347898368;   // 1.75
    exp_b=8;  man_b=53'd6755399441055744;   // 1.5
    exp_res_exp=6; exp_res_man=53'd4503599627370496;
    #10; $display("T34: %d %d | %d %d || %d %d || %d %d",
        exp_a,man_a,exp_b,man_b,res_exp,res_man,exp_res_exp,exp_res_man);

    // -------------------------------------------------------
    // T35: 1.25 - 1.0 = 0.25, needs 2-bit shift
    // diff = 5629499534213120 - 4503599627370496 = 1125899906842624 = 2^50
    // lz_count=2, exp=15-2=13
    // -------------------------------------------------------
    exp_a=15; man_a=53'd5629499534213120;   // 1.25
    exp_b=15; man_b=53'd4503599627370496;   // 1.0
    exp_res_exp=13; exp_res_man=53'd4503599627370496;
    #10; $display("T35: %d %d | %d %d || %d %d || %d %d",
        exp_a,man_a,exp_b,man_b,res_exp,res_man,exp_res_exp,exp_res_man);

    // -------------------------------------------------------
    // T36: exponent diff=2, larger minus smaller
    // 1.0 x 2^6 - 1.0 x 2^4 = 4.0 - 1.0... wait these are mantissas not actual values
    // man_b>>2 = 4503599627370496>>2 = 1125899906842624
    // diff = 4503599627370496 - 1125899906842624 = 3377699720527872
    // 3377699720527872: leading 1 at bit 51 -> lz_count=1, exp=6-1=5
    // shifted: 6755399441055744
    // -------------------------------------------------------
    exp_a=6;  man_a=53'd4503599627370496;
    exp_b=4;  man_b=53'd4503599627370496;
    exp_res_exp=5; exp_res_man=53'd6755399441055744;
    #10; $display("T36: %d %d | %d %d || %d %d || %d %d",
        exp_a,man_a,exp_b,man_b,res_exp,res_man,exp_res_exp,exp_res_man);

    // -------------------------------------------------------
    // T37: 2.0 - 1.75 = 0.25, needs 2-bit shift
    // man_a=9007199254740992 (2.0 unnorm), man_b=7881299347898368 (1.75)
    // diff = 9007199254740992 - 7881299347898368 = 1125899906842624 = 2^50
    // lz_count=2, exp=5-2=3
    // -------------------------------------------------------
    // exp_a=5;  man_a=53'd9007199254740992;
    // exp_b=5;  man_b=53'd7881299347898368;
    // exp_res_exp=3; exp_res_man=53'd4503599627370496;
    // #10; $display("T37: %d %d | %d %d || %d %d || %d %d",
    //     exp_a,man_a,exp_b,man_b,res_exp,res_man,exp_res_exp,exp_res_man);
    $display("T37 Bit overflow for 53bits");
    // -------------------------------------------------------
    // T38: exponent diff=1, result already normalized
    // 1.75 x 2^7 - 1.5 x 2^6
    // man_b>>1 = 6755399441055744>>1 = 3377699720527872
    // diff = 7881299347898368 - 3377699720527872 = 4503599627370496 = 2^52
    // lz_count=0, exp=7
    // -------------------------------------------------------
    exp_a=7;  man_a=53'd7881299347898368;   // 1.75
    exp_b=6;  man_b=53'd6755399441055744;   // 1.5
    exp_res_exp=7; exp_res_man=53'd4503599627370496;
    #10; $display("T38: %d %d | %d %d || %d %d || %d %d",
        exp_a,man_a,exp_b,man_b,res_exp,res_man,exp_res_exp,exp_res_man);

    // -------------------------------------------------------
    // T39: exp diff=1, result needs 1-bit shift
    // 1.5 x 2^4 - 1.25 x 2^3
    // man_b>>1 = 5629499534213120>>1 = 2819749767106560
    // diff = 6755399441055744 - 2819749767106560 = 3935649673949184
    // 3935649673949184 = 0x000DF80000000000
    // bit52=0,bit51=1 -> lz_count=1, exp=4-1=3
    // shifted left 1: 7871299347898368
    // let me recompute: 3935649673949184 * 2 = 7871299347898368
    // -------------------------------------------------------
    exp_a=4;  man_a=53'd6755399441055744;   // 1.5
    exp_b=3;  man_b=53'd5629499534213120;   // 1.25
    exp_res_exp=3; exp_res_man=53'd7871299347898368;
    #10; $display("T39: %d %d | %d %d || %d %d || %d %d",
        exp_a,man_a,exp_b,man_b,res_exp,res_man,exp_res_exp,exp_res_man);

    // -------------------------------------------------------
    // T40: exp underflow guard - lz_count would exceed exp
    // exp_a=exp_b=2, diff=2^49 -> lz_count=3, 3>2 -> exp underflows
    // man_a = 2^52+2^49 = 4503599627370496+562949953421312 = 5066549580791808
    // diff = 562949953421312 = 2^49 -> lz_count=3
    // {5'b0,3} = 3 > exp=2 -> res_exp=0, res_man=0 (flush)
    // -------------------------------------------------------
    exp_a=2;  man_a=53'd5066549580791808;
    exp_b=2;  man_b=53'd4503599627370496;
    exp_res_exp=0; exp_res_man=0;
    #10; $display("T40: %d %d | %d %d || %d %d || %d %d",
        exp_a,man_a,exp_b,man_b,res_exp,res_man,exp_res_exp,exp_res_man);

    // -------------------------------------------------------
    // T41: lz_count exactly equals exp (boundary, exp becomes 0)
    // exp=3, diff=2^49 -> lz_count=3, 3==3 -> exp=3-3=0
    // man_a=2^52+2^49, man_b=2^52, same as T40 but exp=3
    // Result: 2^52 at exp=0 (valid normalized result at exp=0)
    // -------------------------------------------------------
    exp_a=3;  man_a=53'd5066549580791808;
    exp_b=3;  man_b=53'd4503599627370496;
    exp_res_exp=0; exp_res_man=53'd4503599627370496;
    #10; $display("T41: %d %d | %d %d || %d %d || %d %d",
        exp_a,man_a,exp_b,man_b,res_exp,res_man,exp_res_exp,exp_res_man);

    // -------------------------------------------------------
    // T42: exp diff large enough that aligned man_b = 0
    // man_b >> 53 = 0 (any mantissa shifted 53+ becomes 0)
    // exp diff = 53: man_b completely zeroed
    // result = man_a unchanged, exp=exp_a
    // -------------------------------------------------------
    exp_a=60; man_a=53'd6755399441055744;
    exp_b=7;  man_b=53'd9007199254740992;
    exp_res_exp=60; exp_res_man=53'd6755399441055744;
    #10; $display("T42: %d %d | %d %d || %d %d || %d %d",
        exp_a,man_a,exp_b,man_b,res_exp,res_man,exp_res_exp,exp_res_man);

    // -------------------------------------------------------
    // T43: 1.875 - 1.75 = 0.125 needs 3-bit shift
    // 1.875 = 1+0.5+0.25+0.125 = 2^52+2^51+2^50+2^49
    //       = 4503599627370496+2251799813685248+1125899906842624+562949953421312
    //       = 8444249301363680  -- let me sum carefully:
    //         4503599627370496
    //        +2251799813685248 = 6755399441055744
    //        +1125899906842624 = 7881299347898368
    //        +562949953421312  = 8444249301319680
    // 1.75 = 7881299347898368
    // diff = 8444249301319680 - 7881299347898368 = 562949953421312 = 2^49
    // lz_count=3, exp=10-3=7, shifted: 2^52
    // -------------------------------------------------------
    exp_a=10; man_a=53'd8444249301319680;   // 1.875
    exp_b=10; man_b=53'd7881299347898368;   // 1.75
    exp_res_exp=7; exp_res_man=53'd4503599627370496;
    #10; $display("T43: %d %d | %d %d || %d %d || %d %d",
        exp_a,man_a,exp_b,man_b,res_exp,res_man,exp_res_exp,exp_res_man);

    // -------------------------------------------------------
    // T44: b > a, subtractor takes absolute value
    // man_b > man_a, same exp
    // 1.5 - 1.25 = 0.25 -> 2-bit shift (same as T35 but reversed inputs)
    // -------------------------------------------------------
    exp_a=8;  man_a=53'd5629499534213120;   // 1.25  <- smaller
    exp_b=8;  man_b=53'd6755399441055744;   // 1.5   <- larger
    exp_res_exp=6; exp_res_man=53'd4503599627370496;
    #10; $display("T44: %d %d | %d %d || %d %d || %d %d",
        exp_a,man_a,exp_b,man_b,res_exp,res_man,exp_res_exp,exp_res_man);

    // -------------------------------------------------------
    // T45: b > a AND exp_b > exp_a, subtractor takes abs value
    // man_a=1.0 x 2^5, man_b=1.5 x 2^6
    // aligned: man_a>>1 = 2251799813685248
    // diff = 6755399441055744 - 2251799813685248 = 4503599627370496
    // lz_count=0, exp=6
    // -------------------------------------------------------
    exp_a=5;  man_a=53'd4503599627370496;   // 1.0
    exp_b=6;  man_b=53'd6755399441055744;   // 1.5
    exp_res_exp=6; exp_res_man=53'd4503599627370496;
    #10; $display("T45: %d %d | %d %d || %d %d || %d %d",
        exp_a,man_a,exp_b,man_b,res_exp,res_man,exp_res_exp,exp_res_man);

    // -------------------------------------------------------
    // T46: high exponents, no normalization needed
    // 1.75 x 2^100 - 1.5 x 2^100 = 0.25 x 2^100 = 1.0 x 2^98
    // diff = 7881299347898368 - 6755399441055744 = 1125899906842624 = 2^50
    // lz_count=2, exp=100-2=98
    // -------------------------------------------------------
    exp_a=100; man_a=53'd7881299347898368;
    exp_b=100; man_b=53'd6755399441055744;
    exp_res_exp=98; exp_res_man=53'd4503599627370496;
    #10; $display("T46: %d %d | %d %d || %d %d || %d %d",
        exp_a,man_a,exp_b,man_b,res_exp,res_man,exp_res_exp,exp_res_man);

    // -------------------------------------------------------
    // T47: 1.5 - 1.0 at large exponent (same as T1 but exp=1000)
    // diff = 6755399441055744 - 4503599627370496 = 2251799813685248 = 2^51
    // lz_count=1, exp=1000-1=999
    // -------------------------------------------------------
    exp_a=11'd1000; man_a=53'd6755399441055744;
    exp_b=11'd1000; man_b=53'd4503599627370496;
    exp_res_exp=999; exp_res_man=53'd4503599627370496;
    #10; $display("T47: %d %d | %d %d || %d %d || %d %d",
        exp_a,man_a,exp_b,man_b,res_exp,res_man,exp_res_exp,exp_res_man);

    // -------------------------------------------------------
    // T48: result mantissa has many significant bits
    // man_a = 2^52 + 2^51 + 2^48 = 4503599627370496+2251799813685248+281474976710656
    //       = 7036874417766400
    // man_b = 2^52 + 2^51 = 6755399441055744
    // diff = 7036874417766400 - 6755399441055744 = 281474976710656 = 2^48
    // lz_count=4, exp=20-4=16
    // shifted: 2^52
    // -------------------------------------------------------
    exp_a=20; man_a=53'd7036874417766400;
    exp_b=20; man_b=53'd6755399441055744;
    exp_res_exp=16; exp_res_man=53'd4503599627370496;
    #10; $display("T48: %d %d | %d %d || %d %d || %d %d",
        exp_a,man_a,exp_b,man_b,res_exp,res_man,exp_res_exp,exp_res_man);

    // -------------------------------------------------------
    // T49: exp diff=1, man_b slightly larger -> b wins alignment
    // 1.0 x 2^6 - 1.75 x 2^5
    // aligned: man_a stays, man_b>>1 = 7881299347898368>>1 = 3940649673949184
    // diff = 4503599627370496 - 3940649673949184 = 562949953421312 = 2^49
    // lz_count=3, exp=6-3=3
    // shifted: 2^52
    // -------------------------------------------------------
    exp_a=6;  man_a=53'd4503599627370496;   // 1.0
    exp_b=5;  man_b=53'd7881299347898368;   // 1.75
    exp_res_exp=3; exp_res_man=53'd4503599627370496;
    #10; $display("T49: %d %d | %d %d || %d %d || %d %d",
        exp_a,man_a,exp_b,man_b,res_exp,res_man,exp_res_exp,exp_res_man);

    // -------------------------------------------------------
    // T50: result has leading 1 at bit 52 exactly (no shift)
    // man_a = 2^52 + 2^51 = 6755399441055744 (1.5)
    // man_b = 2^51         = 2251799813685248
    // diff  = 4503599627370496 = 2^52 -> lz_count=0, exp=5
    // -------------------------------------------------------
    exp_a=5;  man_a=53'd6755399441055744;
    exp_b=5;  man_b=53'd2251799813685248;
    exp_res_exp=5; exp_res_man=53'd4503599627370496;
    #10; $display("T50: %d %d | %d %d || %d %d || %d %d",
        exp_a,man_a,exp_b,man_b,res_exp,res_man,exp_res_exp,exp_res_man);

    $finish;
end
endmodule
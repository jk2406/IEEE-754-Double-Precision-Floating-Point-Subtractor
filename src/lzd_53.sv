`timescale 1ns/1ps
module lzd_53 (
    input  logic [52:0] in,
    output logic [5:0]  lz_count,
    output logic        valid,
    output logic all_zero
);
    logic [6:0] block_zero;
    logic [2:0] block_lz [6:0];

    genvar i;
    generate
        for (i = 0; i < 6; i = i + 1) begin : blk
            lzd_8 u (
                .in       (in[52 - i*8 -: 8]),
                .lz       (block_lz[i]),
                .all_zero (block_zero[i])
            );
        end
    endgenerate
    // last 5-bit block
    assign block_zero[6] = (in[4:0] == 5'b00000);
    assign block_lz[6]   = in[4] ? 3'd0 :
                           in[3] ? 3'd1 :
                           in[2] ? 3'd2 :
                           in[1] ? 3'd3 :
                           in[0] ? 3'd4:3'd0;
    integer k;
    logic[5:0] temp;
    logic[2:0] out_prior_encod;
    logic valid_pen;


    always_comb begin
        lz_count = 6'd53;
        valid    = 1'b0;
        temp     = 0;
        all_zero = 0;

        if (!block_zero[0]) begin
            k        = 0;
            temp     = {3'b000, block_lz[0]};
            lz_count = temp;
            valid    = 1'b1;
        end
        else if (!block_zero[1]) begin
            k        = 1;
            temp     = {3'b000, block_lz[1]};
            lz_count = 6'd8  + temp;
            valid    = 1'b1;
        end
        else if (!block_zero[2]) begin
            k        = 2;
            temp     = {3'b000, block_lz[2]};
            lz_count = 6'd16 + temp;
            valid    = 1'b1;
        end
        else if (!block_zero[3]) begin
            k        = 3;
            temp     = {3'b000, block_lz[3]};
            lz_count = 6'd24 + temp;
            valid    = 1'b1;
        end
        else if (!block_zero[4]) begin
            k        = 4;
            temp     = {3'b000, block_lz[4]};
            lz_count = 6'd32 + temp;
            valid    = 1'b1;
        end
        else if (!block_zero[5]) begin
            k        = 5;
            temp     = {3'b000, block_lz[5]};
            lz_count = 6'd40 + temp;
            valid    = 1'b1;
        end
        else if (!block_zero[6]) begin
            k        = 6;
            temp     = {3'b000, block_lz[6]};
            lz_count = 6'd48 + temp;
            valid    = 1'b1;
        end
        else begin
            all_zero = 1'b1;
            k        = 0;
            lz_count = 6'd53;
            valid    = 1'b0;
        end
    end  
endmodule
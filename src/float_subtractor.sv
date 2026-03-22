`timescale 1ns/1ps
module float_subtractor (
    input logic[10:0] exp_a,
    input logic[10:0] exp_b,
    input logic[52:0] man_a,
    input logic[52:0] man_b,
    output logic[52:0] res_man,
    output logic[10:0] res_exp
);
logic[60:0] temp_man_a,temp_man_b;
logic[60:0] temp_res_man;
logic[10:0] temp_res_exp;
logic guard_post,rounding_post,sticky_post;
logic[60:0] aligned_a, aligned_b;
always_comb begin 
    temp_man_a = {man_a,8'b00000000};
    temp_man_b = {man_b,8'b00000000};
    if (exp_a>exp_b) begin
        aligned_a  = temp_man_a;
        aligned_b  = temp_man_b >> (exp_a - exp_b);
        temp_res_exp = exp_a;
    end
    else begin
        aligned_a  = temp_man_a >> (exp_b - exp_a);
        aligned_b  = temp_man_b;
        temp_res_exp = exp_b;
    end
    if (aligned_a > aligned_b)
        temp_res_man = aligned_a - aligned_b;
    else
        temp_res_man = aligned_b - aligned_a;
    

end
logic[5:0] lz_count;
logic valid;
logic all_zero;
lzd_53 lzd(
    .in(temp_res_man[60:8]),
    .lz_count(lz_count),
    .valid(valid),
    .all_zero(all_zero)
);
logic[115:0] shifted;
logic[60:0] temp_res_man2;
logic[10:0] temp_res_exp2;
logic[60:0] shifted_temp_res_man2;
logic[7:0] rounding_bits;
always_comb begin
    rounding_bits = temp_res_man[7:0];
    if(valid&!all_zero)begin
        // $display("\nvalid=%b exp_a=%b\n",valid,exp_a);
        // $display("\nlz_count=%b\n",lz_count);
        shifted = { temp_res_man,55'b0} << lz_count;

        temp_res_man2= temp_res_man<<lz_count;
        // $display("\ntemp_res_man = %d,temp_res_man2=%d\n",temp_res_man,temp_res_man2);
        if ({5'b00000,lz_count}>temp_res_exp) begin
            temp_res_exp2 = 0;
            temp_res_man2 = 0; 
        end
        else begin
            temp_res_exp2 = (temp_res_man==0)?0:(temp_res_exp-{5'b00000,lz_count});
        end
        
        guard_post = rounding_bits[7];
        rounding_post = rounding_bits[6];
        sticky_post = |rounding_bits[5:0];
        if (guard_post & (rounding_post | sticky_post | (temp_res_man2[8] & ~rounding_post & ~sticky_post))) begin
            temp_res_man2[60:8] = temp_res_man2[60:8] + 1;
            if (temp_res_man2[60]==1) begin
                shifted_temp_res_man2 =  temp_res_man2>>1;
                temp_res_exp2 = temp_res_exp2+1;
            end
            else begin
                shifted_temp_res_man2 = temp_res_man2;
            end
        end
        else begin
            shifted_temp_res_man2 = temp_res_man2;
        end
        // $display("\nAfter rounding_post temp_res_man2 = %b\n",temp_res_man2);
        res_man = shifted_temp_res_man2[60:8];
        res_exp = temp_res_exp2;
    end
    else  begin
        res_man = 0;
        res_exp = 0;
        shifted = 0;
        guard_post =0;
        rounding_post=0;
        sticky_post=0;
        temp_res_exp2=0;
        temp_res_man2=0;
        shifted_temp_res_man2 = 0;
    end

  
end

endmodule
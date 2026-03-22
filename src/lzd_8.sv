`timescale 1ns/1ps
module lzd_8 (
    input  logic [7:0] in,
    output logic [2:0] lz,
    output logic       all_zero
);
    always_comb begin
        all_zero = (in == 8'b0);
        casez (in)
            8'b1???????: lz = 3'd0;
            8'b01??????: lz = 3'd1;
            8'b001?????: lz = 3'd2;
            8'b0001????: lz = 3'd3;
            8'b00001???: lz = 3'd4;
            8'b000001??: lz = 3'd5;
            8'b0000001?: lz = 3'd6;
            8'b00000001: lz = 3'd7;
            default:     lz = 3'd0;
        endcase
    end
endmodule
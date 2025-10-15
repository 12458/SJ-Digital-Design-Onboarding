/*
* Module describing a 32-bit ripple carry adder, with no carry output or input
*/
module adder32 import calculator_pkg::*; (
    input logic [DATA_W - 1 : 0] a_i,
    input logic [DATA_W - 1 : 0] b_i,
    output logic [DATA_W - 1 : 0] sum_o
);

    // TODO: use a generate block to chain together 32 full adders. 
    // Imagine you are connecting 32 single-bit adder modules together. 

    // https://www.chipverify.com/verilog/verilog-generate-block

    logic [DATA_W:0] carry;

    genvar i;

    generate
        for (i = 0; i < DATA_W; i = i + 1) begin : gen_rca
            full_adder fa1 (
                .a (a_i[i]),
                .b (b_i[i]),
                .cin (carry[i]),
                .s (sum_o[i]),
                .cout(carry[i] + 1)
            );
        end
    endgenerate

endmodule
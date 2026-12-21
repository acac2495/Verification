module alu #(parameter DW = 8, OW = 4) (clk, rst, opcode, in1, in2, out, in_valid, out_valid, in_ready);
    
    input logic clk, rst, in_valid;
    input logic [DW-1:0] in1, in2;
    input logic [OW-1:0] opcode;

    output logic [DW-1:0] out;
    output logic out_valid;
    output logic in_ready;

    logic [DW-1:0] r1, r2;
    logic [OW-1:0] op;
    logic busy;
    logic [DW-1:0] res;

    assign in_ready = ~busy;

    always @(posedge clk) begin
        if(rst) begin
            r1 <= 0;
            r2 <= 0;
            op <= 0;
            busy <= 0;
            out <= 0;
            out_valid <= 0;
        end
        else begin
            if(in_valid && in_ready) begin
                r1 <= in1;
                r2 <= in2;
                op <= opcode;
                busy <= 1;
            end
            else if(busy) begin
                busy <= 0;
                out <= res;
            end
            out_valid <= busy;
        end
    end

    always @(*) begin
        case(op)
            4'b0000 : res = r1 + r2;
            4'b0001 : res = r1 - r2;
            4'b0010 : res = r1 * r2;
            4'b0011 : res = r1 & r2;
            4'b0100 : res = r1 | r2;
            4'b0101 : res = r1 ^ r2;
            4'b0110 : res = r1 << r2;
            4'b0111 : res = r1 >> r2;
            default : res = r1 + r2;
        endcase
    end
endmodule
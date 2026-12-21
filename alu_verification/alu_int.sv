parameter OW = 4;
parameter DW = 8;

interface alu_if(input logic clk);
    logic rst, in_valid, out_valid, in_ready;
    logic [DW-1:0] in1, in2, out;
    logic [OW-1:0] opcode;

    clocking cb @(posedge clk);
        default input #1 output #1;
        output rst, in_valid, in1, in2, opcode;
        output out, in_ready, out_valid;
    endclocking

    clocking mcb @(posedge clk);
        default input #1;
        input in1, in2, out, opcode, rst, in_valid, out_valid, in_ready;
    endclocking
endinterface
interface arb_if(input logic clk);
    logic [1:0] req;
    logic [1:0] gnt;
    logic rst;
endinterface

module arbiter(arb_if arb);
    always @(posedge arb.clk) begin
        if(arb.rst) begin
            arb.gnt <= 0;
        end
        else begin
            if(arb.req[0]) begin
                arb.gnt <= 2'b01;
            end
            else if(arb.req[1]) begin
                arb.gnt <= 2'b10;
            end
            else begin
                arb.gnt <= 0;
            end
        end
    end
endmodule

module arbiter_tb(arb_if arb);
    initial begin
        @(posedge arb.clk);
        arb.rst = 1;
        @(posedge arb.clk);
        arb.rst = 0;
        repeat(2) begin
            @(posedge arb.clk);
            arb.req = 2'b01;
            repeat(2) @(posedge arb.clk);
            if(arb.gnt != 2'b01) begin
                $display("Error: Expected gnt = 2'b01, got gnt = %b", arb.gnt);
            end
            @(posedge arb.clk);
            arb.req = 2'b10;
            repeat(2) @(posedge arb.clk);
            if(arb.gnt != 2'b10) begin
                $display("Error: Expected gnt = 2'b10, got gnt = %b", arb.gnt);
            end
            @(posedge arb.clk);
            arb.req = 2'b00;
            repeat(2) @(posedge arb.clk);
            if(arb.gnt != 2'b00) begin
                $display("Error: Expected gnt = 2'b00, got gnt = %b", arb.gnt);
            end 
        end
    end
endmodule

module top;
    logic clk;
    always #5 clk = ~clk;
    initial begin
        clk = 0;
    end

    arb_if arb(clk);
    arbiter arb_inst(arb);
    arbiter_tb tb(arb);
endmodule
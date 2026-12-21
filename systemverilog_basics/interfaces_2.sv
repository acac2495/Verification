interface arb_if(input logic clk);
    logic [1:0] req;
    logic [1:0] gnt;
    logic rst;

    clocking CB @(posedge clk);
        output req, rst;
        input gnt;
    endclocking

    modport TEST(clocking CB);
    modport DUT(input clk, req, rst, output gnt);
    modport MONITOR(input clk, req, gnt, rst);
endinterface

module arbiter(arb_if.DUT arb);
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

module tb(arb_if.TEST arb);
    initial begin
        @(arb.CB);
        arb.CB.rst <= 1;
        @(arb.CB);
        arb.CB.rst <= 0;
        repeat(2) begin
            @(arb.CB);
            arb.CB.req <= 2'b01;
            repeat(2) @(arb.CB);
            @(arb.CB);
            arb.CB.req <= 2'b10;
            repeat(2) @(arb.CB);
            @(arb.CB);
            arb.CB.req <= 2'b00;
            repeat(2) @(arb.CB);
        end
        $finish;
    end
endmodule

module monitor(arb_if.MONITOR arb);
    always @(posedge arb.req[0]) begin
        $display("@%0t: Request 0 asserted", $time);
        @(posedge arb.gnt[0]);
        $display("@%0t: Grant 0 asserted", $time);
    end
    always @(posedge arb.req[1]) begin
        $display("@%0t: Request 1 asserted", $time);
        @(posedge arb.gnt[1]);
        $display("@%0t: Grant 1 asserted", $time);
    end
endmodule

module top;
    logic clk;
    always #5 clk = ~clk;
    initial begin
        clk = 0;
    end

    arb_if arb(clk);
    arbiter arbiter(arb.DUT);
    tb tb(arb.TEST);
    monitor monitor(arb.MONITOR);
endmodule
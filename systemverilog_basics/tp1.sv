`define SV_RAND_CHECK(r) \
    do begin \
        if(!(r)) begin \
            $display("Randomization failed"); \
            $finish; \
        end \
        else begin \
            $display("Randomization successful");
        end \
    end while(0) \

class Packet;
    rand bit [31:0] src, dst;
    rand bit [31:0] data [8];
    randc bit [7:0] kind;

    constraint c{
        src > 10;
        src < 15;
    }
endclass

class Gen_drive;
    task run(input int n);
        Packet p;
        fork
            repeat(n) begin
                p = new();
                `SV_RAND_CHECK(p.randomize());
                transmit(p);
            end    
        join_none
    endtask

    task transmit(input Packet p);
        
    endtask
endclass
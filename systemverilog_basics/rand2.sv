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

typedef enum {SUN, MON, TUE, WED, THU, FRI, SAT} days_e;

class Packet;
    days_e choices[$];
    rand days_e choice;
    constraint c{
        choice inside choices;
    }
endclass

module tb;
    initial begin
        Packet p;
        p = new();
        p.choices = {SUN, MON};
        `SV_RAND_CHECK(p.randomize());
    end
endmodule
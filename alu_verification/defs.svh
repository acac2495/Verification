// defs.svh
`ifndef DEFS_SVH
`define DEFS_SVH

`define SV_RAND_CHECK(r) \
    do begin \
        if(!(r)) begin \
            $display("Randomization failed"); \
            $finish; \
        end \
    end while(0)

`endif
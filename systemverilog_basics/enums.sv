module enums;
    typedef enum {
        IDLE,
        COMPUTE,
        DONE
    } fsmstate_e;

    fsmstate_e state, nstate;
    int c = 0;    

    typedef logic [6:0] bin_7_t;
    typedef struct{
        bin_7_t header;
        bin_7_t cmd;
        bin_7_t data;
        bin_7_t crc;
    } pckt_28_s;

    pckt_28_s pckt;

    initial begin
        state = state.first();
        do begin
            $display("Current state: %s", state.name());
            state = state.next();
        end while(state != state.first());

        nstate = IDLE;
        $display("Next state: %s", nstate.name());
      	c = nstate;
        c++;

        if(!$cast(nstate,c))
            $display("Casting failed");
        else
            $display("Casting succeeded, c = %0d", c);
        $display("Next state: %s", nstate.name());

        pckt.header = 7'h5A;
    end
endmodule
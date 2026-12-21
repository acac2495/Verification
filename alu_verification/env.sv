class Environment;
    Generator gen;
    Driver drv;
    Monitor mtr;
    Scoreboard scb;
    Check chk;

    mailbox #(Transaction) gen2drv;
    mailbox #(Transaction) mtr2chk;
    mailbox #(Transaction) drv2scb;
    mailbox #(Transaction) scb2chk;

    virtual alu_if aluif;

    function new(input alu_if aluif);
        this.aluif = aluif;
    endfunction

    virtual function void build();
        gen2drv = new();
        mtr2chk = new();
        drv2scb = new();
        scb2chk = new();

        gen = new(gen2drv);
        drv = new(gen2drv, drv2scb, aluif);
        mtr = new(mtr2chk, aluif);
        scb = new(drv2scb, scb2chk);
        chk = new(scb2chk, mtr2chk);
    endfunction

    function void wrap_up();
        $display("Done with test");
        $display("Checks done : %0d", chk.checked);
        $display("Errors : %0d", chk.errors);
    endfunction

    virtual task run(input int num_tr = 10);
        fork
            mtr.run();
            scb.run();
            chk.run();
        join_none

        fork
            gen.run(num_tr);
            drv.run(num_tr);
        join

        repeat(5) begin
            @(aluif.cb);
        end

        wrap_up();

        if (chk.checked != num_tr) begin
            $error("Sent %0d, checked only %0d", num_tr, chk.checked);
        end
    endtask
endclass
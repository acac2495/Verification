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

    event mtr_chk_hs;

    virtual function void build();
        gen2drv = new();
        mtr2chk = new();
        drv2scb = new();
        scb2chk = new();

        gen = new(gen2drv);
        drv = new(gen2drv, aluif);
        mtr = new(mtr2chk, aluif);
        scb = new(drv2scb, scb2chk);
        chk = new(scb2chk, mtr2chk);
    endfunction

    virtual task run();
        fork
            gen.run(10);
            drv.run(10);
            mtr.run();
            scb.run();
        join
    endtask

    virtual task wrap_up();

    endtask
endclass
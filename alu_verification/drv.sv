class Driver;
    mailbox #(Transaction) gen2drv, drv2scb;
    virtual alu_if aluif;
    Transaction tr;

    function new(input mailbox #(Transaction) gen2drv, input mailbox #(Transaction) drv2scb, input virtual alu_if aluif);
        this.gen2drv = gen2drv;
        this.aluif = aluif;
        this.drv2scb = drv2scb;
    endfunction

    virtual task run(input int num_tr = 10);
        reset(3);
        @(aluif.cb);
        repeat(num_tr) begin
            gen2drv.get(tr);
            drive(tr);
            drv2scb.put(tr);
        end
    endtask

    task drive(input Transaction tr);
        aluif.cb.in1 <= tr.in1;
        aluif.cb.in2 <= tr.in2;
        aluif.cb.opcode <= tr.opcode;
        aluif.cb.in_valid <= 1;

        do begin 
            @(aluif.cb);
        end
        while (!(aluif.cb.in_ready));
        
        aluif.cb.in_valid <= 0;
    endtask

    task reset(input int n_cycles);
        aluif.cb.rst <= 1;
        aluif.cb.in1 <= 0;
        aluif.cb.in2 <= 0;
        aluif.cb.opcode <= 0;
        aluif.cb.in_valid <= 0;
        repeat(n_cycles) begin
            @(aluif.cb);
        end
        aluif.cb.rst <= 0;
    endtask
endclass
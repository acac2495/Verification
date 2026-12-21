class Monitor;
    mailbox #(Transaction) mtr2chk;
    virtual alu_if aluif;
    Transaction pending[$];

    function new(input mailbox #(Transaction) mtr2chk, input virtual alu_if aluif);
        this.mtr2chk = mtr2chk;
        this.aluif = aluif;
    endfunction

    virtual task run();
        forever begin
            @(aluif.mcb);

            if(aluif.mcb.rst == 1) begin
                pending.delete();
            end

            if((aluif.mcb.in_valid == 1) && (aluif.mcb.in_ready == 1)) begin
                Transaction tr;
                tr = new();
                tr.in1 = aluif.mcb.in1;
                tr.in2 = aluif.mcb.in2;
                tr.opcode = ops_e'(aluif.mcb.opcode);
                pending.push_back(tr);
            end

            if(aluif.mcb.out_valid == 1) begin
                Transaction tr;
                if(pending.size() == 0) begin
                    $error("Valid with no input");
                end
                else begin
                    tr = pending.pop_front();
                    tr.res = aluif.mcb.out;
                    mtr2chk.put(t);
                    -> mtr_chk_hs;
                end
            end
        end
    endtask
endclass
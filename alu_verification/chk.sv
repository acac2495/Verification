class Check;
    mailbox #(Transaction) scb2chk, mtr2chk;
    Transaction exp, act;
    int checked, errors;

    function new(input mailbox #(Transaction) scb2chk, input mailbox #(Transaction) mtr2chk);
        this.scb2chk = scb2chk;
        this.mtr2chk = mtr2chk;
    endfunction

    virtual task run();
        forever begin
            @(mtr_chk_hs);
            scb2chk.get(exp);
            mtr2chk.get(act);
            checked++;
            if(exp.res != act.res) begin
                $display("Error");
                exp.display("Expected");
                act.display("Actual");
                errors++;
            end
        end
    endtask
endclass
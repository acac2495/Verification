class Scoreboard;
    mailbox #(Transaction) drv2scb, scb2chk;

    function new(input mailbox #(Transaction) drv2scb, input mailbox #(Transaction) scb2chk);
        this.scb2chk = scb2chk;
        this.drv2scb = drv2scb;
    endfunction

    function bit[DW-1:0] alu_ref(input Transaction tr);
        case(tr.opcode)
            ADD : return tr.in1 + tr.in2;
            SUB : return tr.in1 - tr.in2;
            MUL : return tr.in1 * tr.in2;
            AND : return tr.in1 & tr.in2;
            OR : return tr.in1 | tr.in2;
            XOR : return tr.in1 ^ tr.in2;
            SLL : return tr.in1 << tr.in2;
            SRL : return tr.in1 >> tr.in2;
            default : return tr.in1 + tr.in2;
        endcase
    endfunction

    virtual task run();
        Transaction tr_drv, tr_chk;
        forever begin
            drv2scb.get(tr_drv);
            tr_chk = tr_drv.copy();
            tr_chk.res = alu_ref(tr_drv);
            scb2chk.put(tr_chk);
        end
    endtask
endclass
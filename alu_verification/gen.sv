class Generator;
    Transaction blueprint;
    mailbox #(Transaction) gen2drv;

    function new(input mailbox #(Transaction) gen2drv);
        this.gen2drv = gen2drv;
        blueprint = new();
    endfunction

    virtual task run(input int num_tr = 10);
        repeat(num_tr) begin
            `SV_RAND_CHECK(blueprint.randomize());
            blueprint.post_randomize();
            gen2drv.put(blueprint.copy());
        end
    endtask
endclass
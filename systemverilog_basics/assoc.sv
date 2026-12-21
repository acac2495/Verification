module assoc;
    logic [7:0] assoc [int];
    logic [7:0] idx = 1;

    do begin                //sparse assignment 
        assoc[idx] = idx;
        idx = idx << 1;
    end while (idx != 0);

    foreach (assoc[i]) begin
        $display("assoc[%0d] = %0d", i, assoc[i]);
    end

    if(assoc.first(idx)) begin
        do 
           $display("First index: %0d, value: %0d", idx, assoc[idx]);
        while(assoc.next(idx));
    end

    void'(assoc.first(idx));
    void'(assoc.delete(idx));

    foreach (assoc[i]) begin
        $display("assoc[%0d] = %0d", i, assoc[i]);
    end
endmodule
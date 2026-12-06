module tb_fifo;

    localparam DATA_WIDTH = 8;
    localparam DEPTH = 16;

    logic clk, rst, rd_en, wr_en;
    logic [DATA_WIDTH-1:0] data_in, data_out;
    logic full, empty;

    //module instantiation

    fifo #(.DATA_WIDTH(DATA_WIDTH), .DEPTH(DEPTH)) FIFO_INST (
        .clk(clk),
        .rst(rst),
        .rd_en(rd_en),
        .wr_en(wr_en),
        .data_in(data_in),
        .data_out(data_out),
        .full(full),
        .empty(empty)
    );

    //clock generation
    initial begin
        clk = 0;
        forever #5 clk = ~clk; // 10 time units clock period
    end

    //scenarios
    int cnt_full_reached = 0;   // Counter for the number of times the FIFO is full
    int cnt_empty_reached = 0;  // Counter for the number of times the FIFO is empty
    int rd_at_empty = 0;        // Counter for illegal read attempts when FIFO is empty
    int wr_at_full = 0;         // Counter for illegal write attempts when FIFO is full
    int both_at_empty = 0;      // Counter for legal read and write attempts when FIFO is empty
    int both_at_full = 0;       // Counter for legal read and write attempts when FIFO is full
    int cnt_rst_mid = 0;        // Counter for mid operation resets

    //scoreboard
    logic [DATA_WIDTH-1:0] q [$];    // Queue to model fifo
    logic [DATA_WIDTH-1:0] exp;      // Expected value for comparison
    int n_writes = 0;
    int n_reads = 0;
    int errors = 0;

    bit check_pending = 0;
    bit was_full = 0;
    bit was_empty = 1;

    //queue model
    always @(posedge clk) begin
        if(check_pending) begin
            if(data_out !== exp) begin
                $display("Error: Expected %0d, got %0d", exp, data_out);
                errors++;
            end
            check_pending = 0;
        end
        check_pending = 0;

        if(empty && q.size() != 0) begin
                $display("Error: FIFO is empty but queue size is %0d", q.size());
                errors++;
            end
        if(full && q.size() != DEPTH) begin
            $display("Error: FIFO is full but queue size is %0d", q.size());
            errors++;
        end
        if(full && ~was_full) begin
            cnt_full_reached++;
        end
        if(empty && ~was_empty) begin
            cnt_empty_reached++;
        end
        if(wr_en && full) begin
            wr_at_full++;
        end
        if(rd_en && empty) begin
            rd_at_empty++;
        end
        if(wr_en && rd_en && empty) begin
            both_at_empty++;
        end
        if(wr_en && rd_en && full) begin
            both_at_full++;
        end

        if(rst) begin
            q.delete();
            was_full = 0;
            was_empty = 1;
        end
        else begin
            case({wr_en, rd_en})
                2'b10 : begin
                    if(~full) begin
                        q.push_back(data_in);
                        n_writes++;
                    end
                end
                2'b01 : begin
                    if(~empty) begin
                        n_reads++;
                        exp = q.pop_front();
                        check_pending = 1;
                    end
                end
                2'b11 : begin
                    n_reads++;
                    n_writes++;
                    q.push_back(data_in);
                    exp = q.pop_front();
                end
            endcase

            was_full = full;
            was_empty = empty;
        end
    end

    //stimulus generation
    task automatic run_stimulus(int cycles, int wr_pct, int rd_pct);
        repeat(cycles) begin
            @(posedge clk);
            wr_en <= $urandom_range(0, 100) < wr_pct;
            rd_en <= $urandom_range(0, 100) < rd_pct;
            data_in <= $urandom;
        end
    endtask

    task automatic apply_rst(int cycles);
        @(posedge clk);
        rst <= 1;
        repeat(cycles) begin
            @(posedge clk);
            rst <= 0;
        end
    endtask

    initial begin
        apply_rst(3);
        run_stimulus(40, 90, 10);   //write heavy
        run_stimulus(40, 10, 90);   //read heavy
        run_stimulus(40, 50, 50);   //balanced
        run_stimulus(100, 95, 95);  //both heavy

        cnt_rst_mid++;
        apply_rst(3);               //reset mid operation

        run_stimulus(100, 70, 30);   //write heavy
        repeat(50) begin
            run_stimulus(20, $urandom_range(100), $urandom_range(100)); //random
        end
        run_phase(3, 0, 0);
        @(posedge clk);

        //report
        $display("Simulation completed.");
        $display("Total writes: %0d", n_writes);
        $display("Total reads: %0d", n_reads);
        $display("Total errors: %0d", errors);
        $display("Total times FIFO was full: %0d", cnt_full_reached);
        $display("Total times FIFO was empty: %0d", cnt_empty_reached);
        $display("Total illegal writes when FIFO was full: %0d", wr_at_full);
        $display("Total illegal reads when FIFO was empty: %0d", rd_at_empty);
        $display("Total legal reads and writes when FIFO was empty: %0d", both_at_empty);
        $display("Total legal reads and writes when FIFO was full: %0d", both_at_full);
        $display("Total mid operation resets: %0d", cnt_rst_mid);

        if(cnt_full_reached == 0|| cnt_empty_reached == 0||wr_at_full == 0||rd_at_empty == 0||both_at_empty == 0||both_at_full == 0) begin
            $display("Warning: Some scenarios were not exercised during the simulation.");
        end

        if(errors == 0) begin
            $display("Test PASSED");
        end
        else begin
            $display("Test FAILED");
        end
        $finish;
    end
endmodule
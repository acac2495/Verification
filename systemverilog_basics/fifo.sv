module fifo #(parameter DATA_WIDTH = 8, DEPTH = 16) (clk, rst, rd_en, wr_en, data_in, data_out, full, empty);

    input logic clk, rst, rd_en, wr_en;
    input logic [DATA_WIDTH-1:0] data_in;

    output logic [DATA_WIDTH-1:0] data_out;
    output logic full, empty;

    localparam REF = $clog2(DEPTH);
    
    logic [REF:0] rd_ptr, wr_ptr;
    
    logic [DATA_WIDTH-1:0] mem [0:DEPTH-1];

    always @(posedge clk) begin
        if(rst) begin
            rd_ptr <= 0;
            wr_ptr <= 0;
            foreach(mem[i]) begin
                mem[i] <= '0; // Reset memory elements to zero
            end
        end
        else begin
            case({wr_en, rd_en})
                2'b10: begin // Write operation
                    if(!full) begin
                        mem[wr_ptr[REF-1:0]] <= data_in;
                        wr_ptr <= wr_ptr + 1;
                    end
                end
                2'b01: begin // Read operation
                    if(!empty) begin
                        data_out <= mem[rd_ptr[REF-1:0]];
                        rd_ptr <= rd_ptr + 1;
                    end
                end
                2'b11 : begin
                    data_out <= mem[rd_ptr[REF-1:0]];
                    mem[wr_ptr[REF-1:0]] <= data_in;
                    wr_ptr <= wr_ptr + 1;
                    rd_ptr <= rd_ptr + 1;
                end
                default: begin
                    // No operation
                end
            endcase
        end
    end

    assign full = ((rd_ptr[REF-1:0] == wr_ptr[REF-1:0]) && (rd_ptr[REF] != wr_ptr[REF]));
    assign empty = (rd_ptr[REF-1:0] == wr_ptr[REF-1:0]) && (rd_ptr[REF] == wr_ptr[REF]);
endmodule
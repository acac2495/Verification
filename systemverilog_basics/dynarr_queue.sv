module dynarr_queue;
    logic [7:0] dyn [];
    logic [7:0] dyn_2 [] [];

    initial begin
        dyn = new[5];
        foreach(dyn[i]) begin
            dyn[i] = i; // Assign values to the dynamic array elements
        end

        dyn_2 = new[3];
        foreach(dyn_2[i]) begin
            dyn_2[i] = new[i + 1];
        end
        foreach(dyn_2[i,j]) begin
            dyn_2[i][j] = 10 * i + j; // Assign values to the 2D dynamic array elements
        end
        foreach(dyn_2[i,j]) begin
            $display("dyn_2[%0d][%0d] = %0d", i, j, dyn_2[i][j]); // Print the 2D dynamic array elements
        end

        dyn_2 = new[5];  // Resize the 2D dynamic array to 5x5
        foreach(dyn_2[i]) begin
            dyn_2[i] = new[5];
        end
        foreach(dyn_2[i,j]) begin
            dyn_2[i][j] = 10 * i + j; // Assign new values to the resized 2D dynamic array elements
        end
        foreach(dyn_2[i,j]) begin
            $display("dyn_2[%0d][%0d] = %0d", i, j, dyn_2[i][j]); // Print the resized 2D dynamic array elements
        end
    end
endmodule
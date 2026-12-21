module dynarr;

    logic [7:0] dyn [][];

    function automatic void print_array(const ref logic [7:0] arr[][]);
        foreach(arr[i, j]) begin
            $display("dyn[%0d][%0d] = %0d", i, j, arr[i][j]);
        end
    endfunction

    initial begin
        dyn = new [5];
        foreach(dyn[i]) begin
            dyn[i] = new[i+1]; // Assign values to the dynamic array elements
        end
        foreach(dyn[i,j]) begin
            dyn[i][j] = 10 * i + j; // Assign values to the 2D dynamic array elements
        end
        print_array(dyn); // Call the function to print the 2D dynamic array elements
    end
endmodule
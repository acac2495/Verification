//arrays

module sv1;

    logic [3:0] a [0:3][0:3]; // 4x4 array of 4-bit logic vectors (unpacked array)
    logic [3:0] b [0:1][0:3]; // 2x4 array of 4-bit logic vectors (unpacked array)
    logic [3:0] c [0:3][0:3]; // 4x4 array of 4-bit logic vectors (unpacked array)

    localparam int sqdim = 4;

    task automatic print_array(input logic [3:0] arr [0:sqdim-1][0:sqdim-1]);
        foreach(arr[i]) begin
            foreach(arr[,j]) begin
                $write("%d ", arr[i][j]); // Print the array elements
            end
            $display(" "); // New line after each row
        end
    endtask

    initial begin
        foreach(a[i,j]) begin
            a[i][j] = i + j; // Assign values to the array elements
        end
        print_array(a); // Call the task to print the array 'a'

        b = '{'{1,2,3,4}, '{5,6,7,8}}; // Assign values to the array elements

        foreach(c[i,j]) begin
            c[i][j] = a[i][j] * 2; // Assign values to the array elements based on array 'a'
        end
        print_array(c); // Call the task to print the array 'c'

        for (int i = 1; i <= 2; i++) begin
            for (int j = 1; j <= 2; j++) begin
                a[i][j] = 4'd0;
            end
        end
        print_array(a); // Call the task to print the modified array 'a'
    end
endmodule
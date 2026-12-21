parameter DW = 8;
parameter OW = 4;

typedef enum bit [OW-1:0] {ADD, SUB, MUL, AND, OR, XOR, SLL, SRL} ops_e;

class Transaction;
    rand bit [DW-1:0] in1, in2;
    rand ops_e opcode;
    logic [DW-1:0] res;
    int id;
    static int count;

    constraint add_ovr{
        (opcode == ADD) -> (int'(in1) + int'(in2) > 255);
    }
    constraint sub_wrap{
        (opcode == SUB) -> (in2 > in1);
    }
    constraint shift_edg_in2{
        (opcode inside {SLL, SRL}) -> (in2 dist {[0:7]:/50, 8:=15, [9:255]:/35});
    }
    constraint shift_edg_in1{
        (opcode inside {SLL, SRL}) -> (in1 inside {1, 128, 255});
    }

    function new();
        add_ovr.constraint_mode(0);
        sub_wrap.constraint_mode(0);
        shift_edg_in2.constraint_mode(0);
        shift_edg_in1.constraint_mode(0);
    endfunction

    function void post_randomize();
        id = count++;
    endfunction

    virtual function Transaction copy(input Transaction to = null);
        Transaction cpy;
        if(to == null) begin
            cpy = new();
        end
        else begin
            cpy = to;
        end
        cpy.in1 = in1;
        cpy.in2 = in2;
        cpy.opcode = opcode;
        cpy.res = res;
        cpy.id = id;
        return cpy;
    endfunction

    function void display(string prefix = "");
        $display("%s, id : %0d", prefix, id);
        $display("object count : %0d", count);
        $display("in1 : %0b, in2 = %0b, opcode : %s", in1, in2, opcode.name());
        $display("res : %0b", res);
    endfunction

endclass

class Corner_Tr extends Transaction;
    constraint c_corner{
        in1 dist {0:=20, 1:=10, 127:=10, 128:=10, 255:=20, [2:126]:/15, [129:254]:/15};
        in2 dist {0:=20, 1:=10, 127:=10, 128:=10, 255:=20, [2:126]:/15, [129:254]:/15};
    }
endclass

class Logical_Tr extends Transaction;
    rand bit sel;

    constraint c_ops{opcode inside {AND, OR, XOR};}
    constraint c_zeros{
        if(sel)
            in1 == 0;
        else
            in2 == 0;   
    }
    constraint c_ones{
        if(sel)
            in1 == 255;
        else
            in2 == 255;
    }
    constraint c_id{in1 == in2}
    constraint c_comp{in1 == ~in2}

    function new();
        super.new();
        c_zeros.constraint_mode(0);
        c_ones.constraint_mode(0);
        c_id.constraint_mode(0);
        c_comp.constraint_mode(0);
    endfunction

    virtual function Transaction copy(input Transaction to = null);
        Logical_Tr ltr;
        if(to == null) begin
            ltr = new();
        end
        else begin
            $cast(ltr, to);
        end
        super.copy(ltr);
        ltr.sel = sel;
        return ltr;
    endfunction
endclass


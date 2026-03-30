module	memory_wb_master(i_clk, i_reset,
		i_wb_cyc, i_wb_stb, i_wb_we, i_wb_addr, i_wb_data, i_wb_sel,
		o_wb_stall, o_wb_ack, o_wb_data);




always @(posedge i_clk)
    if ((i_wb_stb)&&(i_wb_we)&&(!o_wb_stall))
    begin
        
        /*
            We’re going to assume that the i_wb_cyc line is high during our transaction, 
                and that the logic necessary to insure this has already been taken care of within the bus master. 
                Therefore, we’ll ignore this wire.
        */

        i_wb_cyc <= 1'b1;
        
        
    end
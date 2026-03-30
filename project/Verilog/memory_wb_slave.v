module	memory_wb_slave(i_clk, i_reset,
		i_wb_cyc, i_wb_stb, i_wb_we, i_wb_addr, i_wb_data, i_wb_sel,
		o_wb_stall, o_wb_ack, o_wb_data);




always @(posedge i_clk)
    if ((i_wb_stb)&&(i_wb_we)&&(!o_wb_stall))
    begin
        
        
        //master
        
    end
module rasterize_controller (
	input logic CLK, RESET, READY
	output logic [9:0] v_counter, h_counter,
	output logic DONE
);
	logic [9:0] v_counter_in, h_counter_in;
	
	
	always_ff (posedge CLK)
	begin
		if (Reset)
			v_counter <= 0;
			h_counter <= 0;
		else
			v_counter <= v_counter_in;
			h_counter <= h_counter_in;
	end
	
	always_comb
	begin
		h_counter_in = h_counter + 10'd1;
      v_counter_in = v_counter;
      if (h_counter + 10'd1 == H_TOTAL)
      begin
			h_counter_in = 10'd0;
         if(v_counter + 10'd1 == V_TOTAL)
            v_counter_in = 10'd0;
         else
            v_counter_in = v_counter + 10'd1;
			end
	end
	
endmodule


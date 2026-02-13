module control (
	input Clk, Reset, Start,
	output logic VGA_En, Bin_En,
	output logic CE, UB, LB, OE, WE
);
	enum logic [2:0] {Wait, LoadBin, Rasterize, StoreBin, Done} curr_state, next_state;
	
	logic [9:0] ras_counter;
	parameter [9:0] ras_total;
	
	always_ff (posedge Clk)
	begin
		if (Reset)
			curr_state <= Wait;
		else
			curr_state <= next_state;
	end
	
	always_comb
	begin
	
		next_state = curr_state;
		VGA_En = 1'b0;
		Ras_En = 1'b0;
		
		unique case (curr_state):
			Wait:
				begin
				if (Start)
					next_state = Rasterize;
				Ready = 1'b0;
				end
			LoadBin:
				begin
				bin_counter = bin_counter + 10'd1;
				if (bin_counter == bin_total)
					next_state = Done;
				else
					next_state = Raster;
				end
			Raster:
				begin
				raster_counter = raster_counter + 10'd1;
				if (raster_counter == raster_total)
					next_state = StoreBin;
				end
			StoreBin:
				begin
					next_state = Done;
				end
			Done:
				begin
				if (!Start)
					next_state = Wait;
				Ready = 1'b1;
				end
	end

endmodule

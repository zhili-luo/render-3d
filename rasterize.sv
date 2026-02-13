module rasterize_controller (
	input logic CLK, RESET, READY, CLEAR,
	input logic [9:0] Xmin, Xmax, Ymin, Ymax,
	output logic [9:0] DrawX, DrawY,
	output logic DONE
);

	logic [9:0] v_counter, h_counter, v_counter_in, h_counter_in, 
		x_start, y_start, x_start_in, y_start_in,
		x_end, y_end, x_end_in, y_end_in;
	assign DrawX = h_counter;
	assign DrawY = v_counter;
	logic [9:0] cycle_counter, cycle_counter_in;
	parameter [9:0] cycle_total = 10'd2;
	
	enum logic [1:0] {Halt, Running, Complete} curr_state, next_state;
	
	always_ff @ (posedge CLK)
	begin
		if (RESET)
		begin
			curr_state <= Halt;
			v_counter <= 0;
			h_counter <= 0;
			cycle_counter <= 0;
			x_start <= 0;
			y_start <= 0;
			x_end <= 0;
			y_end <= 0;
		end
		else
		begin
			curr_state <= next_state;
			v_counter <= v_counter_in;
			h_counter <= h_counter_in;
			cycle_counter <= cycle_counter_in;
			x_start <= x_start_in;
			y_start <= y_start_in;
			x_end <= x_end_in;
			y_end <= y_end_in;
		end
	end
	
	always_comb
	begin
		next_state = curr_state;
		cycle_counter_in = cycle_counter;
		v_counter_in = v_counter;
		h_counter_in = h_counter;
		DONE = 1'b0;
		x_start_in = x_start;
		y_start_in = y_start;
		x_end_in = x_end;
		y_end_in = y_end;
		
		unique case (curr_state)
			Halt:
				begin
				if (READY && ~DONE)
					begin
						next_state = Running;
						x_start_in = Xmin;
						y_start_in = Ymin;
						x_end_in = Xmax;
						y_end_in = Ymax;
					end
				if (CLEAR && ~DONE)
					begin
						next_state = Running;
						x_start_in = 10'b0;
						y_start_in = 10'b0;
						x_end_in = 10'd640;
						y_end_in = 10'd480;
					end
				h_counter_in = x_start_in;
				v_counter_in = y_start_in;
				end
			Running:
				begin
					if (cycle_counter < cycle_total)
						cycle_counter_in = cycle_counter + 1'b1;
					else
					begin
						cycle_counter_in = 10'd0;
						h_counter_in = h_counter + 1'b1;
						v_counter_in = v_counter;
						if (h_counter + 1'b1 == x_end)
						begin
							h_counter_in = x_start;
							if(v_counter + 1'b1 == y_end)
							begin
								v_counter_in = y_start;
								DONE = 1'b1;
								next_state = Complete;
							end
							else
								v_counter_in = v_counter + 1'b1;
						end
					end
				end
			Complete:
				begin
					DONE = 1'b1;
					if ((~READY) && (~CLEAR))
						next_state = Halt;
				end
		endcase
	end
	
endmodule

module minMax #(N = 10) (
	input logic [N-1:0] X1, Y1, X2, Y2, X3, Y3,
	output logic [N-1:0] Xmin, Xmax, Ymin, Ymax
);
	always_comb
	begin
		Xmin = X1;
		Xmax = X1;
		Ymin = Y1;
		Ymax = Y1;
		if (Y2 < Ymin)
			Ymin = Y2;
		else if (Y2 > Ymax)
			Ymax = Y2;
		if (Y3 < Ymin)
			Ymin = Y3;
		else if (Y3 > Ymax)
			Ymax = Y3;
		if (X2 < Xmin)
			Xmin = X2;
		else if (X2 > Xmax)
			Xmax = X2;
		if (X3 < Xmin)
			Xmin = X3;
		else if (X3 > Xmax)
			Xmax = X3;
	end
endmodule

module inTri (
	input logic [9:0] X1, Y1, X2, Y2, X3, Y3,
	input logic [9:0]	DrawX, DrawY,
	output logic is_tri
);
	logic [9:0]		x_d, y_d;
	logic [22:0]	area2, s, t, w, a;
	
	assign x_d = DrawX;
	assign y_d = DrawY;
	
	assign area2 = (-Y2*X3 + Y1*(X3-X2)+X1*(Y2-Y3)+X2*Y3);
	assign s = (Y1*X3 - X1*Y3 + (Y3-Y1)*x_d + (X1-X3)*y_d);
	assign t = (X1*Y2 - Y1*X2 + (Y1-Y2)*x_d + (X2-X1)*y_d);
	assign a = area2 > 23'b0 ? area2 : (~area2) + 1;
	assign w = a - s - t;
	
	always_comb
	begin
		if ((s[22] == 1'b0) && (t[22] == 1'b0) && (w[22] == 1'b0))
			is_tri = 1'b1;
		else
			is_tri = 1'b0;
	end
endmodule

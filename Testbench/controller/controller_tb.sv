program controller_test(controller_io.TB controller);

// declaring registers
reg  [2:0] 	psr[$];
reg [2:0] 	NZP[$];
reg [15:0] 	IR[$];
reg complete_data[$]; 

int run_n_times;

int run_n_times;
initial begin
  run_n_times = 1;
  reset();
  repeat(run_n_times) begin
  $display($time, "Sending Another Packet");
  gen();
  send();
  end
  repeat(5) @(controller.cb);
end

// task reset() to reset duv
task reset();
  $display($time, "RESET BEGIN");		
  controller.reset <= 1'b1;
  controller.cb.complete_instr <= 1'b0;
  repeat(5) @(controller.cb);
  controller.reset <= 1'b0;
  $display($time, "RESET END");
endtask

// task gen() to randomize signals
task gen();
	// generate an arbitrary number of payloads
	repeat($urandom_range(4,5)) begin 
		$display($time, "		Created Packet");
    psr.push_back($random);
    NZP.push_back($random);
    IR.push_back($random);
    complete_data.push_back($random);
	end
endtask

//task send() to drive randomized signals to duv
task send();         
  while (IR.size() != 0) begin
    controller.cb.complete_instr <= 1'b0;
    controller.cb.psr <= psr.pop_front();
    controller.cb.NZP <= NZP.pop_front();
    controller.cb.IR <= IR.pop_front();
    controller.cb.complete_data <= complete_data.pop_front();
    repeat(2)@(controller.cb);
    controller.cb.complete_instr <= 1'b1;
    repeat(1)@(controller.cb);
  end
endtask


task display();
  $display($time, "ns:  Outputs: enable_fetch = %b enable_decode = %b enable_execute = %b enable_writeback = %b complete_instr = %b", 
  controller.cb.enable_fetch, controller.cb.enable_decode, controller.cb.enable_execute,
  controller.cb.enable_writeback, controller.cb.complete_instr);
  $display($time, "ns:  Inputs: psr = %b   ",controller.cb.psr);
endtask

endprogram

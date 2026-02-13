`timescale 1ns / 1ps

program execute_test(execute_io.TB execute);

// declare registers 
reg enable_execute[$];
reg [5:0] E_Control[$];
reg [15:0] IR[$];
reg [15:0] npc_in[$];
reg [1:0] W_Control_in[$];
reg [15:0] VSR1[$];
reg [15:0] VSR2[$];

int run_n_times;

// begin initial block
initial begin
  run_n_times = 3;
  // task reset()
  reset();
  repeat(run_n_times) begin
    $display($time, "Sending Another Packet");
    //call task gen()
    gen();
    //call task send()
    send();
  end
  repeat(5) @(execute.cb);
end


// task reset()
task reset();
  //reset the duv through virtual interface
  $display($time, "RESET BEGIN");
  execute.reset <= 1'b1;
  @(execute.cb);
  execute.reset <= 1'b0;
  $display($time, "RESET END");
endtask


// task gen()
task gen();
  // generate an arbitrary number of payloads
  repeat ($urandom_range(4,7)) begin
    // randomize the input signals using $random function
    E_Control.push_back($random);
    IR.push_back($random);
    npc_in.push_back($random);
    W_Control_in.push_back($random);
    VSR1.push_back($random);
    VSR2.push_back($random);
  end
endtask

// task send()
task send();
  //drive randomized signals to duv through virtual interface
  while (E_Control.size() != 0) begin
    execute.cb.enable_execute <= 1'b1;
    execute.cb.E_Control <= E_Control.pop_front();
    execute.cb.IR <= IR.pop_front();
    execute.cb.npc_in <= npc_in.pop_front();
    execute.cb.W_Control_in <= W_Control_in.pop_front();
    execute.cb.VSR1 <= VSR1.pop_front();
    execute.cb.VSR2 <= VSR2.pop_front();
    display();
    @(execute.cb);
  end
endtask


// task display()
task display();
$display($time, "ns: Inputs: enable_execute = %b IR = %b", execute.cb.enable_execute, execute.cb.IR);	
$display($time, "ns: Outputs: sr2 = %b dr = %b", execute.cb.sr2, execute.cb.dr);	
endtask

endprogram

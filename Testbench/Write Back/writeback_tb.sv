`timescale 1ns / 1ps

program writeback_test(writeback_io.TB writeback);

// declare registers 

reg [15:0] aluout[$];
reg [1:0] W_Control[$];

reg [15:0] pcout[$]; 
reg [15:0] memout[$]; 
reg [15:0] npc[$];

reg [2:0] dr[$];
reg [2:0] sr1[$];
reg [2:0] sr2[$];

int run_n_times;

// begin initial block
initial begin
  run_n_times = 3;
  //call task reset()
  reset();
  repeat(run_n_times) begin
    $display($time, "Sending Another Packet");
    //call task gen()
    gen();
    //call task send()
    send(); 
  end
  @(writeback.cb);
end

// task reset()
task reset();
  // reset the duv through virtual interface
  $display($time, "RESET BEGIN");
  writeback.reset <= 1'b1;
  @(writeback.cb);
  writeback.reset <= 1'b0;
  $display($time, "RESET END");
endtask


// task gen()
task gen();
  //generate an arbitrary number of payloads
  repeat ($urandom_range(4,7)) begin
    //randomize the input signals using $random function
    $display($time, "		Created Packet");
    aluout.push_back($random);
    W_Control.push_back($random);

    pcout.push_back($random); 
    memout.push_back($random); 
    npc.push_back($random);

    dr.push_back($random);
    sr1.push_back($random);
    sr2.push_back($random);
  end
endtask

// task send()
task send();
  //drive randomized signals to duv through virtual interface 
  while (aluout.size() != 0) begin
    writeback.cb.enable_writeback <= 1'b1;
    writeback.cb.aluout <= aluout.pop_front();
    writeback.cb.W_Control <= W_Control.pop_front();
    writeback.cb.pcout <= pcout.pop_front();
    writeback.cb.memout <= memout.pop_front();
    writeback.cb.npc <= npc.pop_front();
    writeback.cb.dr <= dr.pop_front();
    writeback.cb.sr1 <= sr1.pop_front();
    writeback.cb.sr2 <= sr2.pop_front();
    
    repeat(2)@(writeback.cb);
    display();
  end
endtask


// task display()
task display();
  $display($time, "ns:  Inputs: enable_writeback = %b W_Control = %h", 
  writeback.cb.enable_writeback,writeback.cb.W_Control);
  $display($time, "ns:  OUTPUTS: psr = %b   ",writeback.cb.psr);
endtask


endprogram

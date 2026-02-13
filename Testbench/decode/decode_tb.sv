`timescale 1ns / 1ps

program decode_test(decode_io.TB vif);

// declare registers 
reg [15:0] instr_dout[$];
reg [15:0] npc_in[$];

int run_n_times;

//begin initial block
initial begin
  run_n_times = 3;
  // reset()
  reset();
  repeat(run_n_times) begin
    $display($time, "Sending Another Packet");
    // gen()
    gen();
    // send()
    send(); 
  end
  repeat(5) @(vif.cb);
end

// task reset()
task reset ();
  //reset the duv through virtual interface
  $display($time, "RESET BEGIN");
  vif.reset <= 1'b1;
  repeat(2) @(vif.cb);
  vif.reset <= 1'b0;
  $display($time, "RESET END");
endtask
// end task

// task gen()
task gen();
  repeat ($urandom_range(4,7)) begin
    //generate an arbitrary number of payloads
    //randomize the input signals using $random function
    $display($time, "		Created Packet");
    npc_in.push_back($random);
    instr_dout.push_back($random);
  end
endtask

// task send() 
task send();
  // drive randomized signals to duv through virtual interface 
  while (npc_in.size() != 0) begin
    $display("add begins");
    vif.cb.npc_in <= npc_in.pop_front();
    vif.cb.enable_decode <= 1'b1; 
    vif.cb.instr_dout <= instr_dout.pop_front();
    @(vif.cb);
    $display("add ends");
  end

  display();
endtask

// task display()
task display ();
  $display($time, "ns: Inputs: enable_vif: %b instr_dout = %h npc_in =%h", 
  vif.cb.enable_decode, vif.cb.instr_dout, vif.cb.npc_in);
  $display($time, "ns: Outputs: enable_vif: %b instr_dout = %h npc_in =%h", 
  vif.cb.W_Control, vif.cb.Mem_Control, vif.cb.E_Control, vif.cb.IR, vif.cb.npc_out);
endtask

endprogram

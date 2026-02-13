`timescale 1ns / 1ps
program fetch_test(fetch_io.TEST fetch);

// declare registers
reg enable_fetch[$], enable_updatePC[$];
reg br_taken[$];
reg [15:0] taddr[$];
int run_n_times;

// begin initial block
initial begin
  run_n_times = 3;
  reset();
  repeat(run_n_times) begin
    $display($time, "Sending Another Packet");
    gen();
    send(); 
  end
  repeat(5) @(fetch.cb);
end
// end initial block

// task reset()
task reset();
  //reset the duv through virtual interface

  $display($time, "RESET BEGIN");
  fetch.reset <= 1'b1;
  repeat(5) @(fetch.cb);
  fetch.reset <= 1'b0;
  $display($time, "RESET END");
endtask
// end task

// task gen()
task gen ();
  repeat($urandom_range(4,5)) begin
    // generate an arbitrary number of payloads
    // randomize the input signals using $random function

    $display($time, "Created Packet");
    enable_fetch.push_back($random);
    enable_updatePC.push_back($random);
    taddr.push_back($random);
    br_taken.push_back($random);
end
endtask
// end task

// task send()
task send ();
  // drive randomized signals to duv through virtual interface 

  while (taddr.size() != 0) begin
    fetch.cb.enable_fetch <= enable_fetch.pop_front();
    fetch.cb.enable_updatePC <= enable_updatePC.pop_front();
    fetch.cb.br_taken <= br_taken.pop_front();
    fetch.cb.taddr <= taddr.pop_front();
    @(fetch.cb);
  end
endtask
// end task


// task display()
task display();
  $display($time, "ns:  Inputs: enable_updatePC = %b enable_fetch = %b taddr = %h  br_taken = %b", 
  fetch.cb.enable_updatePC, fetch.cb.enable_fetch, fetch.cb.taddr, fetch.cb.br_taken);
  $display($time, "ns: Outputs: pc = %h npc_out = %h instrmem_rd = %b",
  fetch.cb.pc, fetch.cb.npc, fetch.cb.instrmem_rd);
endtask

endprogram

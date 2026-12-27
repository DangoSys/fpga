module tb_console;
  logic clock = 0, reset = 1;
  always #5 clock = ~clock;
  localparam logic [63:0] BASE = 'h6000_0000;
  logic req = 0, wr = 0, take = 0, tx_ready = 0, rx_valid = 0;
  logic [63:0] addr = 0, wd = 0;
  logic [7:0] rx = 0;
  wire ready, resp, err, tx_valid, rx_ready, done;
  wire [63:0] rd;
  wire [7:0] tx;
  wire [31:0] code;
  wire [5:0] tag;
  integer sends = 0, reads = 0, exits = 0;
  SystemControl dut (
    .clock(clock), .reset(reset),
    .io_request_ready(ready), .io_request_valid(req),
    .io_request_bits_addr(addr), .io_request_bits_tag(6'h25),
    .io_request_bits_size(addr == BASE ? 3'd2 : 3'd0),
    .io_request_bits_write(wr), .io_request_bits_data(wd),
    .io_response_ready(take), .io_response_valid(resp),
    .io_response_bits_tag(tag), .io_response_bits_data(rd),
    .io_response_bits_error(err),
    .io_console_tx_ready(tx_ready), .io_console_tx_valid(tx_valid),
    .io_console_tx_bits(tx), .io_console_rx_ready(rx_ready),
    .io_console_rx_valid(rx_valid), .io_console_rx_bits(rx),
    .io_console_exit_valid(done), .io_console_exit_bits(code)
  );
  always @(posedge clock) begin
    if (tx_ready && tx_valid) sends <= sends + 1;
    if (rx_valid && rx_ready) reads <= reads + 1;
    if (done) exits <= exits + 1;
  end

  task automatic access(input logic [31:0] off, input logic write_op,
                        input logic [63:0] value, expected, input logic error);
    begin
      addr = BASE + off;
      wr = write_op;
      wd = value;
      req = 1;
      #1;
      if (ready !== 1 || resp !== 0) $fatal(1, "request %h", off);
      if (off == 0 && (done !== 1 || code !== value[31:0])) $fatal(1, "exit");
      if (off == 'h20004 && rx_ready !== 1) $fatal(1, "no RX handshake");
      @(negedge clock);
      req = 0;
      addr = 0;
      wd = 0;
      rx_valid = 0;
      rx = 0;
      tx_ready = 0;
      repeat (2) begin
        #1;
        if ({resp,ready,err,tag,rd} !== {1'b1,1'b0,error,6'h25,expected})
          $fatal(1, "response %h got %h error=%b", off, rd, err);
        if ({done,tx_valid,rx_ready} !== 0) $fatal(1, "replayed side effect");
        @(negedge clock);
      end
      take = 1;
      @(negedge clock);
      take = 0;
      if (resp !== 0) $fatal(1, "response not retired");
    end
  endtask

  initial begin
    repeat (2) @(negedge clock);
    if ({ready,tx_valid,rx_ready,done} !== 0) $fatal(1, "reset");
    reset = 0;
    req = 1;
    addr = BASE + 'h20000;
    wr = 1;
    wd = 'ha5;
    repeat (3) begin
      @(negedge clock);
      if ({ready,tx_valid,tx,resp} !== {1'b0,1'b1,8'ha5,1'b0}) $fatal(1, "TX stall");
    end
    tx_ready = 1;
    access('h20000, 1, 'ha5, 0, 0);
    access('h20005, 0, 0, 0, 0);
    tx_ready = 1;
    rx_valid = 1;
    rx = 'h42;
    access('h20005, 0, 0, 'h61, 0);
    if (reads != 0) $fatal(1, "status consumed RX");
    rx_valid = 1;
    rx = 'h42;
    access('h20004, 0, 0, 'h42, 0);
    access('h20004, 0, 0, 0, 0);
    access('h20006, 1, 'hff, 0, 0);
    access('h20006, 0, 0, 'hff, 0);
    access('h20005, 1, 0, 0, 1);
    access('h60006, 0, 0, 0, 0);
    access('h1000000, 1, 1, 0, 1);
    access(0, 1, 'h81234567, 0, 0);
    if (sends != 1 || reads != 1 || exits != 1) $fatal(1, "side effect count");
    reset = 1;
    @(negedge clock);
    reset = 0;
    access('h20006, 0, 0, 0, 0);
    $display("PASS SystemControl");
    $finish;
  end
  initial #5000 $fatal(1, "timeout");
endmodule

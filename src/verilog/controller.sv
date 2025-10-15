module controller
  import calculator_pkg::*;
(
    input logic clk_i,
    input logic rst_i,

    // Memory Access
    input logic [ADDR_W-1:0] read_start_addr,
    input logic [ADDR_W-1:0] read_end_addr,
    input logic [ADDR_W-1:0] write_start_addr,
    input logic [ADDR_W-1:0] write_end_addr,

    // Control
    output logic write,
    output logic [ADDR_W-1:0] w_addr,
    output logic [MEM_WORD_SIZE-1:0] w_data,

    output logic read,
    output logic [ADDR_W-1:0] r_addr,
    input logic [MEM_WORD_SIZE-1:0] r_data,

    // Buffer Control (1 = upper, 0, = lower)
    output logic buffer_control,

    // These go into adder
    output logic [DATA_W-1:0] op_a,
    output logic [DATA_W-1:0] op_b,

    input logic [MEM_WORD_SIZE-1:0] buff_result
);
  logic [ADDR_W-1:0]
      rd_ptr, wr_ptr;  // register to remember where we are reading from and writing to

  //TODO: Write your controller state machine as you see fit. 
  //HINT: See "6.2 Two Always BLock FSM coding style" from refmaterials/1_fsm_in_systemVerilog.pdf
  // This serves as a good starting point, but you might find it more intuitive to add more than two always blocks.

  //See calculator_pkg.sv for state_t enum definition
  state_t state, next;
  logic have_a;

  //State reg, other registers as needed
  always_ff @(posedge clk_i) begin
    if (rst_i) state <= S_IDLE;
    else state <= next;
  end

  //Next state logic, outputs
  always_comb begin
    unique case (state)
      S_IDLE: next = S_READ;
      S_READ: begin
        read = 1'b1;
        r_addr = rd_ptr;
        next = S_ADD;
      end
      S_ADD:
      if (buffer_control == 1'b1)
        next = S_READ;  // if we have not filled the buffer, we transition to read;
      else next = S_WRITE;  // else transition to write
      S_WRITE: begin
        write = 1'b1;
        w_addr = wr_ptr;
        w_data = buff_result;
        if (wr_ptr == write_end_addr) next = S_READ;  // check finished adding from the range of addresses
        else next = S_END;
      end
      S_END: next = S_END;  // remain in this state
    endcase
  end

  // Outputs
  always_ff @(posedge clk_i) begin
    if (rst_i) begin
      read <= 1'b0;
      write <= 1'b0;
      r_addr <= '0;
      w_addr <= '0;
      w_data <= '0;
      op_a <= '0;
      op_b <= '0;
      buffer_control <= 1'b0;
      rd_ptr <= '0;
      wr_ptr <= '0;
    end else begin
      unique case (state)
        S_IDLE: begin
          read   <= 1'b0;
          write  <= 1'b0;
          rd_ptr <= read_start_addr;
          wr_ptr <= write_start_addr;
        end
        S_READ: begin
          read   <= 1'b1;
          write  <= 1'b0;
          r_addr <= rd_ptr;
          rd_ptr <= rd_ptr + 1;  // increment for next read
        end
        S_ADD: begin
          read <= 1'b0;
          // Assign operands based on buffer_control
          if (buffer_control == 1'b0) begin
            op_a <= r_data;
          end else begin
            op_b <= r_data;
          end
          buffer_control <= ~buffer_control;  // toggle
        end
        S_WRITE: begin
          read   <= 1'b0;
          write  <= 1'b1;
          w_addr <= wr_ptr;
          w_data <= buff_result;
          wr_ptr <= wr_ptr + 1;
        end
        S_END: begin
          read  <= 1'b0;
          write <= 1'b0;
        end
      endcase
    end
  end

endmodule
